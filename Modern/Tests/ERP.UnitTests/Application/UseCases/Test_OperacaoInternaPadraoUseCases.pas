unit Test_OperacaoInternaPadraoUseCases;

interface

uses
  DUnitX.TestFramework,
  FakeConfiguracoesRepositoryUnit,
  FakeDatabaseConnectionUnit,
  FakeTransactionUnit,
  ISessionContextUnit,
  StubSessionContextUnit,
  TipoOperacaoInternaPadraoEnumUnit,
  DefinirOperacaoInternaPadraoUseCaseUnit,
  ObterUsosOperacaoInternaPadraoUseCaseUnit;

type
  [TestFixture]
  TTestOperacaoInternaPadraoUseCases = class
  private
    FTransState: TTransactionSpyState;
    FConnection: TFakeDatabaseConnection;
    FRepo: TFakeConfiguracoesRepository;
    FSession: ISessionContext;
    FDefinirUseCase: IDefinirOperacaoInternaPadraoUseCase;
    FObterUsosUseCase: IObterUsosOperacaoInternaPadraoUseCase;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveInserirConfiguracaoQuandoChaveNaoExisteEConfirmarTransacao;

    [Test]
    procedure DeveAtualizarConfiguracaoPreservandoMetadadosEConfirmarTransacao;

    [Test]
    procedure DeveFazerRollbackQuandoPostFalhar;

    [Test]
    procedure DeveFazerRollbackQuandoPutFalhar;

    [Test]
    procedure DeveIsolarConfiguracaoPorEmpresaDaSessao;

    [Test]
    procedure DeveRejeitarOperacaoInternaVaziaSemAbrirTransacao;

    [Test]
    procedure DeveRejeitarEmpresaInvalidaNaSessaoSemAbrirTransacao;

    [Test]
    procedure DeveRetornarConjuntoVazioQuandoSemUsosOuIdVazio;

    [Test]
    procedure DeveRetornarTodosOsUsosConfiguradosParaAEmpresaAtiva;
  end;

implementation

uses
  System.Classes,
  System.SysUtils,
  ConfiguracaoEtdUnit,
  DateAndTimeNullableUnit,
  DoubleNullableUnit,
  EValidacaoNegocioUnit,
  StatusRegistroEnumUnit,
  StringNullableUnit;

type
  TFailingConfiguracoesRepository = class(TFakeConfiguracoesRepository)
  public
    FalharNoPost: Boolean;
    FalharNoPut: Boolean;
    procedure Post(Input: ConfiguracaoEtd); override;
    procedure Put(Input: ConfiguracaoEtd); override;
  end;

procedure TFailingConfiguracoesRepository.Post(Input: ConfiguracaoEtd);
begin
  if FalharNoPost then
    raise Exception.Create('Falha simulada no Post.');
  inherited;
end;

procedure TFailingConfiguracoesRepository.Put(Input: ConfiguracaoEtd);
begin
  if FalharNoPut then
    raise Exception.Create('Falha simulada no Put.');
  inherited;
end;

procedure TTestOperacaoInternaPadraoUseCases.Setup;
begin
  FTransState := TTransactionSpyState.Create;
  FConnection := TFakeDatabaseConnection.Create(FTransState);
  FRepo := TFakeConfiguracoesRepository.Create;
  FSession := TSessionContextStub.Create(7);
  FDefinirUseCase := DefinirOperacaoInternaPadraoUseCase.Create(FConnection, FRepo, FSession);
  FObterUsosUseCase := ObterUsosOperacaoInternaPadraoUseCase.Create(FRepo, FSession);
end;

procedure TTestOperacaoInternaPadraoUseCases.TearDown;
begin
  FObterUsosUseCase := nil;
  FDefinirUseCase := nil;
  FSession := nil;
  FreeAndNil(FRepo);
  FreeAndNil(FConnection);
  FreeAndNil(FTransState);
end;

procedure TTestOperacaoInternaPadraoUseCases.DeveInserirConfiguracaoQuandoChaveNaoExisteEConfirmarTransacao;
const
  ChavesEsperadas: array[TipoOperacaoInternaPadraoEnum] of string = (
    'nfc_op_internad_default',
    'nf_restituicao_icmsst_op_interna_default',
    'nf_ajuste_estoque_op_interna_default',
    'nfc_complementar_op_interna_default'
  );
var
  Tipo: TipoOperacaoInternaPadraoEnum;
  Salva: ConfiguracaoEtd;
  OpId: string;
begin
  for Tipo := Low(TipoOperacaoInternaPadraoEnum) to High(TipoOperacaoInternaPadraoEnum) do
  begin
    OpId := 'OP-ID-' + IntToStr(Ord(Tipo));
    FDefinirUseCase.Executar(Tipo, '  ' + OpId + '  ');

    Salva := FRepo.GetByKey(ChavesEsperadas[Tipo], 7);
    try
      Assert.IsNotNull(Salva, 'Chave esperada não encontrada: ' + ChavesEsperadas[Tipo]);
      Assert.AreEqual(7, Salva.EmpresaId);
      Assert.AreEqual('string', Salva.Tipo);
      Assert.IsFalse(Salva.ValorString.IsNull);
      Assert.AreEqual(OpId, Salva.ValorString.Value);
      Assert.AreEqual(Ord(saLixeira), Ord(Salva.Ativo));
    finally
      Salva.Free;
    end;
  end;

  Assert.IsTrue(FConnection.BeginTransactionCalled);
  Assert.AreEqual(4, FTransState.CommitChamadas);
  Assert.IsFalse(FTransState.RollbackCalled);
  Assert.IsTrue(FTransState.FreeTransactionCalled);
  Assert.IsTrue(FTransState.TransactionDestroyed);
  Assert.AreEqual(0, FTransState.TransacoesAbertas);
end;

procedure TTestOperacaoInternaPadraoUseCases.DeveAtualizarConfiguracaoPreservandoMetadadosEConfirmarTransacao;
var
  Inicial: ConfiguracaoEtd;
  Atualizada: ConfiguracaoEtd;
  Linhas: TStringList;
  DataBase: TDateTime;
begin
  DataBase := EncodeDate(2026, 12, 27);
  Linhas := TStringList.Create;
  Linhas.Text := 'linha-preservada';
  Inicial := ConfiguracaoEtd.Create(
    'nfc_op_internad_default',
    7,
    'Display Original',
    'string',
    StringNullable.Create('OP-ANTIGA'),
    DoubleNullable.Create(12.5),
    Linhas,
    DateTimeNullable.Create(DataBase),
    'TAG-ORIG',
    saAtivo
  );
  try
    FRepo.Post(Inicial);
  finally
    Inicial.Free;
  end;

  FDefinirUseCase.Executar(toipNFCe, 'OP-NOVA');

  Atualizada := FRepo.GetByKey('nfc_op_internad_default', 7);
  try
    Assert.IsNotNull(Atualizada);
    Assert.AreEqual('OP-NOVA', Atualizada.ValorString.Value);
    Assert.AreEqual('Display Original', Atualizada.Display);
    Assert.AreEqual('TAG-ORIG', Atualizada.Tags);
    Assert.AreEqual(12.5, Atualizada.ValorDouble.Value, 0.0001);
    Assert.AreEqual(DataBase, Atualizada.ValorDateTime.Value, 0.0001);
    Assert.AreEqual('linha-preservada', Trim(Atualizada.ValorStrings.Text));
    Assert.AreEqual(Ord(saLixeira), Ord(Atualizada.Ativo));
  finally
    Atualizada.Free;
  end;

  Assert.IsTrue(FConnection.BeginTransactionCalled);
  Assert.AreEqual(1, FTransState.CommitChamadas);
  Assert.IsFalse(FTransState.RollbackCalled);
  Assert.IsTrue(FTransState.FreeTransactionCalled);
  Assert.IsTrue(FTransState.TransactionDestroyed);
  Assert.AreEqual(0, FTransState.TransacoesAbertas);
end;

procedure TTestOperacaoInternaPadraoUseCases.DeveFazerRollbackQuandoPostFalhar;
var
  RepoFalha: TFailingConfiguracoesRepository;
  UseCase: IDefinirOperacaoInternaPadraoUseCase;
begin
  RepoFalha := TFailingConfiguracoesRepository.Create;
  try
    RepoFalha.FalharNoPost := True;
    UseCase := DefinirOperacaoInternaPadraoUseCase.Create(FConnection, RepoFalha, FSession);

    Assert.WillRaise(
      procedure
      begin
        UseCase.Executar(toipNFCe, 'OP-1');
      end,
      Exception
    );

    Assert.IsTrue(FConnection.BeginTransactionCalled);
    Assert.IsFalse(FTransState.CommitCalled);
    Assert.IsTrue(FTransState.RollbackCalled);
    Assert.AreEqual(1, FTransState.RollbackChamadas);
    Assert.IsTrue(FTransState.FreeTransactionCalled);
    Assert.IsTrue(FTransState.TransactionDestroyed);
    Assert.AreEqual(0, FTransState.TransacoesAbertas);
  finally
    UseCase := nil;
    RepoFalha.Free;
  end;
end;

procedure TTestOperacaoInternaPadraoUseCases.DeveFazerRollbackQuandoPutFalhar;
var
  RepoFalha: TFailingConfiguracoesRepository;
  UseCase: IDefinirOperacaoInternaPadraoUseCase;
begin
  RepoFalha := TFailingConfiguracoesRepository.Create;
  try
    RepoFalha.ConfigurarString('nfc_op_internad_default', 'OP-ANTIGA', 7);
    RepoFalha.FalharNoPut := True;
    UseCase := DefinirOperacaoInternaPadraoUseCase.Create(FConnection, RepoFalha, FSession);

    Assert.WillRaise(
      procedure
      begin
        UseCase.Executar(toipNFCe, 'OP-NOVA');
      end,
      Exception
    );

    Assert.IsTrue(FConnection.BeginTransactionCalled);
    Assert.IsFalse(FTransState.CommitCalled);
    Assert.IsTrue(FTransState.RollbackCalled);
    Assert.AreEqual(1, FTransState.RollbackChamadas);
    Assert.IsTrue(FTransState.FreeTransactionCalled);
    Assert.IsTrue(FTransState.TransactionDestroyed);
    Assert.AreEqual(0, FTransState.TransacoesAbertas);
  finally
    UseCase := nil;
    RepoFalha.Free;
  end;
end;

procedure TTestOperacaoInternaPadraoUseCases.DeveIsolarConfiguracaoPorEmpresaDaSessao;
var
  SalvaEmpresa9: ConfiguracaoEtd;
begin
  FRepo.ConfigurarString('nf_ajuste_estoque_op_interna_default', 'OP-EMP-9', 9);

  FDefinirUseCase.Executar(toipAjusteEstoque, 'OP-EMP-7');

  SalvaEmpresa9 := FRepo.GetByKey('nf_ajuste_estoque_op_interna_default', 9);
  try
    Assert.IsNotNull(SalvaEmpresa9);
    Assert.AreEqual('OP-EMP-9', SalvaEmpresa9.ValorString.Value);
  finally
    SalvaEmpresa9.Free;
  end;
end;

procedure TTestOperacaoInternaPadraoUseCases.DeveRejeitarOperacaoInternaVaziaSemAbrirTransacao;
begin
  Assert.WillRaise(
    procedure
    begin
      FDefinirUseCase.Executar(toipNFCe, '   ');
    end,
    EValidacaoNegocio
  );
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestOperacaoInternaPadraoUseCases.DeveRejeitarEmpresaInvalidaNaSessaoSemAbrirTransacao;
var
  SessaoInvalida: ISessionContext;
  UseCase: IDefinirOperacaoInternaPadraoUseCase;
begin
  SessaoInvalida := TSessionContextStub.Create(0);
  UseCase := DefinirOperacaoInternaPadraoUseCase.Create(FConnection, FRepo, SessaoInvalida);

  Assert.WillRaise(
    procedure
    begin
      UseCase.Executar(toipNFCe, 'OP-1');
    end,
    EValidacaoNegocio
  );
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestOperacaoInternaPadraoUseCases.DeveRetornarConjuntoVazioQuandoSemUsosOuIdVazio;
var
  Usos: TipoOperacaoInternaPadraoSet;
begin
  FRepo.ConfigurarString('nfc_op_internad_default', 'OP-OUTRA', 7);

  Usos := FObterUsosUseCase.Executar('');
  Assert.IsTrue(Usos = []);

  Usos := FObterUsosUseCase.Executar('OP-NAO-PADRAO');
  Assert.IsTrue(Usos = []);
end;

procedure TTestOperacaoInternaPadraoUseCases.DeveRetornarTodosOsUsosConfiguradosParaAEmpresaAtiva;
var
  Usos: TipoOperacaoInternaPadraoSet;
begin
  FRepo.ConfigurarString('nfc_op_internad_default', 'OP-ALVO', 7);
  FRepo.ConfigurarString('nf_restituicao_icmsst_op_interna_default', 'OP-OUTRA', 7);
  FRepo.ConfigurarString('nfc_complementar_op_interna_default', 'op-alvo', 7);
  FRepo.ConfigurarString('nf_ajuste_estoque_op_interna_default', 'OP-ALVO', 9);

  Usos := FObterUsosUseCase.Executar('OP-ALVO');

  Assert.IsTrue(Usos = [toipNFCe, toipNFCeComplementar]);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestOperacaoInternaPadraoUseCases);

end.
