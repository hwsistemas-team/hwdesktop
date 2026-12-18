unit Test_AjustarRetencaoPisCofinsNFSeService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  NFSeEtdUnit,
  NFSeModelUnit,
  NFSeSubstEtdUnit,
  NFSeTypesUnit,
  StringNullableUnit,
  IntegerNullableUnit,
  CurrencyNullableUnit,
  DateAndTimeNullableUnit,
  TipoComunsUnit,
  TributoDFeContextEtdUnit,
  TributoDFeOrigemEnumUnit,
  DecisaoCortePisCofinsTypesUnit,
  IDecisaoCortePisCofinsServiceUnit,
  IAplicarRegrasTributosNFSeServiceUnit,
  AplicarRegrasTributosNFSeServiceUnit,
  CalculoRetenFederalResultUnit,
  CalculoPisCofinsResultUnit,
  TipoRetencaoFederalPJEnumUnit,
  FakeDecisaoCortePisCofinsServiceUnit,
  IAjustarRetencaoPisCofinsNFSeServiceUnit,
  AjustarRetencaoPisCofinsNFSeServiceUnit;

type
  TAplicarRegrasTributosSpy = class(TInterfacedObject, IAplicarRegrasTributosNFSeService)
  private
    FInterna: IAplicarRegrasTributosNFSeService;
    FRetencoesChamadas: Integer;
    FUltimoCalculo: CalculoRetenFederalResult;
    FUltimoIsSimplesNacional: Boolean;
    FUltimasRetencoes: TipoRetencaoFederalPJEnumSet;
  public
    constructor Create(AInterna: IAplicarRegrasTributosNFSeService);
    function AplicarRetencoesFederais(
      const Calculo: CalculoRetenFederalResult;
      IsSimplesNacional: Boolean;
      Retencoes: TipoRetencaoFederalPJEnumSet
    ): CalculoRetenFederalResult;
    function AplicarPisCofins(
      const Calculo: CalculoPisCofinsResult;
      IsSimplesNacional: Boolean
    ): CalculoPisCofinsResult;
    function ObterTipoRetencaoPC(const Calculo: CalculoRetenFederalResult): TipoRetencaoPisCofinsEnum;

    property RetencoesChamadas: Integer read FRetencoesChamadas;
    property UltimoCalculo: CalculoRetenFederalResult read FUltimoCalculo;
    property UltimoIsSimplesNacional: Boolean read FUltimoIsSimplesNacional;
    property UltimasRetencoes: TipoRetencaoFederalPJEnumSet read FUltimasRetencoes;
  end;

  [TestFixture]
  TTestAjustarRetencaoPisCofinsNFSeService = class
  private
    FDecisaoFake: TFakeDecisaoCortePisCofinsService;
    FDecisao: IDecisaoCortePisCofinsService;
    FAplicarSpy: TAplicarRegrasTributosSpy;
    FAplicar: IAplicarRegrasTributosNFSeService;
    FServico: IAjustarRetencaoPisCofinsNFSeService;
    FNFSe: NFSeEtd;
    FModelo: NFSeModel;

    function CriarNFSe: NFSeEtd;
    procedure ConfigurarRetencoes(
      const AVRetPis, AVRetCofins, AVRetCsll, AVRetIrrf, AVRetCP: Currency;
      const ATipo: TipoRetencaoPisCofinsEnum
    );
    procedure AssertMoeda(const AEsperado, AAtual: Currency; const AMensagem: string);
    procedure AssertDecididoComDataAtual(const ADataAntes, ADataDepois: TDate);
    procedure AssertRetencaoPisCofinsZerada;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveDecidirUmaVezComDataAtualIndicioZeroEOrigemDaEmissao;

    [Test]
    procedure DeveRemoverPisECofinsQuandoDecisaoExtinta;

    [Test]
    procedure DeveAjustarTotaisPorDiferencaSemFicarNegativo;

    [Test]
    procedure NaoDeveTocarTotaisNulos;

    [Test]
    procedure DeveZerarCsllDispensadaPeloPisoERemoverPisECofins;

    [Test]
    procedure DeveZerarCsllNoLimiteExatoDeDezReais;

    [Test]
    procedure DeveManterCsllAcimaDeDezReaisPorUmCentavo;

    [Test]
    procedure DeveManterCsllAcimaDeDezReais;

    [Test]
    procedure DevePreservarIrrfECpGravadosAbaixoDeDezReais;

    [Test]
    procedure NaoDeveChamarPisoQuandoNaoHaCsllGravada;

    [Test]
    procedure DeveRemoverSomentePisRetido;

    [Test]
    procedure DeveRemoverSomenteCofinsRetida;

    [Test]
    procedure DeveAjustarTipoSemDeltaQuandoTipoIndicaRetencaoMasValoresSaoNulos;

    [Test]
    procedure NaoDeveAlterarNotaComApenasCsllRetidaComTipo8;

    [Test]
    procedure DeveRecomporTipoPara8QuandoHaCsllRetidaComTipoDePisCofins;

    [Test]
    procedure NaoDeveAlterarNotaSemRetencaoComTipo0;

    [Test]
    procedure DeveSerIdempotenteQuandoPisoZeraCsll;

    [Test]
    procedure DeveSerIdempotenteQuandoCsllPermanece;

    [Test]
    procedure DevePreservarCamposForaDoEscopo;

    [Test]
    procedure DeveAjustarNotaRejeitada;

    [Test]
    procedure DeveAjustarRascunhoDeSubstituicaoUsandoDataAtualSemIndicio;

    [Test]
    procedure DeveIgnorarNotaForaDeDigitacao;

    [Test]
    procedure DeveIgnorarNaturezaNaoWS;

    [Test]
    procedure NaoDeveAlterarQuandoDecisaoNaoExtinta;
  end;

implementation

const
  NFSE_ID = 'NFSE-AJUSTE-RETENCAO';
  EMPRESA_ID = 1;
  ORIGEM_RETENCAO_EMISSAO =
    'Data atual (retenção de PIS/Cofins no momento da emissão)';

{ TAplicarRegrasTributosSpy }

constructor TAplicarRegrasTributosSpy.Create(AInterna: IAplicarRegrasTributosNFSeService);
begin
  inherited Create;
  FInterna := AInterna;
end;

function TAplicarRegrasTributosSpy.AplicarRetencoesFederais(
  const Calculo: CalculoRetenFederalResult;
  IsSimplesNacional: Boolean;
  Retencoes: TipoRetencaoFederalPJEnumSet
): CalculoRetenFederalResult;
begin
  Inc(FRetencoesChamadas);
  FUltimoCalculo := Calculo;
  FUltimoIsSimplesNacional := IsSimplesNacional;
  FUltimasRetencoes := Retencoes;
  Result := FInterna.AplicarRetencoesFederais(Calculo, IsSimplesNacional, Retencoes);
end;

function TAplicarRegrasTributosSpy.AplicarPisCofins(
  const Calculo: CalculoPisCofinsResult;
  IsSimplesNacional: Boolean
): CalculoPisCofinsResult;
begin
  raise Exception.Create('Unexpected call to TAplicarRegrasTributosSpy.AplicarPisCofins');
end;

function TAplicarRegrasTributosSpy.ObterTipoRetencaoPC(
  const Calculo: CalculoRetenFederalResult
): TipoRetencaoPisCofinsEnum;
begin
  raise Exception.Create('Unexpected call to TAplicarRegrasTributosSpy.ObterTipoRetencaoPC');
end;

{ TTestAjustarRetencaoPisCofinsNFSeService }

function TTestAjustarRetencaoPisCofinsNFSeService.CriarNFSe: NFSeEtd;
begin
  Result := NFSeEtd.Create();
  Result.Id := NFSE_ID;
  Result.CodEmpresa := EMPRESA_ID;
  Result.Situacao := sdpsRascunho;
  Result.NaturezaEmissao := nemtPrestadorWS;
  Result.LayoutNFSe := lytNacionalSemIbsCbs;
  Result.DCompet := DateNullable.Create(EncodeDate(2026, 12, 15));
  Result.DhEmi := DateTimeNullable.Create(EncodeDate(2026, 12, 15));
  Result.VServ := CurrencyNullable.Create(100);
  Result.VDescIncond := CurrencyNullable.Create(0);
  Result.TribIssQn := tiOperacaoTributavel;
  Result.TpRetIssQn := trNaoRetido;
  Result.IssPAliq := CurrencyNullable.Create(2);
  Result.IssVBC := CurrencyNullable.Create(100);
  Result.VIss := CurrencyNullable.Create(2);
  Result.VLiq := CurrencyNullable.Create(100);
  Result.VTotNf := CurrencyNullable.Create(100);
  Result.VTotalRet := CurrencyNullable.Create(0);
  Result.PCCst := StringNullable.Create('01');
  Result.PCVBcPisCofins := CurrencyNullable.Create(100);
  Result.PCPAliqPis := CurrencyNullable.Create(0.65);
  Result.PCPAliqCofins := CurrencyNullable.Create(3);
  Result.PCVPis := CurrencyNullable.Create(3);
  Result.PCVCofins := CurrencyNullable.Create(14);
  Result.PCCorteSit := sccNenhuma;
  Result.PTotTribFed := CurrencyNullable.Create(1);
  Result.PTotTribEst := CurrencyNullable.Create(2);
  Result.PTotTribMun := CurrencyNullable.Create(3);
  Result.PTotTribSN := CurrencyNullable.Create(4);
  Result.IndTotTrib := ynYes;
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.ConfigurarRetencoes(
  const AVRetPis, AVRetCofins, AVRetCsll, AVRetIrrf, AVRetCP: Currency;
  const ATipo: TipoRetencaoPisCofinsEnum
);
begin
  FNFSe.VRetPis := CurrencyNullable.CreateOrNull(AVRetPis);
  FNFSe.VRetCofins := CurrencyNullable.CreateOrNull(AVRetCofins);
  FNFSe.VRetCsll := CurrencyNullable.CreateOrNull(AVRetCsll);
  FNFSe.VRetIrrf := CurrencyNullable.CreateOrNull(AVRetIrrf);
  FNFSe.VRetCP := CurrencyNullable.CreateOrNull(AVRetCP);
  FNFSe.TpRetPisCofins := ATipo;
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.AssertMoeda(
  const AEsperado, AAtual: Currency; const AMensagem: string);
begin
  Assert.IsTrue(AEsperado = AAtual,
    AMensagem + ': esperado ' + CurrToStr(AEsperado) + ' e obtido ' + CurrToStr(AAtual));
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.AssertDecididoComDataAtual(
  const ADataAntes, ADataDepois: TDate);
begin
  Assert.IsTrue(
    (FDecisaoFake.UltimaDataFatoGerador = ADataAntes) or
    (FDecisaoFake.UltimaDataFatoGerador = ADataDepois),
    'Data registrada deve ser a data atual observada antes ou depois de Executar'
  );
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.AssertRetencaoPisCofinsZerada;
begin
  Assert.IsTrue(FNFSe.VRetPis.IsNull);
  Assert.IsTrue(FNFSe.VRetCofins.IsNull);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.Setup;
begin
  FDecisaoFake := TFakeDecisaoCortePisCofinsService.Create;
  FDecisaoFake.ConfigurarSituacao(scpExtinto);
  FDecisao := FDecisaoFake;
  FAplicarSpy := TAplicarRegrasTributosSpy.Create(AplicarRegrasTributosNFSeService.Create);
  FAplicar := FAplicarSpy;
  FServico := AjustarRetencaoPisCofinsNFSeService.Create(FDecisao, FAplicar);
  FNFSe := CriarNFSe;
  FModelo := NFSeModel.Create(FNFSe, TributoDFeContextEtd.Create(NFSE_ID, tdfoNFSe, nil, nil));
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.TearDown;
begin
  FServico := nil;
  FAplicar := nil;
  FAplicarSpy := nil;
  FDecisao := nil;
  FDecisaoFake := nil;
  FreeAndNil(FModelo);
  FNFSe := nil;
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveDecidirUmaVezComDataAtualIndicioZeroEOrigemDaEmissao;
var
  DataAntes, DataDepois: TDate;
begin
  ConfigurarRetencoes(15, 0, 0, 0, 0, trPisRetidoCofinsCsllNaoRetido);
  DataAntes := Date;

  Assert.IsTrue(FServico.Executar(FNFSe));

  DataDepois := Date;
  Assert.AreEqual(1, FDecisaoFake.Chamadas);
  AssertDecididoComDataAtual(DataAntes, DataDepois);
  Assert.AreEqual(ORIGEM_RETENCAO_EMISSAO, FDecisaoFake.UltimaOrigemData);
  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = 0);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveRemoverPisECofinsQuandoDecisaoExtinta;
begin
  ConfigurarRetencoes(6, 3, 0, 0, 0, trpiscofinsRetidocsllNaoRetido);
  FNFSe.VTotalRet := CurrencyNullable.Create(9);

  Assert.IsTrue(FServico.Executar(FNFSe));

  AssertRetencaoPisCofinsZerada;
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpiscofinscsllNaoRetido);
  AssertMoeda(109, FNFSe.VLiq.Value, 'Valor liquido');
  AssertMoeda(109, FNFSe.VTotNf.Value, 'Valor total da NF');
  Assert.IsTrue(FNFSe.VTotalRet.IsNullOrZero);
  Assert.AreEqual(0, FAplicarSpy.RetencoesChamadas);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveAjustarTotaisPorDiferencaSemFicarNegativo;
begin
  ConfigurarRetencoes(10, 0, 0, 0, 0, trPisRetidoCofinsCsllNaoRetido);
  FNFSe.VLiq := CurrencyNullable.Create(100);
  FNFSe.VTotNf := CurrencyNullable.Create(200);
  FNFSe.VTotalRet := CurrencyNullable.Create(5);

  Assert.IsTrue(FServico.Executar(FNFSe));

  AssertMoeda(110, FNFSe.VLiq.Value, 'Valor liquido');
  AssertMoeda(210, FNFSe.VTotNf.Value, 'Valor total da NF');
  Assert.IsTrue(FNFSe.VTotalRet.IsNullOrZero);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.NaoDeveTocarTotaisNulos;
begin
  ConfigurarRetencoes(6, 3, 0, 0, 0, trpiscofinsRetidocsllNaoRetido);
  FNFSe.VLiq := CurrencyNullable.NullInstance;
  FNFSe.VTotNf := CurrencyNullable.NullInstance;
  FNFSe.VTotalRet := CurrencyNullable.NullInstance;

  Assert.IsTrue(FServico.Executar(FNFSe));

  AssertRetencaoPisCofinsZerada;
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpiscofinscsllNaoRetido);
  Assert.IsTrue(FNFSe.VLiq.IsNull);
  Assert.IsTrue(FNFSe.VTotNf.IsNull);
  Assert.IsTrue(FNFSe.VTotalRet.IsNull);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveZerarCsllDispensadaPeloPisoERemoverPisECofins;
begin
  ConfigurarRetencoes(6, 3, 2, 0, 0, trpiscofinscsllRetido);
  FNFSe.VTotalRet := CurrencyNullable.Create(11);

  Assert.IsTrue(FServico.Executar(FNFSe));

  AssertRetencaoPisCofinsZerada;
  Assert.IsTrue(FNFSe.VRetCsll.IsNull);
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpiscofinscsllNaoRetido);
  AssertMoeda(111, FNFSe.VLiq.Value, 'Valor liquido');
  AssertMoeda(111, FNFSe.VTotNf.Value, 'Valor total da NF');
  Assert.IsTrue(FNFSe.VTotalRet.IsNullOrZero);
  Assert.AreEqual(1, FAplicarSpy.RetencoesChamadas);
  AssertMoeda(0, FAplicarSpy.UltimoCalculo.VRetPIS, 'PIS enviado ao piso');
  AssertMoeda(0, FAplicarSpy.UltimoCalculo.VRetCOFINS, 'Cofins enviada ao piso');
  AssertMoeda(0, FAplicarSpy.UltimoCalculo.VRetIRRF, 'IRRF enviado ao piso');
  AssertMoeda(2, FAplicarSpy.UltimoCalculo.VRetCSLL, 'CSLL enviada ao piso');
  AssertMoeda(0, FAplicarSpy.UltimoCalculo.VRetCP, 'CP enviado ao piso');
  Assert.IsFalse(FAplicarSpy.UltimoIsSimplesNacional);
  Assert.IsTrue(FAplicarSpy.UltimasRetencoes = [trfCSLL]);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveZerarCsllNoLimiteExatoDeDezReais;
begin
  ConfigurarRetencoes(1, 1, 10, 0, 0, trpiscofinscsllRetido);
  FNFSe.VTotalRet := CurrencyNullable.Create(12);

  Assert.IsTrue(FServico.Executar(FNFSe));

  AssertRetencaoPisCofinsZerada;
  Assert.IsTrue(FNFSe.VRetCsll.IsNull);
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpiscofinscsllNaoRetido);
  AssertMoeda(112, FNFSe.VLiq.Value, 'Valor liquido');
  AssertMoeda(112, FNFSe.VTotNf.Value, 'Valor total da NF');
  Assert.IsTrue(FNFSe.VTotalRet.IsNullOrZero);
  Assert.AreEqual(1, FAplicarSpy.RetencoesChamadas);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveManterCsllAcimaDeDezReaisPorUmCentavo;
begin
  ConfigurarRetencoes(1, 1, 10.01, 0, 0, trpiscofinscsllRetido);
  FNFSe.VTotalRet := CurrencyNullable.Create(12.01);

  Assert.IsTrue(FServico.Executar(FNFSe));

  AssertRetencaoPisCofinsZerada;
  AssertMoeda(10.01, FNFSe.VRetCsll.Value, 'CSLL preservada');
  Assert.IsTrue(FNFSe.TpRetPisCofins = trCsllRetidoPisCofinsNaoRetido);
  AssertMoeda(102, FNFSe.VLiq.Value, 'Valor liquido');
  AssertMoeda(102, FNFSe.VTotNf.Value, 'Valor total da NF');
  AssertMoeda(10.01, FNFSe.VTotalRet.Value, 'Total de retencoes');
  Assert.AreEqual(1, FAplicarSpy.RetencoesChamadas);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveManterCsllAcimaDeDezReais;
begin
  ConfigurarRetencoes(6, 3, 25, 0, 0, trpiscofinscsllRetido);
  FNFSe.VTotalRet := CurrencyNullable.Create(34);

  Assert.IsTrue(FServico.Executar(FNFSe));

  AssertRetencaoPisCofinsZerada;
  AssertMoeda(25, FNFSe.VRetCsll.Value, 'CSLL preservada');
  Assert.IsTrue(FNFSe.TpRetPisCofins = trCsllRetidoPisCofinsNaoRetido);
  AssertMoeda(109, FNFSe.VLiq.Value, 'Valor liquido');
  AssertMoeda(109, FNFSe.VTotNf.Value, 'Valor total da NF');
  AssertMoeda(25, FNFSe.VTotalRet.Value, 'Total de retencoes');
  Assert.AreEqual(1, FAplicarSpy.RetencoesChamadas);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DevePreservarIrrfECpGravadosAbaixoDeDezReais;
begin
  ConfigurarRetencoes(6, 3, 2, 5, 4, trpiscofinscsllRetido);
  FNFSe.VTotalRet := CurrencyNullable.Create(20);

  Assert.IsTrue(FServico.Executar(FNFSe));

  AssertRetencaoPisCofinsZerada;
  Assert.IsTrue(FNFSe.VRetCsll.IsNull);
  AssertMoeda(5, FNFSe.VRetIrrf.Value, 'IRRF preservado');
  AssertMoeda(4, FNFSe.VRetCP.Value, 'CP preservado');
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpiscofinscsllNaoRetido);
  AssertMoeda(111, FNFSe.VLiq.Value, 'Valor liquido');
  AssertMoeda(111, FNFSe.VTotNf.Value, 'Valor total da NF');
  AssertMoeda(9, FNFSe.VTotalRet.Value, 'Total de retencoes');
  Assert.AreEqual(1, FAplicarSpy.RetencoesChamadas);
  AssertMoeda(2, FAplicarSpy.UltimoCalculo.VRetCSLL, 'CSLL enviada ao piso');
  AssertMoeda(0, FAplicarSpy.UltimoCalculo.VRetIRRF, 'IRRF enviado ao piso');
  AssertMoeda(0, FAplicarSpy.UltimoCalculo.VRetCP, 'CP enviado ao piso');
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.NaoDeveChamarPisoQuandoNaoHaCsllGravada;
begin
  ConfigurarRetencoes(5, 15, 0, 0, 0, trpiscofinsRetidocsllNaoRetido);
  FNFSe.VTotalRet := CurrencyNullable.Create(20);

  Assert.IsTrue(FServico.Executar(FNFSe));

  AssertRetencaoPisCofinsZerada;
  Assert.IsTrue(FNFSe.VRetCsll.IsNull);
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpiscofinscsllNaoRetido);
  AssertMoeda(120, FNFSe.VLiq.Value, 'Valor liquido');
  AssertMoeda(120, FNFSe.VTotNf.Value, 'Valor total da NF');
  Assert.IsTrue(FNFSe.VTotalRet.IsNullOrZero);
  Assert.AreEqual(0, FAplicarSpy.RetencoesChamadas);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveRemoverSomentePisRetido;
begin
  ConfigurarRetencoes(15, 0, 0, 0, 0, trPisRetidoCofinsCsllNaoRetido);
  FNFSe.VTotalRet := CurrencyNullable.Create(15);

  Assert.IsTrue(FServico.Executar(FNFSe));

  AssertRetencaoPisCofinsZerada;
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpiscofinscsllNaoRetido);
  AssertMoeda(115, FNFSe.VLiq.Value, 'Valor liquido');
  AssertMoeda(115, FNFSe.VTotNf.Value, 'Valor total da NF');
  Assert.IsTrue(FNFSe.VTotalRet.IsNullOrZero);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveRemoverSomenteCofinsRetida;
begin
  ConfigurarRetencoes(0, 20, 0, 0, 0, trCofinsRetidoPisCsllNaoRetido);
  FNFSe.VTotalRet := CurrencyNullable.Create(20);

  Assert.IsTrue(FServico.Executar(FNFSe));

  AssertRetencaoPisCofinsZerada;
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpiscofinscsllNaoRetido);
  AssertMoeda(120, FNFSe.VLiq.Value, 'Valor liquido');
  AssertMoeda(120, FNFSe.VTotNf.Value, 'Valor total da NF');
  Assert.IsTrue(FNFSe.VTotalRet.IsNullOrZero);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveAjustarTipoSemDeltaQuandoTipoIndicaRetencaoMasValoresSaoNulos;
begin
  ConfigurarRetencoes(0, 0, 0, 0, 0, trpiscofinscsllRetido);

  Assert.IsTrue(FServico.Executar(FNFSe));

  AssertRetencaoPisCofinsZerada;
  Assert.IsTrue(FNFSe.VRetCsll.IsNull);
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpiscofinscsllNaoRetido);
  AssertMoeda(100, FNFSe.VLiq.Value, 'Valor liquido');
  AssertMoeda(100, FNFSe.VTotNf.Value, 'Valor total da NF');
  AssertMoeda(0, FNFSe.VTotalRet.Value, 'Total de retencoes');
  Assert.AreEqual(0, FAplicarSpy.RetencoesChamadas);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.NaoDeveAlterarNotaComApenasCsllRetidaComTipo8;
begin
  ConfigurarRetencoes(0, 0, 25, 0, 0, trCsllRetidoPisCofinsNaoRetido);
  FNFSe.VTotalRet := CurrencyNullable.Create(25);

  Assert.IsFalse(FServico.Executar(FNFSe));

  AssertMoeda(25, FNFSe.VRetCsll.Value, 'CSLL preservada');
  Assert.IsTrue(FNFSe.TpRetPisCofins = trCsllRetidoPisCofinsNaoRetido);
  AssertMoeda(100, FNFSe.VLiq.Value, 'Valor liquido');
  AssertMoeda(100, FNFSe.VTotNf.Value, 'Valor total da NF');
  AssertMoeda(25, FNFSe.VTotalRet.Value, 'Total de retencoes');
  Assert.AreEqual(1, FDecisaoFake.Chamadas);
  Assert.AreEqual(0, FAplicarSpy.RetencoesChamadas);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveRecomporTipoPara8QuandoHaCsllRetidaComTipoDePisCofins;
begin
  ConfigurarRetencoes(0, 0, 25, 0, 0, trpiscofinscsllRetido);
  FNFSe.VTotalRet := CurrencyNullable.Create(25);

  Assert.IsTrue(FServico.Executar(FNFSe));

  AssertRetencaoPisCofinsZerada;
  AssertMoeda(25, FNFSe.VRetCsll.Value, 'CSLL preservada');
  Assert.IsTrue(FNFSe.TpRetPisCofins = trCsllRetidoPisCofinsNaoRetido);
  AssertMoeda(100, FNFSe.VLiq.Value, 'Valor liquido');
  AssertMoeda(100, FNFSe.VTotNf.Value, 'Valor total da NF');
  AssertMoeda(25, FNFSe.VTotalRet.Value, 'Total de retencoes');
  Assert.AreEqual(1, FAplicarSpy.RetencoesChamadas);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.NaoDeveAlterarNotaSemRetencaoComTipo0;
begin
  ConfigurarRetencoes(0, 0, 0, 0, 0, trpiscofinscsllNaoRetido);

  Assert.IsFalse(FServico.Executar(FNFSe));

  Assert.IsTrue(FNFSe.TpRetPisCofins = trpiscofinscsllNaoRetido);
  AssertMoeda(100, FNFSe.VLiq.Value, 'Valor liquido');
  AssertMoeda(100, FNFSe.VTotNf.Value, 'Valor total da NF');
  Assert.AreEqual(1, FDecisaoFake.Chamadas);
  Assert.AreEqual(0, FAplicarSpy.RetencoesChamadas);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveSerIdempotenteQuandoPisoZeraCsll;
var
  Antes: NFSeEtd;
begin
  ConfigurarRetencoes(6, 3, 2, 0, 0, trpiscofinscsllRetido);
  FNFSe.VTotalRet := CurrencyNullable.Create(11);

  Assert.IsTrue(FServico.Executar(FNFSe));
  Antes := NFSeEtd(FNFSe.Clone());
  try
    Assert.IsFalse(FServico.Executar(FNFSe));
    Assert.IsTrue(FNFSe.IsEqualTo(Antes));
  finally
    Antes.Free();
  end;
  Assert.AreEqual(2, FDecisaoFake.Chamadas);
  Assert.AreEqual(1, FAplicarSpy.RetencoesChamadas);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveSerIdempotenteQuandoCsllPermanece;
var
  Antes: NFSeEtd;
begin
  ConfigurarRetencoes(6, 3, 25, 0, 0, trpiscofinscsllRetido);
  FNFSe.VTotalRet := CurrencyNullable.Create(34);

  Assert.IsTrue(FServico.Executar(FNFSe));
  Assert.IsTrue(FNFSe.TpRetPisCofins = trCsllRetidoPisCofinsNaoRetido);
  Antes := NFSeEtd(FNFSe.Clone());
  try
    Assert.IsFalse(FServico.Executar(FNFSe));
    Assert.IsTrue(FNFSe.IsEqualTo(Antes));
  finally
    Antes.Free();
  end;
  Assert.AreEqual(2, FDecisaoFake.Chamadas);
  Assert.AreEqual(1, FAplicarSpy.RetencoesChamadas);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DevePreservarCamposForaDoEscopo;
var
  TributoReferencia: TributoDFeContextEtd;
begin
  ConfigurarRetencoes(6, 3, 25, 5, 4, trpiscofinscsllRetido);
  FNFSe.TribIssQn := tiOperacaoTributavel;
  FNFSe.TpRetIssQn := trRetidoPeloTomador;
  FNFSe.IssPAliq := CurrencyNullable.Create(2);
  FNFSe.IssVBC := CurrencyNullable.Create(95);
  FNFSe.VIss := CurrencyNullable.Create(1.9);
  FNFSe.PCCst := StringNullable.Create('01');
  FNFSe.PCVBcPisCofins := CurrencyNullable.Create(95);
  FNFSe.PCPAliqPis := CurrencyNullable.Create(0.65);
  FNFSe.PCPAliqCofins := CurrencyNullable.Create(3);
  FNFSe.PCVPis := CurrencyNullable.Create(3);
  FNFSe.PCVCofins := CurrencyNullable.Create(14);
  FNFSe.PCCorteSit := sccPendente;
  FNFSe.PTotTribFed := CurrencyNullable.Create(1.5);
  FNFSe.PTotTribEst := CurrencyNullable.Create(2.5);
  FNFSe.PTotTribMun := CurrencyNullable.Create(3.5);
  FNFSe.PTotTribSN := CurrencyNullable.Create(4.5);
  FNFSe.IndTotTrib := ynYes;
  FNFSe.DCompet := DateNullable.Create(EncodeDate(2026, 12, 15));
  FNFSe.DhEmi := DateTimeNullable.Create(EncodeDate(2026, 12, 16));
  FNFSe.VServ := CurrencyNullable.Create(120);
  FNFSe.VDescIncond := CurrencyNullable.Create(5);
  FNFSe.VLiq := CurrencyNullable.Create(100);
  FNFSe.VTotNf := CurrencyNullable.Create(110);
  FNFSe.VTotalRet := CurrencyNullable.Create(43);

  Assert.IsTrue(FServico.Executar(FNFSe));

  AssertRetencaoPisCofinsZerada;
  AssertMoeda(25, FNFSe.VRetCsll.Value, 'CSLL preservada');
  AssertMoeda(5, FNFSe.VRetIrrf.Value, 'IRRF preservado');
  AssertMoeda(4, FNFSe.VRetCP.Value, 'CP preservado');
  Assert.IsTrue(FNFSe.TpRetPisCofins = trCsllRetidoPisCofinsNaoRetido);
  AssertMoeda(109, FNFSe.VLiq.Value, 'Valor liquido');
  AssertMoeda(119, FNFSe.VTotNf.Value, 'Valor total da NF');
  AssertMoeda(34, FNFSe.VTotalRet.Value, 'Total de retencoes');

  AssertMoeda(2, FNFSe.IssPAliq.Value, 'Aliquota do ISS');
  AssertMoeda(95, FNFSe.IssVBC.Value, 'Base do ISS');
  AssertMoeda(1.9, FNFSe.VIss.Value, 'Valor do ISS');
  Assert.IsTrue(FNFSe.TpRetIssQn = trRetidoPeloTomador);
  Assert.IsTrue(FNFSe.TribIssQn = tiOperacaoTributavel);
  Assert.AreEqual('01', FNFSe.PCCst.Value);
  AssertMoeda(95, FNFSe.PCVBcPisCofins.Value, 'Base propria de PIS/Cofins');
  AssertMoeda(0.65, FNFSe.PCPAliqPis.Value, 'Aliquota propria de PIS');
  AssertMoeda(3, FNFSe.PCPAliqCofins.Value, 'Aliquota propria de Cofins');
  AssertMoeda(3, FNFSe.PCVPis.Value, 'PIS proprio');
  AssertMoeda(14, FNFSe.PCVCofins.Value, 'Cofins propria');
  Assert.IsTrue(FNFSe.PCCorteSit = sccPendente);
  AssertMoeda(1.5, FNFSe.PTotTribFed.Value, 'Tributos aproximados federais');
  AssertMoeda(2.5, FNFSe.PTotTribEst.Value, 'Tributos aproximados estaduais');
  AssertMoeda(3.5, FNFSe.PTotTribMun.Value, 'Tributos aproximados municipais');
  AssertMoeda(4.5, FNFSe.PTotTribSN.Value, 'Tributos aproximados do Simples Nacional');
  Assert.IsTrue(FNFSe.IndTotTrib = ynYes);
  Assert.IsTrue(FNFSe.DCompet.IsEqualTo(DateNullable.Create(EncodeDate(2026, 12, 15))));
  Assert.IsTrue(FNFSe.DhEmi.IsEqualTo(DateTimeNullable.Create(EncodeDate(2026, 12, 16))));
  AssertMoeda(120, FNFSe.VServ.Value, 'Valor do servico');
  AssertMoeda(5, FNFSe.VDescIncond.Value, 'Desconto incondicional');

  TributoReferencia := TributoDFeContextEtd.Create(NFSE_ID, tdfoNFSe, nil, nil);
  try
    Assert.IsTrue(FModelo.Tributo.IsEqualTo(TributoReferencia));
  finally
    TributoReferencia.Free();
  end;
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveAjustarNotaRejeitada;
begin
  FNFSe.Situacao := sdpsRejeicao;
  ConfigurarRetencoes(5, 0, 0, 0, 0, trPisRetidoCofinsCsllNaoRetido);
  FNFSe.VTotalRet := CurrencyNullable.Create(5);

  Assert.IsTrue(FServico.Executar(FNFSe));

  AssertRetencaoPisCofinsZerada;
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpiscofinscsllNaoRetido);
  AssertMoeda(105, FNFSe.VLiq.Value, 'Valor liquido');
  AssertMoeda(105, FNFSe.VTotNf.Value, 'Valor total da NF');
  Assert.IsTrue(FNFSe.VTotalRet.IsNullOrZero);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveAjustarRascunhoDeSubstituicaoUsandoDataAtualSemIndicio;
var
  DataAntes, DataDepois: TDate;
begin
  FNFSe.Substituida := NFSeSubstEtd.Create(
    'subst-1',
    StringNullable.Create('nfse-original'),
    StringNullable.Create('NFS355030821122233300018100001000000000000001'),
    StringNullable.Create('1'),
    StringNullable.Create('Substituicao de nota de 2026'),
    StringNullable.NullInstance,
    IntegerNullable.NullInstance,
    Int64Nullable.NullInstance,
    StringNullable.NullInstance,
    StringNullable.NullInstance);
  FNFSe.DCompet := DateNullable.Create(EncodeDate(2026, 12, 15));
  FNFSe.PCCorteSit := sccNormal2027;
  ConfigurarRetencoes(5, 10, 20, 0, 0, trpiscofinscsllRetido);
  FNFSe.VTotalRet := CurrencyNullable.Create(35);
  DataAntes := Date;

  Assert.IsTrue(FServico.Executar(FNFSe));

  DataDepois := Date;
  AssertRetencaoPisCofinsZerada;
  AssertMoeda(20, FNFSe.VRetCsll.Value, 'CSLL preservada');
  Assert.IsTrue(FNFSe.TpRetPisCofins = trCsllRetidoPisCofinsNaoRetido);
  Assert.IsTrue(FNFSe.PCCorteSit = sccNormal2027);
  Assert.IsTrue(FNFSe.DCompet.IsEqualTo(DateNullable.Create(EncodeDate(2026, 12, 15))));
  Assert.IsNotNull(FNFSe.Substituida);
  Assert.AreEqual('NFS355030821122233300018100001000000000000001', FNFSe.Substituida.Chave.Value);
  Assert.AreEqual(1, FDecisaoFake.Chamadas);
  AssertDecididoComDataAtual(DataAntes, DataDepois);
  Assert.AreEqual(ORIGEM_RETENCAO_EMISSAO, FDecisaoFake.UltimaOrigemData);
  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = 0);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveIgnorarNotaForaDeDigitacao;
var
  Situacoes: array[0..5] of SituacaoNFSeEnum;
  I: Integer;
begin
  ConfigurarRetencoes(5, 10, 20, 0, 0, trpiscofinscsllRetido);
  Situacoes[0] := sdpsExcluido;
  Situacoes[1] := sdpsEmissao;
  Situacoes[2] := sdpsEmProcessamento;
  Situacoes[3] := sdpsAutorizada;
  Situacoes[4] := sdpsCancelada;
  Situacoes[5] := sdpsSubstituida;

  for I := 0 to High(Situacoes) do
  begin
    FNFSe.Situacao := Situacoes[I];
    Assert.IsFalse(FServico.Executar(FNFSe), 'Situacao ' + IntToStr(Ord(Situacoes[I])));
  end;

  AssertMoeda(5, FNFSe.VRetPis.Value, 'PIS mantido');
  AssertMoeda(10, FNFSe.VRetCofins.Value, 'Cofins mantida');
  AssertMoeda(20, FNFSe.VRetCsll.Value, 'CSLL mantida');
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpiscofinscsllRetido);
  Assert.AreEqual(0, FDecisaoFake.Chamadas);
  Assert.AreEqual(0, FAplicarSpy.RetencoesChamadas);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.DeveIgnorarNaturezaNaoWS;
begin
  ConfigurarRetencoes(5, 10, 20, 0, 0, trpiscofinscsllRetido);
  FNFSe.NaturezaEmissao := nemtPrestadorPortal;
  Assert.IsFalse(FServico.Executar(FNFSe));

  FNFSe.NaturezaEmissao := nemtTomadorTerceiros;
  Assert.IsFalse(FServico.Executar(FNFSe));

  AssertMoeda(5, FNFSe.VRetPis.Value, 'PIS mantido');
  AssertMoeda(10, FNFSe.VRetCofins.Value, 'Cofins mantida');
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpiscofinscsllRetido);
  Assert.AreEqual(0, FDecisaoFake.Chamadas);
  Assert.AreEqual(0, FAplicarSpy.RetencoesChamadas);
end;

procedure TTestAjustarRetencaoPisCofinsNFSeService.NaoDeveAlterarQuandoDecisaoNaoExtinta;
begin
  ConfigurarRetencoes(5, 10, 20, 0, 0, trpiscofinscsllRetido);
  FDecisaoFake.ConfigurarSituacao(scpAplica);
  Assert.IsFalse(FServico.Executar(FNFSe));

  FDecisaoFake.ConfigurarSituacao(scpMarcoIndisponivel);
  Assert.IsFalse(FServico.Executar(FNFSe));

  AssertMoeda(5, FNFSe.VRetPis.Value, 'PIS mantido');
  AssertMoeda(10, FNFSe.VRetCofins.Value, 'Cofins mantida');
  AssertMoeda(20, FNFSe.VRetCsll.Value, 'CSLL mantida');
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpiscofinscsllRetido);
  Assert.AreEqual(2, FDecisaoFake.Chamadas);
  Assert.AreEqual(0, FAplicarSpy.RetencoesChamadas);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestAjustarRetencaoPisCofinsNFSeService);

end.
