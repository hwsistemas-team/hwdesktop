unit Test_MarcoFiscalVigenciaResolver;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  MarcoFiscalTypesUnit,
  IMarcoFiscalVigenciaResolverUnit,
  MarcoFiscalVigenciaResolverUnit,
  ISincronizacaoEstadoRepositoryUnit,
  FakeMarcoFiscalRepositoryUnit,
  FakeSincronizacaoEstadoRepositoryUnit;

type
  [TestFixture]
  TTestMarcoFiscalVigenciaResolver = class
  private
    FRepository: TFakeMarcoFiscalRepository;
    FResolver: IMarcoFiscalVigenciaResolver;
    FEstado: TFakeSincronizacaoEstadoRepository;
    FEstadoIntf: ISincronizacaoEstadoRepository;

    function CriarResolverComCache: IMarcoFiscalVigenciaResolver;
    function Resolver(const AChave: string;
      const AAmbiente: AmbienteExecucao): TDate;
    function EstaAtiva(const AChave: string;
      const AAmbiente: AmbienteExecucao; const AData: TDate): Boolean;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveUsarLinhaLocalAtivaEmProducao;

    [Test]
    procedure DeveUsarLinhaLocalInativaAntesDoMarco;

    [Test]
    procedure DeveUsarMarcoDeHomologacaoDaLinhaLocal;

    [Test]
    procedure DeveUsarPadraoQuandoNaoExisteLinhaLocal;

    [Test]
    procedure DeveUsarPadraoQuandoLinhaLocalInvalida;

    [Test]
    procedure DeveLevantarExcecaoQuandoDataExecucaoInvalida;

    [Test]
    procedure DeveLevantarExcecaoQuandoNaoExisteNoBancoNemNoPadrao;

    [Test]
    procedure DevePropagarExcecaoQuandoLeituraDoRepositorioFalha;

    [Test]
    procedure DeveUsarPadraoDoCortePisCofinsEmProducaoEHomologacao;

    [Test]
    procedure DeveFicarInativoAntesDoMarcoDoCortePisCofins;

    [Test]
    procedure DevePrevalecerMarcoLocalSobrePadraoDoCortePisCofins;

    [Test]
    procedure DeveReutilizarVigenciasDoCacheSemNovaLeitura;

    [Test]
    procedure DeveGuardarNoCacheOPadraoDeMarcoAusenteNoBanco;

    [Test]
    procedure DeveLerDoBancoQuandoEstadoDaSincronizacaoFalha;
  end;

implementation

uses
  MarcoFiscalConstantsUnit,
  MarcoFiscalCacheUnit,
  FakeMarcoFiscalCacheUnit,
  MarcoFiscalSincronizacaoConfiguracaoUnit;

procedure TTestMarcoFiscalVigenciaResolver.Setup;
begin
  FRepository := TFakeMarcoFiscalRepository.Create;
  FResolver := MarcoFiscalVigenciaResolver.Create(FRepository,
    TFakeMarcoFiscalCache.Create);
  FEstado := TFakeSincronizacaoEstadoRepository.Create;
  FEstadoIntf := FEstado;
end;

procedure TTestMarcoFiscalVigenciaResolver.TearDown;
begin
  FResolver := nil;
  FEstadoIntf := nil;
  FEstado := nil;
  FRepository.Free;
end;

function TTestMarcoFiscalVigenciaResolver.CriarResolverComCache: IMarcoFiscalVigenciaResolver;
begin
  Result := MarcoFiscalVigenciaResolver.Create(FRepository,
    TMarcoFiscalCache.Create(FEstadoIntf, TMarcoFiscalSincronizacaoConfiguracao.Create));
end;

function TTestMarcoFiscalVigenciaResolver.Resolver(const AChave: string;
  const AAmbiente: AmbienteExecucao): TDate;
begin
  Result := FResolver.Resolver(ChaveMarcoFiscal.Create(AChave), AAmbiente);
end;

function TTestMarcoFiscalVigenciaResolver.EstaAtiva(const AChave: string;
  const AAmbiente: AmbienteExecucao; const AData: TDate): Boolean;
begin
  Result := FResolver.EstaAtiva(ChaveMarcoFiscal.Create(AChave), AAmbiente, AData);
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveUsarLinhaLocalAtivaEmProducao;
begin
  FRepository.ConfigurarMarco(CHAVE_NFSE_NT009_CINDOP,
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 42);

  Assert.AreEqual(EncodeDate(2026, 12, 7),
    Resolver(CHAVE_NFSE_NT009_CINDOP, AmbienteExecucao.Producao));
  Assert.IsTrue(EstaAtiva(CHAVE_NFSE_NT009_CINDOP,
    AmbienteExecucao.Producao, EncodeDate(2026, 12, 7)));
  Assert.AreEqual(2, FRepository.ChamadasLeitura);
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveUsarLinhaLocalInativaAntesDoMarco;
begin
  FRepository.ConfigurarMarco(CHAVE_NFSE_NT009_CINDOP,
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 42);

  Assert.IsFalse(EstaAtiva(CHAVE_NFSE_NT009_CINDOP,
    AmbienteExecucao.Producao, EncodeDate(2026, 12, 6)));
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveUsarMarcoDeHomologacaoDaLinhaLocal;
begin
  FRepository.ConfigurarMarco(CHAVE_NFSE_NT009_CINDOP,
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 42);

  Assert.AreEqual(EncodeDate(2026, 11, 28),
    Resolver(CHAVE_NFSE_NT009_CINDOP, AmbienteExecucao.Homologacao));
  Assert.IsTrue(EstaAtiva(CHAVE_NFSE_NT009_CINDOP,
    AmbienteExecucao.Homologacao, EncodeDate(2026, 11, 28)));
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveUsarPadraoQuandoNaoExisteLinhaLocal;
begin
  Assert.AreEqual(EncodeDate(2026, 12, 7),
    Resolver(CHAVE_NFSE_NT009_CINDOP, AmbienteExecucao.Producao));
  Assert.IsTrue(EstaAtiva(CHAVE_NFSE_NT009_CINDOP,
    AmbienteExecucao.Producao, EncodeDate(2026, 12, 7)));
  Assert.IsFalse(EstaAtiva(CHAVE_NFSE_NT009_CINDOP,
    AmbienteExecucao.Homologacao, EncodeDate(2026, 11, 27)));
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveUsarPadraoQuandoLinhaLocalInvalida;
begin
  FRepository.ConfigurarMarco(CHAVE_NFSE_NT009_CINDOP,
    0, EncodeDate(2026, 11, 28), 42);

  Assert.AreEqual(EncodeDate(2026, 12, 7),
    Resolver(CHAVE_NFSE_NT009_CINDOP, AmbienteExecucao.Producao));
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveLevantarExcecaoQuandoDataExecucaoInvalida;
begin
  Assert.WillRaise(
    procedure
    begin
      EstaAtiva(CHAVE_NFSE_NT009_CINDOP, AmbienteExecucao.Producao, 0);
    end,
    Exception);

  Assert.WillRaise(
    procedure
    begin
      EstaAtiva(CHAVE_NFSE_NT009_CINDOP, AmbienteExecucao.Producao, -1);
    end,
    Exception);

  Assert.AreEqual(0, FRepository.ChamadasLeitura);
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveLevantarExcecaoQuandoNaoExisteNoBancoNemNoPadrao;
begin
  Assert.WillRaise(
    procedure
    begin
      Resolver('CAPACIDADE.SEM.PADRAO', AmbienteExecucao.Producao);
    end,
    Exception);
end;

procedure TTestMarcoFiscalVigenciaResolver.DevePropagarExcecaoQuandoLeituraDoRepositorioFalha;
begin
  FRepository.FalharLeitura := True;

  Assert.WillRaise(
    procedure
    begin
      Resolver(CHAVE_NFSE_NT009_CINDOP, AmbienteExecucao.Producao);
    end,
    Exception);
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveUsarPadraoDoCortePisCofinsEmProducaoEHomologacao;
begin
  Assert.AreEqual(EncodeDate(2027, 1, 1),
    Resolver(CHAVE_PISCOFINS_EXTINCAO_CORTE, AmbienteExecucao.Producao));
  Assert.IsTrue(EstaAtiva(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    AmbienteExecucao.Producao, EncodeDate(2027, 1, 1)));

  Assert.AreEqual(EncodeDate(2027, 1, 1),
    Resolver(CHAVE_PISCOFINS_EXTINCAO_CORTE, AmbienteExecucao.Homologacao));
  Assert.IsTrue(EstaAtiva(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    AmbienteExecucao.Homologacao, EncodeDate(2027, 1, 1)));
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveFicarInativoAntesDoMarcoDoCortePisCofins;
begin
  Assert.IsFalse(EstaAtiva(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    AmbienteExecucao.Producao, EncodeDate(2026, 12, 31)));
  Assert.IsFalse(EstaAtiva(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    AmbienteExecucao.Homologacao, EncodeDate(2026, 12, 31)));
end;

procedure TTestMarcoFiscalVigenciaResolver.DevePrevalecerMarcoLocalSobrePadraoDoCortePisCofins;
begin
  FRepository.ConfigurarMarco(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    EncodeDate(2027, 4, 1), EncodeDate(2027, 3, 1), 7);

  Assert.AreEqual(EncodeDate(2027, 4, 1),
    Resolver(CHAVE_PISCOFINS_EXTINCAO_CORTE, AmbienteExecucao.Producao));
  Assert.IsFalse(EstaAtiva(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    AmbienteExecucao.Producao, EncodeDate(2027, 1, 1)));
  Assert.IsTrue(EstaAtiva(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    AmbienteExecucao.Producao, EncodeDate(2027, 4, 1)));

  Assert.AreEqual(EncodeDate(2027, 3, 1),
    Resolver(CHAVE_PISCOFINS_EXTINCAO_CORTE, AmbienteExecucao.Homologacao));
  Assert.IsTrue(EstaAtiva(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    AmbienteExecucao.Homologacao, EncodeDate(2027, 3, 1)));
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveReutilizarVigenciasDoCacheSemNovaLeitura;
var
  ResolverComCache: IMarcoFiscalVigenciaResolver;
  Chave: ChaveMarcoFiscal;
begin
  FRepository.ConfigurarMarco(CHAVE_NFSE_NT009_CINDOP,
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 42);
  ResolverComCache := CriarResolverComCache;
  Chave := ChaveMarcoFiscal.Create(CHAVE_NFSE_NT009_CINDOP);

  Assert.AreEqual(EncodeDate(2026, 12, 7),
    ResolverComCache.Resolver(Chave, AmbienteExecucao.Producao));
  Assert.AreEqual(EncodeDate(2026, 11, 28),
    ResolverComCache.Resolver(Chave, AmbienteExecucao.Homologacao));
  Assert.AreEqual(1, FRepository.ChamadasLeitura);
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveGuardarNoCacheOPadraoDeMarcoAusenteNoBanco;
var
  ResolverComCache: IMarcoFiscalVigenciaResolver;
  Chave: ChaveMarcoFiscal;
begin
  ResolverComCache := CriarResolverComCache;
  Chave := ChaveMarcoFiscal.Create(CHAVE_PISCOFINS_EXTINCAO_CORTE);

  Assert.AreEqual(EncodeDate(2027, 1, 1),
    ResolverComCache.Resolver(Chave, AmbienteExecucao.Producao));
  Assert.AreEqual(EncodeDate(2027, 1, 1),
    ResolverComCache.Resolver(Chave, AmbienteExecucao.Producao));
  Assert.AreEqual(1, FRepository.ChamadasLeitura);
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveLerDoBancoQuandoEstadoDaSincronizacaoFalha;
var
  ResolverComCache: IMarcoFiscalVigenciaResolver;
  Chave: ChaveMarcoFiscal;
begin
  FRepository.ConfigurarMarco(CHAVE_NFSE_NT009_CINDOP,
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 42);
  FEstado.FalharLeitura := True;
  ResolverComCache := CriarResolverComCache;
  Chave := ChaveMarcoFiscal.Create(CHAVE_NFSE_NT009_CINDOP);

  Assert.AreEqual(EncodeDate(2026, 12, 7),
    ResolverComCache.Resolver(Chave, AmbienteExecucao.Producao));
  Assert.AreEqual(EncodeDate(2026, 12, 7),
    ResolverComCache.Resolver(Chave, AmbienteExecucao.Producao));
  Assert.AreEqual(2, FRepository.ChamadasLeitura);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestMarcoFiscalVigenciaResolver);

end.
