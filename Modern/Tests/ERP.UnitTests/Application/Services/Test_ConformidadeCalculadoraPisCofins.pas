unit Test_ConformidadeCalculadoraPisCofins;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  ICalculoBaseCalculoServiceUnit,
  CalcularBaseCalculoModelUnit,
  CalculoBaseCalculoServiceUnit,
  InicioVigenciaRtcUnit;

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
    procedure DeveSeguirOMarcoDaVigenciaRtcPelaDataDoFatoGerador;
  end;

implementation

uses
  FakeInicioVigenciaRtcProviderUnit;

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

procedure TTestConformidadeCalculadoraPisCofins.DeveSeguirOMarcoDaVigenciaRtcPelaDataDoFatoGerador;
var
  Fevereiro, Marco: BaseCalculoIbsCbsModel;
begin
  InicioVigenciaRtc.Registrar(TFakeInicioVigenciaRtcProvider.Create(EncodeDate(2027, 3, 1)));
  try
    Fevereiro := BaseCalculoIbsCbsModel.CreatePorData(EncodeDate(2027, 2, 28),
      100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 14, 0, 0);
    Marco := BaseCalculoIbsCbsModel.CreatePorData(EncodeDate(2027, 3, 1),
      100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 14, 0, 0);

    Assert.AreEqual(83.0, Double(FCalculadora.CalculaIbsCbs(Fevereiro)), 0.0001);

    Assert.WillRaise(
      procedure
      begin
        FCalculadora.CalculaIbsCbs(Marco);
      end,
      Exception);
  finally
    InicioVigenciaRtc.Registrar(nil);
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestConformidadeCalculadoraPisCofins);

end.
