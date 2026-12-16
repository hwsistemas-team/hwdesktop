unit Test_ValidarIcmsItensEmissaoNFCeService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  ValidacaoOutputUnit,
  ValidarIcmsItensEmissaoNFCeServiceUnit;

type
  [TestFixture]
  TTestValidarIcmsItensEmissaoNFCeService = class
  private
    FService: IValidarIcmsItensEmissaoNFCeService;
    function Item(ANItem: Integer; const ADescricao, ATipoItem, ACst,
      ACsosn: string): IcmsDocumentoNFCeItem;
    function Input(ACrt: Integer;
      const AItens: IcmsDocumentoNFCeItens): ValidarIcmsItensEmissaoNFCeInput;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure DeveAceitarCrt1ComCsosn;
    [Test]
    procedure DeveAceitarCrt2ComCst;
    [Test]
    procedure DeveIgnorarServicoSemCst;
    [Test]
    procedure DeveBloquearProdutoSemCst;
    [Test]
    procedure DeveBloquearProdutoComCsosn;
    [Test]
    procedure DeveBloquearProdutoSemCstComCsosn;
    [Test]
    procedure DeveAceitarCrt4;
  end;

implementation

function TTestValidarIcmsItensEmissaoNFCeService.Item(ANItem: Integer;
  const ADescricao, ATipoItem, ACst, ACsosn: string): IcmsDocumentoNFCeItem;
begin
  Result := IcmsDocumentoNFCeItem.Create(ANItem, ADescricao, ATipoItem, ACst,
    ACsosn);
end;

function TTestValidarIcmsItensEmissaoNFCeService.Input(ACrt: Integer;
  const AItens: IcmsDocumentoNFCeItens): ValidarIcmsItensEmissaoNFCeInput;
begin
  Result := ValidarIcmsItensEmissaoNFCeInput.Create(ACrt, AItens);
end;

procedure TTestValidarIcmsItensEmissaoNFCeService.Setup;
begin
  FService := ValidarIcmsItensEmissaoNFCeService.Create;
end;

procedure TTestValidarIcmsItensEmissaoNFCeService.TearDown;
begin
  FService := nil;
end;

procedure TTestValidarIcmsItensEmissaoNFCeService.DeveAceitarCrt1ComCsosn;
var
  Itens: IcmsDocumentoNFCeItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, 'Produto A', 'P', '', '102');

  Resultado := FService.Executar(Input(1, Itens));

  Assert.IsTrue(Resultado.IsValid);
end;

procedure TTestValidarIcmsItensEmissaoNFCeService.DeveAceitarCrt2ComCst;
var
  Itens: IcmsDocumentoNFCeItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, 'Produto A', 'P', '00', '');

  Resultado := FService.Executar(Input(2, Itens));

  Assert.IsTrue(Resultado.IsValid);
end;

procedure TTestValidarIcmsItensEmissaoNFCeService.DeveIgnorarServicoSemCst;
var
  Itens: IcmsDocumentoNFCeItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, 'Servico A', 'S', '', '102');

  Resultado := FService.Executar(Input(2, Itens));

  Assert.IsTrue(Resultado.IsValid);
end;

procedure TTestValidarIcmsItensEmissaoNFCeService.DeveBloquearProdutoSemCst;
var
  Itens: IcmsDocumentoNFCeItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(3, 'Produto A', 'P', '', '');

  Resultado := FService.Executar(Input(2, Itens));

  Assert.AreEqual(1, Length(Resultado.Validacoes));
  Assert.IsTrue(Pos('Item 3 - Produto A', Resultado.Validacoes[0].Detalhe) > 0);
  Assert.IsTrue(Pos('CST do ICMS', Resultado.Validacoes[0].Detalhe) > 0);
end;

procedure TTestValidarIcmsItensEmissaoNFCeService.DeveBloquearProdutoComCsosn;
var
  Itens: IcmsDocumentoNFCeItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(3, 'Produto A', 'P', '00', '102');

  Resultado := FService.Executar(Input(2, Itens));

  Assert.AreEqual(1, Length(Resultado.Validacoes));
  Assert.IsTrue(Pos('Item 3 - Produto A', Resultado.Validacoes[0].Detalhe) > 0);
  Assert.IsTrue(Pos('CSOSN 102', Resultado.Validacoes[0].Detalhe) > 0);
end;

procedure TTestValidarIcmsItensEmissaoNFCeService.DeveBloquearProdutoSemCstComCsosn;
var
  Itens: IcmsDocumentoNFCeItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(3, 'Produto A', 'P', '', '102');

  Resultado := FService.Executar(Input(3, Itens));

  Assert.AreEqual(1, Length(Resultado.Validacoes));
  Assert.IsTrue(Pos('CST do ICMS', Resultado.Validacoes[0].Detalhe) > 0);
  Assert.IsTrue(Pos('CSOSN 102', Resultado.Validacoes[0].Detalhe) > 0);
end;

procedure TTestValidarIcmsItensEmissaoNFCeService.DeveAceitarCrt4;
var
  Itens: IcmsDocumentoNFCeItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, 'Produto A', 'P', '', '102');

  Resultado := FService.Executar(Input(4, Itens));

  Assert.IsTrue(Resultado.IsValid);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestValidarIcmsItensEmissaoNFCeService);

end.
