unit Test_TributacaoSimplesMapper;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  FmtBcd,
  BcdNullableUnit,
  BcdServiceUnit,
  BooleanNullableUnit,
  CurrencyNullableUnit,
  DoubleNullableUnit,
  DecimalCalculoNullableUnit,
  AliquotasSimplesTypesUnit,
  AliquotasEfetivasSimplesEtdUnit,
  AliquotasEfetivasInputUnit,
  LinhaAliquotasSimplesModelUnit,
  TributosSimplesDomainUnit,
  TributoDFeTribSNIbsCbsEtdUnit,
  TributoDFeGrupoIbsCbsEtdUnit,
  TributacaoSimplesMapperUnit;

type
  [TestFixture]
  TTestTributacaoSimplesMapper = class
  private
    function LinhaComAnexoI(const APCbs, APIbs: BcdNullable): LinhaAliquotasSimplesModel;
    function LinhaComAnexoIii(const APCbs, APIbs, ASemCbs,
      ASemIbs: BcdNullable): LinhaAliquotasSimplesModel;
    function Tributo(const APIBSSN, AVIBS, AVIBSPend, APCBS, AVCBS, AVCBSPend: Double): TributosSimplesDomain;
  public
    [Test]
    procedure DevePreservarNuloNaConversaoDeAliquota;
    [Test]
    procedure DevePreservarZeroNaConversaoDeAliquota;
    [Test]
    procedure DevePreservarCasasDecimaisNaConversao;
    [Test]
    procedure DeveZerarIbsAusenteQuandoSolicitado;
    [Test]
    procedure DeveInformarImpedimentoSublimiteSemZerarIbsAusente;
    [Test]
    procedure DeveSomarIbsDevidoEPendente;
    [Test]
    procedure DeveSomarCbsDevidoEPendente;
    [Test]
    procedure DeveDeixarIbsNuloQuandoNaoInformado;
    [Test]
    procedure DeveUsarZeroParaCbsSemAliquota;
    [Test]
    procedure DeveZerarCamposDerivadosDaCbs;
    [Test]
    procedure DeveMapearParSemRedistribuicaoDeIss;
  end;

implementation

function Bcd(const AValor: Double): BcdNullable;
begin
  Result := BcdNullable.Create(DoubleToBcd(AValor));
end;

function TTestTributacaoSimplesMapper.LinhaComAnexoI(
  const APCbs, APIbs: BcdNullable): LinhaAliquotasSimplesModel;
var
  Aliquotas: AliquotasEfetivasSimplesEtd;
begin
  Aliquotas := AliquotasEfetivasSimplesEtd.Create('A1', 1, '202702',
    BooleanNullable.NullInstance,
    ParAliquotasSimples.Create(APCbs, APIbs),
    ParAliquotasSimples.Vazio,
    ParAliquotasSimples.Vazio,
    ParAliquotasSimples.Vazio,
    ParAliquotasSimples.Vazio,
    ParAliquotasSimples.Vazio,
    ParAliquotasSimples.Vazio,
    ParAliquotasSimples.Vazio,
    0, 0);
  try
    Result := LinhaAliquotasSimplesModel.CriarEncontrada(Aliquotas);
  finally
    Aliquotas.Free;
  end;
end;

function TTestTributacaoSimplesMapper.LinhaComAnexoIii(const APCbs, APIbs,
  ASemCbs, ASemIbs: BcdNullable): LinhaAliquotasSimplesModel;
var
  Aliquotas: AliquotasEfetivasSimplesEtd;
begin
  Aliquotas := AliquotasEfetivasSimplesEtd.Create('A3', 1, '202702',
    BooleanNullable.NullInstance,
    ParAliquotasSimples.Vazio,
    ParAliquotasSimples.Vazio,
    ParAliquotasSimples.Create(APCbs, APIbs),
    ParAliquotasSimples.Create(ASemCbs, ASemIbs),
    ParAliquotasSimples.Vazio,
    ParAliquotasSimples.Vazio,
    ParAliquotasSimples.Vazio,
    ParAliquotasSimples.Vazio,
    0, 0);
  try
    Result := LinhaAliquotasSimplesModel.CriarEncontrada(Aliquotas);
  finally
    Aliquotas.Free;
  end;
end;

function TTestTributacaoSimplesMapper.Tributo(const APIBSSN, AVIBS,
  AVIBSPend, APCBS, AVCBS, AVCBSPend: Double): TributosSimplesDomain;
begin
  Result := TributosSimplesDomain.Create(
    CurrencyNullable.NullInstance, 1, '',
    CurrencyNullable.NullInstance,
    CurrencyNullable.Create(APIBSSN),
    CurrencyNullable.Create(AVIBS),
    CurrencyNullable.Create(AVIBSPend),
    CurrencyNullable.Create(APCBS),
    CurrencyNullable.Create(AVCBS),
    CurrencyNullable.Create(AVCBSPend),
    ImpostoSeletivoSimplesDomain.NullInstance,
    CurrencyNullable.NullInstance);
end;

procedure TTestTributacaoSimplesMapper.DevePreservarNuloNaConversaoDeAliquota;
var
  Linha: LinhaAliquotasSimplesModel;
  Aliquotas: AliquotasEfetivasInput;
begin
  Linha := LinhaComAnexoI(BcdNullable.NullInstance, BcdNullable.NullInstance);
  try
    Aliquotas := TributacaoSimplesMapper.ParaAliquotasEfetivasInput(Linha, False, False);
    Assert.IsFalse(Aliquotas.AnexoI.PCBSSN.HasValue);
    Assert.IsFalse(Aliquotas.AnexoI.PIBSSN.HasValue);
  finally
    Linha.Free;
  end;
end;

procedure TTestTributacaoSimplesMapper.DevePreservarZeroNaConversaoDeAliquota;
var
  Linha: LinhaAliquotasSimplesModel;
  Aliquotas: AliquotasEfetivasInput;
begin
  Linha := LinhaComAnexoI(Bcd(0), Bcd(0));
  try
    Aliquotas := TributacaoSimplesMapper.ParaAliquotasEfetivasInput(Linha, False, False);
    Assert.IsTrue(Aliquotas.AnexoI.PCBSSN.HasValue);
    Assert.IsTrue(Aliquotas.AnexoI.PCBSSN.Value.EhZero);
  finally
    Linha.Free;
  end;
end;

procedure TTestTributacaoSimplesMapper.DevePreservarCasasDecimaisNaConversao;
var
  Linha: LinhaAliquotasSimplesModel;
  Aliquotas: AliquotasEfetivasInput;
begin
  Linha := LinhaComAnexoI(Bcd(12.34567), Bcd(0.01234));
  try
    Aliquotas := TributacaoSimplesMapper.ParaAliquotasEfetivasInput(Linha, False, False);
    Assert.AreEqual('12.34567', Aliquotas.AnexoI.PCBSSN.Value.ParaTexto(5));
    Assert.AreEqual('0.01234', Aliquotas.AnexoI.PIBSSN.Value.ParaTexto(5));
  finally
    Linha.Free;
  end;
end;

// Fixa a emulação da linha 6 (ver TpRegimeMotorSimples): o IBS ausente vira zero. Sai
// junto com a emulação.
procedure TTestTributacaoSimplesMapper.DeveZerarIbsAusenteQuandoSolicitado;
var
  Linha: LinhaAliquotasSimplesModel;
  Aliquotas: AliquotasEfetivasInput;
begin
  Linha := LinhaComAnexoI(Bcd(1), BcdNullable.NullInstance);
  try
    Aliquotas := TributacaoSimplesMapper.ParaAliquotasEfetivasInput(Linha, False, True);
    Assert.IsTrue(Aliquotas.AnexoI.PIBSSN.HasValue);
    Assert.IsTrue(Aliquotas.AnexoI.PIBSSN.Value.EhZero);
    Assert.IsFalse(Aliquotas.ImpedimentoSublimite.IsNull);
    Assert.IsFalse(Aliquotas.ImpedimentoSublimite.Value);
  finally
    Linha.Free;
  end;
end;

procedure TTestTributacaoSimplesMapper.DeveInformarImpedimentoSublimiteSemZerarIbsAusente;
var
  Linha: LinhaAliquotasSimplesModel;
  Aliquotas: AliquotasEfetivasInput;
begin
  Linha := LinhaComAnexoI(Bcd(1), BcdNullable.NullInstance);
  try
    Aliquotas := TributacaoSimplesMapper.ParaAliquotasEfetivasInput(Linha, True, False);
    Assert.IsFalse(Aliquotas.ImpedimentoSublimite.IsNull);
    Assert.IsTrue(Aliquotas.ImpedimentoSublimite.Value);
    Assert.IsFalse(Aliquotas.AnexoI.PIBSSN.HasValue);
  finally
    Linha.Free;
  end;
end;

procedure TTestTributacaoSimplesMapper.DeveSomarIbsDevidoEPendente;
var
  Trib: TributosSimplesDomain;
  TribSN: TributoDFeTribSNIbsCbsEtd;
begin
  Trib := Tributo(1, 10, 2, 2, 3, 4);
  TribSN := TributacaoSimplesMapper.ParaTribSN(Trib, True);
  try
    Assert.AreEqual(Double(1.0), TribSN.PIbsSN.Value);
    Assert.AreEqual(Double(12.0), TribSN.VIbsSN.Value);
  finally
    TribSN.Free;
  end;
end;

procedure TTestTributacaoSimplesMapper.DeveSomarCbsDevidoEPendente;
var
  Trib: TributosSimplesDomain;
  TribSN: TributoDFeTribSNIbsCbsEtd;
begin
  Trib := Tributo(1, 10, 2, 2, 3, 4);
  TribSN := TributacaoSimplesMapper.ParaTribSN(Trib, True);
  try
    Assert.AreEqual(Double(2.0), TribSN.PCbsSN);
    Assert.AreEqual(Double(7.0), TribSN.VCbsSN);
  finally
    TribSN.Free;
  end;
end;

procedure TTestTributacaoSimplesMapper.DeveDeixarIbsNuloQuandoNaoInformado;
var
  Trib: TributosSimplesDomain;
  TribSN: TributoDFeTribSNIbsCbsEtd;
begin
  Trib := Tributo(1, 10, 2, 2, 3, 4);
  TribSN := TributacaoSimplesMapper.ParaTribSN(Trib, False);
  try
    Assert.IsTrue(TribSN.PIbsSN.IsNull);
    Assert.IsTrue(TribSN.VIbsSN.IsNull);
  finally
    TribSN.Free;
  end;
end;

procedure TTestTributacaoSimplesMapper.DeveUsarZeroParaCbsSemAliquota;
var
  Trib: TributosSimplesDomain;
  TribSN: TributoDFeTribSNIbsCbsEtd;
begin
  Trib := TributosSimplesDomain.Create(
    CurrencyNullable.NullInstance, 0, '',
    CurrencyNullable.NullInstance,
    CurrencyNullable.NullInstance,
    CurrencyNullable.NullInstance,
    CurrencyNullable.NullInstance,
    CurrencyNullable.NullInstance,
    CurrencyNullable.NullInstance,
    CurrencyNullable.NullInstance,
    ImpostoSeletivoSimplesDomain.NullInstance,
    CurrencyNullable.NullInstance);

  TribSN := TributacaoSimplesMapper.ParaTribSN(Trib, True);
  try
    Assert.AreEqual(Double(0.0), TribSN.PCbsSN);
    Assert.AreEqual(Double(0.0), TribSN.VCbsSN);
  finally
    TribSN.Free;
  end;
end;

procedure TTestTributacaoSimplesMapper.DeveZerarCamposDerivadosDaCbs;
var
  Grupo: TributoDFeGrupoIbsCbsEtd;
begin
  Grupo := TributoDFeGrupoIbsCbsEtd.Create;
  try
    Grupo.PCbs := 10;
    Grupo.VCbs := 20;
    Grupo.CbsPdif := DoubleNullable.Create(1);
    Grupo.CbsVdif := DoubleNullable.Create(2);
    Grupo.CbsVDevTrib := DoubleNullable.Create(3);
    Grupo.CbsPredAliq := DoubleNullable.Create(4);
    Grupo.CbsAliqEfet := DoubleNullable.Create(5);

    TributacaoSimplesMapper.ZerarCbsRegular(Grupo);

    Assert.AreEqual(Double(0.0), Grupo.PCbs);
    Assert.AreEqual(Double(0.0), Grupo.VCbs);
    Assert.AreEqual(Double(0.0), Grupo.CbsPdif.Value);
    Assert.AreEqual(Double(0.0), Grupo.CbsVdif.Value);
    Assert.AreEqual(Double(0.0), Grupo.CbsVDevTrib.Value);
    Assert.AreEqual(Double(0.0), Grupo.CbsPredAliq.Value);
    Assert.AreEqual(Double(0.0), Grupo.CbsAliqEfet.Value);
  finally
    Grupo.Free;
  end;
end;

procedure TTestTributacaoSimplesMapper.DeveMapearParSemRedistribuicaoDeIss;
var
  Linha: LinhaAliquotasSimplesModel;
  Aliquotas: AliquotasEfetivasInput;
begin
  Linha := LinhaComAnexoIii(Bcd(1), Bcd(2), Bcd(3), Bcd(4));
  try
    Aliquotas := TributacaoSimplesMapper.ParaAliquotasEfetivasInput(Linha, False, False);
    Assert.IsFalse(Aliquotas.AnexoIII.SemRedistribuicaoISS.IsNull);
    Assert.AreEqual(Double(3.0), Aliquotas.AnexoIII.SemRedistribuicaoISS.PCBSSN.Value.ParaDouble);
    Assert.AreEqual(Double(4.0), Aliquotas.AnexoIII.SemRedistribuicaoISS.PIBSSN.Value.ParaDouble);
  finally
    Linha.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestTributacaoSimplesMapper);

end.
