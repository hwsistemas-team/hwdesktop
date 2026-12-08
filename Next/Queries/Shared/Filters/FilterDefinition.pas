unit FilterDefinition;

interface

const
  FilterVariableArity = -1;

type
  TFilterSelectionMode = (fsmSingle, fsmMultiple);

  TFilterFieldType = (fftString, fftInteger, fftInt64, fftCurrency, fftDate, fftDateTime);

  // A ordem preserva o catalogo ativo legado de filtros.
  TFilterOperator = (foEquals, foStartsWith, foContains, foEndsWith, foRange,
    foNotEquals, foGreaterThan, foGreaterOrEqual, foLessThan, foLessOrEqual,
    foIsEmpty, foNotEmpty, foIsNull, foNotNull, foIn);

  TFilterOperatorSet = set of TFilterOperator;

  // Caminho que executa o criterio. Cada caminho declara apenas os operadores que sabe traduzir.
  TFilterPath = (fpQuerySql, fpLoadedDataSet);

  TFilterMaskPolicy = record
  private
    FDefaultMask: string;
    FFullValueMask: string;
    FFragmentMask: string;
  public
    class function None: TFilterMaskPolicy; static;
    class function DateMask(const AMask: string = '!99/99/0000;1;_'): TFilterMaskPolicy; static;
    class function FromMasks(const ADefaultMask, AFullValueMask, AFragmentMask: string): TFilterMaskPolicy; static;
    function MaskFor(const AOperator: TFilterOperator): string;
    property DefaultMask: string read FDefaultMask;
    property FullValueMask: string read FFullValueMask;
    property FragmentMask: string read FFragmentMask;
  end;

  TFilterOption = record
    Code: Integer;
    Label_: string;
  end;

  TFilterOptions = TArray<TFilterOption>;

  TFilterFieldDefinition = record
    Id: string;                 // identificador estavel; nao usar o rotulo
    Label_: string;
    ValueType: TFilterFieldType;
    Operators: TFilterOperatorSet; // vazio = conjunto padrao do tipo
    MaskPolicy: TFilterMaskPolicy;
    Options: TFilterOptions;       // vazio = campo digitado
    SelectionMode: TFilterSelectionMode;
    function IsEnumerated: Boolean;
    function OptionLabel(ACode: Integer): string;
  end;

  TFilterFieldDefinitions = TArray<TFilterFieldDefinition>;

  TFilterDefinition = record
    Fields: TFilterFieldDefinitions;
    AllowAll: Boolean;
    function FieldIndex(const AId: string): Integer;
    function FindField(const AId: string; out AField: TFilterFieldDefinition): Boolean;
    function FirstFieldIndex: Integer;
  end;

function FilterField(const AId, ALabel: string; AValueType: TFilterFieldType): TFilterFieldDefinition; overload;
function FilterField(const AId, ALabel: string; AValueType: TFilterFieldType;
  const AOperators: TFilterOperatorSet): TFilterFieldDefinition; overload;
function FilterField(const AId, ALabel: string; AValueType: TFilterFieldType;
  const AOperators: TFilterOperatorSet; const AMaskPolicy: TFilterMaskPolicy): TFilterFieldDefinition; overload;
function FilterOption(ACode: Integer; const ALabel: string): TFilterOption;
function FilterEnumField(const AId, ALabel: string; const AOptions: TFilterOptions;
  ASelectionMode: TFilterSelectionMode): TFilterFieldDefinition; overload;
// O codigo e o indice do rotulo (Ord do enumerado iniciado em 0); rotulo vazio nao e oferecido.
function FilterEnumField(const AId, ALabel: string; const ALabels: array of string;
  ASelectionMode: TFilterSelectionMode; AFirstIndex: Integer = 0): TFilterFieldDefinition; overload;
function FilterDefinitionOf(const AFields: array of TFilterFieldDefinition; AAllowAll: Boolean): TFilterDefinition;

function FilterOperatorLabel(const AOperator: TFilterOperator): string;
function FilterOperatorCode(const AOperator: TFilterOperator): string;
function TryFilterOperatorFromCode(const ACode: string; out AOperator: TFilterOperator): Boolean;
function FilterOperatorArity(const AOperator: TFilterOperator): Integer;
function FilterDefaultOperators(const AValueType: TFilterFieldType): TFilterOperatorSet;
function FilterFieldOperators(const AField: TFilterFieldDefinition): TFilterOperatorSet;
function FilterPathOperators(const APath: TFilterPath; const AValueType: TFilterFieldType): TFilterOperatorSet;
function FilterPathFieldOperators(const APath: TFilterPath; const AField: TFilterFieldDefinition): TFilterOperatorSet;
function FilterDefaultOperator(const AValueType: TFilterFieldType): TFilterOperator;
function FilterFieldSupportsOperator(const AField: TFilterFieldDefinition; const AOperator: TFilterOperator): Boolean;
function FilterMaskForOperator(const AField: TFilterFieldDefinition; const AOperator: TFilterOperator): string;

implementation

uses
  System.SysUtils;

const
  TextFilterOperators: TFilterOperatorSet = [
    foEquals, foStartsWith, foContains, foEndsWith, foNotEquals,
    foIsEmpty, foNotEmpty, foIsNull, foNotNull
  ];

  NonNullFilterOperators: TFilterOperatorSet = [
    foEquals, foNotEquals, foRange, foGreaterThan, foGreaterOrEqual,
    foLessThan, foLessOrEqual, foIsEmpty, foNotEmpty
  ];

  OperatorLabels: array[TFilterOperator] of string = (
    'Igual', 'Começa', 'Contém', 'Termina com', 'Entre', 'Diferente',
    'Maior', 'Maior ou igual', 'Menor', 'Menor ou igual', 'Vazio',
    'Não vazio', 'Nulo', 'Não nulo', 'Na lista'
  );

  OperatorCodes: array[TFilterOperator] of string = (
    'equals', 'startsWith', 'contains', 'endsWith', 'range', 'notEquals',
    'greaterThan', 'greaterOrEqual', 'lessThan', 'lessOrEqual', 'isEmpty',
    'notEmpty', 'isNull', 'notNull', 'in'
  );

  OperatorArities: array[TFilterOperator] of Integer = (
    1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 0, 0, 0, 0, FilterVariableArity
  );

class function TFilterMaskPolicy.None: TFilterMaskPolicy;
begin
  Result := TFilterMaskPolicy.FromMasks('', '', '');
end;

class function TFilterMaskPolicy.DateMask(const AMask: string): TFilterMaskPolicy;
begin
  Result := TFilterMaskPolicy.FromMasks(AMask, AMask, '');
end;

class function TFilterMaskPolicy.FromMasks(const ADefaultMask,
  AFullValueMask, AFragmentMask: string): TFilterMaskPolicy;
begin
  Result.FDefaultMask := ADefaultMask;
  Result.FFullValueMask := AFullValueMask;
  Result.FFragmentMask := AFragmentMask;
end;

function TFilterMaskPolicy.MaskFor(const AOperator: TFilterOperator): string;
begin
  case AOperator of
    foStartsWith, foContains, foEndsWith:
      Result := FFragmentMask;
    foEquals, foNotEquals, foRange:
      Result := FFullValueMask;
  else
    Result := FDefaultMask;
  end;
end;

function TFilterFieldDefinition.IsEnumerated: Boolean;
begin
  Result := Length(Options) > 0;
end;

function TFilterFieldDefinition.OptionLabel(ACode: Integer): string;
var
  Option: TFilterOption;
begin
  for Option in Options do
    if Option.Code = ACode then
      Exit(Option.Label_);

  Result := '';
end;

function TFilterDefinition.FieldIndex(const AId: string): Integer;
var
  I: Integer;
begin
  if (AId = '') or (Length(Fields) = 0) then
    Exit(-1);

  for I := 0 to High(Fields) do
    if Fields[I].Id = AId then
      Exit(I);

  Result := -1;
end;

function TFilterDefinition.FindField(const AId: string; out AField: TFilterFieldDefinition): Boolean;
var
  Index: Integer;
begin
  Index := FieldIndex(AId);
  Result := Index >= 0;

  if Result then
    AField := Fields[Index]
  else
    AField := Default(TFilterFieldDefinition);
end;

function TFilterDefinition.FirstFieldIndex: Integer;
begin
  if Length(Fields) = 0 then
    Result := -1
  else
    Result := 0;
end;

function FilterField(const AId, ALabel: string; AValueType: TFilterFieldType): TFilterFieldDefinition;
begin
  Result := FilterField(AId, ALabel, AValueType, [], TFilterMaskPolicy.None);
end;

function FilterField(const AId, ALabel: string; AValueType: TFilterFieldType;
  const AOperators: TFilterOperatorSet): TFilterFieldDefinition;
begin
  Result := FilterField(AId, ALabel, AValueType, AOperators, TFilterMaskPolicy.None);
end;

function FilterField(const AId, ALabel: string; AValueType: TFilterFieldType;
  const AOperators: TFilterOperatorSet; const AMaskPolicy: TFilterMaskPolicy): TFilterFieldDefinition;
begin
  Result.Id := AId;
  Result.Label_ := ALabel;
  Result.ValueType := AValueType;
  Result.Operators := AOperators;
  Result.MaskPolicy := AMaskPolicy;
  Result.Options := nil;
  Result.SelectionMode := fsmSingle;
end;

function FilterOption(ACode: Integer; const ALabel: string): TFilterOption;
begin
  Result.Code := ACode;
  Result.Label_ := ALabel;
end;

function FilterEnumField(const AId, ALabel: string; const AOptions: TFilterOptions;
  ASelectionMode: TFilterSelectionMode): TFilterFieldDefinition;
var
  Operators: TFilterOperatorSet;
begin
  if Length(AOptions) = 0 then
    raise Exception.CreateFmt('O filtro "%s" não possui opções.', [ALabel]);

  if ASelectionMode = fsmMultiple then
    Operators := [foIn]
  else
    Operators := [foEquals];

  Result := FilterField(AId, ALabel, fftInteger, Operators);
  Result.Options := AOptions;
  Result.SelectionMode := ASelectionMode;
end;

function FilterEnumField(const AId, ALabel: string; const ALabels: array of string;
  ASelectionMode: TFilterSelectionMode; AFirstIndex: Integer): TFilterFieldDefinition;
var
  Options: TFilterOptions;
  Code: Integer;
begin
  if (AFirstIndex < 0) or (AFirstIndex > High(ALabels)) then
    raise Exception.CreateFmt('O índice inicial %d não pertence aos rótulos do filtro "%s".',
      [AFirstIndex, ALabel]);

  Options := nil;
  for Code := AFirstIndex to High(ALabels) do
    if ALabels[Code] <> '' then
      Options := Options + [FilterOption(Code, ALabels[Code])];

  Result := FilterEnumField(AId, ALabel, Options, ASelectionMode);
end;

function FilterDefinitionOf(const AFields: array of TFilterFieldDefinition; AAllowAll: Boolean): TFilterDefinition;
var
  I: Integer;
begin
  SetLength(Result.Fields, Length(AFields));
  for I := 0 to High(AFields) do
    Result.Fields[I] := AFields[I];

  Result.AllowAll := AAllowAll;
end;

function FilterOperatorLabel(const AOperator: TFilterOperator): string;
begin
  Result := OperatorLabels[AOperator];
end;

function FilterOperatorCode(const AOperator: TFilterOperator): string;
begin
  Result := OperatorCodes[AOperator];
end;

function TryFilterOperatorFromCode(const ACode: string; out AOperator: TFilterOperator): Boolean;
var
  Candidate: TFilterOperator;
  NormalizedCode: string;
begin
  NormalizedCode := Trim(ACode);
  for Candidate := Low(TFilterOperator) to High(TFilterOperator) do
    if SameText(NormalizedCode, OperatorCodes[Candidate]) then
    begin
      AOperator := Candidate;
      Exit(True);
    end;

  AOperator := Low(TFilterOperator);
  Result := False;
end;

function FilterOperatorArity(const AOperator: TFilterOperator): Integer;
begin
  Result := OperatorArities[AOperator];
end;

function FilterDefaultOperators(const AValueType: TFilterFieldType): TFilterOperatorSet;
begin
  case AValueType of
    fftString:
      Result := TextFilterOperators;
    fftInteger, fftInt64, fftCurrency, fftDate, fftDateTime:
      Result := NonNullFilterOperators;
  else
    Result := [];
  end;
end;

function TypedFilterOperators(const AValueType: TFilterFieldType): TFilterOperatorSet;
begin
  case AValueType of
    fftString:
      Result := TextFilterOperators;
    fftInteger, fftInt64, fftCurrency, fftDate, fftDateTime:
      Result := NonNullFilterOperators;
  else
    Result := [];
  end;
end;

function FilterPathOperators(const APath: TFilterPath; const AValueType: TFilterFieldType): TFilterOperatorSet;
begin
  // Os dois caminhos executam os mesmos conjuntos tipados. A restricao por tipo fisico do filtro rapido pertence ao
  // conjunto explicito montado pela grade a partir de QuickFilterOperators.
  case APath of
    fpQuerySql, fpLoadedDataSet:
      Result := TypedFilterOperators(AValueType);
  else
    Result := [];
  end;
end;

function FilterPathFieldOperators(const APath: TFilterPath; const AField: TFilterFieldDefinition): TFilterOperatorSet;
begin
  if AField.IsEnumerated then
  begin
    if APath = fpQuerySql then
      Result := AField.Operators
    else
      Result := [];
    Exit;
  end;

  Result := FilterFieldOperators(AField) * FilterPathOperators(APath, AField.ValueType);
end;

function FilterFieldOperators(const AField: TFilterFieldDefinition): TFilterOperatorSet;
begin
  if AField.Operators <> [] then
    Result := AField.Operators
  else
    Result := FilterDefaultOperators(AField.ValueType);
end;

function FilterDefaultOperator(const AValueType: TFilterFieldType): TFilterOperator;
begin
  if AValueType in [fftDate, fftDateTime] then
    Result := foRange
  else
    Result := foEquals;
end;

function FilterFieldSupportsOperator(const AField: TFilterFieldDefinition; const AOperator: TFilterOperator): Boolean;
begin
  Result := AOperator in FilterFieldOperators(AField);
end;

function FilterMaskForOperator(const AField: TFilterFieldDefinition; const AOperator: TFilterOperator): string;
var
  MaskPolicy: TFilterMaskPolicy;
begin
  MaskPolicy := AField.MaskPolicy;
  Result := MaskPolicy.MaskFor(AOperator);
end;

end.
