unit RegrasFiscaisRtcComposition;

interface

uses
  Winapi.Windows, Vcl.Controls, NextBaseForm, EditorCadastro, Spring.Container;

type
  TRegrasFiscaisRtcComposition = class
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
  RegrasFiscaisRtcForm, LocalPreferences, RegrasFiscaisRtcQueryDefinition, NextDatasetDefinition,
  RegrasFiscaisRtcPresenter, AuthorizationService, NextSetup,
  ObterRegraFiscalIbsCbsPorIdUseCaseUnit, RemoverRegraFiscalIbsCbsUseCaseUnit,
  ObterRegraFiscalIsPorIdUseCaseUnit, RemoverRegraFiscalIsUseCaseUnit,
  RegraFiscalIbsCbsCadastroFrame, RegraFiscalIbsCbsCadastroPresenter, RegraFiscalIsCadastroFrame,
  RegraFiscalIsCadastroPresenter, ClassificacaoTributariaSelecoesBuilder,
  RegraFiscalDetalhesBuilder, SalvarRegraFiscalIbsCbsUseCaseUnit, SalvarRegraFiscalIsUseCaseUnit,
  ListarClassificacoesTributariasUseCaseUnit, ObterTratamentoClassificacaoUseCaseUnit,
  ObterClassificacaoTributariaIbsCbsUseCaseUnit, ObterClassificacaoTributariaIsUseCaseUnit,
  ObterPercentualDeReducaoUseCaseUnit, ClassificacaoTributariaSelecaoOption,
  RegraFiscalSelecaoOption, EmpresaOption, OperacoesFiscaisSelecoesBuilder, EmpresaOptionsBuilder,
  ListarRegrasFiscaisUseCaseUnit, ListarEmpresasUseCaseUnit, TipoTributoEnumUnit,
  TipoTributoFiscalEnumUnit, ChaveEditorTributo, IRegrasFiscaisIbsCbsRepositoryUnit,
  RegrasFiscaisIbsCbsRepositoryUnit, IRegrasFiscaisIsRepositoryUnit, RegrasFiscaisIsRepositoryUnit,
  ListarRegrasFiscaisIsUseCaseUnit, ResolverRegraFiscalIbsCbsUseCaseUnit,
  IResolverRegraFiscalIbsCbsServiceUnit, ResolverRegraFiscalIbsCbsServiceUnit,
  ResolverRegraFiscalIsUseCaseUnit, IResolverRegraFiscalIsServiceUnit,
  ResolverRegraFiscalIsServiceUnit;

class procedure TRegrasFiscaisRtcComposition.Registrar(const AContainer: TContainer);
begin
  AContainer.RegisterType<IRegrasFiscaisIbsCbsRepository,
    RegrasFiscaisIbsCbsRepository>.AsSingleton;
  AContainer.RegisterType<IRegrasFiscaisIsRepository, RegrasFiscaisIsRepository>.AsSingleton;
  AContainer.RegisterType<ListarRegrasFiscaisUseCase>.AsSingleton;
  AContainer.RegisterType<ObterRegraFiscalIbsCbsPorIdUseCase>.AsSingleton;
  AContainer.RegisterType<RemoverRegraFiscalIbsCbsUseCase>.AsSingleton;
  AContainer.RegisterType<ObterRegraFiscalIsPorIdUseCase>.AsSingleton;
  AContainer.RegisterType<ListarRegrasFiscaisIsUseCase>.AsSingleton;
  AContainer.RegisterType<RemoverRegraFiscalIsUseCase>.AsSingleton;
  AContainer.RegisterType<SalvarRegraFiscalIsUseCase>.AsTransient;
  AContainer.RegisterType<SalvarRegraFiscalIbsCbsUseCase>.AsTransient;
  AContainer.RegisterType<IResolverRegraFiscalIbsCbsService,
    ResolverRegraFiscalIbsCbsService>.AsTransient;
  AContainer.RegisterType<ResolverRegraFiscalIbsCbsUseCase>.AsSingleton;
  AContainer.RegisterType<IResolverRegraFiscalIsService, ResolverRegraFiscalIsService>.AsTransient;
  AContainer.RegisterType<ResolverRegraFiscalIsUseCase>.AsSingleton;
  AContainer.RegisterType<INextDatasetDefinition<TRegraFiscalRtcSelecionada>,
    TRegrasFiscaisRtcQueryDefinition>.AsTransient;
end;

class function TRegrasFiscaisRtcComposition.CriarConsulta(AParent: HWND): TfrmNextBase;
var
  View: TfrmRegrasFiscaisRtc;
  Preferences: ILocalPreferences;
  Definition: INextDatasetDefinition<TRegraFiscalRtcSelecionada>;
  Presenter: TRegrasFiscaisRtcPresenter;
begin
  Preferences := NextSetupInstance.Resolve<ILocalPreferences>;

  View := TfrmRegrasFiscaisRtc.CreateParented(AParent);
  try
    // A definicao e transiente: cada tela resolve a propria instancia e a compartilha com o apresentador.
    Definition := NextSetupInstance.Resolve<INextDatasetDefinition<TRegraFiscalRtcSelecionada>>;

    Presenter := TRegrasFiscaisRtcPresenter.Create(View, Definition,
      NextSetupInstance.Resolve<IAuthorizationService>,
      NextSetupInstance.Resolve<ObterRegraFiscalIbsCbsPorIdUseCase>,
      NextSetupInstance.Resolve<RemoverRegraFiscalIbsCbsUseCase>,
      NextSetupInstance.Resolve<ObterRegraFiscalIsPorIdUseCase>,
      NextSetupInstance.Resolve<RemoverRegraFiscalIsUseCase>);
    try
      // A tela so assume a posse do apresentador no fim de ConfigurarTela; uma falha anterior mantem a posse aqui.
      View.ConfigurarTela(Definition, Presenter, Preferences, TRegrasFiscaisRtcComposition.CriarEditor);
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

class function TRegrasFiscaisRtcComposition.CriarEditor(const AChave: string; AParent: TWinControl;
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

class function TRegrasFiscaisRtcComposition.CriarEditorIbsCbs(AParent: TWinControl;
  const AHost: IEditorCadastroHost): TWinControl;
var
  Frame: TfrmRegraFiscalIbsCbsCadastroFrame;
  Presenter: TRegraFiscalIbsCbsCadastroPresenter;
  CarregarClassificacao: TCarregarClassificacaoTributariaSelecao;
  CarregarRegraFiscal: TCarregarRegraFiscalSelecao;
  CarregarEmpresas: TCarregarOpcoesEmpresas;
  ConsultarDetalhesClassificacao: TConsultarDetalhesClassificacao;
  ConsultarDetalhesRegraFiscal: TConsultarDetalhesRegraFiscal;
  ObterClassificacao: ObterClassificacaoTributariaIbsCbsUseCase;
  ObterTratamento: ObterTratamentoClassificacaoUseCase;
  ObterPercentual: ObterPercentualDeReducaoUseCase;
  ListarClassificacoes: ListarClassificacoesTributariasUseCase;
begin
  ListarClassificacoes := NextSetupInstance.Resolve<ListarClassificacoesTributariasUseCase>;
  CarregarClassificacao := CriarCarregadorClassificacoes(ListarClassificacoes, tbtCBS);
  CarregarRegraFiscal := CriarCarregadorRegrasFiscais(NextSetupInstance.Resolve<ListarRegrasFiscaisUseCase>);
  CarregarEmpresas := CriarCarregadorEmpresas(NextSetupInstance.Resolve<ListarEmpresasUseCase>,
    NextSetupInstance.SessionContext);
  ObterClassificacao := NextSetupInstance.Resolve<ObterClassificacaoTributariaIbsCbsUseCase>;
  ObterTratamento := NextSetupInstance.Resolve<ObterTratamentoClassificacaoUseCase>;
  ObterPercentual := NextSetupInstance.Resolve<ObterPercentualDeReducaoUseCase>;
  ConsultarDetalhesClassificacao := CriarConsultaDetalhesClassificacao(ObterClassificacao,
    ObterTratamento, ObterPercentual, ListarClassificacoes);
  ConsultarDetalhesRegraFiscal := CriarConsultaDetalhesRegraFiscal(
    NextSetupInstance.Resolve<ObterRegraFiscalIbsCbsPorIdUseCase>, ObterClassificacao,
    ObterTratamento, ObterPercentual);

  Frame := TfrmRegraFiscalIbsCbsCadastroFrame.Create(AParent, AHost);
  try
    Frame.fraClassificacao.ConfigurarCarregamento(CarregarClassificacao);
    // A opcao vazia representa a tributacao regular nao informada no rascunho.
    Frame.fraRegraFiscal.ConfigurarCarregamento(CarregarRegraFiscal);
    Frame.fraRegraFiscal.ConfigurarOpcaoVazia(True);
    Frame.fraClassificacao.ConfigurarDetalhes(ConsultarDetalhesClassificacao);
    Frame.fraRegraFiscal.ConfigurarDetalhes(ConsultarDetalhesRegraFiscal);
    Frame.fraEmpresas.ConfigurarCarregamento(CarregarEmpresas);

    Presenter := TRegraFiscalIbsCbsCadastroPresenter.Create(Frame,
      NextSetupInstance.Resolve<IAuthorizationService>,
      NextSetupInstance.Resolve<SalvarRegraFiscalIbsCbsUseCase>,
      ObterTratamento);
    try
      Frame.ConfigurarPresenter(Presenter);
    except
      Presenter.Free;
      raise;
    end;

    Result := Frame;
  except
    Frame.Free;
    raise;
  end;
end;

class function TRegrasFiscaisRtcComposition.CriarEditorIs(AParent: TWinControl;
  const AHost: IEditorCadastroHost): TWinControl;
var
  Frame: TfrmRegraFiscalIsCadastroFrame;
  Presenter: TRegraFiscalIsCadastroPresenter;
  CarregarClassificacao: TCarregarClassificacaoTributariaSelecao;
  CarregarEmpresas: TCarregarOpcoesEmpresas;
  ConsultarDetalhesClassificacao: TConsultarDetalhesClassificacao;
begin
  CarregarClassificacao := CriarCarregadorClassificacoes(
    NextSetupInstance.Resolve<ListarClassificacoesTributariasUseCase>, tbtIS);
  CarregarEmpresas := CriarCarregadorEmpresas(NextSetupInstance.Resolve<ListarEmpresasUseCase>,
    NextSetupInstance.SessionContext);
  ConsultarDetalhesClassificacao := CriarConsultaDetalhesClassificacaoIs(
    NextSetupInstance.Resolve<ObterClassificacaoTributariaIsUseCase>);

  Frame := TfrmRegraFiscalIsCadastroFrame.Create(AParent, AHost);
  try
    Frame.fraClassificacao.ConfigurarCarregamento(CarregarClassificacao);
    Frame.fraClassificacao.ConfigurarDetalhes(ConsultarDetalhesClassificacao);
    Frame.fraEmpresas.ConfigurarCarregamento(CarregarEmpresas);

    Presenter := TRegraFiscalIsCadastroPresenter.Create(Frame,
      NextSetupInstance.Resolve<IAuthorizationService>,
      NextSetupInstance.Resolve<SalvarRegraFiscalIsUseCase>);
    try
      Frame.ConfigurarPresenter(Presenter);
    except
      Presenter.Free;
      raise;
    end;

    Result := Frame;
  except
    Frame.Free;
    raise;
  end;
end;

end.
