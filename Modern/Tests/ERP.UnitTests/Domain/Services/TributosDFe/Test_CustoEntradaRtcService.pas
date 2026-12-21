unit Test_CustoEntradaRtcService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  CustoEntradaRtcTypesUnit,
  CustoEntradaRtcServiceUnit,
  SituacaoSimplesDocumentoTypesUnit;

type
  [TestFixture]
  TTestCustoEntradaRtcService = class
  public
    [Test]
    procedure DeveIniciarEntradaComPadroesEsperados;
    [Test]
    procedure DeveCalcularCriterio1AcrescimoECreditoIguais;
    [Test]
    procedure DeveCalcularCriterio2IbsRegularECbsNoDas;
    [Test]
    procedure DeveCalcularCriterio3SimplesNoPrecoComCreditoPorTributo;
    [Test]
    procedure DeveCalcularCriterio4SomenteIbsComCredito;
    [Test]
    procedure DeveZerarRtcAntesDoMarcoENoLimiteDe2027;
    [Test]
    procedure DeveZerarTributosQuandoContextoOuGruposSaoNulos;
    [Test]
    procedure DeveMapearImpostoSeletivoSemCredito;
    [Test]
    procedure DeveIgnorarCredPresOpNoMapeamentoECalculo;
    [Test]
    procedure DeveAdicionarMonofasicoSemCredito;
    [Test]
    procedure DeveIgnorarMonoretNoMapeamentoECalculo;
    [Test]
    procedure DeveCalcularMediaPonderadaIgualAoConsolidado;
    [Test]
    procedure DeveMapearMesmosValoresParaOrigensXmlEDigitada;
    [Test]
    procedure DeveMapearTodasAsSituacoesParaApuracao;
    [Test]
    procedure DeveRespeitarPermissaoDeCreditoRegular;
    [Test]
    procedure DeveRespeitarPermissaoDeCreditoMonofasico;
    [Test]
    procedure DeveZerarValoresNegativos;
    [Test]
    procedure DeveZerarResultadoQuandoQuantidadeNaoPositiva;
    [Test]
    procedure DeveArredondarParaQuartaCasaUmaUnicaVez;
    [Test]
    procedure DeveIndicarQuandoPrecisaApuracao;
    [Test]
    procedure DeveIniciarCamposDeImportacaoComZeros;
    [Test]
    procedure DeveCalcularCriterio10RComRtcEImportacao;
    [Test]
    procedure DeveCalcularAjusteImportacaoSemGateDeCompetencia;
    [Test]
    procedure DeveSomarDespesasAduaneirasEIofSemDescontoDi;
    [Test]
    procedure DeveZerarImportacaoNegativa;
    [Test]
    procedure DeveDividirAjusteImportacaoPelaQuantidade;
    [Test]
    procedure DeveArredondarAjusteImportacaoParaQuartaCasaUmaUnicaVez;
    [Test]
    procedure DeveZerarAjusteImportacaoQuandoQuantidadeNaoPositiva;
    [Test]
    procedure DeveArredondarEmpateDeTresReaisPorVinteMil;
    [Test]
    procedure DeveArredondarEmpateDeCinquentaESeteCentavosPorOito;
    [Test]
    procedure DeveArredondarEmpateDeDoisReaisCinquentaEUmCentavosPorOito;
    [Test]
    procedure DeveArredondarEmpateDeUmRealVinteETresCentavosPorOito;
    [Test]
    procedure DeveArredondarEmpateDeDozeReaisETrintaCentavosPorDezesseis;
    [Test]
    procedure DeveArredondarEmpateDeValorAltoPorOito;
    [Test]
    procedure DeveArredondarEmpateDeUmCentavoPorOito;
    [Test]
    procedure DeveArredondarSomaComRuidoBinario;
    [Test]
    procedure DeveManterAbaixoDoPontoMedio;
    [Test]
    procedure DeveArredondarAcimaDoPontoMedioParaCima;
    [Test]
    procedure DeveArredondarIndependenteDoModoDePrecisao;
    [Test]
    procedure DeveCreditarSomenteMonofasicoQuandoRegularNaoPermitido;
    [Test]
    procedure DeveCreditarSomenteRegularQuandoMonofasicoNaoPermitido;
    [Test]
    procedure DeveCreditarSomenteMonofasicoComSimplesNoPrecoQuandoRegularNaoPermitido;
    [Test]
    procedure DeveCreditarSomenteRegularComSimplesNoPrecoQuandoMonofasicoNaoPermitido;
  end;

implementation

uses
  Math,
  DoubleNullableUnit,
  StringNullableUnit,
  TipoRegraTributoDFeEnumUnit,
  TributoDFeOrigemEnumUnit,
  TributoDFeContextEtdUnit,
  TributoDFeIbsCbsEtdUnit,
  TributoDFeGrupoIbsCbsEtdUnit,
  TributoDFeMonofasiaIbsCbsEtdUnit,
  TributoDFeTribSNIbsCbsEtdUnit,
  TributoDFeImpostoSeletivoEtdUnit,
  TributoDFeCredPresOpIbsCbsEtdUnit;

function NovaEntrada(const AData: TDateTime;
  const AQuantidade: Double): EntradaCustoRtc;
begin
  Result := EntradaCustoRtc.Nova;
  Result.DataCompetencia := AData;
  Result.Quantidade := AQuantidade;
end;

function NovoIbsCbs: TributoDFeIbsCbsEtd;
begin
  Result := TributoDFeIbsCbsEtd.Create('IBS-1', StringNullable.NullInstance,
    tctAutomatica, '000', '000001', False, DoubleNullable.NullInstance,
    DoubleNullable.NullInstance, nil, nil, nil, nil, nil, nil);
end;

procedure DefinirGrupoRegular(AIbsCbs: TributoDFeIbsCbsEtd;
  const AVIbs, AVCbs: Double);
var
  Grupo: TributoDFeGrupoIbsCbsEtd;
begin
  Grupo := TributoDFeGrupoIbsCbsEtd.Create;
  Grupo.VIbs := AVIbs;
  Grupo.VCbs := AVCbs;
  AIbsCbs.GIbsCbs := Grupo;
end;

procedure DefinirSimples(AIbsCbs: TributoDFeIbsCbsEtd;
  const AVIbsSn: DoubleNullable; const AVCbsSn: Double);
var
  TribSN: TributoDFeTribSNIbsCbsEtd;
begin
  TribSN := TributoDFeTribSNIbsCbsEtd.Create;
  TribSN.VIbsSN := AVIbsSn;
  TribSN.VCbsSN := AVCbsSn;
  AIbsCbs.TribSN := TribSN;
end;

procedure DefinirMonofasia(AIbsCbs: TributoDFeIbsCbsEtd;
  const AVIbsMono, AVCbsMono: Double);
var
  Monofasia: TributoDFeMonofasiaIbsCbsEtd;
begin
  Monofasia := TributoDFeMonofasiaIbsCbsEtd.Create;
  Monofasia.Vtotibsmonoitem := AVIbsMono;
  Monofasia.Vtotcbsmonoitem := AVCbsMono;
  AIbsCbs.Monofasia := Monofasia;
end;

function CriarImpostoSeletivo(
  const AVis: DoubleNullable): TributoDFeImpostoSeletivoEtd;
begin
  Result := TributoDFeImpostoSeletivoEtd.Create('IS-1', '000', '000001',
    DoubleNullable.NullInstance, DoubleNullable.NullInstance,
    DoubleNullable.NullInstance, 'UN', DoubleNullable.NullInstance, AVis);
end;

function CriarContextoCompleto(
  AOrigem: TributoDFeOrigemEnum): TributoDFeContextEtd;
var
  IbsCbs: TributoDFeIbsCbsEtd;
begin
  IbsCbs := NovoIbsCbs;
  DefinirGrupoRegular(IbsCbs, 20, 80);
  DefinirSimples(IbsCbs, DoubleNullable.Create(5), 30);
  DefinirMonofasia(IbsCbs, 1, 2);
  Result := TributoDFeContextEtd.Create('CTX-COMPLETO', AOrigem,
    CriarImpostoSeletivo(DoubleNullable.Create(30)), IbsCbs);
end;

procedure ConferirMoeda(const ACaso: string; const AEsperado: Double;
  const AAtual: Currency);
begin
  Assert.AreEqual(AEsperado, Double(AAtual), 0.00001, ACaso);
end;

procedure ConferirResultado(const ACaso: string;
  const AResultado: ResultadoCustoRtc;
  const AAcrescimoRtc, ACreditoRtc: Double);
begin
  ConferirMoeda(ACaso + ': acrescimo', AAcrescimoRtc,
    AResultado.AcrescimoRtc);
  ConferirMoeda(ACaso + ': credito', ACreditoRtc, AResultado.CreditoRtc);
end;

procedure ConferirResultadoImportacao(const ACaso: string;
  const AResultado: ResultadoCustoRtc;
  const AAcrescimoRtc, ACreditoRtc, AAjusteImportacao: Double);
begin
  ConferirMoeda(ACaso + ': acrescimo', AAcrescimoRtc,
    AResultado.AcrescimoRtc);
  ConferirMoeda(ACaso + ': credito', ACreditoRtc, AResultado.CreditoRtc);
  ConferirMoeda(ACaso + ': ajuste importacao', AAjusteImportacao,
    AResultado.AjusteImportacao);
end;

function NovaEntradaArredondamento(const AQuantidade,
  AValor: Double): EntradaCustoRtc;
begin
  Result := NovaEntrada(EncodeDate(2027, 1, 1), AQuantidade);
  Result.VIbs := AValor;
  Result.DespesasAduaneiras := AValor;
end;

procedure ConferirArredondamentoNosTresCampos(const ACaso: string;
  const AQuantidade, AValor, AEsperado: Double);
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntradaArredondamento(AQuantidade, AValor);
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao(ACaso, Resultado, AEsperado, AEsperado,
    AEsperado);
end;

procedure ConferirEntradasIguais(const ACaso: string;
  const AEsperada, AAtual: EntradaCustoRtc);
begin
  Assert.AreEqual(AEsperada.VIbs, AAtual.VIbs, 0.0000001,
    ACaso + ': VIbs');
  Assert.AreEqual(AEsperada.VCbs, AAtual.VCbs, 0.0000001,
    ACaso + ': VCbs');
  Assert.AreEqual(AEsperada.VIbsSn, AAtual.VIbsSn, 0.0000001,
    ACaso + ': VIbsSn');
  Assert.AreEqual(AEsperada.VCbsSn, AAtual.VCbsSn, 0.0000001,
    ACaso + ': VCbsSn');
  Assert.AreEqual(AEsperada.VIbsMono, AAtual.VIbsMono, 0.0000001,
    ACaso + ': VIbsMono');
  Assert.AreEqual(AEsperada.VCbsMono, AAtual.VCbsMono, 0.0000001,
    ACaso + ': VCbsMono');
  Assert.AreEqual(AEsperada.VIs, AAtual.VIs, 0.0000001, ACaso + ': VIs');
end;

procedure ConferirMesmoResultado(const ACaso: string;
  const AEsperado, AAtual: ResultadoCustoRtc);
begin
  ConferirMoeda(ACaso + ': acrescimo', Double(AEsperado.AcrescimoRtc),
    AAtual.AcrescimoRtc);
  ConferirMoeda(ACaso + ': credito', Double(AEsperado.CreditoRtc),
    AAtual.CreditoRtc);
end;

procedure ConferirIbsCbsZerados(const ACaso: string;
  const AEntrada: EntradaCustoRtc);
begin
  Assert.IsTrue(AEntrada.VIbs = 0, ACaso + ': VIbs');
  Assert.IsTrue(AEntrada.VCbs = 0, ACaso + ': VCbs');
  Assert.IsTrue(AEntrada.VIbsSn = 0, ACaso + ': VIbsSn');
  Assert.IsTrue(AEntrada.VCbsSn = 0, ACaso + ': VCbsSn');
  Assert.IsTrue(AEntrada.VIbsMono = 0, ACaso + ': VIbsMono');
  Assert.IsTrue(AEntrada.VCbsMono = 0, ACaso + ': VCbsMono');
end;

procedure ConferirMapeamentoZerado(const ACaso: string;
  const AEntrada: EntradaCustoRtc);
begin
  ConferirIbsCbsZerados(ACaso, AEntrada);
  Assert.IsTrue(AEntrada.VIs = 0, ACaso + ': VIs');
end;

procedure ConferirApuracao(ASituacao: SituacaoSimplesDocumento;
  AIbs, ACbs: ModoApuracaoTributo);
var
  Apuracao: ApuracaoAdquirente;
  Caso: string;
begin
  Apuracao := CustoEntradaRtcService.ApuracaoDaSituacao(ASituacao);
  Caso := Format('situacao %d', [Ord(ASituacao)]);
  Assert.AreEqual(Ord(AIbs), Ord(Apuracao.Ibs), Caso + ': IBS');
  Assert.AreEqual(Ord(ACbs), Ord(Apuracao.Cbs), Caso + ': CBS');
end;

{ TTestCustoEntradaRtcService }

procedure TTestCustoEntradaRtcService.DeveIniciarEntradaComPadroesEsperados;
var
  Entrada: EntradaCustoRtc;
begin
  Entrada := EntradaCustoRtc.Nova;
  Assert.IsTrue(Entrada.DataCompetencia = 0, 'data');
  Assert.IsTrue(Entrada.Quantidade = 0, 'quantidade');
  Assert.AreEqual(Ord(matRegular), Ord(Entrada.Apuracao.Ibs), 'apuracao IBS');
  Assert.AreEqual(Ord(matRegular), Ord(Entrada.Apuracao.Cbs), 'apuracao CBS');
  Assert.IsTrue(Entrada.CreditoRegularPermitido, 'credito regular');
  Assert.IsFalse(Entrada.CreditoMonofasicoPermitido, 'credito monofasico');
  Assert.IsTrue(Entrada.VIbs = 0, 'VIbs');
  Assert.IsTrue(Entrada.VCbs = 0, 'VCbs');
  Assert.IsTrue(Entrada.VIbsSn = 0, 'VIbsSn');
  Assert.IsTrue(Entrada.VCbsSn = 0, 'VCbsSn');
  Assert.IsTrue(Entrada.VIbsMono = 0, 'VIbsMono');
  Assert.IsTrue(Entrada.VCbsMono = 0, 'VCbsMono');
  Assert.IsTrue(Entrada.VIs = 0, 'VIs');
  Assert.AreEqual(EncodeDate(2027, 1, 1), InicioCustoRtcEntradas);
end;

procedure TTestCustoEntradaRtcService.DeveCalcularCriterio1AcrescimoECreditoIguais;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 10);
  Entrada.VIbs := 1;
  Entrada.VCbs := 99;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('criterio 1', Resultado, 10, 10);
  Assert.AreEqual(0.0, Double(Resultado.AcrescimoRtc - Resultado.CreditoRtc),
    0.00001, 'contribuicao liquida zero');
end;

procedure TTestCustoEntradaRtcService.DeveCalcularCriterio2IbsRegularECbsNoDas;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbs := 20;
  Entrada.VCbs := 80;
  Entrada.Apuracao.Ibs := matRegular;
  Entrada.Apuracao.Cbs := matSemCredito;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('criterio 2 regular/DAS', Resultado, 100, 20);
  Assert.AreEqual(1080.0,
    1000.0 + Double(Resultado.AcrescimoRtc) - Double(Resultado.CreditoRtc),
    0.0001, 'custo 1080');

  Entrada.Apuracao.Ibs := matSemCredito;
  Entrada.Apuracao.Cbs := matSemCredito;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('criterio 2 DAS/DAS', Resultado, 100, 0);
  Assert.AreEqual(1100.0,
    1000.0 + Double(Resultado.AcrescimoRtc) - Double(Resultado.CreditoRtc),
    0.0001, 'custo 1100');
end;

procedure TTestCustoEntradaRtcService.DeveCalcularCriterio3SimplesNoPrecoComCreditoPorTributo;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbsSn := 5;
  Entrada.VCbsSn := 30;

  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('criterio 3 regular/regular', Resultado, 0, 35);
  Assert.AreEqual(965.0, 1000.0 - Double(Resultado.CreditoRtc), 0.0001,
    'custo 965');

  Entrada.Apuracao.Cbs := matSemCredito;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('criterio 3 regular/DAS', Resultado, 0, 5);
  Assert.AreEqual(995.0, 1000.0 - Double(Resultado.CreditoRtc), 0.0001,
    'custo 995');

  Entrada.Apuracao.Ibs := matSemCredito;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('criterio 3 DAS/DAS', Resultado, 0, 0);
  Assert.AreEqual(1000.0, 1000.0 - Double(Resultado.CreditoRtc), 0.0001,
    'custo 1000');
end;

procedure TTestCustoEntradaRtcService.DeveCalcularCriterio4SomenteIbsComCredito;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbs := 20;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('criterio 4', Resultado, 20, 20);
end;

procedure TTestCustoEntradaRtcService.DeveZerarRtcAntesDoMarcoENoLimiteDe2027;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2026, 12, 31), 1);
  Entrada.VIbs := 20;
  Entrada.VCbs := 80;
  Entrada.VIs := 30;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('antes do marco', Resultado, 0, 0);

  Entrada.DataCompetencia := EncodeDate(2026, 12, 31) +
    EncodeTime(23, 59, 0, 0);
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('antes do marco com hora', Resultado, 0, 0);

  Entrada.DataCompetencia := 0;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('data nula', Resultado, 0, 0);

  Entrada.DataCompetencia := EncodeDate(2027, 1, 1);
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('limite 2027', Resultado, 130, 100);

  Entrada.DataCompetencia := EncodeDate(2027, 1, 1) +
    EncodeTime(23, 59, 0, 0);
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('limite 2027 com hora', Resultado, 130, 100);
end;

procedure TTestCustoEntradaRtcService.DeveZerarTributosQuandoContextoOuGruposSaoNulos;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
  Contexto: TributoDFeContextEtd;
  IbsCbs: TributoDFeIbsCbsEtd;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbs := 1;
  Entrada.VCbs := 2;
  Entrada.VIbsSn := 3;
  Entrada.VCbsSn := 4;
  Entrada.VIbsMono := 5;
  Entrada.VCbsMono := 6;
  Entrada.VIs := 7;
  CustoEntradaRtcService.PreencherTributos(nil, Entrada);
  ConferirMapeamentoZerado('contexto nulo', Entrada);
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('contexto nulo', Resultado, 0, 0);

  Contexto := TributoDFeContextEtd.Create('CTX-NIL', tdfoNotaFiscal, nil, nil);
  try
    Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
    CustoEntradaRtcService.PreencherTributos(Contexto, Entrada);
    ConferirMapeamentoZerado('IbsCbs nulo', Entrada);
    Resultado := CustoEntradaRtcService.Calcular(Entrada);
    ConferirResultado('IbsCbs nulo', Resultado, 0, 0);
  finally
    Contexto.Free;
  end;

  IbsCbs := NovoIbsCbs;
  Contexto := TributoDFeContextEtd.Create('CTX-GRUPOS', tdfoNotaFiscal, nil,
    IbsCbs);
  try
    Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
    CustoEntradaRtcService.PreencherTributos(Contexto, Entrada);
    ConferirMapeamentoZerado('grupos nulos', Entrada);
    Resultado := CustoEntradaRtcService.Calcular(Entrada);
    ConferirResultado('grupos nulos', Resultado, 0, 0);
  finally
    Contexto.Free;
  end;
end;

procedure TTestCustoEntradaRtcService.DeveMapearImpostoSeletivoSemCredito;
var
  Contexto: TributoDFeContextEtd;
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Contexto := TributoDFeContextEtd.Create('CTX-IS', tdfoNotaFiscal,
    CriarImpostoSeletivo(DoubleNullable.Create(30)), nil);
  try
    Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
    CustoEntradaRtcService.PreencherTributos(Contexto, Entrada);
    ConferirIbsCbsZerados('IS 30', Entrada);
    Assert.AreEqual(30.0, Entrada.VIs, 0.0000001, 'IS mapeado');
    Resultado := CustoEntradaRtcService.Calcular(Entrada);
    ConferirResultado('IS 30', Resultado, 30, 0);
  finally
    Contexto.Free;
  end;

  Contexto := TributoDFeContextEtd.Create('CTX-IS-NULO', tdfoNotaFiscal,
    CriarImpostoSeletivo(DoubleNullable.NullInstance), nil);
  try
    Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
    CustoEntradaRtcService.PreencherTributos(Contexto, Entrada);
    Assert.IsTrue(Entrada.VIs = 0, 'IS nulo');
    Resultado := CustoEntradaRtcService.Calcular(Entrada);
    ConferirResultado('IS nulo', Resultado, 0, 0);
  finally
    Contexto.Free;
  end;

  Contexto := TributoDFeContextEtd.Create('CTX-IS-ANULADO', tdfoNotaFiscal,
    CriarImpostoSeletivo(DoubleNullable.Create(30, True)), nil);
  try
    Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
    CustoEntradaRtcService.PreencherTributos(Contexto, Entrada);
    Assert.IsTrue(Entrada.VIs = 0, 'IS anulado');
  finally
    Contexto.Free;
  end;
end;

procedure TTestCustoEntradaRtcService.DeveIgnorarCredPresOpNoMapeamentoECalculo;
var
  IbsCbsSem, IbsCbsCom: TributoDFeIbsCbsEtd;
  ContextoSem, ContextoCom: TributoDFeContextEtd;
  EntradaSem, EntradaCom: EntradaCustoRtc;
  ResultadoSem, ResultadoCom: ResultadoCustoRtc;
begin
  IbsCbsSem := NovoIbsCbs;
  DefinirGrupoRegular(IbsCbsSem, 20, 80);
  ContextoSem := TributoDFeContextEtd.Create('CTX-SEM-CREDPRES',
    tdfoNotaFiscal, nil, IbsCbsSem);
  try
    IbsCbsCom := NovoIbsCbs;
    DefinirGrupoRegular(IbsCbsCom, 20, 80);
    IbsCbsCom.CredPresOp := TributoDFeCredPresOpIbsCbsEtd.Create('CP-1', 100,
      '01', DoubleNullable.Create(10), DoubleNullable.Create(20),
      DoubleNullable.Create(30), DoubleNullable.Create(5),
      DoubleNullable.Create(6), DoubleNullable.Create(7));
    ContextoCom := TributoDFeContextEtd.Create('CTX-COM-CREDPRES',
      tdfoNotaFiscal, nil, IbsCbsCom);
    try
      EntradaSem := NovaEntrada(EncodeDate(2027, 1, 1), 1);
      EntradaCom := NovaEntrada(EncodeDate(2027, 1, 1), 1);
      CustoEntradaRtcService.PreencherTributos(ContextoSem, EntradaSem);
      CustoEntradaRtcService.PreencherTributos(ContextoCom, EntradaCom);
      ConferirEntradasIguais('credpres', EntradaSem, EntradaCom);
      Assert.AreEqual(20.0, EntradaCom.VIbs, 0.0000001, 'VIbs');
      Assert.AreEqual(80.0, EntradaCom.VCbs, 0.0000001, 'VCbs');
      ResultadoSem := CustoEntradaRtcService.Calcular(EntradaSem);
      ResultadoCom := CustoEntradaRtcService.Calcular(EntradaCom);
      ConferirResultado('sem credpres', ResultadoSem, 100, 100);
      ConferirMesmoResultado('com credpres', ResultadoSem, ResultadoCom);
    finally
      ContextoCom.Free;
    end;
  finally
    ContextoSem.Free;
  end;
end;

procedure TTestCustoEntradaRtcService.DeveAdicionarMonofasicoSemCredito;
var
  IbsCbs: TributoDFeIbsCbsEtd;
  Contexto: TributoDFeContextEtd;
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  IbsCbs := NovoIbsCbs;
  DefinirMonofasia(IbsCbs, 5, 15);
  Contexto := TributoDFeContextEtd.Create('CTX-MONO', tdfoNotaFiscal, nil,
    IbsCbs);
  try
    Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
    CustoEntradaRtcService.PreencherTributos(Contexto, Entrada);
    Assert.IsTrue(Entrada.VIbs = 0, 'VIbs');
    Assert.IsTrue(Entrada.VCbs = 0, 'VCbs');
    Assert.IsTrue(Entrada.VIbsSn = 0, 'VIbsSn');
    Assert.IsTrue(Entrada.VCbsSn = 0, 'VCbsSn');
    Assert.AreEqual(5.0, Entrada.VIbsMono, 0.0000001, 'VIbsMono');
    Assert.AreEqual(15.0, Entrada.VCbsMono, 0.0000001, 'VCbsMono');
    Resultado := CustoEntradaRtcService.Calcular(Entrada);
    ConferirResultado('mono regular/regular sem permissao', Resultado, 20, 0);

    Entrada.Apuracao.Ibs := matSemCredito;
    Entrada.Apuracao.Cbs := matSemCredito;
    Resultado := CustoEntradaRtcService.Calcular(Entrada);
    ConferirResultado('mono DAS/DAS sem permissao', Resultado, 20, 0);
  finally
    Contexto.Free;
  end;

  IbsCbs := NovoIbsCbs;
  Contexto := TributoDFeContextEtd.Create('CTX-SEM-MONO', tdfoNotaFiscal, nil,
    IbsCbs);
  try
    Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
    CustoEntradaRtcService.PreencherTributos(Contexto, Entrada);
    Assert.IsTrue((Entrada.VIbsMono = 0) and (Entrada.VCbsMono = 0),
      'monofasia nula');
    Resultado := CustoEntradaRtcService.Calcular(Entrada);
    ConferirResultado('monofasia nula', Resultado, 0, 0);
  finally
    Contexto.Free;
  end;
end;

procedure TTestCustoEntradaRtcService.DeveIgnorarMonoretNoMapeamentoECalculo;
var
  IbsCbsSem, IbsCbsCom: TributoDFeIbsCbsEtd;
  Monofasia: TributoDFeMonofasiaIbsCbsEtd;
  ContextoSem, ContextoCom: TributoDFeContextEtd;
  EntradaSem, EntradaCom: EntradaCustoRtc;
  ResultadoSem, ResultadoCom: ResultadoCustoRtc;
begin
  IbsCbsSem := NovoIbsCbs;
  DefinirMonofasia(IbsCbsSem, 5, 15);
  ContextoSem := TributoDFeContextEtd.Create('CTX-SEM-RET',
    tdfoNotaFiscal, nil, IbsCbsSem);
  try
    IbsCbsCom := NovoIbsCbs;
    Monofasia := TributoDFeMonofasiaIbsCbsEtd.Create;
    Monofasia.Vtotibsmonoitem := 5;
    Monofasia.Vtotcbsmonoitem := 15;
    Monofasia.Vibsmonoret := DoubleNullable.Create(7);
    Monofasia.Vcbsmonoret := DoubleNullable.Create(13);
    IbsCbsCom.Monofasia := Monofasia;
    ContextoCom := TributoDFeContextEtd.Create('CTX-COM-RET',
      tdfoNotaFiscal, nil, IbsCbsCom);
    try
      EntradaSem := NovaEntrada(EncodeDate(2027, 1, 1), 1);
      EntradaCom := NovaEntrada(EncodeDate(2027, 1, 1), 1);
      CustoEntradaRtcService.PreencherTributos(ContextoSem, EntradaSem);
      CustoEntradaRtcService.PreencherTributos(ContextoCom, EntradaCom);
      ConferirEntradasIguais('monoret', EntradaSem, EntradaCom);
      Assert.AreEqual(5.0, EntradaCom.VIbsMono, 0.0000001, 'VIbsMono');
      Assert.AreEqual(15.0, EntradaCom.VCbsMono, 0.0000001, 'VCbsMono');
      ResultadoSem := CustoEntradaRtcService.Calcular(EntradaSem);
      ResultadoCom := CustoEntradaRtcService.Calcular(EntradaCom);
      ConferirResultado('sem monoret', ResultadoSem, 20, 0);
      ConferirMesmoResultado('com monoret', ResultadoSem, ResultadoCom);
    finally
      ContextoCom.Free;
    end;
  finally
    ContextoSem.Free;
  end;
end;

procedure TTestCustoEntradaRtcService.DeveCalcularMediaPonderadaIgualAoConsolidado;
var
  LinhaA, LinhaB, Consolidada: EntradaCustoRtc;
  ResultadoA, ResultadoB, ResultadoConsolidado: ResultadoCustoRtc;
  MediaPonderada: Double;
begin
  LinhaA := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  LinhaA.VIbs := 12;
  LinhaA.VCbs := 8;
  LinhaB := NovaEntrada(EncodeDate(2027, 1, 1), 3);
  LinhaB.VIbs := 12;
  LinhaB.VCbs := 6;
  ResultadoA := CustoEntradaRtcService.Calcular(LinhaA);
  ResultadoB := CustoEntradaRtcService.Calcular(LinhaB);
  ConferirResultado('linha A', ResultadoA, 20, 20);
  ConferirResultado('linha B', ResultadoB, 6, 6);

  Consolidada := NovaEntrada(EncodeDate(2027, 1, 1), 4);
  Consolidada.VIbs := 24;
  Consolidada.VCbs := 14;
  ResultadoConsolidado := CustoEntradaRtcService.Calcular(Consolidada);
  ConferirResultado('consolidada', ResultadoConsolidado, 9.5, 9.5);

  MediaPonderada := (1 * Double(ResultadoA.AcrescimoRtc) +
    3 * Double(ResultadoB.AcrescimoRtc)) / 4;
  Assert.AreEqual(Double(ResultadoConsolidado.AcrescimoRtc), MediaPonderada,
    0.0001, 'media ponderada acrescimo');
  MediaPonderada := (1 * Double(ResultadoA.CreditoRtc) +
    3 * Double(ResultadoB.CreditoRtc)) / 4;
  Assert.AreEqual(Double(ResultadoConsolidado.CreditoRtc), MediaPonderada,
    0.0001, 'media ponderada credito');
end;

procedure TTestCustoEntradaRtcService.DeveMapearMesmosValoresParaOrigensXmlEDigitada;
var
  ContextoDigitado, ContextoXml: TributoDFeContextEtd;
  EntradaDigitada, EntradaXml: EntradaCustoRtc;
  ResultadoDigitado, ResultadoXml: ResultadoCustoRtc;
begin
  ContextoDigitado := CriarContextoCompleto(tdfoNotaFiscal);
  try
    ContextoXml := CriarContextoCompleto(tdfoNFeXmlEntrada);
    try
      EntradaDigitada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
      EntradaXml := NovaEntrada(EncodeDate(2027, 1, 1), 1);
      CustoEntradaRtcService.PreencherTributos(ContextoDigitado,
        EntradaDigitada);
      CustoEntradaRtcService.PreencherTributos(ContextoXml, EntradaXml);
      ConferirEntradasIguais('origens', EntradaDigitada, EntradaXml);
      Assert.AreEqual(20.0, EntradaDigitada.VIbs, 0.0000001, 'VIbs');
      Assert.AreEqual(80.0, EntradaDigitada.VCbs, 0.0000001, 'VCbs');
      Assert.AreEqual(5.0, EntradaDigitada.VIbsSn, 0.0000001, 'VIbsSn');
      Assert.AreEqual(30.0, EntradaDigitada.VCbsSn, 0.0000001, 'VCbsSn');
      Assert.AreEqual(1.0, EntradaDigitada.VIbsMono, 0.0000001, 'VIbsMono');
      Assert.AreEqual(2.0, EntradaDigitada.VCbsMono, 0.0000001, 'VCbsMono');
      Assert.AreEqual(30.0, EntradaDigitada.VIs, 0.0000001, 'VIs');

      ResultadoDigitado := CustoEntradaRtcService.Calcular(EntradaDigitada);
      ResultadoXml := CustoEntradaRtcService.Calcular(EntradaXml);
      ConferirResultado('digitada', ResultadoDigitado, 133, 135);
      ConferirMesmoResultado('xml', ResultadoDigitado, ResultadoXml);
    finally
      ContextoXml.Free;
    end;
  finally
    ContextoDigitado.Free;
  end;
end;

procedure TTestCustoEntradaRtcService.DeveMapearTodasAsSituacoesParaApuracao;
begin
  ConferirApuracao(ssdSemRtc, matSemCredito, matSemCredito);
  ConferirApuracao(ssdSnRegimeRegular, matRegular, matRegular);
  ConferirApuracao(ssdSnPleno, matSemCredito, matSemCredito);
  ConferirApuracao(ssdSnSublimite, matRegular, matSemCredito);
  ConferirApuracao(ssdPendenteCrt1, matRegular, matRegular);
  ConferirApuracao(ssdPendenteCrt2, matRegular, matRegular);
  ConferirApuracao(ssdPendenteRegimeRegular, matRegular, matRegular);
  ConferirApuracao(ssdRegimeNormal, matRegular, matRegular);
end;

procedure TTestCustoEntradaRtcService.DeveRespeitarPermissaoDeCreditoRegular;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbs := 20;
  Entrada.VCbs := 80;
  Entrada.VIbsSn := 5;
  Entrada.VCbsSn := 30;
  Entrada.CreditoRegularPermitido := False;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('sem credito regular com regular e SN', Resultado,
    100, 0);

  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbsSn := 5;
  Entrada.VCbsSn := 30;
  Entrada.CreditoRegularPermitido := False;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('sem credito regular so SN', Resultado, 0, 0);
end;

procedure TTestCustoEntradaRtcService.DeveRespeitarPermissaoDeCreditoMonofasico;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbsMono := 5;
  Entrada.VCbsMono := 15;
  Entrada.CreditoMonofasicoPermitido := True;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('mono permitido regular/regular', Resultado, 20, 20);

  Entrada.Apuracao.Cbs := matSemCredito;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('mono permitido IBS regular CBS DAS', Resultado, 20, 5);

  Entrada.Apuracao.Ibs := matSemCredito;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('mono permitido DAS/DAS', Resultado, 20, 0);
end;

procedure TTestCustoEntradaRtcService.DeveZerarValoresNegativos;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbs := -20;
  Entrada.VCbs := 10;
  Entrada.VIbsSn := -5;
  Entrada.VIbsMono := -1;
  Entrada.VIs := -30;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('negativos parciais', Resultado, 10, 10);

  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbs := -1;
  Entrada.VCbs := -2;
  Entrada.VIbsSn := -3;
  Entrada.VCbsSn := -4;
  Entrada.VIbsMono := -5;
  Entrada.VCbsMono := -6;
  Entrada.VIs := -7;
  Entrada.CreditoMonofasicoPermitido := True;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('todos negativos', Resultado, 0, 0);
end;

procedure TTestCustoEntradaRtcService.DeveZerarResultadoQuandoQuantidadeNaoPositiva;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 0);
  Entrada.VIbs := 20;
  Entrada.VCbs := 80;
  Entrada.VIs := 30;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('quantidade zero', Resultado, 0, 0);

  Entrada.Quantidade := -2;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('quantidade negativa', Resultado, 0, 0);
end;

procedure TTestCustoEntradaRtcService.DeveArredondarParaQuartaCasaUmaUnicaVez;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 3);
  Entrada.VIbs := 0.0002;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('arredonda para cima', Resultado, 0.0001, 0.0001);

  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 2);
  Entrada.VIbs := 0.0001;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('meio para cima', Resultado, 0.0001, 0.0001);

  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbs := 0.00003;
  Entrada.VCbs := 0.00003;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('sem arredondamento intermediario', Resultado, 0.0001,
    0.0001);
end;

procedure TTestCustoEntradaRtcService.DeveIndicarQuandoPrecisaApuracao;
var
  Entrada: EntradaCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Assert.IsFalse(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'sem valores');

  Entrada.VIbs := 0.0001;
  Assert.IsTrue(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'IBS regular positivo');
  Entrada.CreditoRegularPermitido := False;
  Assert.IsFalse(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'IBS regular sem permissao');

  Entrada.DataCompetencia := EncodeDate(2026, 12, 31);
  Entrada.CreditoRegularPermitido := True;
  Assert.IsFalse(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'antes do marco');
  Entrada.DataCompetencia := 0;
  Assert.IsFalse(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'data nula');

  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VCbs := 0.0001;
  Assert.IsTrue(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'CBS regular positivo');
  Entrada.CreditoRegularPermitido := False;
  Assert.IsFalse(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'CBS regular sem permissao');

  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbsSn := 0.0001;
  Assert.IsTrue(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'IBS SN positivo');
  Entrada.CreditoRegularPermitido := False;
  Assert.IsFalse(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'IBS SN sem permissao');
  Entrada.CreditoRegularPermitido := True;
  Entrada.VIbsSn := -1;
  Assert.IsFalse(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'IBS SN negativo');

  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VCbsSn := 0.0001;
  Assert.IsTrue(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'CBS SN positivo');

  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbsMono := 0.0001;
  Assert.IsFalse(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'mono IBS sem permissao');
  Entrada.CreditoMonofasicoPermitido := True;
  Assert.IsTrue(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'mono IBS com permissao');
  Entrada.CreditoMonofasicoPermitido := False;
  Entrada.VIbsMono := 0;
  Entrada.VCbsMono := 0.0001;
  Assert.IsFalse(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'mono CBS sem permissao');
  Entrada.CreditoMonofasicoPermitido := True;
  Assert.IsTrue(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'mono CBS com permissao');
  Entrada.DataCompetencia := EncodeDate(2026, 12, 31);
  Assert.IsFalse(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'mono antes do marco');
end;

procedure TTestCustoEntradaRtcService.DeveIniciarCamposDeImportacaoComZeros;
var
  Entrada: EntradaCustoRtc;
begin
  Entrada := EntradaCustoRtc.Nova;
  Assert.IsTrue(Entrada.DespesasAduaneiras = 0, 'DespesasAduaneiras');
  Assert.IsTrue(Entrada.Iof = 0, 'Iof');
end;

procedure TTestCustoEntradaRtcService.DeveCalcularCriterio10RComRtcEImportacao;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbs := 20;
  Entrada.VCbs := 80;
  Entrada.VIs := 30;
  Entrada.DespesasAduaneiras := 40;
  Entrada.Iof := 20;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao('criterio 10R', Resultado, 130, 100, 60);
  Assert.AreEqual(30.0,
    Double(Resultado.AcrescimoRtc - Resultado.CreditoRtc), 0.0001,
    'net RTC 30');
  Assert.AreEqual(1090.0,
    1000.0 + Double(Resultado.AcrescimoRtc) - Double(Resultado.CreditoRtc) +
    Double(Resultado.AjusteImportacao), 0.0001, 'custo com importacao');
end;

procedure TTestCustoEntradaRtcService.DeveCalcularAjusteImportacaoSemGateDeCompetencia;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2026, 12, 31), 1);
  Entrada.VIbs := 20;
  Entrada.VCbs := 80;
  Entrada.VIs := 30;
  Entrada.DespesasAduaneiras := 40;
  Entrada.Iof := 20;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao('antes do marco', Resultado, 0, 0, 60);

  Entrada.DataCompetencia := 0;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao('data nula', Resultado, 0, 0, 60);
end;

procedure TTestCustoEntradaRtcService.DeveSomarDespesasAduaneirasEIofSemDescontoDi;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.DespesasAduaneiras := 100;
  Entrada.Iof := 50;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao('soma importacao', Resultado, 0, 0, 150);
  Assert.IsFalse(CustoEntradaRtcService.PrecisaApuracao(Entrada),
    'importacao nao exige apuracao');
end;

procedure TTestCustoEntradaRtcService.DeveZerarImportacaoNegativa;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.DespesasAduaneiras := -100;
  Entrada.Iof := 20;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao('despesa negativa', Resultado, 0, 0, 20);

  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.DespesasAduaneiras := 40;
  Entrada.Iof := -20;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao('iof negativo', Resultado, 0, 0, 40);

  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.DespesasAduaneiras := -1;
  Entrada.Iof := -2;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao('todos negativos', Resultado, 0, 0, 0);
end;

procedure TTestCustoEntradaRtcService.DeveDividirAjusteImportacaoPelaQuantidade;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 4);
  Entrada.DespesasAduaneiras := 100;
  Entrada.Iof := 50;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao('quantidade 4', Resultado, 0, 0, 37.5);

  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 2);
  Entrada.VIbs := 20;
  Entrada.VCbs := 80;
  Entrada.VIs := 30;
  Entrada.DespesasAduaneiras := 30;
  Entrada.Iof := 20;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao('quantidade 2 com RTC', Resultado, 65, 50, 25);
end;

procedure TTestCustoEntradaRtcService.DeveArredondarAjusteImportacaoParaQuartaCasaUmaUnicaVez;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 3);
  Entrada.DespesasAduaneiras := 0.0002;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao('importacao arredonda para cima', Resultado,
    0, 0, 0.0001);

  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 2);
  Entrada.DespesasAduaneiras := 0.0001;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao('importacao meio para cima', Resultado,
    0, 0, 0.0001);

  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.DespesasAduaneiras := 0.00003;
  Entrada.Iof := 0.00003;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao('importacao sem arredondamento intermediario',
    Resultado, 0, 0, 0.0001);
end;

procedure TTestCustoEntradaRtcService.DeveZerarAjusteImportacaoQuandoQuantidadeNaoPositiva;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 0);
  Entrada.VIbs := 20;
  Entrada.VCbs := 80;
  Entrada.VIs := 30;
  Entrada.DespesasAduaneiras := 100;
  Entrada.Iof := 50;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao('quantidade zero', Resultado, 0, 0, 0);

  Entrada.Quantidade := -2;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao('quantidade negativa', Resultado, 0, 0, 0);

  Entrada.DataCompetencia := EncodeDate(2026, 12, 31);
  Entrada.Quantidade := 0;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao('antes do marco com quantidade zero',
    Resultado, 0, 0, 0);
end;

procedure TTestCustoEntradaRtcService.DeveArredondarEmpateDeTresReaisPorVinteMil;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 20000);
  Entrada.VIbs := 3.00;
  Entrada.DespesasAduaneiras := 2.00;
  Entrada.Iof := 1.00;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultadoImportacao('empate 3,00 / 20000', Resultado,
    0.0002, 0.0002, 0.0002);
end;

procedure TTestCustoEntradaRtcService.DeveArredondarEmpateDeCinquentaESeteCentavosPorOito;
begin
  ConferirArredondamentoNosTresCampos('empate 0,57 / 8', 8, 0.57, 0.0713);
end;

procedure TTestCustoEntradaRtcService.DeveArredondarEmpateDeDoisReaisCinquentaEUmCentavosPorOito;
begin
  ConferirArredondamentoNosTresCampos('empate 2,51 / 8', 8, 2.51, 0.3138);
end;

procedure TTestCustoEntradaRtcService.DeveArredondarEmpateDeUmRealVinteETresCentavosPorOito;
begin
  ConferirArredondamentoNosTresCampos('empate 1,23 / 8', 8, 1.23, 0.1538);
end;

procedure TTestCustoEntradaRtcService.DeveArredondarEmpateDeDozeReaisETrintaCentavosPorDezesseis;
begin
  ConferirArredondamentoNosTresCampos('empate 12,30 / 16', 16, 12.30, 0.7688);
end;

procedure TTestCustoEntradaRtcService.DeveArredondarEmpateDeValorAltoPorOito;
begin
  ConferirArredondamentoNosTresCampos('empate 123456,77 / 8', 8, 123456.77,
    15432.0963);
end;

procedure TTestCustoEntradaRtcService.DeveArredondarEmpateDeUmCentavoPorOito;
begin
  ConferirArredondamentoNosTresCampos('empate 0,01 / 8', 8, 0.01, 0.0013);
end;

procedure TTestCustoEntradaRtcService.DeveArredondarSomaComRuidoBinario;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 2000);
  Entrada.VIbs := 0.10;
  Entrada.VCbs := 0.20;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('soma com ruido binario', Resultado, 0.0002, 0.0002);
end;

procedure TTestCustoEntradaRtcService.DeveManterAbaixoDoPontoMedio;
begin
  ConferirArredondamentoNosTresCampos('abaixo 2,99 / 20000', 20000, 2.99,
    0.0001);
  ConferirArredondamentoNosTresCampos('abaixo 2,9999 / 20000', 20000,
    2.9999, 0.0001);
  ConferirArredondamentoNosTresCampos('abaixo 603,16 / 507,2621', 507.2621,
    603.16, 1.1890);
end;

procedure TTestCustoEntradaRtcService.DeveArredondarAcimaDoPontoMedioParaCima;
begin
  ConferirArredondamentoNosTresCampos('acima 3,01 / 20000', 20000, 3.01,
    0.0002);
  ConferirArredondamentoNosTresCampos('acima 543,02 / 72,7943', 72.7943,
    543.02, 7.4597);
end;

procedure TTestCustoEntradaRtcService.DeveArredondarIndependenteDoModoDePrecisao;
{$IFDEF CPUX86}
var
  ModoAnterior: TFPUPrecisionMode;
{$ENDIF}
begin
{$IFDEF CPUX86}
  ModoAnterior := SetPrecisionMode(pmDouble);
  try
    ConferirArredondamentoNosTresCampos('pmDouble 3,00 / 20000', 20000, 3.00,
      0.0002);
    ConferirArredondamentoNosTresCampos('pmDouble 0,57 / 8', 8, 0.57, 0.0713);
    ConferirArredondamentoNosTresCampos('pmDouble 1,23 / 8', 8, 1.23, 0.1538);
    ConferirArredondamentoNosTresCampos('pmDouble 603,16 / 507,2621',
      507.2621, 603.16, 1.1890);
    ConferirArredondamentoNosTresCampos('pmDouble 543,02 / 72,7943',
      72.7943, 543.02, 7.4597);
  finally
    SetPrecisionMode(ModoAnterior);
  end;
{$ENDIF}
end;

procedure TTestCustoEntradaRtcService.DeveCreditarSomenteMonofasicoQuandoRegularNaoPermitido;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbs := 10;
  Entrada.VIbsMono := 5;
  Entrada.CreditoRegularPermitido := False;
  Entrada.CreditoMonofasicoPermitido := True;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('regular sem permissao, mono credor', Resultado, 15, 5);
end;

procedure TTestCustoEntradaRtcService.DeveCreditarSomenteRegularQuandoMonofasicoNaoPermitido;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbs := 10;
  Entrada.VIbsMono := 5;
  Entrada.CreditoRegularPermitido := True;
  Entrada.CreditoMonofasicoPermitido := False;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('regular credor, mono sem permissao', Resultado, 15, 10);
end;

procedure TTestCustoEntradaRtcService.DeveCreditarSomenteMonofasicoComSimplesNoPrecoQuandoRegularNaoPermitido;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbsSn := 4;
  Entrada.VIbsMono := 5;
  Entrada.CreditoRegularPermitido := False;
  Entrada.CreditoMonofasicoPermitido := True;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('SN sem permissao, mono credor', Resultado, 5, 5);
end;

procedure TTestCustoEntradaRtcService.DeveCreditarSomenteRegularComSimplesNoPrecoQuandoMonofasicoNaoPermitido;
var
  Entrada: EntradaCustoRtc;
  Resultado: ResultadoCustoRtc;
begin
  Entrada := NovaEntrada(EncodeDate(2027, 1, 1), 1);
  Entrada.VIbsSn := 4;
  Entrada.VIbsMono := 5;
  Entrada.CreditoRegularPermitido := True;
  Entrada.CreditoMonofasicoPermitido := False;
  Resultado := CustoEntradaRtcService.Calcular(Entrada);
  ConferirResultado('SN credor, mono sem permissao', Resultado, 5, 4);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestCustoEntradaRtcService);

end.
