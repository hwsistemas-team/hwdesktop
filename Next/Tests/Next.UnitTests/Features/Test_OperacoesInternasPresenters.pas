unit Test_OperacoesInternasPresenters;

interface

uses
  System.SysUtils, Data.DB, DUnitX.TestFramework,
  AuthorizationService, OperacoesInternasView, OperacoesInternasCadastroView,
  OperacoesInternasQueryDefinition, OperacoesInternasPresenter,
  OperacoesInternasCadastroPresenter, NextDatasetDefinition,
  DatasetResultOperations, GridColumnDefinition, FilterDefinition,
  FilterCriterion, DatasetColumnLayout, ColumnLayoutPreferences, OperacaoInternaEtdUnit,
  IOperacoesInternasRepositoryUnit, ObterOperacaoInternaPorIdUseCaseUnit,
  SalvarOperacaoInternaUseCaseUnit, RemoverOperacaoInternaUseCaseUnit,
  DefinirOperacaoInternaPadraoUseCaseUnit, ObterUsosOperacaoInternaPadraoUseCaseUnit,
  OperacaoInternaTypesUnit, TipoOperacaoInternaPadraoEnumUnit, StatusRegistroEnumUnit,
  ValidationEntityOutputUnit;

type
  TAuthorizationCall = record
    ProcessCode: string;
    Action: TAuthorizationAction;
    TableName: string;
    BusinessKey: string;
  end;

  TAuditCall = record
    ProcessCode: string;
    Action: TAuthorizationAction;
    TableName: string;
    BusinessKey: string;
    MessageText: string;
  end;

  TAuthorizationServiceSpy = class(TInterfacedObject, IAuthorizationService)
  public
    DenyProcessCode: string;
    AuthCalls: TArray<TAuthorizationCall>;
    SuccessAudits: TArray<TAuditCall>;
    function Authorize(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable: string): TAuthorizationResult; overload;
    function Authorize(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable, ABusinessKey: string): TAuthorizationResult; overload;
    procedure RecordSuccess(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable, ABusinessKey: string; const AMessage: string = '');
    procedure RecordFailure(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable, ABusinessKey: string; const AMessage: string = '');
    procedure RecordMessage(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable, ABusinessKey, AMessage: string);
    procedure SetComunicator(AComunicator: IAuthorizationComunicator);
  end;

  TOperacoesInternasViewSpy = class(TInterfacedObject, IOperacoesInternasView)
  public
    AtivarInclusaoResult: Boolean;
    AtivarEdicaoResult: Boolean;
    QuestionResult: Boolean;
    DangerQuestionResult: Boolean;
    AbrirInclusaoCalled: Boolean;
    AbrirEdicaoCalled: Boolean;
    UltimoAtivoNaEdicao: StatusRegistroEnum;
    UltimoSentidoNaEdicao: SentidoOperacaoInterna;
    UltimaConfiguracaoCustoNaEdicao: ConfiguracaoCustoOperacaoInterna;
    AtualizarIndicadoresChamadas: Integer;
    UltimoVinculoOpInternaId: string;
    LastInfo: string;
    LastWarning: string;
    LastError: string;
    procedure ShowInformation(const AMessage: string);
    procedure ShowWarning(const AMessage: string);
    procedure ShowError(const AMessage: string);
    function ShowDangerQuestion(const AMessage: string): Boolean;
    function ShowQuestion(const AMessage: string): Boolean;
    procedure StartWaiting(const AMensagem: string = '');
    procedure LogWaiting(const AMensagem: string);
    procedure EndWaiting;
    function AtivarEdicao(const AChave: string): Boolean;
    function AtivarInclusao(const AChave: string = '@inclusao'): Boolean;
    function AbrirEdicao(const AOperacao: OperacaoInternaEtd): Boolean;
    function AbrirInclusao: Boolean;
    procedure AtualizarIndicadoresPadrao;
    procedure AbrirVinculoTiposVendas(const AOperacaoInternaId: string);
  end;

  TOperacoesInternasCadastroViewSpy = class(TInterfacedObject, IOperacoesInternasCadastroView)
  public
    ValidationCalled: Boolean;
    ValidationInvalidCount: Integer;
    LastValidationField: string;
    LastError: string;
    procedure ShowInformation(const AMessage: string);
    procedure ShowWarning(const AMessage: string);
    procedure ShowError(const AMessage: string);
    function ShowDangerQuestion(const AMessage: string): Boolean;
    function ShowQuestion(const AMessage: string): Boolean;
    procedure StartWaiting(const AMensagem: string = '');
    procedure LogWaiting(const AMensagem: string);
    procedure EndWaiting;
    procedure ShowValidation(const AValidacao: ValidationEntityOutput);
  end;

  TOperacoesInternasDatasetStub = class(TInterfacedObject, INextDatasetDefinition<TOperacaoInternaSelecionada>)
  public
    HasSelection: Boolean;
    Selected: TOperacaoInternaSelecionada;
    function GetResultOperation(): IDataSetResultOperations;
    function GetColumnsDef: TGridColumnDefinitions;
    function GetFiltersDef(): TFilterDefinition;
    function GetDatasetId: string;
    function GetDataSet: TDataSet;
    procedure Search(const ACriteria: TFilterCriteria);
    procedure Refresh;
    procedure Clear;
    function LoadColumnLayout: TDatasetColumnLayout;
    procedure SaveColumnLayout(const AEntries: TColumnLayoutEntries);
    procedure ResetColumnLayout;
    function TryGetSelected(out ASelected: TOperacaoInternaSelecionada): Boolean;
  end;

  TStubOperacoesInternasRepository = class(IOperacoesInternasRepository)
  public
    StoredEntity: OperacaoInternaEtd;
    UltimaEntidadeSalva: OperacaoInternaEtd;
    PossuiUso: Boolean;
    PostCalled: Boolean;
    PutCalled: Boolean;
    UltimoAtivoSalvo: StatusRegistroEnum;
    constructor Create;
    destructor Destroy; override;
    function Post(Input: OperacaoInternaEtd): OperacaoInternaEtd; override;
    function Put(Input: OperacaoInternaEtd): OperacaoInternaEtd; override;
    function GetById(const Id: string): OperacaoInternaEtd; override;
    function ListCurrentAndActives(const CurrentId: string): OperacoesInternasEtd; override;
    function PossuiUsoEmDocumentos(const Id: string): Boolean; override;
  end;

  TDefinirOpPadraoStub = class(TInterfacedObject, IDefinirOperacaoInternaPadraoUseCase)
  public
    Called: Boolean;
    LastTipo: TipoOperacaoInternaPadraoEnum;
    LastOpId: string;
    procedure Executar(ATipo: TipoOperacaoInternaPadraoEnum; const AOperacaoInternaId: string);
  end;

  TObterUsosOpPadraoStub = class(TInterfacedObject, IObterUsosOperacaoInternaPadraoUseCase)
  public
    UsosRetornados: TipoOperacaoInternaPadraoSet;
    LastOpId: string;
    function Executar(const AOperacaoInternaId: string): TipoOperacaoInternaPadraoSet;
  end;

  [TestFixture]
  TTestOperacoesInternasPresenters = class
  private
    FAuthSpy: TAuthorizationServiceSpy;
    FAuthIntf: IAuthorizationService;
    FViewSpy: TOperacoesInternasViewSpy;
    FViewIntf: IOperacoesInternasView;
    FCadViewSpy: TOperacoesInternasCadastroViewSpy;
    FCadViewIntf: IOperacoesInternasCadastroView;
    FDatasetStub: TOperacoesInternasDatasetStub;
    FDatasetIntf: INextDatasetDefinition<TOperacaoInternaSelecionada>;
    FRepo: TStubOperacoesInternasRepository;
    FObterUseCase: ObterOperacaoInternaPorIdUseCase;
    FSalvarUseCase: SalvarOperacaoInternaUseCase;
    FRemoverUseCase: RemoverOperacaoInternaUseCase;
    FDefinirPadraoStub: TDefinirOpPadraoStub;
    FDefinirPadraoIntf: IDefinirOperacaoInternaPadraoUseCase;
    FObterUsosStub: TObterUsosOpPadraoStub;
    FObterUsosIntf: IObterUsosOperacaoInternaPadraoUseCase;
    FPresenter: TOperacoesInternasPresenter;
    FCadPresenter: TOperacoesInternasCadastroPresenter;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveAutorizarPesquisaComMOD001;
    [Test]
    procedure DeveSolicitarInclusaoComMOD002EReutilizarAbaAberta;
    [Test]
    procedure DeveSolicitarEdicaoComMOD003ETratarRestauracaoComMOD006;
    [Test]
    procedure DeveEnviarParaLixeiraComMOD005;
    [Test]
    procedure DeveDefinirOperacaoPadraoComMOD031EAuditarSucesso;
    [Test]
    procedure DeveSalvarComMOD004ERetornarValidacaoQuandoDescricaoInvalida;
    [Test]
    procedure DeveFormatarUsosOperacaoPadraoNaOrdemEsperada;
    [Test]
    procedure DeveAbrirVinculoTiposVendasComMOD007;
    [Test]
    procedure DeveRejeitarInclusaoSemSentidoInformado;
    [Test]
    procedure DeveIncluirNaoClassificadaComConfiguracaoCreditoEAuditarMOD004;
    [Test]
    procedure DeveLimparConfiguracaoCreditoAoAlterarParaSaida;
    [Test]
    procedure DeveRejeitarAlteracaoSentidoClassificadoQuandoEmUso;
    [Test]
    procedure DevePreservarSentidoECreditoNaLixeiraENaRestauracao;
  end;

implementation

uses
  TipoComunsUnit;

{ TAuthorizationServiceSpy }

function TAuthorizationServiceSpy.Authorize(const AProcessCode: string; AAction: TAuthorizationAction;
  const ATable: string): TAuthorizationResult;
begin
  Result := Authorize(AProcessCode, AAction, ATable, '');
end;

function TAuthorizationServiceSpy.Authorize(const AProcessCode: string; AAction: TAuthorizationAction;
  const ATable, ABusinessKey: string): TAuthorizationResult;
var
  Len: Integer;
begin
  Len := Length(AuthCalls);
  SetLength(AuthCalls, Len + 1);
  AuthCalls[Len].ProcessCode := AProcessCode;
  AuthCalls[Len].Action := AAction;
  AuthCalls[Len].TableName := ATable;
  AuthCalls[Len].BusinessKey := ABusinessKey;

  if SameText(DenyProcessCode, AProcessCode) then
    Result.Outcome := aoDenied
  else
    Result.Outcome := aoAllowed;
end;

procedure TAuthorizationServiceSpy.RecordSuccess(const AProcessCode: string; AAction: TAuthorizationAction;
  const ATable, ABusinessKey, AMessage: string);
var
  Len: Integer;
begin
  Len := Length(SuccessAudits);
  SetLength(SuccessAudits, Len + 1);
  SuccessAudits[Len].ProcessCode := AProcessCode;
  SuccessAudits[Len].Action := AAction;
  SuccessAudits[Len].TableName := ATable;
  SuccessAudits[Len].BusinessKey := ABusinessKey;
  SuccessAudits[Len].MessageText := AMessage;
end;

procedure TAuthorizationServiceSpy.RecordFailure(const AProcessCode: string; AAction: TAuthorizationAction;
  const ATable, ABusinessKey, AMessage: string);
begin
end;

procedure TAuthorizationServiceSpy.RecordMessage(const AProcessCode: string; AAction: TAuthorizationAction;
  const ATable, ABusinessKey, AMessage: string);
begin
end;

procedure TAuthorizationServiceSpy.SetComunicator(AComunicator: IAuthorizationComunicator);
begin
end;

{ TOperacoesInternasViewSpy }

procedure TOperacoesInternasViewSpy.ShowInformation(const AMessage: string); begin LastInfo := AMessage; end;
procedure TOperacoesInternasViewSpy.ShowWarning(const AMessage: string); begin LastWarning := AMessage; end;
procedure TOperacoesInternasViewSpy.ShowError(const AMessage: string); begin LastError := AMessage; end;
function TOperacoesInternasViewSpy.ShowDangerQuestion(const AMessage: string): Boolean; begin Result := DangerQuestionResult; end;
function TOperacoesInternasViewSpy.ShowQuestion(const AMessage: string): Boolean; begin Result := QuestionResult; end;
procedure TOperacoesInternasViewSpy.StartWaiting(const AMensagem: string); begin end;
procedure TOperacoesInternasViewSpy.LogWaiting(const AMensagem: string); begin end;
procedure TOperacoesInternasViewSpy.EndWaiting; begin end;
function TOperacoesInternasViewSpy.AtivarEdicao(const AChave: string): Boolean; begin Result := AtivarEdicaoResult; end;
function TOperacoesInternasViewSpy.AtivarInclusao(const AChave: string): Boolean; begin Result := AtivarInclusaoResult; end;

function TOperacoesInternasViewSpy.AbrirEdicao(const AOperacao: OperacaoInternaEtd): Boolean;
begin
  AbrirEdicaoCalled := True;
  UltimoAtivoNaEdicao := AOperacao.Ativo;
  UltimoSentidoNaEdicao := AOperacao.Sentido;
  UltimaConfiguracaoCustoNaEdicao := AOperacao.ConfiguracaoCusto;
  Result := True;
end;

function TOperacoesInternasViewSpy.AbrirInclusao: Boolean;
begin
  AbrirInclusaoCalled := True;
  Result := True;
end;

procedure TOperacoesInternasViewSpy.AtualizarIndicadoresPadrao;
begin
  Inc(AtualizarIndicadoresChamadas);
end;

procedure TOperacoesInternasViewSpy.AbrirVinculoTiposVendas(const AOperacaoInternaId: string);
begin
  UltimoVinculoOpInternaId := AOperacaoInternaId;
end;

{ TOperacoesInternasCadastroViewSpy }

procedure TOperacoesInternasCadastroViewSpy.ShowInformation(const AMessage: string); begin end;
procedure TOperacoesInternasCadastroViewSpy.ShowWarning(const AMessage: string); begin end;
procedure TOperacoesInternasCadastroViewSpy.ShowError(const AMessage: string); begin LastError := AMessage; end;
function TOperacoesInternasCadastroViewSpy.ShowDangerQuestion(const AMessage: string): Boolean; begin Result := True; end;
function TOperacoesInternasCadastroViewSpy.ShowQuestion(const AMessage: string): Boolean; begin Result := True; end;
procedure TOperacoesInternasCadastroViewSpy.StartWaiting(const AMensagem: string); begin end;
procedure TOperacoesInternasCadastroViewSpy.LogWaiting(const AMensagem: string); begin end;
procedure TOperacoesInternasCadastroViewSpy.EndWaiting; begin end;

procedure TOperacoesInternasCadastroViewSpy.ShowValidation(const AValidacao: ValidationEntityOutput);
begin
  ValidationCalled := True;
  ValidationInvalidCount := Length(AValidacao.Validations);
  if ValidationInvalidCount > 0 then
    LastValidationField := AValidacao.Validations[0].FieldName
  else
    LastValidationField := '';
end;

{ TOperacoesInternasDatasetStub }

function TOperacoesInternasDatasetStub.GetResultOperation(): IDataSetResultOperations; begin Result := nil; end;
function TOperacoesInternasDatasetStub.GetColumnsDef: TGridColumnDefinitions; begin Result := nil; end;
function TOperacoesInternasDatasetStub.GetFiltersDef(): TFilterDefinition; begin Result := Default(TFilterDefinition); end;
function TOperacoesInternasDatasetStub.GetDatasetId: string; begin Result := 'operacoes.internas'; end;
function TOperacoesInternasDatasetStub.GetDataSet: TDataSet; begin Result := nil; end;
procedure TOperacoesInternasDatasetStub.Search(const ACriteria: TFilterCriteria); begin end;
procedure TOperacoesInternasDatasetStub.Refresh; begin end;
procedure TOperacoesInternasDatasetStub.Clear; begin end;
function TOperacoesInternasDatasetStub.LoadColumnLayout: TDatasetColumnLayout; begin Result := Default(TDatasetColumnLayout); end;
procedure TOperacoesInternasDatasetStub.SaveColumnLayout(const AEntries: TColumnLayoutEntries); begin end;
procedure TOperacoesInternasDatasetStub.ResetColumnLayout; begin end;

function TOperacoesInternasDatasetStub.TryGetSelected(out ASelected: TOperacaoInternaSelecionada): Boolean;
begin
  Result := HasSelection;
  if Result then
    ASelected := Selected
  else
    ASelected := Default(TOperacaoInternaSelecionada);
end;

{ TStubOperacoesInternasRepository }

constructor TStubOperacoesInternasRepository.Create;
begin
  inherited Create(nil);
end;

destructor TStubOperacoesInternasRepository.Destroy;
begin
  FreeAndNil(UltimaEntidadeSalva);
  FreeAndNil(StoredEntity);
  inherited;
end;

function TStubOperacoesInternasRepository.GetById(const Id: string): OperacaoInternaEtd;
begin
  if StoredEntity = nil then
    Exit(nil);

  Result := OperacaoInternaEtd(StoredEntity.Clone());
end;

function TStubOperacoesInternasRepository.ListCurrentAndActives(const CurrentId: string): OperacoesInternasEtd;
begin
  Result := OperacoesInternasEtd.Create;
end;

function TStubOperacoesInternasRepository.PossuiUsoEmDocumentos(const Id: string): Boolean;
begin
  Result := PossuiUso;
end;

function TStubOperacoesInternasRepository.Post(Input: OperacaoInternaEtd): OperacaoInternaEtd;
begin
  PostCalled := True;
  UltimoAtivoSalvo := Input.Ativo;
  FreeAndNil(UltimaEntidadeSalva);
  UltimaEntidadeSalva := OperacaoInternaEtd(Input.Clone());
  Result := OperacaoInternaEtd(Input.Clone());
end;

function TStubOperacoesInternasRepository.Put(Input: OperacaoInternaEtd): OperacaoInternaEtd;
begin
  PutCalled := True;
  UltimoAtivoSalvo := Input.Ativo;
  FreeAndNil(UltimaEntidadeSalva);
  UltimaEntidadeSalva := OperacaoInternaEtd(Input.Clone());
  Result := OperacaoInternaEtd(Input.Clone());
end;

{ TDefinirOpPadraoStub }

procedure TDefinirOpPadraoStub.Executar(ATipo: TipoOperacaoInternaPadraoEnum; const AOperacaoInternaId: string);
begin
  Called := True;
  LastTipo := ATipo;
  LastOpId := AOperacaoInternaId;
end;

{ TObterUsosOpPadraoStub }

function TObterUsosOpPadraoStub.Executar(const AOperacaoInternaId: string): TipoOperacaoInternaPadraoSet;
begin
  LastOpId := AOperacaoInternaId;
  Result := UsosRetornados;
end;

{ TTestOperacoesInternasPresenters }

procedure TTestOperacoesInternasPresenters.Setup;
begin
  FAuthSpy := TAuthorizationServiceSpy.Create;
  FAuthIntf := FAuthSpy;
  FViewSpy := TOperacoesInternasViewSpy.Create;
  FViewIntf := FViewSpy;
  FCadViewSpy := TOperacoesInternasCadastroViewSpy.Create;
  FCadViewIntf := FCadViewSpy;
  FDatasetStub := TOperacoesInternasDatasetStub.Create;
  FDatasetIntf := FDatasetStub;
  FRepo := TStubOperacoesInternasRepository.Create;
  FObterUseCase := ObterOperacaoInternaPorIdUseCase.Create(FRepo);
  FSalvarUseCase := SalvarOperacaoInternaUseCase.Create(FRepo);
  FRemoverUseCase := RemoverOperacaoInternaUseCase.Create(FRepo);
  FDefinirPadraoStub := TDefinirOpPadraoStub.Create;
  FDefinirPadraoIntf := FDefinirPadraoStub;
  FObterUsosStub := TObterUsosOpPadraoStub.Create;
  FObterUsosIntf := FObterUsosStub;

  FPresenter := TOperacoesInternasPresenter.Create(
    FViewIntf, FDatasetIntf, FAuthIntf, FObterUseCase, FRemoverUseCase, FDefinirPadraoIntf);
  FCadPresenter := TOperacoesInternasCadastroPresenter.Create(
    FCadViewIntf, FAuthIntf, FSalvarUseCase, FObterUsosIntf);
end;

procedure TTestOperacoesInternasPresenters.TearDown;
begin
  FreeAndNil(FCadPresenter);
  FreeAndNil(FPresenter);
  FObterUsosIntf := nil;
  FDefinirPadraoIntf := nil;
  FreeAndNil(FRemoverUseCase);
  FreeAndNil(FSalvarUseCase);
  FreeAndNil(FObterUseCase);
  FreeAndNil(FRepo);
  FDatasetIntf := nil;
  FCadViewIntf := nil;
  FViewIntf := nil;
  FAuthIntf := nil;
end;

procedure TTestOperacoesInternasPresenters.DeveAutorizarPesquisaComMOD001;
begin
  Assert.IsTrue(FPresenter.AutorizarPesquisa);
  Assert.AreEqual(1, Length(FAuthSpy.AuthCalls));
  Assert.AreEqual('MOD001', FAuthSpy.AuthCalls[0].ProcessCode);
  Assert.AreEqual(Ord(aaVisualizar), Ord(FAuthSpy.AuthCalls[0].Action));
  Assert.AreEqual('OP_INTERNAS', FAuthSpy.AuthCalls[0].TableName);
end;

procedure TTestOperacoesInternasPresenters.DeveSolicitarInclusaoComMOD002EReutilizarAbaAberta;
begin
  FViewSpy.AtivarInclusaoResult := True;
  Assert.IsTrue(FPresenter.SolicitarInclusao);
  Assert.AreEqual(0, Length(FAuthSpy.AuthCalls));
  Assert.IsFalse(FViewSpy.AbrirInclusaoCalled);

  FViewSpy.AtivarInclusaoResult := False;
  Assert.IsTrue(FPresenter.SolicitarInclusao);
  Assert.AreEqual(1, Length(FAuthSpy.AuthCalls));
  Assert.AreEqual('MOD002', FAuthSpy.AuthCalls[0].ProcessCode);
  Assert.AreEqual(Ord(aaInserir), Ord(FAuthSpy.AuthCalls[0].Action));
  Assert.IsTrue(FViewSpy.AbrirInclusaoCalled);
end;

procedure TTestOperacoesInternasPresenters.DeveSolicitarEdicaoComMOD003ETratarRestauracaoComMOD006;
begin
  FDatasetStub.HasSelection := True;
  FDatasetStub.Selected.Id := 'OP-1';
  FDatasetStub.Selected.SeqId := 12;
  FDatasetStub.Selected.Descricao := 'VENDA';
  FDatasetStub.Selected.Ativo := saLixeira;
  FRepo.StoredEntity := OperacaoInternaEtd.Create('OP-1', 12, 'VENDA', Now, Now, saLixeira, nil, soiNaoClassificada, ConfiguracaoCustoOperacaoInterna.Vazia);
  FViewSpy.QuestionResult := True;

  Assert.IsTrue(FPresenter.SolicitarEdicao);
  Assert.AreEqual(2, Length(FAuthSpy.AuthCalls));
  Assert.AreEqual('MOD003', FAuthSpy.AuthCalls[0].ProcessCode);
  Assert.AreEqual('12', FAuthSpy.AuthCalls[0].BusinessKey);
  Assert.AreEqual('MOD006', FAuthSpy.AuthCalls[1].ProcessCode);
  Assert.AreEqual(Ord(aaAlterar), Ord(FAuthSpy.AuthCalls[1].Action));
  Assert.AreEqual('12', FAuthSpy.AuthCalls[1].BusinessKey);
  Assert.IsTrue(FViewSpy.AbrirEdicaoCalled);
  Assert.AreEqual(Ord(saAtivo), Ord(FViewSpy.UltimoAtivoNaEdicao));
end;

procedure TTestOperacoesInternasPresenters.DeveEnviarParaLixeiraComMOD005;
begin
  FDatasetStub.HasSelection := True;
  FDatasetStub.Selected.Id := 'OP-2';
  FDatasetStub.Selected.SeqId := 15;
  FDatasetStub.Selected.Descricao := 'DEVOLUCAO';
  FDatasetStub.Selected.Ativo := saAtivo;
  FRepo.StoredEntity := OperacaoInternaEtd.Create('OP-2', 15, 'DEVOLUCAO', Now, Now, saAtivo, nil, soiNaoClassificada, ConfiguracaoCustoOperacaoInterna.Vazia);
  FViewSpy.DangerQuestionResult := True;

  Assert.IsTrue(FPresenter.EnviarParaLixeira);
  Assert.AreEqual(1, Length(FAuthSpy.AuthCalls));
  Assert.AreEqual('MOD005', FAuthSpy.AuthCalls[0].ProcessCode);
  Assert.AreEqual(Ord(aaExcluir), Ord(FAuthSpy.AuthCalls[0].Action));
  Assert.AreEqual('15', FAuthSpy.AuthCalls[0].BusinessKey);
  Assert.IsTrue(FRepo.PutCalled);
  Assert.AreEqual(Ord(saLixeira), Ord(FRepo.UltimoAtivoSalvo));
end;

procedure TTestOperacoesInternasPresenters.DeveDefinirOperacaoPadraoComMOD031EAuditarSucesso;
begin
  FDatasetStub.HasSelection := True;
  FDatasetStub.Selected.Id := 'OP-3';
  FDatasetStub.Selected.SeqId := 20;
  FDatasetStub.Selected.Descricao := 'VENDA PDV';

  Assert.IsTrue(FPresenter.DefinirComoPadrao(toipNFCe));
  Assert.AreEqual(1, Length(FAuthSpy.AuthCalls));
  Assert.AreEqual('MOD031', FAuthSpy.AuthCalls[0].ProcessCode);
  Assert.AreEqual(Ord(aaValidar), Ord(FAuthSpy.AuthCalls[0].Action));
  Assert.AreEqual('20', FAuthSpy.AuthCalls[0].BusinessKey);
  Assert.IsTrue(FDefinirPadraoStub.Called);
  Assert.AreEqual('OP-3', FDefinirPadraoStub.LastOpId);
  Assert.AreEqual(1, Length(FAuthSpy.SuccessAudits));
  Assert.AreEqual('20 - VENDA PDV', FAuthSpy.SuccessAudits[0].MessageText);
  Assert.AreEqual(1, FViewSpy.AtualizarIndicadoresChamadas);

  Assert.IsTrue(FPresenter.DefinirComoPadrao(toipAjusteEstoque));
  Assert.AreEqual(2, Length(FAuthSpy.SuccessAudits));
  Assert.AreEqual('20 - VENDA PDV - Nota de ajuste de estoque', FAuthSpy.SuccessAudits[1].MessageText);
end;

procedure TTestOperacoesInternasPresenters.DeveSalvarComMOD004ERetornarValidacaoQuandoDescricaoInvalida;
var
  Rascunho: OperacaoInternaEtd;
begin
  Rascunho := OperacaoInternaEtd.Create;
  try
    Rascunho.Descricao := 'A';
    Rascunho.Sentido := soiEntrada;
    Assert.IsFalse(FCadPresenter.Salvar(Rascunho));
    Assert.AreEqual(1, Length(FAuthSpy.AuthCalls));
    Assert.AreEqual('MOD004', FAuthSpy.AuthCalls[0].ProcessCode);
    Assert.AreEqual(Ord(aaSalvar), Ord(FAuthSpy.AuthCalls[0].Action));
    Assert.AreEqual('', FAuthSpy.AuthCalls[0].BusinessKey);
    Assert.IsTrue(FCadViewSpy.ValidationCalled);
    Assert.IsTrue(FCadViewSpy.ValidationInvalidCount > 0);
    Assert.IsFalse(FRepo.PostCalled);
    Assert.AreEqual(0, Length(FAuthSpy.SuccessAudits));

    Rascunho.Descricao := 'VENDA NORMAL';
    Assert.IsTrue(FCadPresenter.Salvar(Rascunho));
    Assert.IsTrue(FRepo.PostCalled);
    Assert.AreEqual(1, Length(FAuthSpy.SuccessAudits));
    Assert.AreEqual('MOD004', FAuthSpy.SuccessAudits[0].ProcessCode);
    Assert.AreEqual(Ord(aaSalvar), Ord(FAuthSpy.SuccessAudits[0].Action));
    Assert.AreEqual('OP_INTERNAS', FAuthSpy.SuccessAudits[0].TableName);
  finally
    Rascunho.Free;
  end;
end;

procedure TTestOperacoesInternasPresenters.DeveFormatarUsosOperacaoPadraoNaOrdemEsperada;
var
  Usos: TipoOperacaoInternaPadraoSet;
begin
  FObterUsosStub.UsosRetornados := [toipNFCe, toipAjusteEstoque, toipNFCeComplementar];
  Usos := FCadPresenter.ObterUsosPadrao('OP-9');

  Assert.AreEqual('OP-9', FObterUsosStub.LastOpId);
  Assert.AreEqual('NFC-e, Nota de ajuste de estoque, NFC-e complementar',
    FormatarUsosOperacaoInternaPadrao(Usos));
end;

procedure TTestOperacoesInternasPresenters.DeveAbrirVinculoTiposVendasComMOD007;
begin
  FDatasetStub.HasSelection := True;
  FDatasetStub.Selected.Id := 'OP-7';
  FDatasetStub.Selected.SeqId := 33;
  FDatasetStub.Selected.Descricao := 'VENDA BALCAO';

  Assert.IsTrue(FPresenter.SolicitarVinculoTiposVendas);
  Assert.AreEqual(1, Length(FAuthSpy.AuthCalls));
  Assert.AreEqual('MOD007', FAuthSpy.AuthCalls[0].ProcessCode);
  Assert.AreEqual(Ord(aaVisualizar), Ord(FAuthSpy.AuthCalls[0].Action));
  Assert.AreEqual('33', FAuthSpy.AuthCalls[0].BusinessKey);
  Assert.AreEqual('OP-7', FViewSpy.UltimoVinculoOpInternaId);

  FViewSpy.UltimoVinculoOpInternaId := '';
  FAuthSpy.DenyProcessCode := 'MOD007';
  Assert.IsFalse(FPresenter.SolicitarVinculoTiposVendas);
  Assert.AreEqual('', FViewSpy.UltimoVinculoOpInternaId);
end;

procedure TTestOperacoesInternasPresenters.DeveRejeitarInclusaoSemSentidoInformado;
var
  Rascunho: OperacaoInternaEtd;
begin
  Rascunho := OperacaoInternaEtd.Create;
  try
    Rascunho.Descricao := 'OPERACAO SEM SENTIDO';

    Assert.IsFalse(FCadPresenter.Salvar(Rascunho));
    Assert.IsTrue(FCadViewSpy.ValidationCalled);
    Assert.AreEqual('Sentido', FCadViewSpy.LastValidationField);
    Assert.IsFalse(FRepo.PostCalled);
    Assert.AreEqual(0, Length(FAuthSpy.SuccessAudits));
  finally
    Rascunho.Free;
  end;
end;

procedure TTestOperacoesInternasPresenters.DeveIncluirNaoClassificadaComConfiguracaoCreditoEAuditarMOD004;
var
  Rascunho: OperacaoInternaEtd;
begin
  Rascunho := OperacaoInternaEtd.Create;
  try
    Rascunho.Descricao := 'OPERACAO MISTA';
    Rascunho.Sentido := soiNaoClassificada;
    Rascunho.ConfiguracaoCusto := ConfiguracaoCustoOperacaoInterna.Create(
      PermissaoCreditoNullable.Create(pcoNecessitaAvaliacao),
      PermissaoCreditoNullable.Create(pcoPermite)
    );

    Assert.IsTrue(FCadPresenter.Salvar(Rascunho));
    Assert.IsTrue(FRepo.PostCalled);
    Assert.IsNotNull(FRepo.UltimaEntidadeSalva);
    Assert.AreEqual(Ord(soiNaoClassificada), Ord(FRepo.UltimaEntidadeSalva.Sentido));
    Assert.IsTrue(FRepo.UltimaEntidadeSalva.ConfiguracaoCusto.CreditoRegular.HasValue);
    Assert.AreEqual(Ord(pcoNecessitaAvaliacao),
      Ord(FRepo.UltimaEntidadeSalva.ConfiguracaoCusto.CreditoRegular.Value));
    Assert.IsTrue(FRepo.UltimaEntidadeSalva.ConfiguracaoCusto.CreditoMonofasico.HasValue);
    Assert.AreEqual(Ord(pcoPermite),
      Ord(FRepo.UltimaEntidadeSalva.ConfiguracaoCusto.CreditoMonofasico.Value));
    Assert.AreEqual(1, Length(FAuthSpy.SuccessAudits));
    Assert.AreEqual('MOD004', FAuthSpy.SuccessAudits[0].ProcessCode);
    Assert.AreEqual(Ord(aaSalvar), Ord(FAuthSpy.SuccessAudits[0].Action));
    Assert.AreEqual('OP_INTERNAS', FAuthSpy.SuccessAudits[0].TableName);
  finally
    Rascunho.Free;
  end;
end;

procedure TTestOperacoesInternasPresenters.DeveLimparConfiguracaoCreditoAoAlterarParaSaida;
var
  ConfiguracaoInicial: ConfiguracaoCustoOperacaoInterna;
  Rascunho: OperacaoInternaEtd;
begin
  ConfiguracaoInicial := ConfiguracaoCustoOperacaoInterna.Create(
    PermissaoCreditoNullable.Create(pcoPermite),
    PermissaoCreditoNullable.Create(pcoNecessitaAvaliacao)
  );
  FRepo.StoredEntity := OperacaoInternaEtd.Create(
    'OP-10', 40, 'COMPRA', Now, Now, saAtivo, nil, soiEntrada, ConfiguracaoInicial);
  FRepo.PossuiUso := False;

  Rascunho := OperacaoInternaEtd(FRepo.StoredEntity.Clone());
  try
    Rascunho.Sentido := soiSaida;
    Rascunho.ConfiguracaoCusto := ConfiguracaoInicial;

    Assert.IsTrue(FCadPresenter.Salvar(Rascunho));
    Assert.IsTrue(FRepo.PutCalled);
    Assert.IsNotNull(FRepo.UltimaEntidadeSalva);
    Assert.AreEqual(Ord(soiSaida), Ord(FRepo.UltimaEntidadeSalva.Sentido));
    Assert.IsFalse(FRepo.UltimaEntidadeSalva.ConfiguracaoCusto.PossuiAlgumValor);
    Assert.AreEqual(1, Length(FAuthSpy.SuccessAudits));
    Assert.AreEqual('MOD004', FAuthSpy.SuccessAudits[0].ProcessCode);
  finally
    Rascunho.Free;
  end;
end;

procedure TTestOperacoesInternasPresenters.DeveRejeitarAlteracaoSentidoClassificadoQuandoEmUso;
var
  Rascunho: OperacaoInternaEtd;
begin
  FRepo.StoredEntity := OperacaoInternaEtd.Create(
    'OP-11', 41, 'VENDA', Now, Now, saAtivo, nil, soiSaida,
    ConfiguracaoCustoOperacaoInterna.Vazia);
  FRepo.PossuiUso := True;

  Rascunho := OperacaoInternaEtd(FRepo.StoredEntity.Clone());
  try
    Rascunho.Sentido := soiEntrada;

    Assert.IsFalse(FCadPresenter.Salvar(Rascunho));
    Assert.IsTrue(FCadViewSpy.ValidationCalled);
    Assert.AreEqual('Sentido', FCadViewSpy.LastValidationField);
    Assert.IsFalse(FRepo.PutCalled);
    Assert.AreEqual(0, Length(FAuthSpy.SuccessAudits));
  finally
    Rascunho.Free;
  end;
end;

procedure TTestOperacoesInternasPresenters.DevePreservarSentidoECreditoNaLixeiraENaRestauracao;
var
  Configuracao: ConfiguracaoCustoOperacaoInterna;
begin
  Configuracao := ConfiguracaoCustoOperacaoInterna.Create(
    PermissaoCreditoNullable.Create(pcoNecessitaAvaliacao),
    PermissaoCreditoNullable.Create(pcoPermite)
  );

  FDatasetStub.HasSelection := True;
  FDatasetStub.Selected.Id := 'OP-12';
  FDatasetStub.Selected.SeqId := 42;
  FDatasetStub.Selected.Descricao := 'COMPRA ESPECIAL';
  FDatasetStub.Selected.Ativo := saAtivo;
  FRepo.StoredEntity := OperacaoInternaEtd.Create(
    'OP-12', 42, 'COMPRA ESPECIAL', Now, Now, saAtivo, nil, soiEntrada, Configuracao);
  FViewSpy.DangerQuestionResult := True;

  Assert.IsTrue(FPresenter.EnviarParaLixeira);
  Assert.IsTrue(FRepo.PutCalled);
  Assert.IsNotNull(FRepo.UltimaEntidadeSalva);
  Assert.AreEqual(Ord(saLixeira), Ord(FRepo.UltimaEntidadeSalva.Ativo));
  Assert.AreEqual(Ord(soiEntrada), Ord(FRepo.UltimaEntidadeSalva.Sentido));
  Assert.IsTrue(FRepo.UltimaEntidadeSalva.ConfiguracaoCusto.IsEqualTo(Configuracao));

  FreeAndNil(FRepo.StoredEntity);
  FRepo.StoredEntity := OperacaoInternaEtd(FRepo.UltimaEntidadeSalva.Clone());
  FDatasetStub.Selected.Ativo := saLixeira;
  FViewSpy.QuestionResult := True;
  FViewSpy.AbrirEdicaoCalled := False;

  Assert.IsTrue(FPresenter.SolicitarEdicao);
  Assert.IsTrue(FViewSpy.AbrirEdicaoCalled);
  Assert.AreEqual(Ord(saAtivo), Ord(FViewSpy.UltimoAtivoNaEdicao));
  Assert.AreEqual(Ord(soiEntrada), Ord(FViewSpy.UltimoSentidoNaEdicao));
  Assert.IsTrue(FViewSpy.UltimaConfiguracaoCustoNaEdicao.IsEqualTo(Configuracao));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestOperacoesInternasPresenters);

end.
