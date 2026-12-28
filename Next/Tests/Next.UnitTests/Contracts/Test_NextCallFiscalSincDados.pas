unit Test_NextCallFiscalSincDados;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  DUnitX.TestFramework,
  HwNextCallFormat,
  NextCallContract,
  IProgressObserverUnit,
  ArquivoDownloadModel,
  AtualizacaoCalculadoraModelUnit,
  ObterArquivosFiscaisModificadosUseCaseUnit,
  ObterAtualizacaoCalculadoraUseCaseUnit,
  ISincronizarDadosFiscaisUseCaseUnit,
  ISincronizarCalculadoraUseCaseUnit,
  SincronizacaoDadosFiscaisContracts,
  SincronizacaoDadosFiscaisRunner,
  NextCallFiscalSincDados;

type
  TFakeRunnerSincDados = class(TInterfacedObject, ISincronizacaoDadosFiscaisRunner)
  private
    FExecucoes: Integer;
    FUltimoSilenciar: Boolean;
    FFalhar: Boolean;
    FMensagemFalha: string;
  public
    procedure Executar(ASilenciarSemAtualizacao: Boolean);

    property Execucoes: Integer read FExecucoes;
    property UltimoSilenciar: Boolean read FUltimoSilenciar;
    property Falhar: Boolean read FFalhar write FFalhar;
    property MensagemFalha: string read FMensagemFalha write FMensagemFalha;
  end;

  TFakeObterArquivosUseCase = class(TInterfacedObject, IObterArquivosFiscaisModificadosUseCase)
  private
    FResultado: TArquivosDownload;
  public
    constructor Create(const AResultado: TArquivosDownload);
    function Executar: TArquivosDownload;
  end;

  TFakeObterCalculadoraUseCase = class(TInterfacedObject, IObterAtualizacaoCalculadoraUseCase)
  private
    FResultado: AtualizacaoCalculadoraModel;
  public
    constructor Create(const AResultado: AtualizacaoCalculadoraModel);
    function Executar: AtualizacaoCalculadoraModel;
  end;

  TFakeSincDadosFactory = class(TInterfacedObject, ISincronizacaoDadosFiscaisFactory)
  private
    FArquivos: TArquivosDownload;
    FAtualizacao: AtualizacaoCalculadoraModel;
    FObtidosComObserver: Boolean;
  public
    function CreateObterArquivosFiscaisModificadosUseCase: IObterArquivosFiscaisModificadosUseCase;
    function CreateObterAtualizacaoCalculadoraUseCase(
      const AObserver: IProgressObserver): IObterAtualizacaoCalculadoraUseCase;
    function CreateSincronizarDadosFiscaisUseCase(
      const AObserver: IProgressObserver): ISincronizarDadosFiscaisUseCase;
    function CreateSincronizarCalculadoraUseCase(
      const AObserver: IProgressObserver): ISincronizarCalculadoraUseCase;

    property Arquivos: TArquivosDownload read FArquivos write FArquivos;
    property Atualizacao: AtualizacaoCalculadoraModel read FAtualizacao write FAtualizacao;
    property ObtidosComObserver: Boolean read FObtidosComObserver;
  end;

  TFakeObserver = class(TInterfacedObject, IProgressObserver)
  public
    procedure OnMessage(const &Message: string);
    procedure OnWarning(const Warning: string);
    procedure OnError(const Error: string);
    procedure OnProgress(Progress: Integer);
    procedure OnCounter(Current, Total: Integer);
    procedure OnStart;
    procedure OnComplete;
    procedure OnCancel;
    procedure CancelRequest;
    function IsCancellationRequested: Boolean;
  end;

  TFakeSincDadosUi = class(TInterfacedObject, ISincronizacaoDadosFiscaisUi)
  private
    FTituloObserver: string;
    FAvisos: TList<string>;
    FConfirmacoes: TList<string>;
    FConfirmarRetorno: Boolean;
    FModalExecutado: Boolean;
    FModalQtdArquivos: Integer;
    FModalEstadoCalculadora: TEstadoAtualizacaoCalculadora;
    FFalharModal: Boolean;
    FMensagemFalhaModal: string;
  public
    constructor Create;
    destructor Destroy; override;

    function CreateVerificacaoObserver(const ATitle: string): IProgressObserver;
    procedure MostrarAviso(const AMensagem: string);
    function ConfirmarAtualizacao(const AMensagem: string): Boolean;
    procedure ExecutarModalAtualizacao(
      const AFactory: ISincronizacaoDadosFiscaisFactory;
      const AFiscalDist: TArquivosDownload;
      const AAtualizacaoCalculadora: AtualizacaoCalculadoraModel);

    property TituloObserver: string read FTituloObserver;
    property Avisos: TList<string> read FAvisos;
    property Confirmacoes: TList<string> read FConfirmacoes;
    property ConfirmarRetorno: Boolean read FConfirmarRetorno write FConfirmarRetorno;
    property ModalExecutado: Boolean read FModalExecutado;
    property ModalQtdArquivos: Integer read FModalQtdArquivos;
    property ModalEstadoCalculadora: TEstadoAtualizacaoCalculadora read FModalEstadoCalculadora;
    property FalharModal: Boolean read FFalharModal write FFalharModal;
    property MensagemFalhaModal: string read FMensagemFalhaModal write FMensagemFalhaModal;
  end;

  [TestFixture]
  TTestNextCallFiscalSincDados = class
  private
    FFakeRunner: TFakeRunnerSincDados;
    FRunnerIntf: ISincronizacaoDadosFiscaisRunner;
    FCallComandar: INextCall;
    FCallResolver: INextCall;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveExporIdentificadoresDasOperacoes;

    [Test]
    procedure DeveAceitarSomenteAVersao1;

    [Test]
    procedure DeveRecusarVersaoNaoSuportadaAntesDaExecucao;

    [Test]
    procedure ComandarDeveExecutarSemSilenciar;

    [Test]
    procedure ResolverDeveExecutarSilenciosoSemParametros;

    [Test]
    procedure DeveConverterExcecaoDoRunnerEmFalha;

    [Test]
    procedure RunnerComandarSemAtualizacaoDeveExibirAvisoComVersaoAtualizada;

    [Test]
    procedure RunnerResolverSemAtualizacaoDeveFicarSilencioso;

    [Test]
    procedure RunnerComNovaVersaoERPEArquivosDeveAvisarEConfirmar;

    [Test]
    procedure RunnerComNovaVersaoDisponivelConfirmadaDeveAbrirModal;

    [Test]
    procedure RunnerComAtualizacaoRecusadaNaoDeveAbrirModal;

    [Test]
    procedure ErroFatalDoModalDeveRetornarFalhaNaAbi;
  end;

implementation

{ TFakeRunnerSincDados }

procedure TFakeRunnerSincDados.Executar(ASilenciarSemAtualizacao: Boolean);
begin
  Inc(FExecucoes);
  FUltimoSilenciar := ASilenciarSemAtualizacao;
  if FFalhar then
    raise Exception.Create(FMensagemFalha);
end;

{ TFakeObterArquivosUseCase }

constructor TFakeObterArquivosUseCase.Create(const AResultado: TArquivosDownload);
begin
  inherited Create;
  FResultado := AResultado;
end;

function TFakeObterArquivosUseCase.Executar: TArquivosDownload;
begin
  Result := FResultado;
end;

{ TFakeObterCalculadoraUseCase }

constructor TFakeObterCalculadoraUseCase.Create(
  const AResultado: AtualizacaoCalculadoraModel);
begin
  inherited Create;
  FResultado := AResultado;
end;

function TFakeObterCalculadoraUseCase.Executar: AtualizacaoCalculadoraModel;
begin
  Result := FResultado;
end;

{ TFakeSincDadosFactory }

function TFakeSincDadosFactory.CreateObterArquivosFiscaisModificadosUseCase:
  IObterArquivosFiscaisModificadosUseCase;
begin
  Result := TFakeObterArquivosUseCase.Create(FArquivos);
end;

function TFakeSincDadosFactory.CreateObterAtualizacaoCalculadoraUseCase(
  const AObserver: IProgressObserver): IObterAtualizacaoCalculadoraUseCase;
begin
  FObtidosComObserver := AObserver <> nil;
  Result := TFakeObterCalculadoraUseCase.Create(FAtualizacao);
end;

function TFakeSincDadosFactory.CreateSincronizarCalculadoraUseCase(
  const AObserver: IProgressObserver): ISincronizarCalculadoraUseCase;
begin
  Result := nil;
end;

function TFakeSincDadosFactory.CreateSincronizarDadosFiscaisUseCase(
  const AObserver: IProgressObserver): ISincronizarDadosFiscaisUseCase;
begin
  Result := nil;
end;

{ TFakeObserver }

procedure TFakeObserver.CancelRequest;
begin
end;

function TFakeObserver.IsCancellationRequested: Boolean;
begin
  Result := False;
end;

procedure TFakeObserver.OnCancel;
begin
end;

procedure TFakeObserver.OnComplete;
begin
end;

procedure TFakeObserver.OnCounter(Current, Total: Integer);
begin
end;

procedure TFakeObserver.OnError(const Error: string);
begin
end;

procedure TFakeObserver.OnMessage(const &Message: string);
begin
end;

procedure TFakeObserver.OnProgress(Progress: Integer);
begin
end;

procedure TFakeObserver.OnStart;
begin
end;

procedure TFakeObserver.OnWarning(const Warning: string);
begin
end;

{ TFakeSincDadosUi }

constructor TFakeSincDadosUi.Create;
begin
  inherited Create;
  FAvisos := TList<string>.Create;
  FConfirmacoes := TList<string>.Create;
end;

destructor TFakeSincDadosUi.Destroy;
begin
  FAvisos.Free;
  FConfirmacoes.Free;
  inherited;
end;

function TFakeSincDadosUi.CreateVerificacaoObserver(
  const ATitle: string): IProgressObserver;
begin
  FTituloObserver := ATitle;
  Result := TFakeObserver.Create;
end;

procedure TFakeSincDadosUi.MostrarAviso(const AMensagem: string);
begin
  FAvisos.Add(AMensagem);
end;

function TFakeSincDadosUi.ConfirmarAtualizacao(const AMensagem: string): Boolean;
begin
  FConfirmacoes.Add(AMensagem);
  Result := FConfirmarRetorno;
end;

procedure TFakeSincDadosUi.ExecutarModalAtualizacao(
  const AFactory: ISincronizacaoDadosFiscaisFactory;
  const AFiscalDist: TArquivosDownload;
  const AAtualizacaoCalculadora: AtualizacaoCalculadoraModel);
begin
  FModalExecutado := True;
  FModalQtdArquivos := Length(AFiscalDist);
  FModalEstadoCalculadora := AAtualizacaoCalculadora.Estado;
  if FFalharModal then
    raise Exception.Create(FMensagemFalhaModal);
end;

{ TTestNextCallFiscalSincDados }

procedure TTestNextCallFiscalSincDados.Setup;
begin
  FFakeRunner := TFakeRunnerSincDados.Create;
  FRunnerIntf := FFakeRunner;
  FCallComandar := TNextCallFiscalSincDadosComandarAtualizacao.Create(FRunnerIntf);
  FCallResolver := TNextCallFiscalSincDadosResolverAtualizacao.Create(FRunnerIntf);
end;

procedure TTestNextCallFiscalSincDados.TearDown;
begin
  FCallComandar := nil;
  FCallResolver := nil;
  FRunnerIntf := nil;
  FFakeRunner := nil;
end;

procedure TTestNextCallFiscalSincDados.DeveExporIdentificadoresDasOperacoes;
begin
  Assert.AreEqual('fiscal.dados.comandar_atualizacao', FCallComandar.GetOperationId);
  Assert.AreEqual('fiscal.dados.resolver_atualizacao', FCallResolver.GetOperationId);
end;

procedure TTestNextCallFiscalSincDados.DeveAceitarSomenteAVersao1;
begin
  Assert.IsTrue(FCallComandar.AcceptsVersion(1));
  Assert.IsFalse(FCallComandar.AcceptsVersion(2));
  Assert.IsTrue(FCallResolver.AcceptsVersion(1));
  Assert.IsFalse(FCallResolver.AcceptsVersion(2));
end;

procedure TTestNextCallFiscalSincDados.DeveRecusarVersaoNaoSuportadaAntesDaExecucao;
var
  Reply: INextCallResponse;
begin
  Reply := NewNextCallResponse(False);

  Assert.WillRaise(
    procedure
    begin
      FCallComandar.Execute(2, NewNextCallParams, Reply, nil);
    end,
    ENextCallFailure);

  Assert.AreEqual(0, FFakeRunner.Execucoes);
end;

procedure TTestNextCallFiscalSincDados.ComandarDeveExecutarSemSilenciar;
var
  Reply: INextCallResponse;
begin
  Reply := NewNextCallResponse(False);

  FCallComandar.Execute(1, NewNextCallParams, Reply, nil);

  Assert.IsTrue(Reply.Success);
  Assert.AreEqual(1, FFakeRunner.Execucoes);
  Assert.IsFalse(FFakeRunner.UltimoSilenciar);
end;

procedure TTestNextCallFiscalSincDados.ResolverDeveExecutarSilenciosoSemParametros;
var
  Reply: INextCallResponse;
begin
  Reply := NewNextCallResponse(False);

  FCallResolver.Execute(1, nil, Reply, nil);

  Assert.IsTrue(Reply.Success);
  Assert.AreEqual(1, FFakeRunner.Execucoes);
  Assert.IsTrue(FFakeRunner.UltimoSilenciar);
end;

procedure TTestNextCallFiscalSincDados.DeveConverterExcecaoDoRunnerEmFalha;
var
  Reply: INextCallResponse;
begin
  FFakeRunner.Falhar := True;
  FFakeRunner.MensagemFalha := 'Falha simulada.';
  Reply := NewNextCallResponse(False);

  FCallComandar.Execute(1, NewNextCallParams, Reply, nil);

  Assert.IsFalse(Reply.Success);
  Assert.AreEqual('Falha simulada.', string(Reply.Error));
end;

procedure TTestNextCallFiscalSincDados.RunnerComandarSemAtualizacaoDeveExibirAvisoComVersaoAtualizada;
var
  FakeFactory: TFakeSincDadosFactory;
  FakeUi: TFakeSincDadosUi;
  FactoryIntf: ISincronizacaoDadosFiscaisFactory;
  UiIntf: ISincronizacaoDadosFiscaisUi;
  Runner: ISincronizacaoDadosFiscaisRunner;
begin
  FakeFactory := TFakeSincDadosFactory.Create;
  FactoryIntf := FakeFactory;
  FakeFactory.Atualizacao := AtualizacaoCalculadoraModel.CreateNovo(
    enVersaoCompativel, '1.0.0', '1.0.0', 'sha', 'rtc-1.0.0');

  FakeUi := TFakeSincDadosUi.Create;
  UiIntf := FakeUi;

  Runner := TSincronizacaoDadosFiscaisRunner.Create(FactoryIntf, UiIntf);
  Runner.Executar(False);

  Assert.AreEqual('Verificando atualização', FakeUi.TituloObserver);
  Assert.IsTrue(FakeFactory.ObtidosComObserver);
  Assert.AreEqual(1, FakeUi.Avisos.Count);
  Assert.IsTrue(Pos('Sem novas atualizações fiscais', FakeUi.Avisos[0]) > 0);
  Assert.IsTrue(Pos('Banco de dados da calculadora RTC já atualizado: 1.0.0', FakeUi.Avisos[0]) > 0);
  Assert.AreEqual(0, FakeUi.Confirmacoes.Count);
  Assert.IsFalse(FakeUi.ModalExecutado);
end;

procedure TTestNextCallFiscalSincDados.RunnerResolverSemAtualizacaoDeveFicarSilencioso;
var
  FakeFactory: TFakeSincDadosFactory;
  FakeUi: TFakeSincDadosUi;
  FactoryIntf: ISincronizacaoDadosFiscaisFactory;
  UiIntf: ISincronizacaoDadosFiscaisUi;
  Runner: ISincronizacaoDadosFiscaisRunner;
begin
  FakeFactory := TFakeSincDadosFactory.Create;
  FactoryIntf := FakeFactory;
  FakeFactory.Atualizacao := AtualizacaoCalculadoraModel.CreateNovo(
    enVersaoCompativel, '1.0.0', '1.0.0', 'sha', 'rtc-1.0.0');

  FakeUi := TFakeSincDadosUi.Create;
  UiIntf := FakeUi;

  Runner := TSincronizacaoDadosFiscaisRunner.Create(FactoryIntf, UiIntf);
  Runner.Executar(True);

  Assert.AreEqual(0, FakeUi.Avisos.Count);
  Assert.AreEqual(0, FakeUi.Confirmacoes.Count);
  Assert.IsFalse(FakeUi.ModalExecutado);
end;

procedure TTestNextCallFiscalSincDados.RunnerComNovaVersaoERPEArquivosDeveAvisarEConfirmar;
var
  FakeFactory: TFakeSincDadosFactory;
  FakeUi: TFakeSincDadosUi;
  FactoryIntf: ISincronizacaoDadosFiscaisFactory;
  UiIntf: ISincronizacaoDadosFiscaisUi;
  Runner: ISincronizacaoDadosFiscaisRunner;
begin
  FakeFactory := TFakeSincDadosFactory.Create;
  FactoryIntf := FakeFactory;
  FakeFactory.Arquivos := [ArquivoDownload.Create('ibpt-sp.csv', 'https://example/ibpt', 'h1')];
  FakeFactory.Atualizacao := AtualizacaoCalculadoraModel.CreateNovo(
    enNovaVersaoERP, '1.0.0', '2.0.0', '', '');

  FakeUi := TFakeSincDadosUi.Create;
  UiIntf := FakeUi;
  FakeUi.ConfirmarRetorno := True;

  Runner := TSincronizacaoDadosFiscaisRunner.Create(FactoryIntf, UiIntf);
  Runner.Executar(True);

  Assert.AreEqual(1, FakeUi.Avisos.Count);
  Assert.IsTrue(Pos('requer atualização do Sistema', FakeUi.Avisos[0]) > 0);
  Assert.AreEqual(1, FakeUi.Confirmacoes.Count);
  Assert.IsTrue(Pos('Outros Arquivos fiscais: 1 ', FakeUi.Confirmacoes[0]) > 0);
  Assert.IsTrue(FakeUi.ModalExecutado);
  Assert.AreEqual(1, FakeUi.ModalQtdArquivos);
  Assert.IsTrue(FakeUi.ModalEstadoCalculadora = enNovaVersaoERP);
end;

procedure TTestNextCallFiscalSincDados.RunnerComNovaVersaoDisponivelConfirmadaDeveAbrirModal;
var
  FakeFactory: TFakeSincDadosFactory;
  FakeUi: TFakeSincDadosUi;
  FactoryIntf: ISincronizacaoDadosFiscaisFactory;
  UiIntf: ISincronizacaoDadosFiscaisUi;
  Runner: ISincronizacaoDadosFiscaisRunner;
begin
  FakeFactory := TFakeSincDadosFactory.Create;
  FactoryIntf := FakeFactory;
  FakeFactory.Atualizacao := AtualizacaoCalculadoraModel.CreateNovo(
    enNovaVersaoDisponivel, '1.0.0', '1.1.0', 'sha110', 'rtc-1.1.0');

  FakeUi := TFakeSincDadosUi.Create;
  UiIntf := FakeUi;
  FakeUi.ConfirmarRetorno := True;

  Runner := TSincronizacaoDadosFiscaisRunner.Create(FactoryIntf, UiIntf);
  Runner.Executar(False);

  Assert.AreEqual(0, FakeUi.Avisos.Count);
  Assert.AreEqual(1, FakeUi.Confirmacoes.Count);
  Assert.IsTrue(Pos('Dados da calculadora RTC local: 1.0.0', FakeUi.Confirmacoes[0]) > 0);
  Assert.IsTrue(Pos('Dados da calculadora RTC remoto: 1.1.0', FakeUi.Confirmacoes[0]) > 0);
  Assert.IsTrue(FakeUi.ModalExecutado);
  Assert.AreEqual(0, FakeUi.ModalQtdArquivos);
  Assert.IsTrue(FakeUi.ModalEstadoCalculadora = enNovaVersaoDisponivel);
end;

procedure TTestNextCallFiscalSincDados.RunnerComAtualizacaoRecusadaNaoDeveAbrirModal;
var
  FakeFactory: TFakeSincDadosFactory;
  FakeUi: TFakeSincDadosUi;
  FactoryIntf: ISincronizacaoDadosFiscaisFactory;
  UiIntf: ISincronizacaoDadosFiscaisUi;
  Runner: ISincronizacaoDadosFiscaisRunner;
begin
  FakeFactory := TFakeSincDadosFactory.Create;
  FactoryIntf := FakeFactory;
  FakeFactory.Atualizacao := AtualizacaoCalculadoraModel.CreateNovo(
    enNovaVersaoDisponivel, '1.0.0', '1.1.0', 'sha110', 'rtc-1.1.0');

  FakeUi := TFakeSincDadosUi.Create;
  UiIntf := FakeUi;
  FakeUi.ConfirmarRetorno := False;

  Runner := TSincronizacaoDadosFiscaisRunner.Create(FactoryIntf, UiIntf);
  Runner.Executar(False);

  Assert.AreEqual(0, FakeUi.Avisos.Count);
  Assert.AreEqual(1, FakeUi.Confirmacoes.Count);
  Assert.IsFalse(FakeUi.ModalExecutado);
end;

procedure TTestNextCallFiscalSincDados.ErroFatalDoModalDeveRetornarFalhaNaAbi;
var
  FakeFactory: TFakeSincDadosFactory;
  FakeUi: TFakeSincDadosUi;
  FactoryIntf: ISincronizacaoDadosFiscaisFactory;
  UiIntf: ISincronizacaoDadosFiscaisUi;
  Runner: ISincronizacaoDadosFiscaisRunner;
  Call: INextCall;
  Reply: INextCallResponse;
begin
  FakeFactory := TFakeSincDadosFactory.Create;
  FactoryIntf := FakeFactory;
  FakeFactory.Arquivos := [ArquivoDownload.Create('ibpt-sp.csv', 'https://example/ibpt', 'h1')];
  FakeFactory.Atualizacao := AtualizacaoCalculadoraModel.CreateNovo(
    enVersaoCompativel, '1.0.0', '1.0.0', 'sha', 'rtc-1.0.0');

  FakeUi := TFakeSincDadosUi.Create;
  UiIntf := FakeUi;
  FakeUi.ConfirmarRetorno := True;
  FakeUi.FalharModal := True;
  FakeUi.MensagemFalhaModal := 'Falha ao iniciar transacao.';

  Runner := TSincronizacaoDadosFiscaisRunner.Create(FactoryIntf, UiIntf);
  Call := TNextCallFiscalSincDadosComandarAtualizacao.Create(Runner);
  Reply := NewNextCallResponse(False);

  Call.Execute(1, NewNextCallParams, Reply, nil);

  Assert.IsTrue(FakeUi.ModalExecutado);
  Assert.IsFalse(Reply.Success);
  Assert.AreEqual('Falha ao iniciar transacao.', string(Reply.Error));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestNextCallFiscalSincDados);

end.