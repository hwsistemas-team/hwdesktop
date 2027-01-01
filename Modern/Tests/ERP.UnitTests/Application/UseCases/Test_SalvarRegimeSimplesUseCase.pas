unit Test_SalvarRegimeSimplesUseCase;

interface

uses
  DUnitX.TestFramework,
  Contnrs,
  ISessionContextUnit,
  IDataAtualProviderUnit,
  CreateEntityUseCaseOutputUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit,
  SalvarRegimeSimplesUseCaseUnit,
  FakeTransactionUnit,
  FakeDatabaseConnectionUnit,
  FakeDataAtualProviderUnit,
  FakeConfiguracoesRepositoryUnit,
  StubSessionContextUnit,
  StubRegimesSimplesRepositoryUnit;

type
  [TestFixture]
  TTestSalvarRegimeSimplesUseCase = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: TFakeDatabaseConnection;
    FSession: ISessionContext;
    FRegimesRepo: TRegimesSimplesRepositoryStub;
    FDataAtual: TFakeDataAtualProvider;
    FDataAtualIntf: IDataAtualProvider;
    FConfigsRepo: TFakeConfiguracoesRepository;
    FUseCase: ISalvarRegimeSimplesUseCase;
    FRascunhos: TObjectList;
    function Rascunho(const AId: string; AInicio: TDate; AFim: TDateTime;
      ARegime: RegimeApuracaoSimples = rasIbsCbsNoDAS; AEmpresaId: Integer = 0;
      ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples = trisNaoInformado): RegimeSimplesEtd;
    procedure Semear(const AId: string; AEmpresaId: Integer; AInicio: TDate; AFim: TDateTime;
      ARegime: RegimeApuracaoSimples = rasIbsCbsNoDAS);
    function Salvar(ARascunho: RegimeSimplesEtd; AImpacto: ImpactoSalvarRegime): CreateEntityUseCaseOutPut;
    procedure VerificarAceite(const ARegimeEmpresa: string; ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
      ARegime: RegimeApuracaoSimples);
    procedure VerificarRecusa(const ARegimeEmpresa: string; ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
      ARegime: RegimeApuracaoSimples; const AMensagemEsperada: string);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveRegistrarNovaVigenciaFutura;

    [Test]
    procedure DeveEncerrarVigenciaIniciadaQuandoImpactoAutorizado;

    [Test]
    procedure DeveRejeitarEncerramentoQuandoImpactoNaoFoiAutorizado;

    [Test]
    procedure DeveRejeitarQuandoODiaVirouEntreAvaliacaoEGravacao;

    [Test]
    procedure DeveRejeitarQuandoODiaViraDentroDaTransacao;

    [Test]
    procedure DeveAlterarVigenciaFutura;

    [Test]
    procedure DeveAlterarVigenciaIniciadaAberta;

    [Test]
    procedure DeveEncerrarVigenciaManualmenteQuandoImpactoAutorizado;

    [Test]
    procedure DeveRemoverFimDaVigenciaQuandoImpactoAutorizado;

    [Test]
    procedure DeveRejeitarRemoverFimQuandoExisteVigenciaPosterior;

    [Test]
    procedure DeveRejeitarFimInformadoNaInclusao;

    [Test]
    procedure DeveDevolverValidacaoSemAbrirTransacaoQuandoCamposInvalidos;

    [Test]
    procedure DeveDesfazerQuandoRegistrarSobrepoeOutraVigencia;

    [Test]
    procedure DeveDesfazerQuandoAlterarFuturaSobrepoeOutraVigencia;

    [Test]
    [Test]
    procedure DeveDesfazerTransacaoQuandoInserirFalha;

    [Test]
    procedure DeveDesfazerTransacaoQuandoDefinirFimNaoAtualizaNenhumaLinha;

    [Test]
    procedure DeveUsarEmpresaDaSessaoEIgnorarAEmpresaDoRascunho;

    [Test]
    procedure DeveRejeitarAlteracaoDeVigenciaDeOutraEmpresa;

    [Test]
    procedure NaoDeveConsiderarVigenciasDeOutraEmpresaNaSobreposicao;

    [Test]
    procedure DeveLerHojeUmaVezPorGravacao;

    [Test]
    procedure DeveConfirmarELiberarTransacao;

    [Test]
    procedure DevePropagarFalhaDoCommitELiberarSaida;

    [Test]
    procedure DeveAceitarCombinacoesCoerentesDeTipoRegimeIbsCbs;

    [Test]
    procedure DeveRejeitarCombinacoesIncoerentesDeTipoRegimeIbsCbs;

    [Test]
    procedure DeveRejeitarTipoRegimeIbsCbsForaDoDominio;

    [Test]
    procedure DeveSalvarVigenciaComTipoRegimeTres;
  end;

  TDataAtualQueViraNaGravacao = class(TInterfacedObject, IDataAtualProvider)
  private
    FRegimesRepo: TRegimesSimplesRepositoryStub;
  public
    constructor Create(ARegimesRepo: TRegimesSimplesRepositoryStub);
    function Hoje: TDate;
  end;

  TContadorDeLiberacao = class
  public
    Liberacoes: Integer;
  end;

  TEntidadeRastreada = class(RegimeSimplesEtd)
  private
    FContador: TContadorDeLiberacao;
  public
    constructor CreateRastreada(const AOrigem: RegimeSimplesEtd; AContador: TContadorDeLiberacao);
    destructor Destroy; override;
  end;

  TStubComSaidaRastreada = class(TRegimesSimplesRepositoryStub)
  private
    FContador: TContadorDeLiberacao;
  public
    constructor Create(AContador: TContadorDeLiberacao);
    function Inserir(const AVigencia: RegimeSimplesEtd): RegimeSimplesEtd; override;
  end;

implementation

uses
  SysUtils,
  EValidacaoNegocioUnit,
  AvaliarSalvarRegimeSimplesUseCaseUnit;

const
  EMPRESA_ID = 3;
  OUTRA_EMPRESA_ID = 4;
  MSG_TIPO_FORA_DOMINIO = 'Informe um tipo de regime IBS/CBS (NF-e / NFC-e) válido (não informado ou de 1 a 4).';
  MSG_REGIME_SEM_TIPO = 'Com o tipo de regime IBS/CBS (NF-e / NFC-e) não informado, o regime IBS/CBS (NFS-e) deve ser "1 - IBS/CBS no DAS" ou ' +
    '"2 - IBS regular e CBS no DAS".';
  MSG_TIPO_DO_CRT_1 = 'Para o CRT 1, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser não informado ou 1.';
  MSG_TIPO_DO_CRT_2 = 'Para o CRT 2, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser não informado ou 1.';
  MSG_TIPO_DO_CRT_3 = 'Para o CRT 3, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser 2, 3 ou 4.';

{ TTestSalvarRegimeSimplesUseCase }

procedure TTestSalvarRegimeSimplesUseCase.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FConnection := TFakeDatabaseConnection.Create(FTransactionState);
  FSession := TSessionContextStub.Create(EMPRESA_ID);
  FSession.SetEmpresa(EMPRESA_ID, 'Alfa', '');
  FRegimesRepo := TRegimesSimplesRepositoryStub.Create;
  FDataAtual := TFakeDataAtualProvider.Create(DataDeTeste(2026, 12, 2));
  FDataAtualIntf := FDataAtual;
  FConfigsRepo := TFakeConfiguracoesRepository.Create;
  FConfigsRepo.RegimeEmpresa := 'SIMPLES';
  FUseCase := SalvarRegimeSimplesUseCase.Create(FConnection, FSession, FRegimesRepo, FDataAtualIntf,
    FConfigsRepo);
  FRascunhos := TObjectList.Create(True);
end;

procedure TTestSalvarRegimeSimplesUseCase.TearDown;
begin
  FRascunhos.Free;
  FUseCase := nil;
  FDataAtualIntf := nil;
  FDataAtual := nil;
  FConfigsRepo.Free;
  FRegimesRepo.Free;
  FSession := nil;
  FConnection.Free;
  FTransactionState.Free;
end;

function TTestSalvarRegimeSimplesUseCase.Rascunho(const AId: string; AInicio: TDate;
  AFim: TDateTime; ARegime: RegimeApuracaoSimples; AEmpresaId: Integer;
  ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples): RegimeSimplesEtd;
begin
  if AEmpresaId = 0 then
    AEmpresaId := EMPRESA_ID;

  Result := NovaVigenciaDeTeste(AId, AEmpresaId, AInicio, AFim, ARegime, ATpRegimeIbsCbs);
  FRascunhos.Add(Result);
end;

procedure TTestSalvarRegimeSimplesUseCase.Semear(const AId: string; AEmpresaId: Integer;
  AInicio: TDate; AFim: TDateTime; ARegime: RegimeApuracaoSimples);
var
  vigencia: RegimeSimplesEtd;
begin
  vigencia := NovaVigenciaDeTeste(AId, AEmpresaId, AInicio, AFim, ARegime);
  try
    FRegimesRepo.Semear(vigencia);
  finally
    vigencia.Free;
  end;
end;

function TTestSalvarRegimeSimplesUseCase.Salvar(ARascunho: RegimeSimplesEtd;
  AImpacto: ImpactoSalvarRegime): CreateEntityUseCaseOutPut;
begin
  Result := FUseCase.Executar(ARascunho, AImpacto);
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveRegistrarNovaVigenciaFutura;
var
  saida: CreateEntityUseCaseOutPut;
begin
  saida := Salvar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM), isrNenhum);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.IsTrue(saida.OutputObj is RegimeSimplesEtd);
    Assert.IsTrue(RegimeSimplesEtd(saida.OutputObj).Id <> '');
    Assert.AreEqual(1, FRegimesRepo.InserirChamadas);
    Assert.AreEqual(0, FRegimesRepo.AtualizarChamadas);
    Assert.AreEqual(0, FRegimesRepo.DefinirFimChamadas);
    Assert.AreEqual(1, FRegimesRepo.ListarParaGravacaoChamadas);
    Assert.AreEqual(0, FRegimesRepo.ListarChamadas);
    Assert.IsTrue(FTransactionState.CommitCalled);
    Assert.IsFalse(FTransactionState.RollbackCalled);
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveEncerrarVigenciaIniciadaQuandoImpactoAutorizado;
var
  saida: CreateEntityUseCaseOutPut;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM);

  saida := Salvar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM, rasAmbosRegulares, 0,
    trisSnRegimeRegular), isrEncerraVigenciaIniciada);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.AreEqual(1, FRegimesRepo.DefinirFimChamadas);
    Assert.AreEqual('A1', FRegimesRepo.UltimoIdFimDefinido);
    Assert.IsTrue(Trunc(FRegimesRepo.UltimoFimDefinido) = Trunc(DataDeTeste(2026, 12, 31)));
    Assert.AreEqual(1, FRegimesRepo.InserirChamadas);
    Assert.IsTrue(FRegimesRepo.Armazenada('A1').FimVigencia.HasValue);
    Assert.IsTrue(FTransactionState.CommitCalled);
    Assert.IsFalse(FTransactionState.RollbackCalled);
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveRejeitarEncerramentoQuandoImpactoNaoFoiAutorizado;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM);

  Assert.WillRaise(
    procedure
    begin
      Salvar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM), isrNenhum).Free;
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FRegimesRepo.DefinirFimChamadas);
  Assert.AreEqual(0, FRegimesRepo.InserirChamadas);
  Assert.AreEqual(1, FRegimesRepo.Quantidade);
  Assert.IsFalse(FRegimesRepo.Armazenada('A1').FimVigencia.HasValue);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveRejeitarQuandoODiaVirouEntreAvaliacaoEGravacao;
var
  avaliar: IAvaliarSalvarRegimeSimplesUseCase;
  rascunhoAvaliado: RegimeSimplesEtd;
  impacto: ImpactoSalvarRegime;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 12, 2), SEM_FIM);
  rascunhoAvaliado := Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM);

  avaliar := AvaliarSalvarRegimeSimplesUseCase.Create(FSession, FRegimesRepo, FDataAtualIntf, FConfigsRepo);
  try
    FDataAtual.DataAtual := DataDeTeste(2026, 12, 1);
    impacto := avaliar.Executar(rascunhoAvaliado).Impacto;
  finally
    avaliar := nil;
  end;

  Assert.IsTrue(impacto = isrNenhum, 'Na vespera a vigencia aberta ainda e futura');

  FDataAtual.DataAtual := DataDeTeste(2026, 12, 2);

  Assert.WillRaise(
    procedure
    begin
      Salvar(rascunhoAvaliado, impacto).Free;
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FRegimesRepo.DefinirFimChamadas);
  Assert.AreEqual(0, FRegimesRepo.InserirChamadas);
  Assert.IsTrue(FTransactionState.RollbackCalled);
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveRejeitarQuandoODiaViraDentroDaTransacao;
var
  dataAtual: IDataAtualProvider;
  useCase: ISalvarRegimeSimplesUseCase;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 12, 2), SEM_FIM);

  // Impacto autorizado na vespera (isrNenhum); o relogio vira apos a listagem bloqueada.
  dataAtual := TDataAtualQueViraNaGravacao.Create(FRegimesRepo);
  useCase := SalvarRegimeSimplesUseCase.Create(FConnection, FSession, FRegimesRepo, dataAtual, FConfigsRepo);
  try
    Assert.WillRaise(
      procedure
      begin
        useCase.Executar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM), isrNenhum).Free;
      end,
      EValidacaoNegocio
    );

    Assert.AreEqual(0, FRegimesRepo.DefinirFimChamadas);
    Assert.AreEqual(0, FRegimesRepo.InserirChamadas);
    Assert.IsTrue(FTransactionState.RollbackCalled);
    Assert.IsFalse(FTransactionState.CommitCalled);
  finally
    useCase := nil;
    dataAtual := nil;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveAlterarVigenciaFutura;
var
  saida: CreateEntityUseCaseOutPut;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM, rasIbsCbsNoDAS);

  saida := Salvar(Rascunho('F1', DataDeTeste(2027, 7, 1), SEM_FIM, rasAmbosRegulares, 0,
    trisSnRegimeRegular), isrNenhum);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.AreEqual(1, FRegimesRepo.AtualizarChamadas);
    Assert.AreEqual(0, FRegimesRepo.InserirChamadas);
    Assert.IsTrue(FRegimesRepo.Armazenada('F1').Regime = rasAmbosRegulares);
    Assert.IsTrue(Trunc(FRegimesRepo.Armazenada('F1').InicioVigencia) = Trunc(DataDeTeste(2027, 7, 1)));
    Assert.IsTrue(FTransactionState.CommitCalled);
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveAlterarVigenciaIniciadaAberta;
var
  saida: CreateEntityUseCaseOutPut;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM, rasIbsCbsNoDAS);

  saida := Salvar(Rascunho('A1', DataDeTeste(2026, 1, 1), SEM_FIM, rasAmbosRegulares, 0,
    trisSnRegimeRegular), isrNenhum);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.AreEqual(1, FRegimesRepo.AtualizarChamadas);
    Assert.AreEqual(0, FRegimesRepo.DefinirFimChamadas);
    Assert.IsTrue(FRegimesRepo.Armazenada('A1').Regime = rasAmbosRegulares);
    Assert.IsTrue(FTransactionState.CommitCalled);
    Assert.IsFalse(FTransactionState.RollbackCalled);
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveEncerrarVigenciaManualmenteQuandoImpactoAutorizado;
var
  saida: CreateEntityUseCaseOutPut;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM, rasIbsCbsNoDAS);

  saida := Salvar(Rascunho('A1', DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31), rasIbsCbsNoDAS),
    isrEncerraVigenciaManual);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.AreEqual(1, FRegimesRepo.AtualizarChamadas);
    Assert.IsTrue(FRegimesRepo.Armazenada('A1').FimVigencia.HasValue);
    Assert.IsTrue(Trunc(FRegimesRepo.Armazenada('A1').FimVigencia.Value) = Trunc(DataDeTeste(2026, 12, 31)));
    Assert.IsTrue(FTransactionState.CommitCalled);
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveRemoverFimDaVigenciaQuandoImpactoAutorizado;
var
  saida: CreateEntityUseCaseOutPut;
begin
  Semear('C1', EMPRESA_ID, DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31), rasIbsCbsNoDAS);

  saida := Salvar(Rascunho('C1', DataDeTeste(2026, 1, 1), SEM_FIM, rasIbsCbsNoDAS), isrRemoveFimVigencia);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.AreEqual(1, FRegimesRepo.AtualizarChamadas);
    Assert.IsTrue(FRegimesRepo.Armazenada('C1').FimVigencia.IsNull);
    Assert.IsTrue(FTransactionState.CommitCalled);
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveRejeitarRemoverFimQuandoExisteVigenciaPosterior;
var
  saida: CreateEntityUseCaseOutPut;
begin
  Semear('C1', EMPRESA_ID, DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31), rasIbsCbsNoDAS);
  Semear('C2', EMPRESA_ID, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 6, 30), rasIbsCbsNoDAS);

  saida := Salvar(Rascunho('C1', DataDeTeste(2026, 1, 1), SEM_FIM, rasIbsCbsNoDAS), isrRemoveFimVigencia);
  try
    Assert.IsFalse(saida.Validation.IsValid());
    Assert.AreEqual(0, FRegimesRepo.AtualizarChamadas);
    Assert.IsTrue(FRegimesRepo.Armazenada('C1').FimVigencia.HasValue);
    Assert.IsTrue(FTransactionState.RollbackCalled);
    Assert.IsFalse(FTransactionState.CommitCalled);
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveRejeitarFimInformadoNaInclusao;
var
  saida: CreateEntityUseCaseOutPut;
begin
  saida := Salvar(Rascunho('', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31)), isrNenhum);
  try
    Assert.IsFalse(saida.Validation.IsValid());
    Assert.IsTrue(saida.OutputObj = nil);
    Assert.IsFalse(FConnection.BeginTransactionCalled);
    Assert.AreEqual(0, FRegimesRepo.InserirChamadas);
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveDevolverValidacaoSemAbrirTransacaoQuandoCamposInvalidos;
var
  saida: CreateEntityUseCaseOutPut;
begin
  saida := Salvar(Rascunho('', 0, SEM_FIM), isrNenhum);
  try
    Assert.IsFalse(saida.Validation.IsValid());
    Assert.IsTrue(saida.OutputObj = nil);
    Assert.IsFalse(FConnection.BeginTransactionCalled);
    Assert.AreEqual(0, FRegimesRepo.InserirChamadas);
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveDesfazerQuandoRegistrarSobrepoeOutraVigencia;
var
  saida: CreateEntityUseCaseOutPut;
begin
  Semear('E1', EMPRESA_ID, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31));

  saida := Salvar(Rascunho('', DataDeTeste(2027, 7, 1), SEM_FIM), isrNenhum);
  try
    Assert.IsFalse(saida.Validation.IsValid());
    Assert.IsTrue(saida.OutputObj = nil);
    Assert.AreEqual(0, FRegimesRepo.InserirChamadas);
    Assert.IsTrue(FTransactionState.RollbackCalled);
    Assert.IsFalse(FTransactionState.CommitCalled);
    Assert.IsTrue(FTransactionState.FreeTransactionCalled);
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveDesfazerQuandoAlterarFuturaSobrepoeOutraVigencia;
var
  saida: CreateEntityUseCaseOutPut;
begin
  Semear('E1', EMPRESA_ID, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 6, 30));
  Semear('E2', EMPRESA_ID, DataDeTeste(2027, 7, 1), DataDeTeste(2027, 12, 31));

  saida := Salvar(Rascunho('E2', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31)), isrNenhum);
  try
    Assert.IsFalse(saida.Validation.IsValid());
    Assert.AreEqual(0, FRegimesRepo.AtualizarChamadas);
    Assert.IsTrue(FTransactionState.RollbackCalled);
    Assert.IsFalse(FTransactionState.CommitCalled);
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveDesfazerTransacaoQuandoInserirFalha;
begin
  FRegimesRepo.FalharNoInserir := True;

  Assert.WillRaise(
    procedure
    begin
      Salvar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM), isrNenhum).Free;
    end,
    Exception
  );

  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveDesfazerTransacaoQuandoDefinirFimNaoAtualizaNenhumaLinha;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM);
  FRegimesRepo.RetornarFalsoNoDefinirFim := True;

  Assert.WillRaise(
    procedure
    begin
      Salvar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM), isrEncerraVigenciaIniciada).Free;
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FRegimesRepo.InserirChamadas);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveUsarEmpresaDaSessaoEIgnorarAEmpresaDoRascunho;
var
  saida: CreateEntityUseCaseOutPut;
begin
  saida := Salvar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM, rasIbsCbsNoDAS, 99), isrNenhum);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.AreEqual(EMPRESA_ID, RegimeSimplesEtd(saida.OutputObj).CodEmpresa);
    Assert.AreEqual(EMPRESA_ID, FRegimesRepo.UltimaEmpresaListada);
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveRejeitarAlteracaoDeVigenciaDeOutraEmpresa;
var
  saida: CreateEntityUseCaseOutPut;
begin
  Semear('X1', OUTRA_EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);

  saida := Salvar(Rascunho('X1', DataDeTeste(2027, 2, 1), SEM_FIM), isrNenhum);
  try
    Assert.IsFalse(saida.Validation.IsValid());
    Assert.AreEqual(0, FRegimesRepo.AtualizarChamadas);
    Assert.IsTrue(Trunc(FRegimesRepo.Armazenada('X1').InicioVigencia) = Trunc(DataDeTeste(2027, 1, 1)));
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.NaoDeveConsiderarVigenciasDeOutraEmpresaNaSobreposicao;
var
  saida: CreateEntityUseCaseOutPut;
begin
  Semear('X1', OUTRA_EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM, rasAmbosRegulares);

  saida := Salvar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM), isrNenhum);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.AreEqual(0, FRegimesRepo.DefinirFimChamadas);
    Assert.IsFalse(FRegimesRepo.Armazenada('X1').FimVigencia.HasValue);
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveLerHojeUmaVezPorGravacao;
begin
  Salvar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM), isrNenhum).Free;

  Assert.AreEqual(1, FDataAtual.Chamadas);
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveConfirmarELiberarTransacao;
begin
  Salvar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM), isrNenhum).Free;

  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
  Assert.AreEqual(0, FTransactionState.TransacoesAbertas);
end;

procedure TTestSalvarRegimeSimplesUseCase.VerificarAceite(const ARegimeEmpresa: string;
  ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples; ARegime: RegimeApuracaoSimples);
var
  inicio: TDate;
  saida: CreateEntityUseCaseOutPut;
  gravada: RegimeSimplesEtd;
begin
  FConfigsRepo.RegimeEmpresa := ARegimeEmpresa;
  // Cada gravação começa um ano depois da anterior, para não colidir com a vigência aberta.
  inicio := DataDeTeste(2027 + FRegimesRepo.Quantidade, 1, 1);

  saida := Salvar(Rascunho('', inicio, SEM_FIM, ARegime, 0, ATpRegimeIbsCbs), isrNenhum);
  try
    Assert.IsTrue(saida.Validation.IsValid(), ARegimeEmpresa + ' com tpRegimeIBSCBS ' +
      IntToStr(Ord(ATpRegimeIbsCbs)) + ' e regimeRegularOuSN ' + IntToStr(Ord(ARegime)));
    gravada := FRegimesRepo.Armazenada(RegimeSimplesEtd(saida.OutputObj).Id);
    Assert.IsTrue(gravada.Regime = ARegime);
    Assert.IsTrue(gravada.TpRegimeIbsCbs = ATpRegimeIbsCbs);
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.VerificarRecusa(const ARegimeEmpresa: string;
  ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples; ARegime: RegimeApuracaoSimples; const AMensagemEsperada: string);
var
  saida: CreateEntityUseCaseOutPut;
begin
  FConfigsRepo.RegimeEmpresa := ARegimeEmpresa;

  saida := Salvar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM, ARegime, 0, ATpRegimeIbsCbs), isrNenhum);
  try
    Assert.AreEqual(1, Length(saida.Validation.Validations), AMensagemEsperada);
    Assert.AreEqual(AMensagemEsperada, saida.Validation.Validations[0].Detail);
    Assert.IsFalse(FConnection.BeginTransactionCalled);
    Assert.AreEqual(0, FRegimesRepo.InserirChamadas);
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveAceitarCombinacoesCoerentesDeTipoRegimeIbsCbs;
begin
  VerificarAceite('SIMPLES', trisSnRegimeRegular, rasAmbosRegulares);
  VerificarAceite('SIMPLES / EXCESSO', trisSnRegimeRegular, rasAmbosRegulares);
  VerificarAceite('SIMPLES', trisSnRegimeRegular, rasCbsNoDASIbsRegular);
  VerificarAceite('SIMPLES / EXCESSO', trisSnRegimeRegular, rasCbsNoDASIbsRegular);
  VerificarAceite('SIMPLES', trisNaoInformado, rasIbsCbsNoDAS);
  VerificarAceite('SIMPLES / EXCESSO', trisNaoInformado, rasIbsCbsNoDAS);
  VerificarAceite('SIMPLES / EXCESSO', trisNaoInformado, rasCbsNoDASIbsRegular);
  VerificarAceite('LUCRO REAL', trisPendenteCrt1, rasIbsCbsNoDAS);
  VerificarAceite('LUCRO PRESUMIDO', trisPendenteCrt2, rasIbsCbsNoDAS);
  VerificarAceite('LUCRO REAL', trisPendenteRegimeRegular, rasAmbosRegulares);
  VerificarAceite('LUCRO REAL', trisPendenteRegimeRegular, rasCbsNoDASIbsRegular);
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveRejeitarCombinacoesIncoerentesDeTipoRegimeIbsCbs;
begin
  VerificarRecusa('SIMPLES', trisNaoInformado, rasAmbosRegulares, MSG_REGIME_SEM_TIPO);
  VerificarRecusa('SIMPLES / EXCESSO', trisNaoInformado, rasAmbosRegulares, MSG_REGIME_SEM_TIPO);
  VerificarRecusa('SIMPLES', trisSnRegimeRegular, rasIbsCbsNoDAS,
    'Com o tipo de regime IBS/CBS (NF-e / NFC-e) 1, o regime IBS/CBS (NFS-e) deve ser "2 - IBS regular e CBS no DAS" ou ' +
    '"3 - IBS/CBS no regime regular".');
  VerificarRecusa('SIMPLES', trisPendenteCrt1, rasIbsCbsNoDAS, MSG_TIPO_DO_CRT_1);
  VerificarRecusa('SIMPLES / EXCESSO', trisPendenteCrt2, rasCbsNoDASIbsRegular, MSG_TIPO_DO_CRT_2);
  VerificarRecusa('LUCRO REAL', trisNaoInformado, rasIbsCbsNoDAS, MSG_TIPO_DO_CRT_3);
  VerificarRecusa('LUCRO PRESUMIDO', trisSnRegimeRegular, rasAmbosRegulares, MSG_TIPO_DO_CRT_3);
  VerificarRecusa('LUCRO REAL', trisPendenteCrt2, rasCbsNoDASIbsRegular,
    'Com o tipo de regime IBS/CBS (NF-e / NFC-e) 3, o regime IBS/CBS (NFS-e) deve ser "1 - IBS/CBS no DAS".');
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveRejeitarTipoRegimeIbsCbsForaDoDominio;
begin
  VerificarRecusa('SIMPLES', TipoRegimeIbsCbsSimples(5), rasIbsCbsNoDAS, MSG_TIPO_FORA_DOMINIO);
  VerificarRecusa('SIMPLES', TipoRegimeIbsCbsSimples(-1), rasIbsCbsNoDAS, MSG_TIPO_FORA_DOMINIO);
end;

procedure TTestSalvarRegimeSimplesUseCase.DeveSalvarVigenciaComTipoRegimeTres;
var
  saida: CreateEntityUseCaseOutPut;
begin
  FConfigsRepo.RegimeEmpresa := 'LUCRO REAL';

  saida := Salvar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM, rasIbsCbsNoDAS, 0,
    trisPendenteCrt2), isrNenhum);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.IsTrue(RegimeSimplesEtd(saida.OutputObj).TpRegimeIbsCbs = trisPendenteCrt2);
    Assert.IsTrue(FRegimesRepo.Armazenada('NOVO-1').TpRegimeIbsCbs = trisPendenteCrt2);
    Assert.IsTrue(FTransactionState.CommitCalled);
  finally
    saida.Free;
  end;
end;

procedure TTestSalvarRegimeSimplesUseCase.DevePropagarFalhaDoCommitELiberarSaida;
var
  contador: TContadorDeLiberacao;
  stub: TStubComSaidaRastreada;
  useCase: ISalvarRegimeSimplesUseCase;
  mensagem: string;
begin
  contador := TContadorDeLiberacao.Create;
  stub := TStubComSaidaRastreada.Create(contador);
  try
    FTransactionState.FalharNoCommit := True;

    useCase := SalvarRegimeSimplesUseCase.Create(FConnection, FSession, stub, FDataAtualIntf, FConfigsRepo);
    try
      mensagem := '';
      try
        useCase.Executar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM), isrNenhum).Free;
      except
        on E: Exception do
          mensagem := E.Message;
      end;

      Assert.AreEqual('Falha simulada no commit', mensagem);
      Assert.AreEqual(1, FTransactionState.CommitChamadas);
      Assert.AreEqual(1, FTransactionState.RollbackChamadas);
      Assert.AreEqual(1, contador.Liberacoes, 'a saida deve ser liberada');
      Assert.AreEqual(0, FTransactionState.TransacoesAbertas);
    finally
      useCase := nil;
    end;
  finally
    stub.Free;
    contador.Free;
  end;
end;

constructor TEntidadeRastreada.CreateRastreada(const AOrigem: RegimeSimplesEtd;
  AContador: TContadorDeLiberacao);
begin
  inherited Create(AOrigem.Id, AOrigem.CodEmpresa, AOrigem.InicioVigencia,
    AOrigem.FimVigencia, AOrigem.Regime, AOrigem.DataCadastro, AOrigem.DataAlteracao);
  FContador := AContador;
end;

destructor TEntidadeRastreada.Destroy;
begin
  Inc(FContador.Liberacoes);
  inherited;
end;

constructor TStubComSaidaRastreada.Create(AContador: TContadorDeLiberacao);
begin
  inherited Create;
  FContador := AContador;
end;

function TStubComSaidaRastreada.Inserir(const AVigencia: RegimeSimplesEtd): RegimeSimplesEtd;
var
  armazenada: RegimeSimplesEtd;
begin
  armazenada := inherited Inserir(AVigencia);
  try
    Result := TEntidadeRastreada.CreateRastreada(armazenada, FContador);
  finally
    armazenada.Free;
  end;
end;

constructor TDataAtualQueViraNaGravacao.Create(ARegimesRepo: TRegimesSimplesRepositoryStub);
begin
  inherited Create;
  FRegimesRepo := ARegimesRepo;
end;

function TDataAtualQueViraNaGravacao.Hoje: TDate;
begin
  if FRegimesRepo.ListarParaGravacaoChamadas > 0 then
    Result := DataDeTeste(2026, 12, 2)
  else
    Result := DataDeTeste(2026, 12, 1);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSalvarRegimeSimplesUseCase);

end.
