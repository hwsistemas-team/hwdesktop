unit Test_ResolverRegimeDocumentoUseCase;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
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
    procedure DeveRetornarSemRtcParaCrt1AntesDe2027;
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
  end;

implementation

uses
  ValidacaoOutputUnit;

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

procedure TTestResolverRegimeDocumentoUseCase.DeveRetornarSemRtcParaCrt1AntesDe2027;
var
  R: ResultadoRegimeDocumento;
begin
  Semear('R1', EncodeDate(2026, 1, 1), rasIbsCbsNoDAS, trisNaoInformado);
  FMarco.ConfigurarAtivacao(False);

  R := FUseCase.Executar(1, 1, EncodeDate(2026, 6, 1),
    AmbienteExecucao.Producao, True, trisNaoInformado, False);

  Assert.IsTrue(R.Validacoes.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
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

initialization
  TDUnitX.RegisterTestFixture(TTestResolverRegimeDocumentoUseCase);

end.
