unit DatasetResultOperations;

interface

uses
  Data.DB, IDataSetReaderUnit, IDataSetSorterUnit, System.Generics.Collections,
  FilterDefinition, FilterCriterion;

type
  // Id e a identidade estavel na faixa; FieldName, Expression e Description derivam do criterio tipado quando ele e
  // aceito.
  TQuickFilterCriterion = record
    Id: Integer;
    FieldName: string;
    Criterion: TFilterCriterion;
    Expression: string;
    Description: string;
  end;

  TMarkOperation = (moMarkAll, moUnmarkAll, moInvertAll, moToggle);

  TColumnSummary = record
    Succeeded: Boolean;
    FieldName: string;
    IsNumeric: Boolean;
    RecordCount: Integer;
    Sum: Currency;
    MarkingEnabled: Boolean;
    MarkedCount: Integer;
    MarkedSum: Currency;
  end;

  IDataSetResultOperations = interface
    ['{76045AA4-FE97-4A2E-87CA-85077589168B}']
    procedure SetReader(const AReader: IDataSetReader);
    procedure SetMarkingColumn(const AMarkingColumn: string);
    procedure MarkAll();
    procedure UnmarkAll();
    procedure InverterAllMarks();
    procedure ToggleCurrentMark();
    function MarkingColumnName(): string;
    function SummarizeColumn(const AField: TField): TColumnSummary;
    // AFieldName e o campo exibido na grade; o texto do campo deve ser um dos rotulos informados.
    procedure SetEnumColumn(const AFieldName: string; const ALabels: array of string; AFirstIndex: Integer = 0);
    // Filtros rapidos sobre o mesmo conjunto ja carregado. Cada aceite e combinado com os anteriores por AND e so
    // substitui a lista apos o conjunto aceitar o filtro.
    function AddQuickFilter(const AField: TField; out AId: Integer; out AMessage: string): Boolean;
    function AddQuickFilterCriterion(const ACriterion: TFilterCriterion; out AMessage: string): Boolean;
    function UpdateQuickFilter(AId: Integer; const ACriterion: TFilterCriterion; out AMessage: string): Boolean;
    function GetQuickFilterCriterion(AId: Integer; out ACriterion: TFilterCriterion): Boolean;
    function RemoveQuickFilter(AId: Integer): Boolean;
    procedure ClearQuickFilters();
    function QuickFilterCount(): Integer;
    function QuickFilterId(AIndex: Integer): Integer;
    function QuickFilterDescription(AId: Integer): string;
    function QuickFilterActive(): Boolean;
    function QuickFilterFieldDefinition(const AField: TField): TFilterFieldDefinition;
    function TryBuildCellCriterion(const AField: TField; out ACriterion: TFilterCriterion): Boolean;
    function TryBuildEmptyCriterion(const AField: TField; out ACriterion: TFilterCriterion): Boolean;
    // Ordena o conjunto informado preservando dados, filtro, marcacoes e linha corrente. A lista vazia devolve a ordem
    // padrao da consulta e a coluna de marcacao nunca participa.
    function CanSortField(const ADataSet: TDataSet; const AFieldName: string): Boolean;
    function ApplySort(const ADataSet: TDataSet; const ASorts: TDataSetSortFields): Boolean;
  end;

  TDataSetResultOperations = class(TInterfacedObject, IDataSetResultOperations)
  private
    FReader: IDataSetReader;
    FDataSetSorter: IDataSetSorter;
    FMarkingColumn: string;
    FQuickFilters: TList<TQuickFilterCriterion>;
    FNextQuickFilterId: Integer;
    FQuickFilterDataSet: TDataSet;
    FEnumColumns: TList<TFilterFieldDefinition>;
    procedure DoMarkOperation(AOperation: TMarkOperation);
    function BuildCriterionExpression(const AField: TField;
      const ACriterion: TFilterCriterion): string;
    function BuildCriterionDescription(const AField: TField;
      const ACriterion: TFilterCriterion): string;
    function TryValidateCriterion(const ACriterion: TFilterCriterion;
      out AField: TField; out AValueType: TFilterFieldType; out AMessage: string): Boolean;
    function AddQuickFilterCriterionInternal(const ACriterion: TFilterCriterion; out AId: Integer;
      out AMessage: string): Boolean;
    function BuildCombinedFilter(const ACriteria: TList<TQuickFilterCriterion>): string;
    function TryApplyFilter(const ADataSet: TDataSet; const AFilter: string): Boolean;
    procedure SyncQuickFilterDataSet();
    function FindQuickFilterIndex(AId: Integer): Integer;
    function GetQuickFilter(const AId: Integer; out ACriterion: TQuickFilterCriterion): Boolean;
    procedure ResetQuickFilterState();
    procedure SetReader(const AReader: IDataSetReader);
    procedure SetMarkingColumn(const AMarkingColumn: string);
    function EnumColumnIndex(const AFieldName: string): Integer;
  public
    constructor Create(const ADataSetSorter: IDataSetSorter);
    destructor Destroy; override;
    procedure MarkAll();
    procedure UnmarkAll();
    procedure InverterAllMarks();
    procedure ToggleCurrentMark();
    function MarkingColumnName(): string;
    function SummarizeColumn(const AField: TField): TColumnSummary;
    procedure SetEnumColumn(const AFieldName: string; const ALabels: array of string; AFirstIndex: Integer = 0);
    function AddQuickFilter(const AField: TField; out AId: Integer; out AMessage: string): Boolean;
    function AddQuickFilterCriterion(const ACriterion: TFilterCriterion; out AMessage: string): Boolean;
    function UpdateQuickFilter(AId: Integer; const ACriterion: TFilterCriterion; out AMessage: string): Boolean;
    function GetQuickFilterCriterion(AId: Integer; out ACriterion: TFilterCriterion): Boolean;
    function RemoveQuickFilter(AId: Integer): Boolean;
    procedure ClearQuickFilters();
    function QuickFilterCount(): Integer;
    function QuickFilterId(AIndex: Integer): Integer;
    function QuickFilterDescription(AId: Integer): string;
    function QuickFilterActive(): Boolean;
    function QuickFilterFieldDefinition(const AField: TField): TFilterFieldDefinition;
    function TryBuildCellCriterion(const AField: TField; out ACriterion: TFilterCriterion): Boolean;
    function TryBuildEmptyCriterion(const AField: TField; out ACriterion: TFilterCriterion): Boolean;
    function CanSortField(const ADataSet: TDataSet; const AFieldName: string): Boolean;
    function ApplySort(const ADataSet: TDataSet; const ASorts: TDataSetSortFields): Boolean;
  end;

implementation

uses
  System.SysUtils, System.DateUtils;

type
  // A inclusao falha sem alterar os criterios ja aceitos.
  EQuickFilterValue = class(Exception);

const
  QuickFilterNoDataSetMessage = 'O conjunto de dados nao esta disponivel para o filtro rapido.';
  QuickFilterNotAppliedMessage = 'O conjunto nao aceitou o filtro informado. O filtro anterior foi mantido.';
  QuickFilterEmptyCode = Low(Integer);
  QuickFilterEmptyLabel = '(Vazio)';

// Tipos sem representacao propria usam texto e preservam o valor original.
function QuickFilterFieldTypeFor(const AField: TField): TFilterFieldType;
begin
  if AField = nil then
    Exit(fftString);

  case AField.DataType of
    ftSmallint, ftInteger, ftWord, ftAutoInc:
      Result := fftInteger;
    ftLargeint:
      Result := fftInt64;
    ftFloat, ftCurrency, ftBCD, ftExtended, ftSingle:
      Result := fftCurrency;
    ftDate:
      Result := fftDate;
    ftDateTime, ftTimeStamp:
      Result := fftDateTime;
  else
    Result := fftString;
  end;
end;

function ColumnSummaryIsNumeric(const AField: TField): Boolean;
begin
  Result := (AField <> nil) and (AField.DataType in [ftByte, ftShortint,
    ftSmallint, ftInteger, ftWord, ftAutoInc, ftLargeint, ftCurrency, ftBCD, ftFMTBcd, ftFloat, ftExtended, ftSingle]);
end;

// Tipos sem suporte confirmado no motor carregado mantem apenas a igualdade.
function QuickFilterOperators(const AField: TField): TFilterOperatorSet;
begin
  if AField = nil then
  begin
    Result := [foEquals];
    Exit;
  end;

  case AField.DataType of
    ftString, ftWideString:
      Result := [foEquals, foStartsWith, foContains, foEndsWith, foNotEquals,
        foIsEmpty, foNotEmpty, foIsNull, foNotNull];
    ftSmallint, ftInteger, ftWord, ftAutoInc, ftLargeint, ftFloat, ftCurrency, ftBCD, ftExtended, ftSingle:
      Result := [foEquals, foNotEquals, foGreaterThan, foGreaterOrEqual,
        foLessThan, foLessOrEqual, foRange, foIsEmpty, foNotEmpty];
    ftDate, ftDateTime, ftTimeStamp:
      Result := [foEquals, foNotEquals, foGreaterThan, foGreaterOrEqual,
        foLessThan, foLessOrEqual, foRange, foIsEmpty, foNotEmpty];
  else
    // Memo, booleano, hora, tipos fixos, guid, bytes e demais: o motor local so tem suporte confirmado para igualdade.
    Result := [foEquals];
  end;
end;

function TryBuildFieldValue(const AField: TField; out AValue: TFilterValue): Boolean;
var
  ValueType: TFilterFieldType;
begin
  Result := False;
  AValue := TFilterValue.Null;
  if (AField = nil) or AField.IsNull then
    Exit;

  ValueType := QuickFilterFieldTypeFor(AField);
  try
    case ValueType of
      fftString:
        begin
          if AField.DataType = ftBoolean then
            AValue := TFilterValue.FromString(BoolToStr(AField.AsBoolean, True))
          else if AField.DataType = ftTime then
            AValue := TFilterValue.FromString(FormatDateTime('hh:nn:ss', AField.AsDateTime, TFormatSettings.Invariant))
          else
            AValue := TFilterValue.FromString(AField.AsString);
        end;
      fftInteger:
        AValue := TFilterValue.FromInteger(AField.AsInteger);
      fftInt64:
        AValue := TFilterValue.FromInt64(AField.AsLargeInt);
      fftCurrency:
        AValue := TFilterValue.FromCurrency(AField.AsCurrency);
      fftDate:
        AValue := TFilterValue.FromDate(AField.AsDateTime);
      fftDateTime:
        AValue := TFilterValue.FromDateTime(AField.AsDateTime);
    else
      Exit;
    end;
  except
    // Uma conversao invalida so torna a celula inelegivel para o filtro rapido.
    Exit;
  end;

  Result := True;
end;

function TryBuildEqualityCriterion(const AField: TField; out ACriterion: TFilterCriterion): Boolean;
var
  Value: TFilterValue;
begin
  ACriterion := Default(TFilterCriterion);
  Result := TryBuildFieldValue(AField, Value);
  if not Result then
    Exit;

  ACriterion.FieldId := AField.FieldName;
  ACriterion.Operator := foEquals;
  SetLength(ACriterion.Values, 1);
  ACriterion.Values[0] := Value;
end;

function TryBuildDefaultQuickFilterCriterion(const AField: TField; out ACriterion: TFilterCriterion): Boolean;
var
  Operators: TFilterOperatorSet;
  Operator: TFilterOperator;
begin
  ACriterion := Default(TFilterCriterion);
  Result := False;
  if AField = nil then
    Exit;

  Operators := QuickFilterOperators(AField);
  Operator := FilterDefaultOperator(QuickFilterFieldTypeFor(AField));

  if not (Operator in Operators) then
    for Operator := Low(TFilterOperator) to High(TFilterOperator) do
      if Operator in Operators then
        Break;

  if not (Operator in Operators) then
    Exit;

  ACriterion.FieldId := AField.FieldName;
  ACriterion.Operator := Operator;
  ACriterion.Values := nil;
  Result := True;
end;

function QuickFilterIsTextType(const AField: TField): Boolean;
begin
  Result := (AField <> nil) and (AField.DataType in [ftString, ftWideString]);
end;

procedure CheckQuickFilterFragment(const AValue: string);
begin
  // O filtro local nao tem escape confirmado para '%' e '_', que seriam lidos como curinga; o criterio e recusado.
  if (Pos('%', AValue) > 0) or (Pos('_', AValue) > 0) then
    raise EQuickFilterValue.Create('O filtro rapido nao consegue tratar "%" ou "_" como texto literal. ' +
      'Use outro criterio ou a pesquisa SQL.');
end;

// O motor do filtro le {d ...} e {dt ...} com separadores fixos, sem depender do formato do sistema.
function QuickFilterDateLiteral(const AValue: TDateTime): string;
begin
  Result := '{d ' + FormatDateTime('yyyy-mm-dd', AValue, TFormatSettings.Invariant) + '}';
end;

function QuickFilterDateTimeLiteral(const AValue: TDateTime): string;
begin
  Result := '{dt ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', AValue, TFormatSettings.Invariant) + '}';
end;

// O valor gravado pode ter fracao de segundo; a igualdade cobre o segundo inteiro.
procedure QuickFilterSecondBounds(const AValue: TDateTime; out ALower, AUpper: string);
var
  SecondStart: TDateTime;
  Hour, Minute, Second, MilliSecond: Word;
  Year, Month, Day: Word;
begin
  DecodeDate(AValue, Year, Month, Day);
  DecodeTime(AValue, Hour, Minute, Second, MilliSecond);
  SecondStart := EncodeDate(Year, Month, Day) + EncodeTime(Hour, Minute, Second, 0);
  ALower := QuickFilterDateTimeLiteral(SecondStart);
  AUpper := QuickFilterDateTimeLiteral(IncSecond(SecondStart, 1));
end;

function QuickFilterLiteral(const AField: TField; const AValue: TFilterValue): string;
var
  ParsedTime: TDateTime;
begin
  case AField.DataType of
    ftSmallint, ftInteger, ftWord, ftAutoInc:
      Result := IntToStr(AValue.IntegerValue);
    ftLargeint:
      Result := IntToStr(AValue.Int64Value);
    ftFloat, ftCurrency, ftBCD, ftExtended, ftSingle:
      Result := FormatFloat('0.################', AValue.CurrencyValue, TFormatSettings.Invariant);
    ftDate:
      Result := QuickFilterDateLiteral(DateOf(AValue.DateTimeValue));
    ftDateTime, ftTimeStamp:
      Result := QuickFilterDateTimeLiteral(AValue.DateTimeValue);
    ftBoolean:
      if SameText(AValue.StringValue, 'True') or (AValue.StringValue = '1') then
        Result := 'True'
      else if SameText(AValue.StringValue, 'False') or (AValue.StringValue = '0') then
        Result := 'False'
      else
        raise EQuickFilterValue.Create(Format('Informe True ou False para o campo "%s".', [AField.FieldName]));
    ftTime:
      begin
        if not TryStrToTime(AValue.StringValue, ParsedTime, TFormatSettings.Invariant) then
          raise EQuickFilterValue.Create(Format(
            'Informe um horario valido (hh:nn:ss) para o campo "%s".', [AField.FieldName]));
        Result := QuotedStr(FormatDateTime('hh:nn:ss', ParsedTime, TFormatSettings.Invariant));
      end;
  else
    Result := QuotedStr(AValue.StringValue);
  end;
end;

constructor TDataSetResultOperations.Create(const ADataSetSorter: IDataSetSorter);
begin
  FDataSetSorter := ADataSetSorter;
  FQuickFilters := TList<TQuickFilterCriterion>.Create;
  FEnumColumns := TList<TFilterFieldDefinition>.Create;
  FNextQuickFilterId := 1;
end;

destructor TDataSetResultOperations.Destroy;
begin
  FQuickFilters.Free;
  FEnumColumns.Free;
  inherited;
end;

procedure TDataSetResultOperations.DoMarkOperation(AOperation: TMarkOperation);
var
  fdMark: TField;
  dts: TDataSet;
  reNo: Integer;
begin
  dts := FReader.GetDataSet;
  fdMark := dts.FieldByName(FMarkingColumn);

  case AOperation of
    moMarkAll, moUnmarkAll, moInvertAll:
      begin
        // Com o filtro rapido ativo, First..Eof percorre apenas as linhas visiveis; as linhas ocultas preservam a
        // marcacao anterior.
        reNo := dts.RecNo;
        try
          dts.First;
          while not dts.Eof do
          begin
            dts.Edit;
            case AOperation of
              moMarkAll   : fdMark.AsBoolean :=  True;
              moUnmarkAll: fdMark.AsBoolean :=  False;
              moInvertAll: fdMark.AsBoolean :=  not fdMark.AsBoolean;
            end;
            dts.Post;
            dts.Next();
          end;
        finally
          dts.RecNo := reNo;
        end;
      end;

    moToggle:
      begin
        dts.Edit;
        fdMark.AsBoolean := not fdMark.AsBoolean;
        dts.Post;
      end;
  end;
end;

function TDataSetResultOperations.BuildCombinedFilter(const ACriteria: TList<TQuickFilterCriterion>): string;
var
  I: Integer;
begin
  // Cada criterio fica entre parenteses para preservar a avaliacao de igualdade e permitir a remocao sem reconstruir os
  // demais.
  Result := '';
  for I := 0 to ACriteria.Count - 1 do
  begin
    if Result <> '' then
      Result := Result + ' and ';
    Result := Result + '(' + ACriteria[I].Expression + ')';
  end;
end;

function TDataSetResultOperations.TryApplyFilter(const ADataSet: TDataSet; const AFilter: string): Boolean;
var
  PreviousFilter: string;
  PreviousFiltered: Boolean;
begin
  Result := False;
  if ADataSet = nil then
    Exit;

  PreviousFilter := ADataSet.Filter;
  PreviousFiltered := ADataSet.Filtered;
  try
    ADataSet.Filtered := False;
    ADataSet.Filter := AFilter;
    if AFilter <> '' then
      ADataSet.Filtered := True;
    Result := True;
  except
    // O conjunto nao aceitou o filtro: restaura exatamente o estado anterior antes de o chamador decidir manter a lista
    // ja aceita.
    try
      ADataSet.Filtered := False;
      ADataSet.Filter := PreviousFilter;
      ADataSet.Filtered := PreviousFiltered;
    except
      // A restauracao e a melhor possivel; a lista anterior continua valida.
    end;
    Result := False;
  end;
end;

procedure TDataSetResultOperations.SyncQuickFilterDataSet;
var
  dts: TDataSet;
begin
  if FReader = nil then
    dts := nil
  else
    dts := FReader.GetDataSet;

  // Os criterios pertencem ao conjunto em que foram aceitos: um conjunto novo comeca sem criterios e sem reaproveitar
  // identificadores.
  if dts <> FQuickFilterDataSet then
  begin
    FQuickFilters.Clear;
    FNextQuickFilterId := 1;
    FQuickFilterDataSet := dts;
  end;
end;

function TDataSetResultOperations.FindQuickFilterIndex(AId: Integer): Integer;
var
  I: Integer;
begin
  for I := 0 to FQuickFilters.Count - 1 do
    if FQuickFilters[I].Id = AId then
      Exit(I);
  Result := -1;
end;

function TDataSetResultOperations.EnumColumnIndex(const AFieldName: string): Integer;
var
  I: Integer;
begin
  for I := 0 to FEnumColumns.Count - 1 do
    if SameText(FEnumColumns[I].Id, AFieldName) then
      Exit(I);
  Result := -1;
end;

function TDataSetResultOperations.GetQuickFilter(const AId: Integer; out ACriterion: TQuickFilterCriterion): Boolean;
var
  Index: Integer;
begin
  Index := FindQuickFilterIndex(AId);
  Result := Index >= 0;
  if Result then
    ACriterion := FQuickFilters[Index]
  else
    ACriterion := Default(TQuickFilterCriterion);
end;

procedure TDataSetResultOperations.SetEnumColumn(const AFieldName: string; const ALabels: array of string;
  AFirstIndex: Integer);
var
  Definition: TFilterFieldDefinition;
  Index: Integer;
begin
  Definition := FilterEnumField(AFieldName, '', ALabels, fsmMultiple, AFirstIndex);
  Definition.Options := Definition.Options + [FilterOption(QuickFilterEmptyCode, QuickFilterEmptyLabel)];

  Index := EnumColumnIndex(AFieldName);
  if Index >= 0 then
    FEnumColumns[Index] := Definition
  else
    FEnumColumns.Add(Definition);
end;

function TDataSetResultOperations.QuickFilterFieldDefinition(const AField: TField): TFilterFieldDefinition;
var
  Index: Integer;
begin
  Result := Default(TFilterFieldDefinition);
  if AField = nil then
    Exit;

  Index := EnumColumnIndex(AField.FieldName);
  if Index >= 0 then
  begin
    Result := FEnumColumns[Index];
    Result.Label_ := AField.DisplayLabel;
    Exit;
  end;

  Result := FilterField(AField.FieldName, AField.DisplayLabel, QuickFilterFieldTypeFor(AField),
    QuickFilterOperators(AField));
end;

function TDataSetResultOperations.TryBuildCellCriterion(const AField: TField;
  out ACriterion: TFilterCriterion): Boolean;
var
  FieldDefinition: TFilterFieldDefinition;
  CellText: string;
  Option: TFilterOption;
begin
  ACriterion := Default(TFilterCriterion);
  if AField = nil then
    Exit(False);

  FieldDefinition := QuickFilterFieldDefinition(AField);
  if not FieldDefinition.IsEnumerated then
    Exit(TryBuildEqualityCriterion(AField, ACriterion));

  CellText := AField.DisplayText;
  if AField.IsNull or (CellText = '') then
  begin
    ACriterion.FieldId := AField.FieldName;
    ACriterion.Operator := foIn;
    ACriterion.Values := [TFilterValue.FromInteger(QuickFilterEmptyCode)];
    Exit(True);
  end;

  for Option in FieldDefinition.Options do
    if Option.Label_ = CellText then
    begin
      ACriterion.FieldId := AField.FieldName;
      ACriterion.Operator := foIn;
      ACriterion.Values := [TFilterValue.FromInteger(Option.Code)];
      Exit(True);
    end;

  Result := False;
end;

function TDataSetResultOperations.TryBuildEmptyCriterion(const AField: TField;
  out ACriterion: TFilterCriterion): Boolean;
var
  FieldDefinition: TFilterFieldDefinition;
begin
  ACriterion := Default(TFilterCriterion);
  if AField = nil then
    Exit(False);

  FieldDefinition := QuickFilterFieldDefinition(AField);
  if not FieldDefinition.IsEnumerated then
    Exit(TryBuildDefaultQuickFilterCriterion(AField, ACriterion));

  ACriterion.FieldId := AField.FieldName;
  ACriterion.Operator := foIn;
  Result := True;
end;

function TDataSetResultOperations.TryValidateCriterion(const ACriterion: TFilterCriterion; out AField: TField;
  out AValueType: TFilterFieldType; out AMessage: string): Boolean;
var
  Definition: TFilterDefinition;
  FieldDefinition: TFilterFieldDefinition;
begin
  Result := False;
  AField := nil;
  AValueType := fftString;
  AMessage := '';

  if (FReader = nil) or (FReader.GetDataSet = nil) or (not FReader.GetDataSet.Active) then
  begin
    AMessage := QuickFilterNoDataSetMessage;
    Exit;
  end;

  if Trim(ACriterion.FieldId) = '' then
  begin
    AMessage := 'Campo de filtro nao informado.';
    Exit;
  end;

  AField := FReader.GetDataSet.FindField(ACriterion.FieldId);
  if AField = nil then
  begin
    AMessage := Format('O campo "%s" nao pertence ao conjunto atual.', [ACriterion.FieldId]);
    Exit;
  end;

  FieldDefinition := QuickFilterFieldDefinition(AField);
  AValueType := FieldDefinition.ValueType;

  // A definicao de um campo reproduz o conjunto efetivo do modal para a validacao comum.
  Definition := FilterDefinitionOf([FieldDefinition], False);

  Result := ValidateFilterCriterion(ACriterion, Definition, fpLoadedDataSet, AMessage);
end;

function TDataSetResultOperations.BuildCriterionExpression(const AField: TField;
  const ACriterion: TFilterCriterion): string;
var
  ValidatedField: TField;
  ValueType: TFilterFieldType;
  ValidationMessage: string;
  Fragment: string;
  FieldDefinition: TFilterFieldDefinition;
  Labels: string;
  LowerBound: string;
  UpperBound: string;
  EmptySelected: Boolean;
  Code: Integer;
  I: Integer;
begin
  ValidatedField := AField;
  if not TryValidateCriterion(ACriterion, ValidatedField, ValueType, ValidationMessage) then
    raise EQuickFilterValue.Create(ValidationMessage);

  // Vazio/Nao vazio e a negacao do intervalo de segundo levam parenteses proprios por conterem OR.
  case ACriterion.Operator of
    foEquals:
      if ValidatedField.DataType in [ftDateTime, ftTimeStamp] then
      begin
        QuickFilterSecondBounds(ACriterion.Values[0].DateTimeValue, LowerBound, UpperBound);
        Result := Format('%s >= %s and %s < %s', [ACriterion.FieldId, LowerBound, ACriterion.FieldId, UpperBound]);
      end
      else
        Result := Format('%s = %s', [ACriterion.FieldId, QuickFilterLiteral(ValidatedField, ACriterion.Values[0])]);
    foNotEquals:
      if ValidatedField.DataType in [ftDateTime, ftTimeStamp] then
      begin
        QuickFilterSecondBounds(ACriterion.Values[0].DateTimeValue, LowerBound, UpperBound);
        Result := Format('(%s < %s or %s >= %s)', [ACriterion.FieldId, LowerBound, ACriterion.FieldId, UpperBound]);
      end
      else
        Result := Format('%s <> %s', [ACriterion.FieldId, QuickFilterLiteral(ValidatedField, ACriterion.Values[0])]);
    foGreaterThan:
      Result := Format('%s > %s', [ACriterion.FieldId, QuickFilterLiteral(ValidatedField, ACriterion.Values[0])]);
    foGreaterOrEqual:
      Result := Format('%s >= %s', [ACriterion.FieldId, QuickFilterLiteral(ValidatedField, ACriterion.Values[0])]);
    foLessThan:
      Result := Format('%s < %s', [ACriterion.FieldId, QuickFilterLiteral(ValidatedField, ACriterion.Values[0])]);
    foLessOrEqual:
      Result := Format('%s <= %s', [ACriterion.FieldId, QuickFilterLiteral(ValidatedField, ACriterion.Values[0])]);
    foStartsWith, foContains, foEndsWith:
      begin
        Fragment := ACriterion.Values[0].StringValue;
        CheckQuickFilterFragment(Fragment);
        case ACriterion.Operator of
          foStartsWith:
            Fragment := Fragment + '%';
          foContains:
            Fragment := '%' + Fragment + '%';
        else
          Fragment := '%' + Fragment;
        end;
        Result := Format('%s like %s', [ACriterion.FieldId, QuotedStr(Fragment)]);
      end;
    foRange:
      if ValueType in [fftDate, fftDateTime] then
        Result := Format('%s >= %s and %s < %s', [
          ACriterion.FieldId,
          QuickFilterDateLiteral(DateOf(ACriterion.Values[0].DateTimeValue)),
          ACriterion.FieldId,
          QuickFilterDateLiteral(DateOf(ACriterion.Values[1].DateTimeValue) + 1)])
      else
        Result := Format('%s >= %s and %s <= %s', [
          ACriterion.FieldId,
          QuickFilterLiteral(ValidatedField, ACriterion.Values[0]),
          ACriterion.FieldId,
          QuickFilterLiteral(ValidatedField, ACriterion.Values[1])]);
    foIsEmpty:
      if QuickFilterIsTextType(ValidatedField) then
        Result := Format('(%s is null or %s = %s)', [ACriterion.FieldId, ACriterion.FieldId, QuotedStr('')])
      else
        Result := Format('%s is null', [ACriterion.FieldId]);
    foNotEmpty:
      if QuickFilterIsTextType(ValidatedField) then
        Result := Format('not (%s is null or %s = %s)', [ACriterion.FieldId, ACriterion.FieldId, QuotedStr('')])
      else
        Result := Format('%s is not null', [ACriterion.FieldId]);
    foIsNull:
      Result := Format('%s is null', [ACriterion.FieldId]);
    foNotNull:
      Result := Format('%s is not null', [ACriterion.FieldId]);
    foIn:
      begin
        FieldDefinition := QuickFilterFieldDefinition(ValidatedField);
        Labels := '';
        EmptySelected := False;
        for I := 0 to High(ACriterion.Values) do
        begin
          Code := ACriterion.Values[I].IntegerValue;
          if Code = QuickFilterEmptyCode then
            EmptySelected := True
          else
          begin
            if Labels <> '' then
              Labels := Labels + ', ';
            Labels := Labels + QuotedStr(FieldDefinition.OptionLabel(Code));
          end;
        end;

        Result := '';
        if Labels <> '' then
          Result := Format('%s in (%s)', [ACriterion.FieldId, Labels]);
        if EmptySelected then
        begin
          if Result <> '' then
            Result := Format('%s or %s is null or %s = %s',
              [Result, ACriterion.FieldId, ACriterion.FieldId, QuotedStr('')])
          else
            Result := Format('%s is null or %s = %s',
              [ACriterion.FieldId, ACriterion.FieldId, QuotedStr('')]);
        end;
      end;
  else
    raise EQuickFilterValue.Create('O criterio informado nao pode ser aplicado ao conjunto.');
  end;

  // O filtro local compara nulo como menor que qualquer valor; em data, Diferente, Menor e Menor ou igual excluem a
  // linha sem valor explicitamente.
  if (ACriterion.Operator in [foNotEquals, foLessThan, foLessOrEqual]) and
    (ValidatedField.DataType in [ftDate, ftDateTime, ftTimeStamp]) then
    Result := Format('%s is not null and %s', [ACriterion.FieldId, Result]);
end;

function TDataSetResultOperations.BuildCriterionDescription(const AField: TField;
  const ACriterion: TFilterCriterion): string;
var
  ValidatedField: TField;
  ValueType: TFilterFieldType;
  ValidationMessage: string;
  CaptionText: string;
  OperatorText: string;
  Definition: TFilterFieldDefinition;
begin
  ValidatedField := AField;
  if not TryValidateCriterion(ACriterion, ValidatedField, ValueType, ValidationMessage) then
    raise EQuickFilterValue.Create(ValidationMessage);

  CaptionText := Trim(ValidatedField.DisplayLabel);
  if CaptionText = '' then
    CaptionText := ACriterion.FieldId;

  // O operador de lista tem aridade variavel e descricao propria.
  if ACriterion.Operator = foIn then
  begin
    Definition := QuickFilterFieldDefinition(ValidatedField);
    if Length(ACriterion.Values) = 1 then
      Result := Format('%s = %s', [CaptionText, FilterCriterionValuesText(ACriterion, Definition)])
    else
      Result := Format('%s na lista %s', [CaptionText, FilterCriterionValuesText(ACriterion, Definition)]);
    Exit;
  end;

  OperatorText := LowerCase(FilterOperatorLabel(ACriterion.Operator));

  // Aridade 0 nao exibe valor residual; igualdade mantem a forma curta do comando direto; as demais mostram rotulo e
  // limites.
  case FilterOperatorArity(ACriterion.Operator) of
    0:
      Result := Format('%s %s', [CaptionText, OperatorText]);
    1:
      if ACriterion.Operator = foEquals then
        Result := Format('%s = %s', [CaptionText, ACriterion.Values[0].DisplayText])
      else
        Result := Format('%s %s %s', [CaptionText, OperatorText, ACriterion.Values[0].DisplayText]);
  else
    Result := Format('%s %s %s e %s', [CaptionText, OperatorText,
      ACriterion.Values[0].DisplayText, ACriterion.Values[1].DisplayText]);
  end;
end;

function TDataSetResultOperations.AddQuickFilterCriterionInternal(const ACriterion: TFilterCriterion; out AId: Integer;
  out AMessage: string): Boolean;
var
  dts: TDataSet;
  Candidate: TList<TQuickFilterCriterion>;
  NewCriterion: TQuickFilterCriterion;
  NewFilter: string;
  NewDescription: string;
  DataField: TField;
  ValueType: TFilterFieldType;
  ValidationMessage: string;
  I: Integer;
begin
  Result := False;
  AId := 0;
  AMessage := '';

  SyncQuickFilterDataSet();
  if FReader = nil then
  begin
    AMessage := QuickFilterNoDataSetMessage;
    Exit;
  end;

  dts := FReader.GetDataSet;
  if (dts = nil) or (not dts.Active) then
  begin
    AMessage := QuickFilterNoDataSetMessage;
    Exit;
  end;

  // A expressao e a descricao sao validadas antes de alterar o conjunto. Uma falha mantem os criterios anteriores ou a
  // ausencia de filtro.
  try
    if not TryValidateCriterion(ACriterion, DataField, ValueType, ValidationMessage) then
      raise EQuickFilterValue.Create(ValidationMessage);

    NewFilter := BuildCriterionExpression(DataField, ACriterion);
    NewDescription := BuildCriterionDescription(DataField, ACriterion);
  except
    on E: EQuickFilterValue do
    begin
      AMessage := E.Message;
      Exit;
    end;
  end;

  // A duplicidade usa igualdade tipada, nao o texto exibido.
  for I := 0 to FQuickFilters.Count - 1 do
    if SameFilterCriterion(FQuickFilters[I].Criterion, ACriterion) then
    begin
      AMessage := 'Este filtro ja esta aplicado.';
      Exit;
    end;

  NewCriterion.Id := FNextQuickFilterId;
  NewCriterion.FieldName := ACriterion.FieldId;
  NewCriterion.Criterion := CloneFilterCriterion(ACriterion);
  NewCriterion.Expression := NewFilter;
  NewCriterion.Description := NewDescription;

  Candidate := TList<TQuickFilterCriterion>.Create;
  try
    for I := 0 to FQuickFilters.Count - 1 do
      Candidate.Add(FQuickFilters[I]);
    Candidate.Add(NewCriterion);

    // A lista candidata so substitui a atual depois de o conjunto aceitar o filtro combinado. Marcacao e linha corrente
    // nao sao alteradas.
    if not TryApplyFilter(dts, BuildCombinedFilter(Candidate)) then
    begin
      AMessage := QuickFilterNotAppliedMessage;
      Exit;
    end;

    FQuickFilters.Clear;
    for I := 0 to Candidate.Count - 1 do
      FQuickFilters.Add(Candidate[I]);
    Inc(FNextQuickFilterId);
    FQuickFilterDataSet := dts;
    AId := NewCriterion.Id;
    Result := True;
  finally
    Candidate.Free;
  end;
end;

function TDataSetResultOperations.AddQuickFilter(const AField: TField; out AId: Integer; out AMessage: string): Boolean;
var
  Criterion: TFilterCriterion;
begin
  AId := 0;
  AMessage := '';
  if not TryBuildCellCriterion(AField, Criterion) then
  begin
    AMessage := 'O valor da celula nao pode ser usado no filtro rapido.';
    Exit(False);
  end;

  Result := AddQuickFilterCriterionInternal(Criterion, AId, AMessage);
end;

function TDataSetResultOperations.AddQuickFilterCriterion(
  const ACriterion: TFilterCriterion; out AMessage: string): Boolean;
var
  AId: Integer;
begin
  Result := AddQuickFilterCriterionInternal(ACriterion, AId, AMessage);
end;

function TDataSetResultOperations.UpdateQuickFilter(AId: Integer;
  const ACriterion: TFilterCriterion; out AMessage: string): Boolean;
var
  dts: TDataSet;
  Candidate: TList<TQuickFilterCriterion>;
  Updated: TQuickFilterCriterion;
  NewFilter: string;
  NewDescription: string;
  DataField: TField;
  ValueType: TFilterFieldType;
  ValidationMessage: string;
  Index: Integer;
  I: Integer;
begin
  Result := False;
  AMessage := '';
  SyncQuickFilterDataSet();
  if FReader = nil then
  begin
    AMessage := QuickFilterNoDataSetMessage;
    Exit;
  end;

  dts := FReader.GetDataSet;
  if (dts = nil) or (not dts.Active) then
  begin
    AMessage := QuickFilterNoDataSetMessage;
    Exit;
  end;

  Index := FindQuickFilterIndex(AId);
  if Index < 0 then
    Exit;

  // A alteracao constroi uma lista candidata na mesma posicao. Qualquer falha preserva a lista e o filtro anteriores.
  try
    if not TryValidateCriterion(ACriterion, DataField, ValueType, ValidationMessage) then
      raise EQuickFilterValue.Create(ValidationMessage);

    NewFilter := BuildCriterionExpression(DataField, ACriterion);
    NewDescription := BuildCriterionDescription(DataField, ACriterion);
  except
    on E: EQuickFilterValue do
    begin
      AMessage := E.Message;
      Exit;
    end;
  end;

  // Duplicidade contra os demais criterios; o proprio id nao participa.
  for I := 0 to FQuickFilters.Count - 1 do
    if (FQuickFilters[I].Id <> AId) and SameFilterCriterion(FQuickFilters[I].Criterion, ACriterion) then
    begin
      AMessage := 'Ja existe outro filtro com estes valores.';
      Exit;
    end;

  Updated := FQuickFilters[Index];
  Updated.FieldName := ACriterion.FieldId;
  Updated.Criterion := CloneFilterCriterion(ACriterion);
  Updated.Expression := NewFilter;
  Updated.Description := NewDescription;

  Candidate := TList<TQuickFilterCriterion>.Create;
  try
    for I := 0 to FQuickFilters.Count - 1 do
      if I = Index then
        Candidate.Add(Updated)
      else
        Candidate.Add(FQuickFilters[I]);

    if not TryApplyFilter(dts, BuildCombinedFilter(Candidate)) then
    begin
      AMessage := QuickFilterNotAppliedMessage;
      Exit;
    end;

    FQuickFilters.Clear;
    for I := 0 to Candidate.Count - 1 do
      FQuickFilters.Add(Candidate[I]);
    FQuickFilterDataSet := dts;
    Result := True;
  finally
    Candidate.Free;
  end;
end;

function TDataSetResultOperations.GetQuickFilterCriterion(AId: Integer; out ACriterion: TFilterCriterion): Boolean;
var
  Index: Integer;
begin
  SyncQuickFilterDataSet();
  Index := FindQuickFilterIndex(AId);
  Result := Index >= 0;
  if Result then
    ACriterion := CloneFilterCriterion(FQuickFilters[Index].Criterion)
  else
    ACriterion := Default(TFilterCriterion);
end;

function TDataSetResultOperations.RemoveQuickFilter(AId: Integer): Boolean;
var
  dts: TDataSet;
  Candidate: TList<TQuickFilterCriterion>;
  I: Integer;
begin
  Result := False;
  SyncQuickFilterDataSet();
  if FReader = nil then
    Exit;

  dts := FReader.GetDataSet;
  if (dts = nil) or (not dts.Active) then
    Exit;

  if FindQuickFilterIndex(AId) < 0 then
    Exit;

  Candidate := TList<TQuickFilterCriterion>.Create;
  try
    for I := 0 to FQuickFilters.Count - 1 do
      if FQuickFilters[I].Id <> AId then
        Candidate.Add(FQuickFilters[I]);

    // Aplicar a lista restante sem aceite deixa intacta a lista e o filtro anteriores.
    if not TryApplyFilter(dts, BuildCombinedFilter(Candidate)) then
      Exit;

    FQuickFilters.Clear;
    for I := 0 to Candidate.Count - 1 do
      FQuickFilters.Add(Candidate[I]);
    FQuickFilterDataSet := dts;
    if FQuickFilters.Count = 0 then
      FNextQuickFilterId := 1;
    Result := True;
  finally
    Candidate.Free;
  end;
end;

procedure TDataSetResultOperations.ClearQuickFilters;
var
  dts: TDataSet;
begin
  SyncQuickFilterDataSet();
  if FReader = nil then
    dts := nil
  else
    dts := FReader.GetDataSet;

  if dts <> nil then
  begin
    dts.Filtered := False;
    dts.Filter := '';
  end;

  // Somente o filtro rapido e retirado; as marcacoes existentes permanecem.
  ResetQuickFilterState();
  FQuickFilterDataSet := dts;
end;

function TDataSetResultOperations.QuickFilterCount(): Integer;
begin
  SyncQuickFilterDataSet();
  Result := FQuickFilters.Count;
end;

function TDataSetResultOperations.QuickFilterId(AIndex: Integer): Integer;
begin
  SyncQuickFilterDataSet();
  if (AIndex < 0) or (AIndex >= FQuickFilters.Count) then
    Exit(0);
  Result := FQuickFilters[AIndex].Id;
end;

function TDataSetResultOperations.QuickFilterDescription(AId: Integer): string;
var
  Criterion: TQuickFilterCriterion;
begin
  SyncQuickFilterDataSet();
  if GetQuickFilter(AId, Criterion) then
    Result := Criterion.Description
  else
    Result := '';
end;

function TDataSetResultOperations.QuickFilterActive(): Boolean;
begin
  SyncQuickFilterDataSet();
  Result := (FQuickFilters.Count > 0) and (FQuickFilterDataSet <> nil);
end;

procedure TDataSetResultOperations.ResetQuickFilterState;
begin
  FQuickFilters.Clear;
  FNextQuickFilterId := 1;
  FQuickFilterDataSet := nil;
end;

procedure TDataSetResultOperations.SetReader(const AReader: IDataSetReader);
begin
  FReader := AReader;
end;

procedure TDataSetResultOperations.SetMarkingColumn(const AMarkingColumn: string);
begin
  FMarkingColumn := AMarkingColumn;
end;

procedure TDataSetResultOperations.InverterAllMarks;
begin
  DoMarkOperation(moInvertAll);
end;

procedure TDataSetResultOperations.MarkAll;
begin
  DoMarkOperation(moMarkAll);
end;

function TDataSetResultOperations.MarkingColumnName: string;
begin
  Result := FMarkingColumn;
end;

function TDataSetResultOperations.SummarizeColumn(const AField: TField): TColumnSummary;
var
  dts: TDataSet;
  DataField: TField;
  MarkField: TField;
  Bookmark: TBookmark;
  ControlsDisabled: Boolean;
begin
  Result := Default(TColumnSummary);
  if AField = nil then
    Exit;

  dts := AField.DataSet;
  if (dts = nil) or (not dts.Active) or (dts.State <> dsBrowse) then
    Exit;

  DataField := dts.FindField(AField.FieldName);
  if (DataField = nil) or (DataField <> AField) then
    Exit;

  Result.Succeeded := True;
  Result.FieldName := DataField.FieldName;
  Result.IsNumeric := ColumnSummaryIsNumeric(DataField);
  MarkField := nil;
  if FMarkingColumn <> '' then
    MarkField := dts.FindField(FMarkingColumn);
  Result.MarkingEnabled := MarkField <> nil;

  Bookmark := nil;
  ControlsDisabled := False;
  try
    dts.DisableControls;
    ControlsDisabled := True;
    if not dts.IsEmpty then
      Bookmark := dts.Bookmark;

    dts.First;
    while not dts.Eof do
    begin
      Inc(Result.RecordCount);
      if Result.IsNumeric and (not DataField.IsNull) then
        Result.Sum := Result.Sum + DataField.AsCurrency;

      if Result.MarkingEnabled and (not MarkField.IsNull) and MarkField.AsBoolean then
      begin
        Inc(Result.MarkedCount);
        if Result.IsNumeric and (not DataField.IsNull) then
          Result.MarkedSum := Result.MarkedSum + DataField.AsCurrency;
      end;

      dts.Next;
    end;
  finally
    try
      if (Bookmark <> nil) and dts.BookmarkValid(Bookmark) then
        dts.GotoBookmark(Bookmark);
    finally
      try
        if Bookmark <> nil then
          dts.FreeBookmark(Bookmark);
      finally
        if ControlsDisabled then
          dts.EnableControls;
      end;
    end;
  end;
end;

function TDataSetResultOperations.CanSortField(const ADataSet: TDataSet; const AFieldName: string): Boolean;
begin
  // A coluna de marcacao controla apenas os comandos de selecao e nunca e elegivel para ordenacao, mesmo que o conjunto
  // aceitasse o campo.
  if (FMarkingColumn <> '') and SameText(Trim(AFieldName), FMarkingColumn) then
    Exit(False);

  Result := (FDataSetSorter <> nil) and FDataSetSorter.CanSort(ADataSet, AFieldName);
end;

function TDataSetResultOperations.ApplySort(const ADataSet: TDataSet; const ASorts: TDataSetSortFields): Boolean;
var
  I: Integer;
begin
  for I := 0 to High(ASorts) do
    if (FMarkingColumn <> '') and SameText(Trim(ASorts[I].FieldName), FMarkingColumn) then
      Exit(False);

  if FDataSetSorter = nil then
    Exit(False);

  Result := FDataSetSorter.ApplySort(ADataSet, ASorts);
end;

procedure TDataSetResultOperations.ToggleCurrentMark;
begin
  DoMarkOperation(moToggle);
end;

procedure TDataSetResultOperations.UnmarkAll;
begin
  DoMarkOperation(moUnmarkAll);
end;

end.
