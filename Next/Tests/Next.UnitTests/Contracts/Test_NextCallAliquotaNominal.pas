unit Test_NextCallAliquotaNominal;

interface

uses
  System.SysUtils,
  DUnitX.TestFramework,
  HwNextCallFormat,
  NextCallContract,
  IExecutorSincronizacaoUnit,
  SincronizacaoTypesUnit,
  NextCallAliquotaNominal;

type
  TFakeExecutorSincronizacaoAliquota = class(TInterfacedObject, IExecutorSincronizacao)
  private
    FResultado: TResultadoSincronizacao;
    FExecucoes: Integer;
    FUltimoModo: TModoSincronizacao;
    FFalhar: Boolean;
    FMensagemFalha: string;
  public
    constructor Create;
    function Executar(const AModo: TModoSincronizacao):
      TResultadoSincronizacao;

    property Resultado: TResultadoSincronizacao read FResultado
      write FResultado;
    property Execucoes: Integer read FExecucoes;
    property UltimoModo: TModoSincronizacao read FUltimoModo;
    property Falhar: Boolean read FFalhar write FFalhar;
    property MensagemFalha: string read FMensagemFalha write FMensagemFalha;
  end;

  [TestFixture]
  TTestNextCallAliquotaNominal = class
  private
    FFake: TFakeExecutorSincronizacaoAliquota;
    FExecutor: IExecutorSincronizacao;
    FCall: INextCall;

    function ParametrosComModo(const AModo: string): INextCallParams;
    procedure VerificarPares(const AReply: INextCallResponse;
      const AResultado, AMensagem: string; const AExecutou: Integer;
      const ARegistrosAplicados: Integer; const ARelogioLogico: SmallInt;
      const AUltimaSincronizacao: TDateTime);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveExporIdentificadorDaOperacao;

    [Test]
    procedure DeveAceitarSomenteAVersao1;

    [Test]
    procedure DeveRecusarVersaoNaoSuportadaAntesDaExecucao;

    [Test]
    procedure DeveMapearModoProgramado;

    [Test]
    procedure DeveMapearModoDireto;

    [Test]
    procedure DeveRecusarModoAusente;

    [Test]
    procedure DeveRecusarParametrosAusentes;

    [Test]
    procedure DeveRecusarModoInvalido;

    [Test]
    procedure DeveMapearSincronizado;

    [Test]
    procedure DeveMapearSemNovidades;

    [Test]
    procedure DeveMapearForaDaCadencia;

    [Test]
    procedure DeveMapearOutraInstancia;

    [Test]
    procedure DeveMapearFalha;

    [Test]
    procedure DeveConverterExcecaoDoExecutorEmFalha;
  end;

implementation

const
  MENSAGEM_MODO_INVALIDO =
    'Parametro "modo" ausente ou invalido; use "programado" ou "direto".';

{ TFakeExecutorSincronizacaoAliquota }

constructor TFakeExecutorSincronizacaoAliquota.Create;
begin
  inherited Create;
  FResultado := TResultadoSincronizacao.SemNovidades(0, 0);
end;

function TFakeExecutorSincronizacaoAliquota.Executar(
  const AModo: TModoSincronizacao): TResultadoSincronizacao;
begin
  Inc(FExecucoes);
  FUltimoModo := AModo;

  if FFalhar then
    raise Exception.Create(FMensagemFalha);

  Result := FResultado;
end;

{ TTestNextCallAliquotaNominal }

procedure TTestNextCallAliquotaNominal.Setup;
begin
  FFake := TFakeExecutorSincronizacaoAliquota.Create;
  FExecutor := FFake;
  FCall := TNextCallAliquotaNominal.Create(FExecutor);
end;

procedure TTestNextCallAliquotaNominal.TearDown;
begin
  FCall := nil;
  FExecutor := nil;
  FFake := nil;
end;

function TTestNextCallAliquotaNominal.ParametrosComModo(
  const AModo: string): INextCallParams;
begin
  Result := NewNextCallParams;
  Result.AddAsText('modo', WideString(AModo));
end;

procedure TTestNextCallAliquotaNominal.VerificarPares(
  const AReply: INextCallResponse; const AResultado, AMensagem: string;
  const AExecutou: Integer; const ARegistrosAplicados: Integer;
  const ARelogioLogico: SmallInt; const AUltimaSincronizacao: TDateTime);
var
  Wire: string;
  InicioPares: Integer;
  TextoPares: string;
begin
  Assert.AreEqual(AResultado, string(AReply.AsString('resultado')));
  Assert.AreEqual(AMensagem, string(AReply.AsString('mensagem')));
  Assert.AreEqual(Int64(AExecutou), AReply.AsInteger('executou'));
  Assert.AreEqual(Int64(ARegistrosAplicados),
    AReply.AsInteger('registros_aplicados'));
  Assert.AreEqual(Int64(ARelogioLogico), AReply.AsInteger('relogio_logico'));
  Assert.IsTrue(AReply.AsDateTime('ultima_sincronizacao') =
    AUltimaSincronizacao);

  Assert.WillRaise(
    procedure
    begin
      AReply.AsInteger('resultado');
    end,
    ENextCallFormatError);
  Assert.WillRaise(
    procedure
    begin
      AReply.AsString('executou');
    end,
    ENextCallFormatError);

  Wire := string(NextCallEncodeResponse(AReply));
  InicioPares := Pos('shape:S:5:pairs;', Wire);
  Assert.IsTrue(InicioPares > 0);
  TextoPares := Copy(Wire, InicioPares + Length('shape:S:5:pairs;'), MaxInt);
  Assert.AreEqual(6, Length(TextoPares) -
    Length(StringReplace(TextoPares, ';', '', [rfReplaceAll])));
end;

procedure TTestNextCallAliquotaNominal.DeveExporIdentificadorDaOperacao;
begin
  Assert.AreEqual('aliquota.nominal.sincronizar', FCall.GetOperationId);
end;

procedure TTestNextCallAliquotaNominal.DeveAceitarSomenteAVersao1;
begin
  Assert.IsTrue(FCall.AcceptsVersion(1));
  Assert.IsFalse(FCall.AcceptsVersion(2));
end;

procedure TTestNextCallAliquotaNominal.DeveRecusarVersaoNaoSuportadaAntesDaExecucao;
var
  Params: INextCallParams;
  Reply: INextCallResponse;
begin
  Params := ParametrosComModo('programado');
  Reply := NewNextCallResponse(False);

  Assert.WillRaise(
    procedure
    begin
      FCall.Execute(2, Params, Reply, nil);
    end,
    ENextCallFailure);

  Assert.AreEqual(0, FFake.Execucoes);
  Assert.IsFalse(Reply.Success);
  Assert.IsTrue(Reply.Kind = ncrNone);
end;

procedure TTestNextCallAliquotaNominal.DeveMapearModoProgramado;
var
  Reply: INextCallResponse;
begin
  Reply := NewNextCallResponse(False);

  FCall.Execute(1, ParametrosComModo('programado'), Reply, nil);

  Assert.AreEqual(1, FFake.Execucoes);
  Assert.IsTrue(FFake.UltimoModo = msProgramado);
  Assert.IsTrue(Reply.Success);
  VerificarPares(Reply, 'sem_novidades', '', 1, 0, 0, 0);
end;

procedure TTestNextCallAliquotaNominal.DeveMapearModoDireto;
var
  Reply: INextCallResponse;
begin
  Reply := NewNextCallResponse(False);

  FCall.Execute(1, ParametrosComModo('direto'), Reply, nil);

  Assert.AreEqual(1, FFake.Execucoes);
  Assert.IsTrue(FFake.UltimoModo = msDireto);
  Assert.IsTrue(Reply.Success);
  VerificarPares(Reply, 'sem_novidades', '', 1, 0, 0, 0);
end;

procedure TTestNextCallAliquotaNominal.DeveRecusarModoAusente;
var
  Reply: INextCallResponse;
begin
  Reply := NewNextCallResponse(False);

  FCall.Execute(1, NewNextCallParams, Reply, nil);

  Assert.AreEqual(0, FFake.Execucoes);
  Assert.IsFalse(Reply.Success);
  Assert.AreEqual(MENSAGEM_MODO_INVALIDO, string(Reply.Error));
  Assert.IsTrue(Reply.Kind = ncrNone);
end;

procedure TTestNextCallAliquotaNominal.DeveRecusarParametrosAusentes;
var
  Reply: INextCallResponse;
begin
  Reply := NewNextCallResponse(False);

  FCall.Execute(1, nil, Reply, nil);

  Assert.AreEqual(0, FFake.Execucoes);
  Assert.IsFalse(Reply.Success);
  Assert.AreEqual(MENSAGEM_MODO_INVALIDO, string(Reply.Error));
  Assert.IsTrue(Reply.Kind = ncrNone);
end;

procedure TTestNextCallAliquotaNominal.DeveRecusarModoInvalido;
var
  Reply: INextCallResponse;
begin
  Reply := NewNextCallResponse(False);

  FCall.Execute(1, ParametrosComModo('manual'), Reply, nil);

  Assert.AreEqual(0, FFake.Execucoes);
  Assert.IsFalse(Reply.Success);
  Assert.AreEqual(MENSAGEM_MODO_INVALIDO, string(Reply.Error));
  Assert.IsTrue(Reply.Kind = ncrNone);
end;

procedure TTestNextCallAliquotaNominal.DeveMapearSincronizado;
var
  Reply: INextCallResponse;
  Ultima: TDateTime;
begin
  Ultima := EncodeDate(2026, 12, 30) + EncodeTime(10, 30, 0, 0);
  FFake.Resultado := TResultadoSincronizacao.Sincronizado(3, 12, Ultima);
  Reply := NewNextCallResponse(False);

  FCall.Execute(1, ParametrosComModo('programado'), Reply, nil);

  Assert.IsTrue(Reply.Success);
  Assert.AreEqual('', string(Reply.Error));
  VerificarPares(Reply, 'sincronizado', '', 1, 3, 12, Ultima);
end;

procedure TTestNextCallAliquotaNominal.DeveMapearSemNovidades;
var
  Reply: INextCallResponse;
  Ultima: TDateTime;
begin
  Ultima := EncodeDate(2026, 12, 30) + EncodeTime(11, 45, 0, 0);
  FFake.Resultado := TResultadoSincronizacao.SemNovidades(9, Ultima);
  Reply := NewNextCallResponse(False);

  FCall.Execute(1, ParametrosComModo('programado'), Reply, nil);

  Assert.IsTrue(Reply.Success);
  Assert.AreEqual('', string(Reply.Error));
  VerificarPares(Reply, 'sem_novidades', '', 1, 0, 9, Ultima);
end;

procedure TTestNextCallAliquotaNominal.DeveMapearForaDaCadencia;
var
  Reply: INextCallResponse;
begin
  FFake.Resultado := TResultadoSincronizacao.NaoExecutado(trsForaDaCadencia,
    'Fora da cadencia.');
  Reply := NewNextCallResponse(False);

  FCall.Execute(1, ParametrosComModo('programado'), Reply, nil);

  Assert.IsTrue(Reply.Success);
  Assert.AreEqual('', string(Reply.Error));
  VerificarPares(Reply, 'fora_da_cadencia', 'Fora da cadencia.', 0, 0, 0, 0);
end;

procedure TTestNextCallAliquotaNominal.DeveMapearOutraInstancia;
var
  Reply: INextCallResponse;
begin
  FFake.Resultado := TResultadoSincronizacao.NaoExecutado(trsOutraInstancia,
    'Outra instancia.');
  Reply := NewNextCallResponse(False);

  FCall.Execute(1, ParametrosComModo('direto'), Reply, nil);

  Assert.IsTrue(Reply.Success);
  Assert.AreEqual('', string(Reply.Error));
  VerificarPares(Reply, 'outra_instancia', 'Outra instancia.', 0, 0, 0, 0);
end;

procedure TTestNextCallAliquotaNominal.DeveMapearFalha;
var
  Reply: INextCallResponse;
begin
  FFake.Resultado := TResultadoSincronizacao.Falha('Falha simulada.');
  Reply := NewNextCallResponse(False);

  FCall.Execute(1, ParametrosComModo('direto'), Reply, nil);

  Assert.IsFalse(Reply.Success);
  Assert.AreEqual('Falha simulada.', string(Reply.Error));
  VerificarPares(Reply, 'falha', 'Falha simulada.', 0, 0, 0, 0);
end;

procedure TTestNextCallAliquotaNominal.DeveConverterExcecaoDoExecutorEmFalha;
var
  Reply: INextCallResponse;
begin
  FFake.Falhar := True;
  FFake.MensagemFalha := 'Excecao simulada.';
  Reply := NewNextCallResponse(False);

  FCall.Execute(1, ParametrosComModo('programado'), Reply, nil);

  Assert.AreEqual(1, FFake.Execucoes);
  Assert.IsFalse(Reply.Success);
  Assert.AreEqual('Excecao simulada.', string(Reply.Error));
  VerificarPares(Reply, 'falha', 'Excecao simulada.', 0, 0, 0, 0);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestNextCallAliquotaNominal);

end.
