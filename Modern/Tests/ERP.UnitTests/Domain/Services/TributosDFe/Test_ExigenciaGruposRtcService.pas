unit Test_ExigenciaGruposRtcService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  StringNullableUnit,
  DoubleNullableUnit,
  ValidacaoOutputUnit,
  TipoRegraTributoDFeEnumUnit,
  SituacaoSimplesDocumentoTypesUnit,
  TributoDFeIbsCbsEtdUnit,
  TributoDFeTribSNIbsCbsEtdUnit,
  ExigenciaGruposRtcServiceUnit;

type
  [TestFixture]
  TTestExigenciaGruposRtcService = class
  public
    [Test]
    procedure DevePassarCadaSituacaoCompleta;
    [Test]
    procedure DeveExigirGIbsCbsQuandoOCstExige;
    [Test]
    procedure NaoDeveExigirGIbsCbsQuandoOCstNaoExige;
    [Test]
    procedure DevePassarSnPlenoComESemGIbsCbs;
    [Test]
    procedure DeveExigirGTribSNNasSituacoesDoSimples;
    [Test]
    procedure DeveExigirGIbsSNQuandoOIbsEstaNoSimples;
    [Test]
    procedure DeveAceitarGIbsSNZerado;
    [Test]
    procedure DeveAceitarCbsZeradaNoSublimite;
    [Test]
    procedure DeveBloquearCbsPositivaNoSublimite;
    [Test]
    procedure DeveExigirGIbsCbsMonoNoCst620;
    [Test]
    procedure DevePassarCst620ComMonoESemGTribSN;
    [Test]
    procedure DeveBloquearCst620ComTribSN;
    [Test]
    procedure DeveExigirCAtivSN;
    [Test]
    procedure DeveRejeitarCAtivSNForaDaTabela;
    [Test]
    procedure NaoDeveExigirCAtivSNNoRegimeNormal;
    [Test]
    procedure DeveBloquearCstNaoEncontrado;
    [Test]
    procedure DeveInformarUmaMensagemPorFaltaComNumeroEDescricao;
    [Test]
    procedure DeveMontarItemSemIbsSNQuandoOGrupoSoTemCbs;
  end;

implementation

// Item completo para a situacao informada, com CST que exige gIBSCBS.
function ItemCompleto(ASituacao: SituacaoSimplesDocumento): ItemGruposRtc;
begin
  Result := ExigenciaGruposRtcService.ItemDoContexto(nil, True, True, False);
  Result.Cst := '000';
  Result.TemGIbsCbs := ASituacao <> ssdSnPleno;
  if ASituacao in [ssdSnPleno, ssdSnSublimite, ssdPendenteCrt1,
    ssdPendenteCrt2] then
  begin
    Result.TemGTribSN := True;
    Result.TemGIbsSN := ASituacao in [ssdSnPleno, ssdPendenteCrt1];
  end;
  if ASituacao <> ssdRegimeNormal then
    Result.CAtivSN := StringNullable.Create('01');
end;

function ItemMono: ItemGruposRtc;
begin
  Result := ExigenciaGruposRtcService.ItemDoContexto(nil, True, False, True);
  Result.Cst := '620';
  Result.TemGIbsCbsMono := True;
  Result.CAtivSN := StringNullable.Create('01');
end;

procedure ConferirValido(ASituacao: SituacaoSimplesDocumento;
  const AItem: ItemGruposRtc);
var
  V: ValidacaoOutput;
begin
  V := ExigenciaGruposRtcService.Validar(ASituacao, AItem, 1, '');
  Assert.IsTrue(V.IsValid, Format('Situacao %d', [Ord(ASituacao)]));
end;

procedure ConferirFalta(ASituacao: SituacaoSimplesDocumento;
  const AItem: ItemGruposRtc; const ATrecho: string);
var
  V: ValidacaoOutput;
begin
  V := ExigenciaGruposRtcService.Validar(ASituacao, AItem, 1, '');
  Assert.AreEqual(1, Integer(Length(V.Validacoes)), ATrecho);
  Assert.IsTrue(Pos(ATrecho, V.Validacoes[0].Detalhe) > 0,
    V.Validacoes[0].Detalhe);
end;

procedure TTestExigenciaGruposRtcService.DevePassarCadaSituacaoCompleta;
var
  Situacao: SituacaoSimplesDocumento;
begin
  for Situacao := Low(SituacaoSimplesDocumento) to
    High(SituacaoSimplesDocumento) do
    if Situacao <> ssdSemRtc then
      ConferirValido(Situacao, ItemCompleto(Situacao));
end;

procedure TTestExigenciaGruposRtcService.DeveExigirGIbsCbsQuandoOCstExige;
var
  Item: ItemGruposRtc;
begin
  Item := ItemCompleto(ssdRegimeNormal);
  Item.TemGIbsCbs := False;
  ConferirFalta(ssdRegimeNormal, Item, 'gIBSCBS');
end;

procedure TTestExigenciaGruposRtcService.NaoDeveExigirGIbsCbsQuandoOCstNaoExige;
var
  Item: ItemGruposRtc;
begin
  Item := ItemCompleto(ssdRegimeNormal);
  Item.TemGIbsCbs := False;
  Item.CstExigeGIbsCbs := False;
  ConferirValido(ssdRegimeNormal, Item);
end;

procedure TTestExigenciaGruposRtcService.DevePassarSnPlenoComESemGIbsCbs;
var
  Item: ItemGruposRtc;
begin
  Item := ItemCompleto(ssdSnPleno);
  ConferirValido(ssdSnPleno, Item);
  Item.TemGIbsCbs := True;
  ConferirValido(ssdSnPleno, Item);
end;

procedure TTestExigenciaGruposRtcService.DeveExigirGTribSNNasSituacoesDoSimples;
var
  Item: ItemGruposRtc;
  Situacao: SituacaoSimplesDocumento;
begin
  for Situacao := Low(SituacaoSimplesDocumento) to
    High(SituacaoSimplesDocumento) do
    if Situacao in [ssdSnPleno, ssdSnSublimite, ssdPendenteCrt1,
      ssdPendenteCrt2] then
    begin
      Item := ItemCompleto(Situacao);
      Item.TemGTribSN := False;
      Item.TemGIbsSN := False;
      ConferirFalta(Situacao, Item, 'IBS CBS Simples');
    end;
end;

procedure TTestExigenciaGruposRtcService.DeveExigirGIbsSNQuandoOIbsEstaNoSimples;
var
  Item: ItemGruposRtc;
begin
  Item := ItemCompleto(ssdSnPleno);
  Item.TemGIbsSN := False;
  ConferirFalta(ssdSnPleno, Item, 'IBS Simples');

  Item := ItemCompleto(ssdPendenteCrt1);
  Item.TemGIbsSN := False;
  ConferirFalta(ssdPendenteCrt1, Item, 'IBS Simples');
end;

procedure TTestExigenciaGruposRtcService.DeveAceitarGIbsSNZerado;
var
  IbsCbs: TributoDFeIbsCbsEtd;
  Item: ItemGruposRtc;
begin
  IbsCbs := TributoDFeIbsCbsEtd.Create('IBS-1', StringNullable.NullInstance,
    tctAutomatica, '000', '000001', False, DoubleNullable.NullInstance,
    DoubleNullable.NullInstance, nil, nil, nil, nil, nil, nil);
  try
    IbsCbs.CAtivSN := StringNullable.Create('01');
    IbsCbs.TribSN := TributoDFeTribSNIbsCbsEtd.Create('SN-1',
      DoubleNullable.Create(0), DoubleNullable.Create(0), 0, 0);
    Item := ExigenciaGruposRtcService.ItemDoContexto(IbsCbs, True, True, False);
    Assert.IsTrue(Item.TemGIbsSN);
    ConferirValido(ssdSnPleno, Item);
  finally
    IbsCbs.Free;
  end;
end;

procedure TTestExigenciaGruposRtcService.DeveAceitarCbsZeradaNoSublimite;
var
  Item: ItemGruposRtc;
begin
  Item := ItemCompleto(ssdSnSublimite);
  Item.PCbsRegular := 0;
  ConferirValido(ssdSnSublimite, Item);
end;

procedure TTestExigenciaGruposRtcService.DeveBloquearCbsPositivaNoSublimite;
var
  Item: ItemGruposRtc;
begin
  Item := ItemCompleto(ssdSnSublimite);
  Item.PCbsRegular := 0.9;
  ConferirFalta(ssdSnSublimite, Item, 'CBS regular');
end;

procedure TTestExigenciaGruposRtcService.DeveExigirGIbsCbsMonoNoCst620;
var
  Item: ItemGruposRtc;
begin
  Item := ItemMono;
  Item.TemGIbsCbsMono := False;
  ConferirFalta(ssdSnPleno, Item, 'IBS CBS Monofasia');
end;

procedure TTestExigenciaGruposRtcService.DevePassarCst620ComMonoESemGTribSN;
begin
  ConferirValido(ssdSnPleno, ItemMono);
end;

procedure TTestExigenciaGruposRtcService.DeveBloquearCst620ComTribSN;
var
  Item: ItemGruposRtc;
begin
  Item := ItemMono;
  Item.TemGTribSN := True;
  Item.TemGIbsSN := True;
  ConferirFalta(ssdSnPleno, Item,
    'o grupo "IBS CBS Simples" não deve ser informado para o CST 620');
end;

procedure TTestExigenciaGruposRtcService.DeveExigirCAtivSN;
var
  Item: ItemGruposRtc;
begin
  Item := ItemCompleto(ssdSnPleno);
  Item.CAtivSN := StringNullable.NullInstance;
  ConferirFalta(ssdSnPleno, Item, 'cAtivSN');
end;

procedure TTestExigenciaGruposRtcService.DeveRejeitarCAtivSNForaDaTabela;
var
  Item: ItemGruposRtc;
begin
  Item := ItemCompleto(ssdSnPleno);
  Item.CAtivSN := StringNullable.Create('05');
  ConferirFalta(ssdSnPleno, Item, '05 inválida');
end;

procedure TTestExigenciaGruposRtcService.NaoDeveExigirCAtivSNNoRegimeNormal;
var
  Item: ItemGruposRtc;
begin
  Item := ItemCompleto(ssdRegimeNormal);
  Assert.IsTrue(Item.CAtivSN.IsNull);
  ConferirValido(ssdRegimeNormal, Item);
end;

procedure TTestExigenciaGruposRtcService.DeveBloquearCstNaoEncontrado;
var
  Item: ItemGruposRtc;
begin
  Item := ItemCompleto(ssdRegimeNormal);
  Item.CstEncontrado := False;
  ConferirFalta(ssdRegimeNormal, Item, 'CST 000 do IBS/CBS não encontrado');
end;

procedure TTestExigenciaGruposRtcService.DeveInformarUmaMensagemPorFaltaComNumeroEDescricao;
var
  Item: ItemGruposRtc;
  V: ValidacaoOutput;
begin
  Item := ExigenciaGruposRtcService.ItemDoContexto(nil, True, True, False);
  Item.Cst := '000';

  V := ExigenciaGruposRtcService.Validar(ssdSnPleno, Item, 3, 'PARAFUSO');

  Assert.AreEqual(2, Integer(Length(V.Validacoes)));
  Assert.AreEqual('Item 3 - PARAFUSO: falta o grupo "IBS CBS Simples".',
    V.Validacoes[0].Detalhe);
  Assert.AreEqual(
    'Item 3 - PARAFUSO: falta a atividade do Simples Nacional (cAtivSN).',
    V.Validacoes[1].Detalhe);
end;

procedure TTestExigenciaGruposRtcService.DeveMontarItemSemIbsSNQuandoOGrupoSoTemCbs;
var
  IbsCbs: TributoDFeIbsCbsEtd;
  Item: ItemGruposRtc;
begin
  IbsCbs := TributoDFeIbsCbsEtd.Create('IBS-1', StringNullable.NullInstance,
    tctAutomatica, '000', '000001', False, DoubleNullable.NullInstance,
    DoubleNullable.NullInstance, nil, nil, nil, nil, nil, nil);
  try
    IbsCbs.TribSN := TributoDFeTribSNIbsCbsEtd.Create('SN-1',
      DoubleNullable.NullInstance, DoubleNullable.NullInstance, 1, 10);
    Item := ExigenciaGruposRtcService.ItemDoContexto(IbsCbs, True, True, False);
    Assert.AreEqual('000', Item.Cst);
    Assert.IsTrue(Item.TemGTribSN);
    Assert.IsFalse(Item.TemGIbsSN);
    Assert.IsFalse(Item.TemGIbsCbs);
    Assert.IsFalse(Item.TemGIbsCbsMono);
  finally
    IbsCbs.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestExigenciaGruposRtcService);

end.
