unit Test_SituacaoSimplesDocumentoService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  RegimeSimplesTypesUnit,
  ValidacaoOutputUnit,
  SituacaoSimplesDocumentoTypesUnit,
  SituacaoSimplesDocumentoServiceUnit;

type
  [TestFixture]
  TTestSituacaoSimplesDocumentoService = class
  public
    [Test]
    procedure DeveRetornarS0ParaCrt1SemRegistroAntesDoMarcoEmProducao;
    [Test]
    procedure DeveRetornarS2ParaCrt1SemRegistroDepoisDoMarcoEmHomologacao;
    [Test]
    procedure DeveRetornarS3ParaCrt2SemRegistroDepoisDoMarcoEmHomologacao;
    [Test]
    procedure DeveRetornarS1ParaCrt1ComRegimeRegular;
    [Test]
    procedure DeveRetornarS1ParaCrt2ComRegimeRegular;
    [Test]
    procedure DeveRetornarS2ParaCrt1ComApuracaoNoDas;
    [Test]
    procedure DeveRetornarS3ParaCrt2ComApuracaoCbsNoDas;
    [Test]
    procedure DeveRetornarS8ParaCrt4;
    [Test]
    procedure DeveRetornarS7ParaCrt3SemRegistro;
    [Test]
    procedure DeveRetornarS4ParaCrt3PendenteCrt1;
    [Test]
    procedure DeveRetornarS5ParaCrt3PendenteCrt2;
    [Test]
    procedure DeveRetornarS6ParaCrt3PendenteComRegimeRegular;
    [Test]
    procedure DeveRetornarS0ParaCrt1ComRegistroAntesDe2027EmProducao;
    [Test]
    procedure DeveRetornarS2ParaCrt1ComRegistroAntesDe2027EmHomologacao;
    [Test]
    procedure DeveRetornarS7ParaCrt3ComRegistroAntesDe2027EmProducao;
    [Test]
    procedure DeveRetornarS0ParaCrt3AntesDe2026;
    [Test]
    procedure DeveRetornarS0ParaCrt1Em2025ComRegistro;
    [Test]
    procedure DeveRetornarS1ParaTerceiroComRegimeRegularEm2026;
    [Test]
    procedure DeveRetornarS0ParaRegimeSimplesNaoAplicavelEm2025;
    [Test]
    procedure DeveRetornarSemRtcParaCrt4QuandoRegimeNaoAplicavel;
    [Test]
    procedure DeveValidarCrt1ComTipo2;
    [Test]
    procedure DeveValidarCrt2ComTipo3;
    [Test]
    procedure DeveValidarCrt3ComTipoNaoInformado;
    [Test]
    procedure DeveValidarCrt3ComTipo1;
    [Test]
    procedure DeveValidarCrt1ComApuracao2;
    [Test]
    procedure DeveValidarCrt2ComApuracao1;
    [Test]
    procedure DeveValidarTipo1ComApuracao1;
    [Test]
    procedure DeveValidarTipo2ComApuracao2;
    [Test]
    procedure DeveValidarCrtInvalido;
    [Test]
    procedure DeveFormatarTerceiroDoSimplesPeloCabecalho;
    [Test]
    procedure DeveFormatarTerceiroDoRegimeNormalPeloCabecalho;
    [Test]
    procedure DeveFormatarTerceiroComCrtForaDaTabelaSemValidar;
    [Test]
    procedure DeveExigirOsDoisMarcosParaCrt1ECrt2SemLinhaDeRegime;
    [Test]
    procedure DeveSeguirSoOMarcoDoSimplesParaCrt1ECrt2ComLinhaDeRegime;
    [Test]
    procedure DeveSeguirSoOMarcoDoSimplesParaCrt3ComLinhaDeRegime;
    [Test]
    procedure DeveManterRegimeNormalParaCrt3SemLinhaDeRegimeEmQualquerMarco;
    [Test]
    procedure DeveIgnorarALinhaDeRegimeAntesDoMarcoDoSimples;
    [Test]
    procedure DeveManterSemRtcParaCrt3ComLinhaAntesDe2026;
  end;

implementation

uses
  InicioVigenciaRtcUnit,
  FakeInicioVigenciaRtcProviderUnit;

procedure ConferirEmissaoPropria(ACrt: Integer; AExisteLinha: Boolean;
  AApuracao: RegimeApuracaoSimples; ATp: TipoRegimeIbsCbsSimples; AData: TDate;
  AMarcoAtivo: Boolean; AEsperada: SituacaoSimplesDocumento);
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
  EmHomologacao: Boolean;
  TpEsperado: TipoRegimeIbsCbsSimples;
  Caso: string;
begin
  TpEsperado := trisNaoInformado;
  if AExisteLinha and not (AEsperada in [ssdSemRtc, ssdRegimeNormal]) then
    TpEsperado := ATp;

  for EmHomologacao := False to True do
  begin
    Caso := Format('CRT %d, linha %d, tp %d, %s, marco do Simples %d, homologação %d',
      [ACrt, Ord(AExisteLinha), Ord(ATp), DateToStr(AData), Ord(AMarcoAtivo),
       Ord(EmHomologacao)]);
    R := SituacaoSimplesDocumentoService.Determinar(ACrt, AExisteLinha, AApuracao,
      ATp, AData, AMarcoAtivo, EmHomologacao, True, V);
    Assert.IsTrue(V.IsValid, Caso);
    Assert.AreEqual(Ord(AEsperada), Ord(R.Situacao), Caso);
    Assert.AreEqual(Ord(TpEsperado), Ord(R.TpRegimeIbsCbsEsperado), Caso);
  end;
end;

// Marco da reforma em 01/03/2027. Com o marco do Simples inativo, a data não muda o resultado.
procedure ConferirJanelas(ACrt: Integer; AExisteLinha: Boolean;
  AApuracao: RegimeApuracaoSimples; ATp: TipoRegimeIbsCbsSimples;
  AMarcoInativo, AAntesDaReforma, ADepoisDaReforma: SituacaoSimplesDocumento);
begin
  InicioVigenciaRtc.Registrar(
    TFakeInicioVigenciaRtcProvider.Create(EncodeDate(2027, 3, 1)));
  try
    ConferirEmissaoPropria(ACrt, AExisteLinha, AApuracao, ATp,
      EncodeDate(2026, 11, 30), False, AMarcoInativo);
    ConferirEmissaoPropria(ACrt, AExisteLinha, AApuracao, ATp,
      EncodeDate(2027, 2, 28), False, AMarcoInativo);
    ConferirEmissaoPropria(ACrt, AExisteLinha, AApuracao, ATp,
      EncodeDate(2027, 3, 1), False, AMarcoInativo);

    ConferirEmissaoPropria(ACrt, AExisteLinha, AApuracao, ATp,
      EncodeDate(2026, 12, 1), True, AAntesDaReforma);
    ConferirEmissaoPropria(ACrt, AExisteLinha, AApuracao, ATp,
      EncodeDate(2027, 1, 1), True, AAntesDaReforma);
    ConferirEmissaoPropria(ACrt, AExisteLinha, AApuracao, ATp,
      EncodeDate(2027, 2, 28), True, AAntesDaReforma);

    ConferirEmissaoPropria(ACrt, AExisteLinha, AApuracao, ATp,
      EncodeDate(2027, 3, 1), True, ADepoisDaReforma);
  finally
    InicioVigenciaRtc.Registrar(nil);
  end;
end;

// Linha de terceiro (regime Simples nao aplicavel): nunca bloqueia.
procedure ConferirTerceiro(ACrt: Integer; ATp: TipoRegimeIbsCbsSimples;
  AData: TDate; AEsperada: SituacaoSimplesDocumento);
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
  Caso: string;
begin
  Caso := Format('CRT %d, tp %d, %s', [ACrt, Ord(ATp), DateToStr(AData)]);
  R := SituacaoSimplesDocumentoService.Determinar(ACrt, False, rasNaoDefinido,
    ATp, AData, False, False, False, V);
  Assert.IsTrue(V.IsValid, Caso);
  Assert.AreEqual(Ord(AEsperada), Ord(R.Situacao), Caso);
end;

const
  DATA_2026 = 46023; // 2026-01-15
  DATA_2027_02 = 46423; // 2027-02-15


procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS0ParaCrt1SemRegistroAntesDoMarcoEmProducao;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, False, rasNaoDefinido,
    trisNaoInformado, EncodeDate(2026, 6, 1), False, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS2ParaCrt1SemRegistroDepoisDoMarcoEmHomologacao;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, False, rasNaoDefinido,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, True, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnPleno), Ord(R.Situacao));
  Assert.AreEqual(Ord(trisNaoInformado), Ord(R.TpRegimeIbsCbsEsperado));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS3ParaCrt2SemRegistroDepoisDoMarcoEmHomologacao;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(2, False, rasNaoDefinido,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, True, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnSublimite), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS1ParaCrt1ComRegimeRegular;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasAmbosRegulares,
    trisSnRegimeRegular, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnRegimeRegular), Ord(R.Situacao));
  Assert.AreEqual(Ord(trisSnRegimeRegular), Ord(R.TpRegimeIbsCbsEsperado));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS1ParaCrt2ComRegimeRegular;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(2, True, rasAmbosRegulares,
    trisSnRegimeRegular, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnRegimeRegular), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS2ParaCrt1ComApuracaoNoDas;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasIbsCbsNoDAS,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnPleno), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS3ParaCrt2ComApuracaoCbsNoDas;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(2, True, rasCbsNoDASIbsRegular,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnSublimite), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS8ParaCrt4;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(4, False, rasNaoDefinido,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS7ParaCrt3SemRegistro;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, False, rasNaoDefinido,
    trisNaoInformado, EncodeDate(2026, 6, 1), False, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdRegimeNormal), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS4ParaCrt3PendenteCrt1;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, rasIbsCbsNoDAS,
    trisPendenteCrt1, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdPendenteCrt1), Ord(R.Situacao));
  Assert.AreEqual(Ord(trisPendenteCrt1), Ord(R.TpRegimeIbsCbsEsperado));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS5ParaCrt3PendenteCrt2;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, rasCbsNoDASIbsRegular,
    trisPendenteCrt2, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdPendenteCrt2), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS6ParaCrt3PendenteComRegimeRegular;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, rasAmbosRegulares,
    trisPendenteRegimeRegular, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdPendenteRegimeRegular), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS0ParaCrt1ComRegistroAntesDe2027EmProducao;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasIbsCbsNoDAS,
    trisNaoInformado, EncodeDate(2026, 6, 1), False, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS2ParaCrt1ComRegistroAntesDe2027EmHomologacao;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasIbsCbsNoDAS,
    trisNaoInformado, EncodeDate(2026, 12, 15), True, True, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnPleno), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS7ParaCrt3ComRegistroAntesDe2027EmProducao;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, rasIbsCbsNoDAS,
    trisPendenteCrt1, EncodeDate(2026, 6, 1), False, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdRegimeNormal), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS0ParaCrt3AntesDe2026;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, rasIbsCbsNoDAS,
    trisPendenteCrt1, EncodeDate(2025, 6, 1), False, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS0ParaCrt1Em2025ComRegistro;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasIbsCbsNoDAS,
    trisNaoInformado, EncodeDate(2025, 6, 1), False, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS1ParaTerceiroComRegimeRegularEm2026;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasAmbosRegulares,
    trisSnRegimeRegular, EncodeDate(2026, 6, 1), False, False, False, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnRegimeRegular), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarSemRtcParaCrt4QuandoRegimeNaoAplicavel;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(4, False, rasNaoDefinido,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, False, False, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS0ParaRegimeSimplesNaoAplicavelEm2025;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasAmbosRegulares,
    trisSnRegimeRegular, EncodeDate(2025, 6, 1), False, False, False, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrt1ComTipo2;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasIbsCbsNoDAS,
    trisPendenteCrt1, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('Para CRT 1', V.Validacoes[0].Detalhe) > 0);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrt2ComTipo3;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(2, True, rasCbsNoDASIbsRegular,
    trisPendenteCrt2, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('Para CRT 2', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrt3ComTipoNaoInformado;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, rasIbsCbsNoDAS,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('CRT 3', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrt3ComTipo1;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, rasAmbosRegulares,
    trisSnRegimeRegular, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('CRT 3', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrt1ComApuracao2;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasCbsNoDASIbsRegular,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('CRT 1', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrt2ComApuracao1;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(2, True, rasIbsCbsNoDAS,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('CRT 2', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarTipo1ComApuracao1;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasIbsCbsNoDAS,
    trisSnRegimeRegular, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('incompatível', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarTipo2ComApuracao2;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, rasCbsNoDASIbsRegular,
    trisPendenteCrt1, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('incompatível', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrtInvalido;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(9, False, rasNaoDefinido,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('CRT', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveFormatarTerceiroDoSimplesPeloCabecalho;
var
  Ano: Integer;
  Data: TDate;
begin
  for Ano := 2026 to 2027 do
  begin
    Data := EncodeDate(Ano, 6, 1);
    ConferirTerceiro(1, trisNaoInformado, Data, ssdSnPleno);
    ConferirTerceiro(1, trisSnRegimeRegular, Data, ssdSnRegimeRegular);
    ConferirTerceiro(1, trisPendenteCrt1, Data, ssdSnPleno);
    ConferirTerceiro(2, trisNaoInformado, Data, ssdSnSublimite);
    ConferirTerceiro(2, trisSnRegimeRegular, Data, ssdSnRegimeRegular);
    ConferirTerceiro(2, trisPendenteCrt1, Data, ssdSnSublimite);
  end;
end;

procedure TTestSituacaoSimplesDocumentoService.DeveFormatarTerceiroDoRegimeNormalPeloCabecalho;
var
  Tp: TipoRegimeIbsCbsSimples;
  Antes, Depois: TDate;
begin
  Antes := EncodeDate(2025, 12, 31);
  Depois := EncodeDate(2027, 6, 1);
  for Tp := Low(TipoRegimeIbsCbsSimples) to High(TipoRegimeIbsCbsSimples) do
    ConferirTerceiro(3, Tp, Antes, ssdSemRtc);

  ConferirTerceiro(3, trisNaoInformado, Depois, ssdRegimeNormal);
  ConferirTerceiro(3, trisSnRegimeRegular, Depois, ssdRegimeNormal);
  ConferirTerceiro(3, trisPendenteCrt1, Depois, ssdPendenteCrt1);
  ConferirTerceiro(3, trisPendenteCrt2, Depois, ssdPendenteCrt2);
  ConferirTerceiro(3, trisPendenteRegimeRegular, Depois,
    ssdPendenteRegimeRegular);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveFormatarTerceiroComCrtForaDaTabelaSemValidar;
begin
  ConferirTerceiro(4, trisNaoInformado, EncodeDate(2027, 6, 1), ssdSemRtc);
  ConferirTerceiro(0, trisNaoInformado, EncodeDate(2027, 6, 1), ssdRegimeNormal);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveExigirOsDoisMarcosParaCrt1ECrt2SemLinhaDeRegime;
begin
  ConferirJanelas(1, False, rasNaoDefinido, trisNaoInformado,
    ssdSemRtc, ssdSemRtc, ssdSnPleno);
  ConferirJanelas(2, False, rasNaoDefinido, trisNaoInformado,
    ssdSemRtc, ssdSemRtc, ssdSnSublimite);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveSeguirSoOMarcoDoSimplesParaCrt1ECrt2ComLinhaDeRegime;
begin
  ConferirJanelas(1, True, rasIbsCbsNoDAS, trisNaoInformado,
    ssdSemRtc, ssdSnPleno, ssdSnPleno);
  ConferirJanelas(1, True, rasAmbosRegulares, trisSnRegimeRegular,
    ssdSemRtc, ssdSnRegimeRegular, ssdSnRegimeRegular);
  ConferirJanelas(2, True, rasCbsNoDASIbsRegular, trisNaoInformado,
    ssdSemRtc, ssdSnSublimite, ssdSnSublimite);
  ConferirJanelas(2, True, rasAmbosRegulares, trisSnRegimeRegular,
    ssdSemRtc, ssdSnRegimeRegular, ssdSnRegimeRegular);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveSeguirSoOMarcoDoSimplesParaCrt3ComLinhaDeRegime;
begin
  ConferirJanelas(3, True, rasIbsCbsNoDAS, trisPendenteCrt1,
    ssdRegimeNormal, ssdPendenteCrt1, ssdPendenteCrt1);
  ConferirJanelas(3, True, rasCbsNoDASIbsRegular, trisPendenteCrt2,
    ssdRegimeNormal, ssdPendenteCrt2, ssdPendenteCrt2);
  ConferirJanelas(3, True, rasAmbosRegulares, trisPendenteRegimeRegular,
    ssdRegimeNormal, ssdPendenteRegimeRegular, ssdPendenteRegimeRegular);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveManterRegimeNormalParaCrt3SemLinhaDeRegimeEmQualquerMarco;
begin
  ConferirJanelas(3, False, rasNaoDefinido, trisNaoInformado,
    ssdRegimeNormal, ssdRegimeNormal, ssdRegimeNormal);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveIgnorarALinhaDeRegimeAntesDoMarcoDoSimples;
begin
  // Pares que Determinar recusa com o marco ativo: a trava vem antes das conferências da linha.
  ConferirEmissaoPropria(1, True, rasCbsNoDASIbsRegular, trisNaoInformado,
    EncodeDate(2027, 6, 1), False, ssdSemRtc);
  ConferirEmissaoPropria(2, True, rasIbsCbsNoDAS, trisSnRegimeRegular,
    EncodeDate(2027, 6, 1), False, ssdSemRtc);
  ConferirEmissaoPropria(3, True, rasIbsCbsNoDAS, trisNaoInformado,
    EncodeDate(2027, 6, 1), False, ssdRegimeNormal);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveManterSemRtcParaCrt3ComLinhaAntesDe2026;
begin
  ConferirEmissaoPropria(3, True, rasIbsCbsNoDAS, trisPendenteCrt1,
    EncodeDate(2025, 12, 31), True, ssdSemRtc);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSituacaoSimplesDocumentoService);

end.
