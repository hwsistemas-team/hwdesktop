unit Test_MarcoFiscalCache;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  DateUtils,
  IMarcoFiscalCacheUnit,
  ISincronizacaoEstadoRepositoryUnit,
  MarcoFiscalCacheUnit,
  FakeSincronizacaoEstadoRepositoryUnit;

type
  TMarcoFiscalCacheComRelogio = class(TMarcoFiscalCache)
  private
    FAgora: TDateTime;
  protected
    function Agora: TDateTime; override;
  public
    property AgoraFixo: TDateTime read FAgora write FAgora;
  end;

  [TestFixture]
  TTestMarcoFiscalCache = class
  private
    FEstado: TFakeSincronizacaoEstadoRepository;
    FEstadoIntf: ISincronizacaoEstadoRepository;
    FCacheObj: TMarcoFiscalCacheComRelogio;
    FCache: IMarcoFiscalCache;
    FInicio: TDateTime;

    procedure ConfigurarEstado(const ACursor: SmallInt;
      const AUltimaSincronizacao, AUltimaTentativa: TDateTime;
      const AResultado: string);
    procedure AjustarAgora(const AMinutosDesdeInicio: Double);
    procedure Guardar(const AChave: string);
    function Contem(const AChave: string): Boolean;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveRetornarFalsoQuandoChaveNaoFoiGuardada;

    [Test]
    procedure DeveRetornarVigenciasGuardadasDentroDaJanela;

    [Test]
    procedure DeveManterEntradasQuandoEstadoNaoMudaAposAJanela;

    [Test]
    procedure DeveLimparQuandoCursorMudaAposAJanela;

    [Test]
    procedure DeveLimparQuandoUltimaSincronizacaoMudaAposAJanela;

    [Test]
    procedure DeveManterEntradasAteOFimDaJanelaMesmoComCursorAlterado;

    [Test]
    procedure DeveLimitarJanelaAMetadeDaFrequenciaDeSucesso;

    [Test]
    procedure DeveUsarJanelaMinimaQuandoSincronizacaoEstaAtrasada;

    [Test]
    procedure DeveEncerrarJanelaNaProximaTentativaAposFalha;

    [Test]
    procedure DeveIgnorarCacheQuandoLeituraDoEstadoFalha;

    [Test]
    procedure DeveLimparQuandoLeituraDoEstadoFalhaAposAJanela;

    [Test]
    procedure DeveDescartarEntradaGravadaAntesDeCommitRemoto;

    [Test]
    procedure DeveIgnorarGuardarSemValidacaoPrevia;

    [Test]
    procedure DeveVoltarAGravarAposFalhaDeLeitura;

    [Test]
    procedure DeveRelerEstadoQuandoRelogioRecua;
  end;

implementation

uses
  MarcoFiscalConstantsUnit,
  MarcoFiscalSincronizacaoConfiguracaoUnit;

{ TMarcoFiscalCacheComRelogio }

function TMarcoFiscalCacheComRelogio.Agora: TDateTime;
begin
  Result := FAgora;
end;

{ TTestMarcoFiscalCache }

procedure TTestMarcoFiscalCache.Setup;
begin
  FEstado := TFakeSincronizacaoEstadoRepository.Create;
  FEstadoIntf := FEstado;
  FInicio := EncodeDateTime(2026, 12, 21, 10, 0, 0, 0);

  ConfigurarEstado(5, FInicio, FInicio, 'sincronizado');

  FCacheObj := TMarcoFiscalCacheComRelogio.Create(FEstadoIntf,
    TMarcoFiscalSincronizacaoConfiguracao.Create);
  FCache := FCacheObj;
  AjustarAgora(5);
end;

procedure TTestMarcoFiscalCache.TearDown;
begin
  FCache := nil;
  FCacheObj := nil;
  FEstadoIntf := nil;
  FEstado := nil;
end;

procedure TTestMarcoFiscalCache.ConfigurarEstado(const ACursor: SmallInt;
  const AUltimaSincronizacao, AUltimaTentativa: TDateTime;
  const AResultado: string);
begin
  FEstado.ConfigurarCursor(MARCO_FISCAL_SINCRONIZACAO_KEY, ACursor,
    MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID);
  FEstado.ConfigurarEstado(MARCO_FISCAL_SINCRONIZACAO_KEY,
    AUltimaSincronizacao, AUltimaTentativa, AResultado,
    MARCO_FISCAL_SINCRONIZACAO_EMPRESA_ID);
end;

procedure TTestMarcoFiscalCache.AjustarAgora(const AMinutosDesdeInicio: Double);
begin
  FCacheObj.AgoraFixo := FInicio + AMinutosDesdeInicio / MinsPerDay;
end;

procedure TTestMarcoFiscalCache.Guardar(const AChave: string);
var
  Vigencias: TVigenciasMarcoFiscal;
  VigenciasObtidas: TVigenciasMarcoFiscal;
begin
  FCache.TentarObter(AChave, VigenciasObtidas);
  Vigencias.Producao := EncodeDate(2027, 1, 1);
  Vigencias.Homologacao := EncodeDate(2026, 12, 1);
  FCache.Guardar(AChave, Vigencias);
end;

function TTestMarcoFiscalCache.Contem(const AChave: string): Boolean;
var
  Vigencias: TVigenciasMarcoFiscal;
begin
  Result := FCache.TentarObter(AChave, Vigencias);
end;

procedure TTestMarcoFiscalCache.DeveRetornarFalsoQuandoChaveNaoFoiGuardada;
begin
  Assert.IsFalse(Contem('CHAVE.A'));
end;

procedure TTestMarcoFiscalCache.DeveRetornarVigenciasGuardadasDentroDaJanela;
var
  Vigencias: TVigenciasMarcoFiscal;
begin
  Guardar('CHAVE.A');
  AjustarAgora(20);

  Assert.IsTrue(FCache.TentarObter('CHAVE.A', Vigencias));
  Assert.AreEqual(EncodeDate(2027, 1, 1), Vigencias.Producao);
  Assert.AreEqual(EncodeDate(2026, 12, 1), Vigencias.Homologacao);
  Assert.IsFalse(Contem('CHAVE.B'));
end;

procedure TTestMarcoFiscalCache.DeveManterEntradasQuandoEstadoNaoMudaAposAJanela;
begin
  Guardar('CHAVE.A');
  AjustarAgora(40);

  Assert.IsTrue(Contem('CHAVE.A'));
end;

procedure TTestMarcoFiscalCache.DeveLimparQuandoCursorMudaAposAJanela;
begin
  Guardar('CHAVE.A');
  ConfigurarEstado(6, FInicio, FInicio, 'sincronizado');
  AjustarAgora(40);

  Assert.IsFalse(Contem('CHAVE.A'));
end;

procedure TTestMarcoFiscalCache.DeveLimparQuandoUltimaSincronizacaoMudaAposAJanela;
var
  NovaSincronizacao: TDateTime;
begin
  Guardar('CHAVE.A');
  NovaSincronizacao := IncMinute(FInicio, 38);
  ConfigurarEstado(5, NovaSincronizacao, NovaSincronizacao, 'sem_novidades');
  AjustarAgora(40);

  Assert.IsFalse(Contem('CHAVE.A'));
end;

procedure TTestMarcoFiscalCache.DeveManterEntradasAteOFimDaJanelaMesmoComCursorAlterado;
begin
  Guardar('CHAVE.A');
  ConfigurarEstado(6, FInicio, FInicio, 'sincronizado');
  AjustarAgora(34);

  Assert.IsTrue(Contem('CHAVE.A'));
end;

procedure TTestMarcoFiscalCache.DeveLimitarJanelaAMetadeDaFrequenciaDeSucesso;
begin
  // Proxima sincronizacao em 55 min, mas a janela fica limitada a 30 min.
  Guardar('CHAVE.A');
  ConfigurarEstado(6, FInicio, FInicio, 'sincronizado');
  AjustarAgora(36);

  Assert.IsFalse(Contem('CHAVE.A'));
end;

procedure TTestMarcoFiscalCache.DeveUsarJanelaMinimaQuandoSincronizacaoEstaAtrasada;
begin
  AjustarAgora(120);
  Guardar('CHAVE.A');
  ConfigurarEstado(6, FInicio, FInicio, 'sincronizado');

  AjustarAgora(120.5);
  Assert.IsTrue(Contem('CHAVE.A'));

  AjustarAgora(121.5);
  Assert.IsFalse(Contem('CHAVE.A'));
end;

procedure TTestMarcoFiscalCache.DeveEncerrarJanelaNaProximaTentativaAposFalha;
begin
  ConfigurarEstado(5, FInicio, IncMinute(FInicio, 10), 'falha');
  AjustarAgora(12);
  Guardar('CHAVE.A');
  ConfigurarEstado(6, FInicio, IncMinute(FInicio, 10), 'falha');

  AjustarAgora(24);
  Assert.IsTrue(Contem('CHAVE.A'));

  AjustarAgora(26);
  Assert.IsFalse(Contem('CHAVE.A'));
end;

procedure TTestMarcoFiscalCache.DeveIgnorarCacheQuandoLeituraDoEstadoFalha;
begin
  FEstado.FalharLeitura := True;

  Guardar('CHAVE.A');

  Assert.IsFalse(Contem('CHAVE.A'));
end;

procedure TTestMarcoFiscalCache.DeveLimparQuandoLeituraDoEstadoFalhaAposAJanela;
begin
  Guardar('CHAVE.A');
  FEstado.FalharLeitura := True;
  AjustarAgora(40);

  Assert.IsFalse(Contem('CHAVE.A'));

  FEstado.FalharLeitura := False;
  Assert.IsFalse(Contem('CHAVE.A'));
end;

procedure TTestMarcoFiscalCache.DeveDescartarEntradaGravadaAntesDeCommitRemoto;
var
  Vigencias: TVigenciasMarcoFiscal;
begin
  Assert.IsFalse(FCache.TentarObter('CHAVE.A', Vigencias));

  AjustarAgora(40);
  ConfigurarEstado(6, FInicio, FInicio, 'sincronizado');
  Vigencias.Producao := EncodeDate(2027, 1, 1);
  Vigencias.Homologacao := EncodeDate(2026, 12, 1);
  FCache.Guardar('CHAVE.A', Vigencias);

  Assert.IsFalse(Contem('CHAVE.A'));
end;

procedure TTestMarcoFiscalCache.DeveIgnorarGuardarSemValidacaoPrevia;
var
  Vigencias: TVigenciasMarcoFiscal;
begin
  Vigencias.Producao := EncodeDate(2027, 1, 1);
  Vigencias.Homologacao := EncodeDate(2026, 12, 1);
  FCache.Guardar('CHAVE.A', Vigencias);

  Assert.IsFalse(Contem('CHAVE.A'));
end;

procedure TTestMarcoFiscalCache.DeveVoltarAGravarAposFalhaDeLeitura;
begin
  FEstado.FalharLeitura := True;
  Guardar('CHAVE.A');

  FEstado.FalharLeitura := False;
  Assert.IsFalse(Contem('CHAVE.A'));

  Guardar('CHAVE.A');
  Assert.IsTrue(Contem('CHAVE.A'));
end;

procedure TTestMarcoFiscalCache.DeveRelerEstadoQuandoRelogioRecua;
begin
  Guardar('CHAVE.A');
  Assert.IsTrue(Contem('CHAVE.A'));

  ConfigurarEstado(6, FInicio, FInicio, 'sincronizado');
  AjustarAgora(4);

  Assert.IsFalse(Contem('CHAVE.A'));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestMarcoFiscalCache);

end.
