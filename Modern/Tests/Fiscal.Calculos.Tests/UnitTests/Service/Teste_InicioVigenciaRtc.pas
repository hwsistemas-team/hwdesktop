unit Teste_InicioVigenciaRtc;

interface

uses
  DUnitX.TestFramework,
  InicioVigenciaRtcUnit;

type
  [TestFixture]
  TTest_InicioVigenciaRtc = class
  private
    procedure RegistrarMarco(const AData: TDate);
  public
    [TearDown]
    procedure TearDown;

    [Test]
    procedure teste_SemProvedor_UsaADataDaCalculadoraJava;

    [Test]
    procedure teste_CalculaIS_SemProvedor_MensagemIgualAoJava;

    [Test]
    procedure teste_CalculaIS_AntesDoMarco_CalculaComoNoJava;

    [Test]
    procedure teste_InicioDoImpostoSeletivo_IndependenteDoIbsCbs;

    [Test]
    procedure teste_CalculaIbsCbs_FevereiroAntesDoMarco_DeduzPisCofins;

    [Test]
    procedure teste_CalculaIbsCbs_PisCofinsNoMarco_MensagemCitaADataDoMarco;
  end;

implementation

uses
  System.SysUtils,
  CalcularBaseCalculoModelUnit,
  CalculoBaseCalculoServiceUnit,
  ICalculoBaseCalculoServiceUnit;

type
  TInicioVigenciaRtcProviderFixo = class(TInterfacedObject, IInicioVigenciaRtcProvider)
  private
    FDataIbsCbs: TDate;
    FDataImpostoSeletivo: TDate;
  public
    constructor Create(const ADataIbsCbs, ADataImpostoSeletivo: TDate);
    function ObterIbsCbs: TDate;
    function ObterImpostoSeletivo: TDate;
  end;

constructor TInicioVigenciaRtcProviderFixo.Create(const ADataIbsCbs, ADataImpostoSeletivo: TDate);
begin
  inherited Create;
  FDataIbsCbs := ADataIbsCbs;
  FDataImpostoSeletivo := ADataImpostoSeletivo;
end;

function TInicioVigenciaRtcProviderFixo.ObterIbsCbs: TDate;
begin
  Result := FDataIbsCbs;
end;

function TInicioVigenciaRtcProviderFixo.ObterImpostoSeletivo: TDate;
begin
  Result := FDataImpostoSeletivo;
end;

function ModeloIS(const AData: TDate): BaseCalculoISMercadoriasModel;
begin
  Result := BaseCalculoISMercadoriasModel.CreatePorData(AData, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
end;

function ModeloIbsCbs(const AData: TDate): BaseCalculoIbsCbsModel;
begin
  Result := BaseCalculoIbsCbsModel.CreatePorData(AData, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 14, 0, 0);
end;

{ TTest_InicioVigenciaRtc }

procedure TTest_InicioVigenciaRtc.RegistrarMarco(const AData: TDate);
begin
  InicioVigenciaRtc.Registrar(TInicioVigenciaRtcProviderFixo.Create(AData, AData));
end;

procedure TTest_InicioVigenciaRtc.TearDown;
begin
  InicioVigenciaRtc.Registrar(nil);
end;

procedure TTest_InicioVigenciaRtc.teste_SemProvedor_UsaADataDaCalculadoraJava;
begin
  Assert.AreEqual('2027-01-01', FormatDateTime('yyyy-mm-dd', InicioVigenciaRtc.DataIbsCbs));
  Assert.IsTrue(InicioVigenciaRtc.AntesDoInicioIbsCbsFatoGerador(2026, 0));
  Assert.IsFalse(InicioVigenciaRtc.AntesDoInicioIbsCbsFatoGerador(2027, 0));
end;

procedure TTest_InicioVigenciaRtc.teste_CalculaIS_SemProvedor_MensagemIgualAoJava;
var
  Servico: ICalculoBaseCalculoService;
begin
  Servico := CalculoBaseCalculoService.Create;

  Assert.WillRaiseWithMessage(
    procedure
    begin
      Servico.CalculaIS(BaseCalculoISMercadoriasModel.Create(2026, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0));
    end,
    Exception,
    'Para IS, o ano do fato gerador deve ser 2027 ou superior');
end;

procedure TTest_InicioVigenciaRtc.teste_CalculaIS_AntesDoMarco_CalculaComoNoJava;
var
  Servico: ICalculoBaseCalculoService;
begin
  // Antes do marco do IS a base é calculada quando pedida; só o ano 2027 do Java limita (DEC-13).
  RegistrarMarco(EncodeDate(2027, 3, 1));
  Servico := CalculoBaseCalculoService.Create;

  Assert.AreEqual(100.0, Double(Servico.CalculaIS(ModeloIS(EncodeDate(2027, 2, 28)))), 0.0001);
  Assert.WillRaiseWithMessage(
    procedure
    begin
      Servico.CalculaIS(ModeloIS(EncodeDate(2026, 12, 31)));
    end,
    Exception,
    'Para IS, o ano do fato gerador deve ser 2027 ou superior');
end;

procedure TTest_InicioVigenciaRtc.teste_InicioDoImpostoSeletivo_IndependenteDoIbsCbs;
begin
  InicioVigenciaRtc.Registrar(TInicioVigenciaRtcProviderFixo.Create(EncodeDate(2027, 3, 1), EncodeDate(2027, 7, 1)));

  Assert.IsFalse(InicioVigenciaRtc.AntesDoInicioIbsCbs(EncodeDate(2027, 3, 1)));
  Assert.IsTrue(InicioVigenciaRtc.AntesDoInicioImpostoSeletivo(EncodeDate(2027, 6, 30)));
  Assert.IsFalse(InicioVigenciaRtc.AntesDoInicioImpostoSeletivo(EncodeDate(2027, 7, 1)));
end;

procedure TTest_InicioVigenciaRtc.teste_CalculaIbsCbs_FevereiroAntesDoMarco_DeduzPisCofins;
var
  Servico: ICalculoBaseCalculoService;
begin
  RegistrarMarco(EncodeDate(2027, 3, 1));
  Servico := CalculoBaseCalculoService.Create;

  Assert.AreEqual(83.0, Double(Servico.CalculaIbsCbs(ModeloIbsCbs(EncodeDate(2027, 2, 28)))), 0.0001);
end;

procedure TTest_InicioVigenciaRtc.teste_CalculaIbsCbs_PisCofinsNoMarco_MensagemCitaADataDoMarco;
var
  Servico: ICalculoBaseCalculoService;
begin
  RegistrarMarco(EncodeDate(2027, 3, 1));
  Servico := CalculoBaseCalculoService.Create;

  Assert.WillRaiseWithMessage(
    procedure
    begin
      Servico.CalculaIbsCbs(ModeloIbsCbs(EncodeDate(2027, 3, 1)));
    end,
    Exception,
    'PIS e/ou COFINS não devem ser informados a partir de 01/03/2027');
end;

initialization
  TDUnitX.RegisterTestFixture(TTest_InicioVigenciaRtc);

end.
