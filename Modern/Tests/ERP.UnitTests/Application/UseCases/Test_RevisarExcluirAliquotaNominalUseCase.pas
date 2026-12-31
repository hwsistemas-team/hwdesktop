unit Test_RevisarExcluirAliquotaNominalUseCase;

interface

uses
  DUnitX.TestFramework,
  AliquotaNominalTypesUnit,
  ObterAliquotaNominalPorIdUseCaseUnit,
  RevisarAliquotaNominalUseCaseUnit,
  ExcluirAliquotaNominalUseCaseUnit,
  FakeTransactionUnit,
  FakeDatabaseConnectionUnit,
  FakeAliquotaNominalRepositoryUnit;

type
  [TestFixture]
  TTestRevisarExcluirAliquotaNominalUseCase = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: TFakeDatabaseConnection;
    FRepo: TFakeAliquotaNominalRepository;
    FObterUseCase: IObterAliquotaNominalPorIdUseCase;
    FRevisarUseCase: IRevisarAliquotaNominalUseCase;
    FExcluirUseCase: IExcluirAliquotaNominalUseCase;
    procedure Semear(const AId: string; AOrigem: OrigemAliquotaNominalEnum;
      ARevisaoPendente: Boolean = False);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveRevisarAliquotaDoUsuarioLimparPendenciaEConfirmar;

    [Test]
    procedure DeveRejeitarRevisaoDeAliquotaDaApiComRollback;

    [Test]
    procedure DeveRejeitarRevisaoDeAliquotaInexistenteOuIdVazio;

    [Test]
    procedure DeveFazerRollbackQuandoRevisaoFalha;

    [Test]
    procedure DeveExcluirAliquotaDoUsuarioEConfirmar;

    [Test]
    procedure DeveRejeitarExclusaoDeAliquotaDaApiComRollback;

    [Test]
    procedure DeveRejeitarExclusaoDeAliquotaInexistenteOuIdVazio;

    [Test]
    procedure DeveFazerRollbackQuandoExclusaoFalha;

    [Test]
    procedure DeveObterAliquotaPorIdERejeitarIdVazio;
  end;

implementation

uses
  SysUtils,
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  StatusRegistroEnumUnit,
  TipoTributoEnumUnit,
  EValidacaoNegocioUnit,
  AliquotaNominalEtdUnit;

{ TTestRevisarExcluirAliquotaNominalUseCase }

procedure TTestRevisarExcluirAliquotaNominalUseCase.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FConnection := TFakeDatabaseConnection.Create(FTransactionState);
  FRepo := TFakeAliquotaNominalRepository.Create;
  FObterUseCase := ObterAliquotaNominalPorIdUseCase.Create(FRepo);
  FRevisarUseCase := RevisarAliquotaNominalUseCase.Create(FConnection, FRepo);
  FExcluirUseCase := ExcluirAliquotaNominalUseCase.Create(FConnection, FRepo);
end;

procedure TTestRevisarExcluirAliquotaNominalUseCase.TearDown;
begin
  FExcluirUseCase := nil;
  FRevisarUseCase := nil;
  FObterUseCase := nil;
  FRepo.Free;
  FConnection.Free;
  FTransactionState.Free;
end;

procedure TTestRevisarExcluirAliquotaNominalUseCase.Semear(
  const AId: string;
  AOrigem: OrigemAliquotaNominalEnum;
  ARevisaoPendente: Boolean
);
var
  entidade: AliquotaNominalEtd;
begin
  entidade := AliquotaNominalEtd.Create(
    AId,
    AOrigem,
    tbtCBS,
    tanReferencia,
    IntegerNullable.NullInstance(),
    IntegerNullable.NullInstance(),
    10.40,
    EncodeDate(2027, 1, 1),
    DateTimeNullable.Create(EncodeDate(2027, 12, 31)),
    'Resolução SF nº 61/2026',
    saAtivo,
    ARevisaoPendente,
    DateTimeNullable.NullInstance(),
    IntegerNullable.NullInstance(),
    DateTimeNullable.NullInstance()
  );
  try
    FRepo.Semear(entidade);
  finally
    entidade.Free;
  end;
end;

procedure TTestRevisarExcluirAliquotaNominalUseCase.DeveRevisarAliquotaDoUsuarioLimparPendenciaEConfirmar;
var
  agora: TDateTime;
  salvo: AliquotaNominalEtd;
begin
  Semear('USR-1', oanUsuario, True);
  agora := EncodeDate(2027, 4, 15) + EncodeTime(16, 45, 0, 0);

  FRevisarUseCase.Executar('USR-1', agora);

  Assert.AreEqual(1, FRepo.AtualizarRevisaoChamadas);
  Assert.AreEqual('USR-1', FRepo.UltimoIdRevisado);
  Assert.IsFalse(FRepo.UltimaRevisaoPendente);
  Assert.AreEqual(Double(agora), Double(FRepo.UltimoRevisadoEm), 0.00001);
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);

  salvo := FRepo.ObterArmazenado('USR-1');
  Assert.IsFalse(salvo.RevisaoPendente);
  Assert.IsTrue(salvo.RevisadoEm.HasValue);
  Assert.AreEqual(Double(agora), Double(salvo.RevisadoEm.Value), 0.00001);
end;

procedure TTestRevisarExcluirAliquotaNominalUseCase.DeveRejeitarRevisaoDeAliquotaDaApiComRollback;
begin
  Semear('API-1', oanApi, False);

  Assert.WillRaise(
    procedure
    begin
      FRevisarUseCase.Executar('API-1', EncodeDate(2027, 4, 15));
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FRepo.AtualizarRevisaoChamadas);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
end;

procedure TTestRevisarExcluirAliquotaNominalUseCase.DeveRejeitarRevisaoDeAliquotaInexistenteOuIdVazio;
begin
  Assert.WillRaise(
    procedure
    begin
      FRevisarUseCase.Executar('   ', EncodeDate(2027, 4, 15));
    end,
    EValidacaoNegocio
  );
  Assert.IsFalse(FConnection.BeginTransactionCalled);

  Assert.WillRaise(
    procedure
    begin
      FRevisarUseCase.Executar('NAO-EXISTE', EncodeDate(2027, 4, 15));
    end,
    EValidacaoNegocio
  );
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestRevisarExcluirAliquotaNominalUseCase.DeveFazerRollbackQuandoRevisaoFalha;
begin
  Semear('USR-1', oanUsuario, True);
  FRepo.FalharNaRevisao := True;

  Assert.WillRaise(
    procedure
    begin
      FRevisarUseCase.Executar('USR-1', EncodeDate(2027, 4, 15));
    end,
    Exception
  );

  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
end;

procedure TTestRevisarExcluirAliquotaNominalUseCase.DeveExcluirAliquotaDoUsuarioEConfirmar;
begin
  Semear('USR-DEL', oanUsuario);

  FExcluirUseCase.Executar('USR-DEL');

  Assert.AreEqual(1, FRepo.ExcluirChamadas);
  Assert.AreEqual('USR-DEL', FRepo.UltimoIdExcluido);
  Assert.AreEqual(0, FRepo.Quantidade);
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
end;

procedure TTestRevisarExcluirAliquotaNominalUseCase.DeveRejeitarExclusaoDeAliquotaDaApiComRollback;
begin
  Semear('API-DEL', oanApi);

  Assert.WillRaise(
    procedure
    begin
      FExcluirUseCase.Executar('API-DEL');
    end,
    EValidacaoNegocio
  );

  Assert.AreEqual(0, FRepo.ExcluirChamadas);
  Assert.AreEqual(1, FRepo.Quantidade);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestRevisarExcluirAliquotaNominalUseCase.DeveRejeitarExclusaoDeAliquotaInexistenteOuIdVazio;
begin
  Assert.WillRaise(
    procedure
    begin
      FExcluirUseCase.Executar('');
    end,
    EValidacaoNegocio
  );
  Assert.IsFalse(FConnection.BeginTransactionCalled);

  Assert.WillRaise(
    procedure
    begin
      FExcluirUseCase.Executar('NAO-EXISTE');
    end,
    EValidacaoNegocio
  );
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestRevisarExcluirAliquotaNominalUseCase.DeveFazerRollbackQuandoExclusaoFalha;
begin
  Semear('USR-DEL', oanUsuario);
  FRepo.FalharNaExclusao := True;

  Assert.WillRaise(
    procedure
    begin
      FExcluirUseCase.Executar('USR-DEL');
    end,
    Exception
  );

  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.IsTrue(FTransactionState.FreeTransactionCalled);
end;

procedure TTestRevisarExcluirAliquotaNominalUseCase.DeveObterAliquotaPorIdERejeitarIdVazio;
var
  obtida: AliquotaNominalEtd;
begin
  Semear('USR-OBTER', oanUsuario);

  obtida := FObterUseCase.Executar('USR-OBTER');
  try
    Assert.IsNotNull(obtida);
    Assert.AreEqual('USR-OBTER', obtida.Id);
  finally
    obtida.Free;
  end;

  Assert.IsNull(FObterUseCase.Executar('INEXISTENTE'));

  Assert.WillRaise(
    procedure
    begin
      FObterUseCase.Executar('  ');
    end,
    EValidacaoNegocio
  );
end;

initialization
  TDUnitX.RegisterTestFixture(TTestRevisarExcluirAliquotaNominalUseCase);

end.
