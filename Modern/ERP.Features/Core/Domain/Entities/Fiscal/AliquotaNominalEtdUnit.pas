unit AliquotaNominalEtdUnit;

interface

uses
  Contnrs,
  EntityBaseUnit,
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  StatusRegistroEnumUnit,
  TipoTributoEnumUnit,
  AliquotaNominalTypesUnit;

type
  AliquotaNominalEtd = class(EntityBase)
  private
    FId: string;
    FOrigem: OrigemAliquotaNominalEnum;
    FTipoTributo: TipoTributoEnum;
    FTipoAliquota: TipoAliquotaNominalEnum;
    FCodigoUfIbge: IntegerNullable;
    FCodigoMunIbge: IntegerNullable;
    FAliquota: Currency;
    FInicioVigencia: TDateTime;
    FFimVigencia: DateTimeNullable;
    FFonteOficial: string;
    FAtivo: StatusRegistroEnum;
    FRevisaoPendente: Boolean;
    FRevisadoEm: DateTimeNullable;
    FRelLogico: IntegerNullable;
    FAtualizadoEm: DateTimeNullable;
  public
    constructor Create(); overload;
    constructor Create(
      const AId: string;
      AOrigem: OrigemAliquotaNominalEnum;
      ATipoTributo: TipoTributoEnum;
      ATipoAliquota: TipoAliquotaNominalEnum;
      const ACodigoUfIbge: IntegerNullable;
      const ACodigoMunIbge: IntegerNullable;
      AAliquota: Currency;
      AInicioVigencia: TDateTime;
      const AFimVigencia: DateTimeNullable;
      const AFonteOficial: string;
      AAtivo: StatusRegistroEnum;
      ARevisaoPendente: Boolean;
      const ARevisadoEm: DateTimeNullable;
      const ARelLogico: IntegerNullable;
      const AAtualizadoEm: DateTimeNullable
    ); overload;

    function Clone(): EntityBase; override;
    function GetAuditLabel(const Additional: string = ''): string; override;
    function GetAuditKey(): string; override;
    function IsEqualTo(const Other: AliquotaNominalEtd): Boolean;
    function PrecisaRevisaoPorTempo(ADataAtual: TDateTime): Boolean;
    function PrecisaRevisao(ADataAtual: TDateTime): Boolean;

    property Id: string read FId write FId;
    property Origem: OrigemAliquotaNominalEnum read FOrigem write FOrigem;
    property TipoTributo: TipoTributoEnum read FTipoTributo write FTipoTributo;
    property TipoAliquota: TipoAliquotaNominalEnum read FTipoAliquota write FTipoAliquota;
    property CodigoUfIbge: IntegerNullable read FCodigoUfIbge write FCodigoUfIbge;
    property CodigoMunIbge: IntegerNullable read FCodigoMunIbge write FCodigoMunIbge;
    property Aliquota: Currency read FAliquota write FAliquota;
    property InicioVigencia: TDateTime read FInicioVigencia write FInicioVigencia;
    property FimVigencia: DateTimeNullable read FFimVigencia write FFimVigencia;
    property FonteOficial: string read FFonteOficial write FFonteOficial;
    property Ativo: StatusRegistroEnum read FAtivo write FAtivo;
    property RevisaoPendente: Boolean read FRevisaoPendente write FRevisaoPendente;
    property RevisadoEm: DateTimeNullable read FRevisadoEm write FRevisadoEm;
    property RelLogico: IntegerNullable read FRelLogico write FRelLogico;
    property AtualizadoEm: DateTimeNullable read FAtualizadoEm write FAtualizadoEm;
  end;

  AliquotaNominalEtdList = class(TObjectList)
  private
    function GetItem(Index: Integer): AliquotaNominalEtd;
    procedure SetItem(Index: Integer; const Value: AliquotaNominalEtd);
  public
    property Items[Index: Integer]: AliquotaNominalEtd read GetItem write SetItem; default;
  end;

implementation

uses
  AliquotaNominalConstantsUnit;

{ AliquotaNominalEtd }

constructor AliquotaNominalEtd.Create();
begin
  inherited Create;
  FOrigem := oanNaoDefinida;
  FTipoTributo := tbtUnassigned;
  FTipoAliquota := tanNaoDefinido;
  FCodigoUfIbge := IntegerNullable.NullInstance();
  FCodigoMunIbge := IntegerNullable.NullInstance();
  FFimVigencia := DateTimeNullable.NullInstance();
  FAtivo := saAtivo;
  FRevisaoPendente := False;
  FRevisadoEm := DateTimeNullable.NullInstance();
  FRelLogico := IntegerNullable.NullInstance();
  FAtualizadoEm := DateTimeNullable.NullInstance();
end;

constructor AliquotaNominalEtd.Create(
  const AId: string;
  AOrigem: OrigemAliquotaNominalEnum;
  ATipoTributo: TipoTributoEnum;
  ATipoAliquota: TipoAliquotaNominalEnum;
  const ACodigoUfIbge: IntegerNullable;
  const ACodigoMunIbge: IntegerNullable;
  AAliquota: Currency;
  AInicioVigencia: TDateTime;
  const AFimVigencia: DateTimeNullable;
  const AFonteOficial: string;
  AAtivo: StatusRegistroEnum;
  ARevisaoPendente: Boolean;
  const ARevisadoEm: DateTimeNullable;
  const ARelLogico: IntegerNullable;
  const AAtualizadoEm: DateTimeNullable
);
begin
  Create();
  FId := AId;
  FOrigem := AOrigem;
  FTipoTributo := ATipoTributo;
  FTipoAliquota := ATipoAliquota;
  FCodigoUfIbge := ACodigoUfIbge;
  FCodigoMunIbge := ACodigoMunIbge;
  FAliquota := AAliquota;
  FInicioVigencia := AInicioVigencia;
  FFimVigencia := AFimVigencia;
  FFonteOficial := AFonteOficial;
  FAtivo := AAtivo;
  FRevisaoPendente := ARevisaoPendente;
  FRevisadoEm := ARevisadoEm;
  FRelLogico := ARelLogico;
  FAtualizadoEm := AAtualizadoEm;
end;

function AliquotaNominalEtd.Clone(): EntityBase;
begin
  Result := AliquotaNominalEtd.Create(
    FId,
    FOrigem,
    FTipoTributo,
    FTipoAliquota,
    FCodigoUfIbge,
    FCodigoMunIbge,
    FAliquota,
    FInicioVigencia,
    FFimVigencia,
    FFonteOficial,
    FAtivo,
    FRevisaoPendente,
    FRevisadoEm,
    FRelLogico,
    FAtualizadoEm
  );
end;

function AliquotaNominalEtd.GetAuditKey(): string;
begin
  Result := FId;
end;

function AliquotaNominalEtd.GetAuditLabel(const Additional: string): string;
begin
  Result := 'Alíquota nominal ' + DescricaoTipoTributoAliquotaNominal(FTipoTributo) +
    ' (' + DescricaoTipoAliquotaNominal(FTipoAliquota) + ')';

  if Additional <> '' then
    Result := Result + ' ' + Additional;
end;

function AliquotaNominalEtd.IsEqualTo(const Other: AliquotaNominalEtd): Boolean;
begin
  if Other = nil then
  begin
    Result := False;
    Exit;
  end;

  Result :=
    (FId = Other.Id) and
    (FOrigem = Other.Origem) and
    (FTipoTributo = Other.TipoTributo) and
    (FTipoAliquota = Other.TipoAliquota) and
    FCodigoUfIbge.IsEqualTo(Other.CodigoUfIbge) and
    FCodigoMunIbge.IsEqualTo(Other.CodigoMunIbge) and
    (FAliquota = Other.Aliquota) and
    (FInicioVigencia = Other.InicioVigencia) and
    FFimVigencia.IsEqualTo(Other.FimVigencia) and
    (FFonteOficial = Other.FonteOficial) and
    (FAtivo = Other.Ativo) and
    (FRevisaoPendente = Other.RevisaoPendente) and
    FRevisadoEm.IsEqualTo(Other.RevisadoEm) and
    FRelLogico.IsEqualTo(Other.RelLogico) and
    FAtualizadoEm.IsEqualTo(Other.AtualizadoEm);
end;

function AliquotaNominalEtd.PrecisaRevisaoPorTempo(ADataAtual: TDateTime): Boolean;
begin
  Result := (FOrigem = oanUsuario) and
    ((not FRevisadoEm.HasValue) or
     ((Trunc(ADataAtual) - Trunc(FRevisadoEm.Value)) >= ALIQUOTA_NOMINAL_PRAZO_REVISAO_DIAS));
end;

function AliquotaNominalEtd.PrecisaRevisao(ADataAtual: TDateTime): Boolean;
begin
  Result := (FOrigem = oanUsuario) and (FRevisaoPendente or PrecisaRevisaoPorTempo(ADataAtual));
end;

{ AliquotaNominalEtdList }

function AliquotaNominalEtdList.GetItem(Index: Integer): AliquotaNominalEtd;
begin
  Result := AliquotaNominalEtd(inherited Items[Index]);
end;

procedure AliquotaNominalEtdList.SetItem(Index: Integer; const Value: AliquotaNominalEtd);
begin
  Put(Index, Value);
end;

end.
