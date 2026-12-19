unit Test_MarcoFiscalVigenciaResolver;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  MarcoFiscalTypesUnit,
  IMarcoFiscalVigenciaResolverUnit,
  MarcoFiscalVigenciaResolverUnit,
  FakeMarcoFiscalRepositoryUnit,
  FakeErrorLoggerUnit;

type
  [TestFixture]
  TTestMarcoFiscalVigenciaResolver = class
  private
    FRepository: TFakeMarcoFiscalRepository;
    FLogger: TFakeErrorLogger;
    FResolver: IMarcoFiscalVigenciaResolver;

    function Resolver(const AChave: string;
      const AAmbiente: AmbienteExecucao; const AData: TDate): ResultadoVigenciaFiscal;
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
    procedure DeveAceitarLoggerNulo;

    [Test]
    procedure DeveInformarDiagnosticoDeFallback;

    [Test]
    procedure DeveUsarPadraoDoCortePisCofinsEmProducaoEHomologacao;

    [Test]
    procedure DeveFicarInativoAntesDoMarcoDoCortePisCofins;

    [Test]
    procedure DevePrevalecerMarcoLocalSobrePadraoDoCortePisCofins;
  end;

implementation

uses
  MarcoFiscalConstantsUnit;

procedure TTestMarcoFiscalVigenciaResolver.Setup;
begin
  FRepository := TFakeMarcoFiscalRepository.Create;
  FLogger := TFakeErrorLogger.Create;
  FResolver := MarcoFiscalVigenciaResolver.Create(FRepository, FLogger);
end;

procedure TTestMarcoFiscalVigenciaResolver.TearDown;
begin
  FResolver := nil;
  FLogger.Free;
  FRepository.Free;
end;

function TTestMarcoFiscalVigenciaResolver.Resolver(const AChave: string;
  const AAmbiente: AmbienteExecucao; const AData: TDate): ResultadoVigenciaFiscal;
begin
  Result := FResolver.Resolver(ChaveMarcoFiscal.Create(AChave), AAmbiente, AData);
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveUsarLinhaLocalAtivaEmProducao;
var
  Resultado: ResultadoVigenciaFiscal;
begin
  FRepository.ConfigurarMarco(CHAVE_NFSE_NT009_CINDOP,
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 42);

  Resultado := Resolver(CHAVE_NFSE_NT009_CINDOP,
    AmbienteExecucao.Producao, EncodeDate(2026, 12, 7));

  Assert.IsTrue(Resultado.Ativa);
  Assert.IsTrue(Resultado.Fonte = fmfLocal);
  Assert.AreEqual(EncodeDate(2026, 12, 7), Resultado.DataMarco.Valor);
  Assert.AreEqual(1, FRepository.ChamadasLeitura);
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveUsarLinhaLocalInativaAntesDoMarco;
var
  Resultado: ResultadoVigenciaFiscal;
begin
  FRepository.ConfigurarMarco(CHAVE_NFSE_NT009_CINDOP,
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 42);

  Resultado := Resolver(CHAVE_NFSE_NT009_CINDOP,
    AmbienteExecucao.Producao, EncodeDate(2026, 12, 6));

  Assert.IsFalse(Resultado.Ativa);
  Assert.IsTrue(Resultado.Fonte = fmfLocal);
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveUsarMarcoDeHomologacaoDaLinhaLocal;
var
  Resultado: ResultadoVigenciaFiscal;
begin
  FRepository.ConfigurarMarco(CHAVE_NFSE_NT009_CINDOP,
    EncodeDate(2026, 12, 7), EncodeDate(2026, 11, 28), 42);

  Resultado := Resolver(CHAVE_NFSE_NT009_CINDOP,
    AmbienteExecucao.Homologacao, EncodeDate(2026, 11, 28));

  Assert.IsTrue(Resultado.Ativa);
  Assert.AreEqual(EncodeDate(2026, 11, 28), Resultado.DataMarco.Valor);
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveUsarPadraoQuandoNaoExisteLinhaLocal;
var
  Resultado: ResultadoVigenciaFiscal;
begin
  Resultado := Resolver(CHAVE_NFSE_NT009_CINDOP,
    AmbienteExecucao.Producao, EncodeDate(2026, 12, 7));

  Assert.IsTrue(Resultado.Ativa);
  Assert.IsTrue(Resultado.UsouPadraoFonte);
  Assert.AreEqual(EncodeDate(2026, 12, 7), Resultado.DataMarco.Valor);

  Resultado := Resolver(CHAVE_NFSE_NT009_CINDOP,
    AmbienteExecucao.Homologacao, EncodeDate(2026, 11, 27));

  Assert.IsFalse(Resultado.Ativa);
  Assert.IsTrue(Resultado.UsouPadraoFonte);
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveUsarPadraoQuandoLinhaLocalInvalida;
var
  Resultado: ResultadoVigenciaFiscal;
begin
  FRepository.ConfigurarMarco(CHAVE_NFSE_NT009_CINDOP,
    0, EncodeDate(2026, 11, 28), 42);

  Resultado := Resolver(CHAVE_NFSE_NT009_CINDOP,
    AmbienteExecucao.Producao, EncodeDate(2026, 12, 7));

  Assert.IsTrue(Resultado.UsouPadraoFonte);
  Assert.AreEqual(EncodeDate(2026, 12, 7), Resultado.DataMarco.Valor);
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveLevantarExcecaoQuandoDataExecucaoInvalida;
begin
  Assert.WillRaise(
    procedure
    begin
      Resolver(CHAVE_NFSE_NT009_CINDOP, AmbienteExecucao.Producao, 0);
    end,
    Exception);

  Assert.WillRaise(
    procedure
    begin
      Resolver(CHAVE_NFSE_NT009_CINDOP, AmbienteExecucao.Producao, -1);
    end,
    Exception);

  Assert.AreEqual(0, FRepository.ChamadasLeitura);
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveLevantarExcecaoQuandoNaoExisteNoBancoNemNoPadrao;
begin
  Assert.WillRaise(
    procedure
    begin
      Resolver('CAPACIDADE.SEM.PADRAO',
        AmbienteExecucao.Producao, EncodeDate(2026, 12, 7));
    end,
    Exception);
end;

procedure TTestMarcoFiscalVigenciaResolver.DevePropagarExcecaoQuandoLeituraDoRepositorioFalha;
begin
  FRepository.FalharLeitura := True;

  Assert.WillRaise(
    procedure
    begin
      Resolver(CHAVE_NFSE_NT009_CINDOP,
        AmbienteExecucao.Producao, EncodeDate(2026, 12, 7));
    end,
    Exception);
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveAceitarLoggerNulo;
var
  ResolverSemLogger: IMarcoFiscalVigenciaResolver;
  Resultado: ResultadoVigenciaFiscal;
begin
  ResolverSemLogger := MarcoFiscalVigenciaResolver.Create(FRepository, nil);

  Resultado := ResolverSemLogger.Resolver(
    ChaveMarcoFiscal.Create(CHAVE_NFSE_NT009_CINDOP),
    AmbienteExecucao.Producao, EncodeDate(2026, 12, 7));

  Assert.IsTrue(Resultado.UsouPadraoFonte);
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveInformarDiagnosticoDeFallback;
var
  Resultado: ResultadoVigenciaFiscal;
begin
  Resultado := Resolver(CHAVE_NFSE_NT009_CINDOP,
    AmbienteExecucao.Producao, EncodeDate(2026, 12, 7));
  Assert.IsTrue(Resultado.Diagnostico <> '');
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveUsarPadraoDoCortePisCofinsEmProducaoEHomologacao;
var
  Resultado: ResultadoVigenciaFiscal;
begin
  Resultado := Resolver(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    AmbienteExecucao.Producao, EncodeDate(2027, 1, 1));

  Assert.IsTrue(Resultado.Ativa);
  Assert.IsTrue(Resultado.UsouPadraoFonte);
  Assert.AreEqual(EncodeDate(2027, 1, 1), Resultado.DataMarco.Valor);

  Resultado := Resolver(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    AmbienteExecucao.Homologacao, EncodeDate(2027, 1, 1));

  Assert.IsTrue(Resultado.Ativa);
  Assert.IsTrue(Resultado.UsouPadraoFonte);
  Assert.AreEqual(EncodeDate(2027, 1, 1), Resultado.DataMarco.Valor);
end;

procedure TTestMarcoFiscalVigenciaResolver.DeveFicarInativoAntesDoMarcoDoCortePisCofins;
var
  Resultado: ResultadoVigenciaFiscal;
begin
  Resultado := Resolver(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    AmbienteExecucao.Producao, EncodeDate(2026, 12, 31));

  Assert.IsFalse(Resultado.Ativa);
  Assert.IsTrue(Resultado.UsouPadraoFonte);
  Assert.AreEqual(EncodeDate(2027, 1, 1), Resultado.DataMarco.Valor);

  Resultado := Resolver(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    AmbienteExecucao.Homologacao, EncodeDate(2026, 12, 31));

  Assert.IsFalse(Resultado.Ativa);
  Assert.IsTrue(Resultado.UsouPadraoFonte);
  Assert.AreEqual(EncodeDate(2027, 1, 1), Resultado.DataMarco.Valor);
end;

procedure TTestMarcoFiscalVigenciaResolver.DevePrevalecerMarcoLocalSobrePadraoDoCortePisCofins;
var
  Resultado: ResultadoVigenciaFiscal;
begin
  FRepository.ConfigurarMarco(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    EncodeDate(2027, 4, 1), EncodeDate(2027, 3, 1), 7);

  Resultado := Resolver(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    AmbienteExecucao.Producao, EncodeDate(2027, 1, 1));

  Assert.IsFalse(Resultado.Ativa);
  Assert.IsTrue(Resultado.Fonte = fmfLocal);
  Assert.AreEqual(EncodeDate(2027, 4, 1), Resultado.DataMarco.Valor);

  Resultado := Resolver(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    AmbienteExecucao.Producao, EncodeDate(2027, 4, 1));

  Assert.IsTrue(Resultado.Ativa);
  Assert.IsTrue(Resultado.Fonte = fmfLocal);

  Resultado := Resolver(CHAVE_PISCOFINS_EXTINCAO_CORTE,
    AmbienteExecucao.Homologacao, EncodeDate(2027, 3, 1));

  Assert.IsTrue(Resultado.Ativa);
  Assert.IsTrue(Resultado.Fonte = fmfLocal);
  Assert.AreEqual(EncodeDate(2027, 3, 1), Resultado.DataMarco.Valor);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestMarcoFiscalVigenciaResolver);

end.
