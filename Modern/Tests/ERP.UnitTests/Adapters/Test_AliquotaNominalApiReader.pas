unit Test_AliquotaNominalApiReader;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  AliquotaNominalEtdUnit,
  AliquotaNominalApiReaderUnit,
  AliquotaNominalSincronizacaoConfiguracaoUnit,
  ISincronizacaoConfiguracaoProviderUnit,
  IHttpJsonClientUnit,
  FakeHttpJsonClientUnit;

type
  [TestFixture]
  TTestAliquotaNominalApiReader = class
  private
    FHttp: TFakeHttpJsonClient;
    FHttpIntf: IHttpJsonClient;
    FReader: AliquotaNominalApiReader;

    function UrlInicial(const ACursor: SmallInt): string;
    procedure ConfigurarPagina(const AUrl, ARows, ANextUrl: string;
      const AOk: Boolean = True; const ATruncated: Boolean = False);
    function Executar(const ACursor: SmallInt): AliquotaNominalEtdList;
    procedure ExecutarComNextUrlInvalida(const ANextUrl: string);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    // Custo único (14 bytes) da inicialização lazy de TURI/TNetEncoding.URL no processo; ver Modern/.ai/context/testing-strategy.md.
    [Test]
    [IgnoreMemoryLeaks]
    procedure DeveMontarUrlComCursorEFiltros;

    [Test]
    procedure DeveLerLinhasDoEnvelopeComTodosOsCampos;

    [Test]
    procedure DeveSeguirNextUrlDaMesmaOrigem;

    [Test]
    procedure DeveAbortarNextUrlComHostDiferente;

    [Test]
    procedure DeveAbortarNextUrlComEsquemaHttp;

    [Test]
    procedure DeveAbortarNextUrlComPortaDiferente;

    [Test]
    procedure DeveAbortarNextUrlRelativa;

    [Test]
    procedure DeveRejeitarBaseUrlSemHttps;

    [Test]
    procedure DeveAbortarQuandoTruncated;

    [Test]
    procedure DeveAbortarQuandoOkFalso;

    [Test]
    procedure DeveAbortarComJsonInvalido;

    [Test]
    procedure DeveAbortarQuandoRowsAusenteOuNulo;

    [Test]
    procedure DeveAceitarRowsVazio;

    [Test]
    procedure DeveAbortarQuandoHttpFalhaOuStatusDiferenteDe200;

    [Test]
    procedure DeveAbortarComIdVazio;

    [Test]
    procedure DeveAbortarComTipoTributoInvalido;

    [Test]
    procedure DeveAbortarComTipoAliquotaInvalido;

    [Test]
    procedure DeveAbortarComAliquotaInvalida;

    [Test]
    procedure DeveAbortarComInicioOuFimVigenciaInvalido;

    [Test]
    procedure DeveAbortarComFonteOficialVazia;

    [Test]
    procedure DeveAbortarComAtivoInvalido;

    [Test]
    procedure DeveAceitarRelogioNosLimites;

    [Test]
    procedure DeveAbortarComRelogioForaDaFaixaOuFracionario;

    [Test]
    procedure DeveAceitarAtualizadoEmIsoDateDateTimeIso8601ENulo;

    [Test]
    procedure DeveAbortarComAtualizadoEmInvalido;

    [Test]
    procedure DeveEnviarTokenAoHttpClient;

    [Test]
    procedure DeveFornecerConfiguracaoDaRotinaDeSincronizacao;
  end;

implementation

uses
  StatusRegistroEnumUnit,
  TipoTributoEnumUnit,
  SincronizacaoTypesUnit,
  AliquotaNominalConstantsUnit,
  AliquotaNominalTypesUnit;

const
  BASE_URL = 'https://data.exemplo.test';
  DATABASE = 'hwdesktop-sync';
  NEXT_URL = 'https://data.exemplo.test/hwdesktop-sync/aliquota_nominal.json?_next=1';

  ROW_CBS_VALIDA =
    '{"id":"01940000-0000-7000-8000-000000000201","tipo_tributo":2,"tipo_aliquota":1,' +
    '"codigo_uf_ibge":null,"codigo_mun_ibge":null,"aliquota":10.40,' +
    '"inicio_vigencia":"2027-01-01","fim_vigencia":"2027-12-31",' +
    '"fonte_oficial":"Resolução SF 61/2026","ativo":1,"relogio_logico":1,' +
    '"atualizado_em":"2026-12-29T00:00:00Z"}';

  ROW_IBS_MUN_VALIDA =
    '{"id":"01940000-0000-7000-8000-000000000402","tipo_tributo":4,"tipo_aliquota":2,' +
    '"codigo_uf_ibge":35,"codigo_mun_ibge":3550308,"aliquota":0.15,' +
    '"inicio_vigencia":"2027-01-01","fim_vigencia":null,' +
    '"fonte_oficial":"Lei Municipal SP","ativo":0,"relogio_logico":2,' +
    '"atualizado_em":"2026-12-29 10:30:00"}';

procedure TTestAliquotaNominalApiReader.Setup;
begin
  FHttp := TFakeHttpJsonClient.Create;
  FHttpIntf := FHttp;
  FReader := AliquotaNominalApiReader.Create(FHttpIntf);
  FReader.Configurar(BASE_URL, 'token-teste', DATABASE);
end;

procedure TTestAliquotaNominalApiReader.TearDown;
begin
  FReader.Free;
  FHttpIntf := nil;
end;

function TTestAliquotaNominalApiReader.UrlInicial(const ACursor: SmallInt): string;
begin
  Result := Format(
    '%s/%s/%s.json?relogio_logico__gt=%d&_sort=relogio_logico&_size=%d&_shape=objects',
    [BASE_URL, DATABASE, ALIQUOTA_NOMINAL_API_TABLE, Integer(ACursor),
     ALIQUOTA_NOMINAL_TAMANHO_PAGINA]);
end;

procedure TTestAliquotaNominalApiReader.ConfigurarPagina(const AUrl, ARows,
  ANextUrl: string; const AOk: Boolean; const ATruncated: Boolean);
var
  OkTexto, TruncatedTexto, NextTexto: string;
begin
  if AOk then
    OkTexto := 'true'
  else
    OkTexto := 'false';

  if ATruncated then
    TruncatedTexto := 'true'
  else
    TruncatedTexto := 'false';

  if ANextUrl <> '' then
    NextTexto := ',"next_url":"' + ANextUrl + '"'
  else
    NextTexto := '';

  FHttp.ConfigurarResposta(AUrl,
    '{"ok":' + OkTexto + ',"rows":' + ARows + NextTexto +
    ',"truncated":' + TruncatedTexto + '}');
end;

function TTestAliquotaNominalApiReader.Executar(
  const ACursor: SmallInt): AliquotaNominalEtdList;
begin
  Result := FReader.ObterAliquotasNominais(ACursor);
end;

procedure TTestAliquotaNominalApiReader.ExecutarComNextUrlInvalida(
  const ANextUrl: string);
var
  Lista: AliquotaNominalEtdList;
  Abortou: Boolean;
begin
  ConfigurarPagina(UrlInicial(0), '[' + ROW_CBS_VALIDA + ']', ANextUrl);
  Abortou := False;

  try
    Lista := Executar(0);
    Lista.Free;
  except
    Abortou := True;
  end;

  Assert.IsTrue(Abortou, 'A leitura deveria ter sido abortada.');
  Assert.AreEqual(1, FHttp.TotalDeChamadas);
  Assert.IsFalse(FHttp.FoiChamado(ANextUrl));
end;

procedure TTestAliquotaNominalApiReader.DeveMontarUrlComCursorEFiltros;
var
  Lista: AliquotaNominalEtdList;
begin
  ConfigurarPagina(UrlInicial(0), '[]', '');
  ConfigurarPagina(UrlInicial(42), '[]', '');

  Lista := Executar(0);
  try
    Assert.IsTrue(FHttp.FoiChamado(UrlInicial(0)));
    Assert.AreEqual(0, Lista.Count);
  finally
    Lista.Free;
  end;

  Lista := Executar(42);
  try
    Assert.IsTrue(FHttp.FoiChamado(UrlInicial(42)));
    Assert.AreEqual(0, Lista.Count);
  finally
    Lista.Free;
  end;
end;

procedure TTestAliquotaNominalApiReader.DeveLerLinhasDoEnvelopeComTodosOsCampos;
var
  Lista: AliquotaNominalEtdList;
  Item: AliquotaNominalEtd;
begin
  ConfigurarPagina(UrlInicial(0),
    '[' + ROW_CBS_VALIDA + ',' + ROW_IBS_MUN_VALIDA + ']', '');

  Lista := Executar(0);
  try
    Assert.AreEqual(2, Lista.Count);

    Item := Lista[0];
    Assert.AreEqual('01940000-0000-7000-8000-000000000201', Item.Id);
    Assert.IsTrue(Item.Origem = oanApi);
    Assert.IsTrue(Item.TipoTributo = tbtCBS);
    Assert.IsTrue(Item.TipoAliquota = tanReferencia);
    Assert.IsTrue(Item.CodigoUfIbge.IsNull);
    Assert.IsTrue(Item.CodigoMunIbge.IsNull);
    Assert.AreEqual(Currency(10.40), Item.Aliquota);
    Assert.AreEqual(TDateTime(EncodeDate(2027, 1, 1)), Item.InicioVigencia);
    Assert.IsTrue(Item.FimVigencia.HasValue);
    Assert.AreEqual(TDateTime(EncodeDate(2027, 12, 31)), Item.FimVigencia.Value);
    Assert.AreEqual('Resolução SF 61/2026', Item.FonteOficial);
    Assert.IsTrue(Item.Ativo = saAtivo);
    Assert.IsFalse(Item.RevisaoPendente);
    Assert.IsTrue(Item.RevisadoEm.IsNull);
    Assert.IsTrue(Item.RelLogico.HasValue);
    Assert.AreEqual(1, Item.RelLogico.Value);
    Assert.IsTrue(Item.AtualizadoEm.HasValue);
    Assert.AreEqual(TDateTime(EncodeDate(2026, 12, 29)), Item.AtualizadoEm.Value);

    Item := Lista[1];
    Assert.AreEqual('01940000-0000-7000-8000-000000000402', Item.Id);
    Assert.IsTrue(Item.Origem = oanApi);
    Assert.IsTrue(Item.TipoTributo = tbtIBSMun);
    Assert.IsTrue(Item.TipoAliquota = tanPadrao);
    Assert.IsTrue(Item.CodigoUfIbge.HasValue);
    Assert.AreEqual(35, Item.CodigoUfIbge.Value);
    Assert.IsTrue(Item.CodigoMunIbge.HasValue);
    Assert.AreEqual(3550308, Item.CodigoMunIbge.Value);
    Assert.AreEqual(Currency(0.15), Item.Aliquota);
    Assert.IsTrue(Item.FimVigencia.IsNull);
    Assert.IsTrue(Item.Ativo = saLixeira);
    Assert.AreEqual(2, Item.RelLogico.Value);
    Assert.IsTrue(Item.AtualizadoEm.HasValue);
  finally
    Lista.Free;
  end;
end;

procedure TTestAliquotaNominalApiReader.DeveSeguirNextUrlDaMesmaOrigem;
var
  Lista: AliquotaNominalEtdList;
begin
  ConfigurarPagina(UrlInicial(0), '[' + ROW_CBS_VALIDA + ']', NEXT_URL);
  ConfigurarPagina(NEXT_URL, '[' + ROW_IBS_MUN_VALIDA + ']', '');

  Lista := Executar(0);
  try
    Assert.AreEqual(2, Lista.Count);
    Assert.AreEqual(2, FHttp.TotalDeChamadas);
    Assert.IsTrue(FHttp.FoiChamado(NEXT_URL));
  finally
    Lista.Free;
  end;
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarNextUrlComHostDiferente;
begin
  ExecutarComNextUrlInvalida(
    'https://outro.exemplo.test/hwdesktop-sync/aliquota_nominal.json?_next=1');
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarNextUrlComEsquemaHttp;
begin
  ExecutarComNextUrlInvalida(
    'http://data.exemplo.test/hwdesktop-sync/aliquota_nominal.json?_next=1');
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarNextUrlComPortaDiferente;
begin
  ExecutarComNextUrlInvalida(
    'https://data.exemplo.test:8443/hwdesktop-sync/aliquota_nominal.json?_next=1');
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarNextUrlRelativa;
begin
  ExecutarComNextUrlInvalida('/hwdesktop-sync/aliquota_nominal.json?_next=1');
end;

procedure TTestAliquotaNominalApiReader.DeveRejeitarBaseUrlSemHttps;
begin
  FReader.Configurar('http://data.exemplo.test', 'token-teste', DATABASE);

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);

  Assert.AreEqual(0, FHttp.TotalDeChamadas);
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarQuandoTruncated;
begin
  ConfigurarPagina(UrlInicial(0), '[]', '', True, True);

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarQuandoOkFalso;
begin
  ConfigurarPagina(UrlInicial(0), '[]', '', False, False);

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarComJsonInvalido;
begin
  FHttp.ConfigurarResposta(UrlInicial(0), '{invalido');

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarQuandoRowsAusenteOuNulo;
begin
  FHttp.ConfigurarResposta(UrlInicial(0), '{"ok":true,"truncated":false}');
  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);

  FHttp.ConfigurarResposta(UrlInicial(0), '{"ok":true,"rows":null,"truncated":false}');
  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);
end;

procedure TTestAliquotaNominalApiReader.DeveAceitarRowsVazio;
var
  Lista: AliquotaNominalEtdList;
begin
  ConfigurarPagina(UrlInicial(0), '[]', '');

  Lista := Executar(0);
  try
    Assert.AreEqual(0, Lista.Count);
    Assert.AreEqual(1, FHttp.TotalDeChamadas);
  finally
    Lista.Free;
  end;
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarQuandoHttpFalhaOuStatusDiferenteDe200;
begin
  FHttp.ConfigurarFalha(UrlInicial(0), 'indisponivel', 503);

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarComIdVazio;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"id":"   ","tipo_tributo":2,"tipo_aliquota":1,"aliquota":10.4,' +
    '"inicio_vigencia":"2027-01-01","fonte_oficial":"LC 214","ativo":1,"relogio_logico":1}]',
    '');

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarComTipoTributoInvalido;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"id":"id-1","tipo_tributo":1,"tipo_aliquota":1,"aliquota":10.4,' +
    '"inicio_vigencia":"2027-01-01","fonte_oficial":"LC 214","ativo":1,"relogio_logico":1}]',
    '');

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarComTipoAliquotaInvalido;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"id":"id-1","tipo_tributo":2,"tipo_aliquota":9,"aliquota":10.4,' +
    '"inicio_vigencia":"2027-01-01","fonte_oficial":"LC 214","ativo":1,"relogio_logico":1}]',
    '');

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarComAliquotaInvalida;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"id":"id-1","tipo_tributo":2,"tipo_aliquota":1,"aliquota":-1,' +
    '"inicio_vigencia":"2027-01-01","fonte_oficial":"LC 214","ativo":1,"relogio_logico":1}]',
    '');
  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);

  ConfigurarPagina(UrlInicial(0),
    '[{"id":"id-1","tipo_tributo":2,"tipo_aliquota":1,"aliquota":100.01,' +
    '"inicio_vigencia":"2027-01-01","fonte_oficial":"LC 214","ativo":1,"relogio_logico":1}]',
    '');
  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarComInicioOuFimVigenciaInvalido;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"id":"id-1","tipo_tributo":2,"tipo_aliquota":1,"aliquota":10.4,' +
    '"inicio_vigencia":"01/01/2027","fonte_oficial":"LC 214","ativo":1,"relogio_logico":1}]',
    '');
  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);

  ConfigurarPagina(UrlInicial(0),
    '[{"id":"id-1","tipo_tributo":2,"tipo_aliquota":1,"aliquota":10.4,' +
    '"inicio_vigencia":"2027-01-01","fim_vigencia":"31/12/2027",' +
    '"fonte_oficial":"LC 214","ativo":1,"relogio_logico":1}]',
    '');
  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarComFonteOficialVazia;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"id":"id-1","tipo_tributo":2,"tipo_aliquota":1,"aliquota":10.4,' +
    '"inicio_vigencia":"2027-01-01","fonte_oficial":"  ","ativo":1,"relogio_logico":1}]',
    '');

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarComAtivoInvalido;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"id":"id-1","tipo_tributo":2,"tipo_aliquota":1,"aliquota":10.4,' +
    '"inicio_vigencia":"2027-01-01","fonte_oficial":"LC 214","ativo":2,"relogio_logico":1}]',
    '');

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);
end;

procedure TTestAliquotaNominalApiReader.DeveAceitarRelogioNosLimites;
var
  Lista: AliquotaNominalEtdList;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"id":"id-1","tipo_tributo":2,"tipo_aliquota":1,"aliquota":10.4,' +
    '"inicio_vigencia":"2027-01-01","fonte_oficial":"LC 214","ativo":1,"relogio_logico":1},' +
    '{"id":"id-2","tipo_tributo":3,"tipo_aliquota":1,"aliquota":0.05,' +
    '"inicio_vigencia":"2027-01-01","fonte_oficial":"LC 214","ativo":1,"relogio_logico":32767}]',
    '');

  Lista := Executar(0);
  try
    Assert.AreEqual(2, Lista.Count);
    Assert.AreEqual(1, Lista[0].RelLogico.Value);
    Assert.AreEqual(32767, Lista[1].RelLogico.Value);
  finally
    Lista.Free;
  end;
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarComRelogioForaDaFaixaOuFracionario;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"id":"id-1","tipo_tributo":2,"tipo_aliquota":1,"aliquota":10.4,' +
    '"inicio_vigencia":"2027-01-01","fonte_oficial":"LC 214","ativo":1,"relogio_logico":0}]',
    '');
  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);

  ConfigurarPagina(UrlInicial(0),
    '[{"id":"id-1","tipo_tributo":2,"tipo_aliquota":1,"aliquota":10.4,' +
    '"inicio_vigencia":"2027-01-01","fonte_oficial":"LC 214","ativo":1,"relogio_logico":32768}]',
    '');
  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);

  ConfigurarPagina(UrlInicial(0),
    '[{"id":"id-1","tipo_tributo":2,"tipo_aliquota":1,"aliquota":10.4,' +
    '"inicio_vigencia":"2027-01-01","fonte_oficial":"LC 214","ativo":1,"relogio_logico":10.5}]',
    '');
  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);
end;

procedure TTestAliquotaNominalApiReader.DeveAceitarAtualizadoEmIsoDateDateTimeIso8601ENulo;
var
  Lista: AliquotaNominalEtdList;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"id":"id-1","tipo_tributo":2,"tipo_aliquota":1,"aliquota":10.4,' +
    '"inicio_vigencia":"2027-01-01","fonte_oficial":"LC 214","ativo":1,"relogio_logico":1,' +
    '"atualizado_em":"2026-12-29"},' +
    '{"id":"id-2","tipo_tributo":3,"tipo_aliquota":1,"aliquota":0.05,' +
    '"inicio_vigencia":"2027-01-01","fonte_oficial":"LC 214","ativo":1,"relogio_logico":2,' +
    '"atualizado_em":"2026-12-29 08:15:00"},' +
    '{"id":"id-3","tipo_tributo":4,"tipo_aliquota":1,"aliquota":0.05,' +
    '"inicio_vigencia":"2027-01-01","fonte_oficial":"LC 214","ativo":1,"relogio_logico":3,' +
    '"atualizado_em":"2026-12-29T00:00:00Z"},' +
    '{"id":"id-4","tipo_tributo":2,"tipo_aliquota":1,"aliquota":10.5,' +
    '"inicio_vigencia":"2028-01-01","fonte_oficial":"LC 214","ativo":1,"relogio_logico":4,' +
    '"atualizado_em":null}]',
    '');

  Lista := Executar(0);
  try
    Assert.AreEqual(4, Lista.Count);
    Assert.IsTrue(Lista[0].AtualizadoEm.HasValue);
    Assert.IsTrue(Lista[1].AtualizadoEm.HasValue);
    Assert.IsTrue(Lista[2].AtualizadoEm.HasValue);
    Assert.IsTrue(Lista[3].AtualizadoEm.IsNull);
  finally
    Lista.Free;
  end;
end;

procedure TTestAliquotaNominalApiReader.DeveAbortarComAtualizadoEmInvalido;
begin
  ConfigurarPagina(UrlInicial(0),
    '[{"id":"id-1","tipo_tributo":2,"tipo_aliquota":1,"aliquota":10.4,' +
    '"inicio_vigencia":"2027-01-01","fonte_oficial":"LC 214","ativo":1,"relogio_logico":1,' +
    '"atualizado_em":"ontem"}]',
    '');

  Assert.WillRaise(
    procedure
    begin
      FReader.ObterAliquotasNominais(0);
    end,
    Exception);
end;

procedure TTestAliquotaNominalApiReader.DeveEnviarTokenAoHttpClient;
var
  Lista: AliquotaNominalEtdList;
begin
  ConfigurarPagina(UrlInicial(0), '[]', '');

  Lista := Executar(0);
  try
    Assert.IsTrue(FHttp.TokenFoiEnviado);
  finally
    Lista.Free;
  end;
end;

procedure TTestAliquotaNominalApiReader.DeveFornecerConfiguracaoDaRotinaDeSincronizacao;
var
  Provider: ISincronizacaoConfiguracaoProvider;
  Config: TConfiguracaoRotinaSincronizacao;
begin
  Provider := TAliquotaNominalSincronizacaoConfiguracao.Create;
  Config := Provider.Obter;

  Assert.AreEqual('aliquota_nominal_sincronizacao', Config.ChaveEstado);
  Assert.AreEqual(0, Config.EmpresaId);
  Assert.AreEqual(60, Config.FrequenciaSucessoMinutos);
  Assert.AreEqual(15, Config.FrequenciaFalhaMinutos);
  Assert.AreEqual(10, Config.LeaseTTLMinutos);
  Assert.AreEqual(5000, Config.TimeoutConexaoMs);
  Assert.AreEqual(15000, Config.TimeoutRespostaMs);
  Assert.AreEqual(1000, Config.TamanhoPagina);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestAliquotaNominalApiReader);

end.
