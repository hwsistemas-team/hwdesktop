unit AtividadeSimplesRepositoryUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/atividadesimples/repository/AtividadeSimplesRepository.java
// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/repository/TipoReceitaBrutaSimplesRepository.java

interface

uses
  IDataBaseConnectionUnit,
  DateAndTimeNullableUnit,
  AtividadeSimplesCatalogoUnit,
  TipoReceitaBrutaSimplesUnit,
  IAtividadeSimplesRepositoryUnit;

type
  AtividadeSimplesRepository = class(TInterfacedObject,
    IAtividadeSimplesRepository)
  private
    FConnection: IDatabaseConnection;
  public
    constructor Create(const ADatabaseConnection: IDatabaseConnection);
    function BuscarVigentes(AData: TDateTime): AtividadeSimplesCatalogoArray;
    function BuscarVinculosTpDocVigentes(
      AData: TDateTime): VinculoTpDocAtividadeArray;
    function BuscarTipoReceitaBrutaPadrao(ATpRBSN: Integer; AData: TDateTime;
      out ATipoReceita: TipoReceitaBrutaSimples): Boolean;
    function ExisteTipoDfe(ATpDoc: Integer): Boolean;
  end;

implementation

uses
  SysUtils,
  QueryResultUnit,
  ParameterValueUnit,
  DecimalCalculoUnit,
  VocabularioRegimeSimplesEnumUnit;

function ConverterFlag(AValor: Integer): Boolean;
begin
  if AValor = 0 then
    Result := False
  else if AValor = 1 then
    Result := True
  else
    raise Exception.CreateFmt(
      'Flag inválida na carga do catálogo de atividades: %d.', [AValor]);
end;

constructor AtividadeSimplesRepository.Create(
  const ADatabaseConnection: IDatabaseConnection);
begin
  inherited Create;
  FConnection := ADatabaseConnection;
end;

function AtividadeSimplesRepository.BuscarVigentes(
  AData: TDateTime): AtividadeSimplesCatalogoArray;
var
  Consulta: QueryResult;
  Data: TDateTime;
  Total: Integer;
  Fim: DateNullable;
begin
  SetLength(Result, 0);
  Data := Trunc(AData);
  Total := 0;

  Consulta := FConnection.CreateQuery(
    'SELECT ATSN_ID, ATSN_CATIVSN, ATSN_ORDEM, ATSN_DESCRICAO, ' +
    '       ATSN_ANEXO_SEM_FATOR_R, ATSN_ANEXO_COM_FATOR_R, ' +
    '       ATSN_ROTULO, ATSN_ROTULO_CURTO, ATSN_IN_NAO_TRIBUTAVEL, ' +
    '       ATSN_INICIO_VIGENCIA, ATSN_FIM_VIGENCIA ' +
    'FROM RTC_ATIVIDADE_SIMPLES_NACIONAL ' +
    'WHERE :DATA BETWEEN ATSN_INICIO_VIGENCIA AND ' +
    '    COALESCE(ATSN_FIM_VIGENCIA, :DATA) ' +
    'ORDER BY ATSN_ORDEM ASC',
    ParametersBuilder.Create(1).ByName('DATA', Data).Build()
  );
  try
    while not Consulta.Eof do
    begin
      if Total >= Length(Result) then
        SetLength(Result, Length(Result) + 10);

      Fim := Consulta.FieldAsDateNullable('ATSN_FIM_VIGENCIA');
      if not Fim.IsNull then
        Fim := DateNullable.Create(Trunc(Fim.Value));

      Result[Total] := AtividadeSimplesCatalogo.Create(
        Consulta.FieldAsInteger('ATSN_ID'),
        Consulta.FieldAsStringNullable('ATSN_CATIVSN'),
        Consulta.FieldAsInteger('ATSN_ORDEM'),
        Consulta.FieldAsString('ATSN_DESCRICAO'),
        Consulta.FieldAsStringNullable('ATSN_ANEXO_SEM_FATOR_R'),
        Consulta.FieldAsStringNullable('ATSN_ANEXO_COM_FATOR_R'),
        Consulta.FieldAsString('ATSN_ROTULO'),
        Consulta.FieldAsString('ATSN_ROTULO_CURTO'),
        ConverterFlag(
          Consulta.FieldAsInteger('ATSN_IN_NAO_TRIBUTAVEL')),
        Trunc(Consulta.FieldAsDateTime('ATSN_INICIO_VIGENCIA')),
        Fim);

      Inc(Total);
      Consulta.Next;
    end;

    SetLength(Result, Total);
  finally
    Consulta.Free;
  end;
end;

function AtividadeSimplesRepository.BuscarVinculosTpDocVigentes(
  AData: TDateTime): VinculoTpDocAtividadeArray;
var
  Consulta: QueryResult;
  Data: TDateTime;
  Total: Integer;
begin
  SetLength(Result, 0);
  Data := Trunc(AData);
  Total := 0;

  Consulta := FConnection.CreateQuery(
    'SELECT T.TDAS_ATSN_ID, TD.TPDF_TIPO ' +
    'FROM RTC_TIPO_DFE_ATIVIDADE_SN T ' +
    'JOIN RTC_TIPO_DFE TD ON TD.TPDF_ID = T.TDAS_TPDF_ID ' +
    'WHERE :DATA BETWEEN T.TDAS_INICIO_VIGENCIA AND ' +
    '    COALESCE(T.TDAS_FIM_VIGENCIA, :DATA) ' +
    'AND :DATA BETWEEN TD.TPDF_INICIO_VIGENCIA AND ' +
    '    COALESCE(TD.TPDF_FIM_VIGENCIA, :DATA)',
    ParametersBuilder.Create(1).ByName('DATA', Data).Build()
  );
  try
    while not Consulta.Eof do
    begin
      if Total >= Length(Result) then
        SetLength(Result, Length(Result) + 10);

      Result[Total] := VinculoTpDocAtividade.Create(
        Consulta.FieldAsInteger('TDAS_ATSN_ID'),
        Consulta.FieldAsInteger('TPDF_TIPO'));

      Inc(Total);
      Consulta.Next;
    end;

    SetLength(Result, Total);
  finally
    Consulta.Free;
  end;
end;

function AtividadeSimplesRepository.BuscarTipoReceitaBrutaPadrao(
  ATpRBSN: Integer; AData: TDateTime;
  out ATipoReceita: TipoReceitaBrutaSimples): Boolean;
var
  Consulta: QueryResult;
  Data: TDateTime;
  Fim: DateNullable;
begin
  Result := False;
  Data := Trunc(AData);

  Consulta := FConnection.CreateQuery(
    'SELECT TRBS_CD, TRBS_DESCRICAO, TRBS_IN_COMPOE_RECEITA, ' +
    '       TRBS_FATOR_RECEITA, TRBS_IN_PENDENTE_SUSPENSO, ' +
    '       TRBS_IN_EXIGE_ALIQUOTA, TRBS_IN_VEDADO_NAO_TRIBUTAVEL, ' +
    '       TRBS_IN_IS_COMPOE_RECEITA, TRBS_INICIO_VIGENCIA, ' +
    '       TRBS_FIM_VIGENCIA ' +
    'FROM RTC_TIPO_RECEITA_BRUTA_SN ' +
    'WHERE TRBS_CD = :TPRBSN ' +
    'AND TRBS_VOCABULARIO_REGIME IS NULL ' +
    'AND :DATA BETWEEN TRBS_INICIO_VIGENCIA AND ' +
    '    COALESCE(TRBS_FIM_VIGENCIA, :DATA) ' +
    'ORDER BY TRBS_INICIO_VIGENCIA DESC',
    ParametersBuilder.Create(2)
      .ByName('TPRBSN', ATpRBSN)
      .ByName('DATA', Data)
      .Build()
  );
  try
    if Consulta.Eof then
      Exit;

    Fim := Consulta.FieldAsDateNullable('TRBS_FIM_VIGENCIA');
    if not Fim.IsNull then
      Fim := DateNullable.Create(Trunc(Fim.Value));

    ATipoReceita := TipoReceitaBrutaSimples.Create(
      Consulta.FieldAsInteger('TRBS_CD'),
      vrsCrt,
      False,
      Consulta.FieldAsString('TRBS_DESCRICAO'),
      ConverterFlag(
        Consulta.FieldAsInteger('TRBS_IN_COMPOE_RECEITA')),
      DecimalCalculo.DeCurrency(Consulta.FieldAsCurrency('TRBS_FATOR_RECEITA')),
      ConverterFlag(
        Consulta.FieldAsInteger('TRBS_IN_PENDENTE_SUSPENSO')),
      ConverterFlag(
        Consulta.FieldAsInteger('TRBS_IN_EXIGE_ALIQUOTA')),
      ConverterFlag(
        Consulta.FieldAsInteger('TRBS_IN_VEDADO_NAO_TRIBUTAVEL')),
      ConverterFlag(
        Consulta.FieldAsInteger('TRBS_IN_IS_COMPOE_RECEITA')),
      Trunc(Consulta.FieldAsDateTime('TRBS_INICIO_VIGENCIA')),
      Fim);
    Result := True;
  finally
    Consulta.Free;
  end;
end;

function AtividadeSimplesRepository.ExisteTipoDfe(ATpDoc: Integer): Boolean;
var
  Consulta: QueryResult;
begin
  Consulta := FConnection.CreateQuery(
    'SELECT COUNT(1) AS QTDE FROM RTC_TIPO_DFE WHERE TPDF_TIPO = :TPDOC',
    ParametersBuilder.Create(1).ByName('TPDOC', ATpDoc).Build()
  );
  try
    Result := Consulta.FieldAsInteger('QTDE') > 0;
  finally
    Consulta.Free;
  end;
end;

end.
