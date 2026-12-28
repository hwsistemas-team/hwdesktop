unit Test_NextCallOpInternasTiposVendas;

interface

uses
  System.SysUtils, DUnitX.TestFramework,
  HwNextCallFormat, NextCallContract, OpInternasTiposVendasView,
  NextCallOpInternasTiposVendas;

type
  TOpInternasTiposVendasLauncherSpy = class(TInterfacedObject, IOpInternasTiposVendasLauncher)
  public
    AbrirPorTipoVendaCalled: Boolean;
    LastCodTipoVenda: Integer;
    LastTipoVenda: string;
    ErrorToRaise: string;
    procedure AbrirPorOperacaoInterna(const AOperacaoInternaId: string);
    procedure AbrirPorTipoVenda(ACodTipoVenda: Integer; const ATipoVenda: string);
  end;

  [TestFixture]
  TTestNextCallOpInternasTiposVendas = class
  private
    FLauncherSpy: TOpInternasTiposVendasLauncherSpy;
    FLauncherIntf: IOpInternasTiposVendasLauncher;
    FCall: INextCall;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveEncaminharParametrosValidosERetornarSucesso;
    [Test]
    procedure DeveFalharQuandoParametrosObrigatoriosEstiveremAusentesOuInvalidos;
    [Test]
    procedure DeveRejeitarVersaoNaoSuportada;
    [Test]
    procedure DeveConverterExcecaoDoLauncherEmRespostaDeFalha;
  end;

implementation

procedure TOpInternasTiposVendasLauncherSpy.AbrirPorOperacaoInterna(const AOperacaoInternaId: string);
begin
end;

procedure TOpInternasTiposVendasLauncherSpy.AbrirPorTipoVenda(ACodTipoVenda: Integer; const ATipoVenda: string);
begin
  AbrirPorTipoVendaCalled := True;
  LastCodTipoVenda := ACodTipoVenda;
  LastTipoVenda := ATipoVenda;
  if ErrorToRaise <> '' then
    raise Exception.Create(ErrorToRaise);
end;

procedure TTestNextCallOpInternasTiposVendas.Setup;
begin
  FLauncherSpy := TOpInternasTiposVendasLauncherSpy.Create;
  FLauncherIntf := FLauncherSpy;
  FCall := TNextCallOpInternasTiposVendas.Create(FLauncherIntf);
end;

procedure TTestNextCallOpInternasTiposVendas.TearDown;
begin
  FCall := nil;
  FLauncherIntf := nil;
end;

procedure TTestNextCallOpInternasTiposVendas.DeveEncaminharParametrosValidosERetornarSucesso;
var
  Params: INextCallParams;
  Reply: INextCallResponse;
begin
  Params := NewNextCallParams;
  Params.AddAsInteger('cod_tipo', 5);
  Params.AddAsText('tipo', 'REQ');
  Reply := NewNextCallResponse(False);

  FCall.Execute(1, Params, Reply, nil);

  Assert.IsTrue(Reply.Success);
  Assert.IsTrue(FLauncherSpy.AbrirPorTipoVendaCalled);
  Assert.AreEqual(5, FLauncherSpy.LastCodTipoVenda);
  Assert.AreEqual('REQ', FLauncherSpy.LastTipoVenda);
end;

procedure TTestNextCallOpInternasTiposVendas.DeveFalharQuandoParametrosObrigatoriosEstiveremAusentesOuInvalidos;
var
  Params: INextCallParams;
  Reply: INextCallResponse;
begin
  Params := NewNextCallParams;
  Reply := NewNextCallResponse(False);
  FCall.Execute(1, Params, Reply, nil);
  Assert.IsFalse(Reply.Success);
  Assert.IsFalse(FLauncherSpy.AbrirPorTipoVendaCalled);

  Params := NewNextCallParams;
  Params.AddAsInteger('cod_tipo', 0);
  Params.AddAsText('tipo', '   ');
  Reply := NewNextCallResponse(False);
  FCall.Execute(1, Params, Reply, nil);
  Assert.IsFalse(Reply.Success);
  Assert.IsFalse(FLauncherSpy.AbrirPorTipoVendaCalled);
end;

procedure TTestNextCallOpInternasTiposVendas.DeveRejeitarVersaoNaoSuportada;
begin
  Assert.WillRaise(
    procedure
    var
      Params: INextCallParams;
      Reply: INextCallResponse;
    begin
      Params := NewNextCallParams;
      Reply := NewNextCallResponse(False);
      FCall.Execute(2, Params, Reply, nil);
    end,
    ENextCallFailure
  );
end;

procedure TTestNextCallOpInternasTiposVendas.DeveConverterExcecaoDoLauncherEmRespostaDeFalha;
var
  Params: INextCallParams;
  Reply: INextCallResponse;
begin
  FLauncherSpy.ErrorToRaise := 'Falha ao abrir modal';
  Params := NewNextCallParams;
  Params.AddAsInteger('cod_tipo', 3);
  Params.AddAsText('tipo', 'OS');
  Reply := NewNextCallResponse(False);

  FCall.Execute(1, Params, Reply, nil);

  Assert.IsFalse(Reply.Success);
  Assert.AreEqual('Falha ao abrir modal', string(Reply.Error));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestNextCallOpInternasTiposVendas);

end.
