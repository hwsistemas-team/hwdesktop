unit Test_MarcoFiscalPadraoRegistry;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  MarcoFiscalTypesUnit,
  MarcoFiscalPadraoRegistryUnit;

type
  [TestFixture]
  TTestMarcoFiscalPadraoRegistry = class
  public
    [Test]
    procedure DeveRetornarPadraoDaNt009ComDatasAprovadas;

    [Test]
    procedure DeveRetornarPadraoDaNt2026005SnComDatasAprovadas;

    [Test]
    procedure DeveRetornarPadraoDoCortePisCofinsComDatasDeProducaoEHomologacao;

    [Test]
    procedure DeveRetornarPadraoDaVigenciaDoIbsCbsEmMarcoDe2027;

    [Test]
    procedure DeveRetornarPadraoDaVigenciaDoImpostoSeletivoEmMarcoDe2027;

    [Test]
    procedure DeveRetornarFalsoParaChaveDesconhecida;

    [Test]
    procedure DeveRetornarFalsoParaChaveVazia;
  end;

implementation

uses
  MarcoFiscalConstantsUnit;

procedure TTestMarcoFiscalPadraoRegistry.DeveRetornarPadraoDaNt009ComDatasAprovadas;
var
  Padrao: MarcoFiscalPadrao;
begin
  Assert.IsTrue(MarcoFiscalPadraoRegistry.TentarObter(
    ChaveMarcoFiscal.Create(CHAVE_NFSE_NT009_CINDOP), Padrao));

  Assert.AreEqual(CHAVE_NFSE_NT009_CINDOP, Padrao.Chave);
  Assert.AreEqual(EncodeDate(2026, 12, 7), Padrao.VigenciaProducao);
  Assert.AreEqual(EncodeDate(2026, 11, 28), Padrao.VigenciaHomologacao);
  Assert.AreEqual('2026-12-07', FormatDateTime('yyyy-mm-dd', Padrao.VigenciaProducao));
  Assert.AreEqual('2026-11-28', FormatDateTime('yyyy-mm-dd', Padrao.VigenciaHomologacao));
end;

procedure TTestMarcoFiscalPadraoRegistry.DeveRetornarPadraoDaNt2026005SnComDatasAprovadas;
var
  Padrao: MarcoFiscalPadrao;
begin
  Assert.IsTrue(MarcoFiscalPadraoRegistry.TentarObter(
    ChaveMarcoFiscal.Create(CHAVE_NFE_NT2026005_SN), Padrao));

  Assert.AreEqual(CHAVE_NFE_NT2026005_SN, Padrao.Chave);
  Assert.AreEqual(EncodeDate(2027, 3, 1), Padrao.VigenciaProducao);
  Assert.AreEqual(EncodeDate(2026, 12, 1), Padrao.VigenciaHomologacao);
  Assert.AreEqual('2027-03-01', FormatDateTime('yyyy-mm-dd', Padrao.VigenciaProducao));
  Assert.AreEqual('2026-12-01', FormatDateTime('yyyy-mm-dd', Padrao.VigenciaHomologacao));
end;

procedure TTestMarcoFiscalPadraoRegistry.DeveRetornarPadraoDoCortePisCofinsComDatasDeProducaoEHomologacao;
var
  Padrao: MarcoFiscalPadrao;
begin
  Assert.IsTrue(MarcoFiscalPadraoRegistry.TentarObter(
    ChaveMarcoFiscal.Create(CHAVE_PISCOFINS_EXTINCAO_CORTE), Padrao));

  Assert.AreEqual(CHAVE_PISCOFINS_EXTINCAO_CORTE, Padrao.Chave);
  Assert.AreEqual(EncodeDate(2027, 3, 1), Padrao.VigenciaProducao);
  Assert.AreEqual(EncodeDate(2027, 3, 1), Padrao.VigenciaHomologacao);
  Assert.AreEqual('2027-03-01', FormatDateTime('yyyy-mm-dd', Padrao.VigenciaProducao));
  Assert.AreEqual('2027-03-01', FormatDateTime('yyyy-mm-dd', Padrao.VigenciaHomologacao));
end;

procedure TTestMarcoFiscalPadraoRegistry.DeveRetornarPadraoDaVigenciaDoIbsCbsEmMarcoDe2027;
var
  Padrao: MarcoFiscalPadrao;
begin
  Assert.IsTrue(MarcoFiscalPadraoRegistry.TentarObter(
    ChaveMarcoFiscal.Create(CHAVE_RTC_IBSCBS_VIGENCIA), Padrao));

  Assert.AreEqual('RTC.IBSCBS.VIGENCIA', Padrao.Chave);
  Assert.AreEqual('2027-03-01', FormatDateTime('yyyy-mm-dd', Padrao.VigenciaProducao));
  Assert.AreEqual('2027-03-01', FormatDateTime('yyyy-mm-dd', Padrao.VigenciaHomologacao));
end;

procedure TTestMarcoFiscalPadraoRegistry.DeveRetornarPadraoDaVigenciaDoImpostoSeletivoEmMarcoDe2027;
var
  Padrao: MarcoFiscalPadrao;
begin
  Assert.IsTrue(MarcoFiscalPadraoRegistry.TentarObter(
    ChaveMarcoFiscal.Create(CHAVE_RTC_IS_VIGENCIA), Padrao));

  Assert.AreEqual('RTC.IS.VIGENCIA', Padrao.Chave);
  Assert.AreEqual('2027-03-01', FormatDateTime('yyyy-mm-dd', Padrao.VigenciaProducao));
  Assert.AreEqual('2027-03-01', FormatDateTime('yyyy-mm-dd', Padrao.VigenciaHomologacao));
end;

procedure TTestMarcoFiscalPadraoRegistry.DeveRetornarFalsoParaChaveDesconhecida;
var
  Padrao: MarcoFiscalPadrao;
begin
  Assert.IsFalse(MarcoFiscalPadraoRegistry.TentarObter(
    ChaveMarcoFiscal.Create('OUTRA.CAPACIDADE'), Padrao));

  Assert.AreEqual('', Padrao.Chave);
  Assert.IsTrue(Padrao.VigenciaProducao = 0);
  Assert.IsTrue(Padrao.VigenciaHomologacao = 0);
end;

procedure TTestMarcoFiscalPadraoRegistry.DeveRetornarFalsoParaChaveVazia;
var
  Padrao: MarcoFiscalPadrao;
begin
  Assert.IsFalse(MarcoFiscalPadraoRegistry.TentarObter(
    ChaveMarcoFiscal.Create('   '), Padrao));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestMarcoFiscalPadraoRegistry);

end.
