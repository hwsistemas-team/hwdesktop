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
    procedure DeveRetornarS0ParaCrt1SemRegistroAntesDoMarco;
    [Test]
    procedure DeveRetornarS2ParaCrt1SemRegistroDepoisDoMarco;
    [Test]
    procedure DeveRetornarS3ParaCrt2SemRegistroDepoisDoMarco;
    [Test]
    procedure DeveRetornarS1ParaCrt1ComRegimeRegular;
    [Test]
    procedure DeveRetornarS1ParaCrt2ComRegimeRegular;
    [Test]
    procedure DeveRetornarS2ParaCrt1ComTipoNaoInformado;
    [Test]
    procedure DeveRetornarS3ParaCrt2ComTipoNaoInformado;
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
    procedure DeveRetornarS2ParaCrt1ComRegistroAntesDe2027ComMarcoInativo;
    [Test]
    procedure DeveRetornarS2ParaCrt1ComRegistroAntesDe2027ComMarcoAtivo;
    [Test]
    procedure DeveRetornarS4ParaCrt3ComRegistroAntesDe2027ComMarcoInativo;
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
    procedure DeveValidarCrtInvalido;
    [Test]
    procedure DeveFormatarTerceiroDoSimplesPeloCabecalho;
    [Test]
    procedure DeveRetornarSemRtcParaTerceiroDoSimplesAteOMarcoDaReforma;
    [Test]
    procedure DeveFormatarTerceiroDoRegimeNormalPeloCabecalho;
    [Test]
    procedure DeveFormatarTerceiroComCrtForaDaTabelaSemValidar;
    [Test]
    procedure DeveExigirOsDoisMarcosParaCrt1ECrt2SemLinhaDeRegime;
    [Test]
    procedure DeveDispensarOsMarcosParaCrt1ECrt2ComLinhaDeRegime;
    [Test]
    procedure DeveDispensarOsMarcosParaCrt3ComLinhaDeRegime;
    [Test]
    procedure DeveManterRegimeNormalParaCrt3SemLinhaDeRegimeEmQualquerMarco;
    [Test]
    procedure DeveConferirALinhaDeRegimeComOMarcoInativo;
    [Test]
    procedure DeveManterSemRtcComLinhaAntesDe2026;
    [Test]
    procedure DeveDecidirComLinhaDeRegimeSoPorCrtETpRegimeIbsCbs;
  end;

implementation

uses
  InicioVigenciaRtcUnit,
  FakeInicioVigenciaRtcProviderUnit;

procedure ConferirEmissaoPropria(ACrt: Integer; AExisteLinha: Boolean;
  ATp: TipoRegimeIbsCbsSimples; AData: TDate; AMarcoAtivo: Boolean;
  AEsperada: SituacaoSimplesDocumento);
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
  TpEsperado: TipoRegimeIbsCbsSimples;
  Caso: string;
begin
  TpEsperado := trisNaoInformado;
  if AExisteLinha and not (AEsperada in [ssdSemRtc, ssdRegimeNormal]) then
    TpEsperado := ATp;

  Caso := Format('CRT %d, linha %d, tp %d, %s, marco do Simples %d',
    [ACrt, Ord(AExisteLinha), Ord(ATp), DateToStr(AData), Ord(AMarcoAtivo)]);
  R := SituacaoSimplesDocumentoService.Determinar(ACrt, AExisteLinha, ATp,
    AData, AMarcoAtivo, True, V);
  Assert.IsTrue(V.IsValid, Caso);
  Assert.AreEqual(Ord(AEsperada), Ord(R.Situacao), Caso);
  Assert.AreEqual(Ord(TpEsperado), Ord(R.TpRegimeIbsCbsEsperado), Caso);
end;

// Marco da reforma em 01/03/2027. Com o marco do Simples inativo, a data não muda o resultado.
procedure ConferirJanelas(ACrt: Integer; AExisteLinha: Boolean;
  ATp: TipoRegimeIbsCbsSimples;
  AMarcoInativo, AAntesDaReforma, ADepoisDaReforma: SituacaoSimplesDocumento);
begin
  InicioVigenciaRtc.Registrar(
    TFakeInicioVigenciaRtcProvider.Create(EncodeDate(2027, 3, 1)));
  try
    ConferirEmissaoPropria(ACrt, AExisteLinha, ATp,
      EncodeDate(2026, 11, 30), False, AMarcoInativo);
    ConferirEmissaoPropria(ACrt, AExisteLinha, ATp,
      EncodeDate(2027, 2, 28), False, AMarcoInativo);
    ConferirEmissaoPropria(ACrt, AExisteLinha, ATp,
      EncodeDate(2027, 3, 1), False, AMarcoInativo);

    ConferirEmissaoPropria(ACrt, AExisteLinha, ATp,
      EncodeDate(2026, 12, 1), True, AAntesDaReforma);
    ConferirEmissaoPropria(ACrt, AExisteLinha, ATp,
      EncodeDate(2027, 1, 1), True, AAntesDaReforma);
    ConferirEmissaoPropria(ACrt, AExisteLinha, ATp,
      EncodeDate(2027, 2, 28), True, AAntesDaReforma);

    ConferirEmissaoPropria(ACrt, AExisteLinha, ATp,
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
  R := SituacaoSimplesDocumentoService.Determinar(ACrt, False, ATp,
    AData, False, False, V);
  Assert.IsTrue(V.IsValid, Caso);
  Assert.AreEqual(Ord(AEsperada), Ord(R.Situacao), Caso);
end;

const
  DATA_2026 = 46023; // 2026-01-15
  DATA_2027_02 = 46423; // 2027-02-15


procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS0ParaCrt1SemRegistroAntesDoMarco;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, False, trisNaoInformado,
    EncodeDate(2026, 6, 1), False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS2ParaCrt1SemRegistroDepoisDoMarco;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, False, trisNaoInformado,
    EncodeDate(2027, 2, 15), True, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnPleno), Ord(R.Situacao));
  Assert.AreEqual(Ord(trisNaoInformado), Ord(R.TpRegimeIbsCbsEsperado));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS3ParaCrt2SemRegistroDepoisDoMarco;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(2, False, trisNaoInformado,
    EncodeDate(2027, 2, 15), True, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnSublimite), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS1ParaCrt1ComRegimeRegular;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, trisSnRegimeRegular,
    EncodeDate(2027, 2, 15), True, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnRegimeRegular), Ord(R.Situacao));
  Assert.AreEqual(Ord(trisSnRegimeRegular), Ord(R.TpRegimeIbsCbsEsperado));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS1ParaCrt2ComRegimeRegular;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(2, True, trisSnRegimeRegular,
    EncodeDate(2027, 2, 15), True, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnRegimeRegular), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS2ParaCrt1ComTipoNaoInformado;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, trisNaoInformado,
    EncodeDate(2027, 2, 15), True, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnPleno), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS3ParaCrt2ComTipoNaoInformado;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(2, True, trisNaoInformado,
    EncodeDate(2027, 2, 15), True, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnSublimite), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS8ParaCrt4;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(4, False, trisNaoInformado,
    EncodeDate(2027, 2, 15), True, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS7ParaCrt3SemRegistro;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, False, trisNaoInformado,
    EncodeDate(2026, 6, 1), False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdRegimeNormal), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS4ParaCrt3PendenteCrt1;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, trisPendenteCrt1,
    EncodeDate(2027, 2, 15), True, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdPendenteCrt1), Ord(R.Situacao));
  Assert.AreEqual(Ord(trisPendenteCrt1), Ord(R.TpRegimeIbsCbsEsperado));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS5ParaCrt3PendenteCrt2;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, trisPendenteCrt2,
    EncodeDate(2027, 2, 15), True, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdPendenteCrt2), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS6ParaCrt3PendenteComRegimeRegular;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, trisPendenteRegimeRegular,
    EncodeDate(2027, 2, 15), True, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdPendenteRegimeRegular), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS2ParaCrt1ComRegistroAntesDe2027ComMarcoInativo;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, trisNaoInformado,
    EncodeDate(2026, 6, 1), False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnPleno), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS2ParaCrt1ComRegistroAntesDe2027ComMarcoAtivo;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, trisNaoInformado,
    EncodeDate(2026, 12, 15), True, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnPleno), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS4ParaCrt3ComRegistroAntesDe2027ComMarcoInativo;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, trisPendenteCrt1,
    EncodeDate(2026, 6, 1), False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdPendenteCrt1), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS0ParaCrt3AntesDe2026;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, trisPendenteCrt1,
    EncodeDate(2025, 6, 1), False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS0ParaCrt1Em2025ComRegistro;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, trisNaoInformado,
    EncodeDate(2025, 6, 1), False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS1ParaTerceiroComRegimeRegularEm2026;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, trisSnRegimeRegular,
    EncodeDate(2026, 6, 1), False, False, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnRegimeRegular), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarSemRtcParaCrt4QuandoRegimeNaoAplicavel;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(4, False, trisNaoInformado,
    EncodeDate(2027, 2, 15), True, False, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS0ParaRegimeSimplesNaoAplicavelEm2025;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, trisSnRegimeRegular,
    EncodeDate(2025, 6, 1), False, False, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrt1ComTipo2;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, trisPendenteCrt1,
    EncodeDate(2027, 2, 15), True, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('Para CRT 1', V.Validacoes[0].Detalhe) > 0);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrt2ComTipo3;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(2, True, trisPendenteCrt2,
    EncodeDate(2027, 2, 15), True, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('Para CRT 2', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrt3ComTipoNaoInformado;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, trisNaoInformado,
    EncodeDate(2027, 2, 15), True, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('CRT 3', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrt3ComTipo1;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, trisSnRegimeRegular,
    EncodeDate(2027, 2, 15), True, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('CRT 3', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrtInvalido;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(9, False, trisNaoInformado,
    EncodeDate(2027, 2, 15), True, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('CRT', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveFormatarTerceiroDoSimplesPeloCabecalho;
var
  Data: TDate;
begin
  Data := EncodeDate(2027, 6, 1);
  ConferirTerceiro(1, trisNaoInformado, Data, ssdSnPleno);
  ConferirTerceiro(1, trisSnRegimeRegular, Data, ssdSnRegimeRegular);
  ConferirTerceiro(1, trisPendenteCrt1, Data, ssdSnPleno);
  ConferirTerceiro(2, trisNaoInformado, Data, ssdSnSublimite);
  ConferirTerceiro(2, trisSnRegimeRegular, Data, ssdSnRegimeRegular);
  ConferirTerceiro(2, trisPendenteCrt1, Data, ssdSnSublimite);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarSemRtcParaTerceiroDoSimplesAteOMarcoDaReforma;
var
  Crt: Integer;
  Vespera: TDate;
begin
  InicioVigenciaRtc.Registrar(
    TFakeInicioVigenciaRtcProvider.Create(EncodeDate(2027, 3, 1)));
  try
    Vespera := EncodeDate(2027, 2, 28);
    for Crt := 1 to 2 do
    begin
      ConferirTerceiro(Crt, trisNaoInformado, EncodeDate(2026, 6, 1), ssdSemRtc);
      ConferirTerceiro(Crt, trisNaoInformado, Vespera, ssdSemRtc);
      ConferirTerceiro(Crt, trisSnRegimeRegular, Vespera, ssdSnRegimeRegular);
    end;
    ConferirTerceiro(1, trisNaoInformado, EncodeDate(2027, 3, 1), ssdSnPleno);
    ConferirTerceiro(2, trisNaoInformado, EncodeDate(2027, 3, 1), ssdSnSublimite);
    ConferirTerceiro(3, trisNaoInformado, Vespera, ssdRegimeNormal);
  finally
    InicioVigenciaRtc.Registrar(nil);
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
  ConferirJanelas(1, False, trisNaoInformado,
    ssdSemRtc, ssdSemRtc, ssdSnPleno);
  ConferirJanelas(2, False, trisNaoInformado,
    ssdSemRtc, ssdSemRtc, ssdSnSublimite);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveDispensarOsMarcosParaCrt1ECrt2ComLinhaDeRegime;
begin
  ConferirJanelas(1, True, trisNaoInformado,
    ssdSnPleno, ssdSnPleno, ssdSnPleno);
  ConferirJanelas(1, True, trisSnRegimeRegular,
    ssdSnRegimeRegular, ssdSnRegimeRegular, ssdSnRegimeRegular);
  ConferirJanelas(2, True, trisNaoInformado,
    ssdSnSublimite, ssdSnSublimite, ssdSnSublimite);
  ConferirJanelas(2, True, trisSnRegimeRegular,
    ssdSnRegimeRegular, ssdSnRegimeRegular, ssdSnRegimeRegular);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveDispensarOsMarcosParaCrt3ComLinhaDeRegime;
begin
  ConferirJanelas(3, True, trisPendenteCrt1,
    ssdPendenteCrt1, ssdPendenteCrt1, ssdPendenteCrt1);
  ConferirJanelas(3, True, trisPendenteCrt2,
    ssdPendenteCrt2, ssdPendenteCrt2, ssdPendenteCrt2);
  ConferirJanelas(3, True, trisPendenteRegimeRegular,
    ssdPendenteRegimeRegular, ssdPendenteRegimeRegular, ssdPendenteRegimeRegular);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveManterRegimeNormalParaCrt3SemLinhaDeRegimeEmQualquerMarco;
begin
  ConferirJanelas(3, False, trisNaoInformado,
    ssdRegimeNormal, ssdRegimeNormal, ssdRegimeNormal);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveConferirALinhaDeRegimeComOMarcoInativo;

  procedure VerificarRecusa(ACrt: Integer; ATp: TipoRegimeIbsCbsSimples);
  var
    R: ResultadoSituacaoSimplesDocumento;
    V: ValidacaoOutput;
    Caso: string;
  begin
    Caso := Format('CRT %d, tp %d', [ACrt, Ord(ATp)]);
    R := SituacaoSimplesDocumentoService.Determinar(ACrt, True, ATp,
      EncodeDate(2027, 6, 1), False, True, V);
    Assert.IsFalse(V.IsValid, Caso);
    Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao), Caso);
  end;

begin
  // A linha dispensa o marco: um par recusado com o marco ativo também é recusado sem ele.
  VerificarRecusa(1, trisPendenteCrt1);
  VerificarRecusa(2, trisPendenteCrt2);
  VerificarRecusa(3, trisNaoInformado);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveManterSemRtcComLinhaAntesDe2026;
begin
  ConferirEmissaoPropria(1, True, trisNaoInformado,
    EncodeDate(2025, 12, 31), True, ssdSemRtc);
  ConferirEmissaoPropria(2, True, trisNaoInformado,
    EncodeDate(2025, 12, 31), True, ssdSemRtc);
  ConferirEmissaoPropria(3, True, trisPendenteCrt1,
    EncodeDate(2025, 12, 31), True, ssdSemRtc);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveDecidirComLinhaDeRegimeSoPorCrtETpRegimeIbsCbs;
const
  // ssdSemRtc marca o par que a tabela da NT 2026.005 não prevê: Determinar o recusa.
  SITUACOES: array[1..3, TipoRegimeIbsCbsSimples] of SituacaoSimplesDocumento = (
    // não informado   1                   2                3                4
    (ssdSnPleno,       ssdSnRegimeRegular, ssdSemRtc,       ssdSemRtc,       ssdSemRtc),
    (ssdSnSublimite,   ssdSnRegimeRegular, ssdSemRtc,       ssdSemRtc,       ssdSemRtc),
    (ssdSemRtc,        ssdSemRtc,          ssdPendenteCrt1, ssdPendenteCrt2, ssdPendenteRegimeRegular)
  );
var
  Crt: Integer;
  Tp: TipoRegimeIbsCbsSimples;
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
  Caso: string;
begin
  for Crt := 1 to 3 do
    for Tp := Low(TipoRegimeIbsCbsSimples) to High(TipoRegimeIbsCbsSimples) do
    begin
      Caso := Format('CRT %d, tp %d', [Crt, Ord(Tp)]);
      R := SituacaoSimplesDocumentoService.Determinar(Crt, True, Tp,
        EncodeDate(2027, 6, 1), True, True, V);

      Assert.AreEqual(Ord(SITUACOES[Crt, Tp]), Ord(R.Situacao), Caso);
      Assert.AreEqual(SITUACOES[Crt, Tp] <> ssdSemRtc, V.IsValid, Caso);
      if V.IsValid then
        Assert.AreEqual(Ord(Tp), Ord(R.TpRegimeIbsCbsEsperado), Caso)
      else
        Assert.AreEqual(Ord(trisNaoInformado), Ord(R.TpRegimeIbsCbsEsperado), Caso);
    end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSituacaoSimplesDocumentoService);

end.
