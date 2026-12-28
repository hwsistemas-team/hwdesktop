unit Test_NextAuthorizationAdapter;

interface

uses
  System.SysUtils,
  DUnitX.TestFramework,
  HwNextViewApi,
  NextAuthorizationBridge,
  AuthorizationService,
  NextAuthorizationAdapter;

type
  TAuthorizationComunicatorSpy = class(TInterfacedObject, IAuthorizationComunicator)
  private
    FCallCount: Integer;
    FLastMessage: string;
  public
    procedure Comunicate(const AMessage: string);

    property CallCount: Integer read FCallCount;
    property LastMessage: string read FLastMessage;
  end;

  [TestFixture]
  TTestNextAuthorizationAdapter = class
  private
    FService: IAuthorizationService;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveRegistrarSucessoSemMensagem;

    [Test]
    procedure DeveRegistrarSucessoComMensagemEmMaiusculas;

    [Test]
    procedure DeveRegistrarFalhaSemMensagem;

    [Test]
    procedure DeveRegistrarFalhaComMensagemEmMaiusculas;

    [Test]
    procedure DeveRegistrarMensagemTextoLivreEmMaiusculas;

    [Test]
    procedure DeveIgnorarRecordMessageComTextoVazioOuEspacos;

    [Test]
    procedure DeveIgnorarSilenciosamenteQuandoCallbackForNil;

    [Test]
    procedure DeveIgnorarSilenciosamenteQuandoCallbackRetornarFalso;

    [Test]
    procedure DeveCapturarExcecaoDoCallbackSilenciosamente;

    [Test]
    procedure DeveIgnorarProcessCodeVazioOuEspacos;

    [Test]
    procedure DeveMapearTodasAsAcoesDeAutorizacao;

    [Test]
    procedure DeveAutorizarComAcaoValidar;

    [Test]
    procedure DeveIgnorarAcaoDeAutorizacaoInvalida;

    [Test]
    procedure DeveNaoChamarComunicatorNosMetodosDeAuditoria;
  end;

implementation

var
  GCallCount: Integer;
  GLastProcessCode: string;
  GLastAction: string;
  GLastTable: string;
  GLastBusinessKey: string;
  GLastOutcome: Integer;
  GLastMessage: string;
  GCallbackResult: LongBool;
  GCallbackShouldRaise: Boolean;

procedure ResetCapture;
begin
  GCallCount := 0;
  GLastProcessCode := '';
  GLastAction := '';
  GLastTable := '';
  GLastBusinessKey := '';
  GLastOutcome := -1;
  GLastMessage := '';
  GCallbackResult := True;
  GCallbackShouldRaise := False;
end;

function FakeAuthorizationCallbackV2(AProcessCode, AAction, ATable, ABusinessKey: PWideChar): Integer; stdcall;
begin
  Inc(GCallCount);
  GLastProcessCode := string(AProcessCode);
  GLastAction := string(AAction);
  GLastTable := string(ATable);
  GLastBusinessKey := string(ABusinessKey);
  Result := HW_NEXT_AUTH_ALLOWED;
end;

function FakeAuditCallback(AProcessCode, AAction, ATable, ABusinessKey: PWideChar;
  AOutcome: Integer; AMessage: PWideChar): LongBool; stdcall;
begin
  Inc(GCallCount);
  GLastProcessCode := string(AProcessCode);
  GLastAction := string(AAction);
  GLastTable := string(ATable);
  GLastBusinessKey := string(ABusinessKey);
  GLastOutcome := AOutcome;
  GLastMessage := string(AMessage);

  if GCallbackShouldRaise then
    raise Exception.Create('Erro simulado no callback de auditoria.');

  Result := GCallbackResult;
end;

{ TAuthorizationComunicatorSpy }

procedure TAuthorizationComunicatorSpy.Comunicate(const AMessage: string);
begin
  Inc(FCallCount);
  FLastMessage := AMessage;
end;

{ TTestNextAuthorizationAdapter }

procedure TTestNextAuthorizationAdapter.Setup;
begin
  ResetCapture;
  SetAuditCallback(@FakeAuditCallback);
  FService := TNextAuthorizationAdapter.Create(nil);
end;

procedure TTestNextAuthorizationAdapter.TearDown;
begin
  FService := nil;
  SetAuditCallback(nil);
  SetAuthorizationCallbackV2(nil);
  ResetCapture;
end;

procedure TTestNextAuthorizationAdapter.DeveRegistrarSucessoSemMensagem;
begin
  FService.RecordSuccess('PROC_CAD_GRUPO', aaSalvar, 'GRUPOS_FISCAIS', '42');

  Assert.AreEqual(1, GCallCount);
  Assert.AreEqual('PROC_CAD_GRUPO', GLastProcessCode);
  Assert.AreEqual('SALVAR', GLastAction);
  Assert.AreEqual('GRUPOS_FISCAIS', GLastTable);
  Assert.AreEqual('42', GLastBusinessKey);
  Assert.AreEqual(HW_NEXT_AUDIT_OUTCOME_SUCCESS, GLastOutcome);
  Assert.AreEqual('', GLastMessage);
end;

procedure TTestNextAuthorizationAdapter.DeveRegistrarSucessoComMensagemEmMaiusculas;
begin
  FService.RecordSuccess(' proc_cad_grupo ', aaInserir, 'GRUPOS_FISCAIS', '99',
    '  Registro salvo com êxito.  ');

  Assert.AreEqual(1, GCallCount);
  Assert.AreEqual('PROC_CAD_GRUPO', GLastProcessCode);
  Assert.AreEqual('INSERIR', GLastAction);
  Assert.AreEqual('GRUPOS_FISCAIS', GLastTable);
  Assert.AreEqual('99', GLastBusinessKey);
  Assert.AreEqual(HW_NEXT_AUDIT_OUTCOME_SUCCESS, GLastOutcome);
  Assert.AreEqual('REGISTRO SALVO COM ÊXITO.', GLastMessage);
end;

procedure TTestNextAuthorizationAdapter.DeveRegistrarFalhaSemMensagem;
begin
  FService.RecordFailure('PROC_CAD_GRUPO', aaExcluir, 'GRUPOS_FISCAIS', '42');

  Assert.AreEqual(1, GCallCount);
  Assert.AreEqual('PROC_CAD_GRUPO', GLastProcessCode);
  Assert.AreEqual('EXCLUIR', GLastAction);
  Assert.AreEqual('GRUPOS_FISCAIS', GLastTable);
  Assert.AreEqual('42', GLastBusinessKey);
  Assert.AreEqual(HW_NEXT_AUDIT_OUTCOME_FAILURE, GLastOutcome);
  Assert.AreEqual('', GLastMessage);
end;

procedure TTestNextAuthorizationAdapter.DeveRegistrarFalhaComMensagemEmMaiusculas;
begin
  FService.RecordFailure('PROC_CAD_GRUPO', aaAlterar, 'GRUPOS_FISCAIS', '42',
    '  Vigência inválida na gravação  ');

  Assert.AreEqual(1, GCallCount);
  Assert.AreEqual('PROC_CAD_GRUPO', GLastProcessCode);
  Assert.AreEqual('ALTERAR', GLastAction);
  Assert.AreEqual('GRUPOS_FISCAIS', GLastTable);
  Assert.AreEqual('42', GLastBusinessKey);
  Assert.AreEqual(HW_NEXT_AUDIT_OUTCOME_FAILURE, GLastOutcome);
  Assert.AreEqual('VIGÊNCIA INVÁLIDA NA GRAVAÇÃO', GLastMessage);
end;

procedure TTestNextAuthorizationAdapter.DeveRegistrarMensagemTextoLivreEmMaiusculas;
begin
  FService.RecordMessage('PROC_CAD_GRUPO', aaVisualizar, 'GRUPOS_FISCAIS', '42',
    '  Consulta detalhada executada.  ');

  Assert.AreEqual(1, GCallCount);
  Assert.AreEqual('PROC_CAD_GRUPO', GLastProcessCode);
  Assert.AreEqual('VISUALIZAR', GLastAction);
  Assert.AreEqual('GRUPOS_FISCAIS', GLastTable);
  Assert.AreEqual('42', GLastBusinessKey);
  Assert.AreEqual(HW_NEXT_AUDIT_OUTCOME_NONE, GLastOutcome);
  Assert.AreEqual('CONSULTA DETALHADA EXECUTADA.', GLastMessage);
end;

procedure TTestNextAuthorizationAdapter.DeveIgnorarRecordMessageComTextoVazioOuEspacos;
begin
  FService.RecordMessage('PROC_CAD_GRUPO', aaVisualizar, 'GRUPOS_FISCAIS', '42', '');
  FService.RecordMessage('PROC_CAD_GRUPO', aaVisualizar, 'GRUPOS_FISCAIS', '42', '   ');
  Assert.AreEqual(0, GCallCount);
end;

procedure TTestNextAuthorizationAdapter.DeveIgnorarSilenciosamenteQuandoCallbackForNil;
begin
  SetAuditCallback(nil);

  FService.RecordSuccess('PROC_CAD_GRUPO', aaSalvar, 'GRUPOS_FISCAIS', '42');
  FService.RecordFailure('PROC_CAD_GRUPO', aaSalvar, 'GRUPOS_FISCAIS', '42', 'Erro');
  FService.RecordMessage('PROC_CAD_GRUPO', aaSalvar, 'GRUPOS_FISCAIS', '42', 'Texto');
  Assert.AreEqual(0, GCallCount);
end;

procedure TTestNextAuthorizationAdapter.DeveIgnorarSilenciosamenteQuandoCallbackRetornarFalso;
begin
  GCallbackResult := False;

  FService.RecordSuccess('PROC_CAD_GRUPO', aaSalvar, 'GRUPOS_FISCAIS', '42');
  Assert.AreEqual(1, GCallCount);
end;

procedure TTestNextAuthorizationAdapter.DeveCapturarExcecaoDoCallbackSilenciosamente;
begin
  GCallbackShouldRaise := True;

  FService.RecordSuccess('PROC_CAD_GRUPO', aaSalvar, 'GRUPOS_FISCAIS', '42');
  Assert.AreEqual(1, GCallCount);
end;

procedure TTestNextAuthorizationAdapter.DeveIgnorarProcessCodeVazioOuEspacos;
begin
  FService.RecordSuccess('', aaSalvar, 'GRUPOS_FISCAIS', '42');
  FService.RecordSuccess('   ', aaSalvar, 'GRUPOS_FISCAIS', '42');
  FService.RecordFailure('', aaExcluir, 'GRUPOS_FISCAIS', '42', 'Falha');
  FService.RecordMessage('  ', aaVisualizar, 'GRUPOS_FISCAIS', '42', 'Texto');
  Assert.AreEqual(0, GCallCount);
end;

procedure TTestNextAuthorizationAdapter.DeveMapearTodasAsAcoesDeAutorizacao;
const
  Actions: array[0..5] of TAuthorizationAction = (
    aaVisualizar, aaExcluir, aaInserir, aaSalvar, aaAlterar, aaValidar
  );
  ExpectedTexts: array[0..5] of string = (
    'VISUALIZAR', 'EXCLUIR', 'INSERIR', 'SALVAR', 'ALTERAR', 'VALIDAR'
  );
var
  Index: Integer;
begin
  for Index := Low(Actions) to High(Actions) do
  begin
    ResetCapture;
    FService.RecordSuccess('PROC_TESTE', Actions[Index], 'TABELA', '1');
    Assert.AreEqual(1, GCallCount);
    Assert.AreEqual(ExpectedTexts[Index], GLastAction);
  end;
end;

procedure TTestNextAuthorizationAdapter.DeveAutorizarComAcaoValidar;
var
  AuthResult: TAuthorizationResult;
begin
  SetAuthorizationCallbackV2(@FakeAuthorizationCallbackV2);
  AuthResult := FService.Authorize('MOD031', aaValidar, 'OP_INTERNAS', '7');

  Assert.AreEqual(Ord(aoAllowed), Ord(AuthResult.Outcome));
  Assert.AreEqual(1, GCallCount);
  Assert.AreEqual('MOD031', GLastProcessCode);
  Assert.AreEqual('VALIDAR', GLastAction);
  Assert.AreEqual('OP_INTERNAS', GLastTable);
  Assert.AreEqual('7', GLastBusinessKey);
end;

procedure TTestNextAuthorizationAdapter.DeveIgnorarAcaoDeAutorizacaoInvalida;
var
  InvalidAction: TAuthorizationAction;
begin
  InvalidAction := TAuthorizationAction(99);

  FService.RecordSuccess('PROC_TESTE', InvalidAction, 'TABELA', '1');
  Assert.AreEqual(0, GCallCount);
end;

procedure TTestNextAuthorizationAdapter.DeveNaoChamarComunicatorNosMetodosDeAuditoria;
var
  ComunicatorSpy: TAuthorizationComunicatorSpy;
  ComunicatorIntf: IAuthorizationComunicator;
  ServiceWithComunicator: IAuthorizationService;
  InvalidAction: TAuthorizationAction;
begin
  ComunicatorSpy := TAuthorizationComunicatorSpy.Create;
  ComunicatorIntf := ComunicatorSpy;
  ServiceWithComunicator := TNextAuthorizationAdapter.Create(ComunicatorIntf);
  try
    SetAuditCallback(nil);
    ServiceWithComunicator.RecordSuccess('PROC_TESTE', aaSalvar, 'TABELA', '1');

    SetAuditCallback(@FakeAuditCallback);
    GCallbackShouldRaise := True;
    ServiceWithComunicator.RecordFailure('PROC_TESTE', aaSalvar, 'TABELA', '1', 'Falha');

    GCallbackShouldRaise := False;
    GCallbackResult := False;
    ServiceWithComunicator.RecordMessage('PROC_TESTE', aaVisualizar, 'TABELA', '1', 'Msg');

    InvalidAction := TAuthorizationAction(99);
    ServiceWithComunicator.RecordSuccess('PROC_TESTE', InvalidAction, 'TABELA', '1');
    ServiceWithComunicator.RecordMessage('PROC_TESTE', aaVisualizar, 'TABELA', '1', '');

    Assert.AreEqual(0, ComunicatorSpy.CallCount);
  finally
    ServiceWithComunicator := nil;
    ComunicatorIntf := nil;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestNextAuthorizationAdapter);

end.
