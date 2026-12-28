unit RegimesSimplesNacionalComposition;

interface

uses
  Winapi.Windows, Vcl.Controls, NextBaseForm, EditorCadastro, Spring.Container;

type
  TRegimesSimplesNacionalComposition = class
  public
    class procedure Registrar(const AContainer: TContainer); static;
    class function CriarConsulta(AParent: HWND): TfrmNextBase; static;
    class function CriarEditor(const AChave: string; AParent: TWinControl;
      const AHost: IEditorCadastroHost): TWinControl; static;
  end;

implementation

uses
  RegimesSimplesNacionalForm, LocalPreferences, RegimesSimplesNacionalQueryDefinition,
  NextDatasetDefinition, RegimesSimplesNacionalPresenter, RegimesSimplesNacionalCadastroPresenter,
  RegimesSimplesNacionalCadastroFrame, AuthorizationService, NextSetup,
  ObterRegimeSimplesPorIdUseCaseUnit, ListarRegimesSimplesUseCaseUnit,
  ExcluirRegimeSimplesUseCaseUnit, AvaliarSalvarRegimeSimplesUseCaseUnit,
  SalvarRegimeSimplesUseCaseUnit, IRegimesSimplesRepositoryUnit, RegimesSimplesRepositoryUnit,
  IDataAtualProviderUnit, DataAtualProviderUnit, ResolverRegimeSimplesUseCaseUnit;

class procedure TRegimesSimplesNacionalComposition.Registrar(const AContainer: TContainer);
begin
  AContainer.RegisterType<IRegimesSimplesRepository, RegimesSimplesRepository>.AsSingleton;
  AContainer.RegisterType<IDataAtualProvider, DataAtualProvider>.AsSingleton;
  AContainer.RegisterType<IObterRegimeSimplesPorIdUseCase,
    ObterRegimeSimplesPorIdUseCase>.AsTransient;
  AContainer.RegisterType<IListarRegimesSimplesUseCase, ListarRegimesSimplesUseCase>.AsTransient;
  AContainer.RegisterType<IAvaliarSalvarRegimeSimplesUseCase,
    AvaliarSalvarRegimeSimplesUseCase>.AsTransient;
  AContainer.RegisterType<ISalvarRegimeSimplesUseCase, SalvarRegimeSimplesUseCase>.AsTransient;
  AContainer.RegisterType<IExcluirRegimeSimplesUseCase, ExcluirRegimeSimplesUseCase>.AsTransient;
  AContainer.RegisterType<IResolverRegimeSimplesUseCase, ResolverRegimeSimplesUseCase>.AsTransient;
  AContainer.RegisterType<INextDatasetDefinition<TRegimeSimplesSelecionado>,
    TRegimesSimplesNacionalQueryDefinition>.AsTransient;
end;

class function TRegimesSimplesNacionalComposition.CriarConsulta(AParent: HWND): TfrmNextBase;
var
  View: TfrmRegimesSimplesNacional;
  Preferences: ILocalPreferences;
  Definition: INextDatasetDefinition<TRegimeSimplesSelecionado>;
  Presenter: TRegimesSimplesNacionalPresenter;
begin
  Preferences := NextSetupInstance.Resolve<ILocalPreferences>;

  View := TfrmRegimesSimplesNacional.CreateParented(AParent);
  try
    // A definição é transiente: cada tela resolve a própria instância e a compartilha com o apresentador.
    Definition := NextSetupInstance.Resolve<INextDatasetDefinition<TRegimeSimplesSelecionado>>;

    Presenter := TRegimesSimplesNacionalPresenter.Create(View, Definition,
      NextSetupInstance.Resolve<IAuthorizationService>, NextSetupInstance.SessionContext,
      NextSetupInstance.Resolve<IObterRegimeSimplesPorIdUseCase>,
      NextSetupInstance.Resolve<IListarRegimesSimplesUseCase>,
      NextSetupInstance.Resolve<IExcluirRegimeSimplesUseCase>);
    try
      // A tela só assume a posse do apresentador no fim de ConfigurarTela; uma falha anterior mantém a posse aqui.
      View.ConfigurarTela(Definition, Presenter, Preferences, TRegimesSimplesNacionalComposition.CriarEditor);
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

class function TRegimesSimplesNacionalComposition.CriarEditor(const AChave: string;
  AParent: TWinControl; const AHost: IEditorCadastroHost): TWinControl;
var
  Frame: TfrmRegimesSimplesNacionalCadastroFrame;
  Presenter: TRegimesSimplesNacionalCadastroPresenter;
begin
  Frame := TfrmRegimesSimplesNacionalCadastroFrame.Create(AParent, AHost);
  try
    Presenter := TRegimesSimplesNacionalCadastroPresenter.Create(Frame,
      NextSetupInstance.Resolve<IAuthorizationService>, NextSetupInstance.SessionContext,
      NextSetupInstance.Resolve<IAvaliarSalvarRegimeSimplesUseCase>,
      NextSetupInstance.Resolve<ISalvarRegimeSimplesUseCase>);
    Frame.ConfigurarPresenter(Presenter);
    Result := Frame;
  except
    Frame.Free;
    raise;
  end;
end;

end.
