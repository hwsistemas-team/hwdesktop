unit Test_ConformidadeCalculadoraPisCofins;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  ICalculoBaseCalculoServiceUnit,
  CalcularBaseCalculoModelUnit,
  CalculoBaseCalculoServiceUnit,
  CalculadoraFiscalLimitesUnit;

type
  [TestFixture]
  TTestConformidadeCalculadoraPisCofins = class
  private
    FCalculadora: ICalculoBaseCalculoService;

    function Modelo(AAno: SmallInt; APis, ACofins: Currency): BaseCalculoIbsCbsModel;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveAceitarPisCofinsProprioEm2026;

    [Test]
    procedure DeveRecusarPisCofinsProprioEm2027;

    [Test]
    procedure DeveRecusarSomentePisEm2027;

    [Test]
    procedure DeveRecusarSomenteCofinsEm2027;

    [Test]
    procedure DeveAceitarPisCofinsZeradosEm2027;

    [Test]
    procedure DeveRecusarCbsIbsEm2025;

    [Test]
    procedure DeveAceitarCbsIbsEm2026;

    [Test]
    procedure DeveDeduzirPisCofinsApenasAntesDe2027;

    [Test]
    procedure DeveManterConstantesEspelhadasIgualAsDaCalculadora;
  end;

implementation

{ TTestConformidadeCalculadoraPisCofins }

procedure TTestConformidadeCalculadoraPisCofins.Setup;
begin
  FCalculadora := CalculoBaseCalculoService.Create;
end;

procedure TTestConformidadeCalculadoraPisCofins.TearDown;
begin
  FCalculadora := nil;
end;

function TTestConformidadeCalculadoraPisCofins.Modelo(
  AAno: SmallInt; APis, ACofins: Currency): BaseCalculoIbsCbsModel;
begin
  Result := BaseCalculoIbsCbsModel.Create(
    AAno, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, APis, ACofins, 0, 0);
end;

procedure TTestConformidadeCalculadoraPisCofins.DeveAceitarPisCofinsProprioEm2026;
begin
  Assert.AreEqual(83.0, Double(FCalculadora.CalculaIbsCbs(Modelo(2026, 3, 14))), 0.0001);
end;

procedure TTestConformidadeCalculadoraPisCofins.DeveRecusarPisCofinsProprioEm2027;
begin
  Assert.WillRaise(
    procedure
    begin
      FCalculadora.CalculaIbsCbs(Modelo(2027, 3, 14));
    end,
    Exception);
end;

procedure TTestConformidadeCalculadoraPisCofins.DeveRecusarSomentePisEm2027;
begin
  Assert.WillRaise(
    procedure
    begin
      FCalculadora.CalculaIbsCbs(Modelo(2027, 3, 0));
    end,
    Exception);
end;

procedure TTestConformidadeCalculadoraPisCofins.DeveRecusarSomenteCofinsEm2027;
begin
  Assert.WillRaise(
    procedure
    begin
      FCalculadora.CalculaIbsCbs(Modelo(2027, 0, 14));
    end,
    Exception);
end;

procedure TTestConformidadeCalculadoraPisCofins.DeveAceitarPisCofinsZeradosEm2027;
begin
  Assert.AreEqual(100.0, Double(FCalculadora.CalculaIbsCbs(Modelo(2027, 0, 0))), 0.0001);
end;

procedure TTestConformidadeCalculadoraPisCofins.DeveRecusarCbsIbsEm2025;
begin
  Assert.WillRaise(
    procedure
    begin
      FCalculadora.CalculaIbsCbs(Modelo(2025, 0, 0));
    end,
    Exception);
end;

procedure TTestConformidadeCalculadoraPisCofins.DeveAceitarCbsIbsEm2026;
begin
  Assert.AreEqual(100.0, Double(FCalculadora.CalculaIbsCbs(Modelo(2026, 0, 0))), 0.0001);
end;

procedure TTestConformidadeCalculadoraPisCofins.DeveDeduzirPisCofinsApenasAntesDe2027;
begin
  Assert.AreEqual(83.0, Double(FCalculadora.CalculaIbsCbs(Modelo(2026, 3, 14))), 0.0001);
  Assert.AreEqual(100.0, Double(FCalculadora.CalculaIbsCbs(Modelo(2027, 0, 0))), 0.0001);
end;

procedure TTestConformidadeCalculadoraPisCofins.DeveManterConstantesEspelhadasIgualAsDaCalculadora;
begin
  Assert.AreEqual(2027, ANO_LIMITE_PIS_COFINS_CALCULADORA);
  Assert.AreEqual(2026, ANO_INICIO_IBS_CBS_CALCULADORA);

  FCalculadora.CalculaIbsCbs(Modelo(ANO_LIMITE_PIS_COFINS_CALCULADORA - 1, 3, 14));

  Assert.WillRaise(
    procedure
    begin
      FCalculadora.CalculaIbsCbs(Modelo(ANO_LIMITE_PIS_COFINS_CALCULADORA, 3, 14));
    end,
    Exception);

  Assert.WillRaise(
    procedure
    begin
      FCalculadora.CalculaIbsCbs(Modelo(ANO_INICIO_IBS_CBS_CALCULADORA - 1, 0, 0));
    end,
    Exception);

  FCalculadora.CalculaIbsCbs(Modelo(ANO_INICIO_IBS_CBS_CALCULADORA, 0, 0));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestConformidadeCalculadoraPisCofins);

end.
