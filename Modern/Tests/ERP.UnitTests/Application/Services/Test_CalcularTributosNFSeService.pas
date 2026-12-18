unit Test_CalcularTributosNFSeService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  CalcularTributosNFSeServiceUnit,
  ICalcularTributosNFSeServiceUnit,
  CalculoTributosNFSeInputUnit,
  CalculoTributosNFSeOutputUnit,
  CalculoTotaisNFSeServiceUnit,
  NFSeModelUnit,
  NFSeEtdUnit,
  NFSeTypesUnit,
  DpsEmitirIbsCbsNacionalModelUnit,
  TipoRegraTributoDFeEnumUnit,
  StringNullableUnit,
  CurrencyNullableUnit,
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  DFeTypesUnit,
  StatusRegistroEnumUnit,
  RegraFiscalIbsCbsEtdUnit,
  IRegrasFiscaisIbsCbsRepositoryUnit,
  IResolverRegraFiscalIbsCbsServiceUnit,
  ResolverRegraFiscalIbsCbsTypesUnit,
  StubRegrasFiscaisIbsCbsRepositoryUnit,
  ICalculoBaseCalculoServiceUnit,
  ICalculadorBaseCalculoServiceUnit,
  CalcularBaseCalculoModelUnit,
  ICalculadorROCServiceUnit,
  CalcularTributoInputUnit,
  ROCDomainUnit,
  ValidacaoOutputUnit,
  TributoNFSeAproximadosOutputUnit,
  ROCItemDomainUnit,
  TributosModelUnit,
  IBSCBSModelUnit,
  ImpostoSeletivoModelUnit,
  TransferenciaCreditoModelUnit,
  AjusteCompetenciaModelUnit,
  EstornoCreditoModelUnit,
  CreditoPresumidoOperacaoModelUnit,
  CreditoPresumidoIBSZFMModelUnit,
  OperacaoConsumoModelUnit,
  ValoresTotaisDomainUnit,
  ICalcularISSQNServiceUnit,
  CalculoISSQNResultUnit,
  ICalcularPisCofinsServiceUnit,
  CalculoPisCofinsInputUnit,
  CalculoPisCofinsResultUnit,
  ICalcularRetenFederalServiceUnit,
  CalculoRetenFederalInputUnit,
  CalculoRetenFederalResultUnit,
  ICalcularTributosAproximadosServiceUnit,
  CalcularTributosAproximadosTypesUnit,
  IParametrosFiscaisNFSeServiceUnit,
  ParametrosFiscaisNFSeCommandUnit,
  IAplicarRegrasTributosNFSeServiceUnit,
  TipoRetencaoFederalPJEnumUnit,
  NFSeSubstEtdUnit,
  StubNFSeRepositoryUnit,
  IDecisaoCortePisCofinsServiceUnit,
  DecisaoCortePisCofinsTypesUnit,
  DecisaoCortePisCofinsServiceUnit,
  CalcularRetenFederalServiceUnit,
  AplicarRegrasTributosNFSeServiceUnit,
  MarcoFiscalTypesUnit,
  MarcoFiscalVigenciaResolverUnit,
  MarcoFiscalConstantsUnit,
  FakeDecisaoCortePisCofinsServiceUnit,
  FakeMarcoFiscalRepositoryUnit,
  FakeErrorLoggerUnit,
  NFSeCalculoAplicadorServiceUnit,
  Classes;

type
  TResolverAutomaticoStub = class(TInterfacedObject, IResolverRegraFiscalIbsCbsService)
  private
    FExecutarChamadas: Integer;
  public
    function Executar(const Input: ResolverRegraFiscalIbsCbsInput): ResolverRegraFiscalIbsCbsResult;
    function Analisar(const Input: ResolverRegraFiscalIbsCbsInput): ResolverRegraFiscalIbsCbsAnalise;
    property ExecutarChamadas: Integer read FExecutarChamadas;
  end;

  TCalculadorBaseCalculoStub = class(TInterfacedObject, ICalculadorBaseCalculoService)
  private
    FChamadasIbsCbs: Integer;
    FUltimoIbsCbs: BaseCalculoIbsCbsModel;
  public
    function CalculaIS(const Input: BaseCalculoISMercadoriasModel): Currency;
    function CalculaIbsCbs(const Input: BaseCalculoIbsCbsModel): Currency;
    property ChamadasIbsCbs: Integer read FChamadasIbsCbs;
    property UltimoIbsCbs: BaseCalculoIbsCbsModel read FUltimoIbsCbs;
  end;

  TParametrosFiscaisStub = class(TInterfacedObject, IParametrosFiscaisNFSeService)
  private
    FChamadas: Integer;
    FAliqRetPis: Currency;
    FAliqRetCofins: Currency;
    FAliqRetIrrf: Currency;
    FAliqRetCsll: Currency;
    FAliqRetCP: Currency;
    FIsSimplesNacional: Boolean;
    FRetsFedCliente: TipoRetencaoFederalPJEnumSet;
  public
    function Executar(const Input: ParametrosFiscaisNFSeCommand): ParametrosFiscaisNFSeResult;
    property Chamadas: Integer read FChamadas;
    property AliqRetPis: Currency read FAliqRetPis write FAliqRetPis;
    property AliqRetCofins: Currency read FAliqRetCofins write FAliqRetCofins;
    property AliqRetIrrf: Currency read FAliqRetIrrf write FAliqRetIrrf;
    property AliqRetCsll: Currency read FAliqRetCsll write FAliqRetCsll;
    property AliqRetCP: Currency read FAliqRetCP write FAliqRetCP;
    property IsSimplesNacional: Boolean read FIsSimplesNacional write FIsSimplesNacional;
    property RetsFedCliente: TipoRetencaoFederalPJEnumSet read FRetsFedCliente write FRetsFedCliente;
  end;

  TCalcularISSQNStub = class(TInterfacedObject, ICalcularISSQNService)
  public
    function Executar(Aliquota, BaseCalculo: Currency): CalculoISSQNResult;
  end;

  TCalcularPisCofinsStub = class(TInterfacedObject, ICalcularPisCofinsService)
  private
    FChamadas: Integer;
    FValorPis: Currency;
    FValorCofins: Currency;
  public
    constructor Create;
    function Executar(const Input: CalculoPisCofinsInput): CalculoPisCofinsResult;
    property Chamadas: Integer read FChamadas;
    property ValorPis: Currency read FValorPis write FValorPis;
    property ValorCofins: Currency read FValorCofins write FValorCofins;
  end;

  TCalcularRetenFederalStub = class(TInterfacedObject, ICalcularRetenFederalService)
  private
    FVRetPis: Currency;
    FVRetCofins: Currency;
    FChamadas: Integer;
    FUltimaEntrada: CalculoRetenFederalInput;
  public
    constructor Create;
    function Executar(const Input: CalculoRetenFederalInput): CalculoRetenFederalResult;
    property VRetPis: Currency read FVRetPis write FVRetPis;
    property VRetCofins: Currency read FVRetCofins write FVRetCofins;
    property Chamadas: Integer read FChamadas;
    property UltimaEntrada: CalculoRetenFederalInput read FUltimaEntrada;
  end;

  TAplicarRegrasTributosStub = class(TInterfacedObject, IAplicarRegrasTributosNFSeService)
  public
    function AplicarRetencoesFederais(
      const Calculo: CalculoRetenFederalResult; IsSimplesNacional: Boolean; Retencoes: TipoRetencaoFederalPJEnumSet
    ): CalculoRetenFederalResult;
    function AplicarPisCofins(
      const Calculo: CalculoPisCofinsResult; IsSimplesNacional: Boolean
    ): CalculoPisCofinsResult;
    function ObterTipoRetencaoPC(const Calculo: CalculoRetenFederalResult): TipoRetencaoPisCofinsEnum;
  end;

  TCalcularTributosAproximadosStub = class(TInterfacedObject, ICalcularTributosAproximadosService)
  public
    function Executar(const Input: CalcularTributosAproximadosInput): CalcularTributosAproximadosResult;
  end;

  TCalculadorROCStub = class(TInterfacedObject, ICalculadorROCService)
  public
    function Executar(const Input: CalcularTributoInput): ROCDomain;
  end;

  TNFSeRepositoryQueNaoPodeLer = class(TNFSeRepositoryStub)
  public
    function GetNFSe(const Id: string; EmpresaId: Integer): NFSeEtd; override;
  end;

  [TestFixture]
  TTestCalcularTributosNFSeService = class
  private
    FRegrasRepo: TRegrasFiscaisIbsCbsRepositoryStub;
    FResolverStub: TResolverAutomaticoStub;
    FCalculadorStub: TCalculadorBaseCalculoStub;
    FParametrosStub: TParametrosFiscaisStub;
    FPisCofinsStub: TCalcularPisCofinsStub;
    FRetenStub: TCalcularRetenFederalStub;
    FDecisaoFake: TFakeDecisaoCortePisCofinsService;
    FNFSeRepo: TNFSeRepositoryStub;
    FMarcoRepo: TFakeMarcoFiscalRepository;
    FLogger: TFakeErrorLogger;
    FManter: IInterfaceList;
    FServico: ICalcularTributosNFSeService;
    FModelo: NFSeModel;
    FSaida: CalculoTributosNFSeOutput;

    function CriarRegra(const AId, ACClassTrib: string): RegraFiscalIbsCbsEtd;
    function CriarNFSe: NFSeEtd;
    function CriarNFSeComCompetencia(const ACompetencia: TDateTime): NFSeEtd;
    function CriarModeloManual(const ANFSe: NFSeEtd; const ARegraFiscalId: string): NFSeModel;
    function CriarServico(
      const ADecisao: IDecisaoCortePisCofinsService;
      AUsarServicosReais: Boolean = False
    ): ICalcularTributosNFSeService;
    procedure ConfigurarAliquotasRetencao(
      const AAliqRetPis, AAliqRetCofins, AAliqRetIrrf, AAliqRetCsll, AAliqRetCP: Currency
    );
    procedure ConfigurarRetencoes(
      const ANFSe: NFSeEtd;
      const AVRetPis, AVRetCofins, AVRetCsll, AVRetIrrf, AVRetCP: Currency
    );
    procedure Manter(const AObjeto: IInterface);
    procedure UsarDecisaoReal(
      const AMarcoLocal: TDateTime = 0;
      AUsarServicosReais: Boolean = False;
      const ASituacaoRetencao: TSituacaoCortePisCofins = scpAplica
    );
    procedure ConfigurarDecisoes(
      const ASituacaoRetencao, ASituacaoProprio: TSituacaoCortePisCofins
    );
    procedure ConfigurarNotaSubstituida(const ACompetencia: TDateTime);
    procedure Substituir(const ANFSe: NFSeEtd; const ASubstituidaId: string);
    function CriarNFSeSubstituta(
      const ACompetencia, ACompetenciaSubstituida: TDateTime; AEstado: TSituacaoConferenciaCorte
    ): NFSeEtd;
    function Calcular(const ANFSe: NFSeEtd; ALegado: Boolean): CalculoTributosNFSeOutput;
    procedure LiberarSaida;
    procedure PrepararModeloSubstituto(const ACompetencia: TDateTime);
    procedure PrepararModeloComPisCofinsProprios(const ACompetencia: TDateTime);
    procedure AlterarCompetencia(const ACompetencia: TDateTime);
    procedure Recalcular(ALegado: Boolean);
    procedure AssertMoeda(const AEsperado, AAtual: Currency; const AMensagem: string);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DevePreservarRegraManualSemExecutarDeterminacaoAutomatica;

    [Test]
    procedure DeveExcluirPisCofinsProprioDaBaseComRetencaoNoCalculoCompleto;

    [Test]
    procedure DeveExcluirPisCofinsProprioDaBaseComRetencaoNoRecalculoSomenteIbsCbs;

    [Test]
    procedure DeveManterBaseProprioSemRetencaoNoCalculoCompleto;

    [Test]
    procedure DeveManterBaseProprioSemRetencaoNoRecalculoSomenteIbsCbs;

    [Test]
    procedure DeveManterRegrasDe2026NoUltimoDiaDeDezembro;

    [Test]
    procedure DeveZerarPisCofinsProprioNoPrimeiroDiaDe2027;

    [Test]
    procedure DeveBloquearSemCalcularQuandoCompetenciaAusente;

    [Test]
    procedure DeveBloquearSemCalcularQuandoMarcoIndisponivel;

    [Test]
    procedure DeveAplicarRegrasDe2026ParaCompetenciaDeDezembroEmitidaEmJaneiro;

    [Test]
    procedure DeveBloquearComItemDeValidacaoQuandoMarcoAdiadoComPisCofinsProprios;

    [Test]
    procedure NaoDeveBloquearMarcoAdiadoQuandoPisCofinsPropriosZerados;

    [Test]
    procedure DeveZerarPisCofinsRetidosNoRecalculoSomenteIbsCbsQuandoRetencaoExtinta;

    [Test]
    procedure DeveEnviarValoresProprios2026NoRecalculoSomenteIbsCbs;

    [Test]
    procedure DeveBloquearRecalculoSomenteIbsCbsQuandoMarcoAdiadoComPisCofinsProprios;

    [Test]
    procedure DeveGravarPendenteECalcularComoAnteriorQuandoHaIndicio;

    [Test]
    procedure DeveZerarPisCofinsQuandoNormal2027ComIndicio;

    [Test]
    procedure DeveManterEDeduzirPisCofinsQuandoAnteriorComIndicio;

    [Test]
    procedure DeveManterPendenteQuandoJaPendenteComIndicio;

    [Test]
    procedure DeveVoltarPendenteParaNuloQuandoIndicioDeixaDeExistir;

    [Test]
    procedure DeveVoltarPendenteParaNuloSemSubstituicao;

    [Test]
    procedure DeveManterNormal2027SemIndicio;

    [Test]
    procedure DeveManterAnteriorSemIndicio;

    [Test]
    procedure DeveIgnorarEstadoAnteriorSemIndicioParaCompetencia2027;

    [Test]
    procedure NaoDeveGerarIndicioQuandoNotaSubstituidaNaoExisteNaBase;

    [Test]
    procedure NaoDeveGerarIndicioQuandoNotaSubstituidaSemCompetencia;

    [Test]
    procedure NaoDeveGerarIndicioQuandoNotaSubstituidaAnteriorA2026;

    [Test]
    procedure DeveGerarIndicioQuandoNotaSubstituidaNoPrimeiroDiaDe2026;

    [Test]
    procedure NaoDeveGerarIndicioQuandoNotaSubstituidaNoMarcoOuDepois;

    [Test]
    procedure NaoDeveGerarIndicioQuandoNotaSubstituidaNoPrimeiroDiaDe2027;

    [Test]
    procedure DeveGerarIndicioQuandoNotaSubstituidaNoUltimoDiaDe2026;

    [Test]
    procedure DeveGerarIndicioSomenteParaSubstituidaDe2026ComMarcoPadrao;

    [Test]
    procedure NaoDeveGerarIndicioQuandoSubstituidaDe2025ComMarcoPadrao;

    [Test]
    procedure NaoDeveGerarIndicioQuandoSubstituidaDe2027ComMarcoPadrao;

    [Test]
    procedure DeveGerarIndicioQuandoSubstituidaDe2026ComMarcoAdiado;

    [Test]
    procedure NaoDeveGerarIndicioQuandoSubstituidaDe2025ComMarcoAdiado;

    [Test]
    procedure NaoDeveGerarIndicioQuandoSubstituidaDe2027AnteriorAoMarcoAdiado;

    [Test]
    procedure NaoDeveGerarIndicioQuandoSubstituidaNaoExisteNaBaseComMarcoPadrao;

    [Test]
    procedure NaoDeveGerarIndicioQuandoSubstituidaSemCompetenciaComMarcoPadrao;

    [Test]
    procedure DeveBloquearSemLerNotaSubstituidaQuandoCompetenciaAusente;

    [Test]
    procedure NaoDeveLerNotaSemSubstituicao;

    [Test]
    procedure NaoDeveLerNotaQuandoSubstituicaoNaoTemId;

    [Test]
    procedure DeveLerNotaSubstituidaPorIdEEmpresa;

    [Test]
    procedure DevePassarCompetenciaEOrigemParaADecisao;

    [Test]
    procedure DeveInformarDataAusenteParaADecisaoSemCompetencia;

    [Test]
    procedure DeveRejeitarEntradaSemCalculoRtc;

    [Test]
    procedure DeveUsarCompetenciaAtualNoRecalculoSomenteIbsCbsNosDoisSentidosDoCorteComSubstituicao;

    [Test]
    procedure DeveUsarCompetenciaAtualNoCalculoCompletoNosDoisSentidosDoCorteComSubstituicao;

    [Test]
    procedure DeveZerarPisCofinsNoRecalculoSomenteIbsCbsAoAvancarACompetenciaParaOMarco;

    [Test]
    procedure DeveRestaurarPisCofinsNoCalculoCompletoAoVoltarACompetenciaParaAntesDoMarco;

    [Test]
    procedure DeveBloquearRecalculoSomenteIbsCbsQuandoCompetenciaAtualFoiLimpa;

    [Test]
    procedure DeveZerarAliquotasRetencaoPisCofinsQuandoExtinto;

    [Test]
    procedure DevePreservarAliquotasRetencaoQuandoAplica;

    [Test]
    procedure DevePreservarAliquotasRetencaoQuandoIndicioPendente;

    [Test]
    procedure DevePreservarAliquotasRetencaoQuandoIndicioAnterior;

    [Test]
    procedure DeveManterAliquotasRetencaoQuandoDecisaoDeRetencaoAplicaComIndicioNormal2027;

    [Test]
    procedure NaoDeveCalcularRetencaoQuandoBloqueado;

    [Test]
    procedure DeveZerarPisCofinsRetidosEManterCsllEIrrfComServicosReaisEm2027;

    [Test]
    procedure NaoDeveReterSocialQuandoCsllAteDezReaisComServicosReaisEm2027;

    [Test]
    procedure DeveManterTipo3EValoresSomadosEmDezembro2026ComServicosReais;

    [Test]
    procedure DeveZerarRetencoesNoSimplesNacionalEm2027ComServicosReais;

    [Test]
    procedure DeveZerarRetencaoEManterPisCofinsProprioQuandoRetencaoExtintaEPropioAplica;

    [Test]
    procedure DeveManterRetencaoEzerarPisCofinsProprioQuandoRetencaoAplicaEPropioExtinto;

    [Test]
    procedure DeveManterCsllAcimaDeDezNoRecalculoSomenteIbsCbsComTipo8;

    [Test]
    procedure DeveZerarCsllAteDezNoRecalculoSomenteIbsCbsComTipo0;

    [Test]
    procedure DeveZerarCsllNoLimiteExatoDeDezNoRecalculoSomenteIbsCbs;

    [Test]
    procedure DeveManterCsllAcimaDoLimitePorUmCentavoNoRecalculoSomenteIbsCbs;

    [Test]
    procedure DevePreservarIrrfECpNoRecalculoSomenteIbsCbsComCsllDispensadaPeloPiso;

    [Test]
    procedure NaoDeveZerarRetencaoNoRecalculoSomenteIbsCbsQuandoMarcoIndisponivel;

    [Test]
    procedure DeveZerarPisCofinsProprioERetidoNoRecalculoSomenteIbsCbsEm2027;
  end;

implementation

const
  ORIGEM_RETENCAO_DATA_ATUAL = 'Data atual (reten' + #231 + #227 + 'o de PIS/Cofins)';

{ TResolverAutomaticoStub }

function TResolverAutomaticoStub.Analisar(
  const Input: ResolverRegraFiscalIbsCbsInput): ResolverRegraFiscalIbsCbsAnalise;
begin
  raise Exception.Create('Analisar não deveria ser chamado no cálculo NFS-e.');
end;

function TResolverAutomaticoStub.Executar(
  const Input: ResolverRegraFiscalIbsCbsInput): ResolverRegraFiscalIbsCbsResult;
begin
  Inc(FExecutarChamadas);
  Result := ResolverRegraFiscalIbsCbsResult.Create(
    rrDeterminado,
    RegraFiscalIbsCbsEtd.Create(
      'B', '', '222',
      CurrencyNullable.NullInstance(),
      CurrencyNullable.NullInstance(),
      CurrencyNullable.NullInstance(),
      IntegerNullable.NullInstance(),
      EncodeDate(2026, 1, 1),
      DateNullable.NullInstance(),
      Now, Now,
      saAtivo,
      StringNullable.NullInstance(),
      StringNullable.NullInstance(),
      nil),
    '',
    nil,
    False,
    StringNullable.NullInstance,
    '',
    0);
end;

{ TCalculadorBaseCalculoStub }

function TCalculadorBaseCalculoStub.CalculaIbsCbs(
  const Input: BaseCalculoIbsCbsModel): Currency;
begin
  Inc(FChamadasIbsCbs);
  FUltimoIbsCbs := Input;
  Result := 0;
end;

function TCalculadorBaseCalculoStub.CalculaIS(
  const Input: BaseCalculoISMercadoriasModel): Currency;
begin
  Result := 0;
end;

{ TParametrosFiscaisStub }

function TParametrosFiscaisStub.Executar(
  const Input: ParametrosFiscaisNFSeCommand): ParametrosFiscaisNFSeResult;
begin
  Inc(FChamadas);
  Result := ParametrosFiscaisNFSeResult.Create(
    0.65, 3, FAliqRetPis, FAliqRetCofins, FAliqRetIrrf, FAliqRetCsll, FAliqRetCP,
    0, 0, 5, FIsSimplesNacional, False,
    '', '', '01', tiOperacaoTributavel, trNaoRetido, trpcNaoRetido, FRetsFedCliente);
end;

{ TCalcularISSQNStub }

function TCalcularISSQNStub.Executar(Aliquota, BaseCalculo: Currency): CalculoISSQNResult;
begin
  Result := CalculoISSQNResult.Create(Aliquota, BaseCalculo, 5);
end;

{ TCalcularPisCofinsStub }

constructor TCalcularPisCofinsStub.Create;
begin
  inherited Create;
  FValorPis := 3;
  FValorCofins := 14;
end;

function TCalcularPisCofinsStub.Executar(
  const Input: CalculoPisCofinsInput): CalculoPisCofinsResult;
begin
  Inc(FChamadas);
  Result := CalculoPisCofinsResult.Create('01', 100, 0.65, FValorPis, 3, FValorCofins);
end;

{ TCalcularRetenFederalStub }

constructor TCalcularRetenFederalStub.Create;
begin
  inherited Create;
  FVRetPis := 5;
  FVRetCofins := 15;
end;

function TCalcularRetenFederalStub.Executar(
  const Input: CalculoRetenFederalInput): CalculoRetenFederalResult;
begin
  Inc(FChamadas);
  FUltimaEntrada := Input;
  Result := CalculoRetenFederalResult.Create(FVRetPis, FVRetCofins, 0, 0, 0);
end;

{ TAplicarRegrasTributosStub }

function TAplicarRegrasTributosStub.AplicarRetencoesFederais(
  const Calculo: CalculoRetenFederalResult; IsSimplesNacional: Boolean;
  Retencoes: TipoRetencaoFederalPJEnumSet): CalculoRetenFederalResult;
begin
  Result := Calculo;
end;

function TAplicarRegrasTributosStub.AplicarPisCofins(
  const Calculo: CalculoPisCofinsResult; IsSimplesNacional: Boolean): CalculoPisCofinsResult;
begin
  Result := Calculo;
end;

function TAplicarRegrasTributosStub.ObterTipoRetencaoPC(
  const Calculo: CalculoRetenFederalResult): TipoRetencaoPisCofinsEnum;
begin
  Result := trpcNaoRetido;
end;

{ TCalcularTributosAproximadosStub }

function TCalcularTributosAproximadosStub.Executar(
  const Input: CalcularTributosAproximadosInput): CalcularTributosAproximadosResult;
begin
  Result := CalcularTributosAproximadosResult.Create(0, 0, 0, 0, 0, 0, 0, 0);
end;

{ TCalculadorROCStub }

function TCalculadorROCStub.Executar(const Input: CalcularTributoInput): ROCDomain;
var
  Validacoes: ValidacaoOutput;
  Itens: ROCItens;
begin
  // Resultado valido com um item: o contexto fiscal devolvido pela producao
  // precisa representar o calculo para que a regra manual possa ser observada
  // na saida do servico. CST 410 nao exige o grupo IBS/CBS.
  Validacoes := ValidacaoOutput.Create();
  SetLength(Itens, 1);
  Itens[0] := ROCItemDomain.Create(
    1,
    TributosModel.Create(
      ImpostoSeletivoModel.NullInstance(),
      IBSCBSModel.Create(
         410,
         '',
         nil,
         nil,
         TransferenciaCreditoModel.NullInstance(),
         AjusteCompetenciaModel.NullInstance(),
         EstornoCreditoModel.NullInstance(),
         CreditoPresumidoOperacaoModel.NullInstance(),
         CreditoPresumidoIBSZFMModel.NullInstance())));
  Result := ROCDomain.Create(OperacaoConsumoModel.NullInstance(), Itens, ValoresTotaisDomain.CreateVazio, Validacoes);
end;

{ TNFSeRepositoryQueNaoPodeLer }

function TNFSeRepositoryQueNaoPodeLer.GetNFSe(const Id: string; EmpresaId: Integer): NFSeEtd;
begin
  raise Exception.Create('GetNFSe nao deveria ser chamado sem competencia');
end;

{ TTestCalcularTributosNFSeService }

function TTestCalcularTributosNFSeService.CriarRegra(
  const AId, ACClassTrib: string): RegraFiscalIbsCbsEtd;
begin
  Result := RegraFiscalIbsCbsEtd.Create(
    AId,
    '',
    ACClassTrib,
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    IntegerNullable.NullInstance(),
    EncodeDate(2026, 1, 1),
    DateNullable.NullInstance(),
    Now,
    Now,
    saAtivo,
    StringNullable.NullInstance(),
    StringNullable.NullInstance(),
    nil);
end;

function TTestCalcularTributosNFSeService.CriarNFSe: NFSeEtd;
begin
  Result := NFSeEtd.Create();
  Result.Id := 'nfse-teste';
  Result.CodEmpresa := 1;
  Result.OpInternaId := StringNullable.Create('op-interna');
  Result.LayoutNFSe := lytNacionalComIbsCbs;
  Result.Situacao := sdpsRascunho;
  Result.NaturezaEmissao := nemtPrestadorWS;
  Result.DhEmi := DateTimeNullable.Create(EncodeDate(2026, 1, 15));
  Result.CLocPrestacao := IntegerNullable.Create(3550308);
  Result.CNBS := StringNullable.Create('123456789');
  Result.VServ := CurrencyNullable.Create(100);
  Result.VDescIncond := CurrencyNullable.NullInstance();
  Result.TpEnteGov := tgvNenhum;
  Result.TpOper := togNaoDefinido;
end;

function TTestCalcularTributosNFSeService.CriarModeloManual(
  const ANFSe: NFSeEtd; const ARegraFiscalId: string): NFSeModel;
var
  IbsCbsNacional: DpsEmitirIbsCbsNacionalModel;
begin
  IbsCbsNacional := DpsEmitirIbsCbsNacionalModel.Create(
    tctManual,
    StringNullable.Create(ARegraFiscalId),
    '',
    '',
    StringNullable.NullInstance(),
    StringNullable.NullInstance(),
    StringNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance());

  Result := NFSeModel.Create(ANFSe, IbsCbsNacional);
end;

procedure TTestCalcularTributosNFSeService.Manter(const AObjeto: IInterface);
begin
  FManter.Add(AObjeto);
end;

function TTestCalcularTributosNFSeService.CriarServico(
  const ADecisao: IDecisaoCortePisCofinsService;
  AUsarServicosReais: Boolean
): ICalcularTributosNFSeService;
var
  CalcularRetenFederal: ICalcularRetenFederalService;
  AplicarRegrasTributos: IAplicarRegrasTributosNFSeService;
begin
  if AUsarServicosReais then
  begin
    CalcularRetenFederal := CalcularRetenFederalService.Create;
    AplicarRegrasTributos := AplicarRegrasTributosNFSeService.Create;
  end
  else
  begin
    CalcularRetenFederal := FRetenStub;
    AplicarRegrasTributos := TAplicarRegrasTributosStub.Create;
  end;

  Result := CalcularTributosNFSeService.Create(
    nil, nil, nil,
    FRegrasRepo,
    FParametrosStub,
    AplicarRegrasTributos,
    CalculoTotaisNFSeService.Create,
    TCalcularISSQNStub.Create,
    FPisCofinsStub,
    CalcularRetenFederal,
    TCalculadorROCStub.Create,
    FCalculadorStub,
    TCalcularTributosAproximadosStub.Create,
    FResolverStub,
    ADecisao,
    FNFSeRepo);
end;

procedure TTestCalcularTributosNFSeService.Setup;
begin
  FManter := TInterfaceList.Create;

  FRegrasRepo := TRegrasFiscaisIbsCbsRepositoryStub.Create;
  FRegrasRepo.AdicionarRegra(CriarRegra('A', '111'));

  FResolverStub := TResolverAutomaticoStub.Create;
  FCalculadorStub := TCalculadorBaseCalculoStub.Create;
  FParametrosStub := TParametrosFiscaisStub.Create;
  FPisCofinsStub := TCalcularPisCofinsStub.Create;
  FRetenStub := TCalcularRetenFederalStub.Create;
  FDecisaoFake := TFakeDecisaoCortePisCofinsService.Create;
  Manter(FResolverStub);
  Manter(FCalculadorStub);
  Manter(FParametrosStub);
  Manter(FPisCofinsStub);
  Manter(FRetenStub);
  Manter(FDecisaoFake);

  FNFSeRepo := TNFSeRepositoryStub.Create;
  FMarcoRepo := TFakeMarcoFiscalRepository.Create;
  FLogger := TFakeErrorLogger.Create;

  FServico := CriarServico(FDecisaoFake);
end;

procedure TTestCalcularTributosNFSeService.LiberarSaida;
var
  TribAprox: TributoNFSeAproximadosOutput;
begin
  if FSaida <> nil then
  begin
    TribAprox := FSaida.TribAprox;
    FSaida.Free();
    FSaida := nil;
    TribAprox.Free();
  end;
end;

procedure TTestCalcularTributosNFSeService.TearDown;
begin
  LiberarSaida();

  if FModelo <> nil then
  begin
    FModelo.IbsCbsNacional := nil;
    FreeAndNil(FModelo);
  end;

  FServico := nil;
  FManter := nil;
  FDecisaoFake := nil;
  FRetenStub := nil;
  FPisCofinsStub := nil;
  FParametrosStub := nil;
  FCalculadorStub := nil;
  FResolverStub := nil;
  FreeAndNil(FNFSeRepo);
  FreeAndNil(FMarcoRepo);
  FreeAndNil(FLogger);
  FreeAndNil(FRegrasRepo);
end;

function TTestCalcularTributosNFSeService.CriarNFSeComCompetencia(const ACompetencia: TDateTime): NFSeEtd;
begin
  Result := CriarNFSe;
  Result.DCompet := DateNullable.Create(ACompetencia);
end;

procedure TTestCalcularTributosNFSeService.UsarDecisaoReal(
  const AMarcoLocal: TDateTime; AUsarServicosReais: Boolean;
  const ASituacaoRetencao: TSituacaoCortePisCofins
);
begin
  if AMarcoLocal > 0 then
    FMarcoRepo.ConfigurarMarco(CHAVE_PISCOFINS_EXTINCAO_CORTE, AMarcoLocal, AMarcoLocal, 1);

  FDecisaoFake.ConfigurarSituacaoPorOrigem(ORIGEM_RETENCAO_DATA_ATUAL, ASituacaoRetencao);
  FDecisaoFake.ConfigurarDelegado(DecisaoCortePisCofinsService.Create(
    MarcoFiscalVigenciaResolver.Create(FMarcoRepo, FLogger)));
  FServico := CriarServico(FDecisaoFake, AUsarServicosReais);
end;

procedure TTestCalcularTributosNFSeService.ConfigurarDecisoes(
  const ASituacaoRetencao, ASituacaoProprio: TSituacaoCortePisCofins
);
begin
  FDecisaoFake.ConfigurarSituacaoPorOrigem(ORIGEM_RETENCAO_DATA_ATUAL, ASituacaoRetencao);
  FDecisaoFake.ConfigurarSituacao(ASituacaoProprio);
end;

procedure TTestCalcularTributosNFSeService.ConfigurarRetencoes(
  const ANFSe: NFSeEtd;
  const AVRetPis, AVRetCofins, AVRetCsll, AVRetIrrf, AVRetCP: Currency
);
begin
  ANFSe.VRetPis := CurrencyNullable.CreateOrNull(AVRetPis);
  ANFSe.VRetCofins := CurrencyNullable.CreateOrNull(AVRetCofins);
  ANFSe.VRetCsll := CurrencyNullable.CreateOrNull(AVRetCsll);
  ANFSe.VRetIrrf := CurrencyNullable.CreateOrNull(AVRetIrrf);
  ANFSe.VRetCP := CurrencyNullable.CreateOrNull(AVRetCP);
end;

procedure TTestCalcularTributosNFSeService.ConfigurarAliquotasRetencao(
  const AAliqRetPis, AAliqRetCofins, AAliqRetIrrf, AAliqRetCsll, AAliqRetCP: Currency
);
begin
  FParametrosStub.AliqRetPis := AAliqRetPis;
  FParametrosStub.AliqRetCofins := AAliqRetCofins;
  FParametrosStub.AliqRetIrrf := AAliqRetIrrf;
  FParametrosStub.AliqRetCsll := AAliqRetCsll;
  FParametrosStub.AliqRetCP := AAliqRetCP;
end;

procedure TTestCalcularTributosNFSeService.ConfigurarNotaSubstituida(const ACompetencia: TDateTime);
var
  Nota: NFSeEtd;
begin
  Nota := NFSeEtd.Create();
  Nota.Id := 'nfse-substituida';
  Nota.CodEmpresa := 1;

  if ACompetencia > 0 then
    Nota.DCompet := DateNullable.Create(ACompetencia);

  FNFSeRepo.NFSeToReturn := Nota;
end;

procedure TTestCalcularTributosNFSeService.Substituir(const ANFSe: NFSeEtd; const ASubstituidaId: string);
var
  SubstituidaId: StringNullable;
begin
  if ASubstituidaId = '' then
    SubstituidaId := StringNullable.NullInstance()
  else
    SubstituidaId := StringNullable.Create(ASubstituidaId);

  ANFSe.Substituida := NFSeSubstEtd.Create(
    'subst-1',
    SubstituidaId,
    StringNullable.NullInstance(),
    StringNullable.NullInstance(),
    StringNullable.NullInstance(),
    StringNullable.NullInstance(),
    IntegerNullable.NullInstance(),
    Int64Nullable.NullInstance(),
    StringNullable.NullInstance(),
    StringNullable.NullInstance());
end;

function TTestCalcularTributosNFSeService.CriarNFSeSubstituta(
  const ACompetencia, ACompetenciaSubstituida: TDateTime; AEstado: TSituacaoConferenciaCorte
): NFSeEtd;
begin
  Result := CriarNFSeComCompetencia(ACompetencia);
  Result.PCCorteSit := AEstado;
  Substituir(Result, 'nfse-substituida');
  ConfigurarNotaSubstituida(ACompetenciaSubstituida);
end;

function TTestCalcularTributosNFSeService.Calcular(
  const ANFSe: NFSeEtd; ALegado: Boolean): CalculoTributosNFSeOutput;
begin
  FModelo := CriarModeloManual(ANFSe, 'A');
  FSaida := FServico.Executar(CalculoTributosNFSeInput.Create(FModelo, True, ALegado));
  Result := FSaida;
end;

procedure TTestCalcularTributosNFSeService.PrepararModeloComPisCofinsProprios(const ACompetencia: TDateTime);
var
  NFSe: NFSeEtd;
begin
  NFSe := CriarNFSeComCompetencia(ACompetencia);
  NFSe.PCVPis := CurrencyNullable.Create(3);
  NFSe.PCVCofins := CurrencyNullable.Create(14);
  FModelo := CriarModeloManual(NFSe, 'A');
end;

procedure TTestCalcularTributosNFSeService.PrepararModeloSubstituto(const ACompetencia: TDateTime);
var
  NFSe: NFSeEtd;
begin
  NFSe := CriarNFSeSubstituta(ACompetencia, EncodeDate(2026, 11, 20), sccNenhuma);
  NFSe.PCVPis := CurrencyNullable.Create(3);
  NFSe.PCVCofins := CurrencyNullable.Create(14);
  FModelo := CriarModeloManual(NFSe, 'A');
end;

procedure TTestCalcularTributosNFSeService.AlterarCompetencia(const ACompetencia: TDateTime);
begin
  FModelo.NFSe.DCompet := DateNullable.Create(ACompetencia);
end;

procedure TTestCalcularTributosNFSeService.Recalcular(ALegado: Boolean);
var
  Aplicador: NFSeCalculoAplicadorService;
begin
  LiberarSaida();
  FSaida := FServico.Executar(CalculoTributosNFSeInput.Create(FModelo, True, ALegado));

  Aplicador := NFSeCalculoAplicadorService.Create;
  try
    Aplicador.AplicarCalculo(FModelo, FSaida, False, ALegado);
  finally
    Aplicador.Free();
  end;
end;

procedure TTestCalcularTributosNFSeService.AssertMoeda(
  const AEsperado, AAtual: Currency; const AMensagem: string);
begin
  Assert.IsTrue(AEsperado = AAtual,
    AMensagem + ': esperado ' + CurrToStr(AEsperado) + ' e obtido ' + CurrToStr(AAtual));
end;

procedure TTestCalcularTributosNFSeService.DevePreservarRegraManualSemExecutarDeterminacaoAutomatica;
var
  NFSe: NFSeEtd;
  Modelo: NFSeModel;
  Saida: CalculoTributosNFSeOutput;
  TribAprox: TributoNFSeAproximadosOutput;
begin
  Saida := nil;
  Modelo := nil;

  try
    NFSe := CriarNFSe;
    Modelo := CriarModeloManual(NFSe, 'A');
    Saida := FServico.Executar(CalculoTributosNFSeInput.Create(Modelo, True, False));
    try
      Assert.IsNotNull(Saida);
      Assert.AreEqual(0, FResolverStub.ExecutarChamadas);
      Assert.AreEqual(1, FRegrasRepo.GetByIdChamadas);
      Assert.AreEqual('A', FRegrasRepo.UltimoId);

      // A saida efetiva deve manter a regra manual e a origem manual, sem
      // substituir a escolha pela regra devolvida pelo resolvedor automatico.
      Assert.IsNotNull(Saida.TributoDFe);
      Assert.IsNotNull(Saida.TributoDFe.IbsCbs);
      Assert.AreEqual('A', Saida.TributoDFe.IbsCbs.RegraFiscalId.Value);
      Assert.IsTrue(Saida.TributoDFe.IbsCbs.TipoRegra = tctManual);
    finally
      if Saida <> nil then
      begin
        TribAprox := Saida.TribAprox;
        Saida.Free();
        if TribAprox <> nil then
          TribAprox.Free();
      end;
    end;
  finally
    if Modelo <> nil then
    begin
      Modelo.IbsCbsNacional := nil;
      Modelo.Free();
    end;
  end;
end;

procedure TTestCalcularTributosNFSeService.DeveExcluirPisCofinsProprioDaBaseComRetencaoNoCalculoCompleto;
var
  Saida: CalculoTributosNFSeOutput;
begin
  Saida := Calcular(CriarNFSeComCompetencia(EncodeDate(2026, 6, 10)), True);

  Assert.AreEqual(1, FCalculadorStub.ChamadasIbsCbs);
  AssertMoeda(3, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado a calculadora');
  AssertMoeda(14, FCalculadorStub.UltimoIbsCbs.COFINS, 'Cofins enviado a calculadora');
  AssertMoeda(17, FCalculadorStub.UltimoIbsCbs.PIS + FCalculadorStub.UltimoIbsCbs.COFINS, 'Soma de PIS e Cofins');
  AssertMoeda(5, Saida.RetenFederal.ValorPIS.Value, 'PIS retido preservado');
  AssertMoeda(15, Saida.RetenFederal.ValorCOFINS.Value, 'Cofins retido preservado');
end;

procedure TTestCalcularTributosNFSeService.DeveExcluirPisCofinsProprioDaBaseComRetencaoNoRecalculoSomenteIbsCbs;
var
  NFSe: NFSeEtd;
begin
  NFSe := CriarNFSeComCompetencia(EncodeDate(2026, 6, 10));
  NFSe.PCVPis := CurrencyNullable.Create(3);
  NFSe.PCVCofins := CurrencyNullable.Create(14);
  NFSe.VRetPis := CurrencyNullable.Create(5);
  NFSe.VRetCofins := CurrencyNullable.Create(15);

  Calcular(NFSe, False);

  Assert.AreEqual(1, FCalculadorStub.ChamadasIbsCbs);
  AssertMoeda(3, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado a calculadora');
  AssertMoeda(14, FCalculadorStub.UltimoIbsCbs.COFINS, 'Cofins enviado a calculadora');
  AssertMoeda(17, FCalculadorStub.UltimoIbsCbs.PIS + FCalculadorStub.UltimoIbsCbs.COFINS, 'Soma de PIS e Cofins');
end;

procedure TTestCalcularTributosNFSeService.DeveManterBaseProprioSemRetencaoNoCalculoCompleto;
begin
  FRetenStub.VRetPis := 0;
  FRetenStub.VRetCofins := 0;

  Calcular(CriarNFSeComCompetencia(EncodeDate(2026, 6, 10)), True);

  AssertMoeda(3, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado a calculadora');
  AssertMoeda(14, FCalculadorStub.UltimoIbsCbs.COFINS, 'Cofins enviado a calculadora');
end;

procedure TTestCalcularTributosNFSeService.DeveManterBaseProprioSemRetencaoNoRecalculoSomenteIbsCbs;
var
  NFSe: NFSeEtd;
begin
  NFSe := CriarNFSeComCompetencia(EncodeDate(2026, 6, 10));
  NFSe.PCVPis := CurrencyNullable.Create(3);
  NFSe.PCVCofins := CurrencyNullable.Create(14);

  Calcular(NFSe, False);

  AssertMoeda(3, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado a calculadora');
  AssertMoeda(14, FCalculadorStub.UltimoIbsCbs.COFINS, 'Cofins enviado a calculadora');
end;

procedure TTestCalcularTributosNFSeService.DeveManterRegrasDe2026NoUltimoDiaDeDezembro;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;

  Saida := Calcular(CriarNFSeComCompetencia(EncodeDate(2026, 12, 31)), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpAplica);
  Assert.AreEqual(1, FPisCofinsStub.Chamadas);
  Assert.AreEqual(2026, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
  AssertMoeda(3, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado a calculadora');
  AssertMoeda(14, FCalculadorStub.UltimoIbsCbs.COFINS, 'Cofins enviado a calculadora');
  AssertMoeda(3, Saida.PISCOFINS.VPis.Value, 'PIS da saida');
  Assert.IsFalse(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
  Assert.IsFalse(Saida.Bloqueado);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccNenhuma);
  Assert.IsTrue(Saida.Validacoes.IsValid);
end;

procedure TTestCalcularTributosNFSeService.DeveZerarPisCofinsProprioNoPrimeiroDiaDe2027;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;

  Saida := Calcular(CriarNFSeComCompetencia(EncodeDate(2027, 1, 1)), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpExtinto);
  Assert.AreEqual(0, FPisCofinsStub.Chamadas);
  Assert.AreEqual(1, FCalculadorStub.ChamadasIbsCbs);
  Assert.AreEqual(2027, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
  AssertMoeda(0, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado a calculadora');
  AssertMoeda(0, FCalculadorStub.UltimoIbsCbs.COFINS, 'Cofins enviado a calculadora');
  Assert.IsTrue(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
  Assert.IsTrue(Saida.PISCOFINS.VPis.IsNull);
  Assert.IsTrue(Saida.PISCOFINS.VCofins.IsNull);
  AssertMoeda(5, Saida.RetenFederal.ValorPIS.Value, 'PIS retido nao e alterado');
  Assert.IsFalse(Saida.Bloqueado);
  Assert.IsTrue(Saida.Validacoes.IsValid);
end;

procedure TTestCalcularTributosNFSeService.DeveBloquearSemCalcularQuandoCompetenciaAusente;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;
  NFSe := CriarNFSe;
  NFSe.PCCorteSit := sccAnterior;

  Saida := Calcular(NFSe, True);

  Assert.IsTrue(Saida.Bloqueado);
  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpDataAusente);
  Assert.IsFalse(Saida.Validacoes.IsValid);
  Assert.AreEqual(0, FParametrosStub.Chamadas);
  Assert.AreEqual(0, FPisCofinsStub.Chamadas);
  Assert.AreEqual(0, FCalculadorStub.ChamadasIbsCbs);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccAnterior);
  Assert.IsNull(Saida.PISCOFINS);
  Assert.IsNull(Saida.TributoDFe);
end;

procedure TTestCalcularTributosNFSeService.DeveBloquearSemCalcularQuandoMarcoIndisponivel;
var
  Saida: CalculoTributosNFSeOutput;
begin
  FDecisaoFake.ConfigurarSituacao(scpMarcoIndisponivel, fmfNenhuma);

  Saida := Calcular(CriarNFSeComCompetencia(EncodeDate(2027, 1, 5)), False);

  Assert.IsTrue(Saida.Bloqueado);
  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpMarcoIndisponivel);
  Assert.IsFalse(Saida.Validacoes.IsValid);
  Assert.AreEqual(0, FCalculadorStub.ChamadasIbsCbs);
  Assert.AreEqual(0, FPisCofinsStub.Chamadas);
end;

procedure TTestCalcularTributosNFSeService.DeveAplicarRegrasDe2026ParaCompetenciaDeDezembroEmitidaEmJaneiro;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;
  NFSe := CriarNFSeComCompetencia(EncodeDate(2026, 12, 20));
  NFSe.DhEmi := DateTimeNullable.Create(EncodeDate(2027, 1, 10));

  Saida := Calcular(NFSe, True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpAplica);
  Assert.AreEqual(1, FPisCofinsStub.Chamadas);
  Assert.AreEqual(2026, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
  AssertMoeda(3, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado a calculadora');
  Assert.IsFalse(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
end;

procedure TTestCalcularTributosNFSeService.DeveBloquearComItemDeValidacaoQuandoMarcoAdiadoComPisCofinsProprios;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal(EncodeDate(2027, 4, 1));

  Saida := Calcular(CriarNFSeComCompetencia(EncodeDate(2027, 1, 15)), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpAplica);
  Assert.IsTrue(Saida.Bloqueado);
  Assert.AreEqual(0, FCalculadorStub.ChamadasIbsCbs);
  Assert.IsFalse(Saida.Validacoes.IsValid);
  Assert.IsTrue(Pos('calculadora fiscal', Saida.Validacoes.Validacoes[0].Detalhe) > 0,
    'Item de validacao esperado: ' + Saida.Validacoes.Validacoes[0].Detalhe);
  Assert.IsTrue(Pos('2027', Saida.Validacoes.Validacoes[0].Detalhe) > 0);
end;

procedure TTestCalcularTributosNFSeService.NaoDeveBloquearMarcoAdiadoQuandoPisCofinsPropriosZerados;
var
  Saida: CalculoTributosNFSeOutput;
begin
  FPisCofinsStub.ValorPis := 0;
  FPisCofinsStub.ValorCofins := 0;
  UsarDecisaoReal(EncodeDate(2027, 4, 1));

  Saida := Calcular(CriarNFSeComCompetencia(EncodeDate(2027, 1, 15)), True);

  Assert.IsFalse(Saida.Bloqueado);
  Assert.AreEqual(1, FCalculadorStub.ChamadasIbsCbs);
  Assert.AreEqual(2027, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
  Assert.IsTrue(Saida.Validacoes.IsValid);
end;

procedure TTestCalcularTributosNFSeService.DeveZerarPisCofinsRetidosNoRecalculoSomenteIbsCbsQuandoRetencaoExtinta;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  ConfigurarDecisoes(scpExtinto, scpAplica);
  FServico := CriarServico(FDecisaoFake, True);
  NFSe := CriarNFSeComCompetencia(EncodeDate(2026, 12, 31));
  NFSe.PCCst := StringNullable.Create('01');
  NFSe.PCVBcPisCofins := CurrencyNullable.Create(100);
  NFSe.PCPAliqPis := CurrencyNullable.Create(0.65);
  NFSe.PCPAliqCofins := CurrencyNullable.Create(3);
  NFSe.PCVPis := CurrencyNullable.Create(3);
  NFSe.PCVCofins := CurrencyNullable.Create(14);
  ConfigurarRetencoes(NFSe, 5, 15, 0, 15, 0);
  NFSe.TpRetPisCofins := trpiscofinsRetidocsllNaoRetido;

  Saida := Calcular(NFSe, False);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpAplica);
  Assert.IsFalse(Saida.PisCofinsPropriosZerados);
  Assert.IsTrue(Saida.PisCofinsRetidosZerados);
  Assert.IsTrue(Saida.RetenFederal.ValorPIS.IsNull);
  Assert.IsTrue(Saida.RetenFederal.ValorCOFINS.IsNull);
  AssertMoeda(3, Saida.PISCOFINS.VPis.Value, 'PIS proprio');
  AssertMoeda(14, Saida.PISCOFINS.VCofins.Value, 'Cofins propria');
  Assert.IsTrue(Saida.PISCOFINS.TipoRetencao = trpiscofinscsllNaoRetido);
  AssertMoeda(15, Saida.RetenFederal.ValorIRRF.Value, 'IRRF preservado');
  AssertMoeda(85, Saida.TotaisNFSe.ValorLiquido, 'Valor liquido');
  AssertMoeda(85, Saida.TotaisNFSe.ValorTotalNF, 'Valor total da NF');
  AssertMoeda(15, Saida.TotaisNFSe.TotalRetencoes, 'Total de retencoes');
  Assert.IsFalse(Saida.Bloqueado);
  Assert.IsTrue(Saida.Validacoes.IsValid);
end;
procedure TTestCalcularTributosNFSeService.DeveEnviarValoresProprios2026NoRecalculoSomenteIbsCbs;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;
  NFSe := CriarNFSeComCompetencia(EncodeDate(2026, 5, 10));
  NFSe.PCVPis := CurrencyNullable.Create(3);
  NFSe.PCVCofins := CurrencyNullable.Create(14);

  Saida := Calcular(NFSe, False);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpAplica);
  Assert.AreEqual(2026, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
  AssertMoeda(3, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado a calculadora');
  AssertMoeda(14, FCalculadorStub.UltimoIbsCbs.COFINS, 'Cofins enviado a calculadora');
  AssertMoeda(17, FCalculadorStub.UltimoIbsCbs.PIS + FCalculadorStub.UltimoIbsCbs.COFINS, 'Soma de PIS e Cofins');
  AssertMoeda(3, Saida.PISCOFINS.VPis.Value, 'PIS da saida');
  Assert.IsFalse(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
end;

procedure TTestCalcularTributosNFSeService.DeveBloquearRecalculoSomenteIbsCbsQuandoMarcoAdiadoComPisCofinsProprios;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal(EncodeDate(2027, 4, 1));
  NFSe := CriarNFSeComCompetencia(EncodeDate(2027, 1, 15));
  NFSe.PCVPis := CurrencyNullable.Create(3);

  Saida := Calcular(NFSe, False);

  Assert.IsTrue(Saida.Bloqueado);
  Assert.AreEqual(0, FCalculadorStub.ChamadasIbsCbs);
  Assert.IsFalse(Saida.Validacoes.IsValid);
end;

procedure TTestCalcularTributosNFSeService.DeveGravarPendenteECalcularComoAnteriorQuandoHaIndicio;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;

  Saida := Calcular(CriarNFSeSubstituta(EncodeDate(2027, 1, 10), EncodeDate(2026, 11, 20), sccNenhuma), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpIndicioArt408);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccPendente);
  Assert.AreEqual(1, FPisCofinsStub.Chamadas);
  Assert.AreEqual(2026, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
  AssertMoeda(3, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado a calculadora');
  AssertMoeda(14, FCalculadorStub.UltimoIbsCbs.COFINS, 'Cofins enviado a calculadora');
  Assert.IsFalse(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
  Assert.IsFalse(Saida.Bloqueado);
  Assert.IsTrue(Saida.Validacoes.IsValid);
end;

procedure TTestCalcularTributosNFSeService.DeveZerarPisCofinsQuandoNormal2027ComIndicio;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;

  Saida := Calcular(CriarNFSeSubstituta(EncodeDate(2027, 1, 10), EncodeDate(2026, 11, 20), sccNormal2027), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpIndicioArt408);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccNormal2027);
  Assert.AreEqual(0, FPisCofinsStub.Chamadas);
  Assert.AreEqual(2027, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
  AssertMoeda(0, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado a calculadora');
  AssertMoeda(0, FCalculadorStub.UltimoIbsCbs.COFINS, 'Cofins enviado a calculadora');
  Assert.IsTrue(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
  Assert.IsFalse(Saida.Bloqueado);
end;

procedure TTestCalcularTributosNFSeService.DeveManterEDeduzirPisCofinsQuandoAnteriorComIndicio;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;

  Saida := Calcular(CriarNFSeSubstituta(EncodeDate(2027, 1, 10), EncodeDate(2026, 11, 20), sccAnterior), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpIndicioArt408);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccAnterior);
  Assert.AreEqual(1, FPisCofinsStub.Chamadas);
  Assert.AreEqual(2026, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
  AssertMoeda(3, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado a calculadora');
  AssertMoeda(14, FCalculadorStub.UltimoIbsCbs.COFINS, 'Cofins enviado a calculadora');
  Assert.IsFalse(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
  AssertMoeda(3, Saida.PISCOFINS.VPis.Value, 'PIS da saida');
end;

procedure TTestCalcularTributosNFSeService.DeveManterPendenteQuandoJaPendenteComIndicio;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;

  Saida := Calcular(CriarNFSeSubstituta(EncodeDate(2027, 1, 10), EncodeDate(2026, 11, 20), sccPendente), True);

  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccPendente);
  Assert.AreEqual(2026, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
  AssertMoeda(3, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado a calculadora');
  Assert.IsFalse(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
end;

procedure TTestCalcularTributosNFSeService.DeveVoltarPendenteParaNuloQuandoIndicioDeixaDeExistir;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;

  Saida := Calcular(CriarNFSeSubstituta(EncodeDate(2026, 12, 1), EncodeDate(2026, 11, 20), sccPendente), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpAplica);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccNenhuma);
  Assert.AreEqual(1, FPisCofinsStub.Chamadas);
end;

procedure TTestCalcularTributosNFSeService.DeveVoltarPendenteParaNuloSemSubstituicao;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;
  NFSe := CriarNFSeComCompetencia(EncodeDate(2027, 2, 1));
  NFSe.PCCorteSit := sccPendente;

  Saida := Calcular(NFSe, True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpExtinto);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccNenhuma);
  Assert.IsTrue(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
end;

procedure TTestCalcularTributosNFSeService.DeveManterNormal2027SemIndicio;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;
  NFSe := CriarNFSeComCompetencia(EncodeDate(2027, 2, 1));
  NFSe.PCCorteSit := sccNormal2027;

  Saida := Calcular(NFSe, True);

  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccNormal2027);
  Assert.IsTrue(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
end;

procedure TTestCalcularTributosNFSeService.DeveManterAnteriorSemIndicio;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;
  NFSe := CriarNFSeComCompetencia(EncodeDate(2026, 12, 1));
  NFSe.PCCorteSit := sccAnterior;

  Saida := Calcular(NFSe, True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpAplica);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccAnterior);
  Assert.IsFalse(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
end;

procedure TTestCalcularTributosNFSeService.DeveIgnorarEstadoAnteriorSemIndicioParaCompetencia2027;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;
  NFSe := CriarNFSeComCompetencia(EncodeDate(2027, 2, 1));
  NFSe.PCCorteSit := sccAnterior;

  Saida := Calcular(NFSe, True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpExtinto);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccAnterior);
  Assert.IsTrue(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
  Assert.AreEqual(0, FPisCofinsStub.Chamadas);
  Assert.AreEqual(2027, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
end;

procedure TTestCalcularTributosNFSeService.NaoDeveGerarIndicioQuandoNotaSubstituidaNaoExisteNaBase;
var
  NFSe: NFSeEtd;
begin
  FDecisaoFake.ConfigurarSituacao(scpExtinto);
  NFSe := CriarNFSeComCompetencia(EncodeDate(2027, 1, 10));
  Substituir(NFSe, 'nfse-substituida');

  Calcular(NFSe, True);

  Assert.IsTrue(FNFSeRepo.GetNFSeCalled);
  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = 0);
end;

procedure TTestCalcularTributosNFSeService.NaoDeveGerarIndicioQuandoNotaSubstituidaSemCompetencia;
begin
  FDecisaoFake.ConfigurarSituacao(scpExtinto);

  Calcular(CriarNFSeSubstituta(EncodeDate(2027, 1, 10), 0, sccNenhuma), True);

  Assert.IsTrue(FNFSeRepo.GetNFSeCalled);
  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = 0);
end;

procedure TTestCalcularTributosNFSeService.NaoDeveGerarIndicioQuandoNotaSubstituidaAnteriorA2026;
begin
  FDecisaoFake.ConfigurarSituacao(scpExtinto);
  Calcular(CriarNFSeSubstituta(EncodeDate(2027, 1, 10), EncodeDate(2025, 12, 31), sccNenhuma), True);

  Assert.IsTrue(FNFSeRepo.GetNFSeCalled);
  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = 0);
end;

procedure TTestCalcularTributosNFSeService.DeveGerarIndicioQuandoNotaSubstituidaNoPrimeiroDiaDe2026;
begin
  FDecisaoFake.ConfigurarSituacao(scpExtinto);
  Calcular(CriarNFSeSubstituta(EncodeDate(2027, 1, 10), EncodeDate(2026, 1, 1), sccNenhuma), True);

  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = EncodeDate(2026, 1, 1));
end;

procedure TTestCalcularTributosNFSeService.NaoDeveGerarIndicioQuandoNotaSubstituidaNoMarcoOuDepois;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;

  Saida := Calcular(CriarNFSeSubstituta(EncodeDate(2027, 2, 10), EncodeDate(2027, 1, 2), sccNenhuma), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpExtinto);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccNenhuma);
  Assert.IsTrue(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
end;

procedure TTestCalcularTributosNFSeService.NaoDeveGerarIndicioQuandoNotaSubstituidaNoPrimeiroDiaDe2027;
begin
  FDecisaoFake.ConfigurarSituacao(scpExtinto);
  Calcular(CriarNFSeSubstituta(EncodeDate(2027, 1, 10), EncodeDate(2027, 1, 1), sccNenhuma), True);

  Assert.IsTrue(FNFSeRepo.GetNFSeCalled);
  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = 0);
end;

procedure TTestCalcularTributosNFSeService.DeveGerarIndicioQuandoNotaSubstituidaNoUltimoDiaDe2026;
begin
  FDecisaoFake.ConfigurarSituacao(scpExtinto);
  Calcular(CriarNFSeSubstituta(EncodeDate(2027, 1, 10), EncodeDate(2026, 12, 31), sccNenhuma), True);

  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = EncodeDate(2026, 12, 31));
end;

procedure TTestCalcularTributosNFSeService.DeveGerarIndicioSomenteParaSubstituidaDe2026ComMarcoPadrao;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;

  Saida := Calcular(CriarNFSeSubstituta(EncodeDate(2027, 1, 10), EncodeDate(2026, 12, 31), sccNenhuma), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpIndicioArt408);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccPendente);
  Assert.IsFalse(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
end;

procedure TTestCalcularTributosNFSeService.NaoDeveGerarIndicioQuandoSubstituidaDe2025ComMarcoPadrao;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;

  Saida := Calcular(CriarNFSeSubstituta(EncodeDate(2027, 1, 10), EncodeDate(2025, 6, 15), sccNenhuma), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpExtinto);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccNenhuma);
  Assert.IsTrue(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
end;

procedure TTestCalcularTributosNFSeService.NaoDeveGerarIndicioQuandoSubstituidaDe2027ComMarcoPadrao;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;

  Saida := Calcular(CriarNFSeSubstituta(EncodeDate(2027, 3, 10), EncodeDate(2027, 1, 15), sccNenhuma), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpExtinto);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccNenhuma);
  Assert.IsTrue(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
end;

procedure TTestCalcularTributosNFSeService.DeveGerarIndicioQuandoSubstituidaDe2026ComMarcoAdiado;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal(EncodeDate(2027, 4, 1));

  Saida := Calcular(CriarNFSeSubstituta(EncodeDate(2027, 5, 10), EncodeDate(2026, 11, 20), sccNenhuma), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpIndicioArt408);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccPendente);
end;

procedure TTestCalcularTributosNFSeService.NaoDeveGerarIndicioQuandoSubstituidaDe2025ComMarcoAdiado;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal(EncodeDate(2027, 4, 1));

  Saida := Calcular(CriarNFSeSubstituta(EncodeDate(2027, 5, 10), EncodeDate(2025, 6, 15), sccNenhuma), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpExtinto);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccNenhuma);
end;

procedure TTestCalcularTributosNFSeService.NaoDeveGerarIndicioQuandoSubstituidaDe2027AnteriorAoMarcoAdiado;
var
  Saida: CalculoTributosNFSeOutput;
begin
  // Nota substituida de 2027, mas anterior ao marco adiado: nao e fato gerador de 2026
  UsarDecisaoReal(EncodeDate(2027, 4, 1));

  Saida := Calcular(CriarNFSeSubstituta(EncodeDate(2027, 5, 10), EncodeDate(2027, 3, 15), sccNenhuma), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpExtinto);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccNenhuma);
  Assert.IsTrue(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
end;

procedure TTestCalcularTributosNFSeService.NaoDeveGerarIndicioQuandoSubstituidaNaoExisteNaBaseComMarcoPadrao;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;
  NFSe := CriarNFSeComCompetencia(EncodeDate(2027, 1, 10));
  Substituir(NFSe, 'nfse-substituida');

  Saida := Calcular(NFSe, True);

  Assert.IsTrue(FNFSeRepo.GetNFSeCalled);
  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpExtinto);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccNenhuma);
end;

procedure TTestCalcularTributosNFSeService.NaoDeveGerarIndicioQuandoSubstituidaSemCompetenciaComMarcoPadrao;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;

  Saida := Calcular(CriarNFSeSubstituta(EncodeDate(2027, 1, 10), 0, sccNenhuma), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpExtinto);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccNenhuma);
end;

procedure TTestCalcularTributosNFSeService.DeveBloquearSemLerNotaSubstituidaQuandoCompetenciaAusente;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  // Substituicao vinculada e competencia vazia: o bloqueio ocorre antes de ler a nota substituida
  FreeAndNil(FNFSeRepo);
  FNFSeRepo := TNFSeRepositoryQueNaoPodeLer.Create;
  FServico := CriarServico(FDecisaoFake);
  FDecisaoFake.ConfigurarSituacao(scpDataAusente, fmfNenhuma);

  NFSe := CriarNFSe;
  Substituir(NFSe, 'nfse-substituida');

  Saida := Calcular(NFSe, True);

  Assert.IsTrue(Saida.Bloqueado);
  Assert.IsFalse(Saida.Validacoes.IsValid);
  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpDataAusente);
  Assert.AreEqual(2, FDecisaoFake.Chamadas);
  Assert.IsTrue(FDecisaoFake.UltimaDataFatoGerador = 0);
  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = 0);
  Assert.AreEqual(0, FPisCofinsStub.Chamadas);
end;

procedure TTestCalcularTributosNFSeService.NaoDeveLerNotaSemSubstituicao;
begin
  Calcular(CriarNFSeComCompetencia(EncodeDate(2027, 1, 10)), True);

  Assert.IsFalse(FNFSeRepo.GetNFSeCalled);
  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = 0);
end;

procedure TTestCalcularTributosNFSeService.NaoDeveLerNotaQuandoSubstituicaoNaoTemId;
var
  NFSe: NFSeEtd;
begin
  NFSe := CriarNFSeComCompetencia(EncodeDate(2027, 1, 10));
  Substituir(NFSe, '');

  Calcular(NFSe, True);

  Assert.IsFalse(FNFSeRepo.GetNFSeCalled);
  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = 0);
end;

procedure TTestCalcularTributosNFSeService.DeveLerNotaSubstituidaPorIdEEmpresa;
var
  NFSe: NFSeEtd;
begin
  NFSe := CriarNFSeComCompetencia(EncodeDate(2027, 1, 10));
  NFSe.CodEmpresa := 7;
  Substituir(NFSe, 'nfse-original');
  ConfigurarNotaSubstituida(EncodeDate(2026, 11, 20));

  Calcular(NFSe, False);

  Assert.IsTrue(FNFSeRepo.GetNFSeCalled);
  Assert.AreEqual('nfse-original', FNFSeRepo.LastNFSeId);
  Assert.AreEqual(7, FNFSeRepo.LastEmpresaId);
  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = EncodeDate(2026, 11, 20));
end;

procedure TTestCalcularTributosNFSeService.DevePassarCompetenciaEOrigemParaADecisao;
var
  DataAntes, DataDepois: TDate;
begin
  DataAntes := Date;
  Calcular(CriarNFSeComCompetencia(EncodeDate(2026, 12, 31)), True);
  DataDepois := Date;

  Assert.AreEqual(2, FDecisaoFake.Chamadas);
  Assert.IsTrue((FDecisaoFake.PrimeiraDataFatoGerador = DataAntes) or
    (FDecisaoFake.PrimeiraDataFatoGerador = DataDepois));
  Assert.AreEqual(ORIGEM_RETENCAO_DATA_ATUAL, FDecisaoFake.PrimeiraOrigemData);
  Assert.IsTrue(FDecisaoFake.PrimeiraDataIndicio = 0);
  Assert.IsTrue(FDecisaoFake.UltimaDataFatoGerador = EncodeDate(2026, 12, 31));
  Assert.IsTrue(Pos('dCompet', FDecisaoFake.UltimaOrigemData) > 0, FDecisaoFake.UltimaOrigemData);
  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = 0);
end;
procedure TTestCalcularTributosNFSeService.DeveInformarDataAusenteParaADecisaoSemCompetencia;
begin
  FDecisaoFake.ConfigurarSituacao(scpDataAusente, fmfNenhuma);

  Calcular(CriarNFSe, True);

  Assert.AreEqual(2, FDecisaoFake.Chamadas);
  Assert.IsTrue(FDecisaoFake.UltimaDataFatoGerador = 0);
end;

procedure TTestCalcularTributosNFSeService.DeveRejeitarEntradaSemCalculoRtc;
begin
  FModelo := CriarModeloManual(CriarNFSe, 'A');

  Assert.WillRaise(
    procedure
    begin
      FServico.Executar(CalculoTributosNFSeInput.Create(FModelo, False, True));
    end,
    SysUtils.Exception);
  Assert.AreEqual(0, FDecisaoFake.Chamadas);
end;

procedure TTestCalcularTributosNFSeService.DeveUsarCompetenciaAtualNoRecalculoSomenteIbsCbsNosDoisSentidosDoCorteComSubstituicao;
begin
  UsarDecisaoReal;
  PrepararModeloSubstituto(EncodeDate(2026, 12, 31));

  Recalcular(False);

  Assert.IsTrue(FSaida.DecisaoCorte.Situacao = scpAplica);
  Assert.IsTrue(FModelo.NFSe.PCCorteSit = sccNenhuma);
  Assert.AreEqual(2026, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
  AssertMoeda(3, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado em 31/12/2026');

  AlterarCompetencia(EncodeDate(2027, 1, 1));
  ConfigurarNotaSubstituida(EncodeDate(2026, 11, 20));
  Recalcular(False);

  Assert.IsTrue(FSaida.DecisaoCorte.Situacao = scpIndicioArt408);
  Assert.IsTrue(FSaida.SituacaoConferenciaCorte = sccPendente);
  Assert.IsTrue(FModelo.NFSe.PCCorteSit = sccPendente);
  Assert.AreEqual(2026, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
  AssertMoeda(3, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado em 01/01/2027 com indicio');
  AssertMoeda(3, FModelo.NFSe.PCVPis.Value, 'PIS da nota preservado enquanto Pendente');
  AssertMoeda(14, FModelo.NFSe.PCVCofins.Value, 'Cofins da nota preservado enquanto Pendente');
  Assert.IsFalse(FSaida.PisCofinsPropriosZerados);
  Assert.IsFalse(FSaida.PisCofinsRetidosZerados);

  AlterarCompetencia(EncodeDate(2026, 12, 31));
  ConfigurarNotaSubstituida(EncodeDate(2026, 11, 20));
  Recalcular(False);

  Assert.IsTrue(FSaida.DecisaoCorte.Situacao = scpAplica);
  Assert.IsTrue(FModelo.NFSe.PCCorteSit = sccNenhuma);
  AssertMoeda(3, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado ao voltar para 31/12/2026');
  Assert.AreEqual(3, FCalculadorStub.ChamadasIbsCbs);
end;

procedure TTestCalcularTributosNFSeService.DeveUsarCompetenciaAtualNoCalculoCompletoNosDoisSentidosDoCorteComSubstituicao;
begin
  UsarDecisaoReal;
  PrepararModeloSubstituto(EncodeDate(2026, 12, 31));

  Recalcular(True);

  Assert.IsTrue(FSaida.DecisaoCorte.Situacao = scpAplica);
  Assert.IsTrue(FModelo.NFSe.PCCorteSit = sccNenhuma);

  AlterarCompetencia(EncodeDate(2027, 1, 1));
  ConfigurarNotaSubstituida(EncodeDate(2026, 11, 20));
  Recalcular(True);

  Assert.IsTrue(FSaida.DecisaoCorte.Situacao = scpIndicioArt408);
  Assert.IsTrue(FModelo.NFSe.PCCorteSit = sccPendente);
  Assert.AreEqual(2026, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
  AssertMoeda(3, FModelo.NFSe.PCVPis.Value, 'PIS da nota Pendente');
  AssertMoeda(14, FModelo.NFSe.PCVCofins.Value, 'Cofins da nota Pendente');

  AlterarCompetencia(EncodeDate(2026, 12, 31));
  ConfigurarNotaSubstituida(EncodeDate(2026, 11, 20));
  Recalcular(True);

  Assert.IsTrue(FSaida.DecisaoCorte.Situacao = scpAplica);
  Assert.IsTrue(FModelo.NFSe.PCCorteSit = sccNenhuma);
  Assert.AreEqual(2026, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
  Assert.AreEqual(3, FCalculadorStub.ChamadasIbsCbs);
end;

procedure TTestCalcularTributosNFSeService.DeveZerarPisCofinsNoRecalculoSomenteIbsCbsAoAvancarACompetenciaParaOMarco;
begin
  UsarDecisaoReal;
  PrepararModeloComPisCofinsProprios(EncodeDate(2026, 12, 31));

  Recalcular(False);

  Assert.IsTrue(FSaida.DecisaoCorte.Situacao = scpAplica);
  Assert.AreEqual(2026, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
  AssertMoeda(3, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado em 31/12/2026');
  AssertMoeda(3, FModelo.NFSe.PCVPis.Value, 'PIS da nota em 31/12/2026');

  AlterarCompetencia(EncodeDate(2027, 1, 1));
  Recalcular(False);

  Assert.IsTrue(FSaida.DecisaoCorte.Situacao = scpExtinto);
  Assert.IsTrue(FSaida.PisCofinsPropriosZerados);
  Assert.IsFalse(FSaida.PisCofinsRetidosZerados);
  Assert.AreEqual(2027, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
  AssertMoeda(0, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado em 01/01/2027');
  AssertMoeda(0, FCalculadorStub.UltimoIbsCbs.COFINS, 'Cofins enviado em 01/01/2027');
  Assert.IsTrue(FModelo.NFSe.PCVPis.IsNull);
  Assert.IsTrue(FModelo.NFSe.PCVCofins.IsNull);
  Assert.IsTrue(FModelo.NFSe.PCCorteSit = sccNenhuma);
  Assert.AreEqual(0, FPisCofinsStub.Chamadas);
end;

procedure TTestCalcularTributosNFSeService.DeveRestaurarPisCofinsNoCalculoCompletoAoVoltarACompetenciaParaAntesDoMarco;
begin
  UsarDecisaoReal;
  PrepararModeloComPisCofinsProprios(EncodeDate(2027, 1, 1));

  Recalcular(True);

  Assert.IsTrue(FSaida.DecisaoCorte.Situacao = scpExtinto);
  Assert.IsTrue(FModelo.NFSe.PCVPis.IsNull);
  Assert.IsTrue(FModelo.NFSe.PCVCofins.IsNull);
  Assert.AreEqual(0, FPisCofinsStub.Chamadas);

  AlterarCompetencia(EncodeDate(2026, 12, 31));
  Recalcular(True);

  Assert.IsTrue(FSaida.DecisaoCorte.Situacao = scpAplica);
  Assert.AreEqual(1, FPisCofinsStub.Chamadas);
  Assert.AreEqual(2026, Integer(FCalculadorStub.UltimoIbsCbs.AnoFatoGerador));
  AssertMoeda(3, FCalculadorStub.UltimoIbsCbs.PIS, 'PIS enviado ao voltar para 31/12/2026');
  AssertMoeda(14, FCalculadorStub.UltimoIbsCbs.COFINS, 'Cofins enviado ao voltar para 31/12/2026');
  AssertMoeda(3, FModelo.NFSe.PCVPis.Value, 'PIS da nota restaurado');
  AssertMoeda(14, FModelo.NFSe.PCVCofins.Value, 'Cofins da nota restaurado');
end;

procedure TTestCalcularTributosNFSeService.DeveBloquearRecalculoSomenteIbsCbsQuandoCompetenciaAtualFoiLimpa;
begin
  UsarDecisaoReal;
  PrepararModeloComPisCofinsProprios(EncodeDate(2026, 12, 31));

  Recalcular(False);

  FModelo.NFSe.DCompet := DateNullable.NullInstance();
  Recalcular(False);

  Assert.IsTrue(FSaida.Bloqueado);
  Assert.IsFalse(FSaida.Validacoes.IsValid);
  Assert.AreEqual(1, FCalculadorStub.ChamadasIbsCbs);
  AssertMoeda(3, FModelo.NFSe.PCVPis.Value, 'PIS da nota intacto');
end;

procedure TTestCalcularTributosNFSeService.DeveZerarAliquotasRetencaoPisCofinsQuandoExtinto;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal(0, False, scpExtinto);
  ConfigurarAliquotasRetencao(1.65, 7.6, 1.5, 1, 0.5);

  Saida := Calcular(CriarNFSeComCompetencia(EncodeDate(2027, 1, 10)), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpExtinto);
  Assert.AreEqual(1, FRetenStub.Chamadas);
  AssertMoeda(0, FRetenStub.UltimaEntrada.AliqPis, 'AliqPis');
  AssertMoeda(0, FRetenStub.UltimaEntrada.AliqCofins, 'AliqCofins');
  AssertMoeda(1.5, FRetenStub.UltimaEntrada.AliqIRRF, 'AliqIRRF');
  AssertMoeda(1, FRetenStub.UltimaEntrada.AliqCSLL, 'AliqCSLL');
  AssertMoeda(0.5, FRetenStub.UltimaEntrada.AliqCP, 'AliqCP');
  AssertMoeda(100, FRetenStub.UltimaEntrada.ValorLiquidoCobrado, 'Valor liquido');
  Assert.IsTrue(Saida.PisCofinsPropriosZerados);
  Assert.IsTrue(Saida.PisCofinsRetidosZerados);
end;

procedure TTestCalcularTributosNFSeService.DevePreservarAliquotasRetencaoQuandoAplica;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;
  ConfigurarAliquotasRetencao(1.65, 7.6, 1.5, 1, 0.5);

  Saida := Calcular(CriarNFSeComCompetencia(EncodeDate(2026, 12, 31)), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpAplica);
  Assert.AreEqual(1, FRetenStub.Chamadas);
  AssertMoeda(1.65, FRetenStub.UltimaEntrada.AliqPis, 'AliqPis');
  AssertMoeda(7.6, FRetenStub.UltimaEntrada.AliqCofins, 'AliqCofins');
  AssertMoeda(1.5, FRetenStub.UltimaEntrada.AliqIRRF, 'AliqIRRF');
  AssertMoeda(1, FRetenStub.UltimaEntrada.AliqCSLL, 'AliqCSLL');
  AssertMoeda(0.5, FRetenStub.UltimaEntrada.AliqCP, 'AliqCP');
  Assert.IsFalse(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
end;

procedure TTestCalcularTributosNFSeService.DevePreservarAliquotasRetencaoQuandoIndicioPendente;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;
  ConfigurarAliquotasRetencao(1.65, 7.6, 1.5, 1, 0.5);

  Saida := Calcular(
    CriarNFSeSubstituta(EncodeDate(2027, 1, 10), EncodeDate(2026, 11, 20), sccNenhuma), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpIndicioArt408);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccPendente);
  Assert.IsFalse(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
  Assert.AreEqual(1, FRetenStub.Chamadas);
  AssertMoeda(1.65, FRetenStub.UltimaEntrada.AliqPis, 'AliqPis');
  AssertMoeda(7.6, FRetenStub.UltimaEntrada.AliqCofins, 'AliqCofins');
  AssertMoeda(1.5, FRetenStub.UltimaEntrada.AliqIRRF, 'AliqIRRF');
  AssertMoeda(1, FRetenStub.UltimaEntrada.AliqCSLL, 'AliqCSLL');
  AssertMoeda(0.5, FRetenStub.UltimaEntrada.AliqCP, 'AliqCP');
end;

procedure TTestCalcularTributosNFSeService.DevePreservarAliquotasRetencaoQuandoIndicioAnterior;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;
  ConfigurarAliquotasRetencao(1.65, 7.6, 1.5, 1, 0.5);

  Saida := Calcular(
    CriarNFSeSubstituta(EncodeDate(2027, 1, 10), EncodeDate(2026, 11, 20), sccAnterior), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpIndicioArt408);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccAnterior);
  Assert.IsFalse(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
  Assert.AreEqual(1, FRetenStub.Chamadas);
  AssertMoeda(1.65, FRetenStub.UltimaEntrada.AliqPis, 'AliqPis');
  AssertMoeda(7.6, FRetenStub.UltimaEntrada.AliqCofins, 'AliqCofins');
  AssertMoeda(1.5, FRetenStub.UltimaEntrada.AliqIRRF, 'AliqIRRF');
  AssertMoeda(1, FRetenStub.UltimaEntrada.AliqCSLL, 'AliqCSLL');
  AssertMoeda(0.5, FRetenStub.UltimaEntrada.AliqCP, 'AliqCP');
end;

procedure TTestCalcularTributosNFSeService.DeveManterAliquotasRetencaoQuandoDecisaoDeRetencaoAplicaComIndicioNormal2027;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;
  ConfigurarAliquotasRetencao(1.65, 7.6, 1.5, 1, 0.5);

  Saida := Calcular(
    CriarNFSeSubstituta(EncodeDate(2027, 1, 10), EncodeDate(2026, 11, 20), sccNormal2027), True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpIndicioArt408);
  Assert.IsTrue(Saida.SituacaoConferenciaCorte = sccNormal2027);
  Assert.IsTrue(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
  Assert.AreEqual(1, FRetenStub.Chamadas);
  AssertMoeda(1.65, FRetenStub.UltimaEntrada.AliqPis, 'AliqPis');
  AssertMoeda(7.6, FRetenStub.UltimaEntrada.AliqCofins, 'AliqCofins');
  AssertMoeda(1.5, FRetenStub.UltimaEntrada.AliqIRRF, 'AliqIRRF');
  AssertMoeda(1, FRetenStub.UltimaEntrada.AliqCSLL, 'AliqCSLL');
  AssertMoeda(0.5, FRetenStub.UltimaEntrada.AliqCP, 'AliqCP');
end;
procedure TTestCalcularTributosNFSeService.NaoDeveCalcularRetencaoQuandoBloqueado;
var
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal;
  ConfigurarAliquotasRetencao(1.65, 7.6, 1.5, 1, 0.5);

  Saida := Calcular(CriarNFSe, True);

  Assert.IsTrue(Saida.Bloqueado);
  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpDataAusente);
  Assert.AreEqual(0, FRetenStub.Chamadas);
  Assert.AreEqual(0, FParametrosStub.Chamadas);
end;

procedure TTestCalcularTributosNFSeService.DeveZerarPisCofinsRetidosEManterCsllEIrrfComServicosReaisEm2027;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal(0, True, scpExtinto);
  ConfigurarAliquotasRetencao(1.65, 7.6, 1.5, 1, 0);
  FParametrosStub.RetsFedCliente := [trfIRRF, trfPIS, trfCOFINS, trfCSLL, trfCP];
  NFSe := CriarNFSeComCompetencia(EncodeDate(2027, 1, 10));
  NFSe.VServ := CurrencyNullable.Create(2000);

  Saida := Calcular(NFSe, True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpExtinto);
  Assert.IsTrue(Saida.PisCofinsPropriosZerados);
  Assert.IsTrue(Saida.PisCofinsRetidosZerados);
  AssertMoeda(0, Saida.RetenFederal.ValorPIS.Value, 'PIS retido');
  AssertMoeda(0, Saida.RetenFederal.ValorCOFINS.Value, 'Cofins retido');
  AssertMoeda(20, Saida.RetenFederal.ValorCSLL.Value, 'CSLL retida');
  AssertMoeda(30, Saida.RetenFederal.ValorIRRF.Value, 'IRRF retido');
  AssertMoeda(0, Saida.RetenFederal.ValorCP.Value, 'CP retido');
  Assert.IsTrue(Saida.PISCOFINS.TipoRetencao = trCsllRetidoPisCofinsNaoRetido);
  Assert.IsTrue(Saida.PISCOFINS.VPis.IsNull);
  Assert.IsTrue(Saida.PISCOFINS.VCofins.IsNull);
end;

procedure TTestCalcularTributosNFSeService.NaoDeveReterSocialQuandoCsllAteDezReaisComServicosReaisEm2027;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal(0, True, scpExtinto);
  ConfigurarAliquotasRetencao(1.65, 7.6, 0, 1, 0);
  FParametrosStub.RetsFedCliente := [trfIRRF, trfPIS, trfCOFINS, trfCSLL, trfCP];
  NFSe := CriarNFSeComCompetencia(EncodeDate(2027, 1, 10));
  NFSe.VServ := CurrencyNullable.Create(1000);

  Saida := Calcular(NFSe, True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpExtinto);
  AssertMoeda(0, Saida.RetenFederal.ValorPIS.Value, 'PIS retido');
  AssertMoeda(0, Saida.RetenFederal.ValorCOFINS.Value, 'Cofins retido');
  AssertMoeda(0, Saida.RetenFederal.ValorCSLL.Value, 'CSLL no limite de 10.00');
  AssertMoeda(0, Saida.RetenFederal.ValorIRRF.Value, 'IRRF retido');
  AssertMoeda(0, Saida.RetenFederal.ValorCP.Value, 'CP retido');
  Assert.IsTrue(Saida.PISCOFINS.TipoRetencao = trpiscofinscsllNaoRetido);
end;

procedure TTestCalcularTributosNFSeService.DeveManterTipo3EValoresSomadosEmDezembro2026ComServicosReais;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal(0, True);
  ConfigurarAliquotasRetencao(1.65, 7.6, 0, 1, 0);
  FParametrosStub.RetsFedCliente := [trfIRRF, trfPIS, trfCOFINS, trfCSLL, trfCP];
  NFSe := CriarNFSeComCompetencia(EncodeDate(2026, 12, 15));
  NFSe.VServ := CurrencyNullable.Create(1000);

  Saida := Calcular(NFSe, True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpAplica);
  AssertMoeda(16.5, Saida.RetenFederal.ValorPIS.Value, 'PIS retido');
  AssertMoeda(76, Saida.RetenFederal.ValorCOFINS.Value, 'Cofins retido');
  AssertMoeda(10, Saida.RetenFederal.ValorCSLL.Value, 'CSLL retida');
  Assert.IsTrue(Saida.PISCOFINS.TipoRetencao = trpiscofinscsllRetido);
end;

procedure TTestCalcularTributosNFSeService.DeveZerarRetencoesNoSimplesNacionalEm2027ComServicosReais;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal(0, True, scpExtinto);
  ConfigurarAliquotasRetencao(1.65, 7.6, 1.5, 1, 0.5);
  FParametrosStub.IsSimplesNacional := True;
  FParametrosStub.RetsFedCliente := [trfIRRF, trfPIS, trfCOFINS, trfCSLL, trfCP];
  NFSe := CriarNFSeComCompetencia(EncodeDate(2027, 1, 10));
  NFSe.VServ := CurrencyNullable.Create(2000);

  Saida := Calcular(NFSe, True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpExtinto);
  AssertMoeda(0, Saida.RetenFederal.ValorPIS.Value, 'PIS retido');
  AssertMoeda(0, Saida.RetenFederal.ValorCOFINS.Value, 'Cofins retido');
  AssertMoeda(0, Saida.RetenFederal.ValorCSLL.Value, 'CSLL retida');
  AssertMoeda(0, Saida.RetenFederal.ValorIRRF.Value, 'IRRF retido');
  AssertMoeda(0, Saida.RetenFederal.ValorCP.Value, 'CP retido');
  Assert.IsTrue(Saida.PISCOFINS.TipoRetencao = trpiscofinscsllNaoRetido);
  Assert.IsTrue(Saida.PisCofinsPropriosZerados);
  Assert.IsTrue(Saida.PisCofinsRetidosZerados);
  Assert.IsTrue(Saida.PISCOFINS.VPis.IsNull);
end;

procedure TTestCalcularTributosNFSeService.DeveZerarRetencaoEManterPisCofinsProprioQuandoRetencaoExtintaEPropioAplica;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal(0, True, scpExtinto);
  ConfigurarAliquotasRetencao(1.65, 7.6, 1.5, 2, 0.5);
  FParametrosStub.RetsFedCliente := [trfIRRF, trfPIS, trfCOFINS, trfCSLL, trfCP];
  NFSe := CriarNFSeComCompetencia(EncodeDate(2026, 12, 31));
  NFSe.VServ := CurrencyNullable.Create(2000);

  Saida := Calcular(NFSe, True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpAplica);
  Assert.IsFalse(Saida.PisCofinsPropriosZerados);
  Assert.IsTrue(Saida.PisCofinsRetidosZerados);
  AssertMoeda(3, Saida.PISCOFINS.VPis.Value, 'PIS proprio');
  AssertMoeda(14, Saida.PISCOFINS.VCofins.Value, 'Cofins propria');
  AssertMoeda(0, Saida.RetenFederal.ValorPIS.Value, 'PIS retido');
  AssertMoeda(0, Saida.RetenFederal.ValorCOFINS.Value, 'Cofins retida');
  AssertMoeda(40, Saida.RetenFederal.ValorCSLL.Value, 'CSLL retida');
  AssertMoeda(30, Saida.RetenFederal.ValorIRRF.Value, 'IRRF retido');
  AssertMoeda(0, Saida.RetenFederal.ValorCP.Value, 'CP retido');
  Assert.IsTrue(Saida.PISCOFINS.TipoRetencao = trCsllRetidoPisCofinsNaoRetido);
  AssertMoeda(1930, Saida.TotaisNFSe.ValorLiquido, 'Valor liquido');
  AssertMoeda(1930, Saida.TotaisNFSe.ValorTotalNF, 'Valor total da NF');
  AssertMoeda(70, Saida.TotaisNFSe.TotalRetencoes, 'Total de retencoes');
end;

procedure TTestCalcularTributosNFSeService.DeveManterRetencaoEzerarPisCofinsProprioQuandoRetencaoAplicaEPropioExtinto;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  UsarDecisaoReal(0, True, scpAplica);
  ConfigurarAliquotasRetencao(1.65, 7.6, 1.5, 1, 0.5);
  FParametrosStub.RetsFedCliente := [trfIRRF, trfPIS, trfCOFINS, trfCSLL, trfCP];
  NFSe := CriarNFSeComCompetencia(EncodeDate(2027, 1, 31));
  NFSe.VServ := CurrencyNullable.Create(2000);

  Saida := Calcular(NFSe, True);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpExtinto);
  Assert.IsTrue(Saida.PisCofinsPropriosZerados);
  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
  Assert.AreEqual(0, FPisCofinsStub.Chamadas);
  Assert.IsTrue(Saida.PISCOFINS.VPis.IsNull);
  Assert.IsTrue(Saida.PISCOFINS.VCofins.IsNull);
  AssertMoeda(33, Saida.RetenFederal.ValorPIS.Value, 'PIS retido');
  AssertMoeda(152, Saida.RetenFederal.ValorCOFINS.Value, 'Cofins retida');
  AssertMoeda(20, Saida.RetenFederal.ValorCSLL.Value, 'CSLL retida');
  AssertMoeda(30, Saida.RetenFederal.ValorIRRF.Value, 'IRRF retido');
  AssertMoeda(0, Saida.RetenFederal.ValorCP.Value, 'CP retido');
  Assert.IsTrue(Saida.PISCOFINS.TipoRetencao = trpiscofinscsllRetido);
  AssertMoeda(1765, Saida.TotaisNFSe.ValorLiquido, 'Valor liquido');
  AssertMoeda(1765, Saida.TotaisNFSe.ValorTotalNF, 'Valor total da NF');
  AssertMoeda(235, Saida.TotaisNFSe.TotalRetencoes, 'Total de retencoes');
end;

procedure TTestCalcularTributosNFSeService.DeveManterCsllAcimaDeDezNoRecalculoSomenteIbsCbsComTipo8;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  ConfigurarDecisoes(scpExtinto, scpAplica);
  FServico := CriarServico(FDecisaoFake, True);
  NFSe := CriarNFSeComCompetencia(EncodeDate(2026, 12, 31));
  ConfigurarRetencoes(NFSe, 5, 15, 25, 15, 12);
  NFSe.TpRetPisCofins := trpiscofinscsllRetido;

  Saida := Calcular(NFSe, False);

  Assert.IsFalse(Saida.PisCofinsPropriosZerados);
  Assert.IsTrue(Saida.PisCofinsRetidosZerados);
  Assert.IsTrue(Saida.RetenFederal.ValorPIS.IsNull);
  Assert.IsTrue(Saida.RetenFederal.ValorCOFINS.IsNull);
  AssertMoeda(25, Saida.RetenFederal.ValorCSLL.Value, 'CSLL preservada');
  AssertMoeda(15, Saida.RetenFederal.ValorIRRF.Value, 'IRRF preservado');
  AssertMoeda(12, Saida.RetenFederal.ValorCP.Value, 'CP preservado');
  Assert.IsTrue(Saida.PISCOFINS.TipoRetencao = trCsllRetidoPisCofinsNaoRetido);
  AssertMoeda(48, Saida.TotaisNFSe.ValorLiquido, 'Valor liquido');
  AssertMoeda(48, Saida.TotaisNFSe.ValorTotalNF, 'Valor total da NF');
  AssertMoeda(52, Saida.TotaisNFSe.TotalRetencoes, 'Total de retencoes');
end;

procedure TTestCalcularTributosNFSeService.DeveZerarCsllAteDezNoRecalculoSomenteIbsCbsComTipo0;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  ConfigurarDecisoes(scpExtinto, scpAplica);
  FServico := CriarServico(FDecisaoFake, True);
  NFSe := CriarNFSeComCompetencia(EncodeDate(2026, 12, 31));
  ConfigurarRetencoes(NFSe, 5, 15, 2, 0, 0);
  NFSe.TpRetPisCofins := trpiscofinscsllRetido;

  Saida := Calcular(NFSe, False);

  Assert.IsTrue(Saida.PisCofinsRetidosZerados);
  Assert.IsTrue(Saida.RetenFederal.ValorPIS.IsNull);
  Assert.IsTrue(Saida.RetenFederal.ValorCOFINS.IsNull);
  Assert.IsTrue(Saida.RetenFederal.ValorCSLL.IsNull);
  Assert.IsTrue(Saida.PISCOFINS.TipoRetencao = trpiscofinscsllNaoRetido);
  AssertMoeda(100, Saida.TotaisNFSe.ValorLiquido, 'Valor liquido');
  AssertMoeda(100, Saida.TotaisNFSe.ValorTotalNF, 'Valor total da NF');
  AssertMoeda(0, Saida.TotaisNFSe.TotalRetencoes, 'Total de retencoes');
end;

procedure TTestCalcularTributosNFSeService.DeveZerarCsllNoLimiteExatoDeDezNoRecalculoSomenteIbsCbs;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  ConfigurarDecisoes(scpExtinto, scpAplica);
  FServico := CriarServico(FDecisaoFake, True);
  NFSe := CriarNFSeComCompetencia(EncodeDate(2026, 12, 31));
  ConfigurarRetencoes(NFSe, 0, 0, 10, 0, 0);
  NFSe.TpRetPisCofins := trCsllRetidoPisCofinsNaoRetido;

  Saida := Calcular(NFSe, False);

  Assert.IsTrue(Saida.RetenFederal.ValorCSLL.IsNull);
  Assert.IsTrue(Saida.PISCOFINS.TipoRetencao = trpiscofinscsllNaoRetido);
  AssertMoeda(100, Saida.TotaisNFSe.ValorLiquido, 'Valor liquido');
  AssertMoeda(100, Saida.TotaisNFSe.ValorTotalNF, 'Valor total da NF');
  AssertMoeda(0, Saida.TotaisNFSe.TotalRetencoes, 'Total de retencoes');
end;

procedure TTestCalcularTributosNFSeService.DeveManterCsllAcimaDoLimitePorUmCentavoNoRecalculoSomenteIbsCbs;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  ConfigurarDecisoes(scpExtinto, scpAplica);
  FServico := CriarServico(FDecisaoFake, True);
  NFSe := CriarNFSeComCompetencia(EncodeDate(2026, 12, 31));
  ConfigurarRetencoes(NFSe, 0, 0, 10.01, 0, 0);
  NFSe.TpRetPisCofins := trCsllRetidoPisCofinsNaoRetido;

  Saida := Calcular(NFSe, False);

  AssertMoeda(10.01, Saida.RetenFederal.ValorCSLL.Value, 'CSLL preservada');
  Assert.IsTrue(Saida.PISCOFINS.TipoRetencao = trCsllRetidoPisCofinsNaoRetido);
  AssertMoeda(89.99, Saida.TotaisNFSe.ValorLiquido, 'Valor liquido');
  AssertMoeda(89.99, Saida.TotaisNFSe.ValorTotalNF, 'Valor total da NF');
  AssertMoeda(10.01, Saida.TotaisNFSe.TotalRetencoes, 'Total de retencoes');
end;

procedure TTestCalcularTributosNFSeService.DevePreservarIrrfECpNoRecalculoSomenteIbsCbsComCsllDispensadaPeloPiso;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  ConfigurarDecisoes(scpExtinto, scpAplica);
  FServico := CriarServico(FDecisaoFake, True);
  NFSe := CriarNFSeComCompetencia(EncodeDate(2026, 12, 31));
  ConfigurarRetencoes(NFSe, 5, 15, 2, 15, 12);
  NFSe.TpRetPisCofins := trpiscofinscsllRetido;

  Saida := Calcular(NFSe, False);

  Assert.IsTrue(Saida.RetenFederal.ValorCSLL.IsNull);
  AssertMoeda(15, Saida.RetenFederal.ValorIRRF.Value, 'IRRF preservado');
  AssertMoeda(12, Saida.RetenFederal.ValorCP.Value, 'CP preservado');
  Assert.IsTrue(Saida.PISCOFINS.TipoRetencao = trpiscofinscsllNaoRetido);
  AssertMoeda(73, Saida.TotaisNFSe.ValorLiquido, 'Valor liquido');
  AssertMoeda(73, Saida.TotaisNFSe.ValorTotalNF, 'Valor total da NF');
  AssertMoeda(27, Saida.TotaisNFSe.TotalRetencoes, 'Total de retencoes');
end;

procedure TTestCalcularTributosNFSeService.NaoDeveZerarRetencaoNoRecalculoSomenteIbsCbsQuandoMarcoIndisponivel;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  ConfigurarDecisoes(scpMarcoIndisponivel, scpAplica);
  FServico := CriarServico(FDecisaoFake, True);
  NFSe := CriarNFSeComCompetencia(EncodeDate(2026, 12, 31));
  ConfigurarRetencoes(NFSe, 5, 15, 25, 15, 12);
  NFSe.TpRetPisCofins := trpiscofinscsllRetido;

  Saida := Calcular(NFSe, False);

  Assert.IsFalse(Saida.PisCofinsRetidosZerados);
  AssertMoeda(5, Saida.RetenFederal.ValorPIS.Value, 'PIS mantido');
  AssertMoeda(15, Saida.RetenFederal.ValorCOFINS.Value, 'Cofins mantida');
  AssertMoeda(25, Saida.RetenFederal.ValorCSLL.Value, 'CSLL mantida');
  AssertMoeda(15, Saida.RetenFederal.ValorIRRF.Value, 'IRRF mantido');
  AssertMoeda(12, Saida.RetenFederal.ValorCP.Value, 'CP mantido');
  Assert.IsTrue(Saida.PISCOFINS.TipoRetencao = trpiscofinscsllRetido);
  AssertMoeda(28, Saida.TotaisNFSe.ValorLiquido, 'Valor liquido');
  AssertMoeda(28, Saida.TotaisNFSe.ValorTotalNF, 'Valor total da NF');
  AssertMoeda(72, Saida.TotaisNFSe.TotalRetencoes, 'Total de retencoes');
end;

procedure TTestCalcularTributosNFSeService.DeveZerarPisCofinsProprioERetidoNoRecalculoSomenteIbsCbsEm2027;
var
  NFSe: NFSeEtd;
  Saida: CalculoTributosNFSeOutput;
begin
  ConfigurarDecisoes(scpExtinto, scpExtinto);
  FServico := CriarServico(FDecisaoFake, True);
  NFSe := CriarNFSeComCompetencia(EncodeDate(2027, 1, 31));
  NFSe.PCVPis := CurrencyNullable.Create(3);
  NFSe.PCVCofins := CurrencyNullable.Create(14);
  ConfigurarRetencoes(NFSe, 5, 15, 25, 0, 0);
  NFSe.TpRetPisCofins := trpiscofinscsllRetido;

  Saida := Calcular(NFSe, False);

  Assert.IsTrue(Saida.DecisaoCorte.Situacao = scpExtinto);
  Assert.IsTrue(Saida.PisCofinsPropriosZerados);
  Assert.IsTrue(Saida.PisCofinsRetidosZerados);
  Assert.IsTrue(Saida.PISCOFINS.VPis.IsNull);
  Assert.IsTrue(Saida.PISCOFINS.VCofins.IsNull);
  Assert.IsTrue(Saida.RetenFederal.ValorPIS.IsNull);
  Assert.IsTrue(Saida.RetenFederal.ValorCOFINS.IsNull);
  AssertMoeda(25, Saida.RetenFederal.ValorCSLL.Value, 'CSLL preservada');
  Assert.IsTrue(Saida.PISCOFINS.TipoRetencao = trCsllRetidoPisCofinsNaoRetido);
  AssertMoeda(75, Saida.TotaisNFSe.ValorLiquido, 'Valor liquido');
  AssertMoeda(75, Saida.TotaisNFSe.ValorTotalNF, 'Valor total da NF');
  AssertMoeda(25, Saida.TotaisNFSe.TotalRetencoes, 'Total de retencoes');
end;


initialization
  TDUnitX.RegisterTestFixture(TTestCalcularTributosNFSeService);

end.
