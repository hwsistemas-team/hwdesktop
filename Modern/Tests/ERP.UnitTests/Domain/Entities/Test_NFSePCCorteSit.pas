unit Test_NFSePCCorteSit;

interface

uses
  DUnitX.TestFramework,
  DecisaoCortePisCofinsTypesUnit,
  NFSeEtdUnit,
  NFSeMetadataUnit,
  EntityMetadataUnit;

type
  [TestFixture]
  TTestNFSePCCorteSit = class
  public
    [Test]
    procedure DeveIniciarComPCCorteSitNenhuma;

    [Test]
    procedure DeveClonarPCCorteSit;

    [Test]
    procedure DeveCompararPCCorteSitEmIsEqualTo;

    [Test]
    procedure DeveMapearPCCorteSitNoMetadata;
  end;

implementation

procedure TTestNFSePCCorteSit.DeveIniciarComPCCorteSitNenhuma;
var
  NFSe: NFSeEtd;
begin
  NFSe := NFSeEtd.Create();
  try
    Assert.IsTrue(NFSe.PCCorteSit = sccNenhuma);
  finally
    NFSe.Free();
  end;
end;

procedure TTestNFSePCCorteSit.DeveClonarPCCorteSit;
var
  Original: NFSeEtd;
  Clonada: NFSeEtd;
  Situacoes: array[0..3] of TSituacaoConferenciaCorte;
  Situacao: TSituacaoConferenciaCorte;
begin
  Situacoes[0] := sccNenhuma;
  Situacoes[1] := sccPendente;
  Situacoes[2] := sccNormal2027;
  Situacoes[3] := sccAnterior;

  for Situacao in Situacoes do
  begin
    Original := NFSeEtd.Create();
    try
      Original.PCCorteSit := Situacao;

      Clonada := NFSeEtd(Original.Clone());
      try
        Assert.IsTrue(Clonada.PCCorteSit = Situacao);
      finally
        Clonada.Free();
      end;
    finally
      Original.Free();
    end;
  end;
end;

procedure TTestNFSePCCorteSit.DeveCompararPCCorteSitEmIsEqualTo;
var
  Primeira: NFSeEtd;
  Segunda: NFSeEtd;
begin
  Primeira := NFSeEtd.Create();
  Segunda := NFSeEtd.Create();
  try
    Primeira.PCCorteSit := sccPendente;
    Segunda.PCCorteSit := sccPendente;
    Assert.IsTrue(Primeira.IsEqualTo(Segunda));

    Segunda.PCCorteSit := sccNormal2027;
    Assert.IsFalse(Primeira.IsEqualTo(Segunda));

    Segunda.PCCorteSit := sccNenhuma;
    Assert.IsFalse(Primeira.IsEqualTo(Segunda));

    Primeira.PCCorteSit := sccNenhuma;
    Assert.IsTrue(Primeira.IsEqualTo(Segunda));
  finally
    Segunda.Free();
    Primeira.Free();
  end;
end;

procedure TTestNFSePCCorteSit.DeveMapearPCCorteSitNoMetadata;
var
  Metadata: EntityMetadata;
begin
  Metadata := NFSeMetadata.GetMetadata;
  Assert.AreEqual('PC_CORTE_SIT', Metadata.Attribute['PCCorteSit'].FieldName);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestNFSePCCorteSit);

end.
