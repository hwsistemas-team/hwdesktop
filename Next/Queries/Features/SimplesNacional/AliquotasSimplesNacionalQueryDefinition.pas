unit AliquotasSimplesNacionalQueryDefinition;

interface

uses
  FilterCriterion, NextDatasetDefinition, NextQueryDefinition, DatasetColumnDefinition,
  IDataSetReaderUnit, DatasetResultOperations, ColumnLayoutPreferences, ISessionContextUnit;

type
  // Linha escolhida na grade, copiada por valor: nenhum objeto precisa ser liberado pela tela ou pelo apresentador.
  TAliquotasSimplesNacionalSelecionado = record
    Id: string;
    Periodo: string;
    CodEmpresa: Integer;
  end;

  TAliquotasSimplesNacionalQueryDefinition = class(TNextQueryDefinition,
    INextDatasetDefinition<TAliquotasSimplesNacionalSelecionado>)
  private
    FSession: ISessionContext;
    function BuildColumns: TDatasetColumnDefinitions;
  protected
    procedure Configure(); override;
    function CreateQueryDefinition(const ACriteria: TFilterCriteria): TNextSegmentQueryDefinition; override;
  public
    // A empresa da sessão é lida a cada pesquisa, não na construção.
    constructor Create(AReaderFactory: ISqlDataSetReaderFactory; AOperation: IDataSetResultOperations;
      ALayoutPreferences: IColumnLayoutPreferences; ASession: ISessionContext);
    function TryGetSelected(out ASelected: TAliquotasSimplesNacionalSelecionado): Boolean;
  end;

implementation

uses
  System.SysUtils, Data.DB, GridColumnDefinition, FilterDefinition, QueryResultUnit,
  ParameterValueUnit, QueryFilterSqlBuilder;

const
  LayoutDatasetId = 'simples.nacional.aliquotas';
  FilterMarker = '/*FILTROS*/';
  EmpresaParameterName = 'EMPRESA';
  OrderSql = sLineBreak + 'order by PERIODO desc';

function PeriodoDisplaySql: string;
begin
  Result := 'substring(PERIODO from 1 for 4) || ''-'' || substring(PERIODO from 5 for 2)';
end;

function FatorRDisplaySql: string;
begin
  Result := 'case FATOR_R when 1 then ''Sim'' when 0 then ''Não'' else ''-'' end';
end;

// As 16 alíquotas são convertidas para texto no banco, preservando a escala 4 e o ponto decimal. A grade as lê como
// string: nenhum valor passa por TFloatField ou Double. A leitura do cadastro usa o repositório, com CurrencyNullable.
function AliquotasSql: string;
begin
  Result := 'select ID, COD_EMPRESA, PERIODO, PERIODO_EXIBICAO, FATOR_R_DESCRICAO,' + sLineBreak +
    '       DATA_CADASTRO, DATA_ALTERACAO,' + sLineBreak +
    '       ANEXO_I_PCBS, ANEXO_I_PIBS, ANEXO_II_PCBS, ANEXO_II_PIBS,' + sLineBreak +
    '       ANEXO_III_PCBS, ANEXO_III_PIBS, ANEXO_III_SR_PCBS, ANEXO_III_SR_PIBS,' + sLineBreak +
    '       ANEXO_IV_PCBS, ANEXO_IV_PIBS, ANEXO_IV_SR_PCBS, ANEXO_IV_SR_PIBS,' + sLineBreak +
    '       ANEXO_V_PCBS, ANEXO_V_PIBS, ANEXO_V_SR_PCBS, ANEXO_V_SR_PIBS' + sLineBreak +
    'from (' + sLineBreak +
    '  select a.ID, a.COD_EMPRESA, a.PERIODO,' + sLineBreak +
    '         ' + PeriodoDisplaySql + ' as PERIODO_EXIBICAO,' + sLineBreak +
    '         ' + FatorRDisplaySql + ' as FATOR_R_DESCRICAO,' + sLineBreak +
    '         a.DATA_CADASTRO, a.DATA_ALTERACAO,' + sLineBreak +
    '         cast(a.ANEXO_I_PCBS as varchar(20)) as ANEXO_I_PCBS,' + sLineBreak +
    '         cast(a.ANEXO_I_PIBS as varchar(20)) as ANEXO_I_PIBS,' + sLineBreak +
    '         cast(a.ANEXO_II_PCBS as varchar(20)) as ANEXO_II_PCBS,' + sLineBreak +
    '         cast(a.ANEXO_II_PIBS as varchar(20)) as ANEXO_II_PIBS,' + sLineBreak +
    '         cast(a.ANEXO_III_PCBS as varchar(20)) as ANEXO_III_PCBS,' + sLineBreak +
    '         cast(a.ANEXO_III_PIBS as varchar(20)) as ANEXO_III_PIBS,' + sLineBreak +
    '         cast(a.ANEXO_III_SR_PCBS as varchar(20)) as ANEXO_III_SR_PCBS,' + sLineBreak +
    '         cast(a.ANEXO_III_SR_PIBS as varchar(20)) as ANEXO_III_SR_PIBS,' + sLineBreak +
    '         cast(a.ANEXO_IV_PCBS as varchar(20)) as ANEXO_IV_PCBS,' + sLineBreak +
    '         cast(a.ANEXO_IV_PIBS as varchar(20)) as ANEXO_IV_PIBS,' + sLineBreak +
    '         cast(a.ANEXO_IV_SR_PCBS as varchar(20)) as ANEXO_IV_SR_PCBS,' + sLineBreak +
    '         cast(a.ANEXO_IV_SR_PIBS as varchar(20)) as ANEXO_IV_SR_PIBS,' + sLineBreak +
    '         cast(a.ANEXO_V_PCBS as varchar(20)) as ANEXO_V_PCBS,' + sLineBreak +
    '         cast(a.ANEXO_V_PIBS as varchar(20)) as ANEXO_V_PIBS,' + sLineBreak +
    '         cast(a.ANEXO_V_SR_PCBS as varchar(20)) as ANEXO_V_SR_PCBS,' + sLineBreak +
    '         cast(a.ANEXO_V_SR_PIBS as varchar(20)) as ANEXO_V_SR_PIBS' + sLineBreak +
    '  from ALIQ_EFETIVAS_SIMPLES a' + sLineBreak +
    '  where a.COD_EMPRESA = :' + EmpresaParameterName + sLineBreak +
    ') q' + sLineBreak +
    'where 1 = 1' + sLineBreak +
    FilterMarker;
end;

constructor TAliquotasSimplesNacionalQueryDefinition.Create(
  AReaderFactory: ISqlDataSetReaderFactory; AOperation: IDataSetResultOperations;
  ALayoutPreferences: IColumnLayoutPreferences; ASession: ISessionContext);
begin
  inherited Create(AReaderFactory, AOperation, ALayoutPreferences);

  if ASession = nil then
    raise Exception.Create('A sessão da consulta de Alíquotas do Simples Nacional não foi informada.');

  FSession := ASession;
end;

function TAliquotasSimplesNacionalQueryDefinition.BuildColumns: TDatasetColumnDefinitions;
begin
  Result := QueryColumns([
    // O filtro compara o texto AAAA-MM de PERIODO_EXIBICAO; a máscara completa mantém o hífen no valor.
    WithFilterMask(QueryColumn('PERIODO_EXIBICAO', 'Período', fftString, 90, qcaDefault, gcbAlwaysVisible),
      TFilterMaskPolicy.FromMasks('', '!9999-99;0;_', '')),
    QueryColumn('FATOR_R_DESCRICAO', 'Fator r', fftString, 90, qcaDefault, gcbAlwaysVisible),
    QueryColumn('DATA_CADASTRO', 'Data de cadastro', fftDateTime, 130, qcaDefault, gcbConfigurableVisible),
    QueryColumn('DATA_ALTERACAO', 'Data de alteração', fftDateTime, 130, qcaDefault, gcbConfigurableVisible),
    QueryColumn('ANEXO_I_PCBS', 'Anexo I - CBS (%)', fftString, 110, qcaDefault, gcbConfigurableHidden, '', False),
    QueryColumn('ANEXO_I_PIBS', 'Anexo I - IBS (%)', fftString, 110, qcaDefault, gcbConfigurableHidden, '', False),
    QueryColumn('ANEXO_II_PCBS', 'Anexo II - CBS (%)', fftString, 110, qcaDefault, gcbConfigurableHidden, '', False),
    QueryColumn('ANEXO_II_PIBS', 'Anexo II - IBS (%)', fftString, 110, qcaDefault, gcbConfigurableHidden, '', False),
    QueryColumn('ANEXO_III_PCBS', 'Anexo III - CBS (%)', fftString, 110, qcaDefault, gcbConfigurableHidden, '',
      False),
    QueryColumn('ANEXO_III_PIBS', 'Anexo III - IBS (%)', fftString, 110, qcaDefault, gcbConfigurableHidden, '',
      False),
    QueryColumn('ANEXO_III_SR_PCBS', 'Anexo III sem redistribuição do ISS - CBS (%)', fftString, 190,
      qcaDefault, gcbConfigurableHidden, '', False),
    QueryColumn('ANEXO_III_SR_PIBS', 'Anexo III sem redistribuição do ISS - IBS (%)', fftString, 190,
      qcaDefault, gcbConfigurableHidden, '', False),
    QueryColumn('ANEXO_IV_PCBS', 'Anexo IV - CBS (%)', fftString, 110, qcaDefault, gcbConfigurableHidden, '', False),
    QueryColumn('ANEXO_IV_PIBS', 'Anexo IV - IBS (%)', fftString, 110, qcaDefault, gcbConfigurableHidden, '', False),
    QueryColumn('ANEXO_IV_SR_PCBS', 'Anexo IV sem redistribuição do ISS - CBS (%)', fftString, 190,
      qcaDefault, gcbConfigurableHidden, '', False),
    QueryColumn('ANEXO_IV_SR_PIBS', 'Anexo IV sem redistribuição do ISS - IBS (%)', fftString, 190,
      qcaDefault, gcbConfigurableHidden, '', False),
    QueryColumn('ANEXO_V_PCBS', 'Anexo V - CBS (%)', fftString, 110, qcaDefault, gcbConfigurableHidden, '', False),
    QueryColumn('ANEXO_V_PIBS', 'Anexo V - IBS (%)', fftString, 110, qcaDefault, gcbConfigurableHidden, '', False),
    QueryColumn('ANEXO_V_SR_PCBS', 'Anexo V sem redistribuição do ISS - CBS (%)', fftString, 190,
      qcaDefault, gcbConfigurableHidden, '', False),
    QueryColumn('ANEXO_V_SR_PIBS', 'Anexo V sem redistribuição do ISS - IBS (%)', fftString, 190,
      qcaDefault, gcbConfigurableHidden, '', False),
    QueryColumn('PERIODO', 'Período (AAAAMM)', fftString, 90, qcaDefault, gcbAlwaysHidden, '', False),
    QueryColumn('COD_EMPRESA', 'Empresa', fftInteger, 80, qcaDefault, gcbAlwaysHidden, '', False),
    QueryColumn('ID', 'ID', fftString, 0, qcaDefault, gcbAlwaysHidden, '', False)
  ]);
end;

procedure TAliquotasSimplesNacionalQueryDefinition.Configure();
var
  Columns: TDatasetColumnDefinitions;
begin
  FDatasetId := LayoutDatasetId;

  Columns := BuildColumns;
  FColumnsDef := BuildGridColumns(Columns);
  FFiltersDef := BuildFilterDefinition(Columns, True);
end;

function TAliquotasSimplesNacionalQueryDefinition.CreateQueryDefinition(
  const ACriteria: TFilterCriteria): TNextSegmentQueryDefinition;
var
  Builder: IParametersBuilder;
begin
  Builder := ParametersBuilder.Create(1);
  Builder.ByName(EmpresaParameterName, FSession.EmpresaId);

  // Os critérios da tela viram condições parametrizadas; campo, operador ou quantidade de valores fora do contrato
  // interrompem a montagem.
  Result := TQueryFilterSqlBuilder.Build(AliquotasSql, FilterMarker, FFiltersDef, ACriteria, Builder.Build);
  Result.Sql := Result.Sql + OrderSql;
end;

function TAliquotasSimplesNacionalQueryDefinition.TryGetSelected(
  out ASelected: TAliquotasSimplesNacionalSelecionado): Boolean;
var
  DataSet: TDataSet;
  Consulta: QueryResult;
begin
  ASelected := Default(TAliquotasSimplesNacionalSelecionado);
  Result := False;

  DataSet := GetDataSet;
  if (DataSet = nil) or (not DataSet.Active) or DataSet.IsEmpty then
    Exit;

  // A grade fornece o dataset: o wrapper apenas lê a linha corrente e não participa da posse.
  Consulta := QueryResult.Create(DataSet, '', False);
  try
    ASelected.Id := Consulta.FieldAsString('ID');
    ASelected.Periodo := Consulta.FieldAsString('PERIODO');
    ASelected.CodEmpresa := Consulta.FieldAsInteger('COD_EMPRESA');
    Result := True;
  finally
    Consulta.Free;
  end;
end;

end.
