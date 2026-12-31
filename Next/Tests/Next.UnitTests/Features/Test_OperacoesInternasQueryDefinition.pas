unit Test_OperacoesInternasQueryDefinition;

interface

uses
  Data.DB, DUnitX.TestFramework, IDataSetReaderUnit, IDataSetSorterUnit,
  DatasetResultOperations, ColumnLayoutPreferences, GridColumnDefinition, FilterDefinition,
  FilterCriterion, ParameterValueUnit, NextDatasetDefinition,
  OperacoesInternasQueryDefinition;

type
  TDataSetReaderStub = class(TInterfacedObject, IDataSetReader)
  public
    procedure Search;
    procedure Refresh;
    procedure Clear;
    function GetDataSet: TDataSet;
  end;

  TSqlDataSetReaderFactorySpy = class(TInterfacedObject, ISqlDataSetReaderFactory)
  public
    CallCount: Integer;
    LastSql: string;
    LastParams: ParametersValues;
    function CreateReader(const SQL: string;
      const Params: ParametersValues): IDataSetReader;
  end;

  TDataSetResultOperationsSpy = class(TInterfacedObject, IDataSetResultOperations)
  public
    SetEnumColumnCalls: Integer;
    LastEnumFieldName: string;
    LastEnumFirstIndex: Integer;
    LastEnumLabels: TArray<string>;
    procedure SetReader(const AReader: IDataSetReader);
    procedure SetMarkingColumn(const AMarkingColumn: string);
    procedure MarkAll();
    procedure UnmarkAll();
    procedure InverterAllMarks();
    procedure ToggleCurrentMark();
    function MarkingColumnName(): string;
    function SummarizeColumn(const AField: TField): TColumnSummary;
    procedure SetEnumColumn(const AFieldName: string; const ALabels: array of string;
      AFirstIndex: Integer = 0);
    function AddQuickFilter(const AField: TField; out AId: Integer;
      out AMessage: string): Boolean;
    function AddQuickFilterCriterion(const ACriterion: TFilterCriterion;
      out AMessage: string): Boolean;
    function UpdateQuickFilter(AId: Integer; const ACriterion: TFilterCriterion;
      out AMessage: string): Boolean;
    function GetQuickFilterCriterion(AId: Integer;
      out ACriterion: TFilterCriterion): Boolean;
    function RemoveQuickFilter(AId: Integer): Boolean;
    procedure ClearQuickFilters();
    function QuickFilterCount(): Integer;
    function QuickFilterId(AIndex: Integer): Integer;
    function QuickFilterDescription(AId: Integer): string;
    function QuickFilterActive(): Boolean;
    function QuickFilterFieldDefinition(const AField: TField): TFilterFieldDefinition;
    function TryBuildCellCriterion(const AField: TField;
      out ACriterion: TFilterCriterion): Boolean;
    function TryBuildEmptyCriterion(const AField: TField;
      out ACriterion: TFilterCriterion): Boolean;
    function CanSortField(const ADataSet: TDataSet; const AFieldName: string): Boolean;
    function ApplySort(const ADataSet: TDataSet; const ASorts: TDataSetSortFields): Boolean;
  end;

  TColumnLayoutPreferencesStub = class(TInterfacedObject, IColumnLayoutPreferences)
  public
    function Load(const ADatasetId: string): TColumnLayoutEntries;
    procedure Save(const ADatasetId: string; const AEntries: TColumnLayoutEntries);
    procedure Reset(const ADatasetId: string);
  end;

  [TestFixture]
  TTestOperacoesInternasQueryDefinition = class
  private
    FReaderFactorySpy: TSqlDataSetReaderFactorySpy;
    FReaderFactoryIntf: ISqlDataSetReaderFactory;
    FOperationSpy: TDataSetResultOperationsSpy;
    FOperationIntf: IDataSetResultOperations;
    FLayoutPrefsIntf: IColumnLayoutPreferences;
    FQueryDef: INextDatasetDefinition<TOperacaoInternaSelecionada>;
    function FindColumn(const AFieldName: string;
      out AColumn: TGridColumnDefinition): Boolean;
    function FindParam(const AName: string; out AParam: ParameterValue): Boolean;
    procedure ExecutarFiltroSentido(const ACodigos: array of Integer; ALixeira: Boolean);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveConfigurarColunasComSentidoDescricao;
    [Test]
    procedure DeveConfigurarFiltroEnumeradoDeSentidoPreservandoDemaisFiltros;
    [Test]
    procedure DeveRegistrarFiltroRapidoDeSentidoNaColunaExibida;
    [Test]
    procedure DeveGerarSqlDerivadaComProjecaoECaseDeSentido;
    [Test]
    procedure DeveGerarFiltroDeSentidoIndividualEMultiploComLixeira;
  end;

implementation

uses
  System.SysUtils, StatusRegistroEnumUnit, OperacaoInternaTypesUnit;

{ TDataSetReaderStub }

procedure TDataSetReaderStub.Search;
begin
end;

procedure TDataSetReaderStub.Refresh;
begin
end;

procedure TDataSetReaderStub.Clear;
begin
end;

function TDataSetReaderStub.GetDataSet: TDataSet;
begin
  Result := nil;
end;

{ TSqlDataSetReaderFactorySpy }

function TSqlDataSetReaderFactorySpy.CreateReader(const SQL: string;
  const Params: ParametersValues): IDataSetReader;
begin
  Inc(CallCount);
  LastSql := SQL;
  LastParams := Copy(Params, 0, Length(Params));
  Result := TDataSetReaderStub.Create;
end;

{ TDataSetResultOperationsSpy }

procedure TDataSetResultOperationsSpy.SetReader(const AReader: IDataSetReader);
begin
end;

procedure TDataSetResultOperationsSpy.SetMarkingColumn(const AMarkingColumn: string);
begin
end;

procedure TDataSetResultOperationsSpy.MarkAll;
begin
end;

procedure TDataSetResultOperationsSpy.UnmarkAll;
begin
end;

procedure TDataSetResultOperationsSpy.InverterAllMarks;
begin
end;

procedure TDataSetResultOperationsSpy.ToggleCurrentMark;
begin
end;

function TDataSetResultOperationsSpy.MarkingColumnName: string;
begin
  Result := '';
end;

function TDataSetResultOperationsSpy.SummarizeColumn(const AField: TField): TColumnSummary;
begin
  Result := Default(TColumnSummary);
end;

procedure TDataSetResultOperationsSpy.SetEnumColumn(const AFieldName: string;
  const ALabels: array of string; AFirstIndex: Integer);
var
  I: Integer;
begin
  Inc(SetEnumColumnCalls);
  LastEnumFieldName := AFieldName;
  LastEnumFirstIndex := AFirstIndex;
  SetLength(LastEnumLabels, Length(ALabels));
  for I := 0 to High(ALabels) do
    LastEnumLabels[I] := ALabels[I];
end;

function TDataSetResultOperationsSpy.AddQuickFilter(const AField: TField; out AId: Integer;
  out AMessage: string): Boolean;
begin
  AId := 0;
  AMessage := '';
  Result := False;
end;

function TDataSetResultOperationsSpy.AddQuickFilterCriterion(const ACriterion: TFilterCriterion;
  out AMessage: string): Boolean;
begin
  AMessage := '';
  Result := False;
end;

function TDataSetResultOperationsSpy.UpdateQuickFilter(AId: Integer;
  const ACriterion: TFilterCriterion; out AMessage: string): Boolean;
begin
  AMessage := '';
  Result := False;
end;

function TDataSetResultOperationsSpy.GetQuickFilterCriterion(AId: Integer;
  out ACriterion: TFilterCriterion): Boolean;
begin
  ACriterion := Default(TFilterCriterion);
  Result := False;
end;

function TDataSetResultOperationsSpy.RemoveQuickFilter(AId: Integer): Boolean;
begin
  Result := False;
end;

procedure TDataSetResultOperationsSpy.ClearQuickFilters;
begin
end;

function TDataSetResultOperationsSpy.QuickFilterCount: Integer;
begin
  Result := 0;
end;

function TDataSetResultOperationsSpy.QuickFilterId(AIndex: Integer): Integer;
begin
  Result := 0;
end;

function TDataSetResultOperationsSpy.QuickFilterDescription(AId: Integer): string;
begin
  Result := '';
end;

function TDataSetResultOperationsSpy.QuickFilterActive: Boolean;
begin
  Result := False;
end;

function TDataSetResultOperationsSpy.QuickFilterFieldDefinition(
  const AField: TField): TFilterFieldDefinition;
begin
  Result := Default(TFilterFieldDefinition);
end;

function TDataSetResultOperationsSpy.TryBuildCellCriterion(const AField: TField;
  out ACriterion: TFilterCriterion): Boolean;
begin
  ACriterion := Default(TFilterCriterion);
  Result := False;
end;

function TDataSetResultOperationsSpy.TryBuildEmptyCriterion(const AField: TField;
  out ACriterion: TFilterCriterion): Boolean;
begin
  ACriterion := Default(TFilterCriterion);
  Result := False;
end;

function TDataSetResultOperationsSpy.CanSortField(const ADataSet: TDataSet;
  const AFieldName: string): Boolean;
begin
  Result := False;
end;

function TDataSetResultOperationsSpy.ApplySort(const ADataSet: TDataSet;
  const ASorts: TDataSetSortFields): Boolean;
begin
  Result := False;
end;

{ TColumnLayoutPreferencesStub }

function TColumnLayoutPreferencesStub.Load(const ADatasetId: string): TColumnLayoutEntries;
begin
  Result := nil;
end;

procedure TColumnLayoutPreferencesStub.Save(const ADatasetId: string;
  const AEntries: TColumnLayoutEntries);
begin
end;

procedure TColumnLayoutPreferencesStub.Reset(const ADatasetId: string);
begin
end;

{ TTestOperacoesInternasQueryDefinition }

procedure TTestOperacoesInternasQueryDefinition.Setup;
begin
  FReaderFactorySpy := TSqlDataSetReaderFactorySpy.Create;
  FReaderFactoryIntf := FReaderFactorySpy;
  FOperationSpy := TDataSetResultOperationsSpy.Create;
  FOperationIntf := FOperationSpy;
  FLayoutPrefsIntf := TColumnLayoutPreferencesStub.Create;
  FQueryDef := TOperacoesInternasQueryDefinition.Create(
    FReaderFactoryIntf, FOperationIntf, FLayoutPrefsIntf);
end;

procedure TTestOperacoesInternasQueryDefinition.TearDown;
begin
  FQueryDef := nil;
  FLayoutPrefsIntf := nil;
  FOperationIntf := nil;
  FReaderFactoryIntf := nil;
end;

function TTestOperacoesInternasQueryDefinition.FindColumn(const AFieldName: string;
  out AColumn: TGridColumnDefinition): Boolean;
var
  Column: TGridColumnDefinition;
begin
  for Column in FQueryDef.ColumnsDef do
    if SameText(Column.FieldName, AFieldName) then
    begin
      AColumn := Column;
      Exit(True);
    end;

  AColumn := Default(TGridColumnDefinition);
  Result := False;
end;

function TTestOperacoesInternasQueryDefinition.FindParam(const AName: string;
  out AParam: ParameterValue): Boolean;
var
  Param: ParameterValue;
begin
  for Param in FReaderFactorySpy.LastParams do
    if SameText(Param.Name, AName) then
    begin
      AParam := Param;
      Exit(True);
    end;

  AParam := Default(ParameterValue);
  Result := False;
end;

procedure TTestOperacoesInternasQueryDefinition.ExecutarFiltroSentido(
  const ACodigos: array of Integer; ALixeira: Boolean);
var
  SentidoCriterion: TFilterCriterion;
  Criteria: TFilterCriteria;
  I: Integer;
begin
  SentidoCriterion.FieldId := 'SENTIDO_FILTRO';
  SentidoCriterion.Operator := foIn;
  SetLength(SentidoCriterion.Values, Length(ACodigos));
  for I := 0 to High(ACodigos) do
    SentidoCriterion.Values[I] := TFilterValue.FromInteger(ACodigos[I]);

  Criteria := [SentidoCriterion] + TOperacoesInternasQueryDefinition.CriterioAdicional(ALixeira);
  FQueryDef.Search(Criteria);
end;

procedure TTestOperacoesInternasQueryDefinition.DeveConfigurarColunasComSentidoDescricao;
var
  Column: TGridColumnDefinition;
begin
  Assert.AreEqual('operacoes.internas', FQueryDef.DatasetId);
  Assert.AreEqual(7, Length(FQueryDef.ColumnsDef));

  Assert.IsTrue(FindColumn('ID', Column));
  Assert.AreEqual(Ord(gcbAlwaysHidden), Ord(Column.Behavior));

  Assert.IsTrue(FindColumn('ATIVO', Column));
  Assert.AreEqual(Ord(gcbAlwaysHidden), Ord(Column.Behavior));

  Assert.IsTrue(FindColumn('SEQID', Column));
  Assert.AreEqual('Sequência', Column.Title);
  Assert.AreEqual(Ord(gcbAlwaysVisible), Ord(Column.Behavior));

  Assert.IsTrue(FindColumn('DESCRICAO', Column));
  Assert.AreEqual('Descrição', Column.Title);
  Assert.AreEqual(Ord(gcbAlwaysVisible), Ord(Column.Behavior));

  Assert.IsTrue(FindColumn('SENTIDO_DESCRICAO', Column));
  Assert.AreEqual('Sentido', Column.Title);
  Assert.AreEqual(140, Column.Width);
  Assert.AreEqual(Ord(qcaLeft), Ord(Column.Alignment));
  Assert.AreEqual(Ord(gcbAlwaysVisible), Ord(Column.Behavior));

  Assert.IsTrue(FindColumn('DATA_CADASTRO', Column));
  Assert.AreEqual(Ord(gcbConfigurableVisible), Ord(Column.Behavior));

  Assert.IsTrue(FindColumn('DATA_ALTERACAO', Column));
  Assert.AreEqual(Ord(gcbConfigurableVisible), Ord(Column.Behavior));
end;

procedure TTestOperacoesInternasQueryDefinition.
  DeveConfigurarFiltroEnumeradoDeSentidoPreservandoDemaisFiltros;
var
  Filters: TFilterDefinition;
  Field: TFilterFieldDefinition;
begin
  Filters := FQueryDef.FiltersDef;
  Assert.IsTrue(Filters.AllowAll);
  Assert.AreEqual(5, Length(Filters.Fields));

  Assert.IsTrue(Filters.FindField('SEQID', Field));
  Assert.AreEqual(Ord(fftInteger), Ord(Field.ValueType));

  Assert.IsTrue(Filters.FindField('DESCRICAO', Field));
  Assert.AreEqual(Ord(fftString), Ord(Field.ValueType));

  Assert.IsTrue(Filters.FindField('DATA_CADASTRO', Field));
  Assert.AreEqual(Ord(fftDateTime), Ord(Field.ValueType));

  Assert.IsTrue(Filters.FindField('DATA_ALTERACAO', Field));
  Assert.AreEqual(Ord(fftDateTime), Ord(Field.ValueType));

  Assert.IsFalse(Filters.FindField('SENTIDO_DESCRICAO', Field));

  Assert.IsTrue(Filters.FindField('SENTIDO_FILTRO', Field));
  Assert.AreEqual('Sentido', Field.Label_);
  Assert.AreEqual(Ord(fftInteger), Ord(Field.ValueType));
  Assert.IsTrue(Field.IsEnumerated);
  Assert.AreEqual(Ord(fsmMultiple), Ord(Field.SelectionMode));
  Assert.IsTrue(foIn in Field.Operators);
  Assert.AreEqual(3, Length(Field.Options));
  Assert.AreEqual(CODIGO_SENTIDO_OP_INTERNA_NAO_CLASSIFICADA_FILTRO, Field.Options[0].Code);
  Assert.AreEqual('Não classificada', Field.Options[0].Label_);
  Assert.AreEqual(CODIGO_SENTIDO_OP_INTERNA_ENTRADA, Field.Options[1].Code);
  Assert.AreEqual('Entrada', Field.Options[1].Label_);
  Assert.AreEqual(CODIGO_SENTIDO_OP_INTERNA_SAIDA, Field.Options[2].Code);
  Assert.AreEqual('Saída', Field.Options[2].Label_);
end;

procedure TTestOperacoesInternasQueryDefinition.DeveRegistrarFiltroRapidoDeSentidoNaColunaExibida;
begin
  Assert.AreEqual(1, FOperationSpy.SetEnumColumnCalls);
  Assert.AreEqual('SENTIDO_DESCRICAO', FOperationSpy.LastEnumFieldName);
  Assert.AreEqual(CODIGO_SENTIDO_OP_INTERNA_NAO_CLASSIFICADA_FILTRO,
    FOperationSpy.LastEnumFirstIndex);
  Assert.AreEqual(3, Length(FOperationSpy.LastEnumLabels));
  Assert.AreEqual('Não classificada', FOperationSpy.LastEnumLabels[0]);
  Assert.AreEqual('Entrada', FOperationSpy.LastEnumLabels[1]);
  Assert.AreEqual('Saída', FOperationSpy.LastEnumLabels[2]);
end;

procedure TTestOperacoesInternasQueryDefinition.DeveGerarSqlDerivadaComProjecaoECaseDeSentido;
var
  Param: ParameterValue;
begin
  FQueryDef.Search(TOperacoesInternasQueryDefinition.CriterioAdicional(False));

  Assert.AreEqual(1, FReaderFactorySpy.CallCount);
  Assert.Contains(FReaderFactorySpy.LastSql, 'from (');
  Assert.Contains(FReaderFactorySpy.LastSql, ') q');
  Assert.Contains(FReaderFactorySpy.LastSql, 'coalesce(SENTIDO, 0) as SENTIDO_FILTRO');
  Assert.Contains(FReaderFactorySpy.LastSql,
    'case SENTIDO when 1 then ''Entrada'' when 2 then ''Saída''' +
    ' else ''Não classificada'' end as SENTIDO_DESCRICAO');
  Assert.Contains(FReaderFactorySpy.LastSql, 'where 1 = 1');
  Assert.Contains(FReaderFactorySpy.LastSql, '(ATIVO = :ATIVO_1)');
  Assert.IsTrue(FReaderFactorySpy.LastSql.EndsWith(sLineBreak + 'order by SEQID'));

  Assert.AreEqual(1, Length(FReaderFactorySpy.LastParams));
  Assert.IsTrue(FindParam('ATIVO_1', Param));
  Assert.AreEqual(Ord(saAtivo), Param.AsInteger);
end;

procedure TTestOperacoesInternasQueryDefinition.
  DeveGerarFiltroDeSentidoIndividualEMultiploComLixeira;
var
  Param: ParameterValue;
begin
  ExecutarFiltroSentido([CODIGO_SENTIDO_OP_INTERNA_NAO_CLASSIFICADA_FILTRO], False);
  Assert.Contains(FReaderFactorySpy.LastSql,
    '(SENTIDO_FILTRO in (:SENTIDO_FILTRO_IN_1_1)) and (ATIVO = :ATIVO_2)');
  Assert.AreEqual(2, Length(FReaderFactorySpy.LastParams));
  Assert.IsTrue(FindParam('SENTIDO_FILTRO_IN_1_1', Param));
  Assert.AreEqual(CODIGO_SENTIDO_OP_INTERNA_NAO_CLASSIFICADA_FILTRO, Param.AsInteger);
  Assert.IsTrue(FindParam('ATIVO_2', Param));
  Assert.AreEqual(Ord(saAtivo), Param.AsInteger);

  ExecutarFiltroSentido([CODIGO_SENTIDO_OP_INTERNA_ENTRADA], False);
  Assert.Contains(FReaderFactorySpy.LastSql,
    '(SENTIDO_FILTRO in (:SENTIDO_FILTRO_IN_1_1)) and (ATIVO = :ATIVO_2)');
  Assert.IsTrue(FindParam('SENTIDO_FILTRO_IN_1_1', Param));
  Assert.AreEqual(CODIGO_SENTIDO_OP_INTERNA_ENTRADA, Param.AsInteger);

  ExecutarFiltroSentido([CODIGO_SENTIDO_OP_INTERNA_SAIDA], False);
  Assert.Contains(FReaderFactorySpy.LastSql,
    '(SENTIDO_FILTRO in (:SENTIDO_FILTRO_IN_1_1)) and (ATIVO = :ATIVO_2)');
  Assert.IsTrue(FindParam('SENTIDO_FILTRO_IN_1_1', Param));
  Assert.AreEqual(CODIGO_SENTIDO_OP_INTERNA_SAIDA, Param.AsInteger);

  ExecutarFiltroSentido([
    CODIGO_SENTIDO_OP_INTERNA_NAO_CLASSIFICADA_FILTRO,
    CODIGO_SENTIDO_OP_INTERNA_ENTRADA
  ], True);
  Assert.Contains(FReaderFactorySpy.LastSql,
    '(SENTIDO_FILTRO in (:SENTIDO_FILTRO_IN_1_1, :SENTIDO_FILTRO_IN_1_2))' +
    ' and (ATIVO = :ATIVO_2)');
  Assert.AreEqual(3, Length(FReaderFactorySpy.LastParams));
  Assert.IsTrue(FindParam('SENTIDO_FILTRO_IN_1_1', Param));
  Assert.AreEqual(CODIGO_SENTIDO_OP_INTERNA_NAO_CLASSIFICADA_FILTRO, Param.AsInteger);
  Assert.IsTrue(FindParam('SENTIDO_FILTRO_IN_1_2', Param));
  Assert.AreEqual(CODIGO_SENTIDO_OP_INTERNA_ENTRADA, Param.AsInteger);
  Assert.IsTrue(FindParam('ATIVO_2', Param));
  Assert.AreEqual(Ord(saLixeira), Param.AsInteger);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestOperacoesInternasQueryDefinition);

end.