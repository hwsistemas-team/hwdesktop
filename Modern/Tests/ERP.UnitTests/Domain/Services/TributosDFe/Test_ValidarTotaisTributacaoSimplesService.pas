unit Test_ValidarTotaisTributacaoSimplesService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  DoubleNullableUnit,
  ValidacaoOutputUnit,
  ValidarTotaisTributacaoSimplesServiceUnit;

type
  [TestFixture]
  TTestValidarTotaisTributacaoSimplesService = class
  private
    FService: IValidarTotaisTributacaoSimplesService;
    function Item(const APIbsSN, AVIbsSN: DoubleNullable;
      APCbsSN, AVCbsSN: Double): TotaisTributacaoSimplesItem;
    function Input(const AItens: TotaisTributacaoSimplesItens;
      const AVIbsSN, AVCbsSN: DoubleNullable): TotaisTributacaoSimplesInput;
    function Presenca(const AItens: TotaisTributacaoSimplesItens;
      const AVIbsSN, AVCbsSN: DoubleNullable): ValidacaoOutput;
    procedure VerificarSomente(const AResultado: ValidacaoOutput;
      const ACodigo: string);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure DeveAceitarSemItensESemTotais;
    [Test]
    procedure DeveAceitarItemComTotaisIguais;
    [Test]
    procedure DeveAcusar1275QuandoItemSemTotal;
    [Test]
    procedure DeveAcusar1276QuandoTotalSemItem;
    [Test]
    procedure DeveAcusar1277QuandoIbsDiverge;
    [Test]
    procedure DeveAcusar1284QuandoCbsDiverge;
    [Test]
    procedure DeveIgnorarGrupoComValoresZerados;
    [Test]
    procedure DeveAceitarS3ComIbsTotalZero;
    [Test]
    procedure DeveSomarItensDiferentes;
    [Test]
    procedure DeveAcusar1277QuandoTotalIbsNuloComCbsEmitida;
    [Test]
    procedure DeveAcusar1284QuandoTotalCbsNuloComIbsEmitido;
    [Test]
    procedure PresencaDeveAceitarItemComVCbsZeroETotalZero;
    [Test]
    procedure PresencaDeveAceitarItemSemIbsSNComTotalIbsZero;
    [Test]
    procedure PresencaDeveAceitarTotalNuloComSomaZeroNoOutroTributo;
    [Test]
    procedure PresencaDeveAcusar1275QuandoItemZeradoSemTotal;
    [Test]
    procedure PresencaDeveAcusar1276QuandoTotalZeradoSemItem;
    [Test]
    procedure PresencaDeveAceitarSemItensESemTotais;
    [Test]
    procedure PresencaDeveAcusarSomente1277QuandoIbsDiverge;
    [Test]
    procedure PresencaDeveAcusarSomente1284QuandoCbsDiverge;
    [Test]
    procedure PresencaDeveAcusar1277QuandoTotalIbsNuloComIbsInformado;
    [Test]
    procedure PresencaDeveSomarTresItens;
  end;

implementation

function TTestValidarTotaisTributacaoSimplesService.Item(
  const APIbsSN, AVIbsSN: DoubleNullable;
  APCbsSN, AVCbsSN: Double): TotaisTributacaoSimplesItem;
begin
  Result := TotaisTributacaoSimplesItem.Create(APIbsSN, AVIbsSN, APCbsSN, AVCbsSN);
end;

function TTestValidarTotaisTributacaoSimplesService.Input(
  const AItens: TotaisTributacaoSimplesItens;
  const AVIbsSN, AVCbsSN: DoubleNullable): TotaisTributacaoSimplesInput;
begin
  Result := TotaisTributacaoSimplesInput.Create(AItens, AVIbsSN, AVCbsSN);
end;

procedure TTestValidarTotaisTributacaoSimplesService.Setup;
begin
  FService := ValidarTotaisTributacaoSimplesService.Create;
end;

procedure TTestValidarTotaisTributacaoSimplesService.TearDown;
begin
  FService := nil;
end;

procedure TTestValidarTotaisTributacaoSimplesService.DeveAceitarSemItensESemTotais;
var
  Itens: TotaisTributacaoSimplesItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 0);

  Resultado := FService.Executar(Input(Itens,
    DoubleNullable.NullInstance, DoubleNullable.NullInstance));

  Assert.IsTrue(Resultado.IsValid);
end;

procedure TTestValidarTotaisTributacaoSimplesService.DeveAceitarItemComTotaisIguais;
var
  Itens: TotaisTributacaoSimplesItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(DoubleNullable.Create(1), DoubleNullable.Create(10), 2, 20);

  Resultado := FService.Executar(Input(Itens,
    DoubleNullable.Create(10), DoubleNullable.Create(20)));

  Assert.IsTrue(Resultado.IsValid);
end;

procedure TTestValidarTotaisTributacaoSimplesService.DeveAcusar1275QuandoItemSemTotal;
var
  Itens: TotaisTributacaoSimplesItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(DoubleNullable.Create(1), DoubleNullable.Create(10), 2, 20);

  Resultado := FService.Executar(Input(Itens,
    DoubleNullable.NullInstance, DoubleNullable.NullInstance));

  Assert.AreEqual(1, Length(Resultado.Validacoes));
  Assert.IsTrue(Pos('1275', Resultado.Validacoes[0].Detalhe) > 0);
end;

procedure TTestValidarTotaisTributacaoSimplesService.DeveAcusar1276QuandoTotalSemItem;
var
  Itens: TotaisTributacaoSimplesItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 0);

  Resultado := FService.Executar(Input(Itens,
    DoubleNullable.Create(10), DoubleNullable.Create(20)));

  Assert.AreEqual(1, Length(Resultado.Validacoes));
  Assert.IsTrue(Pos('1276', Resultado.Validacoes[0].Detalhe) > 0);
end;

procedure TTestValidarTotaisTributacaoSimplesService.DeveAcusar1277QuandoIbsDiverge;
var
  Itens: TotaisTributacaoSimplesItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(DoubleNullable.Create(1), DoubleNullable.Create(10), 2, 20);

  Resultado := FService.Executar(Input(Itens,
    DoubleNullable.Create(9), DoubleNullable.Create(20)));

  Assert.AreEqual(1, Length(Resultado.Validacoes));
  Assert.IsTrue(Pos('1277', Resultado.Validacoes[0].Detalhe) > 0);
end;

procedure TTestValidarTotaisTributacaoSimplesService.DeveAcusar1284QuandoCbsDiverge;
var
  Itens: TotaisTributacaoSimplesItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(DoubleNullable.Create(1), DoubleNullable.Create(10), 2, 20);

  Resultado := FService.Executar(Input(Itens,
    DoubleNullable.Create(10), DoubleNullable.Create(19)));

  Assert.AreEqual(1, Length(Resultado.Validacoes));
  Assert.IsTrue(Pos('1284', Resultado.Validacoes[0].Detalhe) > 0);
end;

procedure TTestValidarTotaisTributacaoSimplesService.DeveIgnorarGrupoComValoresZerados;
var
  Itens: TotaisTributacaoSimplesItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(DoubleNullable.Create(0), DoubleNullable.Create(0), 0, 0);

  Resultado := FService.Executar(Input(Itens,
    DoubleNullable.NullInstance, DoubleNullable.NullInstance));

  Assert.IsTrue(Resultado.IsValid);
end;

procedure TTestValidarTotaisTributacaoSimplesService.DeveAceitarS3ComIbsTotalZero;
var
  Itens: TotaisTributacaoSimplesItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(DoubleNullable.NullInstance, DoubleNullable.NullInstance, 1, 5);

  Resultado := FService.Executar(Input(Itens,
    DoubleNullable.Create(0), DoubleNullable.Create(5)));

  Assert.IsTrue(Resultado.IsValid);
end;

procedure TTestValidarTotaisTributacaoSimplesService.DeveSomarItensDiferentes;
var
  Itens: TotaisTributacaoSimplesItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 2);
  Itens[0] := Item(DoubleNullable.Create(1), DoubleNullable.Create(10), 2, 20);
  Itens[1] := Item(DoubleNullable.Create(1), DoubleNullable.Create(15), 2, 30);

  Resultado := FService.Executar(Input(Itens,
    DoubleNullable.Create(25), DoubleNullable.Create(50)));

  Assert.IsTrue(Resultado.IsValid);
end;

procedure TTestValidarTotaisTributacaoSimplesService.DeveAcusar1277QuandoTotalIbsNuloComCbsEmitida;
var
  Itens: TotaisTributacaoSimplesItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(DoubleNullable.NullInstance, DoubleNullable.NullInstance, 1, 5);

  Resultado := FService.Executar(Input(Itens,
    DoubleNullable.NullInstance, DoubleNullable.Create(5)));

  Assert.AreEqual(1, Length(Resultado.Validacoes));
  Assert.IsTrue(Pos('1277', Resultado.Validacoes[0].Detalhe) > 0);
end;

procedure TTestValidarTotaisTributacaoSimplesService.DeveAcusar1284QuandoTotalCbsNuloComIbsEmitido;
var
  Itens: TotaisTributacaoSimplesItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(DoubleNullable.Create(1), DoubleNullable.Create(10), 0, 0);

  Resultado := FService.Executar(Input(Itens,
    DoubleNullable.Create(10), DoubleNullable.NullInstance));

  Assert.AreEqual(1, Length(Resultado.Validacoes));
  Assert.IsTrue(Pos('1284', Resultado.Validacoes[0].Detalhe) > 0);
end;

function TTestValidarTotaisTributacaoSimplesService.Presenca(
  const AItens: TotaisTributacaoSimplesItens;
  const AVIbsSN, AVCbsSN: DoubleNullable): ValidacaoOutput;
begin
  Result := FService.Executar(TotaisTributacaoSimplesInput.CreatePorPresenca(
    AItens, AVIbsSN, AVCbsSN));
end;

procedure TTestValidarTotaisTributacaoSimplesService.VerificarSomente(
  const AResultado: ValidacaoOutput; const ACodigo: string);
begin
  Assert.AreEqual(1, Length(AResultado.Validacoes));
  Assert.IsTrue(Pos(ACodigo, AResultado.Validacoes[0].Detalhe) > 0);
end;

procedure TTestValidarTotaisTributacaoSimplesService.PresencaDeveAceitarItemComVCbsZeroETotalZero;
var
  Itens: TotaisTributacaoSimplesItens;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(DoubleNullable.NullInstance, DoubleNullable.NullInstance, 2.5, 0);

  Assert.IsTrue(Presenca(Itens,
    DoubleNullable.Create(0), DoubleNullable.Create(0)).IsValid);
end;

procedure TTestValidarTotaisTributacaoSimplesService.PresencaDeveAceitarItemSemIbsSNComTotalIbsZero;
var
  Itens: TotaisTributacaoSimplesItens;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(DoubleNullable.NullInstance, DoubleNullable.NullInstance, 3, 15);

  Assert.IsTrue(Presenca(Itens,
    DoubleNullable.Create(0), DoubleNullable.Create(15)).IsValid);
end;

procedure TTestValidarTotaisTributacaoSimplesService.PresencaDeveAceitarTotalNuloComSomaZeroNoOutroTributo;
var
  Itens: TotaisTributacaoSimplesItens;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(DoubleNullable.NullInstance, DoubleNullable.NullInstance, 1, 5);

  Assert.IsTrue(Presenca(Itens,
    DoubleNullable.NullInstance, DoubleNullable.Create(5)).IsValid);
end;

procedure TTestValidarTotaisTributacaoSimplesService.PresencaDeveAcusar1275QuandoItemZeradoSemTotal;
var
  Itens: TotaisTributacaoSimplesItens;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(DoubleNullable.Create(0), DoubleNullable.Create(0), 0, 0);

  VerificarSomente(Presenca(Itens,
    DoubleNullable.NullInstance, DoubleNullable.NullInstance), '1275');
end;

procedure TTestValidarTotaisTributacaoSimplesService.PresencaDeveAcusar1276QuandoTotalZeradoSemItem;
var
  Itens: TotaisTributacaoSimplesItens;
begin
  SetLength(Itens, 0);

  VerificarSomente(Presenca(Itens,
    DoubleNullable.Create(0), DoubleNullable.Create(0)), '1276');
end;

procedure TTestValidarTotaisTributacaoSimplesService.PresencaDeveAceitarSemItensESemTotais;
var
  Itens: TotaisTributacaoSimplesItens;
begin
  SetLength(Itens, 0);

  Assert.IsTrue(Presenca(Itens,
    DoubleNullable.NullInstance, DoubleNullable.NullInstance).IsValid);
end;

procedure TTestValidarTotaisTributacaoSimplesService.PresencaDeveAcusarSomente1277QuandoIbsDiverge;
var
  Itens: TotaisTributacaoSimplesItens;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(DoubleNullable.Create(1), DoubleNullable.Create(10), 2, 20);

  VerificarSomente(Presenca(Itens,
    DoubleNullable.Create(9), DoubleNullable.Create(20)), '1277');
end;

procedure TTestValidarTotaisTributacaoSimplesService.PresencaDeveAcusarSomente1284QuandoCbsDiverge;
var
  Itens: TotaisTributacaoSimplesItens;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(DoubleNullable.Create(1), DoubleNullable.Create(10), 2, 20);

  VerificarSomente(Presenca(Itens,
    DoubleNullable.Create(10), DoubleNullable.Create(19)), '1284');
end;

procedure TTestValidarTotaisTributacaoSimplesService.PresencaDeveAcusar1277QuandoTotalIbsNuloComIbsInformado;
var
  Itens: TotaisTributacaoSimplesItens;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(DoubleNullable.Create(1), DoubleNullable.Create(10), 2, 20);

  VerificarSomente(Presenca(Itens,
    DoubleNullable.NullInstance, DoubleNullable.Create(20)), '1277');
end;

procedure TTestValidarTotaisTributacaoSimplesService.PresencaDeveSomarTresItens;
var
  Itens: TotaisTributacaoSimplesItens;
begin
  SetLength(Itens, 3);
  Itens[0] := Item(DoubleNullable.Create(1.2), DoubleNullable.Create(12), 2.5, 25);
  Itens[1] := Item(DoubleNullable.NullInstance, DoubleNullable.NullInstance, 3, 15);
  Itens[2] := Item(DoubleNullable.Create(1), DoubleNullable.Create(3), 2.5, 0);

  Assert.IsTrue(Presenca(Itens,
    DoubleNullable.Create(15), DoubleNullable.Create(40)).IsValid);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestValidarTotaisTributacaoSimplesService);

end.
