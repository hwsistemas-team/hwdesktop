unit Test_NFSeConverterPisCofinsXml;

interface

uses
  SysUtils,
  DUnitX.TestFramework,
  ACBrDFe.Conversao,
  ACBrNFSeX,
  ACBrNFSeXClass,
  ACBrNFSeXConversao,
  ACBrNFSeXNotasFiscais,
  INFSeConverterUnit,
  NFSeConverterUnit,
  NFSeModelUnit,
  NFSeEtdUnit,
  NFSeParticipanteEtdUnit,
  NFSeSubstEtdUnit,
  NFSeTypesUnit,
  DFeTypesUnit,
  DpsEmitirModelUnit,
  TipoComunsUnit,
  StringNullableUnit,
  IntegerNullableUnit,
  CurrencyNullableUnit,
  DateAndTimeNullableUnit,
  TributoDFeContextEtdUnit;

type
  [TestFixture]
  TTestNFSeConverterPisCofinsXml = class
  private
    FAcbr: TACBrNFSeX;
    FNota: TNotaFiscal;
    FConverter: INFSeConverter;
    FDpsEmitir: DpsEmitirModel;
    function CriarTomador: NFSeParticipanteEtd;
    function CriarDps(const AEmissao, ACompetencia: TDateTime; ALayout: LayoutNFSeEnum): NFSeEtd;
    procedure Preparar(const AEmissao, ACompetencia: TDateTime; ALayout: LayoutNFSeEnum);
    procedure ConfigurarProvedorNacional;
    function GerarXml: string;
    function ContarTag(const AXml, ATag: string): Integer;
    function ExtrairBloco(const AXml, ATag: string): string;
    function ExtrairConteudo(const AXml, ATag: string): string;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    // Custo unico de inicializacao do ACBr/DFe; ver Modern/.ai/context/testing-strategy.md.
    [Test]
    [IgnoreMemoryLeaks]
    procedure DeveSepararEfeitosEmDezembro2026;
    [Test]
    procedure DeveGravarCst00Tipo8QuandoSomenteCsllRetidaEmJaneiro2027;
    [Test]
    procedure NaoDeveGravarPiscofinsSemRetencaoFederalEmJaneiro2027;
    [Test]
    procedure NaoDeveGravarPiscofinsQuandoSomenteIrrfEmJaneiro2027;
    [Test]
    procedure DevePreservarIrrfECsslComPiscofinsEmJaneiro2027;
    [Test]
    procedure DeveSomarPisECofinsNoVRetCsllQuandoSomentePisECofinsRetidos;
    [Test]
    procedure DeveGravarChSubstdaECompetenciaDe2026NaSubstituicao;
    [Test]
    procedure NaoDeveGravarPiscofinsNoLayoutDeProvedor;
  end;

implementation

uses
  StrUtils;

const
  ChaveNFSeOriginal = 'NFS355030821122233300018100001000000000000001';

function TTestNFSeConverterPisCofinsXml.CriarTomador: NFSeParticipanteEtd;
begin
  Result := NFSeParticipanteEtd.Create();
  Result.Cpfcnpj := StringNullable.Create('11444777000161');
  Result.Nif := StringNullable.NullInstance();
  Result.Cnaonif := IntegerNullable.NullInstance();
  Result.Im := StringNullable.Create('12345');
  Result.Xnome := 'Tomador Teste';
  Result.Fone := StringNullable.Create('1133334444');
  Result.Email := StringNullable.Create('tomador@teste.com');
  Result.Cmun := IntegerNullable.Create(3550308);
  Result.Cep := StringNullable.Create('01001000');
  Result.Xlgr := StringNullable.Create('Rua Teste');
  Result.Nro := StringNullable.Create('100');
  Result.Xcpl := StringNullable.Create('Sala 1');
  Result.Xbairro := StringNullable.Create('Centro');
end;

function TTestNFSeConverterPisCofinsXml.CriarDps(
  const AEmissao, ACompetencia: TDateTime;
  ALayout: LayoutNFSeEnum
): NFSeEtd;
begin
  Result := NFSeEtd.Create();
  Result.Id := 'nfse-piscofins-xml';
  Result.LayoutNFSe := ALayout;
  Result.FinNFSe := Ord(fnfsRegular);
  Result.CIndOp := StringNullable.NullInstance();
  Result.TpOper := togNaoDefinido;
  Result.TpEnteGov := tgvNenhum;
  Result.IndDest := Ord(idTomadorAdquirenteDestinatarioIguais);
  Result.CCNAE := StringNullable.Create('6201500');
  Result.CLC116 := StringNullable.Create('010101');
  Result.CNBS := StringNullable.Create('123456789');
  Result.CTribNac := StringNullable.Create('010101');
  Result.CTribMun := StringNullable.Create('010');
  Result.XDescServ := StringNullable.Create('Servico prestado');
  Result.CLocPrestacao := IntegerNullable.Create(3550308);
  Result.VServ := CurrencyNullable.Create(100);
  Result.VDescIncond := CurrencyNullable.Create(0);
  Result.TribIssQn := tiOperacaoTributavel;
  Result.TpRetIssQn := trNaoRetido;
  Result.IssPAliq := CurrencyNullable.Create(2);
  Result.IssVBC := CurrencyNullable.Create(100);
  Result.VIss := CurrencyNullable.Create(2);
  Result.VRetIrrf := CurrencyNullable.Create(0);
  Result.VRetCsll := CurrencyNullable.Create(0);
  Result.VRetCP := CurrencyNullable.Create(0);
  Result.VRetPis := CurrencyNullable.Create(0);
  Result.VRetCofins := CurrencyNullable.Create(0);
  Result.PCCst := StringNullable.NullInstance();
  Result.PCVBcPisCofins := CurrencyNullable.Create(0);
  Result.PCPAliqPis := CurrencyNullable.Create(0);
  Result.PCPAliqCofins := CurrencyNullable.Create(0);
  Result.PCVPis := CurrencyNullable.Create(0);
  Result.PCVCofins := CurrencyNullable.Create(0);
  Result.TpRetPisCofins := trpiscofinscsllNaoRetido;
  Result.PTotTribFed := CurrencyNullable.Create(0);
  Result.PTotTribEst := CurrencyNullable.Create(0);
  Result.PTotTribMun := CurrencyNullable.Create(0);
  Result.PTotTribSN := CurrencyNullable.Create(0);
  Result.IndTotTrib := ynNo;
  Result.NDps := IntegerNullable.Create(10);
  Result.Serie := StringNullable.Create('1');
  Result.DhEmi := DateTimeNullable.Create(AEmissao);
  Result.DCompet := DateNullable.Create(ACompetencia);
  Result.VerAplic := StringNullable.Create('1.0');
  Result.TpAmb := tpaHomologacao;
  Result.XInfComp := StringNullable.NullInstance();
  Result.ParticipantePrincipal := CriarTomador;
end;

procedure TTestNFSeConverterPisCofinsXml.ConfigurarProvedorNacional;
begin
  FAcbr.Configuracoes.Geral.LayoutNFSe := TLayoutNFSe.lnfsPadraoNacionalv101;
  FAcbr.Configuracoes.Geral.CodigoMunicipio := 3550308;
end;

procedure TTestNFSeConverterPisCofinsXml.Preparar(
  const AEmissao, ACompetencia: TDateTime;
  ALayout: LayoutNFSeEnum
);
var
  Dps: NFSeEtd;
  Modelo: NFSeModel;
begin
  Dps := CriarDps(AEmissao, ACompetencia, ALayout);
  Modelo := NFSeModel.Create(Dps, TributoDFeContextEtd(nil));
  FDpsEmitir := DpsEmitirModel.Create(
    Modelo,
    edpsPrestador,
    '11222333000181',
    StringNullable.Create('12345'),
    'Prestador Teste',
    3550308,
    osnNaoOptante,
    raNaoDefinido,
    0,
    False,
    False,
    False,
    False
  );
end;

procedure TTestNFSeConverterPisCofinsXml.Setup;
begin
  FAcbr := TACBrNFSeX.Create(nil);
  ConfigurarProvedorNacional;
  FNota := TNotaFiscal.Create(FAcbr);
  FConverter := NFSeConverter.Create();
end;

procedure TTestNFSeConverterPisCofinsXml.TearDown;
begin
  FConverter := nil;

  if FDpsEmitir <> nil then
  begin
    FDpsEmitir.DPS.IbsCbsNacional := nil;
    FreeAndNil(FDpsEmitir);
  end;

  FreeAndNil(FNota);
  FreeAndNil(FAcbr);
end;

function TTestNFSeConverterPisCofinsXml.GerarXml: string;
begin
  FConverter.ConverterParaACBr(FDpsEmitir, FNota);
  Result := FNota.GerarXML();
  Assert.AreEqual('', FNota.Alertas, 'Alertas do gravador ACBr: ' + FNota.Alertas);
  Assert.IsTrue(Result <> '', 'XML do DPS nao gerado');
end;

function TTestNFSeConverterPisCofinsXml.ContarTag(const AXml, ATag: string): Integer;
var
  Posicao: Integer;
  Marcador: string;
begin
  Result := 0;
  Marcador := '<' + ATag + '>';
  Posicao := PosEx(Marcador, AXml, 1);
  while Posicao > 0 do
  begin
    Inc(Result);
    Posicao := PosEx(Marcador, AXml, Posicao + Length(Marcador));
  end;
end;

function TTestNFSeConverterPisCofinsXml.ExtrairBloco(const AXml, ATag: string): string;
var
  Abertura, Fechamento: string;
  Inicio, Fim: Integer;
begin
  Result := '';
  Abertura := '<' + ATag + '>';
  Fechamento := '</' + ATag + '>';
  Inicio := Pos(Abertura, AXml);
  if Inicio = 0 then
    Exit;
  Inicio := Inicio + Length(Abertura);
  Fim := PosEx(Fechamento, AXml, Inicio);
  if Fim = 0 then
    Exit;
  Result := Copy(AXml, Inicio, Fim - Inicio);
end;

function TTestNFSeConverterPisCofinsXml.ExtrairConteudo(const AXml, ATag: string): string;
begin
  Result := ExtrairBloco(AXml, ATag);
end;

procedure TTestNFSeConverterPisCofinsXml.DeveSepararEfeitosEmDezembro2026;
var
  Xml, TribFed, PisCofins: string;
begin
  Preparar(EncodeDate(2026, 12, 10), EncodeDate(2026, 12, 1), lytNacionalSemIbsCbs);
  FDpsEmitir.DPS.NFSe.PCCst := StringNullable.Create('01');
  FDpsEmitir.DPS.NFSe.PCVBcPisCofins := CurrencyNullable.Create(1000);
  FDpsEmitir.DPS.NFSe.PCPAliqPis := CurrencyNullable.Create(0.65);
  FDpsEmitir.DPS.NFSe.PCPAliqCofins := CurrencyNullable.Create(3);
  FDpsEmitir.DPS.NFSe.PCVPis := CurrencyNullable.Create(6.5);
  FDpsEmitir.DPS.NFSe.PCVCofins := CurrencyNullable.Create(30);
  FDpsEmitir.DPS.NFSe.TpRetPisCofins := trpiscofinscsllRetido;
  FDpsEmitir.DPS.NFSe.VRetPis := CurrencyNullable.Create(10);
  FDpsEmitir.DPS.NFSe.VRetCofins := CurrencyNullable.Create(20);
  FDpsEmitir.DPS.NFSe.VRetCsll := CurrencyNullable.Create(30);

  Assert.IsTrue(
    FAcbr.Configuracoes.Geral.Provedor = proPadraoNacional,
    'Provedor Padrao Nacional nao selecionado'
  );

  Xml := GerarXml();
  TribFed := ExtrairBloco(Xml, 'tribFed');
  PisCofins := ExtrairBloco(TribFed, 'piscofins');

  Assert.IsTrue(TribFed <> '', 'tribFed nao gerado');
  Assert.IsTrue(PisCofins <> '', 'piscofins nao gerado');
  Assert.AreEqual('01', ExtrairConteudo(PisCofins, 'CST'));
  Assert.AreEqual('1000.00', ExtrairConteudo(PisCofins, 'vBCPisCofins'));
  Assert.AreEqual('0.65', ExtrairConteudo(PisCofins, 'pAliqPis'));
  Assert.AreEqual('3.00', ExtrairConteudo(PisCofins, 'pAliqCofins'));
  Assert.AreEqual('6.50', ExtrairConteudo(PisCofins, 'vPis'));
  Assert.AreEqual('30.00', ExtrairConteudo(PisCofins, 'vCofins'));
  Assert.AreEqual('3', ExtrairConteudo(PisCofins, 'tpRetPisCofins'));
  Assert.AreEqual('60.00', ExtrairConteudo(TribFed, 'vRetCSLL'));
end;

procedure TTestNFSeConverterPisCofinsXml.DeveGravarCst00Tipo8QuandoSomenteCsllRetidaEmJaneiro2027;
var
  Xml, TribFed, PisCofins: string;
begin
  Preparar(EncodeDate(2027, 1, 10), EncodeDate(2027, 1, 1), lytNacionalSemIbsCbs);
  FDpsEmitir.DPS.NFSe.PCCst := StringNullable.NullInstance();
  FDpsEmitir.DPS.NFSe.TpRetPisCofins := trCsllRetidoPisCofinsNaoRetido;
  FDpsEmitir.DPS.NFSe.VRetCsll := CurrencyNullable.Create(25);

  Xml := GerarXml();
  TribFed := ExtrairBloco(Xml, 'tribFed');
  PisCofins := ExtrairBloco(TribFed, 'piscofins');

  Assert.IsTrue(TribFed <> '', 'tribFed nao gerado');
  Assert.IsTrue(PisCofins <> '', 'piscofins nao gerado');
  Assert.AreEqual('00', ExtrairConteudo(PisCofins, 'CST'));
  Assert.AreEqual('8', ExtrairConteudo(PisCofins, 'tpRetPisCofins'));
  Assert.AreEqual('25.00', ExtrairConteudo(TribFed, 'vRetCSLL'));
  Assert.AreEqual(0, ContarTag(Xml, 'vBCPisCofins'));
  Assert.AreEqual(0, ContarTag(Xml, 'pAliqPis'));
  Assert.AreEqual(0, ContarTag(Xml, 'pAliqCofins'));
  Assert.AreEqual(0, ContarTag(Xml, 'vPis'));
  Assert.AreEqual(0, ContarTag(Xml, 'vCofins'));
  Assert.AreEqual('2027-01-01', ExtrairConteudo(Xml, 'dCompet'));
end;

procedure TTestNFSeConverterPisCofinsXml.NaoDeveGravarPiscofinsSemRetencaoFederalEmJaneiro2027;
var
  Xml: string;
begin
  Preparar(EncodeDate(2027, 1, 10), EncodeDate(2027, 1, 1), lytNacionalSemIbsCbs);

  Xml := GerarXml();

  Assert.AreEqual(0, ContarTag(Xml, 'piscofins'), 'piscofins nao deve ser gerado');
  Assert.AreEqual(0, ContarTag(Xml, 'tribFed'), 'tribFed nao deve ser gerado');
  Assert.AreEqual(0, ContarTag(Xml, 'vRetCSLL'));
  Assert.AreEqual(0, ContarTag(Xml, 'vRetIRRF'));
  Assert.AreEqual(0, ContarTag(Xml, 'vRetCP'));
end;

procedure TTestNFSeConverterPisCofinsXml.NaoDeveGravarPiscofinsQuandoSomenteIrrfEmJaneiro2027;
var
  Xml, TribFed: string;
begin
  Preparar(EncodeDate(2027, 1, 10), EncodeDate(2027, 1, 1), lytNacionalSemIbsCbs);
  FDpsEmitir.DPS.NFSe.VRetIrrf := CurrencyNullable.Create(15);

  Xml := GerarXml();
  TribFed := ExtrairBloco(Xml, 'tribFed');

  Assert.IsTrue(TribFed <> '', 'tribFed nao gerado');
  Assert.AreEqual(0, ContarTag(Xml, 'piscofins'), 'piscofins nao deve ser gerado');
  Assert.AreEqual(0, ContarTag(TribFed, 'vRetCSLL'), 'vRetCSLL nao deve ser gerado');
  Assert.AreEqual('15.00', ExtrairConteudo(TribFed, 'vRetIRRF'));
end;

procedure TTestNFSeConverterPisCofinsXml.DevePreservarIrrfECsslComPiscofinsEmJaneiro2027;
var
  Xml, TribFed, PisCofins: string;
begin
  Preparar(EncodeDate(2027, 1, 10), EncodeDate(2027, 1, 1), lytNacionalSemIbsCbs);
  FDpsEmitir.DPS.NFSe.VRetIrrf := CurrencyNullable.Create(15);
  FDpsEmitir.DPS.NFSe.VRetCsll := CurrencyNullable.Create(25);
  FDpsEmitir.DPS.NFSe.TpRetPisCofins := trCsllRetidoPisCofinsNaoRetido;

  Xml := GerarXml();
  TribFed := ExtrairBloco(Xml, 'tribFed');
  PisCofins := ExtrairBloco(TribFed, 'piscofins');

  Assert.IsTrue(TribFed <> '', 'tribFed nao gerado');
  Assert.IsTrue(PisCofins <> '', 'piscofins nao gerado');
  Assert.AreEqual('15.00', ExtrairConteudo(TribFed, 'vRetIRRF'));
  Assert.AreEqual('25.00', ExtrairConteudo(TribFed, 'vRetCSLL'));
  Assert.AreEqual('00', ExtrairConteudo(PisCofins, 'CST'));
  Assert.AreEqual('8', ExtrairConteudo(PisCofins, 'tpRetPisCofins'));
  Assert.AreEqual(0, ContarTag(PisCofins, 'vBCPisCofins'));
  Assert.AreEqual(0, ContarTag(PisCofins, 'pAliqPis'));
  Assert.AreEqual(0, ContarTag(PisCofins, 'pAliqCofins'));
  Assert.AreEqual(0, ContarTag(PisCofins, 'vPis'));
  Assert.AreEqual(0, ContarTag(PisCofins, 'vCofins'));
end;

procedure TTestNFSeConverterPisCofinsXml.DeveSomarPisECofinsNoVRetCsllQuandoSomentePisECofinsRetidos;
var
  Xml, TribFed, PisCofins: string;
begin
  Preparar(EncodeDate(2026, 12, 10), EncodeDate(2026, 12, 1), lytNacionalSemIbsCbs);
  FDpsEmitir.DPS.NFSe.PCCst := StringNullable.Create('01');
  FDpsEmitir.DPS.NFSe.PCVBcPisCofins := CurrencyNullable.Create(1000);
  FDpsEmitir.DPS.NFSe.PCPAliqPis := CurrencyNullable.Create(0.65);
  FDpsEmitir.DPS.NFSe.PCPAliqCofins := CurrencyNullable.Create(3);
  FDpsEmitir.DPS.NFSe.PCVPis := CurrencyNullable.Create(6.5);
  FDpsEmitir.DPS.NFSe.PCVCofins := CurrencyNullable.Create(30);
  FDpsEmitir.DPS.NFSe.TpRetPisCofins := trpiscofinsRetidocsllNaoRetido;
  FDpsEmitir.DPS.NFSe.VRetPis := CurrencyNullable.Create(10);
  FDpsEmitir.DPS.NFSe.VRetCofins := CurrencyNullable.Create(20);

  Xml := GerarXml();
  TribFed := ExtrairBloco(Xml, 'tribFed');
  PisCofins := ExtrairBloco(TribFed, 'piscofins');

  Assert.IsTrue(TribFed <> '', 'tribFed nao gerado');
  Assert.IsTrue(PisCofins <> '', 'piscofins nao gerado');
  Assert.AreEqual('01', ExtrairConteudo(PisCofins, 'CST'));
  Assert.AreEqual('4', ExtrairConteudo(PisCofins, 'tpRetPisCofins'));
  Assert.AreEqual('30.00', ExtrairConteudo(TribFed, 'vRetCSLL'));
end;

procedure TTestNFSeConverterPisCofinsXml.DeveGravarChSubstdaECompetenciaDe2026NaSubstituicao;
var
  Xml, TribFed, PisCofins, Subst: string;
  Substituida: NFSeSubstEtd;
begin
  Preparar(EncodeDate(2027, 1, 10), EncodeDate(2026, 12, 15), lytNacionalSemIbsCbs);
  FDpsEmitir.DPS.NFSe.PCCst := StringNullable.Create('01');
  FDpsEmitir.DPS.NFSe.PCVBcPisCofins := CurrencyNullable.Create(1000);
  FDpsEmitir.DPS.NFSe.PCPAliqPis := CurrencyNullable.Create(0.65);
  FDpsEmitir.DPS.NFSe.PCPAliqCofins := CurrencyNullable.Create(3);
  FDpsEmitir.DPS.NFSe.PCVPis := CurrencyNullable.Create(6.5);
  FDpsEmitir.DPS.NFSe.PCVCofins := CurrencyNullable.Create(30);
  FDpsEmitir.DPS.NFSe.TpRetPisCofins := trpiscofinscsllRetido;
  FDpsEmitir.DPS.NFSe.VRetPis := CurrencyNullable.Create(10);
  FDpsEmitir.DPS.NFSe.VRetCofins := CurrencyNullable.Create(20);
  FDpsEmitir.DPS.NFSe.VRetCsll := CurrencyNullable.Create(30);

  Substituida := NFSeSubstEtd.Create();
  Substituida.Chave := StringNullable.Create(ChaveNFSeOriginal);
  Substituida.CMotivo := StringNullable.Create('1');
  Substituida.XMotivo := StringNullable.Create('Substituicao de nota fiscal de 2026');
  FDpsEmitir.DPS.NFSe.Substituida := Substituida;

  Xml := GerarXml();
  TribFed := ExtrairBloco(Xml, 'tribFed');
  PisCofins := ExtrairBloco(TribFed, 'piscofins');
  Subst := ExtrairBloco(Xml, 'subst');

  Assert.AreEqual('2026-12-15', ExtrairConteudo(Xml, 'dCompet'));
  Assert.AreEqual('2027-01-10', Copy(ExtrairConteudo(Xml, 'dhEmi'), 1, 10));
  Assert.IsTrue(Subst <> '', 'subst nao gerado');
  Assert.AreEqual(ChaveNFSeOriginal, ExtrairConteudo(Subst, 'chSubstda'));
  Assert.IsTrue(PisCofins <> '', 'piscofins nao gerado');
  Assert.AreEqual('01', ExtrairConteudo(PisCofins, 'CST'));
  Assert.AreEqual('3', ExtrairConteudo(PisCofins, 'tpRetPisCofins'));
  Assert.AreEqual('60.00', ExtrairConteudo(TribFed, 'vRetCSLL'));
end;

procedure TTestNFSeConverterPisCofinsXml.NaoDeveGravarPiscofinsNoLayoutDeProvedor;
var
  Xml: string;
begin
  Preparar(EncodeDate(2026, 12, 10), EncodeDate(2026, 12, 1), lytPrefeitura);
  FDpsEmitir.DPS.NFSe.PCCst := StringNullable.Create('01');
  FDpsEmitir.DPS.NFSe.PCVBcPisCofins := CurrencyNullable.Create(1000);
  FDpsEmitir.DPS.NFSe.PCPAliqPis := CurrencyNullable.Create(0.65);
  FDpsEmitir.DPS.NFSe.PCPAliqCofins := CurrencyNullable.Create(3);
  FDpsEmitir.DPS.NFSe.PCVPis := CurrencyNullable.Create(6.5);
  FDpsEmitir.DPS.NFSe.PCVCofins := CurrencyNullable.Create(30);
  FDpsEmitir.DPS.NFSe.TpRetPisCofins := trpiscofinscsllRetido;
  FDpsEmitir.DPS.NFSe.VRetPis := CurrencyNullable.Create(10);
  FDpsEmitir.DPS.NFSe.VRetCofins := CurrencyNullable.Create(20);
  FDpsEmitir.DPS.NFSe.VRetCsll := CurrencyNullable.Create(30);

  Xml := GerarXml();

  Assert.AreEqual(0, ContarTag(Xml, 'piscofins'), 'piscofins nao deve ser gerado no layout de provedor');
  Assert.AreEqual(0, ContarTag(Xml, 'tribFed'), 'tribFed nao deve ser gerado no layout de provedor');
end;

initialization
  TDUnitX.RegisterTestFixture(TTestNFSeConverterPisCofinsXml);

end.
