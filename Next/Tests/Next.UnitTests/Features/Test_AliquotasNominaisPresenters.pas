unit Test_AliquotasNominaisPresenters;

interface

uses
  System.SysUtils, Data.DB, DUnitX.TestFramework,
  AuthorizationService, AliquotasNominaisView, AliquotasNominaisCadastroView,
  AliquotasNominaisQueryDefinition, AliquotasNominaisPresenter,
  AliquotasNominaisCadastroPresenter, NextDatasetDefinition, DatasetResultOperations,
  GridColumnDefinition, FilterDefinition, FilterCriterion, DatasetColumnLayout,
  ColumnLayoutPreferences, AliquotaNominalEtdUnit, AliquotaNominalTypesUnit,
  TipoTributoEnumUnit, ValidationEntityOutputUnit, IExecutorSincronizacaoUnit,
  SincronizacaoTypesUnit, ObterAliquotaNominalPorIdUseCaseUnit, SalvarAliquotaNominalUseCaseUnit,
  ExcluirAliquotaNominalUseCaseUnit, RevisarAliquotaNominalUseCaseUnit;

type
  TChamadaProcesso = record
    Processo: string;
    Acao: TAuthorizationAction;
    Chave: string;
  end;

  TAutorizacaoAliquotaSpy = class(TInterfacedObject, IAuthorizationService)
  public
    ProcessoNegado: string;
    Autorizacoes: TArray<TChamadaProcesso>;
    Sucessos: TArray<TChamadaProcesso>;
    Falhas: TArray<TChamadaProcesso>;
    function Authorize(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable: string): TAuthorizationResult; overload;
    function Authorize(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable, ABusinessKey: string): TAuthorizationResult; overload;
    procedure RecordSuccess(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable, ABusinessKey: string; const AMessage: string = '');
    procedure RecordFailure(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable, ABusinessKey: string; const AMessage: string = '');
    procedure RecordMessage(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable, ABusinessKey, AMessage: string);
    procedure SetComunicator(AComunicator: IAuthorizationComunicator);
  end;

  TAliquotasViewSpy = class(TInterfacedObject, IAliquotasNominaisView)
  public
    AbaInclusaoAberta: Boolean;
    AbaEdicaoAberta: Boolean;
    RespostaPergunta: Boolean;
    InclusoesAbertas: Integer;
    IdAbertoNaEdicao: string;
    Informacao: string;
    Aviso: string;
    Erro: string;
    Esperas: Integer;
    EsperasEncerradas: Integer;
    procedure ShowInformation(const AMessage: string);
    procedure ShowWarning(const AMessage: string);
    procedure ShowError(const AMessage: string);
    function ShowDangerQuestion(const AMessage: string): Boolean;
    function ShowQuestion(const AMessage: string): Boolean;
    procedure StartWaiting(const AMensagem: string = '');
    procedure LogWaiting(const AMensagem: string);
    procedure EndWaiting;
    function AtivarEdicao(const AChave: string): Boolean;
    function AtivarInclusao(const AChave: string = '@inclusao'): Boolean;
    function AbrirInclusao: Boolean;
    function AbrirEdicao(const AId, ATitulo: string): Boolean;
  end;

  TAliquotasCadastroViewSpy = class(TInterfacedObject, IAliquotasNominaisCadastroView)
  public
    RascunhosRecebidos: Integer;
    OrigemRecebida: OrigemAliquotaNominalEnum;
    ErrosDeValidacao: Integer;
    Aviso: string;
    Erro: string;
    procedure ShowInformation(const AMessage: string);
    procedure ShowWarning(const AMessage: string);
    procedure ShowError(const AMessage: string);
    function ShowDangerQuestion(const AMessage: string): Boolean;
    function ShowQuestion(const AMessage: string): Boolean;
    procedure StartWaiting(const AMensagem: string = '');
    procedure LogWaiting(const AMensagem: string);
    procedure EndWaiting;
    procedure ShowValidation(const AValidacao: ValidationEntityOutput);
    function CarregarRascunho(const AEntidade: AliquotaNominalEtd): Boolean;
  end;

  TAliquotasDatasetStub = class(TInterfacedObject, INextDatasetDefinition<TAliquotaNominalSelecionada>)
  public
    Selecionada: TAliquotaNominalSelecionada;
    function GetResultOperation(): IDataSetResultOperations;
    function GetColumnsDef: TGridColumnDefinitions;
    function GetFiltersDef(): TFilterDefinition;
    function GetDatasetId: string;
    function GetDataSet: TDataSet;
    procedure Search(const ACriteria: TFilterCriteria);
    procedure Refresh;
    procedure Clear;
    function LoadColumnLayout: TDatasetColumnLayout;
    procedure SaveColumnLayout(const AEntries: TColumnLayoutEntries);
    procedure ResetColumnLayout;
    function TryGetSelected(out ASelected: TAliquotaNominalSelecionada): Boolean;
  end;

  TExcluirAliquotaStub = class(TInterfacedObject, IExcluirAliquotaNominalUseCase)
  public
    IdExcluido: string;
    procedure Executar(const AId: string);
  end;

  TRevisarAliquotaStub = class(TInterfacedObject, IRevisarAliquotaNominalUseCase)
  public
    IdRevisado: string;
    procedure Executar(const AId: string; ADataHoraAtual: TDateTime = 0);
  end;

  TSincronizadorStub = class(TInterfacedObject, IExecutorSincronizacao)
  public
    Execucoes: Integer;
    Modo: TModoSincronizacao;
    Resultado: TResultadoSincronizacao;
    function Executar(const AModo: TModoSincronizacao): TResultadoSincronizacao;
  end;

  TObterAliquotaStub = class(TInterfacedObject, IObterAliquotaNominalPorIdUseCase)
  public
    Existe: Boolean;
    Origem: OrigemAliquotaNominalEnum;
    function Executar(const AId: string): AliquotaNominalEtd;
  end;

  TSalvarAliquotaStub = class(TInterfacedObject, ISalvarAliquotaNominalUseCase)
  public
    Valido: Boolean;
    Execucoes: Integer;
    function Executar(const AEntidade: AliquotaNominalEtd;
      ADataHoraAtual: TDateTime = 0): TSalvarAliquotaNominalOutput;
  end;

  [TestFixture]
  TTestAliquotasNominaisPresenters = class
  private
    FAutorizacao: TAutorizacaoAliquotaSpy;
    FAutorizacaoIntf: IAuthorizationService;
    FView: TAliquotasViewSpy;
    FViewIntf: IAliquotasNominaisView;
    FDataset: TAliquotasDatasetStub;
    FDatasetIntf: INextDatasetDefinition<TAliquotaNominalSelecionada>;
    FExcluir: TExcluirAliquotaStub;
    FExcluirIntf: IExcluirAliquotaNominalUseCase;
    FRevisar: TRevisarAliquotaStub;
    FRevisarIntf: IRevisarAliquotaNominalUseCase;
    FSincronizador: TSincronizadorStub;
    FSincronizadorIntf: IExecutorSincronizacao;
    FCadView: TAliquotasCadastroViewSpy;
    FCadViewIntf: IAliquotasNominaisCadastroView;
    FObter: TObterAliquotaStub;
    FObterIntf: IObterAliquotaNominalPorIdUseCase;
    FSalvar: TSalvarAliquotaStub;
    FSalvarIntf: ISalvarAliquotaNominalUseCase;
    FPresenter: TAliquotasNominaisPresenter;
    FCadastro: TAliquotasNominaisCadastroPresenter;
    procedure SelecionarRegistro(AOrigem: OrigemAliquotaNominalEnum);
    procedure ConferirAutorizacao(const AProcesso: string; AAcao: TAuthorizationAction;
      const AChave: string);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure PesquisaUsaProcessoDeConsulta;
    [Test]
    procedure InclusaoAutorizaEReutilizaAbaAberta;
    [Test]
    procedure EdicaoDeRegistroDoUsuarioAutorizaEAbreAba;
    [Test]
    procedure RegistroDaApiNaoPodeSerAlteradoExcluidoNemRevisado;
    [Test]
    procedure ExclusaoConfirmadaAutorizaExecutaEAudita;
    [Test]
    procedure ExclusaoRecusadaOuNegadaNaoExecuta;
    [Test]
    procedure RevisaoAutorizaExecutaEAudita;
    [Test]
    procedure SincronizacaoEDiretaSemSelecaoEInformaResultado;
    [Test]
    procedure SincronizacaoNegadaNaoExecuta;
    [Test]
    procedure SincronizacaoComFalhaOuConcorrenciaNaoAuditaSucesso;
    [Test]
    procedure InclusaoEntregaRascunhoDoUsuario;
    [Test]
    procedure AlteracaoRecusaRegistroDaApiOuInexistente;
    [Test]
    procedure GravacaoApresentaValidacaoOuAuditaSucesso;
  end;

implementation

uses
  AliquotasNominaisProcessos;

const
  IdRegistro = 'registro-1';

{ TAutorizacaoAliquotaSpy }

procedure Registrar(var ALista: TArray<TChamadaProcesso>; const AProcesso: string;
  AAcao: TAuthorizationAction; const AChave: string);
var
  Chamada: TChamadaProcesso;
begin
  Chamada.Processo := AProcesso;
  Chamada.Acao := AAcao;
  Chamada.Chave := AChave;
  ALista := ALista + [Chamada];
end;

function TAutorizacaoAliquotaSpy.Authorize(const AProcessCode: string; AAction: TAuthorizationAction;
  const ATable: string): TAuthorizationResult;
begin
  Result := Authorize(AProcessCode, AAction, ATable, '');
end;

function TAutorizacaoAliquotaSpy.Authorize(const AProcessCode: string; AAction: TAuthorizationAction;
  const ATable, ABusinessKey: string): TAuthorizationResult;
begin
  Registrar(Autorizacoes, AProcessCode, AAction, ABusinessKey);

  if SameText(ProcessoNegado, AProcessCode) then
    Result.Outcome := aoDenied
  else
    Result.Outcome := aoAllowed;
end;

procedure TAutorizacaoAliquotaSpy.RecordSuccess(const AProcessCode: string;
  AAction: TAuthorizationAction; const ATable, ABusinessKey, AMessage: string);
begin
  Registrar(Sucessos, AProcessCode, AAction, ABusinessKey);
end;

procedure TAutorizacaoAliquotaSpy.RecordFailure(const AProcessCode: string;
  AAction: TAuthorizationAction; const ATable, ABusinessKey, AMessage: string);
begin
  Registrar(Falhas, AProcessCode, AAction, ABusinessKey);
end;

procedure TAutorizacaoAliquotaSpy.RecordMessage(const AProcessCode: string;
  AAction: TAuthorizationAction; const ATable, ABusinessKey, AMessage: string);
begin
end;

procedure TAutorizacaoAliquotaSpy.SetComunicator(AComunicator: IAuthorizationComunicator);
begin
end;

{ TAliquotasViewSpy }

procedure TAliquotasViewSpy.ShowInformation(const AMessage: string);
begin
  Informacao := AMessage;
end;

procedure TAliquotasViewSpy.ShowWarning(const AMessage: string);
begin
  Aviso := AMessage;
end;

procedure TAliquotasViewSpy.ShowError(const AMessage: string);
begin
  Erro := AMessage;
end;

function TAliquotasViewSpy.ShowDangerQuestion(const AMessage: string): Boolean;
begin
  Result := RespostaPergunta;
end;

function TAliquotasViewSpy.ShowQuestion(const AMessage: string): Boolean;
begin
  Result := RespostaPergunta;
end;

procedure TAliquotasViewSpy.StartWaiting(const AMensagem: string);
begin
  Inc(Esperas);
end;

procedure TAliquotasViewSpy.LogWaiting(const AMensagem: string);
begin
end;

procedure TAliquotasViewSpy.EndWaiting;
begin
  Inc(EsperasEncerradas);
end;

function TAliquotasViewSpy.AtivarEdicao(const AChave: string): Boolean;
begin
  Result := AbaEdicaoAberta;
end;

function TAliquotasViewSpy.AtivarInclusao(const AChave: string): Boolean;
begin
  Result := AbaInclusaoAberta;
end;

function TAliquotasViewSpy.AbrirInclusao: Boolean;
begin
  Inc(InclusoesAbertas);
  Result := True;
end;

function TAliquotasViewSpy.AbrirEdicao(const AId, ATitulo: string): Boolean;
begin
  IdAbertoNaEdicao := AId;
  Result := True;
end;

{ TAliquotasCadastroViewSpy }

procedure TAliquotasCadastroViewSpy.ShowInformation(const AMessage: string);
begin
end;

procedure TAliquotasCadastroViewSpy.ShowWarning(const AMessage: string);
begin
  Aviso := AMessage;
end;

procedure TAliquotasCadastroViewSpy.ShowError(const AMessage: string);
begin
  Erro := AMessage;
end;

function TAliquotasCadastroViewSpy.ShowDangerQuestion(const AMessage: string): Boolean;
begin
  Result := True;
end;

function TAliquotasCadastroViewSpy.ShowQuestion(const AMessage: string): Boolean;
begin
  Result := True;
end;

procedure TAliquotasCadastroViewSpy.StartWaiting(const AMensagem: string);
begin
end;

procedure TAliquotasCadastroViewSpy.LogWaiting(const AMensagem: string);
begin
end;

procedure TAliquotasCadastroViewSpy.EndWaiting;
begin
end;

procedure TAliquotasCadastroViewSpy.ShowValidation(const AValidacao: ValidationEntityOutput);
begin
  ErrosDeValidacao := Length(AValidacao.Validations);
end;

function TAliquotasCadastroViewSpy.CarregarRascunho(const AEntidade: AliquotaNominalEtd): Boolean;
begin
  Inc(RascunhosRecebidos);
  OrigemRecebida := AEntidade.Origem;
  Result := True;
end;

{ TAliquotasDatasetStub }

function TAliquotasDatasetStub.GetResultOperation(): IDataSetResultOperations;
begin
  Result := nil;
end;

function TAliquotasDatasetStub.GetColumnsDef: TGridColumnDefinitions;
begin
  Result := nil;
end;

function TAliquotasDatasetStub.GetFiltersDef(): TFilterDefinition;
begin
  Result := Default(TFilterDefinition);
end;

function TAliquotasDatasetStub.GetDatasetId: string;
begin
  Result := 'aliquotas.nominais.ibscbs';
end;

function TAliquotasDatasetStub.GetDataSet: TDataSet;
begin
  Result := nil;
end;

procedure TAliquotasDatasetStub.Search(const ACriteria: TFilterCriteria);
begin
end;

procedure TAliquotasDatasetStub.Refresh;
begin
end;

procedure TAliquotasDatasetStub.Clear;
begin
end;

function TAliquotasDatasetStub.LoadColumnLayout: TDatasetColumnLayout;
begin
  Result := Default(TDatasetColumnLayout);
end;

procedure TAliquotasDatasetStub.SaveColumnLayout(const AEntries: TColumnLayoutEntries);
begin
end;

procedure TAliquotasDatasetStub.ResetColumnLayout;
begin
end;

function TAliquotasDatasetStub.TryGetSelected(out ASelected: TAliquotaNominalSelecionada): Boolean;
begin
  Result := Selecionada.Id <> '';
  ASelected := Selecionada;
end;

{ Stubs dos casos de uso }

procedure TExcluirAliquotaStub.Executar(const AId: string);
begin
  IdExcluido := AId;
end;

procedure TRevisarAliquotaStub.Executar(const AId: string; ADataHoraAtual: TDateTime);
begin
  IdRevisado := AId;
end;

function TSincronizadorStub.Executar(const AModo: TModoSincronizacao): TResultadoSincronizacao;
begin
  Inc(Execucoes);
  Modo := AModo;
  Result := Resultado;
end;

function TObterAliquotaStub.Executar(const AId: string): AliquotaNominalEtd;
begin
  Result := nil;
  if not Existe then
    Exit;

  Result := AliquotaNominalEtd.Create;
  Result.Id := AId;
  Result.Origem := Origem;
end;

function TSalvarAliquotaStub.Executar(const AEntidade: AliquotaNominalEtd;
  ADataHoraAtual: TDateTime): TSalvarAliquotaNominalOutput;
var
  Validacao: ValidationEntityOutput;
begin
  Inc(Execucoes);
  Validacao := ValidationEntityOutput.Create;

  if Valido then
    Exit(TSalvarAliquotaNominalOutput.Sucesso(IdRegistro, Validacao));

  Validacao.Add('FonteOficial', 'Informe a fonte oficial.');
  Result := TSalvarAliquotaNominalOutput.Invalido(Validacao);
end;

{ TTestAliquotasNominaisPresenters }

procedure TTestAliquotasNominaisPresenters.Setup;
begin
  FAutorizacao := TAutorizacaoAliquotaSpy.Create;
  FAutorizacaoIntf := FAutorizacao;
  FView := TAliquotasViewSpy.Create;
  FViewIntf := FView;
  FDataset := TAliquotasDatasetStub.Create;
  FDatasetIntf := FDataset;
  FExcluir := TExcluirAliquotaStub.Create;
  FExcluirIntf := FExcluir;
  FRevisar := TRevisarAliquotaStub.Create;
  FRevisarIntf := FRevisar;
  FSincronizador := TSincronizadorStub.Create;
  FSincronizadorIntf := FSincronizador;
  FCadView := TAliquotasCadastroViewSpy.Create;
  FCadViewIntf := FCadView;
  FObter := TObterAliquotaStub.Create;
  FObterIntf := FObter;
  FSalvar := TSalvarAliquotaStub.Create;
  FSalvarIntf := FSalvar;

  FPresenter := TAliquotasNominaisPresenter.Create(FViewIntf, FDatasetIntf, FAutorizacaoIntf,
    FExcluirIntf, FRevisarIntf, FSincronizadorIntf);
  FCadastro := TAliquotasNominaisCadastroPresenter.Create(FCadViewIntf, FAutorizacaoIntf,
    FObterIntf, FSalvarIntf);
end;

procedure TTestAliquotasNominaisPresenters.TearDown;
begin
  FreeAndNil(FPresenter);
  FreeAndNil(FCadastro);
  FViewIntf := nil;
  FDatasetIntf := nil;
  FExcluirIntf := nil;
  FRevisarIntf := nil;
  FSincronizadorIntf := nil;
  FCadViewIntf := nil;
  FObterIntf := nil;
  FSalvarIntf := nil;
  FAutorizacaoIntf := nil;
end;

procedure TTestAliquotasNominaisPresenters.SelecionarRegistro(AOrigem: OrigemAliquotaNominalEnum);
begin
  FDataset.Selecionada := Default(TAliquotaNominalSelecionada);
  FDataset.Selecionada.Id := IdRegistro;
  FDataset.Selecionada.Origem := AOrigem;
  FDataset.Selecionada.TipoTributo := tbtCBS;
  FDataset.Selecionada.TipoAliquota := tanReferencia;
  FDataset.Selecionada.Uf := 'Nacional';
end;

procedure TTestAliquotasNominaisPresenters.ConferirAutorizacao(const AProcesso: string;
  AAcao: TAuthorizationAction; const AChave: string);
begin
  Assert.AreEqual(1, Integer(Length(FAutorizacao.Autorizacoes)), 'quantidade de autorizações');
  Assert.AreEqual(AProcesso, FAutorizacao.Autorizacoes[0].Processo);
  Assert.AreEqual(Ord(AAcao), Ord(FAutorizacao.Autorizacoes[0].Acao), 'ação autorizada');
  Assert.AreEqual(AChave, FAutorizacao.Autorizacoes[0].Chave);
end;

procedure TTestAliquotasNominaisPresenters.PesquisaUsaProcessoDeConsulta;
begin
  Assert.IsTrue(FPresenter.AutorizarPesquisa);
  ConferirAutorizacao(ProcessoConsultarAliquotaNominal, aaVisualizar, '');
end;

procedure TTestAliquotasNominaisPresenters.InclusaoAutorizaEReutilizaAbaAberta;
begin
  Assert.IsTrue(FPresenter.SolicitarInclusao);
  ConferirAutorizacao(ProcessoIncluirAliquotaNominal, aaInserir, '');
  Assert.AreEqual(1, FView.InclusoesAbertas);

  FView.AbaInclusaoAberta := True;
  Assert.IsTrue(FPresenter.SolicitarInclusao);
  Assert.AreEqual(1, Integer(Length(FAutorizacao.Autorizacoes)));
  Assert.AreEqual(1, FView.InclusoesAbertas);
end;

procedure TTestAliquotasNominaisPresenters.EdicaoDeRegistroDoUsuarioAutorizaEAbreAba;
begin
  SelecionarRegistro(oanUsuario);

  Assert.IsTrue(FPresenter.SolicitarEdicao);
  ConferirAutorizacao(ProcessoAlterarAliquotaNominal, aaAlterar, IdRegistro);
  Assert.AreEqual(IdRegistro, FView.IdAbertoNaEdicao);
end;

procedure TTestAliquotasNominaisPresenters.RegistroDaApiNaoPodeSerAlteradoExcluidoNemRevisado;
begin
  SelecionarRegistro(oanApi);
  FView.RespostaPergunta := True;

  Assert.IsFalse(FPresenter.SolicitarEdicao);
  Assert.AreEqual(AliquotaNominalApiNaoAlteravelMessage, FView.Aviso);
  Assert.IsFalse(FPresenter.Excluir);
  Assert.AreEqual(AliquotaNominalApiNaoExcluivelMessage, FView.Aviso);
  Assert.IsFalse(FPresenter.Revisar);
  Assert.AreEqual(AliquotaNominalApiNaoRevisavelMessage, FView.Aviso);

  Assert.AreEqual(0, Integer(Length(FAutorizacao.Autorizacoes)));
  Assert.AreEqual('', FView.IdAbertoNaEdicao);
  Assert.AreEqual('', FExcluir.IdExcluido);
  Assert.AreEqual('', FRevisar.IdRevisado);
end;

procedure TTestAliquotasNominaisPresenters.ExclusaoConfirmadaAutorizaExecutaEAudita;
begin
  SelecionarRegistro(oanUsuario);
  FView.RespostaPergunta := True;

  Assert.IsTrue(FPresenter.Excluir);
  ConferirAutorizacao(ProcessoExcluirAliquotaNominal, aaExcluir, IdRegistro);
  Assert.AreEqual(IdRegistro, FExcluir.IdExcluido);
  Assert.AreEqual(1, Integer(Length(FAutorizacao.Sucessos)));
  Assert.AreEqual(ProcessoExcluirAliquotaNominal, FAutorizacao.Sucessos[0].Processo);
end;

procedure TTestAliquotasNominaisPresenters.ExclusaoRecusadaOuNegadaNaoExecuta;
begin
  SelecionarRegistro(oanUsuario);
  FView.RespostaPergunta := False;
  Assert.IsFalse(FPresenter.Excluir);
  Assert.AreEqual(0, Integer(Length(FAutorizacao.Autorizacoes)));

  FView.RespostaPergunta := True;
  FAutorizacao.ProcessoNegado := ProcessoExcluirAliquotaNominal;
  Assert.IsFalse(FPresenter.Excluir);

  Assert.AreEqual('', FExcluir.IdExcluido);
  Assert.AreEqual(0, Integer(Length(FAutorizacao.Sucessos)));
end;

procedure TTestAliquotasNominaisPresenters.RevisaoAutorizaExecutaEAudita;
begin
  SelecionarRegistro(oanUsuario);
  FView.RespostaPergunta := True;

  Assert.IsTrue(FPresenter.Revisar);
  ConferirAutorizacao(ProcessoRevisarAliquotaNominal, aaValidar, IdRegistro);
  Assert.AreEqual(IdRegistro, FRevisar.IdRevisado);
  Assert.AreEqual(1, Integer(Length(FAutorizacao.Sucessos)));
  Assert.AreEqual(ProcessoRevisarAliquotaNominal, FAutorizacao.Sucessos[0].Processo);
end;

procedure TTestAliquotasNominaisPresenters.SincronizacaoEDiretaSemSelecaoEInformaResultado;
begin
  FSincronizador.Resultado := TResultadoSincronizacao.Sincronizado(3, 2, Now);

  Assert.IsTrue(FPresenter.Sincronizar);

  ConferirAutorizacao(ProcessoSincronizarAliquotaNominal, aaValidar, '');
  Assert.AreEqual(1, FSincronizador.Execucoes);
  Assert.AreEqual(Ord(msDireto), Ord(FSincronizador.Modo));
  Assert.AreEqual(1, FView.Esperas);
  Assert.AreEqual(1, FView.EsperasEncerradas);
  Assert.Contains(FView.Informacao, '3');
  Assert.AreEqual(1, Integer(Length(FAutorizacao.Sucessos)));
end;

procedure TTestAliquotasNominaisPresenters.SincronizacaoNegadaNaoExecuta;
begin
  FAutorizacao.ProcessoNegado := ProcessoSincronizarAliquotaNominal;

  Assert.IsFalse(FPresenter.Sincronizar);
  Assert.AreEqual(0, FSincronizador.Execucoes);
  Assert.AreEqual(0, FView.Esperas);
end;

procedure TTestAliquotasNominaisPresenters.SincronizacaoComFalhaOuConcorrenciaNaoAuditaSucesso;
begin
  FSincronizador.Resultado := TResultadoSincronizacao.Falha('Fonte indisponível.');
  Assert.IsTrue(FPresenter.Sincronizar);
  Assert.Contains(FView.Erro, 'Fonte indisponível.');
  Assert.AreEqual(1, Integer(Length(FAutorizacao.Falhas)));

  FSincronizador.Resultado := TResultadoSincronizacao.NaoExecutado(trsOutraInstancia,
    'Outra instancia esta sincronizando.');
  Assert.IsTrue(FPresenter.Sincronizar);
  Assert.Contains(FView.Aviso, 'Outra estação');

  Assert.AreEqual(0, Integer(Length(FAutorizacao.Sucessos)));
  Assert.AreEqual(FView.Esperas, FView.EsperasEncerradas);
end;

procedure TTestAliquotasNominaisPresenters.InclusaoEntregaRascunhoDoUsuario;
begin
  Assert.IsTrue(FCadastro.PrepararInclusao);
  Assert.AreEqual(1, FCadView.RascunhosRecebidos);
  Assert.AreEqual(Ord(oanUsuario), Ord(FCadView.OrigemRecebida));
end;

procedure TTestAliquotasNominaisPresenters.AlteracaoRecusaRegistroDaApiOuInexistente;
begin
  FObter.Existe := False;
  Assert.IsFalse(FCadastro.PrepararAlteracao(IdRegistro));
  Assert.AreEqual(AliquotaNominalIndisponivelMessage, FCadView.Aviso);

  FObter.Existe := True;
  FObter.Origem := oanApi;
  Assert.IsFalse(FCadastro.PrepararAlteracao(IdRegistro));
  Assert.AreEqual(AliquotaNominalApiNaoAlteravelMessage, FCadView.Aviso);
  Assert.AreEqual(0, FCadView.RascunhosRecebidos);

  FObter.Origem := oanUsuario;
  Assert.IsTrue(FCadastro.PrepararAlteracao(IdRegistro));
  Assert.AreEqual(1, FCadView.RascunhosRecebidos);
end;

procedure TTestAliquotasNominaisPresenters.GravacaoApresentaValidacaoOuAuditaSucesso;
var
  Rascunho: AliquotaNominalEtd;
begin
  Rascunho := AliquotaNominalEtd.Create;
  try
    FSalvar.Valido := False;
    Assert.IsFalse(FCadastro.Salvar(Rascunho));
    Assert.AreEqual(1, FCadView.ErrosDeValidacao);
    Assert.AreEqual(0, Integer(Length(FAutorizacao.Sucessos)));

    FSalvar.Valido := True;
    Assert.IsTrue(FCadastro.Salvar(Rascunho));
    Assert.AreEqual(1, Integer(Length(FAutorizacao.Sucessos)));
    Assert.AreEqual(ProcessoSalvarAliquotaNominal, FAutorizacao.Sucessos[0].Processo);
    Assert.AreEqual(IdRegistro, FAutorizacao.Sucessos[0].Chave);

    FAutorizacao.ProcessoNegado := ProcessoSalvarAliquotaNominal;
    Assert.IsFalse(FCadastro.Salvar(Rascunho));
    Assert.AreEqual(2, FSalvar.Execucoes);
  finally
    Rascunho.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestAliquotasNominaisPresenters);

end.
