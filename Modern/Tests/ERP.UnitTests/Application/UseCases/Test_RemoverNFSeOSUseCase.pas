unit Test_RemoverNFSeOSUseCase;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  RemoverNFSeOSUseCaseUnit,
  ICalcularTributosNFSeServiceUnit,
  INFSeCalculoAplicadorServiceUnit,
  CalculoTributosNFSeInputUnit,
  CalculoTributosNFSeOutputUnit,
  NFSeModelUnit,
  NFSeEtdUnit,
  NFSeOSEtdUnit,
  NFSeTypesUnit,
  IPedVendaRepositoryUnit,
  OSItemFiscalEtdUnit,
  TipoComunsUnit,
  UpdatePedvendaVinculoNFSeCommandsUnit,
  UpdatePedvendaEmissaoNFSeCommandsUnit,
  UpdatePedvendaVinculoDpsNFSeCommandUnit,
  UpdatePedvendaVinculoNFSeSubstituidaCommandUnit,
  FakeTransactionUnit,
  FakeDatabaseConnectionUnit,
  FakeCalculoTributosNFSeUnit,
  StubNFSeRepositoryUnit,
  StubTributosDFeRepositoryUnit;

type
  TNFSeRepositoryRemoverOS = class(TNFSeRepositoryStub)
  private
    FNumeroOS: Integer;
    FAlterarChamadas: Integer;
    FRemoverRelacionamentoChamadas: Integer;
  public
    constructor Create(ANumeroOS: Integer);
    function ListarRelacionamento(const NFSeId: string): NFSeOSEtdList; overload; override;
    function AlterarNFSeParaEmissao(Input: NFSeEtd): NFSeEtd; override;
    procedure RemoverRelacionamento(const Input: NFSeOSEtd); override;
    property AlterarChamadas: Integer read FAlterarChamadas;
    property RemoverRelacionamentoChamadas: Integer read FRemoverRelacionamentoChamadas;
  end;

  TPedVendaRepositoryFake = class(IPedVendaRepository)
  private
    FRemoverVinculoChamadas: Integer;
  public
    constructor Create;
    function ListarItensFiscaisOS(const NumerosOS: TArrayInteger): OSItemFiscalEtdlList; override;
    procedure VincularComNFSe(const Input: UpdatePedvendaVinculoNFSeCommand); override;
    procedure RemoverVinculoComNFSe(const Input: UpdatePedvendaRemoverVinculoNFSeCommand); override;
    procedure AtualizarVinculoEmissaoNFSe(const Input: UpdatePedvendaEmissaoNFSeCommand); override;
    procedure AtualizarVinculoDPS(const Input: UpdatePedvendaVinculoDpsNFSeCommand); override;
    procedure AtualizarVinculoNFSeSubstituicao(const Input: UpdatePedvendaVinculoNFSeSubstituidaCommand); override;
    property RemoverVinculoChamadas: Integer read FRemoverVinculoChamadas;
  end;

  [TestFixture]
  TTestRemoverNFSeOSUseCase = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: TFakeDatabaseConnection;
    FNFSeRepo: TNFSeRepositoryRemoverOS;
    FTributosRepo: TTributosDFeRepositoryStub;
    FOSRepo: TPedVendaRepositoryFake;
    FCalculoFake: TFakeCalcularTributosNFSeService;
    FCalculo: ICalcularTributosNFSeService;
    FAplicadorFake: TFakeCalculoAplicadorService;
    FAplicador: INFSeCalculoAplicadorService;
    FUseCase: IRemoverNFSeOSUseCase;

    procedure Montar(ACalculoBloqueado: Boolean; ASituacao: SituacaoNFSeEnum = sdpsRascunho);
    function CriarNFSe(ASituacao: SituacaoNFSeEnum = sdpsRascunho): NFSeEtd;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveAbortarEExecutarRollbackQuandoCalculoBloqueado;

    [Test]
    procedure NaoDevePrefixarMensagemDaValidacaoDeNegocio;

    [Test]
    procedure DeveRemoverEConfirmarQuandoCalculoNaoBloqueado;

    [Test]
    procedure NaoDeveCalcularNemAlterarQuandoNFSeNaoEstaEmDigitacao;
  end;

implementation

uses
  EValidacaoNegocioUnit,
  CurrencyNullableUnit,
  ValidacaoOutputUnit;

const
  NFSE_ID = 'NFSE-TESTE-1';
  EMPRESA_ID = 1;
  NUMERO_OS = 10;

{ TNFSeRepositoryRemoverOS }

constructor TNFSeRepositoryRemoverOS.Create(ANumeroOS: Integer);
begin
  inherited Create;
  FNumeroOS := ANumeroOS;
end;

function TNFSeRepositoryRemoverOS.ListarRelacionamento(const NFSeId: string): NFSeOSEtdList;
begin
  Result := NFSeOSEtdList.Create();
  Result.Add(NFSeOSEtd.Create(1, NFSeId, FNumeroOS, 'S', EMPRESA_ID, 40, 0, 0, 0, 0, 0, 0, 0));
end;

function TNFSeRepositoryRemoverOS.AlterarNFSeParaEmissao(Input: NFSeEtd): NFSeEtd;
begin
  Inc(FAlterarChamadas);
  Result := Input;
end;

procedure TNFSeRepositoryRemoverOS.RemoverRelacionamento(const Input: NFSeOSEtd);
begin
  Inc(FRemoverRelacionamentoChamadas);
end;

{ TPedVendaRepositoryFake }

constructor TPedVendaRepositoryFake.Create;
begin
  inherited Create(nil);
end;

function TPedVendaRepositoryFake.ListarItensFiscaisOS(const NumerosOS: TArrayInteger): OSItemFiscalEtdlList;
begin
  raise Exception.Create('Unexpected call to TPedVendaRepositoryFake.ListarItensFiscaisOS');
end;

procedure TPedVendaRepositoryFake.VincularComNFSe(const Input: UpdatePedvendaVinculoNFSeCommand);
begin
  raise Exception.Create('Unexpected call to TPedVendaRepositoryFake.VincularComNFSe');
end;

procedure TPedVendaRepositoryFake.RemoverVinculoComNFSe(const Input: UpdatePedvendaRemoverVinculoNFSeCommand);
begin
  Inc(FRemoverVinculoChamadas);
end;

procedure TPedVendaRepositoryFake.AtualizarVinculoEmissaoNFSe(const Input: UpdatePedvendaEmissaoNFSeCommand);
begin
  raise Exception.Create('Unexpected call to TPedVendaRepositoryFake.AtualizarVinculoEmissaoNFSe');
end;

procedure TPedVendaRepositoryFake.AtualizarVinculoDPS(const Input: UpdatePedvendaVinculoDpsNFSeCommand);
begin
  raise Exception.Create('Unexpected call to TPedVendaRepositoryFake.AtualizarVinculoDPS');
end;

procedure TPedVendaRepositoryFake.AtualizarVinculoNFSeSubstituicao(
  const Input: UpdatePedvendaVinculoNFSeSubstituidaCommand);
begin
  raise Exception.Create('Unexpected call to TPedVendaRepositoryFake.AtualizarVinculoNFSeSubstituicao');
end;

{ TTestRemoverNFSeOSUseCase }

procedure TTestRemoverNFSeOSUseCase.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FTransactionState.TransactionId := 'TRANSACTION-TEST';
  FConnection := TFakeDatabaseConnection.Create(FTransactionState);
  FNFSeRepo := TNFSeRepositoryRemoverOS.Create(NUMERO_OS);
  FTributosRepo := TTributosDFeRepositoryStub.Create;
  FOSRepo := TPedVendaRepositoryFake.Create;
  FAplicadorFake := TFakeCalculoAplicadorService.Create;
  FAplicador := FAplicadorFake;
end;

procedure TTestRemoverNFSeOSUseCase.TearDown;
begin
  FUseCase := nil;
  FCalculo := nil;
  FCalculoFake := nil;
  FAplicador := nil;
  FAplicadorFake := nil;

  FOSRepo.Free;
  FTributosRepo.Free;
  FNFSeRepo.Free;
  FConnection.Free;
  FTransactionState.Free;
end;

procedure TTestRemoverNFSeOSUseCase.Montar(ACalculoBloqueado: Boolean; ASituacao: SituacaoNFSeEnum);
begin
  FCalculoFake := TFakeCalcularTributosNFSeService.Create(ACalculoBloqueado);
  FCalculo := FCalculoFake;

  FNFSeRepo.NFSeToReturn := CriarNFSe(ASituacao);

  FUseCase := RemoverNFSeOSUseCase.Create(
    FConnection, FNFSeRepo, FTributosRepo, FOSRepo, FCalculo, FAplicador);
end;

function TTestRemoverNFSeOSUseCase.CriarNFSe(ASituacao: SituacaoNFSeEnum): NFSeEtd;
begin
  Result := NFSeEtd.Create();
  Result.Id := NFSE_ID;
  Result.Situacao := ASituacao;
  Result.NaturezaEmissao := nemtPrestadorWS;
  Result.LayoutNFSe := lytPrefeitura;
  Result.VServ := CurrencyNullable.Create(100);
end;

procedure TTestRemoverNFSeOSUseCase.DeveAbortarEExecutarRollbackQuandoCalculoBloqueado;
begin
  Montar(True);

  Assert.WillRaise(
    procedure
    begin
      FUseCase.Executar(NFSE_ID, NUMERO_OS, EMPRESA_ID);
    end,
    EValidacaoNegocio);

  Assert.AreEqual(1, FCalculoFake.Chamadas);
  Assert.AreEqual(0, FAplicadorFake.Chamadas);
  Assert.AreEqual(0, FNFSeRepo.AlterarChamadas);
  Assert.AreEqual(0, FNFSeRepo.RemoverRelacionamentoChamadas);
  Assert.AreEqual(0, FOSRepo.RemoverVinculoChamadas);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.IsTrue(FTransactionState.TransactionDestroyed);
end;

procedure TTestRemoverNFSeOSUseCase.NaoDevePrefixarMensagemDaValidacaoDeNegocio;
var
  Mensagem: string;
begin
  Montar(True);
  Mensagem := '';

  try
    FUseCase.Executar(NFSE_ID, NUMERO_OS, EMPRESA_ID);
  except
    on E: EValidacaoNegocio do
      Mensagem := E.Message;
  end;

  Assert.IsTrue(Pos(MSG_CALCULO_BLOQUEADO, Mensagem) > 0, 'Mensagem: ' + Mensagem);
  Assert.AreEqual(0, Pos('Erro de execu', Mensagem), 'Mensagem: ' + Mensagem);
end;

procedure TTestRemoverNFSeOSUseCase.DeveRemoverEConfirmarQuandoCalculoNaoBloqueado;
begin
  Montar(False);

  FUseCase.Executar(NFSE_ID, NUMERO_OS, EMPRESA_ID);

  Assert.AreEqual(1, FCalculoFake.Chamadas);
  Assert.AreEqual(1, FAplicadorFake.Chamadas);
  Assert.AreEqual(1, FNFSeRepo.AlterarChamadas);
  Assert.AreEqual(1, FNFSeRepo.RemoverRelacionamentoChamadas);
  Assert.AreEqual(1, FOSRepo.RemoverVinculoChamadas);
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
end;

procedure TTestRemoverNFSeOSUseCase.NaoDeveCalcularNemAlterarQuandoNFSeNaoEstaEmDigitacao;
begin
  Montar(False, sdpsAutorizada);

  Assert.WillRaise(
    procedure
    begin
      FUseCase.Executar(NFSE_ID, NUMERO_OS, EMPRESA_ID);
    end,
    EValidacaoNegocio);

  Assert.AreEqual(0, FCalculoFake.Chamadas);
  Assert.AreEqual(0, FAplicadorFake.Chamadas);
  Assert.AreEqual(0, FNFSeRepo.AlterarChamadas);
  Assert.AreEqual(0, FNFSeRepo.RemoverRelacionamentoChamadas);
  Assert.AreEqual(0, FOSRepo.RemoverVinculoChamadas);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.IsTrue(FTransactionState.TransactionDestroyed);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestRemoverNFSeOSUseCase);

end.
