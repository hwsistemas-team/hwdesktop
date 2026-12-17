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
      const ADataIndicio: TDate = 0;
      const AOrigemData: string = 'Competência da NFS-e (dCompet)'
    ): DecisaoCortePisCofins;

    procedure AssertContem(const ATexto, ATrecho: string);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveRetornarDataAusenteSemChamarResolver;

    [Test]
    procedure DeveRetornarDataAusenteParaDataNegativa;

    [Test]
    procedure DeveRetornarMarcoIndisponivelQuandoNaoHaFonte;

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
    procedure DeveRegistrarDataOrigemFonteMarcoEFundamento;

    [Test]
    procedure DeveCriarDecisaoComPropriedadesInformadas;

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
  const ADataIndicio: TDate;
  const AOrigemData: string
): DecisaoCortePisCofins;
begin
  Result := FService.Decidir(ADataFatoGerador, AOrigemData, ADataIndicio);
end;

procedure TTestDecisaoCortePisCofinsService.AssertContem(
  const ATexto, ATrecho: string);
begin
  Assert.IsTrue(Pos(ATrecho, ATexto) > 0,
    'Esperado "' + ATrecho + '" em: ' + ATexto);
end;

procedure TTestDecisaoCortePisCofinsService.DeveRetornarDataAusenteSemChamarResolver;
var
  Decisao: DecisaoCortePisCofins;
begin
  Decisao := Decidir(0, 0, 'Competência da NFS-e (dCompet)');

  Assert.IsTrue(Decisao.Situacao = scpDataAusente);
  Assert.IsTrue(Decisao.DataFatoGerador = 0);
  Assert.AreEqual('Competência da NFS-e (dCompet)', Decisao.OrigemData);
  Assert.IsTrue(Decisao.FonteMarco = fmfNenhuma);
  Assert.IsFalse(Decisao.DataMarco.HasValue);
  Assert.IsTrue(Decisao.Fundamento <> '');
  Assert.IsTrue(FRepository.ChamadasLeitura = 0);
end;

procedure TTestDecisaoCortePisCofinsService.DeveRetornarDataAusenteParaDataNegativa;
var
  Decisao: DecisaoCortePisCofins;
begin
  Decisao := Decidir(-1, 0, 'origem');

  Assert.IsTrue(Decisao.Situacao = scpDataAusente);
  Assert.IsTrue(FRepository.ChamadasLeitura = 0);
end;

procedure TTestDecisaoCortePisCofinsService.DeveRetornarMarcoIndisponivelQuandoNaoHaFonte;
var
  FakeResolver: TFakeMarcoFiscalVigenciaResolver;
  Servico: IDecisaoCortePisCofinsService;
  Decisao: DecisaoCortePisCofins;
begin
  FakeResolver := TFakeMarcoFiscalVigenciaResolver.Create;
  FakeResolver.ConfigurarResultado(ResultadoVigenciaFiscal.Create(
    fmfNenhuma, amaInativaAntesDoMarco, DataVigencia.NullInstance, 'sem fonte'));
  Servico := DecisaoCortePisCofinsService.Create(FakeResolver);

  Decisao := Servico.Decidir(EncodeDate(2027, 1, 1), 'Competência da NFS-e (dCompet)', 0);

  Assert.IsTrue(Decisao.Situacao = scpMarcoIndisponivel);
  Assert.IsTrue(Decisao.FonteMarco = fmfNenhuma);
  Assert.IsFalse(Decisao.DataMarco.HasValue);
  Assert.AreEqual(EncodeDate(2027, 1, 1), Decisao.DataFatoGerador);
  Assert.IsTrue(Decisao.Fundamento <> '');
  AssertContem(Decisao.Fundamento, 'sem fonte');
  Assert.IsTrue(FakeResolver.Chamadas = 1);
  Assert.AreEqual(CHAVE_PISCOFINS_EXTINCAO_CORTE, FakeResolver.UltimaChave);
  Assert.IsTrue(FakeResolver.UltimoAmbiente.Tipo = aeProducao);
  Assert.AreEqual(EncodeDate(2027, 1, 1), FakeResolver.UltimaData);
end;

procedure TTestDecisaoCortePisCofinsService.DeveAplicarAntesDoMarcoNoLimite;
var
  Decisao: DecisaoCortePisCofins;
begin
  Decisao := Decidir(EncodeDate(2026, 12, 31));

  Assert.IsTrue(Decisao.Situacao = scpAplica);
  Assert.AreEqual(EncodeDate(2026, 12, 31), Decisao.DataFatoGerador);
  Assert.AreEqual('Competência da NFS-e (dCompet)', Decisao.OrigemData);
  Assert.IsTrue(Decisao.FonteMarco = fmfPadraoFonte);
  Assert.IsTrue(Decisao.DataMarco.HasValue);
  Assert.AreEqual(EncodeDate(2027, 1, 1), Decisao.DataMarco.Valor);
  AssertContem(Decisao.Fundamento, '31/12/2026');
  AssertContem(Decisao.Fundamento, 'Competência da NFS-e (dCompet)');
  AssertContem(Decisao.Fundamento, 'padrão de fonte do marco fiscal');
  AssertContem(Decisao.Fundamento, '01/01/2027');
end;

procedure TTestDecisaoCortePisCofinsService.DeveExtinguirNoDiaDoMarcoEDepois;
var
  Decisao: DecisaoCortePisCofins;
begin
  Decisao := Decidir(EncodeDate(2027, 1, 1));

  Assert.IsTrue(Decisao.Situacao = scpExtinto);
  Assert.IsTrue(Decisao.FonteMarco = fmfPadraoFonte);
  Assert.AreEqual(EncodeDate(2027, 1, 1), Decisao.DataMarco.Valor);
  AssertContem(Decisao.Fundamento, 'Fato gerador a partir do marco');

  Decisao := Decidir(EncodeDate(2027, 1, 2));
  Assert.IsTrue(Decisao.Situacao = scpExtinto);
end;

procedure TTestDecisaoCortePisCofinsService.DeveRetornarIndicioArt408QuandoIndicioAnteriorAoMarco;
var
  Decisao: DecisaoCortePisCofins;
begin
  Decisao := Decidir(EncodeDate(2027, 1, 1), EncodeDate(2026, 6, 15));

  Assert.IsTrue(Decisao.Situacao = scpIndicioArt408);
  Assert.AreEqual(EncodeDate(2027, 1, 1), Decisao.DataFatoGerador);
  Assert.AreEqual('Competência da NFS-e (dCompet)', Decisao.OrigemData);
  Assert.IsTrue(Decisao.FonteMarco = fmfPadraoFonte);
  Assert.AreEqual(EncodeDate(2027, 1, 1), Decisao.DataMarco.Valor);
  AssertContem(Decisao.Fundamento, '15/06/2026');
  AssertContem(Decisao.Fundamento, 'Indício do art. 408');
end;

procedure TTestDecisaoCortePisCofinsService.NaoDeveGerarIndicioQuandoIndicioIgualAoMarco;
var
  Decisao: DecisaoCortePisCofins;
begin
  Decisao := Decidir(EncodeDate(2027, 1, 1), EncodeDate(2027, 1, 1));

  Assert.IsTrue(Decisao.Situacao = scpExtinto);
end;

procedure TTestDecisaoCortePisCofinsService.NaoDeveGerarIndicioQuandoIndicioPosteriorAoMarco;
var
  Decisao: DecisaoCortePisCofins;
begin
  Decisao := Decidir(EncodeDate(2027, 2, 1), EncodeDate(2027, 1, 15));

  Assert.IsTrue(Decisao.Situacao = scpExtinto);
end;

procedure TTestDecisaoCortePisCofinsService.NaoDeveGerarIndicioQuandoFatoGeradorAnteriorAoMarco;
var
  Decisao: DecisaoCortePisCofins;
begin
  Decisao := Decidir(EncodeDate(2026, 12, 31), EncodeDate(2026, 6, 15));

  Assert.IsTrue(Decisao.Situacao = scpAplica);
end;

procedure TTestDecisaoCortePisCofinsService.DevePrevalecerMarcoLocalSobreOPadrao;
var
  Decisao: DecisaoCortePisCofins;
begin
  FRepository.ConfigurarMarco(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    EncodeDate(2027, 4, 1), EncodeDate(2027, 3, 1), 42);

  Decisao := Decidir(EncodeDate(2027, 3, 15));
  Assert.IsTrue(Decisao.Situacao = scpAplica);
  Assert.IsTrue(Decisao.FonteMarco = fmfLocal);
  Assert.AreEqual(EncodeDate(2027, 4, 1), Decisao.DataMarco.Valor);

  Decisao := Decidir(EncodeDate(2027, 4, 1));
  Assert.IsTrue(Decisao.Situacao = scpExtinto);
  Assert.IsTrue(Decisao.FonteMarco = fmfLocal);

  Decisao := Decidir(EncodeDate(2027, 4, 1), EncodeDate(2027, 2, 1));
  Assert.IsTrue(Decisao.Situacao = scpIndicioArt408);
end;

procedure TTestDecisaoCortePisCofinsService.DeveChamarResolverComChaveAmbienteProducaoEData;
var
  FakeResolver: TFakeMarcoFiscalVigenciaResolver;
  Servico: IDecisaoCortePisCofinsService;
  Decisao: DecisaoCortePisCofins;
begin
  FakeResolver := TFakeMarcoFiscalVigenciaResolver.Create;
  FakeResolver.ConfigurarResultado(ResultadoVigenciaFiscal.Create(
    fmfLocal, amaInativaAntesDoMarco, DataVigencia.Create(EncodeDate(2027, 1, 1)), 'fake'));
  Servico := DecisaoCortePisCofinsService.Create(FakeResolver);

  Decisao := Servico.Decidir(EncodeDate(2026, 12, 31), 'origem', 0);

  Assert.IsTrue(Decisao.Situacao = scpAplica);
  Assert.IsTrue(FakeResolver.Chamadas = 1);
  Assert.AreEqual(CHAVE_PISCOFINS_EXTINCAO_CORTE, FakeResolver.UltimaChave);
  Assert.IsTrue(FakeResolver.UltimoAmbiente.Tipo = aeProducao);
  Assert.AreEqual(EncodeDate(2026, 12, 31), FakeResolver.UltimaData);
end;

procedure TTestDecisaoCortePisCofinsService.NaoDeveChamarResolverComDataAusenteUsandoFake;
var
  FakeResolver: TFakeMarcoFiscalVigenciaResolver;
  Servico: IDecisaoCortePisCofinsService;
  Decisao: DecisaoCortePisCofins;
begin
  FakeResolver := TFakeMarcoFiscalVigenciaResolver.Create;
  Servico := DecisaoCortePisCofinsService.Create(FakeResolver);

  Decisao := Servico.Decidir(0, 'origem', 0);

  Assert.IsTrue(Decisao.Situacao = scpDataAusente);
  Assert.IsTrue(FakeResolver.Chamadas = 0);
end;

procedure TTestDecisaoCortePisCofinsService.DeveDecidirPelaDataDoFatoGeradorSemUsarDataAtual;
var
  Decisao: DecisaoCortePisCofins;
begin
  FRepository.ConfigurarMarco(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    EncodeDate(2020, 1, 1), EncodeDate(2020, 1, 1), 1);

  Decisao := Decidir(EncodeDate(2019, 12, 31));
  Assert.IsTrue(Decisao.Situacao = scpAplica);

  Decisao := Decidir(EncodeDate(2020, 1, 1));
  Assert.IsTrue(Decisao.Situacao = scpExtinto);
end;

procedure TTestDecisaoCortePisCofinsService.DeveRegistrarDataOrigemFonteMarcoEFundamento;
var
  Decisao: DecisaoCortePisCofins;
begin
  Decisao := Decidir(EncodeDate(2026, 12, 31), 0, 'Data de competência informada');

  Assert.AreEqual(EncodeDate(2026, 12, 31), Decisao.DataFatoGerador);
  Assert.AreEqual('Data de competência informada', Decisao.OrigemData);
  Assert.IsTrue(Decisao.FonteMarco = fmfPadraoFonte);
  Assert.AreEqual(EncodeDate(2027, 1, 1), Decisao.DataMarco.Valor);
  AssertContem(Decisao.Fundamento, 'Data: 31/12/2026');
  AssertContem(Decisao.Fundamento, 'origem: Data de competência informada');
  AssertContem(Decisao.Fundamento, 'fonte: padrão de fonte do marco fiscal');
  AssertContem(Decisao.Fundamento, 'marco: 01/01/2027');
end;

procedure TTestDecisaoCortePisCofinsService.DeveCriarDecisaoComPropriedadesInformadas;
var
  Decisao: DecisaoCortePisCofins;
  Marco: DataVigencia;
begin
  Marco := DataVigencia.Create(EncodeDate(2027, 1, 1));
  Decisao := DecisaoCortePisCofins.Create(
    scpIndicioArt408, EncodeDate(2027, 1, 1), 'origem',
    fmfLocal, Marco, 'fundamento'
  );

  Assert.IsTrue(Decisao.Situacao = scpIndicioArt408);
  Assert.AreEqual(EncodeDate(2027, 1, 1), Decisao.DataFatoGerador);
  Assert.AreEqual('origem', Decisao.OrigemData);
  Assert.IsTrue(Decisao.FonteMarco = fmfLocal);
  Assert.AreEqual(EncodeDate(2027, 1, 1), Decisao.DataMarco.Valor);
  Assert.AreEqual('fundamento', Decisao.Fundamento);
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
