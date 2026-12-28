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
  private
    function BuildColumns: TDatasetColumnDefinitions;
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
  GridColumnDefinition, FilterDefinition;

const
  LayoutDatasetId = 'operacoes.internas';
  FilterMarker = '/*FILTROS*/';
  ActiveField = 'ATIVO';
  BaseSql =
    'select ID, SEQID, DESCRICAO, ATIVO, DATA_CADASTRO, DATA_ALTERACAO' + sLineBreak +
    'from OP_INTERNAS' + sLineBreak +
    'where 1 = 1' + sLineBreak +
    '  /*FILTROS*/';
  OrderSql = sLineBreak + 'order by SEQID';

constructor TOperacoesInternasQueryDefinition.Create(
  AReaderFactory: ISqlDataSetReaderFactory; AOperation: IDataSetResultOperations;
  ALayoutPreferences: IColumnLayoutPreferences);
begin
  inherited Create(AReaderFactory, AOperation, ALayoutPreferences);
end;

function TOperacoesInternasQueryDefinition.BuildColumns: TDatasetColumnDefinitions;
begin
  Result := QueryColumns([
    QueryColumn('ID', 'ID', fftString, 0, qcaDefault, gcbAlwaysHidden, '', False),
    QueryColumn('ATIVO', 'Ativo', fftInteger, 0, qcaDefault, gcbAlwaysHidden, '', False),
    QueryColumn('SEQID', 'Sequência', fftInteger, 90, qcaRight, gcbAlwaysVisible),
    QueryColumn('DESCRICAO', 'Descrição', fftString, 360, qcaLeft, gcbAlwaysVisible),
    QueryColumn('DATA_CADASTRO', 'Data de cadastro', fftDateTime, 140, qcaCenter, gcbConfigurableVisible),
    QueryColumn('DATA_ALTERACAO', 'Data de alteração', fftDateTime, 140, qcaCenter, gcbConfigurableVisible)
  ]);
end;

procedure TOperacoesInternasQueryDefinition.Configure();
var
  Columns: TDatasetColumnDefinitions;
begin
  FDatasetId := LayoutDatasetId;
  Columns := BuildColumns;
  FColumnsDef := BuildGridColumns(Columns);
  FFiltersDef := BuildFilterDefinition(Columns, True);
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
  Result := TQueryFilterSqlBuilder.Build(BaseSql, FilterMarker, Filters, ACriteria);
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
