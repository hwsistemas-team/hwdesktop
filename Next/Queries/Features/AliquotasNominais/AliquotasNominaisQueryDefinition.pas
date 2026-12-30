unit AliquotasNominaisQueryDefinition;

interface

uses
  IDataSetReaderUnit, DatasetResultOperations, FilterCriterion, NextDatasetDefinition,
  NextQueryDefinition, DatasetColumnDefinition, ColumnLayoutPreferences,
  IDataAtualProviderUnit, AliquotaNominalTypesUnit, TipoTributoEnumUnit;

type
  // Registro escolhido na grade, copiado por valor.
  TAliquotaNominalSelecionada = record
    Id: string;
    Origem: OrigemAliquotaNominalEnum;
    TipoTributo: TipoTributoEnum;
    TipoAliquota: TipoAliquotaNominalEnum;
    Uf: string;
    Municipio: string;
    InicioVigencia: TDate;
    // Identificação legível para mensagens e auditoria.
    function Descricao: string;
    // Versão curta para a legenda da aba de alteração.
    function Titulo: string;
  end;

  TAliquotasNominaisQueryDefinition = class(TNextQueryDefinition,
    INextDatasetDefinition<TAliquotaNominalSelecionada>)
  private
    FDataAtual: IDataAtualProvider;
    function BuildColumns: TDatasetColumnDefinitions;
  protected
    procedure Configure(); override;
    function CreateQueryDefinition(const ACriteria: TFilterCriteria): TNextSegmentQueryDefinition; override;
  public
    // A data atual é lida a cada pesquisa, não na construção.
    constructor Create(AReaderFactory: ISqlDataSetReaderFactory; AOperation: IDataSetResultOperations;
      ALayoutPreferences: IColumnLayoutPreferences; ADataAtual: IDataAtualProvider);
    function TryGetSelected(out ASelected: TAliquotaNominalSelecionada): Boolean;
  end;

implementation

uses
  System.SysUtils, Data.DB, GridColumnDefinition, FilterDefinition, QueryResultUnit,
  ParameterValueUnit, QueryFilterSqlBuilder, DateAndTimeNullableUnit, DateTimeServiceUnit,
  AliquotaNominalConstantsUnit;

const
  LayoutDatasetId = 'aliquotas.nominais.ibscbs';
  FilterMarker = '/*FILTROS*/';
  HojeParameterName = 'HOJE';
  DataLimiteRevisaoParameterName = 'DATA_LIMITE_REVISAO';
  OrderSql = sLineBreak +
    'order by TIPO_TRIBUTO, TIPO_ALIQUOTA, UF_DESCRICAO, MUNICIPIO_DESCRICAO,' +
    ' INICIO_VIGENCIA desc, ORIGEM desc';

{ TAliquotaNominalSelecionada }

function TAliquotaNominalSelecionada.Descricao: string;
var
  Ente: string;
begin
  Ente := Uf;
  if Municipio <> '' then
    Ente := Municipio + ' - ' + Ente;

  Result := DescricaoTipoTributoAliquotaNominal(TipoTributo) + ' (' +
    DescricaoTipoAliquotaNominal(TipoAliquota) + ')';

  if Ente <> '' then
    Result := Result + ', ' + Ente;

  if InicioVigencia > 0 then
    Result := Result + ', início ' + DateService.ParseLocal(InicioVigencia);
end;

function TAliquotaNominalSelecionada.Titulo: string;
var
  Ente: string;
begin
  Ente := Municipio;
  if Ente = '' then
    Ente := Uf;

  Result := DescricaoTipoTributoAliquotaNominal(TipoTributo) + ' - ' + Ente;
  if InicioVigencia > 0 then
    Result := Result + ' - ' + DateService.ParseLocal(InicioVigencia);
end;

// Os literais vêm apenas das funções de descrição; nenhum valor de usuário entra na montagem do SQL.
function OrigemDisplaySql: string;
var
  Origem: OrigemAliquotaNominalEnum;
begin
  Result := 'case a.ORIGEM';
  for Origem := oanApi to oanUsuario do
    Result := Result + ' when ' + IntToStr(Ord(Origem)) + ' then ' +
      QuotedStr(DescricaoOrigemAliquotaNominal(Origem));
  Result := Result + ' end';
end;

function TributoDisplaySql: string;
var
  Tributo: TipoTributoEnum;
begin
  Result := 'case a.TIPO_TRIBUTO';
  for Tributo := tbtCBS to tbtIBSMun do
    Result := Result + ' when ' + IntToStr(Ord(Tributo)) + ' then ' +
      QuotedStr(DescricaoTipoTributoAliquotaNominal(Tributo));
  Result := Result + ' end';
end;

function TipoAliquotaDisplaySql: string;
var
  Tipo: TipoAliquotaNominalEnum;
begin
  Result := 'case a.TIPO_ALIQUOTA';
  for Tipo := tanReferencia to tanPadrao do
    Result := Result + ' when ' + IntToStr(Ord(Tipo)) + ' then ' +
      QuotedStr(DescricaoTipoAliquotaNominal(Tipo));
  Result := Result + ' end';
end;

// Situação e revisão são só exibição; a regra de revisão por prazo segue a entidade de domínio.
function AliquotasSql: string;
begin
  Result :=
    'select ID, ORIGEM, TIPO_TRIBUTO, TIPO_ALIQUOTA, ORIGEM_DESCRICAO, TRIBUTO_DESCRICAO,' + sLineBreak +
    '       TIPO_ALIQUOTA_DESCRICAO, UF_DESCRICAO, MUNICIPIO_DESCRICAO, ALIQUOTA, INICIO_VIGENCIA,' + sLineBreak +
    '       FIM_VIGENCIA, SITUACAO_VIGENCIA, SITUACAO_REVISAO, FONTE_OFICIAL' + sLineBreak +
    'from (' + sLineBreak +
    '  select base.*,' + sLineBreak +
    '         case when INICIO_VIGENCIA > HOJE then ''Futura''' + sLineBreak +
    '              when FIM_VIGENCIA < HOJE then ''Encerrada''' + sLineBreak +
    '              else ''Vigente'' end as SITUACAO_VIGENCIA,' + sLineBreak +
    '         case when ORIGEM <> ' + IntToStr(Ord(oanUsuario)) + ' then ''-''' + sLineBreak +
    '              when REVISAO_PENDENTE = 1 then ''Pendente (API)''' + sLineBreak +
    '              when REVISADO_EM is null or REVISADO_EM <= LIMITE_REVISAO then ''Pendente (Prazo)''' + sLineBreak +
    '              else ''Em dia'' end as SITUACAO_REVISAO' + sLineBreak +
    '  from (' + sLineBreak +
    '    select a.ID, a.ORIGEM, a.TIPO_TRIBUTO, a.TIPO_ALIQUOTA,' + sLineBreak +
    '           ' + OrigemDisplaySql + ' as ORIGEM_DESCRICAO,' + sLineBreak +
    '           ' + TributoDisplaySql + ' as TRIBUTO_DESCRICAO,' + sLineBreak +
    '           ' + TipoAliquotaDisplaySql + ' as TIPO_ALIQUOTA_DESCRICAO,' + sLineBreak +
    // Subconsulta escalar: ESTADOS pode ter mais de uma linha por código IBGE.
    '           case when a.CODIGO_UF_IBGE is null then ''Nacional''' + sLineBreak +
    '                else coalesce((select first 1 e.SIGLA_UF || '' - '' || e.NOME_UF from ESTADOS e' + sLineBreak +
    '                               where e.IBGE_CODIGO_UF = a.CODIGO_UF_IBGE' + sLineBreak +
    '                               order by coalesce(e.ATIVO, 1) desc, e.CODIGO_UF),' + sLineBreak +
    '                              cast(a.CODIGO_UF_IBGE as varchar(12))) end as UF_DESCRICAO,' + sLineBreak +
    '           case when a.CODIGO_MUN_IBGE is null then null' + sLineBreak +
    '                else coalesce(c.NOME_MUNICIPIO, '''') || '' ('' || a.CODIGO_MUN_IBGE || '')''' + sLineBreak +
    '           end as MUNICIPIO_DESCRICAO,' + sLineBreak +
    '           a.ALIQUOTA, cast(a.INICIO_VIGENCIA as date) as INICIO_VIGENCIA,' + sLineBreak +
    '           cast(a.FIM_VIGENCIA as date) as FIM_VIGENCIA, a.REVISAO_PENDENTE,' + sLineBreak +
    '           cast(a.REVISADO_EM as date) as REVISADO_EM, a.FONTE_OFICIAL,' + sLineBreak +
    '           cast(:' + HojeParameterName + ' as date) as HOJE,' + sLineBreak +
    '           cast(:' + DataLimiteRevisaoParameterName + ' as date) as LIMITE_REVISAO' + sLineBreak +
    '    from ALIQUOTA_NOMINAL a' + sLineBreak +
    '    left join CIDADES_IBGE c on c.CODIGO_MUN_IBGE = a.CODIGO_MUN_IBGE' + sLineBreak +
    '    where a.ATIVO = 1' + sLineBreak +
    '  ) base' + sLineBreak +
    ') q' + sLineBreak +
    'where 1 = 1' + sLineBreak +
    FilterMarker;
end;

constructor TAliquotasNominaisQueryDefinition.Create(AReaderFactory: ISqlDataSetReaderFactory;
  AOperation: IDataSetResultOperations; ALayoutPreferences: IColumnLayoutPreferences;
  ADataAtual: IDataAtualProvider);
begin
  inherited Create(AReaderFactory, AOperation, ALayoutPreferences);

  if ADataAtual = nil then
    raise Exception.Create('O provedor da data atual da consulta de Alíquotas Nominais não foi informado.');

  FDataAtual := ADataAtual;
end;

function TAliquotasNominaisQueryDefinition.BuildColumns: TDatasetColumnDefinitions;
begin
  Result := QueryColumns([
    QueryColumn('ORIGEM_DESCRICAO', 'Origem', fftString, 80, qcaDefault, gcbAlwaysVisible, '', False),
    QueryColumn('TRIBUTO_DESCRICAO', 'Tributo', fftString, 100, qcaDefault, gcbAlwaysVisible, '',
      False),
    QueryColumn('TIPO_ALIQUOTA_DESCRICAO', 'Tipo de Alíquota', fftString, 105, qcaDefault,
      gcbAlwaysVisible, '', False),
    QueryColumn('UF_DESCRICAO', 'UF', fftString, 150),
    QueryColumn('MUNICIPIO_DESCRICAO', 'Município', fftString, 210),
    QueryColumn('ALIQUOTA', 'Alíquota (%)', fftCurrency, 90, qcaRight, gcbAlwaysVisible, '#,###,##0.0000'),
    QueryColumn('INICIO_VIGENCIA', 'Início Vigência', fftDate, 100, qcaCenter, gcbAlwaysVisible),
    QueryColumn('FIM_VIGENCIA', 'Fim Vigência', fftDate, 100, qcaCenter),
    QueryColumn('SITUACAO_VIGENCIA', 'Situação Vigência', fftString, 110),
    QueryColumn('SITUACAO_REVISAO', 'Revisão', fftString, 110),
    QueryColumn('FONTE_OFICIAL', 'Fonte Oficial', fftString, 320),
    QueryColumn('ID', 'ID', fftString, 0, qcaDefault, gcbAlwaysHidden, '', False),
    QueryColumn('ORIGEM', 'Código da origem', fftInteger, 0, qcaDefault, gcbAlwaysHidden, '', False),
    QueryColumn('TIPO_TRIBUTO', 'Código do tributo', fftInteger, 0, qcaDefault, gcbAlwaysHidden, '', False),
    QueryColumn('TIPO_ALIQUOTA', 'Código do tipo', fftInteger, 0, qcaDefault, gcbAlwaysHidden, '', False)
  ]);
end;

procedure TAliquotasNominaisQueryDefinition.Configure();
var
  Columns: TDatasetColumnDefinitions;
  CamposEnumerados: TFilterFieldDefinitions;
begin
  FDatasetId := LayoutDatasetId;

  Columns := BuildColumns;
  FColumnsDef := BuildGridColumns(Columns);

  // O primeiro índice de cada vetor é o menor código gravado; as descrições são só exibição.
  CamposEnumerados := [
    FilterEnumField('ORIGEM', 'Origem', OrigemAliquotaNominalEnumDisplay, fsmMultiple,
      Ord(oanApi)),
    FilterEnumField('TIPO_TRIBUTO', 'Tributo', TipoTributoEnumDisplay, fsmMultiple, Ord(tbtCBS)),
    FilterEnumField('TIPO_ALIQUOTA', 'Tipo de Alíquota', TipoAliquotaNominalEnumDisplay,
      fsmSingle, Ord(tanReferencia))
  ];
  FFiltersDef := BuildFilterDefinition(Columns, True);
  FFiltersDef.Fields := CamposEnumerados + FFiltersDef.Fields;

  // O filtro rápido lê a coluna exibida.
  FOperation.SetEnumColumn('ORIGEM_DESCRICAO', OrigemAliquotaNominalEnumDisplay, Ord(oanApi));
  FOperation.SetEnumColumn('TRIBUTO_DESCRICAO', TipoTributoEnumDisplay, Ord(tbtCBS));
  FOperation.SetEnumColumn('TIPO_ALIQUOTA_DESCRICAO', TipoAliquotaNominalEnumDisplay,
    Ord(tanReferencia));
end;

function TAliquotasNominaisQueryDefinition.CreateQueryDefinition(
  const ACriteria: TFilterCriteria): TNextSegmentQueryDefinition;
var
  Builder: IParametersBuilder;
  Hoje: TDate;
begin
  Hoje := FDataAtual.Hoje();

  Builder := ParametersBuilder.Create(2);
  Builder.ByName(HojeParameterName, DateNullable.Create(Hoje));
  Builder.ByName(DataLimiteRevisaoParameterName,
    DateNullable.Create(Hoje - ALIQUOTA_NOMINAL_PRAZO_REVISAO_DIAS));

  Result := TQueryFilterSqlBuilder.Build(AliquotasSql, FilterMarker, FFiltersDef, ACriteria, Builder.Build);
  Result.Sql := Result.Sql + OrderSql;
end;

function TAliquotasNominaisQueryDefinition.TryGetSelected(
  out ASelected: TAliquotaNominalSelecionada): Boolean;
var
  DataSet: TDataSet;
  Consulta: QueryResult;
begin
  ASelected := Default(TAliquotaNominalSelecionada);
  Result := False;

  DataSet := GetDataSet;
  if (DataSet = nil) or (not DataSet.Active) or DataSet.IsEmpty then
    Exit;

  // A grade fornece o dataset: o wrapper apenas lê a linha corrente e não participa da posse.
  Consulta := QueryResult.Create(DataSet, '', False);
  try
    ASelected.Id := Trim(Consulta.FieldAsString('ID'));
    ASelected.Origem := OrigemAliquotaNominalDeCodigo(Consulta.FieldAsInteger('ORIGEM'));
    ASelected.TipoTributo := TipoTributoAliquotaNominalDeCodigo(Consulta.FieldAsInteger('TIPO_TRIBUTO'));
    ASelected.TipoAliquota := TipoAliquotaNominalDeCodigo(Consulta.FieldAsInteger('TIPO_ALIQUOTA'));
    ASelected.Uf := Trim(Consulta.FieldAsString('UF_DESCRICAO'));
    ASelected.Municipio := Trim(Consulta.FieldAsString('MUNICIPIO_DESCRICAO'));
    ASelected.InicioVigencia := Consulta.FieldAsDate('INICIO_VIGENCIA');
    Result := True;
  finally
    Consulta.Free;
  end;
end;

end.
