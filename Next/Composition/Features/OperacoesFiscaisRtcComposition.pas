unit OperacoesFiscaisRtcComposition;

interface

uses
  Winapi.Windows, Vcl.Controls, NextBaseForm, EditorCadastro, Spring.Container;

type
  TOperacoesFiscaisRtcComposition = class
  private
    class function CriarEditorIbsCbs(AParent: TWinControl;
      const AHost: IEditorCadastroHost): TWinControl; static;
    class function CriarEditorIs(AParent: TWinControl;
      const AHost: IEditorCadastroHost): TWinControl; static;
  public
    class procedure Registrar(const AContainer: TContainer); static;
    class function CriarConsulta(AParent: HWND): TfrmNextBase; static;
    class function CriarEditor(const AChave: string; AParent: TWinControl;
      const AHost: IEditorCadastroHost): TWinControl; static;
  end;

implementation

uses
  OperacoesFiscaisRtcForm, LocalPreferences, OperacoesFiscaisRtcQueryDefinition,
  NextDatasetDefinition, OperacoesFiscaisRtcPresenter, OperacoesFiscaisSelecoesBuilder,
  OperacaoFiscalIbsCbsCadastroFrame, OperacoesFiscaisIbsCbsCadastroPresenter,
  AtividadeSimplesSelecaoFrame, AtividadesSimplesSelecoesBuilder, AtividadeSimplesServiceUnit,
  OperacaoFiscalIsCadastroFrame, OperacoesFiscaisIsCadastroPresenter, RegraFiscalDetalhesBuilder,
  SelecaoEntidadeOption, RegraFiscalSelecaoOption, EmpresaOption, AuthorizationService, NextSetup,
  EmpresaOptionsBuilder, ChaveEditorTributo, TipoTributoFiscalEnumUnit,
  ListarOperacoesInternasUseCaseUnit, ListarGruposFiscaisUseCaseUnit,
  ListarGruposFiscaisIsUseCaseUnit, ListarRegrasFiscaisUseCaseUnit,
  ListarRegrasFiscaisIsUseCaseUnit, ListarEmpresasUseCaseUnit,
  SalvarOperacaoFiscalIbsCbsUseCaseUnit, SalvarOperacaoFiscalIsUseCaseUnit,
  ObterOperacaoFiscalIbsCbsPorIdUseCaseUnit, ObterOperacaoFiscalIsPorIdUseCaseUnit,
  RemoverOperacaoFiscalIbsCbsUseCaseUnit, RemoverOperacaoFiscalIsUseCaseUnit,
  ObterRegraFiscalIsPorIdUseCaseUnit, ObterClassificacaoTributariaIsUseCaseUnit,
  ObterRegraFiscalIbsCbsPorIdUseCaseUnit, ResolverRegraFiscalIbsCbsUseCaseUnit,
  ResolverRegraFiscalIsUseCaseUnit, IOperacoesFiscaisIbsCbsRepositoryUnit,
  OperacoesFiscaisIbsCbsRepositoryUnit, IOperacoesFiscaisIsRepositoryUnit,
  OperacoesFiscaisIsRepositoryUnit;

class procedure TOperacoesFiscaisRtcComposition.Registrar(const AContainer: TContainer);
begin
  AContainer.RegisterType<IOperacoesFiscaisIbsCbsRepository,
    OperacoesFiscaisIbsCbsRepository>.AsSingleton;
  AContainer.RegisterType<IOperacoesFiscaisIsRepository, OperacoesFiscaisIsRepository>.AsSingleton;
  AContainer.RegisterType<ObterOperacaoFiscalIbsCbsPorIdUseCase>.AsSingleton;
  AContainer.RegisterType<ObterOperacaoFiscalIsPorIdUseCase>.AsSingleton;
  AContainer.RegisterType<SalvarOperacaoFiscalIsUseCase>.AsSingleton;
  AContainer.RegisterType<RemoverOperacaoFiscalIsUseCase>.AsSingleton;
  AContainer.RegisterType<ListarGruposFiscaisIsUseCase>.AsSingleton;
  AContainer.RegisterType<SalvarOperacaoFiscalIbsCbsUseCase>.AsSingleton;
  AContainer.RegisterType<RemoverOperacaoFiscalIbsCbsUseCase>.AsSingleton;
  AContainer.RegisterType<INextDatasetDefinition<TOperacaoFiscalSelecionada>,
    TOperacoesFiscaisRtcQueryDefinition>.AsTransient;
end;

class function TOperacoesFiscaisRtcComposition.CriarConsulta(AParent: HWND): TfrmNextBase;
var
  View: TfrmOperacoesFiscaisRtc;
  Preferences: ILocalPreferences;
  Definition: INextDatasetDefinition<TOperacaoFiscalSelecionada>;
  Presenter: TOperacoesFiscaisRtcPresenter;
begin
  Preferences := NextSetupInstance.Resolve<ILocalPreferences>;

  View := TfrmOperacoesFiscaisRtc.CreateParented(AParent);
  try
    // A definicao e transiente: cada tela resolve a propria instancia e a compartilha com o apresentador.
    Definition := NextSetupInstance.Resolve<INextDatasetDefinition<TOperacaoFiscalSelecionada>>;

    Presenter := TOperacoesFiscaisRtcPresenter.Create(View, Definition,
      NextSetupInstance.Resolve<IAuthorizationService>,
      NextSetupInstance.Resolve<ObterOperacaoFiscalIbsCbsPorIdUseCase>,
      NextSetupInstance.Resolve<RemoverOperacaoFiscalIbsCbsUseCase>,
      NextSetupInstance.Resolve<ObterOperacaoFiscalIsPorIdUseCase>,
      NextSetupInstance.Resolve<RemoverOperacaoFiscalIsUseCase>);
    try
      // A tela so assume a posse do apresentador no fim de ConfigurarTela; uma falha anterior mantem a posse aqui.
      View.ConfigurarTela(Definition, Presenter, Preferences, TOperacoesFiscaisRtcComposition.CriarEditor);
    except
      Presenter.Free;
      raise;
    end;

    Result := View;
  except
    View.Free;
    raise;
  end;
end;

class function TOperacoesFiscaisRtcComposition.CriarEditor(const AChave: string; AParent: TWinControl;
  const AHost: IEditorCadastroHost): TWinControl;
var
  Tributo: TipoTributoFiscalEnum;
  Id: string;
begin
  // A chave escolhe o editor pelo tributo; uma chave invalida interrompe a montagem da aba.
  LerChaveEditor(AChave, Tributo, Id);

  if Tributo = tfIS then
    Result := CriarEditorIs(AParent, AHost)
  else
    Result := CriarEditorIbsCbs(AParent, AHost);
end;

class function TOperacoesFiscaisRtcComposition.CriarEditorIbsCbs(AParent: TWinControl;
  const AHost: IEditorCadastroHost): TWinControl;
var
  Frame: TfrmOperacaoFiscalIbsCbsCadastroFrame;
  Presenter: TOperacoesFiscaisIbsCbsCadastroPresenter;
  CarregarOperacaoInterna: TCarregarSelecaoEntidade;
  CarregarGrupoFiscal: TCarregarSelecaoEntidade;
  CarregarRegraFiscal: TCarregarRegraFiscalSelecao;
  CarregarEmpresas: TCarregarOpcoesEmpresas;
begin
  CarregarOperacaoInterna := CriarCarregadorOperacoesInternas(
    NextSetupInstance.Resolve<ListarOperacoesInternasUseCase>);
  CarregarGrupoFiscal := CriarCarregadorGruposFiscais(
    NextSetupInstance.Resolve<IListarAtualeTodosGruposFiscaisUseCase>);
  CarregarRegraFiscal := CriarCarregadorRegrasFiscais(NextSetupInstance.Resolve<ListarRegrasFiscaisUseCase>);
  CarregarEmpresas := CriarCarregadorEmpresas(NextSetupInstance.Resolve<ListarEmpresasUseCase>,
    NextSetupInstance.SessionContext);

  Frame := TfrmOperacaoFiscalIbsCbsCadastroFrame.Create(AParent, AHost);
  try
    // Somente o Grupo Fiscal aceita a opcao vazia, que representa o vinculo nulo no rascunho.
    Frame.fraOperacaoInterna.ConfigurarCarregamento(CarregarOperacaoInterna, False);
    Frame.fraGrupoFiscal.ConfigurarCarregamento(CarregarGrupoFiscal, True);
    Frame.fraRegraFiscal.ConfigurarCarregamento(CarregarRegraFiscal);
    Frame.fraEmpresas.ConfigurarCarregamento(CarregarEmpresas);
    Frame.fraAtividadeSimples.ConfigurarCarregamento(
      CriarCarregadorAtividadesSimples(
        NextSetupInstance.Resolve<IAtividadeSimplesService>,
        NextSetupInstance.Resolve<ObterRegraFiscalIbsCbsPorIdUseCase>));

    Presenter := TOperacoesFiscaisIbsCbsCadastroPresenter.Create(Frame,
      NextSetupInstance.Resolve<IAuthorizationService>,
      NextSetupInstance.Resolve<SalvarOperacaoFiscalIbsCbsUseCase>,
      NextSetupInstance.Resolve<ResolverRegraFiscalIbsCbsUseCase>);
    Frame.ConfigurarPresenter(Presenter);
    Result := Frame;
  except
    Frame.Free;
    raise;
  end;
end;

class function TOperacoesFiscaisRtcComposition.CriarEditorIs(AParent: TWinControl;
  const AHost: IEditorCadastroHost): TWinControl;
var
  Frame: TfrmOperacaoFiscalIsCadastroFrame;
  Presenter: TOperacoesFiscaisIsCadastroPresenter;
  CarregarOperacaoInterna: TCarregarSelecaoEntidade;
  CarregarGrupoFiscal: TCarregarSelecaoEntidade;
  CarregarRegraFiscal: TCarregarRegraFiscalSelecao;
  CarregarEmpresas: TCarregarOpcoesEmpresas;
  ConsultarDetalhesRegraFiscal: TConsultarDetalhesRegraFiscal;
begin
  CarregarOperacaoInterna := CriarCarregadorOperacoesInternas(
    NextSetupInstance.Resolve<ListarOperacoesInternasUseCase>);
  CarregarGrupoFiscal := CriarCarregadorGruposFiscaisIs(
    NextSetupInstance.Resolve<ListarGruposFiscaisIsUseCase>);
  CarregarRegraFiscal := CriarCarregadorRegrasFiscaisIs(
    NextSetupInstance.Resolve<ListarRegrasFiscaisIsUseCase>);
  CarregarEmpresas := CriarCarregadorEmpresas(NextSetupInstance.Resolve<ListarEmpresasUseCase>,
    NextSetupInstance.SessionContext);
  ConsultarDetalhesRegraFiscal := CriarConsultaDetalhesRegraFiscalIs(
    NextSetupInstance.Resolve<ObterRegraFiscalIsPorIdUseCase>,
    NextSetupInstance.Resolve<ObterClassificacaoTributariaIsUseCase>);

  Frame := TfrmOperacaoFiscalIsCadastroFrame.Create(AParent, AHost);
  try
    // Somente o Grupo Fiscal aceita a opcao vazia, que representa a operacao padrao no rascunho.
    Frame.fraOperacaoInterna.ConfigurarCarregamento(CarregarOperacaoInterna, False);
    Frame.fraGrupoFiscal.ConfigurarCarregamento(CarregarGrupoFiscal, True);
    Frame.fraRegraFiscal.ConfigurarCarregamento(CarregarRegraFiscal);
    Frame.fraRegraFiscal.ConfigurarDetalhes(ConsultarDetalhesRegraFiscal);
    Frame.fraEmpresas.ConfigurarCarregamento(CarregarEmpresas);

    Presenter := TOperacoesFiscaisIsCadastroPresenter.Create(Frame,
      NextSetupInstance.Resolve<IAuthorizationService>,
      NextSetupInstance.Resolve<SalvarOperacaoFiscalIsUseCase>,
      NextSetupInstance.Resolve<ResolverRegraFiscalIsUseCase>);
    Frame.ConfigurarPresenter(Presenter);
    Result := Frame;
  except
    Frame.Free;
    raise;
  end;
end;

end.
