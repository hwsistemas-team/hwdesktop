unit Test_ResolverRegimeDocumentoUseCase;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  DateAndTimeNullableUnit,
  MarcoFiscalTypesUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit,
  ResolverRegimeSimplesUseCaseUnit,
  ResolverRegimeDocumentoUseCaseUnit,
  SituacaoSimplesDocumentoTypesUnit,
  StubRegimesSimplesRepositoryUnit,
  StubEmpresasRepositoryUnit,
  FakeMarcoFiscalVigenciaResolverUnit;

type
  [TestFixture]
  TTestResolverRegimeDocumentoUseCase = class
  private
    FRegimesRepo: TRegimesSimplesRepositoryStub;
    FEmpresasRepo: TEmpresasRepositoryStub;
    FMarco: TFakeMarcoFiscalVigenciaResolver;
    FUseCase: ResolverRegimeDocumentoUseCase;
    procedure Semear(const AId: string; AInicio: TDate;
      ARegime: RegimeApuracaoSimples; ATp: TipoRegimeIbsCbsSimples);
    procedure VerificarErroAntesDosMarcos(ACrt: Integer; ATp: TipoRegimeIbsCbsSimples;
      ARegime: RegimeApuracaoSimples; const AMensagemEsperada: string);
    procedure VerificarSituacao(ACrt: Integer; ATp: TipoRegimeIbsCbsSimples;
      ARegime: RegimeApuracaoSimples; ASituacao: SituacaoSimplesDocumento);
    procedure VerificarSituacaoAntesDosMarcos(ACrt: Integer; ATp: TipoRegimeIbsCbsSimples;
      ARegime: RegimeApuracaoSimples; ASituacao: SituacaoSimplesDocumento);
    procedure VerificarComMarcosPadrao(ACrt: Integer; const AAmbiente: AmbienteExecucao;
      AData: TDate; ASituacao: SituacaoSimplesDocumento);
    procedure VerificarJanelasPadrao(ACrt: Integer; ATp: TipoRegimeIbsCbsSimples;
      ARegime: RegimeApuracaoSimples; ASemGrupos, ASemLinha, AComLinha: SituacaoSimplesDocumento);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure DevePreencherTpNuloParaCrt1SemRegimeRegular;
    [Test]
    procedure DevePreencherTp1ParaCrt1ComRegimeRegular;
    [Test]
    procedure DeveValidarTpGravadoDivergenteNaConfirmacao;
    [Test]
    procedure DeveNaoValidarTpGravadoNaInclusao;
    [Test]
    procedure DeveDispensarOMarcoParaCrt1ComRegistro;
    [Test]
    procedure DeveRetornarS7ParaCrt3SemRegistro;
    [Test]
    procedure DeveUsarCabecalhoDoDocumentoQuandoRegimeNaoAplicavel;
    [Test]
    procedure DeveIgnorarCadastroDeRegimeQuandoRegimeNaoAplicavel;
    [Test]
    procedure DeveRetornarSemRtcParaCrt4QuandoRegimeNaoAplicavel;
    [Test]
    procedure DeveRetornarS0SemRegistroAntesDoMarco;
    [Test]
    procedure DeveRetornarS2SemRegistroDepoisDoMarco;
    [Test]
    procedure DeveManterTpDoDocumentoDeTerceiro;
    [Test]
    procedure DeveRecusarRegimeIncoerenteComOCrtDaNotaAntesDosMarcos;
    [Test]
    procedure DeveRecusarRegimeIncoerenteParaCrt3AntesDosMarcos;
    [Test]
    procedure NaoDeveRecusarPeloRegimeRegularOuSnAntesDosMarcos;
    [Test]
    procedure DeveDeterminarASituacaoSemConsiderarORegimeRegularOuSn;
    [Test]
    procedure DeveAceitarNotaCrt1ComTipo1ERegimeRegularOuSn2;
    [Test]
    procedure DeveRecusarTipoRegimeForaDoDominioAntesDosMarcos;
    [Test]
    procedure DeveRecusarRegimeNaoDefinidoAntesDosMarcos;
    [Test]
    procedure DeveRecusarCrt4ComRegimeCadastrado;
    [Test]
    procedure DeveResolverCadaLinhaDaTabelaDaNt;
    [Test]
    procedure DeveAplicarOsMarcosPadraoParaCrt1SemRegimeRegular;
    [Test]
    procedure DeveAplicarOsMarcosPadraoParaCrt1ComRegimeRegular;
    [Test]
    procedure DeveAplicarOsMarcosPadraoParaCrt2SemRegimeRegular;
    [Test]
    procedure DeveAplicarOsMarcosPadraoParaCrt2ComRegimeRegular;
    [Test]
    procedure DeveAplicarOsMarcosPadraoParaCrt3PendenteCrt1;
    [Test]
    procedure DeveAplicarOsMarcosPadraoParaCrt3PendenteCrt2;
    [Test]
    procedure DeveAplicarOsMarcosPadraoParaCrt3PendenteComRegimeRegular;
  end;

implementation

uses
  ValidacaoOutputUnit,
  InicioVigenciaRtcUnit,
  InicioVigenciaRtcResolverProviderUnit,
  IMarcoFiscalVigenciaResolverUnit,
  MarcoFiscalVigenciaResolverUnit,
  FakeMarcoFiscalRepositoryUnit,
  FakeMarcoFiscalCacheUnit;

procedure TTestResolverRegimeDocumentoUseCase.Setup;
begin
  FRegimesRepo := TRegimesSimplesRepositoryStub.Create;
  FEmpresasRepo := TEmpresasRepositoryStub.Create;
  FMarco := TFakeMarcoFiscalVigenciaResolver.Create;
  FUseCase := ResolverRegimeDocumentoUseCase.Create(
    ResolverRegimeSimplesUseCase.Create(FRegimesRepo, FEmpresasRepo), FMarco);
end;

procedure TTestResolverRegimeDocumentoUseCase.TearDown;
begin
  FUseCase.Free;
  FMarco := nil;
  FEmpresasRepo.Free;
  FRegimesRepo.Free;
end;

procedure TTestResolverRegimeDocumentoUseCase.Semear(const AId: string;
  AInicio: TDate; ARegime: RegimeApuracaoSimples;
  ATp: TipoRegimeIbsCbsSimples);
var
  Vigencia: RegimeSimplesEtd;
begin
  Vigencia := NovaVigenciaDeTeste(AId, 1, AInicio, 0, ARegime, ATp);
  try
    FRegimesRepo.Semear(Vigencia);
  finally
    Vigencia.Free;
  end;
end;

procedure TTestResolverRegimeDocumentoUseCase.DevePreencherTpNuloParaCrt1SemRegimeRegular;
var
  R: ResultadoRegimeDocumento;
begin
  Semear('R1', EncodeDate(2027, 1, 1), rasIbsCbsNoDAS, trisNaoInformado);
  FMarco.ConfigurarAtivacao(True);

  R := FUseCase.Executar(1, 1, EncodeDate(2027, 2, 15),
    AmbienteExecucao.Producao, True, trisNaoInformado, False);

  Assert.IsTrue(R.Validacoes.IsValid);
  Assert.AreEqual(Ord(ssdSnPleno), Ord(R.Situacao));
  Assert.AreEqual(Ord(trisNaoInformado), Ord(R.TpRegimeIbsCbs));
end;

procedure TTestResolverRegimeDocumentoUseCase.DevePreencherTp1ParaCrt1ComRegimeRegular;
var
  R: ResultadoRegimeDocumento;
begin
  Semear('R1', EncodeDate(2027, 1, 1), rasAmbosRegulares, trisSnRegimeRegular);
  FMarco.ConfigurarAtivacao(True);

  R := FUseCase.Executar(1, 1, EncodeDate(2027, 2, 15),
    AmbienteExecucao.Producao, True, trisNaoInformado, False);

  Assert.IsTrue(R.Validacoes.IsValid);
  Assert.AreEqual(Ord(ssdSnRegimeRegular), Ord(R.Situacao));
  Assert.AreEqual(Ord(trisSnRegimeRegular), Ord(R.TpRegimeIbsCbs));
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveValidarTpGravadoDivergenteNaConfirmacao;
var
  R: ResultadoRegimeDocumento;
begin
  Semear('R1', EncodeDate(2027, 1, 1), rasAmbosRegulares, trisSnRegimeRegular);
  FMarco.ConfigurarAtivacao(True);

  R := FUseCase.Executar(1, 1, EncodeDate(2027, 2, 15),
    AmbienteExecucao.Producao, True, trisPendenteCrt1, True);

  Assert.IsFalse(R.Validacoes.IsValid);
  Assert.IsTrue(Pos('difere do regime do Simples Nacional', R.Mensagem) > 0);
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveNaoValidarTpGravadoNaInclusao;
var
  R: ResultadoRegimeDocumento;
begin
  Semear('R1', EncodeDate(2027, 1, 1), rasAmbosRegulares, trisSnRegimeRegular);
  FMarco.ConfigurarAtivacao(True);

  R := FUseCase.Executar(1, 1, EncodeDate(2027, 2, 15),
    AmbienteExecucao.Producao, True, trisPendenteCrt1, False);

  Assert.IsTrue(R.Validacoes.IsValid);
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveDispensarOMarcoParaCrt1ComRegistro;
var
  R: ResultadoRegimeDocumento;
begin
  Semear('R1', EncodeDate(2026, 1, 1), rasIbsCbsNoDAS, trisNaoInformado);
  FMarco.ConfigurarAtivacao(False);

  R := FUseCase.Executar(1, 1, EncodeDate(2026, 6, 1),
    AmbienteExecucao.Producao, True, trisNaoInformado, False);

  Assert.IsTrue(R.Validacoes.IsValid);
  Assert.AreEqual(Ord(ssdSnPleno), Ord(R.Situacao));
  Assert.AreEqual(Ord(trisNaoInformado), Ord(R.TpRegimeIbsCbs));
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveRetornarS7ParaCrt3SemRegistro;
var
  R: ResultadoRegimeDocumento;
begin
  FMarco.ConfigurarAtivacao(False);

  R := FUseCase.Executar(1, 3, EncodeDate(2026, 6, 1),
    AmbienteExecucao.Producao, True, trisNaoInformado, False);

  Assert.IsTrue(R.Validacoes.IsValid);
  Assert.AreEqual(Ord(ssdRegimeNormal), Ord(R.Situacao));
  Assert.AreEqual(Ord(trisNaoInformado), Ord(R.TpRegimeIbsCbs));
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveUsarCabecalhoDoDocumentoQuandoRegimeNaoAplicavel;
var
  R: ResultadoRegimeDocumento;
begin
  Semear('R1', EncodeDate(2027, 1, 1), rasAmbosRegulares, trisSnRegimeRegular);
  FMarco.ConfigurarAtivacao(True);

  R := FUseCase.Executar(1, 1, EncodeDate(2027, 2, 15),
    AmbienteExecucao.Producao, False, trisNaoInformado, False);

  Assert.IsTrue(R.Validacoes.IsValid);
  Assert.AreEqual(Ord(ssdSnPleno), Ord(R.Situacao));
  Assert.AreEqual(Ord(trisNaoInformado), Ord(R.TpRegimeIbsCbs));
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveIgnorarCadastroDeRegimeQuandoRegimeNaoAplicavel;
var
  R: ResultadoRegimeDocumento;
begin
  Semear('R1', EncodeDate(2027, 1, 1), rasIbsCbsNoDAS, trisNaoInformado);
  Semear('R2', EncodeDate(2027, 1, 1), rasAmbosRegulares, trisSnRegimeRegular);
  FMarco.ConfigurarAtivacao(True);

  R := FUseCase.Executar(1, 1, EncodeDate(2027, 2, 15),
    AmbienteExecucao.Producao, False, trisNaoInformado, False);

  Assert.IsTrue(R.Validacoes.IsValid);
  Assert.AreEqual(Ord(ssdSnPleno), Ord(R.Situacao));
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveRetornarSemRtcParaCrt4QuandoRegimeNaoAplicavel;
var
  R: ResultadoRegimeDocumento;
begin
  FMarco.ConfigurarAtivacao(True);

  R := FUseCase.Executar(1, 4, EncodeDate(2027, 2, 15),
    AmbienteExecucao.Producao, False, trisNaoInformado, False);

  Assert.IsTrue(R.Validacoes.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveRetornarS0SemRegistroAntesDoMarco;
var
  R: ResultadoRegimeDocumento;
begin
  FMarco.ConfigurarAtivacao(False);

  R := FUseCase.Executar(1, 1, EncodeDate(2027, 2, 15),
    AmbienteExecucao.Producao, True, trisNaoInformado, False);

  Assert.IsTrue(R.Validacoes.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveRetornarS2SemRegistroDepoisDoMarco;
var
  R: ResultadoRegimeDocumento;
begin
  FMarco.ConfigurarAtivacao(True);

  R := FUseCase.Executar(1, 1, EncodeDate(2027, 3, 15),
    AmbienteExecucao.Producao, True, trisNaoInformado, False);

  Assert.IsTrue(R.Validacoes.IsValid);
  Assert.AreEqual(Ord(ssdSnPleno), Ord(R.Situacao));
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveManterTpDoDocumentoDeTerceiro;
var
  R: ResultadoRegimeDocumento;
begin
  Semear('R1', EncodeDate(2027, 1, 1), rasIbsCbsNoDAS, trisNaoInformado);
  FMarco.ConfigurarAtivacao(True);

  R := FUseCase.Executar(1, 3, EncodeDate(2027, 2, 15),
    AmbienteExecucao.Producao, False, trisPendenteCrt2, False);

  Assert.IsTrue(R.Validacoes.IsValid);
  Assert.AreEqual(Ord(ssdPendenteCrt2), Ord(R.Situacao));
  Assert.AreEqual(Ord(trisPendenteCrt2), Ord(R.TpRegimeIbsCbs));
end;

procedure TTestResolverRegimeDocumentoUseCase.VerificarErroAntesDosMarcos(ACrt: Integer;
  ATp: TipoRegimeIbsCbsSimples; ARegime: RegimeApuracaoSimples; const AMensagemEsperada: string);
var
  Id: string;
  Inicio: TDate;
  R: ResultadoRegimeDocumento;
begin
  // Cada chamada usa um dia próprio de 2026, anterior ao início do IBS/CBS e ao marco do Simples.
  Inicio := EncodeDate(2026, 6, 1) + FRegimesRepo.Quantidade;
  Id := 'R' + IntToStr(FRegimesRepo.Quantidade);
  Semear(Id, Inicio, ARegime, ATp);
  FRegimesRepo.Armazenada(Id).FimVigencia := DateNullable.Create(Inicio);
  FMarco.ConfigurarAtivacao(False);

  R := FUseCase.Executar(1, ACrt, Inicio, AmbienteExecucao.Producao, True, trisNaoInformado, False);

  Assert.IsFalse(R.Validacoes.IsValid, AMensagemEsperada);
  Assert.IsTrue(Pos(AMensagemEsperada, R.Mensagem) > 0, R.Mensagem);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
  Assert.AreEqual(Ord(trisNaoInformado), Ord(R.TpRegimeIbsCbs));
  Assert.AreEqual(0, FMarco.Chamadas);
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveRecusarRegimeIncoerenteComOCrtDaNotaAntesDosMarcos;
begin
  VerificarErroAntesDosMarcos(1, trisPendenteCrt1, rasIbsCbsNoDAS,
    'Para o CRT 1, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser não informado ou 1.');
  VerificarErroAntesDosMarcos(2, trisPendenteCrt2, rasCbsNoDASIbsRegular,
    'Para o CRT 2, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser não informado ou 1.');
  VerificarErroAntesDosMarcos(2, trisPendenteRegimeRegular, rasAmbosRegulares,
    'Para o CRT 2, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser não informado ou 1.');
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveRecusarRegimeIncoerenteParaCrt3AntesDosMarcos;
begin
  VerificarErroAntesDosMarcos(3, trisNaoInformado, rasIbsCbsNoDAS,
    'Para o CRT 3, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser 2, 3 ou 4.');
  VerificarErroAntesDosMarcos(3, trisNaoInformado, rasCbsNoDASIbsRegular,
    'Para o CRT 3, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser 2, 3 ou 4.');
  VerificarErroAntesDosMarcos(3, trisSnRegimeRegular, rasAmbosRegulares,
    'Para o CRT 3, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser 2, 3 ou 4.');
end;

procedure TTestResolverRegimeDocumentoUseCase.VerificarSituacaoAntesDosMarcos(ACrt: Integer;
  ATp: TipoRegimeIbsCbsSimples; ARegime: RegimeApuracaoSimples; ASituacao: SituacaoSimplesDocumento);
var
  Id: string;
  Inicio: TDate;
  R: ResultadoRegimeDocumento;
begin
  Inicio := EncodeDate(2026, 6, 1) + FRegimesRepo.Quantidade;
  Id := 'R' + IntToStr(FRegimesRepo.Quantidade);
  Semear(Id, Inicio, ARegime, ATp);
  FRegimesRepo.Armazenada(Id).FimVigencia := DateNullable.Create(Inicio);
  FMarco.ConfigurarAtivacao(False);

  R := FUseCase.Executar(1, ACrt, Inicio, AmbienteExecucao.Producao, True, trisNaoInformado, False);

  Assert.IsTrue(R.Validacoes.IsValid, R.Mensagem);
  Assert.AreEqual(Ord(ASituacao), Ord(R.Situacao));
  Assert.AreEqual(Ord(ATp), Ord(R.TpRegimeIbsCbs));
end;

procedure TTestResolverRegimeDocumentoUseCase.NaoDeveRecusarPeloRegimeRegularOuSnAntesDosMarcos;
begin
  VerificarSituacaoAntesDosMarcos(1, trisNaoInformado, rasCbsNoDASIbsRegular, ssdSnPleno);
  VerificarSituacaoAntesDosMarcos(2, trisNaoInformado, rasIbsCbsNoDAS, ssdSnSublimite);
  VerificarSituacaoAntesDosMarcos(3, trisPendenteCrt2, rasIbsCbsNoDAS, ssdPendenteCrt2);
  VerificarSituacaoAntesDosMarcos(1, trisSnRegimeRegular, rasIbsCbsNoDAS, ssdSnRegimeRegular);
  VerificarSituacaoAntesDosMarcos(3, trisPendenteCrt1, rasCbsNoDASIbsRegular, ssdPendenteCrt1);
  VerificarSituacaoAntesDosMarcos(1, trisNaoInformado, rasAmbosRegulares, ssdSnPleno);
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveDeterminarASituacaoSemConsiderarORegimeRegularOuSn;
var
  Regime: RegimeApuracaoSimples;
begin
  for Regime := rasIbsCbsNoDAS to rasAmbosRegulares do
  begin
    VerificarSituacao(1, trisNaoInformado, Regime, ssdSnPleno);
    VerificarSituacao(1, trisSnRegimeRegular, Regime, ssdSnRegimeRegular);
    VerificarSituacao(2, trisNaoInformado, Regime, ssdSnSublimite);
    VerificarSituacao(2, trisSnRegimeRegular, Regime, ssdSnRegimeRegular);
    VerificarSituacao(3, trisPendenteCrt1, Regime, ssdPendenteCrt1);
    VerificarSituacao(3, trisPendenteCrt2, Regime, ssdPendenteCrt2);
    VerificarSituacao(3, trisPendenteRegimeRegular, Regime, ssdPendenteRegimeRegular);
  end;
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveAceitarNotaCrt1ComTipo1ERegimeRegularOuSn2;
begin
  VerificarSituacao(1, trisSnRegimeRegular, rasCbsNoDASIbsRegular, ssdSnRegimeRegular);
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveRecusarTipoRegimeForaDoDominioAntesDosMarcos;
begin
  VerificarErroAntesDosMarcos(1, TipoRegimeIbsCbsSimples(5), rasIbsCbsNoDAS,
    'Informe um tipo de regime IBS/CBS (NF-e / NFC-e) válido (não informado ou de 1 a 4).');
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveRecusarRegimeNaoDefinidoAntesDosMarcos;
begin
  VerificarErroAntesDosMarcos(1, trisNaoInformado, rasNaoDefinido, 'tem regime inválido');
  VerificarErroAntesDosMarcos(3, trisPendenteCrt1, rasNaoDefinido, 'tem regime inválido');
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveRecusarCrt4ComRegimeCadastrado;
begin
  VerificarErroAntesDosMarcos(4, trisNaoInformado, rasIbsCbsNoDAS,
    'O CRT 4 não admite regime IBS/CBS do Simples Nacional cadastrado.');
  VerificarErroAntesDosMarcos(4, trisSnRegimeRegular, rasAmbosRegulares,
    'O CRT 4 não admite regime IBS/CBS do Simples Nacional cadastrado.');
end;

procedure TTestResolverRegimeDocumentoUseCase.VerificarSituacao(ACrt: Integer;
  ATp: TipoRegimeIbsCbsSimples; ARegime: RegimeApuracaoSimples; ASituacao: SituacaoSimplesDocumento);
var
  Id: string;
  Inicio: TDate;
  R: ResultadoRegimeDocumento;
begin
  Inicio := EncodeDate(2027, 6, 1) + FRegimesRepo.Quantidade;
  Id := 'R' + IntToStr(FRegimesRepo.Quantidade);
  Semear(Id, Inicio, ARegime, ATp);
  FRegimesRepo.Armazenada(Id).FimVigencia := DateNullable.Create(Inicio);
  FMarco.ConfigurarAtivacao(True);

  R := FUseCase.Executar(1, ACrt, Inicio, AmbienteExecucao.Producao, True, trisNaoInformado, False);

  Assert.IsTrue(R.Validacoes.IsValid, R.Mensagem);
  Assert.AreEqual(Ord(ASituacao), Ord(R.Situacao));
  Assert.AreEqual(Ord(ATp), Ord(R.TpRegimeIbsCbs));
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveResolverCadaLinhaDaTabelaDaNt;
begin
  VerificarSituacao(1, trisSnRegimeRegular, rasAmbosRegulares, ssdSnRegimeRegular);
  VerificarSituacao(2, trisSnRegimeRegular, rasAmbosRegulares, ssdSnRegimeRegular);
  VerificarSituacao(1, trisNaoInformado, rasIbsCbsNoDAS, ssdSnPleno);
  VerificarSituacao(2, trisNaoInformado, rasCbsNoDASIbsRegular, ssdSnSublimite);
  VerificarSituacao(3, trisPendenteCrt1, rasIbsCbsNoDAS, ssdPendenteCrt1);
  VerificarSituacao(3, trisPendenteCrt2, rasCbsNoDASIbsRegular, ssdPendenteCrt2);
  VerificarSituacao(3, trisPendenteRegimeRegular, rasAmbosRegulares, ssdPendenteRegimeRegular);
end;

function CriarUseCaseComMarcos(ARegimesRepo: TRegimesSimplesRepositoryStub;
  AEmpresasRepo: TEmpresasRepositoryStub;
  const AMarcos: IMarcoFiscalVigenciaResolver): IResolverRegimeDocumentoUseCase;
begin
  Result := ResolverRegimeDocumentoUseCase.Create(
    ResolverRegimeSimplesUseCase.Create(ARegimesRepo, AEmpresasRepo), AMarcos);
end;

// Resolver real sobre repositório sem marcos gravados: valem as datas padrão do código.
procedure TTestResolverRegimeDocumentoUseCase.VerificarComMarcosPadrao(ACrt: Integer;
  const AAmbiente: AmbienteExecucao; AData: TDate; ASituacao: SituacaoSimplesDocumento);
var
  MarcosRepo: TFakeMarcoFiscalRepository;
  Marcos: IMarcoFiscalVigenciaResolver;
  UseCase: IResolverRegimeDocumentoUseCase;
  R: ResultadoRegimeDocumento;
  Caso: string;
begin
  Caso := Format('CRT %d, %s, homologação %d, %d linha(s)', [ACrt,
    FormatDateTime('yyyy-mm-dd', AData), Ord(AAmbiente.Tipo = aeHomologacao),
    FRegimesRepo.Quantidade]);
  MarcosRepo := TFakeMarcoFiscalRepository.Create;
  try
    Marcos := MarcoFiscalVigenciaResolver.Create(MarcosRepo, TFakeMarcoFiscalCache.Create);
    InicioVigenciaRtc.Registrar(InicioVigenciaRtcResolverProvider.Create(Marcos));
    try
      UseCase := CriarUseCaseComMarcos(FRegimesRepo, FEmpresasRepo, Marcos);
      R := UseCase.Executar(1, ACrt, AData, AAmbiente, True, trisNaoInformado, False);
      Assert.IsTrue(R.Validacoes.IsValid, Caso + ': ' + R.Mensagem);
      Assert.AreEqual(Ord(ASituacao), Ord(R.Situacao), Caso);
    finally
      InicioVigenciaRtc.Registrar(nil);
    end;
  finally
    UseCase := nil;
    Marcos := nil;
    MarcosRepo.Free;
  end;
end;

procedure TTestResolverRegimeDocumentoUseCase.VerificarJanelasPadrao(ACrt: Integer;
  ATp: TipoRegimeIbsCbsSimples; ARegime: RegimeApuracaoSimples;
  ASemGrupos, ASemLinha, AComLinha: SituacaoSimplesDocumento);
begin
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Producao, EncodeDate(2026, 12, 31), ASemGrupos);
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Producao, EncodeDate(2027, 1, 1), ASemGrupos);
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Producao, EncodeDate(2027, 2, 28), ASemGrupos);
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Producao, EncodeDate(2027, 3, 1), ASemLinha);
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Homologacao, EncodeDate(2026, 11, 30), ASemGrupos);
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Homologacao, EncodeDate(2026, 12, 1), ASemGrupos);
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Homologacao, EncodeDate(2027, 2, 28), ASemGrupos);
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Homologacao, EncodeDate(2027, 3, 1), ASemLinha);

  // Com a linha, só o início da vigência dela decide.
  Semear('R1', EncodeDate(2026, 6, 1), ARegime, ATp);

  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Producao, EncodeDate(2026, 5, 31), ASemGrupos);
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Producao, EncodeDate(2026, 6, 1), AComLinha);
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Producao, EncodeDate(2026, 12, 31), AComLinha);
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Producao, EncodeDate(2027, 1, 1), AComLinha);
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Producao, EncodeDate(2027, 2, 28), AComLinha);
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Producao, EncodeDate(2027, 3, 1), AComLinha);
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Homologacao, EncodeDate(2026, 11, 30), AComLinha);
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Homologacao, EncodeDate(2026, 12, 1), AComLinha);
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Homologacao, EncodeDate(2027, 2, 28), AComLinha);
  VerificarComMarcosPadrao(ACrt, AmbienteExecucao.Homologacao, EncodeDate(2027, 3, 1), AComLinha);
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveAplicarOsMarcosPadraoParaCrt1SemRegimeRegular;
begin
  VerificarJanelasPadrao(1, trisNaoInformado, rasIbsCbsNoDAS,
    ssdSemRtc, ssdSnPleno, ssdSnPleno);
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveAplicarOsMarcosPadraoParaCrt1ComRegimeRegular;
begin
  VerificarJanelasPadrao(1, trisSnRegimeRegular, rasAmbosRegulares,
    ssdSemRtc, ssdSnPleno, ssdSnRegimeRegular);
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveAplicarOsMarcosPadraoParaCrt2SemRegimeRegular;
begin
  VerificarJanelasPadrao(2, trisNaoInformado, rasCbsNoDASIbsRegular,
    ssdSemRtc, ssdSnSublimite, ssdSnSublimite);
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveAplicarOsMarcosPadraoParaCrt2ComRegimeRegular;
begin
  VerificarJanelasPadrao(2, trisSnRegimeRegular, rasAmbosRegulares,
    ssdSemRtc, ssdSnSublimite, ssdSnRegimeRegular);
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveAplicarOsMarcosPadraoParaCrt3PendenteCrt1;
begin
  VerificarJanelasPadrao(3, trisPendenteCrt1, rasIbsCbsNoDAS,
    ssdRegimeNormal, ssdRegimeNormal, ssdPendenteCrt1);
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveAplicarOsMarcosPadraoParaCrt3PendenteCrt2;
begin
  VerificarJanelasPadrao(3, trisPendenteCrt2, rasCbsNoDASIbsRegular,
    ssdRegimeNormal, ssdRegimeNormal, ssdPendenteCrt2);
end;

procedure TTestResolverRegimeDocumentoUseCase.DeveAplicarOsMarcosPadraoParaCrt3PendenteComRegimeRegular;
begin
  VerificarJanelasPadrao(3, trisPendenteRegimeRegular, rasAmbosRegulares,
    ssdRegimeNormal, ssdRegimeNormal, ssdPendenteRegimeRegular);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestResolverRegimeDocumentoUseCase);

end.
