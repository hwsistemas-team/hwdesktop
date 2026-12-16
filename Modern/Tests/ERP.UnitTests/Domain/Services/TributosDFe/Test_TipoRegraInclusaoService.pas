unit Test_TipoRegraInclusaoService;

interface

uses
  DUnitX.TestFramework,
  TipoRegraTributoDFeEnumUnit,
  TipoRegraInclusaoServiceUnit;

type
  [TestFixture]
  TTestTipoRegraInclusaoService = class
  public
    [Test]
    procedure DeveSerAutomaticaNaEmissaoPropria;
    [Test]
    procedure DeveSerAutomaticaNaInclusaoDeDevolucaoPropria;
    [Test]
    procedure DeveSerNenhumaNaDevolucaoPropriaSemInclusao;
    [Test]
    procedure DeveSerAutomaticaNaInclusaoDeTerceiroComOperacao;
    [Test]
    procedure DeveSerNenhumaNaInclusaoDeTerceiroSemOperacao;
    [Test]
    procedure DeveSerNenhumaNoTerceiroSemInclusao;
    [Test]
    procedure DeveSerAutomaticaNoVeiculoDeTerceiro;
    [Test]
    procedure NaoDeveMudarVeiculoDeEmissaoPropria;
    [Test]
    procedure DeveSerAutomaticaNaDespesaDeTerceiro;
    [Test]
    procedure NaoDeveMudarDespesaDeEmissaoPropria;
  end;

implementation

procedure Conferir(AEmissaoPropria, ADevolucao, AEmInclusao,
  ATemOperacaoInterna: Boolean; AEsperado: TipoRegraTributoDFeEnum;
  AVeiculo: Boolean = False; ADespesa: Boolean = False);
begin
  Assert.AreEqual(Ord(AEsperado), Ord(TipoRegraInclusaoService.Padrao(
    AEmissaoPropria, ADevolucao, AEmInclusao, ATemOperacaoInterna, AVeiculo,
    ADespesa)));
end;

procedure TTestTipoRegraInclusaoService.DeveSerAutomaticaNaEmissaoPropria;
begin
  Conferir(True, False, True, True, tctAutomatica);
  Conferir(True, False, False, False, tctAutomatica);
end;

procedure TTestTipoRegraInclusaoService.DeveSerAutomaticaNaInclusaoDeDevolucaoPropria;
begin
  Conferir(True, True, True, True, tctAutomatica);
  Conferir(True, True, True, False, tctAutomatica);
end;

procedure TTestTipoRegraInclusaoService.DeveSerNenhumaNaDevolucaoPropriaSemInclusao;
begin
  Conferir(True, True, False, True, tctNenhuma);
end;

procedure TTestTipoRegraInclusaoService.DeveSerAutomaticaNaInclusaoDeTerceiroComOperacao;
begin
  Conferir(False, False, True, True, tctAutomatica);
  Conferir(False, True, True, True, tctAutomatica);
end;

procedure TTestTipoRegraInclusaoService.DeveSerNenhumaNaInclusaoDeTerceiroSemOperacao;
begin
  Conferir(False, False, True, False, tctNenhuma);
end;

procedure TTestTipoRegraInclusaoService.DeveSerNenhumaNoTerceiroSemInclusao;
begin
  Conferir(False, False, False, True, tctNenhuma);
  Conferir(False, True, False, True, tctNenhuma);
end;

procedure TTestTipoRegraInclusaoService.DeveSerAutomaticaNoVeiculoDeTerceiro;
begin
  Conferir(False, False, False, True, tctAutomatica, True);
  Conferir(False, False, False, False, tctAutomatica, True);
  Conferir(False, False, True, False, tctAutomatica, True);
  Conferir(False, True, False, True, tctAutomatica, True);
end;

procedure TTestTipoRegraInclusaoService.NaoDeveMudarVeiculoDeEmissaoPropria;
begin
  Conferir(True, False, False, True, tctAutomatica, True);
  Conferir(True, True, False, True, tctNenhuma, True);
end;

procedure TTestTipoRegraInclusaoService.DeveSerAutomaticaNaDespesaDeTerceiro;
begin
  Conferir(False, False, False, True, tctAutomatica, False, True);
  Conferir(False, False, False, False, tctAutomatica, False, True);
  Conferir(False, False, True, False, tctAutomatica, False, True);
  Conferir(False, True, False, True, tctAutomatica, False, True);
end;

procedure TTestTipoRegraInclusaoService.NaoDeveMudarDespesaDeEmissaoPropria;
begin
  Conferir(True, False, False, True, tctAutomatica, False, True);
  Conferir(True, True, False, True, tctNenhuma, False, True);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestTipoRegraInclusaoService);

end.
