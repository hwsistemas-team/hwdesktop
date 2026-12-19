unit Test_DecisaoCortePisCofinsService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  MarcoFiscalTypesUnit,
  DecisaoCortePisCofinsTypesUnit,
  IDecisaoCortePisCofinsServiceUnit,
  IMarcoFiscalVigenciaResolverUnit,
  DecisaoCortePisCofinsServiceUnit,
  FakeMarcoFiscalRepositoryUnit,
  FakeErrorLoggerUnit;

type
  [TestFixture]
  TTestDecisaoCortePisCofinsService = class
  private
    FRepository: TFakeMarcoFiscalRepository;
    FLogger: TFakeErrorLogger;
    FResolver: IMarcoFiscalVigenciaResolver;
    FService: IDecisaoCortePisCofinsService;

    function Decidir(
      const ADataFatoGerador: TDate;
      const ADataIndicio: TDate = 0
    ): TSituacaoCortePisCofins;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveLevantarExcecaoQuandoDataAusenteSemChamarResolver;

    [Test]
    procedure DeveLevantarExcecaoParaDataNegativa;

    [Test]
    procedure DeveAplicarAntesDoMarcoNoLimite;

    [Test]
    procedure DeveExtinguirNoDiaDoMarcoEDepois;

    [Test]
    procedure DeveRetornarIndicioArt408QuandoIndicioAnteriorAoMarco;

    [Test]
    procedure NaoDeveGerarIndicioQuandoIndicioIgualAoMarco;

    [Test]
    procedure NaoDeveGerarIndicioQuandoIndicioPosteriorAoMarco;

    [Test]
    procedure NaoDeveGerarIndicioQuandoFatoGeradorAnteriorAoMarco;

    [Test]
    procedure DevePrevalecerMarcoLocalSobreOPadrao;

    [Test]
    procedure DeveChamarResolverComChaveAmbienteProducaoEData;

    [Test]
    procedure NaoDeveChamarResolverComDataAusenteUsandoFake;

    [Test]
    procedure DeveDecidirPelaDataDoFatoGeradorSemUsarDataAtual;

    [Test]
    procedure DeveMapearOrdinaisDaSituacaoConferenciaCorte;
  end;

implementation

uses
  MarcoFiscalVigenciaResolverUnit,
  FakeMarcoFiscalVigenciaResolverUnit,
  MarcoFiscalConstantsUnit;

procedure TTestDecisaoCortePisCofinsService.Setup;
begin
  FRepository := TFakeMarcoFiscalRepository.Create;
  FLogger := TFakeErrorLogger.Create;
  FResolver := MarcoFiscalVigenciaResolver.Create(FRepository, FLogger);
  FService := DecisaoCortePisCofinsService.Create(FResolver);
end;

procedure TTestDecisaoCortePisCofinsService.TearDown;
begin
  FService := nil;
  FResolver := nil;
  FLogger.Free;
  FRepository.Free;
end;

function TTestDecisaoCortePisCofinsService.Decidir(
  const ADataFatoGerador: TDate;
  const ADataIndicio: TDate
): TSituacaoCortePisCofins;
begin
  Result := FService.Decidir(ADataFatoGerador, ADataIndicio);
end;

procedure TTestDecisaoCortePisCofinsService.DeveLevantarExcecaoQuandoDataAusenteSemChamarResolver;
begin
  Assert.WillRaise(
    procedure
    begin
      Decidir(0);
    end,
    Exception);

  Assert.IsTrue(FRepository.ChamadasLeitura = 0);
end;

procedure TTestDecisaoCortePisCofinsService.DeveLevantarExcecaoParaDataNegativa;
begin
  Assert.WillRaise(
    procedure
    begin
      Decidir(-1);
    end,
    Exception);

  Assert.IsTrue(FRepository.ChamadasLeitura = 0);
end;

procedure TTestDecisaoCortePisCofinsService.DeveAplicarAntesDoMarcoNoLimite;
begin
  Assert.IsTrue(Decidir(EncodeDate(2026, 12, 31)) = scpAplica);
end;

procedure TTestDecisaoCortePisCofinsService.DeveExtinguirNoDiaDoMarcoEDepois;
begin
  Assert.IsTrue(Decidir(EncodeDate(2027, 1, 1)) = scpExtinto);
  Assert.IsTrue(Decidir(EncodeDate(2027, 6, 15)) = scpExtinto);
end;

procedure TTestDecisaoCortePisCofinsService.DeveRetornarIndicioArt408QuandoIndicioAnteriorAoMarco;
begin
  Assert.IsTrue(Decidir(EncodeDate(2027, 1, 1), EncodeDate(2026, 6, 15)) = scpIndicioArt408);
end;

procedure TTestDecisaoCortePisCofinsService.NaoDeveGerarIndicioQuandoIndicioIgualAoMarco;
begin
  Assert.IsTrue(Decidir(EncodeDate(2027, 1, 10), EncodeDate(2027, 1, 1)) = scpExtinto);
end;

procedure TTestDecisaoCortePisCofinsService.NaoDeveGerarIndicioQuandoIndicioPosteriorAoMarco;
begin
  Assert.IsTrue(Decidir(EncodeDate(2027, 2, 10), EncodeDate(2027, 1, 15)) = scpExtinto);
end;

procedure TTestDecisaoCortePisCofinsService.NaoDeveGerarIndicioQuandoFatoGeradorAnteriorAoMarco;
begin
  Assert.IsTrue(Decidir(EncodeDate(2026, 12, 31), EncodeDate(2026, 11, 15)) = scpAplica);
end;

procedure TTestDecisaoCortePisCofinsService.DevePrevalecerMarcoLocalSobreOPadrao;
begin
  FRepository.ConfigurarMarco(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    EncodeDate(2027, 4, 1), EncodeDate(2027, 3, 1), 7);

  Assert.IsTrue(Decidir(EncodeDate(2027, 1, 15)) = scpAplica);
  Assert.IsTrue(Decidir(EncodeDate(2027, 4, 1)) = scpExtinto);
  Assert.IsTrue(Decidir(EncodeDate(2027, 4, 1), EncodeDate(2027, 3, 31)) = scpIndicioArt408);
end;

procedure TTestDecisaoCortePisCofinsService.DeveChamarResolverComChaveAmbienteProducaoEData;
var
  FakeResolver: TFakeMarcoFiscalVigenciaResolver;
  Servico: IDecisaoCortePisCofinsService;
  Situacao: TSituacaoCortePisCofins;
begin
  FakeResolver := TFakeMarcoFiscalVigenciaResolver.Create;
  FakeResolver.ConfigurarResultado(ResultadoVigenciaFiscal.Create(
    fmfLocal, amaInativaAntesDoMarco, DataVigencia.Create(EncodeDate(2027, 1, 1)), 'fake'));
  Servico := DecisaoCortePisCofinsService.Create(FakeResolver);

  Situacao := Servico.Decidir(EncodeDate(2026, 12, 31));

  Assert.IsTrue(Situacao = scpAplica);
  Assert.IsTrue(FakeResolver.Chamadas = 1);
  Assert.AreEqual(CHAVE_PISCOFINS_EXTINCAO_CORTE, FakeResolver.UltimaChave);
  Assert.IsTrue(FakeResolver.UltimoAmbiente.Tipo = aeProducao);
  Assert.AreEqual(EncodeDate(2026, 12, 31), FakeResolver.UltimaData);
end;

procedure TTestDecisaoCortePisCofinsService.NaoDeveChamarResolverComDataAusenteUsandoFake;
var
  FakeResolver: TFakeMarcoFiscalVigenciaResolver;
  Servico: IDecisaoCortePisCofinsService;
begin
  FakeResolver := TFakeMarcoFiscalVigenciaResolver.Create;
  Servico := DecisaoCortePisCofinsService.Create(FakeResolver);

  Assert.WillRaise(
    procedure
    begin
      Servico.Decidir(0);
    end,
    Exception);

  Assert.IsTrue(FakeResolver.Chamadas = 0);
end;

procedure TTestDecisaoCortePisCofinsService.DeveDecidirPelaDataDoFatoGeradorSemUsarDataAtual;
begin
  FRepository.ConfigurarMarco(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    EncodeDate(2020, 1, 1), EncodeDate(2020, 1, 1), 1);

  Assert.IsTrue(Decidir(EncodeDate(2019, 12, 31)) = scpAplica);
  Assert.IsTrue(Decidir(EncodeDate(2020, 1, 1)) = scpExtinto);
end;

procedure TTestDecisaoCortePisCofinsService.DeveMapearOrdinaisDaSituacaoConferenciaCorte;
begin
  Assert.AreEqual(0, Ord(sccNenhuma));
  Assert.AreEqual(1, Ord(sccPendente));
  Assert.AreEqual(2, Ord(sccNormal2027));
  Assert.AreEqual(3, Ord(sccAnterior));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestDecisaoCortePisCofinsService);

end.
