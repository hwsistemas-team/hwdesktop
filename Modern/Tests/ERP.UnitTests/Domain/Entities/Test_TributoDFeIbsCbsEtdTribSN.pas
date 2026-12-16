unit Test_TributoDFeIbsCbsEtdTribSN;

interface

uses
  DUnitX.TestFramework,
  DoubleNullableUnit,
  StringNullableUnit,
  TributoDFeTribSNIbsCbsEtdUnit,
  TributoDFeIbsCbsEtdUnit,
  TipoRegraTributoDFeEnumUnit;

type
  [TestFixture]
  TTestTributoDFeIbsCbsEtdTribSN = class
  private
    function CriarTributo: TributoDFeIbsCbsEtd;
    function CriarTribSN: TributoDFeTribSNIbsCbsEtd;
  public
    [Test]
    procedure DeveCopiarTribSNECAtivSNNoClone;

    [Test]
    procedure DeveCompararTribSNECAtivSNNoIsEqualTo;

    [Test]
    procedure DeveConsiderarDiferencaNoTribSN;

    [Test]
    procedure DeveConsiderarDiferencaNoCAtivSN;

    [Test]
    procedure DevePreservarNuloDistintoDeZeroNoTribSN;
  end;

implementation

function TTestTributoDFeIbsCbsEtdTribSN.CriarTribSN: TributoDFeTribSNIbsCbsEtd;
begin
  Result := TributoDFeTribSNIbsCbsEtd.Create(
    '00000000-0000-0000-0000-000000000001',
    DoubleNullable.Create(1.5),
    DoubleNullable.Create(15),
    2.5,
    25
  );
end;

function TTestTributoDFeIbsCbsEtdTribSN.CriarTributo: TributoDFeIbsCbsEtd;
begin
  Result := TributoDFeIbsCbsEtd.Create(
    '00000000-0000-0000-0000-000000000001',
    StringNullable.NullInstance(),
    tctAutomatica,
    '000',
    '000001',
    False,
    DoubleNullable.NullInstance(),
    DoubleNullable.NullInstance(),
    nil,
    nil,
    nil,
    nil,
    nil,
    nil
  );
  Result.CAtivSN := StringNullable.Create('01');
  Result.TribSN := CriarTribSN;
end;

procedure TTestTributoDFeIbsCbsEtdTribSN.DeveCopiarTribSNECAtivSNNoClone;
var
  Original: TributoDFeIbsCbsEtd;
  Copia: TributoDFeIbsCbsEtd;
begin
  Original := CriarTributo;
  try
    Copia := Original.Clone;
    try
      Assert.IsTrue(Original.IsEqualTo(Copia));
      Assert.IsFalse(Original.TribSN = Copia.TribSN);
      Assert.IsTrue(Copia.TribSN.IsEqualTo(Original.TribSN));
      Assert.AreEqual('01', Copia.CAtivSN.Value);
      Assert.AreEqual(1.5, Copia.TribSN.PIbsSN.Value, 0.0001);
      Assert.AreEqual(15.0, Copia.TribSN.VIbsSN.Value, 0.0001);
      Assert.AreEqual(2.5, Copia.TribSN.PCbsSN, 0.0001);
      Assert.AreEqual(25.0, Copia.TribSN.VCbsSN, 0.0001);
    finally
      Copia.Free;
    end;
  finally
    Original.Free;
  end;
end;

procedure TTestTributoDFeIbsCbsEtdTribSN.DeveCompararTribSNECAtivSNNoIsEqualTo;
var
  Original: TributoDFeIbsCbsEtd;
  Copia: TributoDFeIbsCbsEtd;
begin
  Original := CriarTributo;
  try
    Copia := Original.Clone;
    try
      Assert.IsTrue(Original.IsEqualTo(Copia));
    finally
      Copia.Free;
    end;
  finally
    Original.Free;
  end;
end;

procedure TTestTributoDFeIbsCbsEtdTribSN.DeveConsiderarDiferencaNoTribSN;
var
  Original: TributoDFeIbsCbsEtd;
  Copia: TributoDFeIbsCbsEtd;
begin
  Original := CriarTributo;
  try
    Copia := Original.Clone;
    try
      Copia.TribSN.PCbsSN := 3;
      Assert.IsFalse(Original.IsEqualTo(Copia));
    finally
      Copia.Free;
    end;
  finally
    Original.Free;
  end;
end;

procedure TTestTributoDFeIbsCbsEtdTribSN.DeveConsiderarDiferencaNoCAtivSN;
var
  Original: TributoDFeIbsCbsEtd;
  Copia: TributoDFeIbsCbsEtd;
begin
  Original := CriarTributo;
  try
    Copia := Original.Clone;
    try
      Copia.CAtivSN := StringNullable.Create('02');
      Assert.IsFalse(Original.IsEqualTo(Copia));
    finally
      Copia.Free;
    end;
  finally
    Original.Free;
  end;
end;

procedure TTestTributoDFeIbsCbsEtdTribSN.DevePreservarNuloDistintoDeZeroNoTribSN;
var
  ComNulo: TributoDFeTribSNIbsCbsEtd;
  ComZero: TributoDFeTribSNIbsCbsEtd;
  Copia: TributoDFeTribSNIbsCbsEtd;
begin
  ComNulo := TributoDFeTribSNIbsCbsEtd.Create(
    '00000000-0000-0000-0000-000000000002',
    DoubleNullable.NullInstance(),
    DoubleNullable.NullInstance(),
    0,
    0
  );
  try
    ComZero := TributoDFeTribSNIbsCbsEtd.Create(
      '00000000-0000-0000-0000-000000000002',
      DoubleNullable.Create(0),
      DoubleNullable.Create(0),
      0,
      0
    );
    try
      Assert.IsTrue(ComNulo.PIbsSN.IsNull);
      Assert.IsTrue(ComNulo.VIbsSN.IsNull);
      Assert.IsFalse(ComZero.PIbsSN.IsNull);
      Assert.IsFalse(ComZero.VIbsSN.IsNull);
      Assert.AreEqual(0.0, ComZero.PIbsSN.Value, 0.0001);
      Assert.AreEqual(0.0, ComZero.VIbsSN.Value, 0.0001);
      Assert.IsFalse(ComNulo.IsEqualTo(ComZero));

      Copia := ComNulo.Clone;
      try
        Assert.IsTrue(Copia.PIbsSN.IsNull);
        Assert.IsTrue(Copia.VIbsSN.IsNull);
        Assert.AreEqual(0.0, Copia.PCbsSN, 0.0001);
        Assert.AreEqual(0.0, Copia.VCbsSN, 0.0001);
      finally
        Copia.Free;
      end;
    finally
      ComZero.Free;
    end;
  finally
    ComNulo.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestTributoDFeIbsCbsEtdTribSN);

end.
