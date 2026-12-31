unit Test_ResolverTributosRtcItemUseCase;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  FmtBcd,
  BcdNullableUnit,
  DateAndTimeNullableUnit,
  CurrencyNullableUnit,
  StringNullableUnit,
  IntegerNullableUnit,
  BooleanNullableUnit,
  AliquotasSimplesTypesUnit,
  AliquotasEfetivasSimplesEtdUnit,
  CalcularBaseCalculoModelUnit,
  CompraGovernamentalInputUnit,
  DFeTypesUnit,
  ItemCalculoInputUnit,
  CalcularTributoInputUnit,
  ROCDomainUnit,
  ROCItemDomainUnit,
  TributosModelUnit,
  IBSCBSModelUnit,
  GrupoIBSCBSModelUnit,
  IBSUFModelUnit,
  IBSMunModelUnit,
  CBSModelUnit,
  DiferimentoModelUnit,
  DevolucaoTributosModelUnit,
  ReducaoAliquotaModelUnit,
  TributacaoRegularModelUnit,
  TributacaoCompraGovernamentalModelUnit,
  TransferenciaCreditoModelUnit,
  AjusteCompetenciaModelUnit,
  EstornoCreditoModelUnit,
  CreditoPresumidoOperacaoModelUnit,
  CreditoPresumidoIBSZFMModelUnit,
  ImpostoSeletivoModelUnit,
  ValoresTotaisDomainUnit,
  OperacaoConsumoModelUnit,
  ValidacaoOutputUnit,
  DoubleNullableUnit,
  ResultadoCbsIbsUnit,
  MonofasiaModelUnit,
  MonofasiaPadraoModelUnit,
  MonofasiaRetencaoModelUnit,
  MonofasiaRetidoAnteriormenteModelUnit,
  MonofasiaDiferimentoModelUnit,
  SituacaoTributariaEtdUnit,
  TipoTributoEnumUnit,
  TributoDFeImpostoSeletivoEtdUnit,
  TributoDFeTribSNIbsCbsEtdUnit,
  StubSituacaoTributariaRepositoryUnit,
  TributoDFeContextEtdUnit,
  TributoDFeOrigemEnumUnit,
  TributoDFeIbsCbsEtdUnit,
  TributoDFeGrupoIbsCbsEtdUnit,
  TipoRegraTributoDFeEnumUnit,
  CalcularBCIbsCbsUseCaseUnit,
  CalculaTributoUseCaseUnit,
  StatusRegistroEnumUnit,
  ResolverRegimeSimplesUseCaseUnit,
  MarcoFiscalTypesUnit,
  ResolucaoAliquotasNaoAssistidoDomainUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit,
  RegraFiscalIbsCbsEtdUnit,
  OperacaoFiscalIbsCbsEtdUnit,
  OperacaoFiscalCondicaoEtdUnit,
  ResolverRegimeDocumentoUseCaseUnit,
  ResolverRegraFiscalIbsCbsUseCaseUnit,
  ResolverRegraFiscalIbsCbsServiceUnit,
  ObterRegraFiscalIbsCbsPorIdUseCaseUnit,
  ObterLinhaAliquotasSimplesUseCaseUnit,
  AtividadeSimplesServiceUnit,
  AtividadeSimplesDomainUnit,
  SimplesNacionalNaoAssistidoServiceUnit,
  OperacaoSimplesNaoAssistidaInputUnit,
  ObservabilidadeSimplesDomainUnit,
  ObjetoSimplesDomainUnit,
  TotalSimplesDomainUnit,
  TributosSimplesDomainUnit,
  EstadoItemSimplesEnumUnit,
  MotivoEstadoSimplesDomainUnit,
  OperacaoSimplesDomainUnit,
  CodigoRegimeApuracaoSimplesEnumUnit,
  MotivoNaoCalculoSimplesEnumUnit,
  TipoEnteGovernamentalEnumUnit,
  ErroDetalheUnit,
  CodigoValidacaoSimplesUnit,
  ResolverTributosRtcItemInputUnit,
  ResolverTributosRtcItemResultUnit,
  ResolverTributosRtcItemUseCaseUnit,
  AliquotasNominaisServiceUnit,
  FakeAliquotasNominaisServiceUnit,
  SituacaoSimplesDocumentoTypesUnit,
  StubRegimesSimplesRepositoryUnit,
  StubEmpresasRepositoryUnit,
  StubAliquotasEfetivasSimplesRepositoryUnit,
  StubOperacoesFiscaisIbsCbsRepositoryUnit,
  StubRegrasFiscaisIbsCbsRepositoryUnit,
  FakeMarcoFiscalVigenciaResolverUnit;

type
  TCalcularBCStub = class(TInterfacedObject, ICalcularBCIbsCbsUseCase)
  public
    Valor: Currency;
    Chamadas: Integer;
    function Executar(const Input: BaseCalculoIbsCbsModel): Currency;
  end;

  TCalculaTributoStub = class(ICalculaTributoUseCase)
  public
    Resultado: ROCDomain;
    UltimoInput: CalcularTributoInput;
    Chamadas: Integer;
    function Executar(const Input: CalcularTributoInput): ROCDomain; override;
  end;

  TAtividadeSimplesStub = class(TInterfacedObject, IAtividadeSimplesService)
  public
    CodigoExistente: string;
    Admissivel: BooleanNullable;
    Compativel: BooleanNullable;
    Chamadas: Integer;
    function Listar(AData: TDateTime; const ATpDoc: IntegerNullable;
      const ACClassTrib: StringNullable): AtividadeSimplesDomainArray;
    function BuscarPorCodigo(const ACodigo: string; AData: TDateTime;
      const ATpDoc: IntegerNullable; const ACClassTrib: StringNullable;
      out AAtividade: AtividadeSimplesDomain): Boolean;
  end;

  TSimplesNacionalStub = class(TInterfacedObject,
    ISimplesNacionalNaoAssistidoService)
  public
    Resultado: ObservabilidadeSimplesDomain;
    UltimaOperacao: OperacaoSimplesNaoAssistidaInput;
    Chamadas: Integer;
    function ProcessarOperacao(
      const AEntrada: OperacaoSimplesNaoAssistidaInput): ObservabilidadeSimplesDomain;
  end;

  [TestFixture]
  TTestResolverTributosRtcItemUseCase = class
  private
    FRegimesRepo: TRegimesSimplesRepositoryStub;
    FEmpresasRepo: TEmpresasRepositoryStub;
    FAliquotasRepo: TAliquotasEfetivasSimplesRepositoryStub;
    FOperacoesRepo: TOperacoesFiscaisIbsCbsRepositoryStub;
    FRegrasRepo: TRegrasFiscaisIbsCbsRepositoryStub;
    FCstRepo: TSituacaoTributariaRepositoryStub;
    FMarco: TFakeMarcoFiscalVigenciaResolver;
    FBC: TCalcularBCStub;
    FCalcula: TCalculaTributoStub;
    FAtividade: TAtividadeSimplesStub;
    FSN: TSimplesNacionalStub;
    FAliquotasNominais: TFakeAliquotasNominaisService;
    FUseCase: ResolverTributosRtcItemUseCase;
    procedure SemearRegime(ARegime: RegimeApuracaoSimples;
      ATp: TipoRegimeIbsCbsSimples);
    procedure SemearAliquotas;
    function Documento(ACrt: Integer; ATp: TipoRegimeIbsCbsSimples;
      AData: TDate; AEmHomologacao: Boolean = False;
      ATipoEmissao: TipoEmissaoRtc = terNormal;
      ATipoOrgaoPublico: TipoEnteGovEnum = tgvNenhum;
      AEmissaoPropria: Boolean = True;
      AEntrada: Boolean = False;
      AModelo: Integer = 55): ResolverTributosRtcDocumentoInput;
    function Item(ATipoRegra: TipoRegraTributoDFeEnum = tctAutomatica;
      const ACAtivSN: string = '01'): ResolverTributosRtcItemDadosInput;
    function Executar(ACrt: Integer; ATp: TipoRegimeIbsCbsSimples;
      AData: TDate; ATipoRegra: TipoRegraTributoDFeEnum = tctAutomatica;
      const ACAtivSN: string = '01'; AEmHomologacao: Boolean = False;
      ATipoEmissao: TipoEmissaoRtc = terNormal): ResolverTributosRtcItemResult;
    function CriarRoc(ACst: Integer; AVibs, AVcbs: Currency): ROCDomain;
    function CriarTributosSimples: TributosSimplesDomain;
    function CriarSucesso: ObservabilidadeSimplesDomain;
    function CriarRocDoIbsCbs(AIbsCbs: IBSCBSModel): ROCDomain;
    function CriarRocSemGrupos(ACst: Integer): ROCDomain;
    function CriarRocMono(ACst: Integer): ROCDomain;
    function SituacaoCst(const ACst: string; AGIbsCbs,
      AMono: Boolean): SituacaoTributariaEtd;
    function DocumentoTerceiro(ACrt: Integer; ATp: TipoRegimeIbsCbsSimples;
      AData: TDate): ResolverTributosRtcDocumentoInput;
    function DocumentoNfce(ACrt: Integer; AData: TDate;
      ATipoEmissao: TipoEmissaoRtc = terNormal): ResolverTributosRtcDocumentoInput;
    function Contexto(ATipoRegra: TipoRegraTributoDFeEnum): TributoDFeContextEtd;
    function ContextoNenhumaComCbs(APCbs: Double): TributoDFeContextEtd;
    function ItemComRegistro(ATipoRegra: TipoRegraTributoDFeEnum;
      APreservado: TributoDFeContextEtd): ResolverTributosRtcItemDadosInput;
    function ItemManual(const ACAtivSN: string): ResolverTributosRtcItemDadosInput;
    function ItemSemTipoRegra(AEmInclusao: Boolean;
      APreservado: TributoDFeContextEtd = nil): ResolverTributosRtcItemDadosInput;
    procedure ConferirItemSemTipoRegra(const ADocumento: ResolverTributosRtcDocumentoInput;
      const AOperacaoInternaId: string; AEmInclusao: Boolean;
      ASituacao: SituacaoSimplesDocumento; ACalcula: Boolean);
    function ExecutarItem(const ADocumento: ResolverTributosRtcDocumentoInput;
      const AOperacaoInternaId: string;
      const AItem: ResolverTributosRtcItemDadosInput): ResolverTributosRtcItemResult;
    procedure ConferirImpedimentoSublimite(ACrt: Integer; ATp: TipoRegimeIbsCbsSimples;
      ARegime: RegimeApuracaoSimples; ASituacao: SituacaoSimplesDocumento;
      AImpedimento, AIbsAusenteZerado: Boolean);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveCalcularItemNoSimplesECriarContexto;
    [Test]
    procedure DeveEnviarTp2AoCrt3PendenteCrt2;
    [Test]
    procedure DeveInformarImpedimentoSublimiteEmSnSublimite;
    [Test]
    procedure DeveInformarImpedimentoSublimiteEmCrt2SemLinhaDeRegime;
    [Test]
    procedure DeveInformarImpedimentoSublimiteEmPendenteCrt2;
    [Test]
    procedure NaoDeveInformarImpedimentoSublimiteEmSnPleno;
    [Test]
    procedure NaoDeveInformarImpedimentoSublimiteEmPendenteCrt1;
    [Test]
    procedure DeveRetornarValidacaoQuandoNaoHaAliquotasDoPeriodo;
    [Test]
    procedure DeveRetornarValidacoesQuandoMotorSimplesRejeitar;
    [Test]
    procedure DevePararNoMotorRegularQuandoHouverValidacoes;
    [Test]
    procedure DeveValidarCAtivSNAusente;
    [Test]
    procedure DeveRetornarSemRtcParaComplemento;
    [Test]
    procedure DeveCalcularAjusteProprioCrt3Em2026;
    [Test]
    procedure DeveRetornarSemRtcEmAjusteCrt1ECrt2AntesDe2027;
    [Test]
    procedure DeveRetornarValidacoesEmAjusteSemRegraAplicavel;
    [Test]
    procedure DeveCalcularAjusteComCstSemExigenciaDeGIbsCbs;
    [Test]
    procedure DeveValidarAjusteSemGIbsCbsExigidoPeloCst;
    [Test]
    procedure DeveRetornarSemRtcEmAjusteComRegraNenhumaSemRegistro;
    [Test]
    procedure DeveRetornarSemRtcAntesDe2027;
    [Test]
    procedure DeveRetornarSemRtcAntesDe2027EmHomologacao;
    [Test]
    procedure DeveUsarDataDoDocumentoComoReferenciaEmHomologacao;
    [Test]
    procedure DevePreservarContextoNaRegraNenhuma;
    [Test]
    procedure DeveBloquearNenhumaComCbsRegularNaPropria;
    [Test]
    procedure NaoDeveValidarNenhumaEmDevolucao;
    [Test]
    procedure NaoDeveValidarNenhumaDeTerceiro;
    [Test]
    procedure NfceNaoDeveValidarNenhuma;
    [Test]
    procedure NaoDeveValidarNenhumaSemRegistroNaPropria;
    [Test]
    procedure NfceDeveBuscarCAtivSNPelaOperacaoEmManual;
    [Test]
    procedure DeveIgnorarMotorSimplesParaCst620;
    [Test]
    procedure DevePassarCst620EmCrt2SemGTribSN;
    [Test]
    procedure DeveCalcularSemRegimeDepoisDoMarcoComLinhaDoPeriodo;
    [Test]
    procedure DeveUsarApuracaoDaDataRealNaViradaDeVigencia;
    [Test]
    procedure DeveGerarGruposComLinhaDeRegimeAntesDoMarcoDaReforma;
    [Test]
    procedure DeveRetornarSemRtcSemLinhaDeRegimeAntesDoMarcoDaReforma;
    [Test]
    procedure DeveTrocarApuracaoNaViradaDeVigenciaPosteriorAoMarco;
    [Test]
    procedure DeveValidarVsn022NoModelo65;
    [Test]
    procedure DeveEnviarEnteGovernamentalDoClienteAoMotorSimples;
    [Test]
    procedure NaoDeveEnviarEnteGovernamentalNaNfce;
    [Test]
    procedure DeveDescartarContextoPreservadoEmS0;
    [Test]
    procedure DeveDescartarContextoPreservadoEmS8;
    [Test]
    procedure DeveValidarInconsistenciaDeEntradaDoMotorSimples;
    [Test]
    procedure DeveValidarItemNaoImplementadoDoMotorSimples;
    [Test]
    procedure DeveValidarItemNaoCalculadoDoMotorSimples;
    [Test]
    procedure DeveInformarOperacaoEVigenciaNaAtividadeAusente;
    [Test]
    procedure NfceDeveInformarOperacaoEVigenciaNaAtividadeAusenteDaRegraManual;
    [Test]
    procedure DeveCalcularRtcRegularFacultativoDeTerceiroSemRegimeDaEmpresa;
    [Test]
    procedure DeveRetornarSemRtcParaCrt4DeTerceiro;
    [Test]
    procedure DeveCalcularEntradaPropriaComRegimeDaEmpresa;
    [Test]
    procedure DevePreservarNenhumaDeTerceiroEmComplemento;
    [Test]
    procedure DevePreservarNenhumaDeTerceiroAntesDoMarco;
    [Test]
    procedure DevePreservarNenhumaDeTerceiroComCrt4;
    [Test]
    procedure DevePreservarNenhumaDeTerceiroSemOperacaoInterna;
    [Test]
    procedure DevePreservarNenhumaDeTerceiroComContextoSoIS;
    [Test]
    procedure DevePreservarNenhumaCopiadaEmDevolucaoAntesDoMarco;
    [Test]
    procedure DevePreservarNenhumaCopiadaEmDevolucaoComCrt4;
    [Test]
    procedure DeveRetornarSemRtcItemSemRegistroEmDevolucao;
    [Test]
    procedure NaoDeveValidarLinhaEmDevolucao;
    [Test]
    procedure DeveRetornarValidacaoQuandoMotorFalhaEmItemNovoDeDevolucao;
    [Test]
    procedure DeveRetornarRegraNaoEncontradaParaTerceiroSemOperacao;
    [Test]
    procedure NaoDeveExecutarMotorSimplesParaTerceiro;
    [Test]
    procedure NaoDeveValidarAtividadeDeTerceiro;
    [Test]
    procedure DeveRetornarSemRtcTerceiroSemRegistroForaDoModelo55;
    [Test]
    procedure NaoDeveBuscarAtividadeDeTerceiroForaDoModelo55;
    [Test]
    procedure DeveDescartarGIbsCbsEmTerceiroSnPleno;
    [Test]
    procedure DeveZerarCbsEmTerceiroSnSublimite;
    [Test]
    procedure DeveManterTribSNECAtivSNPreservadosDeTerceiro;
    [Test]
    procedure DeveRetornarSemRtcParaTerceiroCrt1Em2026;
    [Test]
    procedure ItemSemTipoDeTerceiroDeveCalcularSoNaInclusaoComOperacao;
    [Test]
    procedure ItemSemTipoDeTerceiroSemCrtNaoDeveBloquearSemOperacao;
    [Test]
    procedure ItemSemTipoDeTerceiroNaoDeveCalcularQuandoTributoNaoExiste;
    [Test]
    procedure ItemSemTipoDeEmissaoPropriaDeveSeguirAExistenciaDoTributo;
    [Test]
    procedure ItemSemTipoEmDevolucaoPropriaDeveCalcularSoNaInclusao;
    [Test]
    procedure ItemSemTipoDeTerceiroDevePreservarContextoSoIS;
    [Test]
    procedure DeveBloquearPropriaQuandoFaltarGrupoDaLinha;
    [Test]
    procedure DeveBloquearCstNaoEncontrado;
    [Test]
    procedure DevePassarLinhaCompleta;
    [Test]
    procedure NaoDeveBuscarCAtivSNPelaOperacaoEmManual;
    [Test]
    procedure DeveExigirCAtivSNDoItemEmManual;
    [Test]
    procedure DeveCalcularManualComCAtivSNDoItemSemBuscarOperacao;
    [Test]
    procedure NfceNaoDeveConsultarRepositorioDeCst;
    [Test]
    procedure DeveCalcularNfceComplementarProprioCrt3Em2026;
    [Test]
    procedure DeveRetornarSemRtcEmNfceComplementarCrt1ECrt2AntesDe2027;
    [Test]
    procedure DeveRetornarValidacoesEmNfceComplementarSemRegraAplicavel;
    [Test]
    procedure DeveCalcularNfceComplementarComCstSemExigenciaDeGIbsCbs;
    [Test]
    procedure NfceDeveManterSituacaoESaidaDaPropriaAutomatica;
    [Test]
    procedure DeveRetornarValidacaoQuandoAliquotasNominaisLancarErroDeNegocio;
  end;

implementation

uses
  InicioVigenciaRtcUnit,
  FakeInicioVigenciaRtcProviderUnit;

{ TCalcularBCStub }

function TCalcularBCStub.Executar(const Input: BaseCalculoIbsCbsModel): Currency;
begin
  Inc(Chamadas);
  Result := Valor;
end;

{ TCalculaTributoStub }

function TCalculaTributoStub.Executar(const Input: CalcularTributoInput): ROCDomain;
begin
  Inc(Chamadas);
  UltimoInput := Input;
  Result := Resultado;
  Resultado := nil;
end;

{ TAtividadeSimplesStub }

function TAtividadeSimplesStub.Listar(AData: TDateTime;
  const ATpDoc: IntegerNullable;
  const ACClassTrib: StringNullable): AtividadeSimplesDomainArray;
begin
  SetLength(Result, 0);
end;

function TAtividadeSimplesStub.BuscarPorCodigo(const ACodigo: string;
  AData: TDateTime; const ATpDoc: IntegerNullable;
  const ACClassTrib: StringNullable;
  out AAtividade: AtividadeSimplesDomain): Boolean;
begin
  Inc(Chamadas);
  Result := (CodigoExistente <> '') and (ACodigo = CodigoExistente);
  if Result then
    AAtividade := AtividadeSimplesDomain.Create(
      StringNullable.Create(ACodigo), 1, 'Atividade ' + ACodigo,
      StringNullable.Create('I'), StringNullable.NullInstance, False, 'I', 'I',
      True, [55, 65], Admissivel, Compativel);
end;

{ TSimplesNacionalStub }

function TSimplesNacionalStub.ProcessarOperacao(
  const AEntrada: OperacaoSimplesNaoAssistidaInput): ObservabilidadeSimplesDomain;
begin
  Inc(Chamadas);
  UltimaOperacao := AEntrada;
  Result := Resultado;
end;

{ TTestResolverTributosRtcItemUseCase }

procedure TTestResolverTributosRtcItemUseCase.Setup;
var
  Regra: RegraFiscalIbsCbsEtd;
  Operacao: OperacaoFiscalIbsCbsEtd;
begin
  FRegimesRepo := TRegimesSimplesRepositoryStub.Create;
  FEmpresasRepo := TEmpresasRepositoryStub.Create;
  FAliquotasRepo := TAliquotasEfetivasSimplesRepositoryStub.Create;
  FOperacoesRepo := TOperacoesFiscaisIbsCbsRepositoryStub.Create;
  FRegrasRepo := TRegrasFiscaisIbsCbsRepositoryStub.Create;
  FCstRepo := TSituacaoTributariaRepositoryStub.Create;
  FCstRepo.SituacaoToReturn := SituacaoCst('000', True, False);
  FMarco := TFakeMarcoFiscalVigenciaResolver.Create;
  FMarco.ConfigurarAtivacao(True);

  Regra := RegraFiscalIbsCbsEtd.Create(
    'REGRA-1', 'Regra 1', '000001',
    CurrencyNullable.Create(0), CurrencyNullable.Create(0),
    CurrencyNullable.Create(0), IntegerNullable.Create(0),
    EncodeDate(2024, 1, 1), DateNullable.NullInstance(),
    EncodeDate(2024, 1, 1), EncodeDate(2024, 1, 1), saAtivo,
    StringNullable.NullInstance(), StringNullable.NullInstance(), nil);
  FRegrasRepo.AdicionarRegra(Regra);

  Operacao := OperacaoFiscalIbsCbsEtd.Create(
    'OP-1', 'OPINT-1', 'REGRA-1', StringNullable.NullInstance(),
    EncodeDate(2024, 1, 1), DateNullable.NullInstance(),
    EncodeDate(2024, 1, 1), EncodeDate(2024, 1, 1), saAtivo, nil);
  Operacao.CAtivSN := StringNullable.Create('01');
  FOperacoesRepo.AdicionarCandidato(Operacao);

  FBC := TCalcularBCStub.Create;
  FBC.Valor := 1000;
  FCalcula := TCalculaTributoStub.Create;
  FCalcula.Resultado := CriarRoc(0, 100, 50);
  FAtividade := TAtividadeSimplesStub.Create;
  FAtividade.CodigoExistente := '01';
  FAtividade.Admissivel := BooleanNullable.NullInstance;
  FAtividade.Compativel := BooleanNullable.NullInstance;
  FSN := TSimplesNacionalStub.Create;
  FSN.Resultado := CriarSucesso;
  FAliquotasNominais := TFakeAliquotasNominaisService.Create;

  FUseCase := ResolverTributosRtcItemUseCase.Create(
    ResolverRegimeDocumentoUseCase.Create(
      ResolverRegimeSimplesUseCase.Create(FRegimesRepo, FEmpresasRepo), FMarco),
    ResolverRegraFiscalIbsCbsUseCase.Create(
      ResolverRegraFiscalIbsCbsService.Create(FOperacoesRepo, FRegrasRepo)),
    ObterRegraFiscalIbsCbsPorIdUseCase.Create(FRegrasRepo),
    FBC,
    FCalcula,
    ObterLinhaAliquotasSimplesUseCase.Create(FAliquotasRepo),
    FSN,
    FAtividade,
    FCstRepo,
    FAliquotasNominais);
end;

procedure TTestResolverTributosRtcItemUseCase.TearDown;
begin
  if Assigned(FCalcula.Resultado) then
    FCalcula.Resultado.Free;
  FUseCase.Free;
  FAliquotasNominais := nil;
  FSN := nil;
  FAtividade := nil;
  FBC := nil;
  FMarco := nil;
  FCstRepo.Free;
  FRegrasRepo.Free;
  FOperacoesRepo.Free;
  FAliquotasRepo.Free;
  FEmpresasRepo.Free;
  FRegimesRepo.Free;
end;

procedure TTestResolverTributosRtcItemUseCase.SemearRegime(
  ARegime: RegimeApuracaoSimples; ATp: TipoRegimeIbsCbsSimples);
var
  Vigencia: RegimeSimplesEtd;
begin
  Vigencia := NovaVigenciaDeTeste('REG-1', 1,
    EncodeDate(2027, 1, 1), 0, ARegime, ATp);
  try
    FRegimesRepo.Semear(Vigencia);
  finally
    Vigencia.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.SemearAliquotas;
var
  Aliquotas: AliquotasEfetivasSimplesEtd;

  procedure SemearPeriodo(const APeriodo, AId: string);
  begin
    Aliquotas := NovaAliquotaDeTeste(AId, 1, APeriodo);
    Aliquotas.AnexoI := ParAliquotasSimples.Create(
      BcdNullable.Create(DoubleToBcd(1)),
      BcdNullable.Create(DoubleToBcd(0.5)));
    FAliquotasRepo.Semear(Aliquotas);
    Aliquotas.Free;
  end;

begin
  SemearPeriodo('202612', 'ALIQ-0');
  SemearPeriodo('202701', 'ALIQ-1');
  SemearPeriodo('202702', 'ALIQ-2');
  SemearPeriodo('202703', 'ALIQ-3');
end;

function TTestResolverTributosRtcItemUseCase.Documento(ACrt: Integer;
  ATp: TipoRegimeIbsCbsSimples; AData: TDate; AEmHomologacao: Boolean;
  ATipoEmissao: TipoEmissaoRtc; ATipoOrgaoPublico: TipoEnteGovEnum;
  AEmissaoPropria, AEntrada: Boolean;
  AModelo: Integer): ResolverTributosRtcDocumentoInput;
begin
  Result := ResolverTributosRtcDocumentoInput.Create(
    AModelo, tdfoNotaFiscal, 1, ACrt, ATp, AData,
    AmbienteExecucao.DeProducao(not AEmHomologacao),
    ATipoEmissao,
    OperacaoFiscalCondicoes.TipoEmissaoDePropria(AEmissaoPropria),
    OperacaoFiscalCondicoes.NaturezaDeSaida(not AEntrada),
    ATipoOrgaoPublico, 3550308, 'SP',
    CompraGovernamentalInput.NullInstance);
end;

function TTestResolverTributosRtcItemUseCase.Item(
  ATipoRegra: TipoRegraTributoDFeEnum;
  const ACAtivSN: string): ResolverTributosRtcItemDadosInput;
var
  Base: BaseCalculoIbsCbsModel;
begin
  Base := BaseCalculoIbsCbsModel.Create(2027, 1000, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0);
  Result := ResolverTributosRtcItemDadosInput.Create(
    1, '00000001', '', Base, CurrencyNullable.Create(1), 'UN',
    ATipoRegra, StringNullable.NullInstance, StringNullable.Create(ACAtivSN),
    False, 'CTX-1', nil);
end;

function TTestResolverTributosRtcItemUseCase.Executar(ACrt: Integer;
  ATp: TipoRegimeIbsCbsSimples; AData: TDate;
  ATipoRegra: TipoRegraTributoDFeEnum; const ACAtivSN: string;
  AEmHomologacao: Boolean; ATipoEmissao: TipoEmissaoRtc): ResolverTributosRtcItemResult;
begin
  Result := FUseCase.Executar(ResolverTributosRtcItemInput.Create(
    Documento(ACrt, ATp, AData, AEmHomologacao, ATipoEmissao), 'OPINT-1',
    Item(ATipoRegra, ACAtivSN)));
end;

function TTestResolverTributosRtcItemUseCase.CriarRoc(ACst: Integer;
  AVibs, AVcbs: Currency): ROCDomain;
var
  Grupo: GrupoIBSCBSModel;
  IbsCbs: IBSCBSModel;
  Trib: TributosModel;
  ItemRoc: ROCItemDomain;
begin
  Grupo := GrupoIBSCBSModel.Create(
    CurrencyNullable.Create(1000),
    IBSUFModel.Create(10, DiferimentoModel.NullInstance,
      DevolucaoTributosModel.NullInstance, ReducaoAliquotaModel.NullInstance,
      AVibs),
    IBSMunModel.Create(5, DiferimentoModel.NullInstance,
      DevolucaoTributosModel.NullInstance, ReducaoAliquotaModel.NullInstance,
      AVibs / 2),
    AVibs,
    CBSModel.Create(9, DiferimentoModel.NullInstance,
      DevolucaoTributosModel.NullInstance, ReducaoAliquotaModel.NullInstance,
      AVcbs),
    TributacaoRegularModel.NullInstance,
    TributacaoCompraGovernamentalModel.NullInstance);

  IbsCbs := IBSCBSModel.Create(ACst, '000001', Grupo, nil,
    TransferenciaCreditoModel.NullInstance,
    AjusteCompetenciaModel.NullInstance, EstornoCreditoModel.NullInstance,
    CreditoPresumidoOperacaoModel.NullInstance,
    CreditoPresumidoIBSZFMModel.NullInstance);
  Result := CriarRocDoIbsCbs(IbsCbs);
end;

function TTestResolverTributosRtcItemUseCase.CriarRocDoIbsCbs(
  AIbsCbs: IBSCBSModel): ROCDomain;
var
  Trib: TributosModel;
  ItemRoc: ROCItemDomain;
begin
  Trib := TributosModel.Create(ImpostoSeletivoModel.NullInstance, AIbsCbs);
  ItemRoc := ROCItemDomain.Create(1, Trib);
  Result := ROCDomain.Create(OperacaoConsumoModel.NullInstance, [ItemRoc],
    ValoresTotaisDomain.CreateVazio, ValidacaoOutput.Create);
end;

function TTestResolverTributosRtcItemUseCase.CriarRocSemGrupos(
  ACst: Integer): ROCDomain;
begin
  Result := CriarRocDoIbsCbs(IBSCBSModel.Create(ACst, '000001', nil, nil,
    TransferenciaCreditoModel.NullInstance,
    AjusteCompetenciaModel.NullInstance, EstornoCreditoModel.NullInstance,
    CreditoPresumidoOperacaoModel.NullInstance,
    CreditoPresumidoIBSZFMModel.NullInstance));
end;

function TTestResolverTributosRtcItemUseCase.CriarRocMono(
  ACst: Integer): ROCDomain;
var
  Sem: ResultadoCbsIbs;
begin
  Sem := ResultadoCbsIbs.NullInstance;
  Result := CriarRocDoIbsCbs(IBSCBSModel.Create(ACst, '620001', nil,
    MonofasiaModel.Create(
      MonofasiaPadraoModel.Create(Sem, Sem, Sem),
      MonofasiaRetencaoModel.Create(Sem, Sem, Sem),
      MonofasiaRetidoAnteriormenteModel.Create(Sem, Sem, Sem),
      MonofasiaDiferimentoModel.Create(Sem, Sem, Sem), 0, 0),
    TransferenciaCreditoModel.NullInstance,
    AjusteCompetenciaModel.NullInstance, EstornoCreditoModel.NullInstance,
    CreditoPresumidoOperacaoModel.NullInstance,
    CreditoPresumidoIBSZFMModel.NullInstance));
end;

function TTestResolverTributosRtcItemUseCase.SituacaoCst(const ACst: string;
  AGIbsCbs, AMono: Boolean): SituacaoTributariaEtd;
begin
  Result := SituacaoTributariaEtd.Create(1, ACst, 'CST ' + ACst, False, False,
    AGIbsCbs, False, False, False, AMono, EncodeDate(2026, 1, 1),
    DateNullable.NullInstance);
end;

function TTestResolverTributosRtcItemUseCase.DocumentoTerceiro(ACrt: Integer;
  ATp: TipoRegimeIbsCbsSimples;
  AData: TDate): ResolverTributosRtcDocumentoInput;
begin
  Result := Documento(ACrt, ATp, AData, False, terNormal, tgvNenhum, False, True);
end;

function TTestResolverTributosRtcItemUseCase.DocumentoNfce(ACrt: Integer;
  AData: TDate;
  ATipoEmissao: TipoEmissaoRtc): ResolverTributosRtcDocumentoInput;
begin
  Result := ResolverTributosRtcDocumentoInput.Create(65, tdfoNFCe, 1, ACrt,
    trisNaoInformado, AData, AmbienteExecucao.Producao, ATipoEmissao,
    OperacaoFiscalCondicoes.TipoEmissaoDePropria(True),
    OperacaoFiscalCondicoes.NaturezaDeSaida(True), tgvNenhum, 3550308, 'SP',
    CompraGovernamentalInput.NullInstance);
end;

function TTestResolverTributosRtcItemUseCase.Contexto(
  ATipoRegra: TipoRegraTributoDFeEnum): TributoDFeContextEtd;
begin
  Result := TributoDFeContextEtd.Create('CTX-ANT', tdfoNotaFiscal, nil,
    TributoDFeIbsCbsEtd.Create('IBS-ANT', StringNullable.NullInstance,
      ATipoRegra, '000', '000001', False, DoubleNullable.NullInstance,
      DoubleNullable.NullInstance, nil, nil, nil, nil, nil, nil));
end;

function TTestResolverTributosRtcItemUseCase.ContextoNenhumaComCbs(
  APCbs: Double): TributoDFeContextEtd;
var
  Grupo: TributoDFeGrupoIbsCbsEtd;
  IbsCbs: TributoDFeIbsCbsEtd;
begin
  Grupo := TributoDFeGrupoIbsCbsEtd.Create;
  Grupo.VBc := 1000;
  Grupo.PCbs := APCbs;

  IbsCbs := TributoDFeIbsCbsEtd.Create('IBS-ANT', StringNullable.NullInstance,
    tctNenhuma, '000', '000001', False, DoubleNullable.NullInstance,
    DoubleNullable.NullInstance, Grupo, nil, nil, nil, nil, nil);
  IbsCbs.CAtivSN := StringNullable.Create('01');
  IbsCbs.TribSN := TributoDFeTribSNIbsCbsEtd.Create('SN-ANT',
    DoubleNullable.Create(1.2), DoubleNullable.Create(12), 2.5, 25);

  Result := TributoDFeContextEtd.Create('CTX-ANT', tdfoNotaFiscal, nil, IbsCbs);
end;

function TTestResolverTributosRtcItemUseCase.ItemComRegistro(
  ATipoRegra: TipoRegraTributoDFeEnum;
  APreservado: TributoDFeContextEtd): ResolverTributosRtcItemDadosInput;
var
  CAtivSN: StringNullable;
begin
  CAtivSN := StringNullable.NullInstance;
  if APreservado.IbsCbs <> nil then
    CAtivSN := APreservado.IbsCbs.CAtivSN;
  Result := ResolverTributosRtcItemDadosInput.Create(1, '00000001', '',
    Item.BaseCalculo, CurrencyNullable.Create(1), 'UN', ATipoRegra,
    StringNullable.NullInstance, CAtivSN, False, 'CTX-1', APreservado);
end;

function TTestResolverTributosRtcItemUseCase.ItemManual(
  const ACAtivSN: string): ResolverTributosRtcItemDadosInput;
begin
  Result := ResolverTributosRtcItemDadosInput.Create(1, '00000001', '',
    Item.BaseCalculo, CurrencyNullable.Create(1), 'UN', tctManual,
    StringNullable.Create('REGRA-1'), StringNullable.CreateOrNull(ACAtivSN),
    False, 'CTX-1', nil);
end;

function TTestResolverTributosRtcItemUseCase.ItemSemTipoRegra(AEmInclusao: Boolean;
  APreservado: TributoDFeContextEtd): ResolverTributosRtcItemDadosInput;
begin
  Result := ResolverTributosRtcItemDadosInput.CreateSemTipoRegra(1, '00000001', '',
    Item.BaseCalculo, CurrencyNullable.Create(1), 'UN', AEmInclusao, 'CTX-1',
    APreservado);
end;

procedure TTestResolverTributosRtcItemUseCase.ConferirItemSemTipoRegra(
  const ADocumento: ResolverTributosRtcDocumentoInput;
  const AOperacaoInternaId: string; AEmInclusao: Boolean;
  ASituacao: SituacaoSimplesDocumento; ACalcula: Boolean);
var
  R: ResolverTributosRtcItemResult;
begin
  FCalcula.Chamadas := 0;
  FCalcula.Resultado.Free;
  FCalcula.Resultado := CriarRoc(0, 100, 50);

  R := ExecutarItem(ADocumento, AOperacaoInternaId, ItemSemTipoRegra(AEmInclusao));
  try
    Assert.IsTrue(R.Validacoes.IsValid);
    Assert.AreEqual(Ord(ASituacao), Ord(R.SituacaoSimples));
    if ACalcula then
    begin
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.AreEqual(1, FCalcula.Chamadas);
      Assert.AreEqual(Ord(tctAutomatica), Ord(R.Tributos.IbsCbs.TipoRegra));
    end
    else
    begin
      Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
      Assert.IsNull(R.Tributos);
      Assert.AreEqual(0, FCalcula.Chamadas);
    end;
  finally
    R.Tributos.Free;
  end;
end;

function TTestResolverTributosRtcItemUseCase.ExecutarItem(
  const ADocumento: ResolverTributosRtcDocumentoInput;
  const AOperacaoInternaId: string;
  const AItem: ResolverTributosRtcItemDadosInput): ResolverTributosRtcItemResult;
begin
  Result := FUseCase.Executar(ResolverTributosRtcItemInput.Create(ADocumento,
    AOperacaoInternaId, AItem));
end;

function TTestResolverTributosRtcItemUseCase.CriarTributosSimples: TributosSimplesDomain;
begin
  Result := TributosSimplesDomain.Create(
    CurrencyNullable.Create(1000), 1, 'Revenda',
    CurrencyNullable.Create(1000), CurrencyNullable.Create(0.5),
    CurrencyNullable.Create(5), CurrencyNullable.NullInstance,
    CurrencyNullable.Create(1), CurrencyNullable.Create(10),
    CurrencyNullable.NullInstance, ImpostoSeletivoSimplesDomain.NullInstance,
    CurrencyNullable.Create(15));
end;

function TTestResolverTributosRtcItemUseCase.CriarSucesso: ObservabilidadeSimplesDomain;
var
  Objetos: ObjetoSimplesDomainArray;
begin
  SetLength(Objetos, 1);
  Objetos[0] := ObjetoSimplesDomain.Create(1, eisCalculado,
    MotivoEstadoSimplesDomain.NullInstance, CriarTributosSimples, nil);
  Result := ObservabilidadeSimplesDomain.Create(nil,
    OperacaoSimplesDomain.Create(DateNullable.NullInstance,
      IntegerNullable.Create(55), IntegerNullable.Create(1),
      IntegerNullable.NullInstance, IntegerNullable.NullInstance, craSnPleno),
    ResolucaoAliquotasNaoAssistidoDomain.NullInstance, Objetos,
    TotalSimplesDomain.NullInstance);
end;

procedure TTestResolverTributosRtcItemUseCase.DeveCalcularItemNoSimplesECriarContexto;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;

  R := Executar(1, trisNaoInformado, EncodeDate(2027, 2, 15));
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.IsTrue(R.Validacoes.IsValid);
    Assert.IsNotNull(R.Tributos);
    Assert.AreEqual('01', R.Tributos.IbsCbs.CAtivSN.Value);
    Assert.IsNotNull(R.Tributos.IbsCbs.TribSN);
    Assert.AreEqual(Double(5.0), R.Tributos.IbsCbs.TribSN.VIbsSN.Value);
    Assert.AreEqual(Double(10.0), R.Tributos.IbsCbs.TribSN.VCbsSN);
    Assert.AreEqual(1, FSN.Chamadas);
    Assert.AreEqual(1, FSN.UltimaOperacao.Crt.Value);
    Assert.IsTrue(FSN.UltimaOperacao.TpRegimeIbsCbs.IsNull);
    Assert.AreEqual(55, FSN.UltimaOperacao.TpDoc.Value);
  finally
    R.Tributos.Free;
  end;
end;

// Fixa a emulação da linha 6 (ver TpRegimeMotorSimples): CRT 3 com tpRegimeIBSCBS 3
// chega ao motor como tipo 2. Sai junto com a emulação.
procedure TTestResolverTributosRtcItemUseCase.DeveEnviarTp2AoCrt3PendenteCrt2;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasCbsNoDASIbsRegular, trisPendenteCrt2);
  SemearAliquotas;

  R := Executar(3, trisPendenteCrt2, EncodeDate(2027, 2, 15));
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.AreEqual(2, FSN.UltimaOperacao.TpRegimeIbsCbs.Value);
    Assert.AreEqual(3, FSN.UltimaOperacao.Crt.Value);
    Assert.IsTrue(R.Tributos.IbsCbs.TribSN.PIbsSN.IsNull);
    Assert.AreEqual(Double(10.0), R.Tributos.IbsCbs.TribSN.VCbsSN);
  finally
    R.Tributos.Free;
  end;
end;

// A alíquota sem IBS separa o ImpedimentoSublimite do IBS ausente zerado, que só a linha 6 pede.
// Com ARegime igual a rasNaoDefinido, a empresa fica sem linha de regime.
procedure TTestResolverTributosRtcItemUseCase.ConferirImpedimentoSublimite(ACrt: Integer;
  ATp: TipoRegimeIbsCbsSimples; ARegime: RegimeApuracaoSimples;
  ASituacao: SituacaoSimplesDocumento; AImpedimento, AIbsAusenteZerado: Boolean);
var
  R: ResolverTributosRtcItemResult;
  Aliquotas: AliquotasEfetivasSimplesEtd;
begin
  if ARegime <> rasNaoDefinido then
    SemearRegime(ARegime, ATp);
  Aliquotas := NovaAliquotaDeTeste('ALIQ-2', 1, '202702');
  try
    Aliquotas.AnexoI := ParAliquotasSimples.Create(
      BcdNullable.Create(DoubleToBcd(1)), BcdNullable.NullInstance);
    FAliquotasRepo.Semear(Aliquotas);
  finally
    Aliquotas.Free;
  end;

  R := Executar(ACrt, ATp, EncodeDate(2027, 2, 15));
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.AreEqual(Ord(ASituacao), Ord(R.SituacaoSimples));
    Assert.AreEqual(1, FSN.Chamadas);
    Assert.IsFalse(FSN.UltimaOperacao.AliquotasEfetivas.ImpedimentoSublimite.IsNull);
    Assert.AreEqual(AImpedimento,
      FSN.UltimaOperacao.AliquotasEfetivas.ImpedimentoSublimite.Value);
    Assert.AreEqual(AIbsAusenteZerado,
      FSN.UltimaOperacao.AliquotasEfetivas.AnexoI.PIBSSN.HasValue);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveInformarImpedimentoSublimiteEmSnSublimite;
begin
  ConferirImpedimentoSublimite(2, trisNaoInformado, rasCbsNoDASIbsRegular,
    ssdSnSublimite, True, False);
end;

procedure TTestResolverTributosRtcItemUseCase.DeveInformarImpedimentoSublimiteEmCrt2SemLinhaDeRegime;
begin
  ConferirImpedimentoSublimite(2, trisNaoInformado, rasNaoDefinido,
    ssdSnSublimite, True, False);
end;

procedure TTestResolverTributosRtcItemUseCase.DeveInformarImpedimentoSublimiteEmPendenteCrt2;
begin
  ConferirImpedimentoSublimite(3, trisPendenteCrt2, rasCbsNoDASIbsRegular,
    ssdPendenteCrt2, True, True);
end;

procedure TTestResolverTributosRtcItemUseCase.NaoDeveInformarImpedimentoSublimiteEmSnPleno;
begin
  ConferirImpedimentoSublimite(1, trisNaoInformado, rasIbsCbsNoDAS,
    ssdSnPleno, False, False);
end;

procedure TTestResolverTributosRtcItemUseCase.NaoDeveInformarImpedimentoSublimiteEmPendenteCrt1;
begin
  ConferirImpedimentoSublimite(3, trisPendenteCrt1, rasIbsCbsNoDAS,
    ssdPendenteCrt1, False, False);
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarValidacaoQuandoNaoHaAliquotasDoPeriodo;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);

  R := Executar(1, trisNaoInformado, EncodeDate(2027, 2, 15));
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual('Alíquotas efetivas do Simples Nacional não cadastradas para o período 02/2027.',
      R.Validacoes.Validacoes[0].Detalhe);
    Assert.AreEqual(0, FSN.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarValidacoesQuandoMotorSimplesRejeitar;
var
  R: ResolverTributosRtcItemResult;
  Erros: ErroDetalheArray;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;
  SetLength(Erros, 1);
  Erros[0] := ErroDetalhe.Create(cvsVsn018, 'Regime inválido', '#/itens/0',
    'CRT incompatível.');
  FSN.Resultado := ObservabilidadeSimplesDomain.Rejeitar(
    OperacaoSimplesDomain.Create(DateNullable.NullInstance,
      IntegerNullable.Create(55), IntegerNullable.Create(1),
      IntegerNullable.NullInstance, IntegerNullable.NullInstance, craUnassigned),
    Erros);

  R := Executar(1, trisNaoInformado, EncodeDate(2027, 2, 15));
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.IsFalse(R.Validacoes.IsValid);
    Assert.IsTrue(Pos('[RTC-SN] VSN-018', R.Validacoes.Validacoes[0].Detalhe) > 0);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DevePararNoMotorRegularQuandoHouverValidacoes;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;
  FCalcula.Resultado.Free;
  FCalcula.Resultado := CriarRoc(0, 100, 50);
  FCalcula.Resultado.Validacoes.Add('Erro do motor regular');

  R := Executar(1, trisNaoInformado, EncodeDate(2027, 2, 15));
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual('Erro do motor regular', R.Validacoes.Validacoes[0].Detalhe);
    Assert.AreEqual(0, FSN.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveValidarCAtivSNAusente;
var
  R: ResolverTributosRtcItemResult;
  Input: ResolverTributosRtcItemInput;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;
  FOperacoesRepo.LimparCandidatos;

  Input := ResolverTributosRtcItemInput.Create(
    Documento(1, trisNaoInformado, EncodeDate(2027, 2, 15), False, terNormal),
    'OPINT-1',
    ResolverTributosRtcItemDadosInput.Create(1, '00000001', '',
      BaseCalculoIbsCbsModel.Create(2027, 1000, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0),
      CurrencyNullable.Create(1), 'UN', tctManual,
      StringNullable.Create('REGRA-1'), StringNullable.NullInstance, False,
      'CTX-1', nil));

  R := FUseCase.Executar(Input);
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.IsTrue(Pos('cAtivSN', R.Validacoes.Validacoes[0].Detalhe) > 0);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarSemRtcParaComplemento;
var
  R: ResolverTributosRtcItemResult;
begin
  R := Executar(1, trisNaoInformado, EncodeDate(2027, 2, 15),
    tctAutomatica, '01', False, terComplemento);
  try
    Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual(0, FCalcula.Chamadas);
    Assert.AreEqual(0, FSN.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveCalcularAjusteProprioCrt3Em2026;
var
  R: ResolverTributosRtcItemResult;
begin
  R := Executar(3, trisNaoInformado, EncodeDate(2026, 6, 1),
    tctAutomatica, '01', False, terAjuste);
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.IsTrue(R.Validacoes.IsValid);
    Assert.IsNotNull(R.Tributos);
    Assert.AreEqual(1, FCalcula.Chamadas);
    Assert.AreEqual(0, FSN.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarSemRtcEmAjusteCrt1ECrt2AntesDe2027;
var
  R: ResolverTributosRtcItemResult;
begin
  R := Executar(1, trisNaoInformado, EncodeDate(2026, 6, 1),
    tctAutomatica, '01', False, terAjuste);
  try
    Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual(0, FCalcula.Chamadas);
  finally
    R.Tributos.Free;
  end;

  R := Executar(2, trisNaoInformado, EncodeDate(2026, 6, 1),
    tctAutomatica, '01', False, terAjuste);
  try
    Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual(0, FCalcula.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarValidacoesEmAjusteSemRegraAplicavel;
var
  R: ResolverTributosRtcItemResult;
begin
  FOperacoesRepo.LimparCandidatos;

  R := Executar(3, trisNaoInformado, EncodeDate(2026, 6, 1),
    tctAutomatica, '01', False, terAjuste);
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.IsFalse(R.Validacoes.IsValid);
    Assert.AreEqual(0, FCalcula.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveCalcularAjusteComCstSemExigenciaDeGIbsCbs;
var
  R: ResolverTributosRtcItemResult;
begin
  FCstRepo.SituacaoToReturn := SituacaoCst('410', False, False);
  FCalcula.Resultado.Free;
  FCalcula.Resultado := CriarRocSemGrupos(410);

  R := Executar(3, trisNaoInformado, EncodeDate(2026, 6, 1),
    tctAutomatica, '01', False, terAjuste);
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.IsTrue(R.Validacoes.IsValid);
    Assert.IsNotNull(R.Tributos);
    Assert.IsNull(R.Tributos.IbsCbs.GIbsCbs);
    Assert.AreEqual('410', R.Tributos.IbsCbs.Cst);
    Assert.AreEqual(1, FCalcula.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveValidarAjusteSemGIbsCbsExigidoPeloCst;
var
  R: ResolverTributosRtcItemResult;
begin
  FCstRepo.SituacaoToReturn := SituacaoCst('000', True, False);
  FCalcula.Resultado.Free;
  FCalcula.Resultado := CriarRocSemGrupos(0);

  R := Executar(3, trisNaoInformado, EncodeDate(2026, 6, 1),
    tctAutomatica, '01', False, terAjuste);
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.IsFalse(R.Validacoes.IsValid);
    Assert.AreEqual('Item 1: falta o grupo gIBSCBS exigido pelo CST 000.',
      R.Validacoes.Validacoes[0].Detalhe);
    Assert.AreEqual(1, FCalcula.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarSemRtcEmAjusteComRegraNenhumaSemRegistro;
var
  R: ResolverTributosRtcItemResult;
begin
  R := Executar(3, trisNaoInformado, EncodeDate(2026, 6, 1),
    tctNenhuma, '01', False, terAjuste);
  try
    Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual(0, FCalcula.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarSemRtcAntesDe2027;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  R := Executar(1, trisNaoInformado, EncodeDate(2026, 6, 1));
  try
    Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarSemRtcAntesDe2027EmHomologacao;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;

  R := Executar(1, trisNaoInformado, EncodeDate(2026, 12, 15),
    tctAutomatica, '01', True);
  try
    Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual(0, FSN.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveUsarDataDoDocumentoComoReferenciaEmHomologacao;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;

  R := Executar(1, trisNaoInformado, EncodeDate(2027, 2, 15),
    tctAutomatica, '01', True);
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.AreEqual(EncodeDate(2027, 2, 15), FSN.UltimaOperacao.Data.Value);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DevePreservarContextoNaRegraNenhuma;
var
  R: ResolverTributosRtcItemResult;
  Preservado: TributoDFeContextEtd;
begin
  SemearRegime(rasCbsNoDASIbsRegular, trisNaoInformado);
  Preservado := ContextoNenhumaComCbs(0);
  try
    R := ExecutarItem(Documento(2, trisNaoInformado, EncodeDate(2027, 2, 15)),
      'OPINT-1', ItemComRegistro(tctNenhuma, Preservado));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.IsTrue(R.Validacoes.IsValid);
      Assert.IsNotNull(R.Tributos);
      Assert.AreEqual('CTX-ANT', R.Tributos.Id);
      Assert.IsTrue(R.Tributos.IsEqualTo(Preservado));
      Assert.AreEqual(0, FCalcula.Chamadas);
      Assert.AreEqual(0, FSN.Chamadas);
    finally
      R.Tributos.Free;
    end;
  finally
    Preservado.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.NfceDeveBuscarCAtivSNPelaOperacaoEmManual;
var
  R: ResolverTributosRtcItemResult;
  Input: ResolverTributosRtcItemInput;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;
  Input := ResolverTributosRtcItemInput.Create(
    DocumentoNfce(1, EncodeDate(2027, 2, 15)),
    'OPINT-1',
    ResolverTributosRtcItemDadosInput.Create(1, '00000001', '',
      BaseCalculoIbsCbsModel.Create(2027, 1000, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0),
      CurrencyNullable.Create(1), 'UN', tctManual,
      StringNullable.Create('REGRA-1'), StringNullable.NullInstance, False,
      'CTX-1', nil));
  R := FUseCase.Executar(Input);
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.AreEqual('01', R.Tributos.IbsCbs.CAtivSN.Value);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveIgnorarMotorSimplesParaCst620;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  FCalcula.Resultado.Free;
  FCalcula.Resultado := CriarRocMono(620);
  FCstRepo.SituacaoToReturn := SituacaoCst('620', False, True);

  R := Executar(1, trisNaoInformado, EncodeDate(2027, 2, 15));
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.IsNull(R.Tributos.IbsCbs.TribSN);
    Assert.IsNotNull(R.Tributos.IbsCbs.Monofasia);
    Assert.IsNull(R.Tributos.IbsCbs.GIbsCbs);
    Assert.AreEqual('01', R.Tributos.IbsCbs.CAtivSN.Value);
    Assert.AreEqual(0, FSN.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DevePassarCst620EmCrt2SemGTribSN;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasCbsNoDASIbsRegular, trisNaoInformado);
  FCalcula.Resultado.Free;
  FCalcula.Resultado := CriarRocMono(620);
  FCstRepo.SituacaoToReturn := SituacaoCst('620', False, True);

  R := Executar(2, trisNaoInformado, EncodeDate(2027, 2, 15));
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.AreEqual(Ord(ssdSnSublimite), Ord(R.SituacaoSimples));
    Assert.IsTrue(R.Validacoes.IsValid);
    Assert.IsNotNull(R.Tributos.IbsCbs.Monofasia);
    Assert.IsNull(R.Tributos.IbsCbs.TribSN);
    Assert.AreEqual('01', R.Tributos.IbsCbs.CAtivSN.Value);
    Assert.AreEqual(1, FCstRepo.CallCount);
    Assert.AreEqual(0, FSN.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveCalcularSemRegimeDepoisDoMarcoComLinhaDoPeriodo;
var
  R: ResolverTributosRtcItemResult;
begin
  FMarco.ConfigurarAtivacao(True);
  SemearAliquotas;

  R := Executar(1, trisNaoInformado, EncodeDate(2027, 3, 15));
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.IsTrue(R.Validacoes.IsValid);
    Assert.IsNotNull(R.Tributos);
    Assert.IsNotNull(R.Tributos.IbsCbs.TribSN);
    Assert.AreEqual(1, FSN.Chamadas);
    Assert.AreEqual(EncodeDate(2027, 3, 15), FSN.UltimaOperacao.Data.Value);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveUsarApuracaoDaDataRealNaViradaDeVigencia;
var
  R: ResolverTributosRtcItemResult;
  Vigencia: RegimeSimplesEtd;
begin
  // Marco do Simples inativo em dezembro e ativo em janeiro, como no padrão de produção.
  FMarco.ConfigurarAtivacao(False);

  Vigencia := NovaVigenciaDeTeste('REG-DEZ', 1, EncodeDate(2026, 12, 1),
    EncodeDate(2026, 12, 31), rasAmbosRegulares, trisSnRegimeRegular);
  try
    FRegimesRepo.Semear(Vigencia);
  finally
    Vigencia.Free;
  end;

  Vigencia := NovaVigenciaDeTeste('REG-JAN', 1, EncodeDate(2027, 1, 1), 0,
    rasIbsCbsNoDAS, trisNaoInformado);
  try
    FRegimesRepo.Semear(Vigencia);
  finally
    Vigencia.Free;
  end;

  SemearAliquotas;

  // Reforma depois das datas do teste: sem a linha do dia o resultado seria sem RTC.
  InicioVigenciaRtc.Registrar(
    TFakeInicioVigenciaRtcProvider.Create(EncodeDate(2027, 3, 1)));
  try
    R := Executar(1, trisNaoInformado, EncodeDate(2026, 12, 31));
    try
      Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
      Assert.IsNull(R.Tributos);
      Assert.AreEqual(0, FSN.Chamadas);
    finally
      R.Tributos.Free;
    end;

    FMarco.ConfigurarAtivacao(True);

    R := Executar(1, trisNaoInformado, EncodeDate(2027, 1, 1));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.IsTrue(R.Validacoes.IsValid);
      Assert.AreEqual(Ord(ssdSnPleno), Ord(R.SituacaoSimples));
      Assert.AreEqual(1, FSN.Chamadas);
      Assert.AreEqual(EncodeDate(2027, 1, 1), FSN.UltimaOperacao.Data.Value);
    finally
      R.Tributos.Free;
    end;
  finally
    InicioVigenciaRtc.Registrar(nil);
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveTrocarApuracaoNaViradaDeVigenciaPosteriorAoMarco;
var
  R: ResolverTributosRtcItemResult;
  Vigencia: RegimeSimplesEtd;
begin
  Vigencia := NovaVigenciaDeTeste('REG-JAN', 1, EncodeDate(2027, 1, 1),
    EncodeDate(2027, 1, 31), rasAmbosRegulares, trisSnRegimeRegular);
  try
    FRegimesRepo.Semear(Vigencia);
  finally
    Vigencia.Free;
  end;

  Vigencia := NovaVigenciaDeTeste('REG-FEV', 1, EncodeDate(2027, 2, 1), 0,
    rasIbsCbsNoDAS, trisNaoInformado);
  try
    FRegimesRepo.Semear(Vigencia);
  finally
    Vigencia.Free;
  end;

  SemearAliquotas;

  // Reforma depois das datas do teste: sem a linha do dia o resultado seria sem RTC.
  InicioVigenciaRtc.Registrar(
    TFakeInicioVigenciaRtcProvider.Create(EncodeDate(2027, 3, 1)));
  try
    R := Executar(1, trisNaoInformado, EncodeDate(2027, 1, 31));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.IsTrue(R.Validacoes.IsValid);
      Assert.AreEqual(Ord(ssdSnRegimeRegular), Ord(R.SituacaoSimples));
      Assert.AreEqual(0, FSN.Chamadas);
    finally
      R.Tributos.Free;
    end;

    FCalcula.Resultado.Free;
    FCalcula.Resultado := CriarRoc(0, 100, 50);

    R := Executar(1, trisNaoInformado, EncodeDate(2027, 2, 1));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.IsTrue(R.Validacoes.IsValid);
      Assert.AreEqual(Ord(ssdSnPleno), Ord(R.SituacaoSimples));
      Assert.AreEqual(1, FSN.Chamadas);
      Assert.AreEqual(EncodeDate(2027, 2, 1), FSN.UltimaOperacao.Data.Value);
    finally
      R.Tributos.Free;
    end;
  finally
    InicioVigenciaRtc.Registrar(nil);
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveGerarGruposComLinhaDeRegimeAntesDoMarcoDaReforma;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;

  InicioVigenciaRtc.Registrar(
    TFakeInicioVigenciaRtcProvider.Create(EncodeDate(2027, 3, 1)));
  try
    R := Executar(1, trisNaoInformado, EncodeDate(2027, 1, 15));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.IsTrue(R.Validacoes.IsValid);
      Assert.AreEqual(Ord(ssdSnPleno), Ord(R.SituacaoSimples));
      Assert.IsNull(R.Tributos.IbsCbs.GIbsCbs);
      Assert.IsNotNull(R.Tributos.IbsCbs.TribSN);
      Assert.AreEqual(EncodeDate(2027, 1, 15), FSN.UltimaOperacao.Data.Value);
    finally
      R.Tributos.Free;
    end;
  finally
    InicioVigenciaRtc.Registrar(nil);
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarSemRtcSemLinhaDeRegimeAntesDoMarcoDaReforma;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearAliquotas;

  InicioVigenciaRtc.Registrar(
    TFakeInicioVigenciaRtcProvider.Create(EncodeDate(2027, 3, 1)));
  try
    R := Executar(1, trisNaoInformado, EncodeDate(2027, 1, 15));
    try
      Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
      Assert.IsNull(R.Tributos);
      Assert.AreEqual(0, FCalcula.Chamadas);
      Assert.AreEqual(0, FSN.Chamadas);
    finally
      R.Tributos.Free;
    end;
  finally
    InicioVigenciaRtc.Registrar(nil);
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveValidarVsn022NoModelo65;
var
  R: ResolverTributosRtcItemResult;
  Erros: ErroDetalheArray;
  DocumentoInput: ResolverTributosRtcDocumentoInput;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;

  SetLength(Erros, 1);
  Erros[0] := ErroDetalhe.Create(cvsVsn022, 'cClassTrib', '#/itens/0',
    'Classificação não admitida no documento 65.');
  FSN.Resultado := ObservabilidadeSimplesDomain.Rejeitar(
    OperacaoSimplesDomain.Create(DateNullable.NullInstance,
      IntegerNullable.Create(65), IntegerNullable.Create(1),
      IntegerNullable.NullInstance, IntegerNullable.NullInstance, craSnPleno),
    Erros);

  DocumentoInput := Documento(1, trisNaoInformado, EncodeDate(2027, 2, 15),
    False, terNormal, tgvNenhum, True, False, 65);
  R := FUseCase.Executar(ResolverTributosRtcItemInput.Create(DocumentoInput,
    'OPINT-1', Item));
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.IsTrue(Pos('[RTC-SN] VSN-022', R.Validacoes.Validacoes[0].Detalhe) > 0);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveEnviarEnteGovernamentalDoClienteAoMotorSimples;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;

  R := FUseCase.Executar(ResolverTributosRtcItemInput.Create(
    Documento(1, trisNaoInformado, EncodeDate(2027, 2, 15), False,
      terNormal, tgvUniao), 'OPINT-1', Item));
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.AreEqual(1, FSN.UltimaOperacao.TpEnteGov.Value);
    Assert.IsTrue(FCalcula.UltimoInput.GCompraGov.IsNull);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.NaoDeveEnviarEnteGovernamentalNaNfce;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;

  R := FUseCase.Executar(ResolverTributosRtcItemInput.Create(
    Documento(1, trisNaoInformado, EncodeDate(2027, 2, 15), False,
      terNormal, tgvUniao, True, False, 65), 'OPINT-1', Item));
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.IsTrue(FSN.UltimaOperacao.TpEnteGov.IsNull);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveDescartarContextoPreservadoEmS0;
var
  R: ResolverTributosRtcItemResult;
  Preservado: TributoDFeContextEtd;
  Input: ResolverTributosRtcItemInput;
begin
  Preservado := Contexto(tctNenhuma);
  try
    Input := ResolverTributosRtcItemInput.Create(
      Documento(1, trisNaoInformado, EncodeDate(2025, 6, 1)),
      'OPINT-1',
      ResolverTributosRtcItemDadosInput.Create(1, '00000001', '',
        BaseCalculoIbsCbsModel.Create(2025, 1000, 0, 0, 0, 0, 0, 0, 0, 0, 0,
          0, 0, 0, 0, 0),
        CurrencyNullable.Create(1), 'UN', tctNenhuma,
        StringNullable.NullInstance, StringNullable.NullInstance, False,
        'CTX-1', Preservado));

    R := FUseCase.Executar(Input);
    try
      Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
      Assert.IsNull(R.Tributos);
    finally
      R.Tributos.Free;
    end;
  finally
    Preservado.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveDescartarContextoPreservadoEmS8;
var
  R: ResolverTributosRtcItemResult;
  Preservado: TributoDFeContextEtd;
  Input: ResolverTributosRtcItemInput;
begin
  Preservado := Contexto(tctNenhuma);
  try
    Input := ResolverTributosRtcItemInput.Create(
      Documento(4, trisNaoInformado, EncodeDate(2027, 2, 15)),
      'OPINT-1',
      ResolverTributosRtcItemDadosInput.Create(1, '00000001', '',
        BaseCalculoIbsCbsModel.Create(2027, 1000, 0, 0, 0, 0, 0, 0, 0, 0, 0,
          0, 0, 0, 0, 0),
        CurrencyNullable.Create(1), 'UN', tctNenhuma,
        StringNullable.NullInstance, StringNullable.NullInstance, False,
        'CTX-1', Preservado));

    R := FUseCase.Executar(Input);
    try
      Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
      Assert.IsNull(R.Tributos);
    finally
      R.Tributos.Free;
    end;
  finally
    Preservado.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveValidarInconsistenciaDeEntradaDoMotorSimples;
var
  R: ResolverTributosRtcItemResult;
  Objetos: ObjetoSimplesDomainArray;
  Erros: ErroDetalheArray;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;

  SetLength(Erros, 1);
  Erros[0] := ErroDetalhe.Create(cvsVsn006, 'cClassTrib', '#/itens/0',
    'Classificação inválida.');
  SetLength(Objetos, 1);
  Objetos[0] := ObjetoSimplesDomain.Create(1, eisInconsistenciaEntrada,
    MotivoEstadoSimplesDomain.NullInstance, TributosSimplesDomain.NullInstance, Erros);
  FSN.Resultado := ObservabilidadeSimplesDomain.Create(nil,
    OperacaoSimplesDomain.Create(DateNullable.NullInstance,
      IntegerNullable.Create(55), IntegerNullable.Create(1),
      IntegerNullable.NullInstance, IntegerNullable.NullInstance, craSnPleno),
    ResolucaoAliquotasNaoAssistidoDomain.NullInstance, Objetos,
    TotalSimplesDomain.NullInstance);

  R := Executar(1, trisNaoInformado, EncodeDate(2027, 2, 15));
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.IsTrue(Pos('[RTC-SN] VSN-006', R.Validacoes.Validacoes[0].Detalhe) > 0);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveValidarItemNaoImplementadoDoMotorSimples;
var
  R: ResolverTributosRtcItemResult;
  Objetos: ObjetoSimplesDomainArray;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;

  SetLength(Objetos, 1);
  Objetos[0] := ObjetoSimplesDomain.Create(1, eisNaoImplementado,
    MotivoEstadoSimplesDomain.Create(mncCAtivSNAusente, 'Atividade não implementada'),
    TributosSimplesDomain.NullInstance, nil);
  FSN.Resultado := ObservabilidadeSimplesDomain.Create(nil,
    OperacaoSimplesDomain.Create(DateNullable.NullInstance,
      IntegerNullable.Create(55), IntegerNullable.Create(1),
      IntegerNullable.NullInstance, IntegerNullable.NullInstance, craSnPleno),
    ResolucaoAliquotasNaoAssistidoDomain.NullInstance, Objetos,
    TotalSimplesDomain.NullInstance);

  R := Executar(1, trisNaoInformado, EncodeDate(2027, 2, 15));
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.IsTrue(Pos('Atividade não implementada', R.Validacoes.Validacoes[0].Detalhe) > 0);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveValidarItemNaoCalculadoDoMotorSimples;
var
  R: ResolverTributosRtcItemResult;
  Objetos: ObjetoSimplesDomainArray;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;

  SetLength(Objetos, 1);
  Objetos[0] := ObjetoSimplesDomain.Create(1, eisNaoCalculado,
    MotivoEstadoSimplesDomain.Create(mncCAtivSNAusente, 'Atividade não encontrada'),
    TributosSimplesDomain.NullInstance, nil);
  FSN.Resultado := ObservabilidadeSimplesDomain.Create(nil,
    OperacaoSimplesDomain.Create(DateNullable.NullInstance,
      IntegerNullable.Create(55), IntegerNullable.Create(1),
      IntegerNullable.NullInstance, IntegerNullable.NullInstance, craSnPleno),
    ResolucaoAliquotasNaoAssistidoDomain.NullInstance, Objetos,
    TotalSimplesDomain.NullInstance);

  R := Executar(1, trisNaoInformado, EncodeDate(2027, 2, 15));
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.IsTrue(Pos('Atividade não encontrada', R.Validacoes.Validacoes[0].Detalhe) > 0);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveInformarOperacaoEVigenciaNaAtividadeAusente;
var
  R: ResolverTributosRtcItemResult;
  Operacao: OperacaoFiscalIbsCbsEtd;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;

  Operacao := OperacaoFiscalIbsCbsEtd.Create(
    'OP-1', 'OPINT-1', 'REGRA-1', StringNullable.NullInstance(),
    EncodeDate(2024, 1, 1), DateNullable.NullInstance(),
    EncodeDate(2024, 1, 1), EncodeDate(2024, 1, 1), saAtivo, nil);
  Operacao.CAtivSN := StringNullable.NullInstance;
  Operacao.OperacaoInternaDescricao := 'Venda de mercadorias';
  FOperacoesRepo.LimparCandidatos;
  FOperacoesRepo.AdicionarCandidato(Operacao);

  R := Executar(1, trisNaoInformado, EncodeDate(2027, 2, 15));
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.IsTrue(Pos('Venda de mercadorias', R.Validacoes.Validacoes[0].Detalhe) > 0);
    Assert.IsTrue(Pos('01/01/2024', R.Validacoes.Validacoes[0].Detalhe) > 0);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.NfceDeveInformarOperacaoEVigenciaNaAtividadeAusenteDaRegraManual;
var
  R: ResolverTributosRtcItemResult;
  Operacao: OperacaoFiscalIbsCbsEtd;
  Input: ResolverTributosRtcItemInput;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;

  Operacao := OperacaoFiscalIbsCbsEtd.Create(
    'OP-1', 'OPINT-1', 'REGRA-1', StringNullable.NullInstance(),
    EncodeDate(2024, 1, 1), DateNullable.NullInstance(),
    EncodeDate(2024, 1, 1), EncodeDate(2024, 1, 1), saAtivo, nil);
  Operacao.CAtivSN := StringNullable.NullInstance;
  Operacao.OperacaoInternaDescricao := 'Venda de mercadorias';
  FOperacoesRepo.LimparCandidatos;
  FOperacoesRepo.AdicionarCandidato(Operacao);

  Input := ResolverTributosRtcItemInput.Create(
    DocumentoNfce(1, EncodeDate(2027, 2, 15)),
    'OPINT-1',
    ResolverTributosRtcItemDadosInput.Create(1, '00000001', '',
      BaseCalculoIbsCbsModel.Create(2027, 1000, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0),
      CurrencyNullable.Create(1), 'UN', tctManual,
      StringNullable.Create('REGRA-1'), StringNullable.NullInstance, False,
      'CTX-1', nil));

  R := FUseCase.Executar(Input);
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.IsTrue(Pos('Venda de mercadorias', R.Validacoes.Validacoes[0].Detalhe) > 0);
    Assert.IsTrue(Pos('01/01/2024', R.Validacoes.Validacoes[0].Detalhe) > 0);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveCalcularRtcRegularFacultativoDeTerceiroSemRegimeDaEmpresa;
var
  R: ResolverTributosRtcItemResult;
  Vigencia: RegimeSimplesEtd;
begin
  Vigencia := NovaVigenciaDeTeste('REG-1', 1, EncodeDate(2026, 1, 1), 0,
    rasIbsCbsNoDAS, trisNaoInformado);
  try
    FRegimesRepo.Semear(Vigencia);
  finally
    Vigencia.Free;
  end;
  Vigencia := NovaVigenciaDeTeste('REG-2', 1, EncodeDate(2026, 1, 1), 0,
    rasAmbosRegulares, trisSnRegimeRegular);
  try
    FRegimesRepo.Semear(Vigencia);
  finally
    Vigencia.Free;
  end;

  R := FUseCase.Executar(ResolverTributosRtcItemInput.Create(
    Documento(3, trisNaoInformado, EncodeDate(2026, 6, 1), False,
      terNormal, tgvNenhum, False), 'OPINT-1', Item));
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.IsTrue(R.Validacoes.IsValid);
    Assert.AreEqual(1, FCalcula.Chamadas);
    Assert.AreEqual(0, FSN.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveCalcularEntradaPropriaComRegimeDaEmpresa;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasCbsNoDASIbsRegular, trisPendenteCrt2);
  SemearAliquotas;

  R := FUseCase.Executar(ResolverTributosRtcItemInput.Create(
    Documento(3, trisPendenteCrt2, EncodeDate(2027, 2, 15), False,
      terNormal, tgvNenhum, True, True), 'OPINT-1', Item));
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.AreEqual(1, FCalcula.Chamadas);
    Assert.AreEqual(1, FSN.Chamadas);
    Assert.AreEqual(3, FSN.UltimaOperacao.Crt.Value);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarSemRtcParaCrt4DeTerceiro;
var
  R: ResolverTributosRtcItemResult;
begin
  R := FUseCase.Executar(ResolverTributosRtcItemInput.Create(
    Documento(4, trisNaoInformado, EncodeDate(2027, 2, 15), False,
      terNormal, tgvNenhum, False), 'OPINT-1', Item));
  try
    Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual(0, FCalcula.Chamadas);
    Assert.AreEqual(0, FSN.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

// Terceiro em Nenhuma

procedure TTestResolverTributosRtcItemUseCase.DevePreservarNenhumaDeTerceiroEmComplemento;
var
  R: ResolverTributosRtcItemResult;
  Anterior: TributoDFeContextEtd;
begin
  Anterior := Contexto(tctNenhuma);
  try
    R := ExecutarItem(Documento(3, trisNaoInformado, EncodeDate(2027, 2, 15), False,
        terComplemento, tgvNenhum, False, True),
      'OPINT-1', ItemComRegistro(tctNenhuma, Anterior));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.IsTrue(R.Tributos.IsEqualTo(Anterior));
      Assert.AreEqual(0, FCalcula.Chamadas);
      Assert.AreEqual(0, FCstRepo.CallCount);
    finally
      R.Tributos.Free;
    end;
  finally
    Anterior.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DevePreservarNenhumaDeTerceiroAntesDoMarco;
var
  R: ResolverTributosRtcItemResult;
  Anterior: TributoDFeContextEtd;
begin
  Anterior := Contexto(tctNenhuma);
  try
    R := ExecutarItem(DocumentoTerceiro(3, trisNaoInformado, EncodeDate(2025, 6, 1)),
      'OPINT-1', ItemComRegistro(tctNenhuma, Anterior));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.IsTrue(R.Tributos.IsEqualTo(Anterior));
      Assert.AreEqual(0, FCalcula.Chamadas);
      Assert.AreEqual(0, FCstRepo.CallCount);
    finally
      R.Tributos.Free;
    end;
  finally
    Anterior.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DevePreservarNenhumaDeTerceiroComCrt4;
var
  R: ResolverTributosRtcItemResult;
  Anterior: TributoDFeContextEtd;
begin
  Anterior := Contexto(tctNenhuma);
  try
    R := ExecutarItem(DocumentoTerceiro(4, trisNaoInformado, EncodeDate(2027, 2, 15)),
      'OPINT-1', ItemComRegistro(tctNenhuma, Anterior));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.IsTrue(R.Tributos.IsEqualTo(Anterior));
      Assert.AreEqual(0, FCalcula.Chamadas);
      Assert.AreEqual(0, FCstRepo.CallCount);
    finally
      R.Tributos.Free;
    end;
  finally
    Anterior.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DevePreservarNenhumaDeTerceiroSemOperacaoInterna;
var
  R: ResolverTributosRtcItemResult;
  Anterior: TributoDFeContextEtd;
begin
  Anterior := Contexto(tctNenhuma);
  try
    R := ExecutarItem(DocumentoTerceiro(1, trisNaoInformado, EncodeDate(2027, 2, 15)),
      '', ItemComRegistro(tctNenhuma, Anterior));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.IsTrue(R.Tributos.IsEqualTo(Anterior));
      Assert.AreEqual(0, FCalcula.Chamadas);
      Assert.AreEqual(0, FCstRepo.CallCount);
    finally
      R.Tributos.Free;
    end;
  finally
    Anterior.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DevePreservarNenhumaDeTerceiroComContextoSoIS;
var
  R: ResolverTributosRtcItemResult;
  Anterior: TributoDFeContextEtd;
begin
  Anterior := TributoDFeContextEtd.Create('CTX-ANT', tdfoNotaFiscal,
    TributoDFeImpostoSeletivoEtd.Create('IS-ANT', '000', '000001',
      DoubleNullable.Create(100), DoubleNullable.Create(1),
      DoubleNullable.NullInstance, '', DoubleNullable.NullInstance,
      DoubleNullable.Create(1)), nil);
  try
    R := ExecutarItem(DocumentoTerceiro(3, trisNaoInformado,
      EncodeDate(2027, 2, 15)), 'OPINT-1',
      ItemComRegistro(tctNenhuma, Anterior));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.IsTrue(R.Tributos.IsEqualTo(Anterior));
    finally
      R.Tributos.Free;
    end;
  finally
    Anterior.Free;
  end;
end;

// Devolucao propria

procedure TTestResolverTributosRtcItemUseCase.DevePreservarNenhumaCopiadaEmDevolucaoAntesDoMarco;
var
  R: ResolverTributosRtcItemResult;
  Anterior: TributoDFeContextEtd;
begin
  FMarco.ConfigurarAtivacao(False);
  Anterior := Contexto(tctNenhuma);
  try
    R := ExecutarItem(Documento(1, trisNaoInformado, EncodeDate(2026, 12, 31), False,
        terDevolucao),
      'OPINT-1', ItemComRegistro(tctNenhuma, Anterior));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.IsTrue(R.Tributos.IsEqualTo(Anterior));
      Assert.IsTrue(R.Tributos.IbsCbs.CAtivSN.IsNullOrWhiteSpace);
      Assert.AreEqual(0, FCalcula.Chamadas);
      Assert.AreEqual(0, FCstRepo.CallCount);
    finally
      R.Tributos.Free;
    end;
  finally
    Anterior.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DevePreservarNenhumaCopiadaEmDevolucaoComCrt4;
var
  R: ResolverTributosRtcItemResult;
  Anterior: TributoDFeContextEtd;
begin
  Anterior := Contexto(tctNenhuma);
  try
    R := ExecutarItem(Documento(4, trisNaoInformado, EncodeDate(2027, 2, 15), False,
        terDevolucao),
      'OPINT-1', ItemComRegistro(tctNenhuma, Anterior));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.IsTrue(R.Tributos.IsEqualTo(Anterior));
      Assert.AreEqual(0, FCalcula.Chamadas);
      Assert.AreEqual(0, FCstRepo.CallCount);
    finally
      R.Tributos.Free;
    end;
  finally
    Anterior.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarSemRtcItemSemRegistroEmDevolucao;
var
  R: ResolverTributosRtcItemResult;
begin
  R := ExecutarItem(Documento(1, trisNaoInformado, EncodeDate(2027, 2, 15),
      False, terDevolucao), 'OPINT-1', Item(tctNenhuma));
  try
    Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual(0, FCalcula.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.NaoDeveValidarLinhaEmDevolucao;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;
  FCstRepo.SituacaoToReturn := SituacaoTributariaEtd.NullInstance;
  R := ExecutarItem(Documento(1, trisNaoInformado, EncodeDate(2027, 2, 15),
      False, terDevolucao), 'OPINT-1', Item);
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.IsNotNull(R.Tributos.IbsCbs.TribSN);
    Assert.AreEqual(0, FCstRepo.CallCount);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarValidacaoQuandoMotorFalhaEmItemNovoDeDevolucao;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;
  FCalcula.Resultado.Validacoes.Add('Erro do motor regular');
  R := ExecutarItem(Documento(1, trisNaoInformado, EncodeDate(2027, 2, 15),
      False, terDevolucao), 'OPINT-1', Item);
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
  finally
    R.Tributos.Free;
  end;
end;

// Terceiro calculado

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarRegraNaoEncontradaParaTerceiroSemOperacao;
var
  R: ResolverTributosRtcItemResult;
begin
  R := ExecutarItem(DocumentoTerceiro(3, trisNaoInformado,
      EncodeDate(2027, 2, 15)), '', Item);
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.AreEqual('Regra fiscal do IBS e CBS não encontrada.',
      R.Validacoes.Validacoes[0].Detalhe);
    Assert.IsFalse(FOperacoesRepo.GetByOpInternaGrupoFiscalChamado);
    Assert.AreEqual(0, FCalcula.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.NaoDeveExecutarMotorSimplesParaTerceiro;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearAliquotas;
  R := ExecutarItem(DocumentoTerceiro(1, trisNaoInformado,
      EncodeDate(2027, 2, 15)), 'OPINT-1', Item);
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.AreEqual(1, FCalcula.Chamadas);
    Assert.AreEqual(0, FSN.Chamadas);
    Assert.AreEqual(0, FCstRepo.CallCount);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.NaoDeveValidarAtividadeDeTerceiro;
var
  R: ResolverTributosRtcItemResult;
begin
  R := ExecutarItem(DocumentoTerceiro(1, trisNaoInformado,
      EncodeDate(2027, 2, 15)), 'OPINT-1', Item(tctAutomatica, '05'));
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.AreEqual(0, FAtividade.Chamadas);
    Assert.AreEqual('05', R.Tributos.IbsCbs.CAtivSN.Value);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarSemRtcTerceiroSemRegistroForaDoModelo55;
var
  R: ResolverTributosRtcItemResult;
begin
  R := ExecutarItem(Documento(3, trisNaoInformado, EncodeDate(2027, 2, 15), False,
      terNormal, tgvNenhum, False, True, 1), 'OPINT-1', Item(tctNenhuma));
  try
    Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual(0, FCalcula.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.NaoDeveBuscarAtividadeDeTerceiroForaDoModelo55;
var
  R: ResolverTributosRtcItemResult;
begin
  R := ExecutarItem(Documento(1, trisNaoInformado, EncodeDate(2027, 2, 15), False,
      terNormal, tgvNenhum, False, True, 1), 'OPINT-1', ItemManual(''));
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.IsNull(R.Tributos.IbsCbs.GIbsCbs);
    Assert.IsTrue(R.Tributos.IbsCbs.CAtivSN.IsNullOrWhiteSpace);
    Assert.IsFalse(FOperacoesRepo.GetByOpInternaGrupoFiscalChamado);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveDescartarGIbsCbsEmTerceiroSnPleno;
var
  R: ResolverTributosRtcItemResult;
begin
  R := ExecutarItem(DocumentoTerceiro(1, trisNaoInformado,
      EncodeDate(2027, 2, 15)), 'OPINT-1', Item);
  try
    Assert.AreEqual(Ord(ssdSnPleno), Ord(R.SituacaoSimples));
    Assert.IsNull(R.Tributos.IbsCbs.GIbsCbs);
    Assert.IsNull(R.Tributos.IbsCbs.TribSN);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveZerarCbsEmTerceiroSnSublimite;
var
  R: ResolverTributosRtcItemResult;
begin
  R := ExecutarItem(DocumentoTerceiro(2, trisNaoInformado,
      EncodeDate(2027, 2, 15)), 'OPINT-1', Item);
  try
    Assert.AreEqual(Ord(ssdSnSublimite), Ord(R.SituacaoSimples));
    Assert.IsNotNull(R.Tributos.IbsCbs.GIbsCbs);
    Assert.AreEqual(Double(0), R.Tributos.IbsCbs.GIbsCbs.PCbs);
    Assert.AreEqual(Double(0), R.Tributos.IbsCbs.GIbsCbs.VCbs);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveManterTribSNECAtivSNPreservadosDeTerceiro;
var
  R: ResolverTributosRtcItemResult;
  Anterior: TributoDFeContextEtd;
begin
  Anterior := Contexto(tctAutomatica);
  try
    Anterior.IbsCbs.CAtivSN := StringNullable.Create('02');
    Anterior.IbsCbs.TribSN := TributoDFeTribSNIbsCbsEtd.Create('SN-ANT',
      DoubleNullable.Create(1.2), DoubleNullable.Create(12), 2.5, 25);

    R := ExecutarItem(DocumentoTerceiro(1, trisNaoInformado,
      EncodeDate(2027, 2, 15)), 'OPINT-1',
      ItemComRegistro(tctAutomatica, Anterior));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.AreEqual('02', R.Tributos.IbsCbs.CAtivSN.Value);
      Assert.IsTrue(R.Tributos.IbsCbs.TribSN.IsEqualTo(Anterior.IbsCbs.TribSN));
      Assert.IsTrue(R.Tributos.IbsCbs.TribSN <> Anterior.IbsCbs.TribSN);
    finally
      R.Tributos.Free;
    end;
  finally
    Anterior.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarSemRtcParaTerceiroCrt1Em2026;
var
  R: ResolverTributosRtcItemResult;
begin
  R := ExecutarItem(DocumentoTerceiro(1, trisNaoInformado,
      EncodeDate(2026, 6, 1)), 'OPINT-1', Item);
  try
    Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual(0, FCalcula.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

// Item sem tipo de regra: a existencia do tributo e resolvida antes do tipo padrao

procedure TTestResolverTributosRtcItemUseCase.ItemSemTipoDeTerceiroDeveCalcularSoNaInclusaoComOperacao;
var
  Doc: ResolverTributosRtcDocumentoInput;
begin
  Doc := DocumentoTerceiro(3, trisNaoInformado, EncodeDate(2026, 6, 1));
  ConferirItemSemTipoRegra(Doc, 'OPINT-1', True, ssdRegimeNormal, True);
  ConferirItemSemTipoRegra(Doc, '', True, ssdRegimeNormal, False);
  ConferirItemSemTipoRegra(Doc, 'OPINT-1', False, ssdRegimeNormal, False);
  ConferirItemSemTipoRegra(Doc, '', False, ssdRegimeNormal, False);
end;

procedure TTestResolverTributosRtcItemUseCase.ItemSemTipoDeTerceiroSemCrtNaoDeveBloquearSemOperacao;
begin
  ConferirItemSemTipoRegra(DocumentoTerceiro(0, trisNaoInformado,
    EncodeDate(2026, 6, 1)), '', True, ssdRegimeNormal, False);
end;

procedure TTestResolverTributosRtcItemUseCase.ItemSemTipoDeTerceiroNaoDeveCalcularQuandoTributoNaoExiste;
begin
  ConferirItemSemTipoRegra(DocumentoTerceiro(1, trisNaoInformado,
    EncodeDate(2026, 6, 1)), 'OPINT-1', True, ssdSemRtc, False);
  ConferirItemSemTipoRegra(DocumentoTerceiro(4, trisNaoInformado,
    EncodeDate(2027, 2, 15)), 'OPINT-1', True, ssdSemRtc, False);
  ConferirItemSemTipoRegra(DocumentoTerceiro(3, trisNaoInformado,
    EncodeDate(2025, 12, 31)), 'OPINT-1', True, ssdSemRtc, False);
end;

procedure TTestResolverTributosRtcItemUseCase.ItemSemTipoDeEmissaoPropriaDeveSeguirAExistenciaDoTributo;
begin
  ConferirItemSemTipoRegra(Documento(3, trisNaoInformado, EncodeDate(2026, 6, 1)),
    'OPINT-1', False, ssdRegimeNormal, True);
  ConferirItemSemTipoRegra(Documento(1, trisNaoInformado, EncodeDate(2026, 6, 1)),
    'OPINT-1', True, ssdSemRtc, False);
end;

procedure TTestResolverTributosRtcItemUseCase.ItemSemTipoEmDevolucaoPropriaDeveCalcularSoNaInclusao;
var
  Doc: ResolverTributosRtcDocumentoInput;
begin
  Doc := Documento(3, trisNaoInformado, EncodeDate(2026, 6, 1), False, terDevolucao);
  ConferirItemSemTipoRegra(Doc, 'OPINT-1', True, ssdRegimeNormal, True);
  ConferirItemSemTipoRegra(Doc, 'OPINT-1', False, ssdRegimeNormal, False);
end;

procedure TTestResolverTributosRtcItemUseCase.ItemSemTipoDeTerceiroDevePreservarContextoSoIS;
var
  R: ResolverTributosRtcItemResult;
  Anterior: TributoDFeContextEtd;
begin
  Anterior := TributoDFeContextEtd.Create('CTX-ANT', tdfoNotaFiscal,
    TributoDFeImpostoSeletivoEtd.Create('IS-ANT', '000', '000001',
      DoubleNullable.Create(100), DoubleNullable.Create(1),
      DoubleNullable.NullInstance, '', DoubleNullable.NullInstance,
      DoubleNullable.Create(1)), nil);
  try
    R := ExecutarItem(DocumentoTerceiro(1, trisNaoInformado,
        EncodeDate(2026, 6, 1)), 'OPINT-1', ItemSemTipoRegra(False, Anterior));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.IsTrue(R.Tributos.IsEqualTo(Anterior));
      Assert.AreEqual(0, FCalcula.Chamadas);
    finally
      R.Tributos.Free;
    end;
  finally
    Anterior.Free;
  end;
end;

// Validador da emissao propria

procedure TTestResolverTributosRtcItemUseCase.DeveBloquearPropriaQuandoFaltarGrupoDaLinha;
var
  R: ResolverTributosRtcItemResult;
begin
  FCalcula.Resultado.Free;
  FCalcula.Resultado := CriarRocSemGrupos(0);
  R := Executar(3, trisNaoInformado, EncodeDate(2027, 2, 15));
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual('Item 1: falta o grupo gIBSCBS exigido pelo CST 000.',
      R.Validacoes.Validacoes[0].Detalhe);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveBloquearCstNaoEncontrado;
var
  R: ResolverTributosRtcItemResult;
begin
  FCstRepo.SituacaoToReturn := SituacaoTributariaEtd.NullInstance;
  R := Executar(3, trisNaoInformado, EncodeDate(2027, 2, 15));
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual(
      'Item 1: CST 000 do IBS/CBS não encontrado na tabela vigente em 15/02/2027.',
      R.Validacoes.Validacoes[0].Detalhe);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DevePassarLinhaCompleta;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;
  R := Executar(1, trisNaoInformado, EncodeDate(2027, 2, 15));
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.IsTrue(R.Validacoes.IsValid);
    Assert.AreEqual(1, FCstRepo.CallCount);
    Assert.AreEqual('000', FCstRepo.LastCst);
    Assert.AreEqual(Ord(tbtCBS), Ord(FCstRepo.LastTributo));
    Assert.AreEqual(EncodeDate(2027, 2, 15), FCstRepo.LastData);
  finally
    R.Tributos.Free;
  end;
end;

// Regra manual na NF-e

procedure TTestResolverTributosRtcItemUseCase.NaoDeveBuscarCAtivSNPelaOperacaoEmManual;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;
  R := ExecutarItem(Documento(1, trisNaoInformado, EncodeDate(2027, 2, 15)),
      'OPINT-1', ItemManual('02'));
  try
    Assert.IsFalse(FOperacoesRepo.GetByOpInternaGrupoFiscalChamado);
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsTrue(Pos('02 não está vigente',
      R.Validacoes.Validacoes[0].Detalhe) > 0);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveExigirCAtivSNDoItemEmManual;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;
  R := ExecutarItem(Documento(1, trisNaoInformado, EncodeDate(2027, 2, 15)),
      'OPINT-1', ItemManual(''));
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual(
      'Informe a atividade do Simples Nacional (cAtivSN) do item.',
      R.Validacoes.Validacoes[0].Detalhe);
    Assert.IsFalse(FOperacoesRepo.GetByOpInternaGrupoFiscalChamado);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveCalcularManualComCAtivSNDoItemSemBuscarOperacao;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;
  R := ExecutarItem(Documento(1, trisNaoInformado, EncodeDate(2027, 2, 15)),
      'OPINT-1', ItemManual('01'));
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.IsTrue(R.Validacoes.IsValid);
    Assert.AreEqual('01', R.Tributos.IbsCbs.CAtivSN.Value);
    Assert.IsFalse(FOperacoesRepo.GetByOpInternaGrupoFiscalChamado);
  finally
    R.Tributos.Free;
  end;
end;

// Regressao da NFC-e (sempre emissao propria)

procedure TTestResolverTributosRtcItemUseCase.NfceNaoDeveConsultarRepositorioDeCst;
var
  R: ResolverTributosRtcItemResult;
begin
  FCstRepo.SituacaoToReturn := SituacaoTributariaEtd.NullInstance;
  FCalcula.Resultado.Free;
  FCalcula.Resultado := CriarRocSemGrupos(0);
  R := ExecutarItem(DocumentoNfce(3, EncodeDate(2027, 2, 15)), 'OPINT-1', Item);
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.IsTrue(R.Validacoes.IsValid);
    Assert.AreEqual(0, FCstRepo.CallCount);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveCalcularNfceComplementarProprioCrt3Em2026;
var
  R: ResolverTributosRtcItemResult;
begin
  R := ExecutarItem(DocumentoNfce(3, EncodeDate(2026, 6, 1),
      terNfceComplementar), 'OPINT-1', Item);
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.IsTrue(R.Validacoes.IsValid);
    Assert.IsNotNull(R.Tributos);
    Assert.AreEqual(1, FCalcula.Chamadas);
    Assert.AreEqual(0, FSN.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarSemRtcEmNfceComplementarCrt1ECrt2AntesDe2027;
var
  R: ResolverTributosRtcItemResult;
begin
  R := ExecutarItem(DocumentoNfce(1, EncodeDate(2026, 6, 1),
      terNfceComplementar), 'OPINT-1', Item);
  try
    Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual(0, FCalcula.Chamadas);
    Assert.AreEqual(0, FSN.Chamadas);
  finally
    R.Tributos.Free;
  end;

  R := ExecutarItem(DocumentoNfce(2, EncodeDate(2026, 6, 1),
      terNfceComplementar), 'OPINT-1', Item);
  try
    Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual(0, FCalcula.Chamadas);
    Assert.AreEqual(0, FSN.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarValidacoesEmNfceComplementarSemRegraAplicavel;
var
  R: ResolverTributosRtcItemResult;
begin
  FOperacoesRepo.LimparCandidatos;

  R := ExecutarItem(DocumentoNfce(3, EncodeDate(2026, 6, 1),
      terNfceComplementar), 'OPINT-1', Item);
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.IsFalse(R.Validacoes.IsValid);
    Assert.AreEqual(0, FCalcula.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveCalcularNfceComplementarComCstSemExigenciaDeGIbsCbs;
var
  R: ResolverTributosRtcItemResult;
begin
  FCstRepo.SituacaoToReturn := SituacaoCst('410', False, False);
  FCalcula.Resultado.Free;
  FCalcula.Resultado := CriarRocSemGrupos(410);

  R := ExecutarItem(DocumentoNfce(3, EncodeDate(2026, 6, 1),
      terNfceComplementar), 'OPINT-1', Item);
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.IsTrue(R.Validacoes.IsValid);
    Assert.IsNotNull(R.Tributos);
    Assert.IsNull(R.Tributos.IbsCbs.GIbsCbs);
    Assert.IsNull(R.Tributos.IbsCbs.TribSN);
    Assert.AreEqual('410', R.Tributos.IbsCbs.Cst);
    Assert.AreEqual(1, FCalcula.Chamadas);
    Assert.AreEqual(0, FSN.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.NfceDeveManterSituacaoESaidaDaPropriaAutomatica;
var
  R: ResolverTributosRtcItemResult;
begin
  SemearRegime(rasIbsCbsNoDAS, trisNaoInformado);
  SemearAliquotas;
  FCstRepo.SituacaoToReturn := SituacaoTributariaEtd.NullInstance;
  R := ExecutarItem(DocumentoNfce(1, EncodeDate(2027, 2, 15)), 'OPINT-1', Item);
  try
    Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
    Assert.AreEqual(Ord(ssdSnPleno), Ord(R.SituacaoSimples));
    Assert.AreEqual(1, FSN.Chamadas);
    Assert.AreEqual(65, FSN.UltimaOperacao.TpDoc.Value);
    Assert.IsNull(R.Tributos.IbsCbs.GIbsCbs);
    Assert.IsNotNull(R.Tributos.IbsCbs.TribSN);
    Assert.AreEqual('01', R.Tributos.IbsCbs.CAtivSN.Value);
    Assert.AreEqual(0, FCstRepo.CallCount);
  finally
    R.Tributos.Free;
  end;
end;

// Validador da emissao propria em Nenhuma

procedure TTestResolverTributosRtcItemUseCase.DeveBloquearNenhumaComCbsRegularNaPropria;
var
  R: ResolverTributosRtcItemResult;
  Anterior: TributoDFeContextEtd;
begin
  SemearRegime(rasCbsNoDASIbsRegular, trisNaoInformado);
  Anterior := ContextoNenhumaComCbs(9.25);
  try
    R := ExecutarItem(Documento(2, trisNaoInformado, EncodeDate(2027, 2, 15)),
      'OPINT-1', ItemComRegistro(tctNenhuma, Anterior));
    try
      Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
      Assert.IsNull(R.Tributos);
      Assert.AreEqual('Item 1: a CBS regular deve ter alíquota zerada.',
        R.Validacoes.Validacoes[0].Detalhe);
      Assert.AreEqual(Double(9.25), Anterior.IbsCbs.GIbsCbs.PCbs);
      Assert.AreEqual('01', Anterior.IbsCbs.CAtivSN.Value);
      Assert.AreEqual('CTX-ANT', Anterior.Id);
      Assert.AreEqual(1, FCstRepo.CallCount);
      Assert.AreEqual(0, FCalcula.Chamadas);
      Assert.AreEqual(0, FSN.Chamadas);
    finally
      R.Tributos.Free;
    end;
  finally
    Anterior.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.NaoDeveValidarNenhumaEmDevolucao;
var
  R: ResolverTributosRtcItemResult;
  Anterior: TributoDFeContextEtd;
begin
  Anterior := ContextoNenhumaComCbs(9.25);
  try
    R := ExecutarItem(Documento(2, trisNaoInformado, EncodeDate(2027, 2, 15),
      False, terDevolucao), 'OPINT-1',
      ItemComRegistro(tctNenhuma, Anterior));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.IsTrue(R.Tributos.IsEqualTo(Anterior));
      Assert.AreEqual(0, FCstRepo.CallCount);
      Assert.AreEqual(0, FCalcula.Chamadas);
    finally
      R.Tributos.Free;
    end;
  finally
    Anterior.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.NaoDeveValidarNenhumaDeTerceiro;
var
  R: ResolverTributosRtcItemResult;
  Anterior: TributoDFeContextEtd;
begin
  Anterior := ContextoNenhumaComCbs(9.25);
  try
    R := ExecutarItem(DocumentoTerceiro(2, trisNaoInformado,
      EncodeDate(2027, 2, 15)), 'OPINT-1',
      ItemComRegistro(tctNenhuma, Anterior));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.IsTrue(R.Tributos.IsEqualTo(Anterior));
      Assert.AreEqual(0, FCstRepo.CallCount);
      Assert.AreEqual(0, FCalcula.Chamadas);
    finally
      R.Tributos.Free;
    end;
  finally
    Anterior.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.NfceNaoDeveValidarNenhuma;
var
  R: ResolverTributosRtcItemResult;
  Anterior: TributoDFeContextEtd;
begin
  Anterior := ContextoNenhumaComCbs(9.25);
  try
    R := ExecutarItem(DocumentoNfce(1, EncodeDate(2027, 2, 15)), 'OPINT-1',
      ItemComRegistro(tctNenhuma, Anterior));
    try
      Assert.AreEqual(Ord(rtrTributos), Ord(R.Situacao));
      Assert.IsTrue(R.Tributos.IsEqualTo(Anterior));
      Assert.AreEqual(0, FCstRepo.CallCount);
      Assert.AreEqual(0, FCalcula.Chamadas);
    finally
      R.Tributos.Free;
    end;
  finally
    Anterior.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.NaoDeveValidarNenhumaSemRegistroNaPropria;
var
  R: ResolverTributosRtcItemResult;
begin
  R := ExecutarItem(Documento(2, trisNaoInformado, EncodeDate(2027, 2, 15)),
    'OPINT-1', Item(tctNenhuma));
  try
    Assert.AreEqual(Ord(rtrSemRtc), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.AreEqual(0, FCstRepo.CallCount);
    Assert.AreEqual(0, FCalcula.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemUseCase.DeveRetornarValidacaoQuandoAliquotasNominaisLancarErroDeNegocio;
var
  R: ResolverTributosRtcItemResult;
begin
  FAliquotasNominais.ConfigurarErroValidacao(
    'A alíquota nominal de CBS cadastrada pelo usuário está pendente de revisão.');

  R := Executar(3, trisNaoInformado, EncodeDate(2027, 2, 15));
  try
    Assert.AreEqual(Ord(rtrValidacoes), Ord(R.Situacao));
    Assert.IsNull(R.Tributos);
    Assert.IsFalse(R.Validacoes.IsValid);
    Assert.AreEqual(
      'A alíquota nominal de CBS cadastrada pelo usuário está pendente de revisão.',
      R.Validacoes.Validacoes[0].Detalhe);
    Assert.AreEqual(1, FAliquotasNominais.Chamadas);
    Assert.AreEqual(EncodeDate(2027, 2, 15), FAliquotasNominais.UltimoInput.DataHoraEmissao);
    Assert.AreEqual('SP', FAliquotasNominais.UltimoInput.UF);
    Assert.AreEqual(3550308, FAliquotasNominais.UltimoInput.CodigoMunIbge);
    Assert.AreEqual('000', FAliquotasNominais.UltimoInput.Cst);
    Assert.AreEqual(0, FCalcula.Chamadas);
  finally
    R.Tributos.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestResolverTributosRtcItemUseCase);

end.
