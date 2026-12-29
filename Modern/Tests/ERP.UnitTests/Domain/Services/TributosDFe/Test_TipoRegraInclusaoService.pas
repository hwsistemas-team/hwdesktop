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
  end;

implementation

procedure Conferir(AEmissaoPropria, ADevolucao, AEmInclusao,
  ATemOperacaoInterna: Boolean; AEsperado: TipoRegraTributoDFeEnum);
begin
  Assert.AreEqual(Ord(AEsperado), Ord(TipoRegraInclusaoService.Padrao(
    AEmissaoPropria, ADevolucao, AEmInclusao, ATemOperacaoInterna)));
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

initialization
  TDUnitX.RegisterTestFixture(TTestTipoRegraInclusaoService);

end.
