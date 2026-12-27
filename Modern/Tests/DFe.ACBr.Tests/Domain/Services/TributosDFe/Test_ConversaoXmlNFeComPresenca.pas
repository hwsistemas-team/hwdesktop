unit Test_ConversaoXmlNFeComPresenca;

// Repete o caminho da importacao: leitor do ACBr, conversao da DLL e presenca lida no texto.

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  ACBrNFe.Classes,
  ACBrNFe.XmlReader,
  TributoDFeContextEtdUnit,
  TributoDFeOrigemEnumUnit,
  TributosDFeFactoryUnit,
  PresencaGruposXmlNFeServiceUnit;

type
  [TestFixture]
  TTestConversaoXmlNFeComPresenca = class
  private
    FNFe: TNFe;
    FContextos: array of TributoDFeContextEtd;
    procedure LerComAcbr(const AXml: string);
    procedure LiberarContextos;
    function Importar(const AXml: string): Boolean;
  public
    [SetupFixture]
    procedure IniciarAcbr;
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveAssociarCadaDetPelaPosicao;
    [Test]
    procedure DeveAceitarPrefixoSoNoGrupo;
    [Test]
    procedure DeveManterOsGruposZeradosQueVieram;
    [Test]
    procedure DeveRemoverOsGruposQueNaoVieram;
    [Test]
    procedure DevePreservarValoresDoAcbrQuandoInconclusivo;
  end;

implementation

const
  NamespaceNFe = 'http://www.portalfiscal.inf.br/nfe';
  GIbsCbsZerado =
    '<gIBSCBS><vBC>0.00</vBC><gIBSUF><pIBSUF>0.0000</pIBSUF><vIBSUF>0.00</vIBSUF></gIBSUF>' +
    '<gIBSMun><pIBSMun>0.0000</pIBSMun><vIBSMun>0.00</vIBSMun></gIBSMun><vIBS>0.00</vIBS>' +
    '<gCBS><pCBS>0.0000</pCBS><vCBS>0.00</vCBS></gCBS></gIBSCBS>';
  GIbsSNZerado = '<gIBSSN><pIBSSN>0.0000</pIBSSN><vIBSSN>0.00</vIBSSN></gIBSSN>';
  GCbsSNZerado = '<gCBSSN><pCBSSN>0.0000</pCBSSN><vCBSSN>0.00</vCBSSN></gCBSSN>';
  GMonoZerado =
    '<gIBSCBSMono><vTotIBSMonoItem>0.00</vTotIBSMonoItem><vTotCBSMonoItem>0.00</vTotCBSMonoItem></gIBSCBSMono>';

function Det(const AProduto, ANItem, ACst, AGrupos: string): string;
begin
  Result := '<det nItem="' + ANItem + '"><prod><cProd>' + AProduto + '</cProd><xProd>ITEM ' + AProduto +
    '</xProd></prod><imposto><IBSCBS><CST>' + ACst + '</CST><cClassTrib>' + ACst + '001</cClassTrib>' +
    AGrupos + '</IBSCBS></imposto></det>';
end;

function Nota(const ADets: string): string;
begin
  Result := '<?xml version="1.0" encoding="UTF-8"?><nfeProc xmlns="' + NamespaceNFe + '" versao="4.00">' +
    '<NFe xmlns="' + NamespaceNFe + '">' +
    '<infNFe Id="NFe00000000000000000000000000000000000000000000" versao="4.00">' +
    ADets + '</infNFe></NFe></nfeProc>';
end;

procedure TTestConversaoXmlNFeComPresenca.IniciarAcbr;
begin
  // A primeira leitura do ACBr aloca dados globais que o detector atribuiria a um teste.
  Setup;
  try
    Importar(Nota(Det('A', '1', '000', GIbsCbsZerado)));
  finally
    TearDown;
  end;
end;

procedure TTestConversaoXmlNFeComPresenca.Setup;
begin
  FNFe := TNFe.Create;
end;

procedure TTestConversaoXmlNFeComPresenca.TearDown;
begin
  LiberarContextos;
  FreeAndNil(FNFe);
end;

procedure TTestConversaoXmlNFeComPresenca.LiberarContextos;
var
  I: Integer;
begin
  for I := 0 to High(FContextos) do
    FContextos[I].Free;
  FContextos := nil;
end;

procedure TTestConversaoXmlNFeComPresenca.LerComAcbr(const AXml: string);
var
  Leitor: TNFeXmlReader;
begin
  Leitor := TNFeXmlReader.Create(FNFe);
  try
    Leitor.Arquivo := AXml;
    Assert.IsTrue(Leitor.LerXml, 'XML nao lido pelo ACBr');
  finally
    Leitor.Free;
  end;
end;

function TTestConversaoXmlNFeComPresenca.Importar(const AXml: string): Boolean;
var
  I: Integer;
  Presencas: PresencaGruposDetArray;
begin
  LiberarContextos;
  FNFe.Det.Clear;
  LerComAcbr(AXml);

  Result := PresencaGruposXmlNFeService.PresencaPorDet(AXml,
    FNFe.Det.Count, Presencas);

  SetLength(FContextos, FNFe.Det.Count);
  for I := 0 to High(FContextos) do
  begin
    FContextos[I] := TributosDFeFactory.GetTributoDFe(tdfoNotaFiscal,
      FNFe.Det.Items[I].Imposto);
    Assert.IsNotNull(FContextos[I]);
    Assert.IsNotNull(FContextos[I].IbsCbs);
    if Result then
      PresencaGruposXmlNFeService.AplicarPresenca(FContextos[I].IbsCbs, Presencas[I]);
  end;
end;

procedure TTestConversaoXmlNFeComPresenca.DeveAssociarCadaDetPelaPosicao;
begin
  Assert.IsTrue(Importar(Nota(
    Det('SEGUNDO', '2', '000', GIbsCbsZerado + '<gTribSN>' + GCbsSNZerado + '</gTribSN>') +
    Det('PRIMEIRO', '1', '000', '<gTribSN>' + GIbsSNZerado + GCbsSNZerado + '</gTribSN>'))));

  Assert.AreEqual('SEGUNDO', FNFe.Det.Items[0].Prod.cProd);
  Assert.IsNotNull(FContextos[0].IbsCbs.GIbsCbs);
  Assert.IsTrue(FContextos[0].IbsCbs.TribSN.PIbsSN.IsNull);

  Assert.IsNull(FContextos[1].IbsCbs.GIbsCbs);
  Assert.IsFalse(FContextos[1].IbsCbs.TribSN.PIbsSN.IsNull);
end;

procedure TTestConversaoXmlNFeComPresenca.DeveAceitarPrefixoSoNoGrupo;
begin
  Assert.IsTrue(Importar(Nota(
    Det('A', '1', '000', '<n:gTribSN xmlns:n="' + NamespaceNFe + '">' +
      '<n:gIBSSN><n:pIBSSN>0.0000</n:pIBSSN><n:vIBSSN>0.00</n:vIBSSN></n:gIBSSN>' +
      '<n:gCBSSN><n:pCBSSN>0.0000</n:pCBSSN><n:vCBSSN>0.00</n:vCBSSN></n:gCBSSN></n:gTribSN>') +
    Det('B', '2', '000', '<n:gTribSN xmlns:n="' + NamespaceNFe + '">' +
      '<n:gCBSSN><n:pCBSSN>1.5000</n:pCBSSN><n:vCBSSN>2.50</n:vCBSSN></n:gCBSSN></n:gTribSN>'))));

  Assert.IsNotNull(FContextos[0].IbsCbs.TribSN);
  Assert.IsFalse(FContextos[0].IbsCbs.TribSN.PIbsSN.IsNull);

  Assert.IsNotNull(FContextos[1].IbsCbs.TribSN);
  Assert.IsTrue(FContextos[1].IbsCbs.TribSN.PIbsSN.IsNull);
  Assert.AreEqual(Double(1.5), FContextos[1].IbsCbs.TribSN.PCbsSN, 0.00001);
  Assert.AreEqual(Double(2.5), FContextos[1].IbsCbs.TribSN.VCbsSN, 0.00001);
end;

procedure TTestConversaoXmlNFeComPresenca.DeveManterOsGruposZeradosQueVieram;
begin
  Assert.IsTrue(Importar(Nota(
    Det('A', '1', '000', GIbsCbsZerado + '<gTribSN>' + GIbsSNZerado + GCbsSNZerado + '</gTribSN>') +
    Det('B', '2', '620', GMonoZerado))));

  Assert.IsNotNull(FContextos[0].IbsCbs.GIbsCbs);
  Assert.IsNotNull(FContextos[0].IbsCbs.TribSN);
  Assert.IsFalse(FContextos[0].IbsCbs.TribSN.PIbsSN.IsNull);
  Assert.IsFalse(FContextos[0].IbsCbs.TribSN.VIbsSN.IsNull);
  Assert.IsNotNull(FContextos[1].IbsCbs.Monofasia);
  Assert.IsNull(FContextos[1].IbsCbs.GIbsCbs);
end;

procedure TTestConversaoXmlNFeComPresenca.DeveRemoverOsGruposQueNaoVieram;
begin
  Assert.IsTrue(Importar(Nota(
    Det('A', '1', '000', '') +
    Det('B', '2', '620', '') +
    Det('C', '3', '000', '<gTribSN>' + GCbsSNZerado + '</gTribSN>'))));

  // O ACBr entrega gIBSCBS e gIBSCBSMono pelo CST, mesmo sem o grupo no XML.
  Assert.IsNull(FContextos[0].IbsCbs.GIbsCbs);
  Assert.IsNull(FContextos[0].IbsCbs.TribSN);
  Assert.IsNull(FContextos[1].IbsCbs.Monofasia);
  Assert.IsNull(FContextos[2].IbsCbs.GIbsCbs);
  Assert.IsTrue(FContextos[2].IbsCbs.TribSN.PIbsSN.IsNull);
  Assert.IsTrue(FContextos[2].IbsCbs.TribSN.VIbsSN.IsNull);
end;

procedure TTestConversaoXmlNFeComPresenca.DevePreservarValoresDoAcbrQuandoInconclusivo;
begin
  Assert.IsFalse(Importar(Nota(
    Det('A', '1', '000', '') +
    Det('B', '2', '620', '<gTribSN>' + GCbsSNZerado + '</gTribSN>') +
    Det('<![CDATA[C]]>', '3', '000', '<gTribSN>' + GCbsSNZerado + '</gTribSN>'))));

  Assert.IsNotNull(FContextos[0].IbsCbs.GIbsCbs);
  Assert.IsNotNull(FContextos[1].IbsCbs.Monofasia);
  Assert.IsNull(FContextos[1].IbsCbs.TribSN);
  Assert.IsNull(FContextos[2].IbsCbs.TribSN);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestConversaoXmlNFeComPresenca);

end.
