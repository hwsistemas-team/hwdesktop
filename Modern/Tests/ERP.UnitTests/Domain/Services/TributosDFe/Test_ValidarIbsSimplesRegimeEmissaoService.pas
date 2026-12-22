unit Test_ValidarIbsSimplesRegimeEmissaoService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  DoubleNullableUnit,
  RegimeSimplesTypesUnit,
  ValidacaoOutputUnit,
  ValidarIbsSimplesRegimeEmissaoServiceUnit;

type
  [TestFixture]
  TTestValidarIbsSimplesRegimeEmissaoService = class
  private
    FService: IValidarIbsSimplesRegimeEmissaoService;
    function Item(ANItem: Integer; const ADescricao: string;
      const APIbsSN, AVIbsSN: DoubleNullable): IbsSimplesDocumentoItem;
    function Input(ACrt: Integer; ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
      const AItens: IbsSimplesDocumentoItens;
      const AVIbsSN: DoubleNullable): ValidarIbsSimplesRegimeEmissaoInput;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure DeveAceitarRegimeSomenteCbsSemIbsDoSimples;
    [Test]
    procedure DeveAceitarRegimeRegularComIbsDoSimples;
    [Test]
    procedure DeveAceitarSimplesPlenoComIbsDoSimples;
    [Test]
    procedure DeveBloquearItemComVIbsEmCrt2SemTipo;
    [Test]
    procedure DeveBloquearItemComPIbsEmCrt3Tipo3;
    [Test]
    procedure DeveBloquearTotalIbsSemItem;
    [Test]
    procedure DeveAceitarIbsDoSimplesZerado;
  end;

implementation

function TTestValidarIbsSimplesRegimeEmissaoService.Item(ANItem: Integer;
  const ADescricao: string;
  const APIbsSN, AVIbsSN: DoubleNullable): IbsSimplesDocumentoItem;
begin
  Result := IbsSimplesDocumentoItem.Create(ANItem, ADescricao, APIbsSN, AVIbsSN);
end;

function TTestValidarIbsSimplesRegimeEmissaoService.Input(ACrt: Integer;
  ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
  const AItens: IbsSimplesDocumentoItens;
  const AVIbsSN: DoubleNullable): ValidarIbsSimplesRegimeEmissaoInput;
begin
  Result := ValidarIbsSimplesRegimeEmissaoInput.Create(ACrt,
    ATpRegimeIbsCbs, AItens, AVIbsSN);
end;

procedure TTestValidarIbsSimplesRegimeEmissaoService.Setup;
begin
  FService := ValidarIbsSimplesRegimeEmissaoService.Create;
end;

procedure TTestValidarIbsSimplesRegimeEmissaoService.TearDown;
begin
  FService := nil;
end;

procedure TTestValidarIbsSimplesRegimeEmissaoService.DeveAceitarRegimeSomenteCbsSemIbsDoSimples;
var
  Itens: IbsSimplesDocumentoItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, 'Produto A', DoubleNullable.NullInstance,
    DoubleNullable.NullInstance);

  Resultado := FService.Executar(Input(3, trisPendenteCrt2, Itens,
    DoubleNullable.NullInstance));

  Assert.IsTrue(Resultado.IsValid);
end;

procedure TTestValidarIbsSimplesRegimeEmissaoService.DeveAceitarRegimeRegularComIbsDoSimples;
var
  Itens: IbsSimplesDocumentoItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, 'Produto A', DoubleNullable.Create(1),
    DoubleNullable.Create(10));

  Resultado := FService.Executar(Input(3, trisPendenteRegimeRegular, Itens,
    DoubleNullable.Create(10)));

  Assert.IsTrue(Resultado.IsValid);
end;

procedure TTestValidarIbsSimplesRegimeEmissaoService.DeveAceitarSimplesPlenoComIbsDoSimples;
var
  Itens: IbsSimplesDocumentoItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, 'Produto A', DoubleNullable.Create(1),
    DoubleNullable.Create(10));

  Resultado := FService.Executar(Input(1, trisNaoInformado, Itens,
    DoubleNullable.Create(10)));

  Assert.IsTrue(Resultado.IsValid);
end;

procedure TTestValidarIbsSimplesRegimeEmissaoService.DeveBloquearItemComVIbsEmCrt2SemTipo;
var
  Itens: IbsSimplesDocumentoItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(7, 'Produto copiado', DoubleNullable.Create(1),
    DoubleNullable.Create(10));

  Resultado := FService.Executar(Input(2, trisNaoInformado, Itens,
    DoubleNullable.Create(10)));

  Assert.AreEqual(1, Length(Resultado.Validacoes));
  Assert.IsTrue(Pos('7 - Produto copiado', Resultado.Validacoes[0].Detalhe) > 0);
  Assert.IsTrue(Pos('CRT 2', Resultado.Validacoes[0].Detalhe) > 0);
end;

procedure TTestValidarIbsSimplesRegimeEmissaoService.DeveBloquearItemComPIbsEmCrt3Tipo3;
var
  Itens: IbsSimplesDocumentoItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(7, 'Produto copiado', DoubleNullable.Create(1),
    DoubleNullable.NullInstance);

  Resultado := FService.Executar(Input(3, trisPendenteCrt2, Itens,
    DoubleNullable.NullInstance));

  Assert.AreEqual(1, Length(Resultado.Validacoes));
  Assert.IsTrue(Pos('7 - Produto copiado', Resultado.Validacoes[0].Detalhe) > 0);
  Assert.IsTrue(Pos('CRT 3', Resultado.Validacoes[0].Detalhe) > 0);
end;

procedure TTestValidarIbsSimplesRegimeEmissaoService.DeveBloquearTotalIbsSemItem;
var
  Itens: IbsSimplesDocumentoItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 0);

  Resultado := FService.Executar(Input(3, trisPendenteCrt2, Itens,
    DoubleNullable.Create(10)));

  Assert.AreEqual(1, Length(Resultado.Validacoes));
  Assert.IsTrue(Pos('total do documento', Resultado.Validacoes[0].Detalhe) > 0);
end;

procedure TTestValidarIbsSimplesRegimeEmissaoService.DeveAceitarIbsDoSimplesZerado;
var
  Itens: IbsSimplesDocumentoItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, 'Produto A', DoubleNullable.Create(0),
    DoubleNullable.Create(0));

  Resultado := FService.Executar(Input(2, trisNaoInformado, Itens,
    DoubleNullable.Create(0)));

  Assert.IsTrue(Resultado.IsValid);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestValidarIbsSimplesRegimeEmissaoService);

end.
