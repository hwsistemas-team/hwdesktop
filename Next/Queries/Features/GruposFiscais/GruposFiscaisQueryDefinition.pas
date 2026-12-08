unit GruposFiscaisQueryDefinition;

interface

uses
  Data.DB, FilterCriterion, NextDatasetDefinition, NextQueryDefinition,
  GridColumnDefinition, FilterDefinition, IDataSetReaderUnit,
  DatasetResultOperations, ColumnLayoutPreferences;

type
  // Identificacao do grupo escolhido na grade, copiada por valor: nenhum objeto precisa ser liberado pela tela ou pelo
  // apresentador.
  TGrupoSelecionado = record
    Id: string;
    Descricao: string;
  end;

  TGruposFiscaisQueryDefinition = class(TNextQueryDefinition, INextDatasetDefinition<TGrupoSelecionado>)
  public
    constructor Create(AReaderFactory: ISqlDataSetReaderFactory; AOperation: IDataSetResultOperations;
      ALayoutPreferences: IColumnLayoutPreferences);
    class function CriterioAdicional(ALixeira: Boolean): TFilterCriteria; static;
    function TryGetSelected(out ASelected: TGrupoSelecionado): Boolean;
  protected
    function CreateQueryDefinition(const ACriteria: TFilterCriteria): TNextSegmentQueryDefinition; override;
    procedure Configure(); override;
  end;

implementation

uses
  System.SysUtils, QueryResultUnit, QueryFilterSqlBuilder, DatasetColumnDefinition,
  StatusRegistroEnumUnit, TipoTributoFiscalEnumUnit, TipoComunsUnit,
  EntityMetadataUnit, GrupoFiscalMetadataUnit;

const
  LayoutDatasetId = 'grupos.fiscais';
  FilterMarker = '/*FILTROS*/';
  ActiveField = 'ATIVO';

// Os literais vem apenas do array de exibicao; nenhum valor de usuario entra na montagem do SQL.
function TipoTributoDisplaySql: string;
var
  Value: TipoTributoFiscalEnum;
begin
  Result := 'case TIPO_TRIBUTO';
  for Value := Low(TipoTributoFiscalEnum) to High(TipoTributoFiscalEnum) do
    Result := Result + ' when ' + IntToStr(Ord(Value)) + ' then ' + QuotedStr(TipoTributoFiscalEnumDisplay[Value]);
  Result := Result + ' end';
end;

// Valor fora do dominio nao recebe rotulo e permanece vazio na grade.
function SistemaDisplaySql: string;
var
  Value: YesNoEnum;
begin
  Result := 'case GERIDO_SISTEMA';
  for Value := Low(YesNoEnum) to High(YesNoEnum) do
    Result := Result + ' when ' + IntToStr(Ord(Value)) + ' then ' + QuotedStr(YesNoEnumStr[Value]);
  Result := Result + ' end';
end;

constructor TGruposFiscaisQueryDefinition.Create(
  AReaderFactory: ISqlDataSetReaderFactory; AOperation: IDataSetResultOperations;
  ALayoutPreferences: IColumnLayoutPreferences);
begin
  inherited Create(AReaderFactory, AOperation, ALayoutPreferences);
end;

function BuildColumns(const AMetadata: EntityMetadata): TDatasetColumnDefinitions;
begin
  Result := QueryColumns([
    QueryColumn('DESCRICAO', AMetadata.GetDisplayAttribute('Descricao'), fftString, 300),
    QueryColumn('TIPO_TRIBUTO_DESCRICAO', AMetadata.GetDisplayAttribute('TipoTributo'), fftString, 180),
    QueryColumn('GERIDO_SISTEMA_DESCRICAO', AMetadata.GetDisplayAttribute('GeridoPeloSistema'), fftString, 90)
  ]);
end;

procedure TGruposFiscaisQueryDefinition.Configure();
var
  Columns: TDatasetColumnDefinitions;
  Metadata: EntityMetadata;
begin
  FDatasetId := LayoutDatasetId;
  Metadata := TGrupoFiscalMetadata.GetMetadata();

  Columns := BuildColumns(Metadata);
  FColumnsDef := BuildGridColumns(Columns);

  FFiltersDef := FilterDefinitionOf([
    FilterField('DESCRICAO', Metadata.GetDisplayAttribute('Descricao'), fftString),
    FilterEnumField('TIPO_TRIBUTO', Metadata.GetDisplayAttribute('TipoTributo'), TipoTributoFiscalEnumDisplay,
      fsmMultiple, Ord(tfIBSCBS))
  ], True);

  // O filtro rapido le a coluna exibida; os rotulos acompanham a exibicao usada no SQL.
  FOperation.SetEnumColumn('TIPO_TRIBUTO_DESCRICAO', TipoTributoFiscalEnumDisplay, Ord(tfIBSCBS));
  FOperation.SetEnumColumn('GERIDO_SISTEMA_DESCRICAO', YesNoEnumStr);
end;

class function TGruposFiscaisQueryDefinition.CriterioAdicional(ALixeira: Boolean): TFilterCriteria;
var
  Status: StatusRegistroEnum;
begin
  if ALixeira then
    Status := saLixeira
  else
    Status := saAtivo;

  Result := [CreateCriterion(ActiveField, foEquals, TFilterValue.FromInteger(Ord(Status)))];
end;

function TGruposFiscaisQueryDefinition.CreateQueryDefinition(
  const ACriteria: TFilterCriteria): TNextSegmentQueryDefinition;
var
  BaseSql: string;
  Filters: TFilterDefinition;
begin
  Filters.Fields := FFiltersDef.Fields + [FilterField(ActiveField, '', fftInteger, [foEquals])];

  BaseSql := 'select ID, DESCRICAO, ' + TipoTributoDisplaySql +
    ' as TIPO_TRIBUTO_DESCRICAO, ' + SistemaDisplaySql + ' as GERIDO_SISTEMA_DESCRICAO' + sLineBreak +
    'from GRUPOS_FISCAIS' + sLineBreak + 'where 1 = 1' + sLineBreak + FilterMarker;

  Result := TQueryFilterSqlBuilder.Build(BaseSql, FilterMarker, Filters, ACriteria);
  Result.Sql := Result.Sql + sLineBreak + 'order by SEQID';
end;

function TGruposFiscaisQueryDefinition.TryGetSelected(out ASelected: TGrupoSelecionado): Boolean;
var
  DataSet: TDataSet;
  Consulta: QueryResult;
begin
  ASelected := Default(TGrupoSelecionado);
  Result := False;

  DataSet := GetDataSet;
  if (DataSet = nil) or (not DataSet.Active) or DataSet.IsEmpty then
    Exit;

  // A grade fornece o dataset: o wrapper apenas le a linha corrente e nao participa da posse. O Id e a PK da tabela, e
  // vazio ainda e valor valido.
  Consulta := QueryResult.Create(DataSet, '', False);
  try
    ASelected.Id := Consulta.FieldAsString('ID');
    ASelected.Descricao := Consulta.FieldAsString('DESCRICAO');
    Result := True;
  finally
    Consulta.Free;
  end;
end;

end.
