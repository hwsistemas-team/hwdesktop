unit Test_CriarEmitirNFSeAgrupadasUseCase;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  Classes,
  CriarEmitirNFSeAgrupadasUseCaseUnit,
  ICriarEmitirNFSeAgrupadasUseCaseUnit,
  CriarNFSeAgrupadasInputUnit,
  ICalcularTributosNFSeServiceUnit,
  INFSeCalculoAplicadorServiceUnit,
  INFSeAgrupamentoServiceUnit,
  IInicializarDpsServiceUnit,
  IPedVendaRepositoryUnit,
  IPrepararNFSeParaEmissaoServiceUnit,
  IEmitirNFSeServiceUnit,
  EmitirNFSeCommandUnit,
  EmitirLoteNFSeCommandUnit,
  EmissaoLoteNFSeOutputUnit,
  ResultadoOperacaoDFeUnit,
  ConfiguracaoNFSeModelUnit,
  NFSeAtualizarSituacaoTypesUnit,
  NFSeModelUnit,
  NFSeEtdUnit,
  NFSeOSEtdUnit,
  OSItemFiscalEtdUnit,
  TipoComunsUnit,
  UpdatePedvendaVinculoNFSeCommandsUnit,
  UpdatePedvendaEmissaoNFSeCommandsUnit,
  UpdatePedvendaVinculoDpsNFSeCommandUnit,
  UpdatePedvendaVinculoNFSeSubstituidaCommandUnit,
  FakeTransactionUnit,
  ITransactionUnit,
  FakeDatabaseConnectionUnit,
  FakeCalculoTributosNFSeUnit,
  StubNFSeRepositoryUnit,
  StubTributosDFeRepositoryUnit,
  StubSessionContextUnit,
  StubConfiguracaoNFSeServiceUnit;

type
  // O caso de uso nao libera a transacao; o teste a libera no TearDown para nao reportar vazamento
  TFakeDatabaseConnectionLote = class(TFakeDatabaseConnection)
  private
    FUltimaTransacao: ITransaction;
  public
    function BeginTransaction(): ITransaction; override;
    procedure LiberarUltimaTransacao(AState: TTransactionSpyState);
  end;

  TNFSeAgrupamentoFake = class(TInterfacedObject, INFSeAgrupamentoService)
  private
    FGrupos: NFSeAgrupamentosOS;
  public
    procedure Configurar(const AGrupos: NFSeAgrupamentosOS);
    function AgruparItensParaNFSe(
      const Itens: OSItemFiscalEtdlList; AgruparPorCTribNac: Boolean
    ): NFSeAgrupamentosOS;
  end;

  TInicializarDpsFake = class(TInterfacedObject, IInicializarDpsService)
  public
    function Executar(const Input: InicializarDpsCommand): NFSeModel;
  end;

  TPrepararNFSeParaEmissaoFake = class(TInterfacedObject, IPrepararNFSeParaEmissaoService)
  private
    FChamadas: Integer;
    FIdsPreparados: TArrayString;
  public
    function Preparar(
      const NFSeId: string; EmpresaId: Integer; const Config: ConfiguracaoNFSeModel
    ): PreparacaoNFSeResult;
    property Chamadas: Integer read FChamadas;
    property IdsPreparados: TArrayString read FIdsPreparados;
  end;

  TEmitirNFSeFake = class(TInterfacedObject, IEmitirNFSeService)
  private
    FChamadas: Integer;
    FIdsEnviados: TArrayString;
    FUltimoResultado: EmissaoLoteNFSeOutput;
  public
    destructor Destroy; override;
    function Consultar(const Input: EmitirNFSeCommand): ResultadoOperacaoDFe;
    function Emitir(const Input: EmitirNFSeCommand): ResultadoOperacaoDFe; overload;
    function Emitir(const Input: EmitirLoteNFSeCommand): EmissaoLoteNFSeOutput; overload;
    property Chamadas: Integer read FChamadas;
    property IdsEnviados: TArrayString read FIdsEnviados;
  end;

  TNFSeRepositoryLote = class(TNFSeRepositoryStub)
  private
    FCriarChamadas: Integer;
    FAlterarChamadas: Integer;
    FRelacionamentoChamadas: Integer;
    FAtualizarNumeroChamadas: Integer;
    FGetNFSeChamadas: Integer;
    FNFSeExistente: NFSeEtd;
  public
    destructor Destroy; override;
    procedure ConfigurarNFSeExistente(ANFSe: NFSeEtd);
    function GetNFSe(const Id: string; EmpresaId: Integer): NFSeEtd; override;
    function CriarNFSeParaEmissao(Input: NFSeEtd): NFSeEtd; override;
    function AlterarNFSeParaEmissao(Input: NFSeEtd): NFSeEtd; override;
    procedure CriarRelacionamento(const Input: NFSeOSEtd); override;
    function AtualizarNFSe(const Input: NFSeAtualizarNumeroRPSModel): NFSeEtd; overload; override;
    property CriarChamadas: Integer read FCriarChamadas;
    property AlterarChamadas: Integer read FAlterarChamadas;
    property RelacionamentoChamadas: Integer read FRelacionamentoChamadas;
    property AtualizarNumeroChamadas: Integer read FAtualizarNumeroChamadas;
    property GetNFSeChamadas: Integer read FGetNFSeChamadas;
  end;

  TPedVendaRepositoryLote = class(IPedVendaRepository)
  private
    FItens: array of OSItemFiscalEtd;
    FVincularChamadas: Integer;
  public
    constructor Create;
    procedure AdicionarItem(AItem: OSItemFiscalEtd);
    function ListarItensFiscaisOS(const NumerosOS: TArrayInteger): OSItemFiscalEtdlList; override;
    procedure VincularComNFSe(const Input: UpdatePedvendaVinculoNFSeCommand); override;
    procedure RemoverVinculoComNFSe(const Input: UpdatePedvendaRemoverVinculoNFSeCommand); override;
    procedure AtualizarVinculoEmissaoNFSe(const Input: UpdatePedvendaEmissaoNFSeCommand); override;
    procedure AtualizarVinculoDPS(const Input: UpdatePedvendaVinculoDpsNFSeCommand); override;
    procedure AtualizarVinculoNFSeSubstituicao(const Input: UpdatePedvendaVinculoNFSeSubstituidaCommand); override;
    property VincularChamadas: Integer read FVincularChamadas;
  end;

  [TestFixture]
  TTestCriarEmitirNFSeAgrupadasUseCase = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: TFakeDatabaseConnectionLote;
    FNFSeRepo: TNFSeRepositoryLote;
    FTributosRepo: TTributosDFeRepositoryStub;
    FOSRepo: TPedVendaRepositoryLote;
    FAgrupamentoFake: TNFSeAgrupamentoFake;
    FAgrupamento: INFSeAgrupamentoService;
    FCalculoFake: TFakeCalcularTributosNFSeService;
    FCalculo: ICalcularTributosNFSeService;
    FAplicadorFake: TFakeCalculoAplicadorService;
    FAplicador: INFSeCalculoAplicadorService;
    FPrepararFake: TPrepararNFSeParaEmissaoFake;
    FPreparar: IPrepararNFSeParaEmissaoService;
    FEmitirFake: TEmitirNFSeFake;
    FEmitir: IEmitirNFSeService;
    FUseCase: ICriarEmitirNFSeAgrupadasUseCase;
    FResultado: EmissaoLoteNFSeOutput;

    procedure Montar(const ACalculo: TFakeCalcularTributosNFSeService);
    function CriarConfiguracao: ConfiguracaoNFSeModel;
    function CriarItemOS(AOSId, AClienteId: Integer; const ANFSeId: string): OSItemFiscalEtd;
    function CriarGrupo(AOSId, AClienteId: Integer; const ACodigoFiscal: string = '010701'): NFSeAgrupamentoOS;
    function CriarNFSe(const AId: string): NFSeEtd;
    function Executar(const ANumerosOS: TArrayInteger; ACriarEmitir: Boolean = False): EmissaoLoteNFSeOutput;
    function ContemMensagem(const AResultado: EmissaoLoteNFSeOutput; const ATrecho: string): Boolean;
    function ContarMensagens(const AResultado: EmissaoLoteNFSeOutput; const ATrecho: string): Integer;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure NaoDeveGravarVincularNemListarNotaNovaBloqueada;

    [Test]
    procedure DeveContinuarComAsDemaisNotasQuandoUmGrupoBloqueado;

    [Test]
    procedure NaoDeveAlterarNemListarNotaExistenteBloqueada;

    [Test]
    procedure DeveGravarNotaQuandoCalculoNaoBloqueado;

    [Test]
    procedure NaoDeveRecarregarNemEnviarNotaExistenteComMesclagemBloqueada;

    [Test]
    procedure DeveContinuarComAsDemaisNotasQuandoCalculoLancaExcecao;

    [Test]
    procedure NaoDeveReprocessarNotaExistenteComDuasLinhasAposExcecaoNoPasso6;

    [Test]
    procedure NaoDeveReprocessarNotaExistenteComDuasLinhasAposBloqueioNoPasso6;

    [Test]
    procedure NaoDeveRecalcularNotaExistenteForaDeDigitacaoNoLote;

    [Test]
    procedure NaoDeveRecalcularNotaExistenteForaDeDigitacaoNaMesclagem;
  end;

implementation

uses
  StrUtils,
  NFSeTypesUnit,
  NFSeParticipanteEtdUnit,
  TributoDFeContextEtdUnit,
  CurrencyNullableUnit,
  DateAndTimeNullableUnit,
  StringNullableUnit,
  IntegerNullableUnit,
  ValidacaoOutputUnit,
  ValidacaoItemOutputUnit,
  ValidationEntityOutputUnit,
  CertificadoDigitalConfigUnit,
  WebServiceDFeModelUnit;

const
  EMPRESA_ID = 1;

{ TFakeDatabaseConnectionLote }

function TFakeDatabaseConnectionLote.BeginTransaction: ITransaction;
begin
  Result := inherited BeginTransaction();
  FUltimaTransacao := Result;
end;

procedure TFakeDatabaseConnectionLote.LiberarUltimaTransacao(AState: TTransactionSpyState);
begin
  if (FUltimaTransacao <> nil) and not AState.FreeTransactionCalled then
    FUltimaTransacao.FreeTransaction();

  FUltimaTransacao := nil;
end;

{ TNFSeAgrupamentoFake }

procedure TNFSeAgrupamentoFake.Configurar(const AGrupos: NFSeAgrupamentosOS);
begin
  FGrupos := AGrupos;
end;

function TNFSeAgrupamentoFake.AgruparItensParaNFSe(
  const Itens: OSItemFiscalEtdlList; AgruparPorCTribNac: Boolean): NFSeAgrupamentosOS;
begin
  Result := FGrupos;
end;

{ TInicializarDpsFake }

function TInicializarDpsFake.Executar(const Input: InicializarDpsCommand): NFSeModel;
var
  NFSe: NFSeEtd;
begin
  NFSe := NFSeEtd.Create();
  NFSe.Situacao := sdpsRascunho;
  NFSe.NaturezaEmissao := nemtPrestadorWS;
  NFSe.LayoutNFSe := lytPrefeitura;
  NFSe.ParticipantePrincipal := NFSeParticipanteEtd.Create();
  NFSe.CodEmpresa := Input.EmpresaId;
  NFSe.CodCliente := IntegerNullable.Create(Input.ClienteId);
  NFSe.DCompet := DateNullable.Create(Input.DataCompetencia);

  Result := NFSeModel.Create(NFSe, TributoDFeContextEtd(nil));
end;

{ TPrepararNFSeParaEmissaoFake }

function TPrepararNFSeParaEmissaoFake.Preparar(
  const NFSeId: string; EmpresaId: Integer; const Config: ConfiguracaoNFSeModel
): PreparacaoNFSeResult;
var
  NFSe: NFSeEtd;
begin
  Inc(FChamadas);
  SetLength(FIdsPreparados, Length(FIdsPreparados) + 1);
  FIdsPreparados[High(FIdsPreparados)] := NFSeId;

  NFSe := NFSeEtd.Create();
  NFSe.Id := NFSeId;
  NFSe.NDps := IntegerNullable.Create(FChamadas);
  Result := PreparacaoNFSeResult.Create(NFSe, ValidationEntityOutput.Create());
end;

{ TEmitirNFSeFake }

destructor TEmitirNFSeFake.Destroy;
begin
  FUltimoResultado.Free();
  inherited;
end;

function TEmitirNFSeFake.Consultar(const Input: EmitirNFSeCommand): ResultadoOperacaoDFe;
begin
  raise Exception.Create('Unexpected call to TEmitirNFSeFake.Consultar');
end;

function TEmitirNFSeFake.Emitir(const Input: EmitirNFSeCommand): ResultadoOperacaoDFe;
begin
  raise Exception.Create('Unexpected call to TEmitirNFSeFake.Emitir');
end;

function TEmitirNFSeFake.Emitir(const Input: EmitirLoteNFSeCommand): EmissaoLoteNFSeOutput;
begin
  Inc(FChamadas);
  FIdsEnviados := Input.NFSeIDs;
  FreeAndNil(FUltimoResultado);
  FUltimoResultado := EmissaoLoteNFSeOutput.Create(
    Input.NFSeIDs, ValidacaoOutput.Create(), Length(Input.NFSeIDs)
  );
  Result := FUltimoResultado;
end;

{ TNFSeRepositoryLote }

destructor TNFSeRepositoryLote.Destroy;
begin
  FNFSeExistente.Free();
  inherited;
end;

procedure TNFSeRepositoryLote.ConfigurarNFSeExistente(ANFSe: NFSeEtd);
begin
  FNFSeExistente.Free();
  FNFSeExistente := ANFSe;
end;

function TNFSeRepositoryLote.GetNFSe(const Id: string; EmpresaId: Integer): NFSeEtd;
begin
  Inc(FGetNFSeChamadas);
  if Assigned(FNFSeExistente) then
  begin
    Result := NFSeEtd(FNFSeExistente.Clone());
    Result.Id := Id;
  end
  else
    Result := inherited GetNFSe(Id, EmpresaId);
end;

function TNFSeRepositoryLote.CriarNFSeParaEmissao(Input: NFSeEtd): NFSeEtd;
begin
  Inc(FCriarChamadas);
  Result := NFSeEtd(Input.Clone());
  Result.Id := 'NFSE-NOVA-' + IntToStr(FCriarChamadas);
end;

function TNFSeRepositoryLote.AlterarNFSeParaEmissao(Input: NFSeEtd): NFSeEtd;
begin
  Inc(FAlterarChamadas);
  Result := NFSeEtd(Input.Clone());
end;

procedure TNFSeRepositoryLote.CriarRelacionamento(const Input: NFSeOSEtd);
begin
  Inc(FRelacionamentoChamadas);
end;

function TNFSeRepositoryLote.AtualizarNFSe(const Input: NFSeAtualizarNumeroRPSModel): NFSeEtd;
begin
  Inc(FAtualizarNumeroChamadas);
  Result := NFSeEtd.Create();
  Result.Id := Input.Id;
  Result.Situacao := sdpsRascunho;
  Result.NaturezaEmissao := nemtPrestadorWS;
  Result.LayoutNFSe := lytPrefeitura;
  Result.ParticipantePrincipal := NFSeParticipanteEtd.Create();
end;

{ TPedVendaRepositoryLote }

constructor TPedVendaRepositoryLote.Create;
begin
  inherited Create(nil);
end;

procedure TPedVendaRepositoryLote.AdicionarItem(AItem: OSItemFiscalEtd);
begin
  SetLength(FItens, Length(FItens) + 1);
  FItens[High(FItens)] := AItem;
end;

function TPedVendaRepositoryLote.ListarItensFiscaisOS(const NumerosOS: TArrayInteger): OSItemFiscalEtdlList;
var
  I: Integer;
begin
  Result := OSItemFiscalEtdlList.Create();
  for I := 0 to High(FItens) do
    Result.Add(OSItemFiscalEtd(FItens[I].Clone()));
end;

procedure TPedVendaRepositoryLote.VincularComNFSe(const Input: UpdatePedvendaVinculoNFSeCommand);
begin
  Inc(FVincularChamadas);
end;

procedure TPedVendaRepositoryLote.RemoverVinculoComNFSe(const Input: UpdatePedvendaRemoverVinculoNFSeCommand);
begin
  raise Exception.Create('Unexpected call to TPedVendaRepositoryLote.RemoverVinculoComNFSe');
end;

procedure TPedVendaRepositoryLote.AtualizarVinculoEmissaoNFSe(const Input: UpdatePedvendaEmissaoNFSeCommand);
begin
  raise Exception.Create('Unexpected call to TPedVendaRepositoryLote.AtualizarVinculoEmissaoNFSe');
end;

procedure TPedVendaRepositoryLote.AtualizarVinculoDPS(const Input: UpdatePedvendaVinculoDpsNFSeCommand);
begin
  raise Exception.Create('Unexpected call to TPedVendaRepositoryLote.AtualizarVinculoDPS');
end;

procedure TPedVendaRepositoryLote.AtualizarVinculoNFSeSubstituicao(
  const Input: UpdatePedvendaVinculoNFSeSubstituidaCommand);
begin
  raise Exception.Create('Unexpected call to TPedVendaRepositoryLote.AtualizarVinculoNFSeSubstituicao');
end;

{ TTestCriarEmitirNFSeAgrupadasUseCase }

procedure TTestCriarEmitirNFSeAgrupadasUseCase.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FTransactionState.TransactionId := 'TRANSACTION-TEST';
  FConnection := TFakeDatabaseConnectionLote.Create(FTransactionState);
  FNFSeRepo := TNFSeRepositoryLote.Create;
  FTributosRepo := TTributosDFeRepositoryStub.Create;
  FOSRepo := TPedVendaRepositoryLote.Create;
  FAgrupamentoFake := TNFSeAgrupamentoFake.Create;
  FAgrupamento := FAgrupamentoFake;
  FAplicadorFake := TFakeCalculoAplicadorService.Create;
  FAplicador := FAplicadorFake;
  FPrepararFake := TPrepararNFSeParaEmissaoFake.Create;
  FPreparar := FPrepararFake;
  FEmitirFake := TEmitirNFSeFake.Create;
  FEmitir := FEmitirFake;
end;

procedure TTestCriarEmitirNFSeAgrupadasUseCase.TearDown;
var
  I: Integer;
begin
  FreeAndNil(FResultado);
  FUseCase := nil;
  FCalculo := nil;
  FCalculoFake := nil;
  FAplicador := nil;
  FAplicadorFake := nil;
  FPreparar := nil;
  FPrepararFake := nil;
  FEmitir := nil;
  FEmitirFake := nil;
  FAgrupamento := nil;
  FAgrupamentoFake := nil;

  FConnection.LiberarUltimaTransacao(FTransactionState);

  for I := 0 to High(FOSRepo.FItens) do
    FOSRepo.FItens[I].Free;
  FOSRepo.Free;
  FTributosRepo.Free;
  FNFSeRepo.Free;
  FConnection.Free;
  FTransactionState.Free;
end;

function TTestCriarEmitirNFSeAgrupadasUseCase.CriarConfiguracao: ConfiguracaoNFSeModel;
begin
  Result := ConfiguracaoNFSeModel.Create(
    '1',
    False,
    False,
    True,
    False,
    False,
    False,
    3550308,
    raNaoDefinido,
    0,
    StringNullable.NullInstance(),
    osnNaoDefinido,
    CurrencyNullable.NullInstance(),
    lytNacionalSemIbsCbs,
    CertificadoDigitalConfig.Create('', '', '', ''),
    WebServiceDFeModel.Create(False, 3550308, '', '', '', '', False, False, 0, 0, 0, 0),
    OpcoesDiscriminacaoModel.Create(False, False, sLineBreak),
    OpcoesImpressaoModel.Create(False, ''),
    DateTimeNullable.NullInstance(),
    False
  );
end;

procedure TTestCriarEmitirNFSeAgrupadasUseCase.Montar(const ACalculo: TFakeCalcularTributosNFSeService);
begin
  FCalculoFake := ACalculo;
  FCalculo := FCalculoFake;

  FUseCase := CriarEmitirNFSeAgrupadasUseCase.Create(
    FConnection,
    TSessionContextStub.Create(EMPRESA_ID),
    FNFSeRepo,
    FTributosRepo,
    FOSRepo,
    FAgrupamento,
    TStubConfiguracaoNFSeService.Create(CriarConfiguracao),
    TInicializarDpsFake.Create,
    FCalculo,
    FAplicador,
    FPreparar,
    FEmitir
  );
end;

function TTestCriarEmitirNFSeAgrupadasUseCase.CriarItemOS(
  AOSId, AClienteId: Integer; const ANFSeId: string): OSItemFiscalEtd;
var
  NFSeId: StringNullable;
begin
  if ANFSeId = '' then
    NFSeId := StringNullable.NullInstance()
  else
    NFSeId := StringNullable.Create(ANFSeId);

  Result := OSItemFiscalEtd.Create(
    AOSId, EMPRESA_ID, AClienteId, IntegerNullable.Create(1), Date, 'Servico ' + IntToStr(AOSId),
    StringNullable.NullInstance(), StringNullable.NullInstance(),
    100, 0, 0, '0107', '010701',
    NFSeId, Int64Nullable.NullInstance(), IntegerNullable.NullInstance(), False);
end;

function TTestCriarEmitirNFSeAgrupadasUseCase.CriarGrupo(
  AOSId, AClienteId: Integer; const ACodigoFiscal: string
): NFSeAgrupamentoOS;
var
  Registros: NFSeRegistroOSArray;
begin
  SetLength(Registros, 1);
  Registros[0] := NFSeRegistroOS.Create(AOSId);
  Registros[0].Acumular(100, 0);
  Registros[0].AddServicoId(1);

  Result := NFSeAgrupamentoOS.Create(AClienteId, 1, Date, 100, 0, ACodigoFiscal, Registros);
end;

function TTestCriarEmitirNFSeAgrupadasUseCase.CriarNFSe(const AId: string): NFSeEtd;
begin
  Result := NFSeEtd.Create();
  Result.Id := AId;
  Result.CodEmpresa := EMPRESA_ID;
  Result.Situacao := sdpsRascunho;
  Result.NaturezaEmissao := nemtPrestadorWS;
  Result.LayoutNFSe := lytPrefeitura;
  Result.ParticipantePrincipal := NFSeParticipanteEtd.Create();
end;

function TTestCriarEmitirNFSeAgrupadasUseCase.Executar(
  const ANumerosOS: TArrayInteger; ACriarEmitir: Boolean
): EmissaoLoteNFSeOutput;
begin
  FreeAndNil(FResultado);
  FResultado := FUseCase.Executar(CriarNFSeAgrupadasInput.Create(ANumerosOS, True, False, False, ACriarEmitir));
  Result := FResultado;
end;

function TTestCriarEmitirNFSeAgrupadasUseCase.ContemMensagem(
  const AResultado: EmissaoLoteNFSeOutput; const ATrecho: string): Boolean;
var
  I: Integer;
begin
  for I := 0 to High(AResultado.Validacoes.Validacoes) do
    if Pos(ATrecho, AResultado.Validacoes.Validacoes[I].Detalhe) > 0 then
    begin
      Result := True;
      Exit;
    end;

  Result := False;
end;

function TTestCriarEmitirNFSeAgrupadasUseCase.ContarMensagens(
  const AResultado: EmissaoLoteNFSeOutput; const ATrecho: string
): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to High(AResultado.Validacoes.Validacoes) do
    if Pos(ATrecho, AResultado.Validacoes.Validacoes[I].Detalhe) > 0 then
      Inc(Result);
end;

procedure TTestCriarEmitirNFSeAgrupadasUseCase.NaoDeveGravarVincularNemListarNotaNovaBloqueada;
var
  Grupos: NFSeAgrupamentosOS;
  Resultado: EmissaoLoteNFSeOutput;
  Numeros: TArrayInteger;
begin
  FOSRepo.AdicionarItem(CriarItemOS(10, 1, ''));
  SetLength(Grupos, 1);
  Grupos[0] := CriarGrupo(10, 1);
  FAgrupamentoFake.Configurar(Grupos);
  Montar(TFakeCalcularTributosNFSeService.Create(True));

  SetLength(Numeros, 1);
  Numeros[0] := 10;
  Resultado := Executar(Numeros);

  Assert.AreEqual(1, FCalculoFake.Chamadas);
  Assert.AreEqual(0, FNFSeRepo.CriarChamadas);
  Assert.AreEqual(0, FNFSeRepo.AtualizarNumeroChamadas);
  Assert.AreEqual(0, FNFSeRepo.RelacionamentoChamadas);
  Assert.AreEqual(0, FOSRepo.VincularChamadas);
  Assert.AreEqual(0, Length(Resultado.NFSeIDs));
  Assert.AreEqual(0, Resultado.TotalNotasCriadas);
  Assert.IsFalse(Resultado.Validacoes.IsValid);
  Assert.IsTrue(ContemMensagem(Resultado, 'O.S. 10'), 'Identificacao da O.S. na mensagem');
  Assert.IsTrue(ContemMensagem(Resultado, MSG_CALCULO_BLOQUEADO), 'Motivo do bloqueio na mensagem');
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
end;

procedure TTestCriarEmitirNFSeAgrupadasUseCase.DeveContinuarComAsDemaisNotasQuandoUmGrupoBloqueado;
var
  Grupos: NFSeAgrupamentosOS;
  Resultado: EmissaoLoteNFSeOutput;
  Numeros: TArrayInteger;
begin
  FOSRepo.AdicionarItem(CriarItemOS(10, 1, ''));
  FOSRepo.AdicionarItem(CriarItemOS(20, 2, ''));
  SetLength(Grupos, 2);
  Grupos[0] := CriarGrupo(10, 1);
  Grupos[1] := CriarGrupo(20, 2);
  FAgrupamentoFake.Configurar(Grupos);
  Montar(TFakeCalcularTributosNFSeService.Create(False, 1));

  SetLength(Numeros, 2);
  Numeros[0] := 10;
  Numeros[1] := 20;
  Resultado := Executar(Numeros);

  Assert.AreEqual(2, FCalculoFake.Chamadas);
  Assert.AreEqual(1, FNFSeRepo.CriarChamadas);
  Assert.AreEqual(1, FNFSeRepo.RelacionamentoChamadas);
  Assert.AreEqual(1, FOSRepo.VincularChamadas);
  Assert.AreEqual(1, Length(Resultado.NFSeIDs));
  Assert.AreEqual(1, Resultado.TotalNotasCriadas);
  Assert.IsFalse(Resultado.Validacoes.IsValid);
  Assert.IsTrue(ContemMensagem(Resultado, 'O.S. 10'), 'Mensagem da nota bloqueada');
  Assert.IsFalse(ContemMensagem(Resultado, 'O.S. 20'), 'A nota calculada nao deve gerar mensagem');
  Assert.IsTrue(FTransactionState.CommitCalled);
end;

procedure TTestCriarEmitirNFSeAgrupadasUseCase.NaoDeveAlterarNemListarNotaExistenteBloqueada;
var
  Resultado: EmissaoLoteNFSeOutput;
  Numeros: TArrayInteger;
begin
  FOSRepo.AdicionarItem(CriarItemOS(10, 1, 'NFSE-EXISTENTE'));
  FNFSeRepo.NFSeToReturn := CriarNFSe('NFSE-EXISTENTE');
  FAgrupamentoFake.Configurar(nil);
  Montar(TFakeCalcularTributosNFSeService.Create(True));

  SetLength(Numeros, 1);
  Numeros[0] := 10;
  Resultado := Executar(Numeros);

  Assert.AreEqual(1, FCalculoFake.Chamadas);
  Assert.AreEqual(0, FNFSeRepo.AlterarChamadas);
  Assert.AreEqual(0, Length(Resultado.NFSeIDs));
  Assert.IsFalse(Resultado.Validacoes.IsValid);
  Assert.IsTrue(ContemMensagem(Resultado, 'NFS-e em digita'), 'Identificacao da nota existente');
  Assert.IsTrue(ContemMensagem(Resultado, MSG_CALCULO_BLOQUEADO), 'Motivo do bloqueio na mensagem');
end;

procedure TTestCriarEmitirNFSeAgrupadasUseCase.DeveGravarNotaQuandoCalculoNaoBloqueado;
var
  Grupos: NFSeAgrupamentosOS;
  Resultado: EmissaoLoteNFSeOutput;
  Numeros: TArrayInteger;
begin
  FOSRepo.AdicionarItem(CriarItemOS(10, 1, ''));
  SetLength(Grupos, 1);
  Grupos[0] := CriarGrupo(10, 1);
  FAgrupamentoFake.Configurar(Grupos);
  Montar(TFakeCalcularTributosNFSeService.Create(False));

  SetLength(Numeros, 1);
  Numeros[0] := 10;
  Resultado := Executar(Numeros);

  Assert.AreEqual(1, FNFSeRepo.CriarChamadas);
  Assert.AreEqual(1, FNFSeRepo.AtualizarNumeroChamadas);
  Assert.AreEqual(1, FNFSeRepo.RelacionamentoChamadas);
  Assert.AreEqual(1, FOSRepo.VincularChamadas);
  Assert.AreEqual(1, Length(Resultado.NFSeIDs));
  Assert.IsTrue(Resultado.Validacoes.IsValid);
end;

procedure TTestCriarEmitirNFSeAgrupadasUseCase.NaoDeveRecarregarNemEnviarNotaExistenteComMesclagemBloqueada;
var
  Grupos: NFSeAgrupamentosOS;
  Resultado: EmissaoLoteNFSeOutput;
  Numeros: TArrayInteger;
begin
  FOSRepo.AdicionarItem(CriarItemOS(10, 1, 'NFSE-EXISTENTE'));
  FOSRepo.AdicionarItem(CriarItemOS(20, 1, ''));
  FOSRepo.AdicionarItem(CriarItemOS(30, 2, ''));
  FNFSeRepo.ConfigurarNFSeExistente(CriarNFSe('NFSE-EXISTENTE'));
  SetLength(Grupos, 2);
  Grupos[0] := CriarGrupo(20, 1, '0107');
  Grupos[1] := CriarGrupo(30, 2, '0107');
  FAgrupamentoFake.Configurar(Grupos);
  Montar(TFakeCalcularTributosNFSeService.Create(False, 1));

  SetLength(Numeros, 3);
  Numeros[0] := 10;
  Numeros[1] := 20;
  Numeros[2] := 30;
  Resultado := Executar(Numeros, True);

  Assert.AreEqual(2, FCalculoFake.Chamadas, 'Nao deve recalcular a nota existente no passo 6');
  Assert.AreEqual(1, FNFSeRepo.GetNFSeChamadas, 'Nota existente carregada apenas na mesclagem');
  Assert.AreEqual(1, FNFSeRepo.CriarChamadas);
  Assert.AreEqual(0, FNFSeRepo.AlterarChamadas);
  Assert.AreEqual(1, FNFSeRepo.AtualizarNumeroChamadas);
  Assert.AreEqual(1, FNFSeRepo.RelacionamentoChamadas);
  Assert.AreEqual(1, FOSRepo.VincularChamadas);
  Assert.AreEqual(1, FPrepararFake.Chamadas);
  Assert.AreEqual(1, Length(FPrepararFake.IdsPreparados));
  Assert.AreEqual('NFSE-NOVA-1', FPrepararFake.IdsPreparados[0], 'Somente a nota criada deve ser preparada');
  Assert.AreEqual(1, FEmitirFake.Chamadas);
  Assert.AreEqual(1, Length(FEmitirFake.IdsEnviados));
  Assert.AreEqual('NFSE-NOVA-1', FEmitirFake.IdsEnviados[0], 'Nota existente bloqueada nao deve ser enviada');
  Assert.AreEqual(1, Length(Resultado.NFSeIDs));
  Assert.AreEqual('NFSE-NOVA-1', Resultado.NFSeIDs[0], 'Nota existente bloqueada nao deve constar no resultado');
  Assert.AreEqual(1, Resultado.TotalNotasCriadas);
  Assert.IsFalse(Resultado.Validacoes.IsValid);
  Assert.IsTrue(ContemMensagem(Resultado, 'O.S. 20'), 'Mensagem da mesclagem bloqueada');
  Assert.IsTrue(ContemMensagem(Resultado, MSG_CALCULO_BLOQUEADO), 'Motivo do bloqueio na mensagem');
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
end;

procedure TTestCriarEmitirNFSeAgrupadasUseCase.DeveContinuarComAsDemaisNotasQuandoCalculoLancaExcecao;
var
  Grupos: NFSeAgrupamentosOS;
  Resultado: EmissaoLoteNFSeOutput;
  Numeros: TArrayInteger;
begin
  FOSRepo.AdicionarItem(CriarItemOS(10, 1, ''));
  FOSRepo.AdicionarItem(CriarItemOS(20, 2, ''));
  SetLength(Grupos, 2);
  Grupos[0] := CriarGrupo(10, 1);
  Grupos[1] := CriarGrupo(20, 2);
  FAgrupamentoFake.Configurar(Grupos);
  Montar(TFakeCalcularTributosNFSeService.Create(False, 0, 1));

  SetLength(Numeros, 2);
  Numeros[0] := 10;
  Numeros[1] := 20;
  Resultado := Executar(Numeros);

  Assert.AreEqual(2, FCalculoFake.Chamadas);
  Assert.AreEqual(1, FNFSeRepo.CriarChamadas);
  Assert.AreEqual(1, FNFSeRepo.AtualizarNumeroChamadas);
  Assert.AreEqual(1, FNFSeRepo.RelacionamentoChamadas);
  Assert.AreEqual(1, FOSRepo.VincularChamadas);
  Assert.AreEqual(1, Length(Resultado.NFSeIDs));
  Assert.AreEqual(1, Resultado.TotalNotasCriadas);
  Assert.IsFalse(Resultado.Validacoes.IsValid);
  Assert.IsTrue(ContemMensagem(Resultado, 'O.S. 10'), 'Identificacao da OS na mensagem');
  Assert.IsTrue(ContemMensagem(Resultado, MSG_ERRO_CALCULO), 'Detalhe da excecao na mensagem');
  Assert.IsFalse(ContemMensagem(Resultado, 'O.S. 20'), 'A nota calculada nao deve gerar mensagem');
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
end;

procedure TTestCriarEmitirNFSeAgrupadasUseCase.NaoDeveReprocessarNotaExistenteComDuasLinhasAposExcecaoNoPasso6;
var
  Resultado: EmissaoLoteNFSeOutput;
  Numeros: TArrayInteger;
begin
  FOSRepo.AdicionarItem(CriarItemOS(10, 1, 'NFSE-EXISTENTE'));
  FOSRepo.AdicionarItem(CriarItemOS(20, 1, 'NFSE-EXISTENTE'));
  FOSRepo.AdicionarItem(CriarItemOS(30, 2, 'NFSE-OUTRA'));
  FNFSeRepo.ConfigurarNFSeExistente(CriarNFSe('NFSE-EXISTENTE'));
  FAgrupamentoFake.Configurar(nil);
  Montar(TFakeCalcularTributosNFSeService.Create(False, 0, 1));

  SetLength(Numeros, 3);
  Numeros[0] := 10;
  Numeros[1] := 20;
  Numeros[2] := 30;
  Resultado := Executar(Numeros, True);

  Assert.AreEqual(2, FCalculoFake.Chamadas, 'A nota com falha nao deve ser recalculada na segunda linha');
  Assert.AreEqual(2, FNFSeRepo.GetNFSeChamadas, 'A nota com falha deve ser carregada uma unica vez');
  Assert.AreEqual(0, FNFSeRepo.CriarChamadas);
  Assert.AreEqual(0, FNFSeRepo.AlterarChamadas);
  Assert.AreEqual(0, FNFSeRepo.AtualizarNumeroChamadas);
  Assert.AreEqual(0, FNFSeRepo.RelacionamentoChamadas);
  Assert.AreEqual(0, FOSRepo.VincularChamadas);
  Assert.AreEqual(1, FPrepararFake.Chamadas);
  Assert.AreEqual(1, Length(FPrepararFake.IdsPreparados));
  Assert.AreEqual('NFSE-OUTRA', FPrepararFake.IdsPreparados[0], 'Somente o outro ID deve ser preparado');
  Assert.AreEqual(1, FEmitirFake.Chamadas);
  Assert.AreEqual(1, Length(FEmitirFake.IdsEnviados));
  Assert.AreEqual('NFSE-OUTRA', FEmitirFake.IdsEnviados[0], 'Somente o outro ID deve ser enviado');
  Assert.AreEqual(1, Length(Resultado.NFSeIDs));
  Assert.AreEqual('NFSE-OUTRA', Resultado.NFSeIDs[0], 'A nota com falha nao deve constar no resultado');
  Assert.AreEqual(1, Resultado.TotalNotasCriadas);
  Assert.IsFalse(Resultado.Validacoes.IsValid);
  Assert.IsTrue(ContemMensagem(Resultado, 'NFS-e em digita'), 'Identificacao da nota existente');
  Assert.IsTrue(ContemMensagem(Resultado, MSG_ERRO_CALCULO), 'Detalhe da excecao na mensagem');
  Assert.AreEqual(1, ContarMensagens(Resultado, 'NFS-e em digita'), 'Mensagem da falha nao deve ser duplicada');
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
end;

procedure TTestCriarEmitirNFSeAgrupadasUseCase.NaoDeveReprocessarNotaExistenteComDuasLinhasAposBloqueioNoPasso6;
var
  Resultado: EmissaoLoteNFSeOutput;
  Numeros: TArrayInteger;
begin
  FOSRepo.AdicionarItem(CriarItemOS(10, 1, 'NFSE-EXISTENTE'));
  FOSRepo.AdicionarItem(CriarItemOS(20, 1, 'NFSE-EXISTENTE'));
  FOSRepo.AdicionarItem(CriarItemOS(30, 2, 'NFSE-OUTRA'));
  FNFSeRepo.ConfigurarNFSeExistente(CriarNFSe('NFSE-EXISTENTE'));
  FAgrupamentoFake.Configurar(nil);
  Montar(TFakeCalcularTributosNFSeService.Create(False, 1));

  SetLength(Numeros, 3);
  Numeros[0] := 10;
  Numeros[1] := 20;
  Numeros[2] := 30;
  Resultado := Executar(Numeros, True);

  Assert.AreEqual(2, FCalculoFake.Chamadas, 'A nota bloqueada nao deve ser recalculada na segunda linha');
  Assert.AreEqual(2, FNFSeRepo.GetNFSeChamadas, 'A nota bloqueada deve ser carregada uma unica vez');
  Assert.AreEqual(0, FNFSeRepo.CriarChamadas);
  Assert.AreEqual(0, FNFSeRepo.AlterarChamadas);
  Assert.AreEqual(0, FNFSeRepo.AtualizarNumeroChamadas);
  Assert.AreEqual(0, FNFSeRepo.RelacionamentoChamadas);
  Assert.AreEqual(0, FOSRepo.VincularChamadas);
  Assert.AreEqual(1, FPrepararFake.Chamadas);
  Assert.AreEqual(1, Length(FPrepararFake.IdsPreparados));
  Assert.AreEqual('NFSE-OUTRA', FPrepararFake.IdsPreparados[0], 'Somente o outro ID deve ser preparado');
  Assert.AreEqual(1, FEmitirFake.Chamadas);
  Assert.AreEqual(1, Length(FEmitirFake.IdsEnviados));
  Assert.AreEqual('NFSE-OUTRA', FEmitirFake.IdsEnviados[0], 'Somente o outro ID deve ser enviado');
  Assert.AreEqual(1, Length(Resultado.NFSeIDs));
  Assert.AreEqual('NFSE-OUTRA', Resultado.NFSeIDs[0], 'A nota bloqueada nao deve constar no resultado');
  Assert.AreEqual(1, Resultado.TotalNotasCriadas);
  Assert.IsFalse(Resultado.Validacoes.IsValid);
  Assert.IsTrue(ContemMensagem(Resultado, 'NFS-e em digita'), 'Identificacao da nota existente');
  Assert.IsTrue(ContemMensagem(Resultado, MSG_CALCULO_BLOQUEADO), 'Motivo do bloqueio na mensagem');
  Assert.AreEqual(1, ContarMensagens(Resultado, 'NFS-e em digita'), 'Mensagem do bloqueio nao deve ser duplicada');
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
end;

procedure TTestCriarEmitirNFSeAgrupadasUseCase.NaoDeveRecalcularNotaExistenteForaDeDigitacaoNoLote;
var
  NotaExistente: NFSeEtd;
  Resultado: EmissaoLoteNFSeOutput;
  Numeros: TArrayInteger;
begin
  FOSRepo.AdicionarItem(CriarItemOS(10, 1, 'NFSE-EXISTENTE'));
  NotaExistente := CriarNFSe('NFSE-EXISTENTE');
  NotaExistente.Situacao := sdpsAutorizada;
  FNFSeRepo.ConfigurarNFSeExistente(NotaExistente);
  FAgrupamentoFake.Configurar(nil);
  Montar(TFakeCalcularTributosNFSeService.Create(False));

  SetLength(Numeros, 1);
  Numeros[0] := 10;
  Resultado := Executar(Numeros);

  Assert.AreEqual(0, FCalculoFake.Chamadas);
  Assert.AreEqual(1, FNFSeRepo.GetNFSeChamadas);
  Assert.AreEqual(0, FNFSeRepo.CriarChamadas);
  Assert.AreEqual(0, FNFSeRepo.AlterarChamadas);
  Assert.AreEqual(0, FNFSeRepo.RelacionamentoChamadas);
  Assert.AreEqual(0, FOSRepo.VincularChamadas);
  Assert.AreEqual(1, Length(Resultado.NFSeIDs));
  Assert.AreEqual('NFSE-EXISTENTE', Resultado.NFSeIDs[0]);
  Assert.AreEqual(0, Resultado.TotalNotasCriadas);
  Assert.IsTrue(Resultado.Validacoes.IsValid());
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
end;

procedure TTestCriarEmitirNFSeAgrupadasUseCase.NaoDeveRecalcularNotaExistenteForaDeDigitacaoNaMesclagem;
var
  NotaExistente: NFSeEtd;
  Grupos: NFSeAgrupamentosOS;
  Resultado: EmissaoLoteNFSeOutput;
  Numeros: TArrayInteger;
begin
  FOSRepo.AdicionarItem(CriarItemOS(10, 1, 'NFSE-EXISTENTE'));
  FOSRepo.AdicionarItem(CriarItemOS(20, 1, ''));
  NotaExistente := CriarNFSe('NFSE-EXISTENTE');
  NotaExistente.Situacao := sdpsAutorizada;
  FNFSeRepo.ConfigurarNFSeExistente(NotaExistente);
  SetLength(Grupos, 1);
  Grupos[0] := CriarGrupo(20, 1, '0107');
  FAgrupamentoFake.Configurar(Grupos);
  Montar(TFakeCalcularTributosNFSeService.Create(False));

  SetLength(Numeros, 2);
  Numeros[0] := 10;
  Numeros[1] := 20;
  Resultado := Executar(Numeros);

  Assert.AreEqual(1, FNFSeRepo.GetNFSeChamadas);
  Assert.AreEqual(1, FCalculoFake.Chamadas, 'Somente a nota nova deve ser calculada');
  Assert.AreEqual(0, FNFSeRepo.AlterarChamadas, 'A nota autorizada nao deve ser alterada');
  Assert.AreEqual(1, FNFSeRepo.CriarChamadas);
  Assert.AreEqual(1, FNFSeRepo.AtualizarNumeroChamadas);
  Assert.AreEqual(1, FNFSeRepo.RelacionamentoChamadas);
  Assert.AreEqual(1, FOSRepo.VincularChamadas);
  Assert.AreEqual(2, Length(Resultado.NFSeIDs));
  Assert.AreEqual(1, Resultado.TotalNotasCriadas);
  Assert.IsTrue(Resultado.Validacoes.IsValid());
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestCriarEmitirNFSeAgrupadasUseCase);

end.
