unit RegimesSimplesNacionalQueryDefinition;

interface

uses
  FilterCriterion, NextDatasetDefinition, NextQueryDefinition, DatasetColumnDefinition,
  IDataSetReaderUnit, DatasetResultOperations, ColumnLayoutPreferences,
  ISessionContextUnit, IDataAtualProviderUnit, DateAndTimeNullableUnit, RegimeSimplesTypesUnit;

type
  // Vigência escolhida na grade, copiada por valor: nenhum objeto precisa ser liberado pela tela ou pelo apresentador.
  TRegimeSimplesSelecionado = record
    Id: string;
    Regime: RegimeApuracaoSimples;
    TpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
    InicioVigencia: TDate;
    FimVigencia: DateNullable;
  end;

  TRegimesSimplesNacionalQueryDefinition = class(TNextQueryDefinition,
    INextDatasetDefinition<TRegimeSimplesSelecionado>)
  private
    FSession: ISessionContext;
    FDataAtual: IDataAtualProvider;
    function BuildColumns: TDatasetColumnDefinitions;
  protected
    procedure Configure(); override;
    function CreateQueryDefinition(const ACriteria: TFilterCriteria): TNextSegmentQueryDefinition; override;
  public
    // A empresa da sessão e a data atual são lidas a cada pesquisa, não na construção.
    constructor Create(AReaderFactory: ISqlDataSetReaderFactory; AOperation: IDataSetResultOperations;
      ALayoutPreferences: IColumnLayoutPreferences; ASession: ISessionContext; ADataAtual: IDataAtualProvider);
    function TryGetSelected(out ASelected: TRegimeSimplesSelecionado): Boolean;
  end;

implementation

uses
  System.SysUtils, Data.DB, GridColumnDefinition, FilterDefinition, QueryResultUnit,
  ParameterValueUnit, QueryFilterSqlBuilder;

const
  LayoutDatasetId = 'simples.nacional.regimes';
  FilterMarker = '/*FILTROS*/';
  EmpresaParameterName = 'EMPRESA';
  HojeParameterName = 'HOJE';
  OrderSql = sLineBreak + 'order by DATA_INI_VIGENCIA desc';

// Os literais vêm apenas da função de descrição; nenhum valor de usuário entra na montagem do SQL.
function RegimeDisplaySql: string;
var
  Regime: RegimeApuracaoSimples;
begin
  Result := 'case REGIME';
  for Regime := rasIbsCbsNoDAS to rasAmbosRegulares do
    Result := Result + ' when ' + IntToStr(RegimeApuracaoSimplesCodigo(Regime)) + ' then ' +
      QuotedStr(RegimeApuracaoSimplesDescricao(Regime));
  Result := Result + ' end';
end;

function TpRegimeDisplaySql: string;
var
  TipoRegime: TipoRegimeIbsCbsSimples;
begin
  Result := 'case TP_REGIME_IBSCBS';
  for TipoRegime := trisSnRegimeRegular to trisPendenteRegimeRegular do
    Result := Result + ' when ' + IntToStr(TipoRegimeIbsCbsSimplesCodigo(TipoRegime)) + ' then ' +
      QuotedStr(TipoRegimeIbsCbsSimplesDescricao(TipoRegime));
  Result := Result + ' end';
end;

// A situação é só exibição; as decisões de edição e exclusão vêm do Service de domínio.
function RegimesSql: string;
begin
  Result := 'select ID, DATA_INI_VIGENCIA, DATA_FIM_VIGENCIA, REGIME, TP_REGIME_IBSCBS,' + sLineBreak +
    '       REGIME_DESCRICAO, TP_REGIME_IBSCBS_DESCRICAO, SITUACAO,' + sLineBreak +
    '       DATA_CADASTRO, DATA_ALTERACAO' + sLineBreak +
    'from (' + sLineBreak +
    '  select ID, DATA_INI_VIGENCIA, DATA_FIM_VIGENCIA, REGIME, TP_REGIME_IBSCBS,' + sLineBreak +
    '         ' + RegimeDisplaySql + ' as REGIME_DESCRICAO,' + sLineBreak +
    '         ' + TpRegimeDisplaySql + ' as TP_REGIME_IBSCBS_DESCRICAO,' + sLineBreak +
    '         case when DATA_INI_VIGENCIA > HOJE then ''Futura''' + sLineBreak +
    '              when DATA_FIM_VIGENCIA < HOJE then ''Encerrada''' + sLineBreak +
    '              else ''Vigente'' end as SITUACAO,' + sLineBreak +
    '         DATA_CADASTRO, DATA_ALTERACAO' + sLineBreak +
    '  from (' + sLineBreak +
    '    select r.ID, r.DATA_INI_VIGENCIA, r.DATA_FIM_VIGENCIA, r.REGIME, r.TP_REGIME_IBSCBS,' + sLineBreak +
    '           r.DATA_CADASTRO, r.DATA_ALTERACAO, cast(:' + HojeParameterName + ' as date) as HOJE' + sLineBreak +
    '    from REGIME_IBS_CBS_SIMPLES r' + sLineBreak +
    '    where r.COD_EMPRESA = :' + EmpresaParameterName + sLineBreak +
    '  ) base' + sLineBreak +
    ') q' + sLineBreak +
    'where 1 = 1' + sLineBreak +
    FilterMarker;
end;

constructor TRegimesSimplesNacionalQueryDefinition.Create(AReaderFactory: ISqlDataSetReaderFactory;
  AOperation: IDataSetResultOperations; ALayoutPreferences: IColumnLayoutPreferences;
  ASession: ISessionContext; ADataAtual: IDataAtualProvider);
begin
  inherited Create(AReaderFactory, AOperation, ALayoutPreferences);

  if ASession = nil then
    raise Exception.Create('A sessão da consulta de Regimes do Simples Nacional não foi informada.');
  if ADataAtual = nil then
    raise Exception.Create('O provedor da data atual da consulta de Regimes do Simples Nacional não foi informado.');

  FSession := ASession;
  FDataAtual := ADataAtual;
end;

function TRegimesSimplesNacionalQueryDefinition.BuildColumns: TDatasetColumnDefinitions;
begin
  Result := QueryColumns([
    QueryColumn('DATA_INI_VIGENCIA', 'Início da vigência', fftDate, 120, qcaDefault, gcbAlwaysVisible),
    QueryColumn('DATA_FIM_VIGENCIA', 'Fim da vigência', fftDate, 120),
    QueryColumn('REGIME_DESCRICAO', 'Regime IBS/CBS (NFS-e)', fftString, 240, qcaDefault, gcbAlwaysVisible),
    QueryColumn('TP_REGIME_IBSCBS_DESCRICAO', 'Tipo de regime IBS/CBS (NF-e / NFC-e)', fftString, 240),
    QueryColumn('TP_REGIME_IBSCBS', 'Código do tipo de regime (NF-e / NFC-e)', fftInteger, 120, qcaDefault,
      gcbConfigurableHidden, '', True, [foEquals]),
    QueryColumn('SITUACAO', 'Situação', fftString, 100),
    QueryColumn('REGIME', 'Código do regime (NFS-e)', fftInteger, 110, qcaDefault, gcbConfigurableHidden, '', True,
      [foEquals]),
    QueryColumn('DATA_CADASTRO', 'Data de cadastro', fftDateTime, 130, qcaDefault, gcbConfigurableHidden),
    QueryColumn('DATA_ALTERACAO', 'Data de alteração', fftDateTime, 130, qcaDefault, gcbConfigurableHidden),
    QueryColumn('ID', 'ID', fftString, 0, qcaDefault, gcbAlwaysHidden, '', False)
  ]);
end;

procedure TRegimesSimplesNacionalQueryDefinition.Configure();
var
  Columns: TDatasetColumnDefinitions;
begin
  FDatasetId := LayoutDatasetId;

  Columns := BuildColumns;
  FColumnsDef := BuildGridColumns(Columns);
  FFiltersDef := BuildFilterDefinition(Columns, True);
end;

function TRegimesSimplesNacionalQueryDefinition.CreateQueryDefinition(
  const ACriteria: TFilterCriteria): TNextSegmentQueryDefinition;
var
  Builder: IParametersBuilder;
begin
  Builder := ParametersBuilder.Create(2);
  Builder.ByName(EmpresaParameterName, FSession.EmpresaId);
  Builder.ByName(HojeParameterName, DateNullable.Create(FDataAtual.Hoje()));

  // Os critérios da tela viram condições parametrizadas; campo, operador ou quantidade de valores fora do contrato
  // interrompem a montagem.
  Result := TQueryFilterSqlBuilder.Build(RegimesSql, FilterMarker, FFiltersDef, ACriteria, Builder.Build);
  Result.Sql := Result.Sql + OrderSql;
end;

function TRegimesSimplesNacionalQueryDefinition.TryGetSelected(out ASelected: TRegimeSimplesSelecionado): Boolean;
var
  DataSet: TDataSet;
  Consulta: QueryResult;
begin
  ASelected := Default(TRegimeSimplesSelecionado);
  Result := False;

  DataSet := GetDataSet;
  if (DataSet = nil) or (not DataSet.Active) or DataSet.IsEmpty then
    Exit;

  // A grade fornece o dataset: o wrapper apenas lê a linha corrente e não participa da posse.
  Consulta := QueryResult.Create(DataSet, '', False);
  try
    ASelected.Id := Consulta.FieldAsString('ID');
    ASelected.Regime := RegimeApuracaoSimplesDeCodigo(Consulta.FieldAsInteger('REGIME'));
    ASelected.TpRegimeIbsCbs := TipoRegimeIbsCbsSimplesDeCodigo(Consulta.FieldAsInteger('TP_REGIME_IBSCBS'));
    ASelected.InicioVigencia := Consulta.FieldAsDate('DATA_INI_VIGENCIA');
    ASelected.FimVigencia := Consulta.FieldAsDateNullable('DATA_FIM_VIGENCIA');
    Result := True;
  finally
    Consulta.Free;
  end;
end;

end.
