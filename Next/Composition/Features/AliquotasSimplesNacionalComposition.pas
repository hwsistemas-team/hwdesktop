unit AliquotasSimplesNacionalComposition;

interface

uses
  Winapi.Windows, Vcl.Controls, NextBaseForm, EditorCadastro, Spring.Container;

type
  TAliquotasSimplesNacionalComposition = class
  public
    class procedure Registrar(const AContainer: TContainer); static;
    class function CriarConsulta(AParent: HWND): TfrmNextBase; static;
    class function CriarEditor(const AChave: string; AParent: TWinControl;
      const AHost: IEditorCadastroHost): TWinControl; static;
  end;

implementation

uses
  AliquotasSimplesNacionalForm, LocalPreferences, AliquotasSimplesNacionalQueryDefinition,
  NextDatasetDefinition, AliquotasSimplesNacionalPresenter,
  AliquotasSimplesNacionalCadastroPresenter, AliquotasSimplesNacionalCadastroFrame,
  AuthorizationService, NextSetup, ObterAliquotasEfetivasSimplesPorIdUseCaseUnit,
  ExcluirAliquotasEfetivasSimplesUseCaseUnit, SalvarAliquotasEfetivasSimplesUseCaseUnit,
  IAliquotasEfetivasSimplesRepositoryUnit, AliquotasEfetivasSimplesRepositoryUnit;

class procedure TAliquotasSimplesNacionalComposition.Registrar(const AContainer: TContainer);
begin
  AContainer.RegisterType<IAliquotasEfetivasSimplesRepository,
    AliquotasEfetivasSimplesRepository>.AsSingleton;
  AContainer.RegisterType<IObterAliquotasEfetivasSimplesPorIdUseCase,
    ObterAliquotasEfetivasSimplesPorIdUseCase>.AsTransient;
  AContainer.RegisterType<ISalvarAliquotasEfetivasSimplesUseCase,
    SalvarAliquotasEfetivasSimplesUseCase>.AsTransient;
  AContainer.RegisterType<IExcluirAliquotasEfetivasSimplesUseCase,
    ExcluirAliquotasEfetivasSimplesUseCase>.AsTransient;
  AContainer.RegisterType<INextDatasetDefinition<TAliquotasSimplesNacionalSelecionado>,
    TAliquotasSimplesNacionalQueryDefinition>.AsTransient;
end;

class function TAliquotasSimplesNacionalComposition.CriarConsulta(AParent: HWND): TfrmNextBase;
var
  View: TfrmAliquotasSimplesNacional;
  Preferences: ILocalPreferences;
  Definition: INextDatasetDefinition<TAliquotasSimplesNacionalSelecionado>;
  Presenter: TAliquotasSimplesNacionalPresenter;
begin
  Preferences := NextSetupInstance.Resolve<ILocalPreferences>;

  View := TfrmAliquotasSimplesNacional.CreateParented(AParent);
  try
    // A definição é transiente: cada tela resolve a própria instância e a compartilha com o apresentador.
    Definition := NextSetupInstance.Resolve<INextDatasetDefinition<TAliquotasSimplesNacionalSelecionado>>;

    Presenter := TAliquotasSimplesNacionalPresenter.Create(View, Definition,
      NextSetupInstance.Resolve<IAuthorizationService>, NextSetupInstance.SessionContext,
      NextSetupInstance.Resolve<IObterAliquotasEfetivasSimplesPorIdUseCase>,
      NextSetupInstance.Resolve<IExcluirAliquotasEfetivasSimplesUseCase>);
    try
      // A tela só assume a posse do apresentador no fim de ConfigurarTela; uma falha anterior mantém a posse aqui.
      View.ConfigurarTela(Definition, Presenter, Preferences,
        TAliquotasSimplesNacionalComposition.CriarEditor);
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

class function TAliquotasSimplesNacionalComposition.CriarEditor(const AChave: string;
  AParent: TWinControl; const AHost: IEditorCadastroHost): TWinControl;
var
  Frame: TfrmAliquotasSimplesNacionalCadastroFrame;
  Presenter: TAliquotasSimplesNacionalCadastroPresenter;
begin
  Frame := TfrmAliquotasSimplesNacionalCadastroFrame.Create(AParent, AHost);
  try
    Presenter := TAliquotasSimplesNacionalCadastroPresenter.Create(Frame,
      NextSetupInstance.Resolve<IAuthorizationService>, NextSetupInstance.SessionContext,
      NextSetupInstance.Resolve<ISalvarAliquotasEfetivasSimplesUseCase>);
    Frame.ConfigurarPresenter(Presenter);
    Result := Frame;
  except
    Frame.Free;
    raise;
  end;
end;

end.
