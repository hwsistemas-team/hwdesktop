unit Test_SalvarAliquotasEfetivasSimplesUseCase;

interface

uses
  DUnitX.TestFramework,
  Contnrs,
  ISessionContextUnit,
  TipoComunsUnit,
  BooleanNullableUnit,
  BcdNullableUnit,
  BcdTestSupportUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit,
  AliquotasSimplesTypesUnit,
  AliquotasEfetivasSimplesEtdUnit,
  AliquotasEfetivasSimplesSalvarOutputUnit,
  ValidationEntityOutputUnit,
  SalvarAliquotasEfetivasSimplesUseCaseUnit,
  FakeTransactionUnit,
  FakeDatabaseConnectionUnit,
  StubSessionContextUnit,
  StubRegimesSimplesRepositoryUnit,
  StubAliquotasEfetivasSimplesRepositoryUnit;

type
  [TestFixture]
  TTestSalvarAliquotasEfetivasSimplesUseCase = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: TFakeDatabaseConnection;
    FSession: ISessionContext;
    FRegimesRepo: TRegimesSimplesRepositoryStub;
    FAliquotasRepo: TAliquotasEfetivasSimplesRepositoryStub;
    FUseCase: ISalvarAliquotasEfetivasSimplesUseCase;
    FEntidades: TObjectList;
    function Aliquota(const AId, APeriodo: string): AliquotasEfetivasSimplesEtd;
    procedure SemearAliquota(const AId: string; AEmpresaId: Integer; const APeriodo: string);
    procedure SemearRegime(const AId: string; AInicio: TDate; AFim: TDateTime;
      ARegime: RegimeApuracaoSimples);
    function Salvar(const AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesSalvarOutput;
    procedure VerificarAvisoIbs(const AAvisos: TArrayString);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveInserirLinhaNova;

    [Test]
    procedure DeveInserirLinhaTodaVazia;

    [Test]
    procedure DeveRejeitarInclusaoDuplicada;

    [Test]
    procedure DevePermitirMesmoPeriodoEmOutraEmpresa;

    [Test]
    procedure DeveAtualizarLinhaExistente;

    [Test]
    procedure DeveRejeitarAlteracaoDePeriodo;

    [Test]
    procedure DeveRejeitarAlteracaoDeLinhaInexistente;

    [Test]
    procedure DeveUsarEmpresaDaSessaoEIgnorarAEmpresaDoRascunho;

    [Test]
    procedure DeveValidarSemAbrirTransacaoQuandoPeriodoInvalido;

    [Test]
    procedure DeveGerarAvisoQuandoIbsPreenchidoComRegime2NoPrimeiroDia;

    [Test]
    procedure DeveGerarAvisoQuandoIbsPreenchidoComRegime2NoUltimoDia;

    [Test]
    procedure DeveGerarAvisoQuandoRegimeE3NoMesInteiro;

    [Test]
    procedure NaoDeveGerarAvisoQuandoRegime3ApenasEmParteDoMes;

    [Test]
    procedure NaoDeveGerarAvisoQuandoRegime2SemIbs;

    [Test]
    procedure NaoDeveGerarAvisoQuandoVigenciaDeRegimeEIncoerente;

    [Test]
    procedure NaoDeveGerarAvisoQuandoRegime1;

    [Test]
    procedure DeveDesfazerTransacaoQuandoInsercaoFalha;

    [Test]
    procedure DeveDesfazerTransacaoQuandoAtualizacaoFalha;

    [Test]
    procedure DeveDesfazerTransacaoQuandoLeituraDoPeriodoFalha;

    [Test]
    procedure DeveConfirmarELiberarTransacao;

    [Test]
    procedure DevePreservarZeroEAusenteNaGravacao;

    [Test]
    procedure DevePropagarFalhaDoCommitELiberarSaida;

    [Test]
    procedure DeveGravarAliquotasComCincoCasasSemPerda;

    [Test]
    procedure DeveAtualizarAliquotasComCincoCasasSemPerda;

    [Test]
    procedure NaoDeveGravarAliquotaComPrecisaoInvalida;
  end;

  TContadorDeLiberacao = class
  public
    Liberacoes: Integer;
  end;

  TAliquotaRastreada = class(AliquotasEfetivasSimplesEtd)
  private
    FContador: TContadorDeLiberacao;
  public
    constructor CreateRastreada(const AOrigem: AliquotasEfetivasSimplesEtd;
      AContador: TContadorDeLiberacao);
    destructor Destroy; override;
  end;

  TStubComSaidaRastreada = class(TAliquotasEfetivasSimplesRepositoryStub)
  private
    FContador: TContadorDeLiberacao;
  public
    constructor Create(AContador: TContadorDeLiberacao);
    function Inserir(const AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd; override;
  end;

implementation

uses
  SysUtils;

const
  EMPRESA_ID = 3;
  OUTRA_EMPRESA_ID = 4;

{ TTestSalvarAliquotasEfetivasSimplesUseCase }

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FConnection := TFakeDatabaseConnection.Create(FTransactionState);
  FSession := TSessionContextStub.Create(EMPRESA_ID);
  FSession.SetEmpresa(EMPRESA_ID, 'Alfa', '');
  FRegimesRepo := TRegimesSimplesRepositoryStub.Create;
  FAliquotasRepo := TAliquotasEfetivasSimplesRepositoryStub.Create;
  FUseCase := SalvarAliquotasEfetivasSimplesUseCase.Create(FConnection, FSession,
    FAliquotasRepo, FRegimesRepo);
  FEntidades := TObjectList.Create(True);
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.TearDown;
begin
  FEntidades.Free;
  FUseCase := nil;
  FAliquotasRepo.Free;
  FRegimesRepo.Free;
  FSession := nil;
  FConnection.Free;
  FTransactionState.Free;
end;

function TTestSalvarAliquotasEfetivasSimplesUseCase.Aliquota(const AId,
  APeriodo: string): AliquotasEfetivasSimplesEtd;
begin
  Result := NovaAliquotaDeTeste(AId, EMPRESA_ID, APeriodo);
  FEntidades.Add(Result);
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.SemearAliquota(const AId: string;
  AEmpresaId: Integer; const APeriodo: string);
var
  aliquotas: AliquotasEfetivasSimplesEtd;
begin
  aliquotas := NovaAliquotaDeTeste(AId, AEmpresaId, APeriodo);
  try
    FAliquotasRepo.Semear(aliquotas);
  finally
    aliquotas.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.SemearRegime(const AId: string;
  AInicio: TDate; AFim: TDateTime; ARegime: RegimeApuracaoSimples);
var
  vigencia: RegimeSimplesEtd;
begin
  vigencia := NovaVigenciaDeTeste(AId, EMPRESA_ID, AInicio, AFim, ARegime);
  try
    FRegimesRepo.Semear(vigencia);
  finally
    vigencia.Free();
  end;
end;

function TTestSalvarAliquotasEfetivasSimplesUseCase.Salvar(
  const AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesSalvarOutput;
begin
  Result := FUseCase.Executar(AAliquotas);
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.VerificarAvisoIbs(
  const AAvisos: TArrayString);
begin
  Assert.AreEqual(1, Length(AAvisos));
  Assert.IsTrue(Pos('Período 01/2027', AAvisos[0]) > 0, AAvisos[0]);
  Assert.IsTrue(Pos('IBS', AAvisos[0]) > 0, AAvisos[0]);
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveInserirLinhaNova;
var
  saida: AliquotasEfetivasSimplesSalvarOutput;
begin
  saida := Salvar(Aliquota('', '202701'));
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.IsTrue(saida.Aliquotas <> nil);
    Assert.IsTrue(saida.Aliquotas.Id <> '');
    Assert.AreEqual(0, Length(saida.Avisos));
    Assert.AreEqual(1, FAliquotasRepo.InserirChamadas);
    Assert.AreEqual(0, FAliquotasRepo.AtualizarChamadas);
    Assert.AreEqual(1, FAliquotasRepo.ObterPorPeriodoChamadas);
    Assert.IsTrue(FTransactionState.CommitCalled);
    Assert.IsFalse(FTransactionState.RollbackCalled);
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveInserirLinhaTodaVazia;
var
  saida: AliquotasEfetivasSimplesSalvarOutput;
begin
  saida := Salvar(Aliquota('', '202702'));
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.IsTrue(saida.Aliquotas.FatorR.IsNull);
    Assert.IsFalse(saida.Aliquotas.AnexoI.TemValor);
    Assert.IsFalse(saida.Aliquotas.AnexoVSemRedistribuicao.TemValor);
    Assert.IsTrue(FTransactionState.CommitCalled);
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveRejeitarInclusaoDuplicada;
var
  saida: AliquotasEfetivasSimplesSalvarOutput;
  mensagem: string;
begin
  SemearAliquota('L1', EMPRESA_ID, '202701');

  saida := Salvar(Aliquota('', '202701'));
  try
    Assert.IsFalse(saida.Validation.IsValid());
    Assert.IsTrue(saida.Aliquotas = nil);
    mensagem := saida.Validation.Validations[0].Detail;
    Assert.IsTrue(Pos('Já existe linha para 01/2027; abra-a para alterar', mensagem) > 0, mensagem);
    Assert.AreEqual('Período', saida.Validation.Validations[0].Display);
    Assert.AreEqual(0, FAliquotasRepo.InserirChamadas);
    Assert.AreEqual(1, FAliquotasRepo.Quantidade);
    Assert.IsTrue(FTransactionState.RollbackCalled);
    Assert.IsFalse(FTransactionState.CommitCalled);
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DevePermitirMesmoPeriodoEmOutraEmpresa;
var
  saida: AliquotasEfetivasSimplesSalvarOutput;
begin
  SemearAliquota('X1', OUTRA_EMPRESA_ID, '202701');

  saida := Salvar(Aliquota('', '202701'));
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.AreEqual(1, FAliquotasRepo.InserirChamadas);
    Assert.AreEqual(2, FAliquotasRepo.Quantidade);
    Assert.IsTrue(FTransactionState.CommitCalled);
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveAtualizarLinhaExistente;
var
  rascunho: AliquotasEfetivasSimplesEtd;
  saida: AliquotasEfetivasSimplesSalvarOutput;
  armazenada: AliquotasEfetivasSimplesEtd;
begin
  SemearAliquota('L1', EMPRESA_ID, '202701');
  armazenada := FAliquotasRepo.Armazenada('L1');
  armazenada.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('1'),
    BcdNullable.NullInstance());

  rascunho := Aliquota('L1', '202701');
  rascunho.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('2'),
    BcdNullableDe('3'));
  rascunho.FatorR := BooleanNullable.Create(True);

  saida := Salvar(rascunho);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.AreEqual(0, FAliquotasRepo.InserirChamadas);
    Assert.AreEqual(1, FAliquotasRepo.AtualizarChamadas);
    Assert.IsTrue(FAliquotasRepo.Armazenada('L1').AnexoI.PCBS.IsEqualTo(BcdNullableDe('2')));
    Assert.IsTrue(FAliquotasRepo.Armazenada('L1').AnexoI.PIBS.IsEqualTo(BcdNullableDe('3')));
    Assert.IsTrue(FAliquotasRepo.Armazenada('L1').FatorR.Value);
    Assert.AreEqual('202701', FAliquotasRepo.Armazenada('L1').Periodo);
    Assert.IsTrue(FTransactionState.CommitCalled);
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveRejeitarAlteracaoDePeriodo;
var
  rascunho: AliquotasEfetivasSimplesEtd;
  saida: AliquotasEfetivasSimplesSalvarOutput;
  mensagem: string;
begin
  SemearAliquota('L1', EMPRESA_ID, '202701');

  rascunho := Aliquota('L1', '202702');
  saida := Salvar(rascunho);
  try
    Assert.IsFalse(saida.Validation.IsValid());
    mensagem := saida.Validation.Validations[0].Detail;
    Assert.IsTrue(Pos('período', LowerCase(mensagem)) > 0, mensagem);
    Assert.IsTrue(Pos('não pode ser alterado', mensagem) > 0, mensagem);
    Assert.AreEqual(0, FAliquotasRepo.AtualizarChamadas);
    Assert.AreEqual('202701', FAliquotasRepo.Armazenada('L1').Periodo);
    Assert.IsTrue(FTransactionState.RollbackCalled);
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveRejeitarAlteracaoDeLinhaInexistente;
var
  saida: AliquotasEfetivasSimplesSalvarOutput;
begin
  saida := Salvar(Aliquota('INEXISTENTE', '202701'));
  try
    Assert.IsFalse(saida.Validation.IsValid());
    Assert.IsTrue(Pos('não foi encontrada', saida.Validation.Validations[0].Detail) > 0);
    Assert.AreEqual(0, FAliquotasRepo.AtualizarChamadas);
    Assert.IsTrue(FTransactionState.RollbackCalled);
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveUsarEmpresaDaSessaoEIgnorarAEmpresaDoRascunho;
var
  rascunho: AliquotasEfetivasSimplesEtd;
  saida: AliquotasEfetivasSimplesSalvarOutput;
begin
  rascunho := NovaAliquotaDeTeste('', 99, '202701');
  FEntidades.Add(rascunho);

  saida := Salvar(rascunho);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.AreEqual(EMPRESA_ID, saida.Aliquotas.CodEmpresa);
    Assert.AreEqual(EMPRESA_ID, FRegimesRepo.UltimaEmpresaListada);
    Assert.AreEqual(EMPRESA_ID, FAliquotasRepo.UltimaEmpresaObtida);
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveValidarSemAbrirTransacaoQuandoPeriodoInvalido;
var
  saida: AliquotasEfetivasSimplesSalvarOutput;
begin
  saida := Salvar(Aliquota('', '2027'));
  try
    Assert.IsFalse(saida.Validation.IsValid());
    Assert.IsFalse(FConnection.BeginTransactionCalled);
    Assert.AreEqual(0, FAliquotasRepo.InserirChamadas);
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveGerarAvisoQuandoIbsPreenchidoComRegime2NoPrimeiroDia;
var
  rascunho: AliquotasEfetivasSimplesEtd;
  saida: AliquotasEfetivasSimplesSalvarOutput;
begin
  SemearRegime('R1', DataDeTeste(2027, 1, 1), SEM_FIM, rasCbsNoDASIbsRegular);

  rascunho := Aliquota('', '202701');
  rascunho.AnexoI := ParAliquotasSimples.Create(BcdNullable.NullInstance(),
    BcdNullableDe('1.5'));

  saida := Salvar(rascunho);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    VerificarAvisoIbs(saida.Avisos);
    Assert.IsTrue(FTransactionState.CommitCalled);
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveGerarAvisoQuandoIbsPreenchidoComRegime2NoUltimoDia;
var
  rascunho: AliquotasEfetivasSimplesEtd;
  saida: AliquotasEfetivasSimplesSalvarOutput;
begin
  SemearRegime('R1', DataDeTeste(2026, 1, 1), DataDeTeste(2027, 1, 30), rasIbsCbsNoDAS);
  SemearRegime('R2', DataDeTeste(2027, 1, 31), SEM_FIM, rasCbsNoDASIbsRegular);

  rascunho := Aliquota('', '202701');
  rascunho.AnexoII := ParAliquotasSimples.Create(BcdNullable.NullInstance(),
    BcdNullableDe('2'));

  saida := Salvar(rascunho);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    VerificarAvisoIbs(saida.Avisos);
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveGerarAvisoQuandoRegimeE3NoMesInteiro;
var
  saida: AliquotasEfetivasSimplesSalvarOutput;
begin
  SemearRegime('R1', DataDeTeste(2026, 1, 1), SEM_FIM, rasAmbosRegulares);

  saida := Salvar(Aliquota('', '202701'));
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.AreEqual(1, Length(saida.Avisos));
    Assert.IsTrue(Pos('não é necessária', saida.Avisos[0]) > 0, saida.Avisos[0]);
    Assert.IsTrue(FTransactionState.CommitCalled);
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.NaoDeveGerarAvisoQuandoRegime3ApenasEmParteDoMes;
var
  saida: AliquotasEfetivasSimplesSalvarOutput;
begin
  SemearRegime('R1', DataDeTeste(2026, 1, 1), DataDeTeste(2027, 1, 15), rasIbsCbsNoDAS);
  SemearRegime('R2', DataDeTeste(2027, 1, 16), SEM_FIM, rasAmbosRegulares);

  saida := Salvar(Aliquota('', '202701'));
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.AreEqual(0, Length(saida.Avisos));
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.NaoDeveGerarAvisoQuandoRegime2SemIbs;
var
  rascunho: AliquotasEfetivasSimplesEtd;
  saida: AliquotasEfetivasSimplesSalvarOutput;
begin
  SemearRegime('R1', DataDeTeste(2026, 1, 1), SEM_FIM, rasCbsNoDASIbsRegular);

  rascunho := Aliquota('', '202701');
  rascunho.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('1'),
    BcdNullable.NullInstance());

  saida := Salvar(rascunho);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.AreEqual(0, Length(saida.Avisos));
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.NaoDeveGerarAvisoQuandoVigenciaDeRegimeEIncoerente;
var
  vigencia: RegimeSimplesEtd;
  rascunho: AliquotasEfetivasSimplesEtd;
  saida: AliquotasEfetivasSimplesSalvarOutput;
begin
  vigencia := NovaVigenciaDeTeste('R1', EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM,
    rasCbsNoDASIbsRegular, trisPendenteCrt1);
  try
    FRegimesRepo.Semear(vigencia);
  finally
    vigencia.Free();
  end;

  rascunho := Aliquota('', '202701');
  rascunho.AnexoI := ParAliquotasSimples.Create(BcdNullable.NullInstance(),
    BcdNullableDe('1.5'));

  saida := Salvar(rascunho);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.AreEqual(0, Length(saida.Avisos));
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.NaoDeveGerarAvisoQuandoRegime1;
var
  rascunho: AliquotasEfetivasSimplesEtd;
  saida: AliquotasEfetivasSimplesSalvarOutput;
begin
  SemearRegime('R1', DataDeTeste(2026, 1, 1), SEM_FIM, rasIbsCbsNoDAS);

  rascunho := Aliquota('', '202701');
  rascunho.AnexoI := ParAliquotasSimples.Create(BcdNullable.NullInstance(),
    BcdNullableDe('1'));

  saida := Salvar(rascunho);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.AreEqual(0, Length(saida.Avisos));
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveDesfazerTransacaoQuandoInsercaoFalha;
begin
  FAliquotasRepo.FalharNoInserir := True;

  Assert.WillRaise(
    procedure
    begin
      Salvar(Aliquota('', '202701')).Free;
    end,
    Exception
  );

  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveDesfazerTransacaoQuandoAtualizacaoFalha;
begin
  SemearAliquota('L1', EMPRESA_ID, '202701');
  FAliquotasRepo.FalharNoAtualizar := True;

  Assert.WillRaise(
    procedure
    begin
      Salvar(Aliquota('L1', '202701')).Free;
    end,
    Exception
  );

  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveDesfazerTransacaoQuandoLeituraDoPeriodoFalha;
begin
  FAliquotasRepo.FalharNaObtencao := True;

  Assert.WillRaise(
    procedure
    begin
      Salvar(Aliquota('', '202701')).Free;
    end,
    Exception
  );

  Assert.AreEqual(0, FAliquotasRepo.InserirChamadas);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveConfirmarELiberarTransacao;
begin
  Salvar(Aliquota('', '202701')).Free;

  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
  Assert.AreEqual(0, FTransactionState.TransacoesAbertas);
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DevePreservarZeroEAusenteNaGravacao;
var
  rascunho: AliquotasEfetivasSimplesEtd;
  saida: AliquotasEfetivasSimplesSalvarOutput;
  armazenada: AliquotasEfetivasSimplesEtd;
begin
  rascunho := Aliquota('', '202701');
  rascunho.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('0'),
    BcdNullable.NullInstance());

  saida := Salvar(rascunho);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    armazenada := FAliquotasRepo.Armazenada(saida.Aliquotas.Id);
    Assert.IsTrue(armazenada.AnexoI.PCBS.HasValue);
    Assert.IsTrue(armazenada.AnexoI.PCBS.IsEqualTo(BcdNullableDe('0')));
    Assert.IsFalse(armazenada.AnexoI.PIBS.HasValue);
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DevePropagarFalhaDoCommitELiberarSaida;
var
  contador: TContadorDeLiberacao;
  stub: TStubComSaidaRastreada;
  useCase: ISalvarAliquotasEfetivasSimplesUseCase;
  mensagem: string;
begin
  contador := TContadorDeLiberacao.Create;
  stub := TStubComSaidaRastreada.Create(contador);
  try
    FTransactionState.FalharNoCommit := True;

    useCase := SalvarAliquotasEfetivasSimplesUseCase.Create(FConnection, FSession, stub, FRegimesRepo);
    try
      mensagem := '';
      try
        useCase.Executar(Aliquota('', '202701')).Free;
      except
        on E: Exception do
          mensagem := E.Message;
      end;

      Assert.AreEqual('Falha simulada no commit', mensagem);
      Assert.AreEqual(1, FTransactionState.CommitChamadas);
      Assert.AreEqual(1, FTransactionState.RollbackChamadas);
      Assert.AreEqual(1, contador.Liberacoes, 'a saída deve ser liberada');
      Assert.AreEqual(0, FTransactionState.TransacoesAbertas);
    finally
      useCase := nil;
    end;
  finally
    stub.Free;
    contador.Free;
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveGravarAliquotasComCincoCasasSemPerda;
var
  rascunho: AliquotasEfetivasSimplesEtd;
  saida: AliquotasEfetivasSimplesSalvarOutput;
  armazenada: AliquotasEfetivasSimplesEtd;
begin
  rascunho := Aliquota('', '202701');
  rascunho.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('1.23456'),
    BcdNullableDe('0.00001'));
  rascunho.AnexoV := ParAliquotasSimples.Create(BcdNullableDe('999.99999'),
    BcdNullable.NullInstance());

  saida := Salvar(rascunho);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.IsTrue(saida.Aliquotas <> nil);
    Assert.IsTrue(saida.Aliquotas.AnexoI.PCBS.IsEqualTo(BcdNullableDe('1.23456')));
    Assert.IsTrue(saida.Aliquotas.AnexoI.PIBS.IsEqualTo(BcdNullableDe('0.00001')));
    Assert.IsTrue(saida.Aliquotas.AnexoV.PCBS.IsEqualTo(BcdNullableDe('999.99999')));
    Assert.IsFalse(saida.Aliquotas.AnexoV.PIBS.HasValue);

    armazenada := FAliquotasRepo.Armazenada(saida.Aliquotas.Id);
    Assert.IsTrue(armazenada.AnexoI.PCBS.IsEqualTo(BcdNullableDe('1.23456')));
    Assert.IsTrue(armazenada.AnexoI.PIBS.IsEqualTo(BcdNullableDe('0.00001')));
    Assert.IsTrue(armazenada.AnexoV.PCBS.IsEqualTo(BcdNullableDe('999.99999')));
    Assert.IsFalse(armazenada.AnexoV.PIBS.HasValue);
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.DeveAtualizarAliquotasComCincoCasasSemPerda;
var
  rascunho: AliquotasEfetivasSimplesEtd;
  saida: AliquotasEfetivasSimplesSalvarOutput;
  armazenada: AliquotasEfetivasSimplesEtd;
begin
  SemearAliquota('L1', EMPRESA_ID, '202701');

  rascunho := Aliquota('L1', '202701');
  rascunho.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('1.23456'),
    BcdNullableDe('0.00001'));
  rascunho.AnexoV := ParAliquotasSimples.Create(BcdNullableDe('999.99999'),
    BcdNullable.NullInstance());

  saida := Salvar(rascunho);
  try
    Assert.IsTrue(saida.Validation.IsValid());
    Assert.AreEqual(0, FAliquotasRepo.InserirChamadas);
    Assert.AreEqual(1, FAliquotasRepo.AtualizarChamadas);

    armazenada := FAliquotasRepo.Armazenada('L1');
    Assert.IsTrue(armazenada.AnexoI.PCBS.IsEqualTo(BcdNullableDe('1.23456')));
    Assert.IsTrue(armazenada.AnexoI.PIBS.IsEqualTo(BcdNullableDe('0.00001')));
    Assert.IsTrue(armazenada.AnexoV.PCBS.IsEqualTo(BcdNullableDe('999.99999')));
    Assert.IsFalse(armazenada.AnexoV.PIBS.HasValue);
  finally
    saida.Free();
  end;
end;

procedure TTestSalvarAliquotasEfetivasSimplesUseCase.NaoDeveGravarAliquotaComPrecisaoInvalida;
var
  rascunho: AliquotasEfetivasSimplesEtd;
  saida: AliquotasEfetivasSimplesSalvarOutput;
begin
  rascunho := Aliquota('', '202701');
  rascunho.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('1000'),
    BcdNullable.NullInstance());

  saida := Salvar(rascunho);
  try
    Assert.IsFalse(saida.Validation.IsValid());
    Assert.AreEqual(1, Length(saida.Validation.Validations));
    Assert.IsTrue(saida.Validation.Validations[0].Problem = vepPrecision);
    Assert.AreEqual(0, FAliquotasRepo.InserirChamadas);
  finally
    saida.Free();
  end;

  rascunho := Aliquota('', '202701');
  rascunho.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('1.234567'),
    BcdNullable.NullInstance());

  saida := Salvar(rascunho);
  try
    Assert.IsFalse(saida.Validation.IsValid());
    Assert.AreEqual(1, Length(saida.Validation.Validations));
    Assert.IsTrue(saida.Validation.Validations[0].Problem = vepPrecision);
    Assert.AreEqual(0, FAliquotasRepo.InserirChamadas);
    Assert.AreEqual(0, FAliquotasRepo.Quantidade);
  finally
    saida.Free();
  end;
end;

constructor TAliquotaRastreada.CreateRastreada(const AOrigem: AliquotasEfetivasSimplesEtd;
  AContador: TContadorDeLiberacao);
begin
  inherited Create(AOrigem.Id, AOrigem.CodEmpresa, AOrigem.Periodo, AOrigem.FatorR,
    AOrigem.AnexoI, AOrigem.AnexoII, AOrigem.AnexoIII, AOrigem.AnexoIIISemRedistribuicao,
    AOrigem.AnexoIV, AOrigem.AnexoIVSemRedistribuicao, AOrigem.AnexoV,
    AOrigem.AnexoVSemRedistribuicao, AOrigem.DataCadastro, AOrigem.DataAlteracao);
  FContador := AContador;
end;

destructor TAliquotaRastreada.Destroy;
begin
  Inc(FContador.Liberacoes);
  inherited;
end;

constructor TStubComSaidaRastreada.Create(AContador: TContadorDeLiberacao);
begin
  inherited Create;
  FContador := AContador;
end;

function TStubComSaidaRastreada.Inserir(
  const AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd;
var
  armazenada: AliquotasEfetivasSimplesEtd;
begin
  armazenada := inherited Inserir(AAliquotas);
  try
    Result := TAliquotaRastreada.CreateRastreada(armazenada, FContador);
  finally
    armazenada.Free();
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSalvarAliquotasEfetivasSimplesUseCase);

end.
