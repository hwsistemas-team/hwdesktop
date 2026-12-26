unit Test_ExcluirRegimeSimplesUseCase;

interface

uses
  DUnitX.TestFramework,
  ISessionContextUnit,
  DateAndTimeNullableUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit,
  ExcluirRegimeSimplesUseCaseUnit,
  FakeTransactionUnit,
  FakeDatabaseConnectionUnit,
  StubSessionContextUnit,
  StubRegimesSimplesRepositoryUnit;

type
  [TestFixture]
  TTestExcluirRegimeSimplesUseCase = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: TFakeDatabaseConnection;
    FSession: ISessionContext;
    FRegimesRepo: TRegimesSimplesRepositoryStub;
    FUseCase: IExcluirRegimeSimplesUseCase;
    procedure Semear(const AId: string; AEmpresaId: Integer; AInicio: TDate; AFim: TDateTime);
    procedure Executar(const AId: string);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveExcluirVigenciaFuturaMaisRecente;

    [Test]
    procedure DeveExcluirVigenciaIniciadaAbertaMaisRecente;

    [Test]
    procedure DeveExcluirVigenciaIniciadaComFimMaisRecente;

    [Test]
    procedure DeveRejeitarExclusaoQuandoExisteVigenciaPosterior;

    [Test]
    procedure DeveRejeitarExclusaoDeVigenciaFuturaQuandoHaOutraMaisRecente;

    [Test]
    procedure DeveRejeitarVigenciaInexistente;

    [Test]
    procedure DeveRejeitarVigenciaDeOutraEmpresa;

    [Test]
    procedure DeveDesfazerTransacaoQuandoExclusaoFalha;

    [Test]
    procedure DeveDesfazerQuandoNenhumaLinhaFoiExcluida;

    [Test]
    procedure DeveConfirmarELiberarTransacao;

    [Test]
    procedure DeveRejeitarQuandoVigenciaMudouDesdeAConferencia;

    [Test]
    procedure DeveReabrirVigenciaAnteriorAoExcluirUltimaAberta;

    [Test]
    procedure NaoDeveLimparFimQuandoVigenciaExcluidaJaEstavaEncerrada;

    [Test]
    procedure NaoDeveLimparFimQuandoNaoHaPredecessorAdjacente;

    [Test]
    procedure DeveDesfazerQuandoLimparFimNaoAtualizaNenhumaLinha;

    [Test]
    procedure DevePropagarFalhaDoCommitELiberarTransacao;
  end;

implementation

uses
  SysUtils,
  EValidacaoNegocioUnit;

const
  EMPRESA_ID = 3;
  OUTRA_EMPRESA_ID = 4;

{ TTestExcluirRegimeSimplesUseCase }

procedure TTestExcluirRegimeSimplesUseCase.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FConnection := TFakeDatabaseConnection.Create(FTransactionState);
  FSession := TSessionContextStub.Create(EMPRESA_ID);
  FSession.SetEmpresa(EMPRESA_ID, 'Alfa', '');
  FRegimesRepo := TRegimesSimplesRepositoryStub.Create;
  FUseCase := ExcluirRegimeSimplesUseCase.Create(FConnection, FSession, FRegimesRepo);
end;

procedure TTestExcluirRegimeSimplesUseCase.TearDown;
begin
  FUseCase := nil;
  FRegimesRepo.Free;
  FSession := nil;
  FConnection.Free;
  FTransactionState.Free;
end;

procedure TTestExcluirRegimeSimplesUseCase.Semear(const AId: string; AEmpresaId: Integer;
  AInicio: TDate; AFim: TDateTime);
var
  vigencia: RegimeSimplesEtd;
begin
  vigencia := NovaVigenciaDeTeste(AId, AEmpresaId, AInicio, AFim, rasIbsCbsNoDAS);
  try
    FRegimesRepo.Semear(vigencia);
  finally
    vigencia.Free;
  end;
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveExcluirVigenciaFuturaMaisRecente;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2026, 12, 3), SEM_FIM);

  Executar('F1');

  Assert.AreEqual(1, FRegimesRepo.ListarParaGravacaoChamadas);
  Assert.AreEqual(1, FRegimesRepo.ExcluirChamadas);
  Assert.IsTrue(FRegimesRepo.ListarParaGravacaoAntesDeExcluir,
    'o lock de listagem deve ocorrer antes do DELETE');
  Assert.AreEqual(EMPRESA_ID, FRegimesRepo.UltimaEmpresaExcluida);
  Assert.AreEqual(0, FRegimesRepo.Quantidade);
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveExcluirVigenciaIniciadaAbertaMaisRecente;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM);

  Executar('A1');

  Assert.AreEqual(1, FRegimesRepo.ExcluirChamadas);
  Assert.AreEqual(0, FRegimesRepo.Quantidade);
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveExcluirVigenciaIniciadaComFimMaisRecente;
begin
  Semear('C1', EMPRESA_ID, DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31));

  Executar('C1');

  Assert.AreEqual(1, FRegimesRepo.ExcluirChamadas);
  Assert.AreEqual(0, FRegimesRepo.Quantidade);
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveRejeitarExclusaoQuandoExisteVigenciaPosterior;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31));
  Semear('A2', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);

  Assert.WillRaise(
    procedure
    begin
      Executar('A1');
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FRegimesRepo.ExcluirChamadas);
  Assert.AreEqual(2, FRegimesRepo.Quantidade);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveRejeitarExclusaoDeVigenciaFuturaQuandoHaOutraMaisRecente;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 6, 30));
  Semear('F2', EMPRESA_ID, DataDeTeste(2027, 7, 1), SEM_FIM);

  Assert.WillRaise(
    procedure
    begin
      Executar('F1');
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FRegimesRepo.ExcluirChamadas);
  Assert.AreEqual(2, FRegimesRepo.Quantidade);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveRejeitarVigenciaInexistente;
begin
  Assert.WillRaise(
    procedure
    begin
      Executar('INEXISTENTE');
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FRegimesRepo.ExcluirChamadas);
  Assert.IsTrue(FConnection.BeginTransactionCalled);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveRejeitarVigenciaDeOutraEmpresa;
begin
  Semear('X1', OUTRA_EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);

  Assert.WillRaise(
    procedure
    begin
      Executar('X1');
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FRegimesRepo.ExcluirChamadas);
  Assert.AreEqual(1, FRegimesRepo.Quantidade);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveDesfazerTransacaoQuandoExclusaoFalha;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);
  FRegimesRepo.FalharNaExclusao := True;

  Assert.WillRaise(
    procedure
    begin
      Executar('F1');
    end,
    Exception
  );

  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
  Assert.AreEqual(0, FRegimesRepo.LimparFimChamadas);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveDesfazerQuandoNenhumaLinhaFoiExcluida;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);
  FRegimesRepo.RetornarFalsoNaExclusao := True;

  Assert.WillRaise(
    procedure
    begin
      Executar('F1');
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(1, FRegimesRepo.ExcluirChamadas);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.AreEqual(0, FRegimesRepo.LimparFimChamadas);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveConfirmarELiberarTransacao;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);

  Executar('F1');

  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
  Assert.AreEqual(0, FTransactionState.TransacoesAbertas);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveRejeitarQuandoVigenciaMudouDesdeAConferencia;
var
  vigencia: RegimeSimplesEtd;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);
  vigencia := FRegimesRepo.Armazenada('F1');

  Assert.WillRaise(
    procedure
    begin
      FUseCase.Executar('F1', vigencia.InicioVigencia, vigencia.FimVigencia, rasAmbosRegulares);
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FRegimesRepo.ExcluirChamadas);
  Assert.AreEqual(1, FRegimesRepo.Quantidade);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveReabrirVigenciaAnteriorAoExcluirUltimaAberta;
begin
  Semear('P1', EMPRESA_ID, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 3, 31));
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 4, 1), SEM_FIM);

  Executar('F1');

  Assert.AreEqual(1, FRegimesRepo.LimparFimChamadas);
  Assert.AreEqual('P1', FRegimesRepo.UltimoIdFimLimpado);
  Assert.IsTrue(FRegimesRepo.Armazenada('P1').FimVigencia.IsNull);
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.NaoDeveLimparFimQuandoVigenciaExcluidaJaEstavaEncerrada;
begin
  Semear('P1', EMPRESA_ID, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 3, 31));
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 4, 1), DataDeTeste(2027, 6, 30));

  Executar('F1');

  Assert.AreEqual(0, FRegimesRepo.LimparFimChamadas);
  Assert.IsTrue(FRegimesRepo.Armazenada('P1').FimVigencia.HasValue);
  Assert.IsTrue(FTransactionState.CommitCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.NaoDeveLimparFimQuandoNaoHaPredecessorAdjacente;
begin
  Semear('P1', EMPRESA_ID, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 3, 30));
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 4, 1), SEM_FIM);

  Executar('F1');

  Assert.AreEqual(0, FRegimesRepo.LimparFimChamadas);
  Assert.IsTrue(FRegimesRepo.Armazenada('P1').FimVigencia.HasValue);
  Assert.IsTrue(FTransactionState.CommitCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.DeveDesfazerQuandoLimparFimNaoAtualizaNenhumaLinha;
begin
  Semear('P1', EMPRESA_ID, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 3, 31));
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 4, 1), SEM_FIM);
  FRegimesRepo.RetornarFalsoNoLimparFim := True;

  Assert.WillRaise(
    procedure
    begin
      Executar('F1');
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(1, FRegimesRepo.LimparFimChamadas);
  Assert.IsTrue(FRegimesRepo.Armazenada('P1').FimVigencia.HasValue);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestExcluirRegimeSimplesUseCase.DevePropagarFalhaDoCommitELiberarTransacao;
var
  mensagem: string;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);
  FTransactionState.FalharNoCommit := True;

  mensagem := '';
  try
    Executar('F1');
  except
    on E: Exception do
      mensagem := E.Message;
  end;

  Assert.AreEqual('Falha simulada no commit', mensagem);
  Assert.AreEqual(1, FTransactionState.CommitChamadas);
  Assert.AreEqual(1, FTransactionState.RollbackChamadas);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
  Assert.AreEqual(0, FTransactionState.TransacoesAbertas);
  Assert.AreEqual(1, FRegimesRepo.ExcluirChamadas);
end;

procedure TTestExcluirRegimeSimplesUseCase.Executar(const AId: string);
var
  vigencia: RegimeSimplesEtd;
begin
  vigencia := FRegimesRepo.Armazenada(AId);

  if vigencia = nil then
    FUseCase.Executar(AId, 0, DateNullable.NullInstance(), rasNaoDefinido)
  else
    FUseCase.Executar(AId, vigencia.InicioVigencia, vigencia.FimVigencia, vigencia.Regime);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestExcluirRegimeSimplesUseCase);

end.
