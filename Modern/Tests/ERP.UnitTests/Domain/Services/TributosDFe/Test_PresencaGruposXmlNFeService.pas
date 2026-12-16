unit Test_PresencaGruposXmlNFeService;

interface

uses
  DUnitX.TestFramework,
  DoubleNullableUnit,
  TributoDFeIbsCbsEtdUnit,
  TributoDFeTribSNIbsCbsEtdUnit,
  TributoDFeGrupoIbsCbsEtdUnit,
  TributoDFeMonofasiaIbsCbsEtdUnit,
  PresencaGruposXmlNFeServiceUnit;

type
  [TestFixture]
  TTestPresencaGruposXmlNFeService = class
  public
    [Test]
    procedure DeveLerGruposZeradosComAspasDuplas;
    [Test]
    procedure DeveAceitarAspasSimplesEQuebrasDeLinha;
    [Test]
    procedure DeveDistinguirSoGCbsSNESemGTribSN;
    [Test]
    procedure DeveDistinguirGIbsCbsDeGIbsCbsMono;
    [Test]
    procedure DeveSeguirAOrdemDoTextoENaoONItem;
    [Test]
    procedure DeveContarGrupoEDetVazios;
    [Test]
    procedure DeveAceitarPrefixoSoNoGrupo;
    [Test]
    procedure DeveIgnorarComentarioDocTypeEAssinatura;
    [Test]
    procedure DeveSerInconclusivoComPrefixoInvalido;
    [Test]
    procedure DeveSerInconclusivoComGrupoForaDoNamespaceDaNFe;
    [Test]
    procedure DeveSerInconclusivoComCData;
    [Test]
    procedure DeveSerInconclusivoComXmlMalFormado;
    [Test]
    procedure DeveSerInconclusivoComDetAninhado;
    [Test]
    procedure DeveSerInconclusivoSemUmaUnicaInfNFe;
    [Test]
    procedure DeveSerInconclusivoComContagemDiferente;
    [Test]
    procedure DeveProcurarATagExata;
    [Test]
    procedure DeveCriarGTribSNZeradoQueNaoFoiLido;
    [Test]
    procedure DeveAjustarGIbsSNPelaPresenca;
    [Test]
    procedure DeveRemoverGruposQueNaoVieram;
    [Test]
    procedure DeveManterValoresDosGruposPresentes;
    [Test]
    procedure NaoDeveFalharSemContextoDeIbsCbs;
  end;

implementation

const
  NamespaceNFe = 'http://www.portalfiscal.inf.br/nfe';
  GTribSNZerado =
    '<gTribSN><gIBSSN><pIBSSN>0.0000</pIBSSN><vIBSSN>0.00</vIBSSN></gIBSSN>' +
    '<gCBSSN><pCBSSN>0.0000</pCBSSN><vCBSSN>0.00</vCBSSN></gCBSSN></gTribSN>';

function Det(const AGrupos: string; const ANItem: string = '1'): string;
begin
  Result := '<det nItem="' + ANItem + '"><imposto><IBSCBS>' + AGrupos + '</IBSCBS></imposto></det>';
end;

function Nota(const ADets: string): string;
begin
  Result := '<?xml version="1.0" encoding="UTF-8"?><nfeProc xmlns="' + NamespaceNFe + '" versao="4.00">' +
    '<NFe><infNFe Id="NFe1" versao="4.00">' + ADets + '</infNFe></NFe></nfeProc>';
end;

function LerUmDet(const AXml: string): PresencaGruposDet;
var
  Presencas: PresencaGruposDetArray;
begin
  Assert.IsTrue(PresencaGruposXmlNFeService.PresencaPorDet(AXml, 1, Presencas), AXml);
  Result := Presencas[0];
end;

procedure ConferirPresenca(const APresenca: PresencaGruposDet;
  ATribSN, AIbsSN, ACbsSN, AIbsCbs, AMono: Boolean);
begin
  Assert.AreEqual(ATribSN, APresenca.TemGTribSN, 'gTribSN');
  Assert.AreEqual(AIbsSN, APresenca.TemGIbsSN, 'gIBSSN');
  Assert.AreEqual(ACbsSN, APresenca.TemGCbsSN, 'gCBSSN');
  Assert.AreEqual(AIbsCbs, APresenca.TemGIbsCbs, 'gIBSCBS');
  Assert.AreEqual(AMono, APresenca.TemGIbsCbsMono, 'gIBSCBSMono');
end;

procedure ConferirInconclusivo(const AXml: string; AQuantidade: Integer = 1);
var
  Presencas: PresencaGruposDetArray;
begin
  Assert.IsFalse(PresencaGruposXmlNFeService.PresencaPorDet(AXml, AQuantidade, Presencas), AXml);
  Assert.AreEqual(0, Integer(Length(Presencas)));
end;

function Presenca(ATribSN, AIbsSN, ACbsSN, AIbsCbs, AMono: Boolean): PresencaGruposDet;
begin
  Result.TemGTribSN := ATribSN;
  Result.TemGIbsSN := AIbsSN;
  Result.TemGCbsSN := ACbsSN;
  Result.TemGIbsCbs := AIbsCbs;
  Result.TemGIbsCbsMono := AMono;
end;

procedure TTestPresencaGruposXmlNFeService.DeveLerGruposZeradosComAspasDuplas;
begin
  ConferirPresenca(LerUmDet(Nota(Det(GTribSNZerado))), True, True, True, False, False);
end;

procedure TTestPresencaGruposXmlNFeService.DeveAceitarAspasSimplesEQuebrasDeLinha;
var
  Xml: string;
begin
  Xml := '<?xml version=''1.0''?>' + #13#10 +
    '<NFe' + #13#10 + '  xmlns = ''' + NamespaceNFe + '''>' + #13#10 +
    '<infNFe' + #10 + 'versao=''4.00''' + #13#10 + '   Id = ''NFe>1''>' + #13#10 +
    '  <det' + #9 + 'nItem=''1'' >' + #13#10 + '<gIBSCBS' + #13#10 + '></gIBSCBS >' + #13#10 +
    '  </det>' + #13#10 + '</infNFe></NFe>';
  ConferirPresenca(LerUmDet(Xml), False, False, False, True, False);
end;

procedure TTestPresencaGruposXmlNFeService.DeveDistinguirSoGCbsSNESemGTribSN;
var
  Presencas: PresencaGruposDetArray;
begin
  Assert.IsTrue(PresencaGruposXmlNFeService.PresencaPorDet(Nota(
    Det('<gTribSN><gCBSSN><pCBSSN>0.0000</pCBSSN></gCBSSN></gTribSN>') +
    Det('<gIBSCBS/>', '2')), 2, Presencas));
  ConferirPresenca(Presencas[0], True, False, True, False, False);
  ConferirPresenca(Presencas[1], False, False, False, True, False);
end;

procedure TTestPresencaGruposXmlNFeService.DeveDistinguirGIbsCbsDeGIbsCbsMono;
begin
  ConferirPresenca(LerUmDet(Nota(Det('<gIBSCBSMono></gIBSCBSMono>'))), False, False, False, False, True);
  ConferirPresenca(LerUmDet(Nota(Det('<gIBSCBS></gIBSCBS>'))), False, False, False, True, False);
  ConferirPresenca(LerUmDet(Nota(Det('<CST>000</CST>'))), False, False, False, False, False);
end;

procedure TTestPresencaGruposXmlNFeService.DeveSeguirAOrdemDoTextoENaoONItem;
var
  Presencas: PresencaGruposDetArray;
begin
  Assert.IsTrue(PresencaGruposXmlNFeService.PresencaPorDet(
    Nota(Det('<gIBSCBS/>', '2') + Det(GTribSNZerado, '1')), 2, Presencas));
  ConferirPresenca(Presencas[0], False, False, False, True, False);
  ConferirPresenca(Presencas[1], True, True, True, False, False);
end;

procedure TTestPresencaGruposXmlNFeService.DeveContarGrupoEDetVazios;
var
  Presencas: PresencaGruposDetArray;
begin
  Assert.IsTrue(PresencaGruposXmlNFeService.PresencaPorDet(
    Nota('<det nItem="1"/>' + Det('<gTribSN><gIBSSN/><gCBSSN /></gTribSN>', '2') + '<total><gIBSCBS/></total>'),
    2, Presencas));
  ConferirPresenca(Presencas[0], False, False, False, False, False);
  ConferirPresenca(Presencas[1], True, True, True, False, False);
end;

procedure TTestPresencaGruposXmlNFeService.DeveAceitarPrefixoSoNoGrupo;
begin
  ConferirPresenca(LerUmDet(Nota(Det(
    '<n:gTribSN xmlns:n="' + NamespaceNFe + '"><n:gIBSSN/><n:gCBSSN/></n:gTribSN>'))),
    True, True, True, False, False);
  ConferirPresenca(LerUmDet(
    '<x:NFe xmlns:x="' + NamespaceNFe + '"><x:infNFe><x:det><x:gIBSCBS/></x:det></x:infNFe></x:NFe>'),
    False, False, False, True, False);
end;

procedure TTestPresencaGruposXmlNFeService.DeveIgnorarComentarioDocTypeEAssinatura;
var
  Xml: string;
begin
  Xml := '<!DOCTYPE NFe [<!ELEMENT det ANY>]>' +
    '<NFe xmlns="' + NamespaceNFe + '"><infNFe>' +
    '<!-- <gIBSSN> <det> -->' + Det('<!-- </det> <gCBSSN/> --><gIBSCBS/>') + '<?pi <gTribSN> ?>' +
    '</infNFe><Signature xmlns="http://www.w3.org/2000/09/xmldsig#"><SignedInfo/></Signature></NFe>';
  ConferirPresenca(LerUmDet(Xml), False, False, False, True, False);
end;

procedure TTestPresencaGruposXmlNFeService.DeveSerInconclusivoComPrefixoInvalido;
begin
  ConferirInconclusivo(Nota(Det('<n:gIBSSN/>')));
  ConferirInconclusivo(Nota(Det('<n:gIBSSN xmlns:n="urn:outro"/>')));
  ConferirInconclusivo(Nota(Det(
    '<a xmlns:n="' + NamespaceNFe + '"><b xmlns:n="urn:outro"/></a>')));
  // A declaracao nao vale fora do elemento que a fez.
  ConferirInconclusivo(Nota(Det('<a xmlns:n="' + NamespaceNFe + '"/><n:gIBSSN/>')));
end;

procedure TTestPresencaGruposXmlNFeService.DeveSerInconclusivoComGrupoForaDoNamespaceDaNFe;
begin
  ConferirInconclusivo(Nota(Det('<gIBSSN xmlns="urn:outro"/>')));
end;

procedure TTestPresencaGruposXmlNFeService.DeveSerInconclusivoComCData;
begin
  ConferirInconclusivo(Nota(Det('<infAdProd><![CDATA[<gIBSSN>]]></infAdProd>')));
end;

procedure TTestPresencaGruposXmlNFeService.DeveSerInconclusivoComXmlMalFormado;
begin
  ConferirInconclusivo('<NFe><infNFe><det></infNFe></NFe>');
  ConferirInconclusivo('<NFe><infNFe><det></det></infNFe>');
  ConferirInconclusivo('<NFe><infNFe><det></det></infNFe></NFe></NFe>');
  ConferirInconclusivo('<NFe><infNFe><det></det></infNFe></NFe><!-- aberto');
  ConferirInconclusivo('<NFe><infNFe><det></det></infNFe></NFe><a b="1>');
  ConferirInconclusivo('<NFe><infNFe><det></det></infNFe></NFe><a b></a>');
  ConferirInconclusivo('<NFe><infNFe><det></det></infNFe></NFe><');
  ConferirInconclusivo('', 0);
end;

procedure TTestPresencaGruposXmlNFeService.DeveSerInconclusivoComDetAninhado;
begin
  ConferirInconclusivo(Nota('<det><det></det></det>'));
  ConferirInconclusivo(Nota('<det><a><det/></a></det>'));
end;

procedure TTestPresencaGruposXmlNFeService.DeveSerInconclusivoSemUmaUnicaInfNFe;
begin
  ConferirInconclusivo('<lote><infNFe>' + Det('') + '</infNFe><infNFe/></lote>');
  ConferirInconclusivo('<NFe>' + Det('') + '</NFe>');
end;

procedure TTestPresencaGruposXmlNFeService.DeveSerInconclusivoComContagemDiferente;
begin
  ConferirInconclusivo(Nota(Det('')), 2);
  ConferirInconclusivo(Nota(Det('') + Det('', '2')), 1);
  // det fora de infNFe nao e item da nota.
  ConferirInconclusivo(Nota('<x>' + Det('') + '</x>'), 1);
end;

procedure TTestPresencaGruposXmlNFeService.DeveProcurarATagExata;
begin
  Assert.IsTrue(PresencaGruposXmlNFeService.TemTagExata('<a><gIBSCBS></gIBSCBS></a>', '<gIBSCBS>'));
  Assert.IsFalse(PresencaGruposXmlNFeService.TemTagExata('<a><gIBSCBSMono></gIBSCBSMono></a>', '<gIBSCBS>'));
  Assert.IsFalse(PresencaGruposXmlNFeService.TemTagExata('<a><gibscbs></gibscbs></a>', '<gIBSCBS>'));
end;

procedure TTestPresencaGruposXmlNFeService.DeveCriarGTribSNZeradoQueNaoFoiLido;
var
  IbsCbs: TributoDFeIbsCbsEtd;
begin
  IbsCbs := TributoDFeIbsCbsEtd.Create;
  try
    PresencaGruposXmlNFeService.AplicarPresenca(IbsCbs, Presenca(True, True, True, False, False));
    Assert.IsNotNull(IbsCbs.TribSN);
    Assert.IsFalse(IbsCbs.TribSN.PIbsSN.IsNull);
    Assert.IsFalse(IbsCbs.TribSN.VIbsSN.IsNull);
    Assert.AreEqual(Double(0), IbsCbs.TribSN.PIbsSN.Value);
    Assert.AreEqual(Double(0), IbsCbs.TribSN.PCbsSN);
    Assert.AreEqual(Double(0), IbsCbs.TribSN.VCbsSN);

    IbsCbs.TribSN := nil;
    PresencaGruposXmlNFeService.AplicarPresenca(IbsCbs, Presenca(True, False, True, False, False));
    Assert.IsNotNull(IbsCbs.TribSN);
    Assert.IsTrue(IbsCbs.TribSN.PIbsSN.IsNull);
    Assert.IsTrue(IbsCbs.TribSN.VIbsSN.IsNull);
  finally
    IbsCbs.Free;
  end;
end;

procedure TTestPresencaGruposXmlNFeService.DeveAjustarGIbsSNPelaPresenca;
var
  IbsCbs: TributoDFeIbsCbsEtd;
begin
  IbsCbs := TributoDFeIbsCbsEtd.Create;
  try
    IbsCbs.TribSN := TributoDFeTribSNIbsCbsEtd.Create('',
      DoubleNullable.NullInstance, DoubleNullable.NullInstance, 1, 2);
    PresencaGruposXmlNFeService.AplicarPresenca(IbsCbs, Presenca(True, True, True, False, False));
    Assert.IsFalse(IbsCbs.TribSN.PIbsSN.IsNull);
    Assert.IsFalse(IbsCbs.TribSN.VIbsSN.IsNull);

    PresencaGruposXmlNFeService.AplicarPresenca(IbsCbs, Presenca(True, False, True, False, False));
    Assert.IsTrue(IbsCbs.TribSN.PIbsSN.IsNull);
    Assert.IsTrue(IbsCbs.TribSN.VIbsSN.IsNull);
    Assert.AreEqual(Double(1), IbsCbs.TribSN.PCbsSN);
  finally
    IbsCbs.Free;
  end;
end;

procedure TTestPresencaGruposXmlNFeService.DeveRemoverGruposQueNaoVieram;
var
  IbsCbs: TributoDFeIbsCbsEtd;
begin
  IbsCbs := TributoDFeIbsCbsEtd.Create;
  try
    IbsCbs.TribSN := TributoDFeTribSNIbsCbsEtd.Create;
    IbsCbs.GIbsCbs := TributoDFeGrupoIbsCbsEtd.Create;
    IbsCbs.Monofasia := TributoDFeMonofasiaIbsCbsEtd.Create;

    PresencaGruposXmlNFeService.AplicarPresenca(IbsCbs, Presenca(False, False, False, False, False));

    Assert.IsNull(IbsCbs.TribSN);
    Assert.IsNull(IbsCbs.GIbsCbs);
    Assert.IsNull(IbsCbs.Monofasia);
  finally
    IbsCbs.Free;
  end;
end;

procedure TTestPresencaGruposXmlNFeService.DeveManterValoresDosGruposPresentes;
var
  IbsCbs: TributoDFeIbsCbsEtd;
  TribSN: TributoDFeTribSNIbsCbsEtd;
  GIbsCbs: TributoDFeGrupoIbsCbsEtd;
  Monofasia: TributoDFeMonofasiaIbsCbsEtd;
begin
  IbsCbs := TributoDFeIbsCbsEtd.Create;
  try
    TribSN := TributoDFeTribSNIbsCbsEtd.Create('',
      DoubleNullable.Create(1), DoubleNullable.Create(2), 3, 4);
    GIbsCbs := TributoDFeGrupoIbsCbsEtd.Create;
    Monofasia := TributoDFeMonofasiaIbsCbsEtd.Create;
    IbsCbs.TribSN := TribSN;
    IbsCbs.GIbsCbs := GIbsCbs;
    IbsCbs.Monofasia := Monofasia;

    PresencaGruposXmlNFeService.AplicarPresenca(IbsCbs, Presenca(True, True, True, True, True));

    Assert.IsTrue(IbsCbs.TribSN = TribSN);
    Assert.IsTrue(IbsCbs.GIbsCbs = GIbsCbs);
    Assert.IsTrue(IbsCbs.Monofasia = Monofasia);
    Assert.AreEqual(Double(1), IbsCbs.TribSN.PIbsSN.Value);
    Assert.AreEqual(Double(2), IbsCbs.TribSN.VIbsSN.Value);
    Assert.AreEqual(Double(3), IbsCbs.TribSN.PCbsSN);
    Assert.AreEqual(Double(4), IbsCbs.TribSN.VCbsSN);
  finally
    IbsCbs.Free;
  end;
end;

procedure TTestPresencaGruposXmlNFeService.NaoDeveFalharSemContextoDeIbsCbs;
begin
  Assert.WillNotRaiseAny(
    procedure
    begin
      PresencaGruposXmlNFeService.AplicarPresenca(nil, Presenca(True, True, True, True, True));
    end);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestPresencaGruposXmlNFeService);

end.
