unit OperacoesInternasQueryDefinition;

interface

uses
  IDataSetReaderUnit, DatasetResultOperations, FilterCriterion, NextDatasetDefinition,
  NextQueryDefinition, DatasetColumnDefinition, ColumnLayoutPreferences,
  StatusRegistroEnumUnit;

type
  TOperacaoInternaSelecionada = record
    Id: string;
    SeqId: Integer;
    Descricao: string;
    Ativo: StatusRegistroEnum;
  end;

  TOperacoesInternasQueryDefinition = class(TNextQueryDefinition, INextDatasetDefinition<TOperacaoInternaSelecionada>)
  protected
    procedure Configure(); override;
    function CreateQueryDefinition(const ACriteria: TFilterCriteria): TNextSegmentQueryDefinition; override;
  public
    constructor Create(AReaderFactory: ISqlDataSetReaderFactory; AOperation: IDataSetResultOperations;
      ALayoutPreferences: IColumnLayoutPreferences);
    class function CriterioAdicional(ALixeira: Boolean): TFilterCriteria; static;
    function TryGetSelected(out ASelected: TOperacaoInternaSelecionada): Boolean;
  end;

implementation

uses
  System.SysUtils, Data.DB, QueryResultUnit, QueryFilterSqlBuilder,
  GridColumnDefinition, FilterDefinition, OperacaoInternaTypesUnit,
  EntityMetadataUnit, OperacaoInternaMetadataUnit;

type
  TSentidoFiltroOpcoes = array[
    CODIGO_SENTIDO_OP_INTERNA_NAO_CLASSIFICADA_FILTRO..CODIGO_SENTIDO_OP_INTERNA_SAIDA
  ] of string;

const
  LayoutDatasetId = 'operacoes.internas';
  FilterMarker = '/*FILTROS*/';
  ActiveField = 'ATIVO';
  SentidoFilterField = 'SENTIDO_FILTRO';
  SentidoDisplayField = 'SENTIDO_DESCRICAO';
  OrderSql = sLineBreak + 'order by SEQID';

function SentidoFiltroOpcoes: TSentidoFiltroOpcoes;
begin
  Result[CODIGO_SENTIDO_OP_INTERNA_NAO_CLASSIFICADA_FILTRO] :=
    SentidoOperacaoInternaDescricao(soiNaoClassificada);
  Result[CODIGO_SENTIDO_OP_INTERNA_ENTRADA] :=
    SentidoOperacaoInternaDescricao(soiEntrada);
  Result[CODIGO_SENTIDO_OP_INTERNA_SAIDA] :=
    SentidoOperacaoInternaDescricao(soiSaida);
end;

function SentidoDisplaySql: string;
begin
  Result := 'case SENTIDO' +
    ' when ' + IntToStr(CODIGO_SENTIDO_OP_INTERNA_ENTRADA) +
    ' then ' + QuotedStr(SentidoOperacaoInternaDescricao(soiEntrada)) +
    ' when ' + IntToStr(CODIGO_SENTIDO_OP_INTERNA_SAIDA) +
    ' then ' + QuotedStr(SentidoOperacaoInternaDescricao(soiSaida)) +
    ' else ' + QuotedStr(SentidoOperacaoInternaDescricao(soiNaoClassificada)) +
    ' end';
end;

function OperacoesInternasSql: string;
begin
  Result :=
    'select ID, SEQID, DESCRICAO, SENTIDO_DESCRICAO, ATIVO, DATA_CADASTRO, DATA_ALTERACAO' +
    sLineBreak +
    'from (' + sLineBreak +
    '  select' + sLineBreak +
    '    ID,' + sLineBreak +
    '    SEQID,' + sLineBreak +
    '    DESCRICAO,' + sLineBreak +
    '    coalesce(SENTIDO, ' + IntToStr(CODIGO_SENTIDO_OP_INTERNA_NAO_CLASSIFICADA_FILTRO) +
    ') as ' + SentidoFilterField + ',' + sLineBreak +
    '    ' + SentidoDisplaySql + ' as ' + SentidoDisplayField + ',' + sLineBreak +
    '    ATIVO,' + sLineBreak +
    '    DATA_CADASTRO,' + sLineBreak +
    '    DATA_ALTERACAO' + sLineBreak +
    '  from OP_INTERNAS' + sLineBreak +
    ') q' + sLineBreak +
    'where 1 = 1' + sLineBreak +
    '  ' + FilterMarker;
end;

function BuildColumns(const AMetadata: EntityMetadata): TDatasetColumnDefinitions;
begin
  Result := QueryColumns([
    QueryColumn('ID', 'ID', fftString, 0, qcaDefault, gcbAlwaysHidden, '', False),
    QueryColumn('ATIVO', 'Ativo', fftInteger, 0, qcaDefault, gcbAlwaysHidden, '', False),
    QueryColumn('SEQID', AMetadata.GetDisplayAttribute('SeqId'), fftInteger, 90, qcaRight,
      gcbAlwaysVisible),
    QueryColumn('DESCRICAO', AMetadata.GetDisplayAttribute('Descricao'), fftString, 360, qcaLeft,
      gcbAlwaysVisible),
    QueryColumn(SentidoDisplayField, AMetadata.GetDisplayAttribute('Sentido'), fftString, 140,
      qcaLeft, gcbAlwaysVisible, '', False),
    QueryColumn('DATA_CADASTRO', AMetadata.GetDisplayAttribute('DataCadastro'), fftDateTime, 140,
      qcaCenter, gcbConfigurableVisible),
    QueryColumn('DATA_ALTERACAO', AMetadata.GetDisplayAttribute('DataAlteracao'), fftDateTime, 140,
      qcaCenter, gcbConfigurableVisible)
  ]);
end;

constructor TOperacoesInternasQueryDefinition.Create(
  AReaderFactory: ISqlDataSetReaderFactory; AOperation: IDataSetResultOperations;
  ALayoutPreferences: IColumnLayoutPreferences);
begin
  inherited Create(AReaderFactory, AOperation, ALayoutPreferences);
end;

procedure TOperacoesInternasQueryDefinition.Configure();
var
  Columns: TDatasetColumnDefinitions;
  Metadata: EntityMetadata;
  OpcoesSentido: TSentidoFiltroOpcoes;
begin
  FDatasetId := LayoutDatasetId;
  Metadata := TOperacaoInternaMetadata.GetMetadata();

  Columns := BuildColumns(Metadata);
  FColumnsDef := BuildGridColumns(Columns);

  OpcoesSentido := SentidoFiltroOpcoes;
  FFiltersDef := FilterDefinitionOf([
    FilterField('SEQID', Metadata.GetDisplayAttribute('SeqId'), fftInteger),
    FilterField('DESCRICAO', Metadata.GetDisplayAttribute('Descricao'), fftString),
    FilterEnumField(SentidoFilterField, Metadata.GetDisplayAttribute('Sentido'),
      OpcoesSentido, fsmMultiple, CODIGO_SENTIDO_OP_INTERNA_NAO_CLASSIFICADA_FILTRO),
    FilterField('DATA_CADASTRO', Metadata.GetDisplayAttribute('DataCadastro'), fftDateTime),
    FilterField('DATA_ALTERACAO', Metadata.GetDisplayAttribute('DataAlteracao'), fftDateTime)
  ], True);

  FOperation.SetEnumColumn(SentidoDisplayField, OpcoesSentido,
    CODIGO_SENTIDO_OP_INTERNA_NAO_CLASSIFICADA_FILTRO);
end;

class function TOperacoesInternasQueryDefinition.CriterioAdicional(ALixeira: Boolean): TFilterCriteria;
var
  Status: StatusRegistroEnum;
begin
  if ALixeira then
    Status := saLixeira
  else
    Status := saAtivo;

  Result := [CreateCriterion(ActiveField, foEquals, TFilterValue.FromInteger(Ord(Status)))];
end;

function TOperacoesInternasQueryDefinition.CreateQueryDefinition(
  const ACriteria: TFilterCriteria): TNextSegmentQueryDefinition;
var
  Filters: TFilterDefinition;
begin
  Filters.Fields := FFiltersDef.Fields + [FilterField(ActiveField, '', fftInteger, [foEquals])];
  Result := TQueryFilterSqlBuilder.Build(OperacoesInternasSql, FilterMarker, Filters, ACriteria);
  Result.Sql := Result.Sql + OrderSql;
end;

function TOperacoesInternasQueryDefinition.TryGetSelected(
  out ASelected: TOperacaoInternaSelecionada): Boolean;
var
  DataSet: TDataSet;
  Consulta: QueryResult;
begin
  ASelected := Default(TOperacaoInternaSelecionada);
  Result := False;

  DataSet := GetDataSet;
  if (DataSet = nil) or (not DataSet.Active) or DataSet.IsEmpty then
    Exit;

  Consulta := QueryResult.Create(DataSet, '', False);
  try
    ASelected.Id := Consulta.FieldAsString('ID');
    ASelected.SeqId := Consulta.FieldAsInteger('SEQID');
    ASelected.Descricao := Consulta.FieldAsString('DESCRICAO');
    ASelected.Ativo := StatusRegistroUtils.FromInt(Consulta.FieldAsInteger('ATIVO'));
    Result := True;
  finally
    Consulta.Free;
  end;
end;

end.