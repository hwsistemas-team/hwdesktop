unit Test_NFSeCalculoAplicadorService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  NFSeEtdUnit,
  NFSeModelUnit,
  NFSeTypesUnit,
  TributoDFeContextEtdUnit,
  CalculoTributosNFSeOutputUnit,
  CalculoTotaisNFSeTypes,
  TributoNFSeIssQnOutputUnit,
  TributoNFSePisCofinsOutputUnit,
  TributoNFSeRetenFederalOutputUnit,
  TributoNFSeAproximadosOutputUnit,
  DecisaoCortePisCofinsTypesUnit,
  MarcoFiscalTypesUnit,
  CurrencyNullableUnit,
  StringNullableUnit,
  DateAndTimeNullableUnit,
  ValidacaoOutputUnit,
  NFSeCalculoAplicadorServiceUnit;

type
  [TestFixture]
  TTestNFSeCalculoAplicadorService = class
  private
    FAplicador: NFSeCalculoAplicadorService;
    FModelo: NFSeModel;
    FNFSe: NFSeEtd;
    FSaida: CalculoTributosNFSeOutput;
    FTribAprox: TributoNFSeAproximadosOutput;

    procedure CriarSaida(
      AEstado: TSituacaoConferenciaCorte; APropriosZerados, ARetidosZerados, ABloqueado: Boolean
    );
    function PisCofinsZerado: TributoNFSePisCofinsOutput;
    function PisCofinsCalculado: TributoNFSePisCofinsOutput;
    procedure AplicarCalculo(ATributosLegados: Boolean);
    procedure AssertMoeda(const AEsperado, AAtual: Currency; const AMensagem: string);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure NaoDeveAlterarANotaQuandoSaidaBloqueada;

    [Test]
    procedure DeveGravarPCCorteSitDaSaida;

    [Test]
    procedure DeveAplicarPisCofinsProprioSemTocarRetencaoForaDoLegado;

    [Test]
    procedure DeveAplicarRetencaoSemLegadoQuandoRetidosZerados;

    [Test]
    procedure NaoDeveAlterarPisCofinsForaDoLegadoSemZerados;

    [Test]
    procedure DeveAplicarLegadoComPisCofinsZerados;

    [Test]
    procedure DeveAplicarLegadoComPisCofinsCalculados;

    [Test]
    procedure NaoDeveAlterarACompetenciaDaNota;

    [Test]
    procedure DeveGravarPendenteEConservarPisCofinsDoCalculoCompletoSemAlterarCompetencia;
  end;

implementation

{ TTestNFSeCalculoAplicadorService }

procedure TTestNFSeCalculoAplicadorService.Setup;
begin
  FAplicador := NFSeCalculoAplicadorService.Create;

  FNFSe := NFSeEtd.Create();
  FNFSe.Id := 'nfse-aplicador';
  FNFSe.CodEmpresa := 1;
  FNFSe.VLiq := CurrencyNullable.Create(111);
  FNFSe.VTotNf := CurrencyNullable.Create(222);
  FNFSe.VTotalRet := CurrencyNullable.Create(33);
  FNFSe.TribIssQn := tiOperacaoTributavel;
  FNFSe.TpRetIssQn := trNaoRetido;
  FNFSe.IssPAliq := CurrencyNullable.Create(2);
  FNFSe.IssVBC := CurrencyNullable.Create(100);
  FNFSe.VIss := CurrencyNullable.Create(2);
  FNFSe.VRetPis := CurrencyNullable.Create(5);
  FNFSe.VRetCofins := CurrencyNullable.Create(15);
  FNFSe.VRetCsll := CurrencyNullable.Create(7);
  FNFSe.TpRetPisCofins := trpcRetido;
  FNFSe.PCCst := StringNullable.Create('01');
  FNFSe.PCVBcPisCofins := CurrencyNullable.Create(100);
  FNFSe.PCPAliqPis := CurrencyNullable.Create(0.65);
  FNFSe.PCPAliqCofins := CurrencyNullable.Create(3);
  FNFSe.PCVPis := CurrencyNullable.Create(3);
  FNFSe.PCVCofins := CurrencyNullable.Create(14);
  FNFSe.PCCorteSit := sccPendente;

  FModelo := NFSeModel.Create(FNFSe, TributoDFeContextEtd(nil));
end;

procedure TTestNFSeCalculoAplicadorService.TearDown;
begin
  FreeAndNil(FSaida);
  FreeAndNil(FTribAprox);
  FreeAndNil(FModelo);
  FreeAndNil(FAplicador);
end;

function TTestNFSeCalculoAplicadorService.PisCofinsZerado: TributoNFSePisCofinsOutput;
begin
  Result := TributoNFSePisCofinsOutput.Create(
    StringNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    trpcNaoRetido);
end;

function TTestNFSeCalculoAplicadorService.PisCofinsCalculado: TributoNFSePisCofinsOutput;
begin
  Result := TributoNFSePisCofinsOutput.Create(
    StringNullable.Create('02'),
    CurrencyNullable.Create(200),
    CurrencyNullable.Create(1.65),
    CurrencyNullable.Create(7.6),
    CurrencyNullable.Create(6),
    CurrencyNullable.Create(28),
    trpcNaoRetido);
end;

procedure TTestNFSeCalculoAplicadorService.CriarSaida(
  AEstado: TSituacaoConferenciaCorte; APropriosZerados, ARetidosZerados, ABloqueado: Boolean);
var
  PisCofins: TributoNFSePisCofinsOutput;
begin
  if APropriosZerados then
    PisCofins := PisCofinsZerado
  else
    PisCofins := PisCofinsCalculado;

  FTribAprox := TributoNFSeAproximadosOutput.Create(1, 2, 3, 4);

  FSaida := CalculoTributosNFSeOutput.Create(
    CalculoTotaisNFSeResult.Create(900, 950, 70),
    TributoNFSeIssQnOutput.Create(
      tiExportacao, trRetidoPeloTomador,
      CurrencyNullable.Create(5), CurrencyNullable.Create(200), CurrencyNullable.Create(10)),
    PisCofins,
    TributoNFSeRetenFederalOutput.Create(
      CurrencyNullable.NullInstance(), CurrencyNullable.Create(8),
      CurrencyNullable.NullInstance(), CurrencyNullable.Create(9),
      CurrencyNullable.NullInstance(), CurrencyNullable.Create(10),
      CurrencyNullable.NullInstance(), CurrencyNullable.Create(11),
      CurrencyNullable.NullInstance(), CurrencyNullable.Create(12)),
    FTribAprox,
    nil,
    ValidacaoOutput.Create(),
    DecisaoCortePisCofins.Create(
      scpExtinto, 0, '', fmfPadraoFonte, DataVigencia.NullInstance, 'teste'),
    AEstado,
    APropriosZerados,
    ARetidosZerados,
    ABloqueado);
end;

procedure TTestNFSeCalculoAplicadorService.AplicarCalculo(ATributosLegados: Boolean);
begin
  FAplicador.AplicarCalculo(FModelo, FSaida, False, ATributosLegados);
end;

procedure TTestNFSeCalculoAplicadorService.AssertMoeda(
  const AEsperado, AAtual: Currency; const AMensagem: string);
begin
  Assert.IsTrue(AEsperado = AAtual,
    AMensagem + ': esperado ' + CurrToStr(AEsperado) + ' e obtido ' + CurrToStr(AAtual));
end;

procedure TTestNFSeCalculoAplicadorService.NaoDeveAlterarANotaQuandoSaidaBloqueada;
var
  Antes: NFSeEtd;
begin
  Antes := NFSeEtd(FNFSe.Clone());
  try
    CriarSaida(sccNormal2027, True, True, True);

    AplicarCalculo(True);

    Assert.IsTrue(FNFSe.IsEqualTo(Antes));
    Assert.IsTrue(FNFSe.PCCorteSit = sccPendente);
    AssertMoeda(3, FNFSe.PCVPis.Value, 'PIS da nota');
    AssertMoeda(111, FNFSe.VLiq.Value, 'Valor liquido da nota');
  finally
    Antes.Free();
  end;
end;

procedure TTestNFSeCalculoAplicadorService.DeveGravarPCCorteSitDaSaida;
var
  Estado: TSituacaoConferenciaCorte;
begin
  for Estado := Low(TSituacaoConferenciaCorte) to High(TSituacaoConferenciaCorte) do
  begin
    FreeAndNil(FSaida);
    FreeAndNil(FTribAprox);
    CriarSaida(Estado, False, False, False);

    AplicarCalculo(True);

    Assert.IsTrue(FNFSe.PCCorteSit = Estado, 'Estado ' + IntToStr(Ord(Estado)));
  end;
end;

procedure TTestNFSeCalculoAplicadorService.DeveAplicarPisCofinsProprioSemTocarRetencaoForaDoLegado;
begin
  CriarSaida(sccNormal2027, True, False, False);

  AplicarCalculo(False);

  Assert.IsTrue(FNFSe.PCCst.IsNull);
  Assert.IsTrue(FNFSe.PCVBcPisCofins.IsNull);
  Assert.IsTrue(FNFSe.PCPAliqPis.IsNull);
  Assert.IsTrue(FNFSe.PCPAliqCofins.IsNull);
  Assert.IsTrue(FNFSe.PCVPis.IsNull);
  Assert.IsTrue(FNFSe.PCVCofins.IsNull);
  Assert.IsTrue(FNFSe.PCCorteSit = sccNormal2027);

  Assert.IsTrue(FNFSe.TribIssQn = tiOperacaoTributavel);
  Assert.IsTrue(FNFSe.TpRetIssQn = trNaoRetido);
  AssertMoeda(2, FNFSe.VIss.Value, 'ISS da nota');
  AssertMoeda(100, FNFSe.IssVBC.Value, 'Base do ISS da nota');
  AssertMoeda(5, FNFSe.VRetPis.Value, 'PIS retido da nota');
  AssertMoeda(15, FNFSe.VRetCofins.Value, 'Cofins retido da nota');
  AssertMoeda(7, FNFSe.VRetCsll.Value, 'CSLL retida da nota');
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpcRetido);

  AssertMoeda(900, FNFSe.VLiq.Value, 'Valor liquido atualizado');
  AssertMoeda(950, FNFSe.VTotNf.Value, 'Total da nota atualizado');
  AssertMoeda(70, FNFSe.VTotalRet.Value, 'Total de retencoes atualizado');
end;

procedure TTestNFSeCalculoAplicadorService.DeveAplicarRetencaoSemLegadoQuandoRetidosZerados;
begin
  CriarSaida(sccNormal2027, False, True, False);

  AplicarCalculo(False);

  Assert.IsTrue(FNFSe.TpRetPisCofins = trpcNaoRetido);
  AssertMoeda(8, FNFSe.VRetPis.Value, 'PIS retido aplicado');
  AssertMoeda(9, FNFSe.VRetCofins.Value, 'Cofins retida aplicada');
  AssertMoeda(11, FNFSe.VRetCsll.Value, 'CSLL retida aplicada');
  Assert.IsTrue(FNFSe.PCCorteSit = sccNormal2027);

  Assert.AreEqual('01', FNFSe.PCCst.Value);
  AssertMoeda(3, FNFSe.PCVPis.Value, 'PIS proprio da nota');
  AssertMoeda(14, FNFSe.PCVCofins.Value, 'Cofins propria da nota');
  Assert.IsTrue(FNFSe.TribIssQn = tiOperacaoTributavel);
  Assert.IsTrue(FNFSe.TpRetIssQn = trNaoRetido);
  AssertMoeda(2, FNFSe.VIss.Value, 'ISS da nota');
  AssertMoeda(900, FNFSe.VLiq.Value, 'Valor liquido atualizado');
  AssertMoeda(950, FNFSe.VTotNf.Value, 'Total da nota atualizado');
  AssertMoeda(70, FNFSe.VTotalRet.Value, 'Total de retencoes atualizado');
end;

procedure TTestNFSeCalculoAplicadorService.NaoDeveAlterarPisCofinsForaDoLegadoSemZerados;
begin
  CriarSaida(sccNenhuma, False, False, False);

  AplicarCalculo(False);

  AssertMoeda(3, FNFSe.PCVPis.Value, 'PIS da nota');
  AssertMoeda(14, FNFSe.PCVCofins.Value, 'Cofins da nota');
  Assert.AreEqual('01', FNFSe.PCCst.Value);
  AssertMoeda(5, FNFSe.VRetPis.Value, 'PIS retido da nota');
  AssertMoeda(15, FNFSe.VRetCofins.Value, 'Cofins retido da nota');
  AssertMoeda(7, FNFSe.VRetCsll.Value, 'CSLL retida da nota');
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpcRetido);
  AssertMoeda(2, FNFSe.VIss.Value, 'ISS da nota');
end;

procedure TTestNFSeCalculoAplicadorService.DeveAplicarLegadoComPisCofinsZerados;
begin
  CriarSaida(sccNormal2027, True, False, False);

  AplicarCalculo(True);

  Assert.IsTrue(FNFSe.PCVPis.IsNull);
  Assert.IsTrue(FNFSe.PCVCofins.IsNull);
  Assert.IsTrue(FNFSe.TribIssQn = tiExportacao);
  Assert.IsTrue(FNFSe.TpRetIssQn = trRetidoPeloTomador);
  AssertMoeda(10, FNFSe.VIss.Value, 'ISS aplicado');
  AssertMoeda(8, FNFSe.VRetPis.Value, 'PIS retido aplicado');
  AssertMoeda(9, FNFSe.VRetCofins.Value, 'Cofins retida aplicada');
  AssertMoeda(11, FNFSe.VRetCsll.Value, 'CSLL retida aplicada');
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpcNaoRetido);
end;

procedure TTestNFSeCalculoAplicadorService.DeveAplicarLegadoComPisCofinsCalculados;
begin
  CriarSaida(sccAnterior, False, False, False);

  AplicarCalculo(True);

  AssertMoeda(6, FNFSe.PCVPis.Value, 'PIS aplicado');
  AssertMoeda(28, FNFSe.PCVCofins.Value, 'Cofins aplicado');
  AssertMoeda(200, FNFSe.PCVBcPisCofins.Value, 'Base aplicada');
  Assert.AreEqual('02', FNFSe.PCCst.Value);
  Assert.IsTrue(FNFSe.TpRetPisCofins = trpcNaoRetido);
  AssertMoeda(8, FNFSe.VRetPis.Value, 'PIS retido aplicado');
  AssertMoeda(9, FNFSe.VRetCofins.Value, 'Cofins retida aplicada');
  AssertMoeda(11, FNFSe.VRetCsll.Value, 'CSLL retida aplicada');
  Assert.IsTrue(FNFSe.PCCorteSit = sccAnterior);
end;

procedure TTestNFSeCalculoAplicadorService.NaoDeveAlterarACompetenciaDaNota;
begin
  FNFSe.DCompet := DateNullable.Create(EncodeDate(2026, 12, 31));
  CriarSaida(sccPendente, True, False, False);

  AplicarCalculo(True);
  Assert.IsTrue(FNFSe.DCompet.IsEqualTo(DateNullable.Create(EncodeDate(2026, 12, 31))));

  FreeAndNil(FSaida);
  FreeAndNil(FTribAprox);
  CriarSaida(sccNenhuma, False, False, False);

  AplicarCalculo(False);
  Assert.IsTrue(FNFSe.DCompet.IsEqualTo(DateNullable.Create(EncodeDate(2026, 12, 31))));
end;

procedure TTestNFSeCalculoAplicadorService.DeveGravarPendenteEConservarPisCofinsDoCalculoCompletoSemAlterarCompetencia;
begin
  FNFSe.PCCorteSit := sccNenhuma;
  FNFSe.DCompet := DateNullable.Create(EncodeDate(2027, 1, 1));
  CriarSaida(sccPendente, False, False, False);

  AplicarCalculo(True);

  Assert.IsTrue(FNFSe.PCCorteSit = sccPendente);
  AssertMoeda(6, FNFSe.PCVPis.Value, 'PIS proprio preservado no calculo completo');
  AssertMoeda(28, FNFSe.PCVCofins.Value, 'Cofins propria preservada no calculo completo');
  Assert.AreEqual('02', FNFSe.PCCst.Value);
  Assert.IsTrue(FNFSe.DCompet.IsEqualTo(DateNullable.Create(EncodeDate(2027, 1, 1))));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestNFSeCalculoAplicadorService);

end.
