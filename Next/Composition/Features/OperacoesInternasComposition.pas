unit OperacoesInternasComposition;

interface

uses
  Winapi.Windows, Vcl.Controls, NextBaseForm, EditorCadastro;

type
  TOperacoesInternasComposition = class
  public
    class function CriarConsulta(AParent: HWND): TfrmNextBase; static;
    class function CriarEditor(const AChave: string; AParent: TWinControl;
      const AHost: IEditorCadastroHost): TWinControl; static;
  end;

implementation

uses
  OperacoesInternasForm, LocalPreferences, OperacoesInternasQueryDefinition,
  NextDatasetDefinition, OperacoesInternasPresenter, OperacoesInternasCadastroPresenter,
  OperacaoInternaCadastroFrame, EmpresaOption, NextSetup, EmpresaOptionsBuilder,
  AuthorizationService, ObterOperacaoInternaPorIdUseCaseUnit,
  SalvarOperacaoInternaUseCaseUnit, RemoverOperacaoInternaUseCaseUnit,
  DefinirOperacaoInternaPadraoUseCaseUnit, ObterUsosOperacaoInternaPadraoUseCaseUnit,
  ListarEmpresasUseCaseUnit, OpInternasTiposVendasView;

class function TOperacoesInternasComposition.CriarConsulta(AParent: HWND): TfrmNextBase;
var
  View: TfrmOperacoesInternas;
  Preferences: ILocalPreferences;
  Definition: INextDatasetDefinition<TOperacaoInternaSelecionada>;
  Presenter: TOperacoesInternasPresenter;
begin
  Preferences := NextSetupInstance.Resolve<ILocalPreferences>;

  View := TfrmOperacoesInternas.CreateParented(AParent);
  try
    Definition := NextSetupInstance.Resolve<INextDatasetDefinition<TOperacaoInternaSelecionada>>;

    Presenter := TOperacoesInternasPresenter.Create(
      View,
      Definition,
      NextSetupInstance.Resolve<IAuthorizationService>,
      NextSetupInstance.Resolve<ObterOperacaoInternaPorIdUseCase>,
      NextSetupInstance.Resolve<RemoverOperacaoInternaUseCase>,
      NextSetupInstance.Resolve<IDefinirOperacaoInternaPadraoUseCase>
    );
    try
      View.ConfigurarTela(Definition, Presenter, Preferences, TOperacoesInternasComposition.CriarEditor,
        NextSetupInstance.Resolve<IOpInternasTiposVendasLauncher>);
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

class function TOperacoesInternasComposition.CriarEditor(const AChave: string;
  AParent: TWinControl; const AHost: IEditorCadastroHost): TWinControl;
var
  Frame: TfrmOperacaoInternaCadastroFrame;
  Presenter: TOperacoesInternasCadastroPresenter;
  CarregarEmpresas: TCarregarOpcoesEmpresas;
begin
  CarregarEmpresas := CriarCarregadorEmpresas(NextSetupInstance.Resolve<ListarEmpresasUseCase>,
    NextSetupInstance.SessionContext);

  Frame := TfrmOperacaoInternaCadastroFrame.Create(AParent, AHost);
  try
    Frame.fraEmpresas.ConfigurarCarregamento(CarregarEmpresas);

    Presenter := TOperacoesInternasCadastroPresenter.Create(
      Frame,
      NextSetupInstance.Resolve<IAuthorizationService>,
      NextSetupInstance.Resolve<SalvarOperacaoInternaUseCase>,
      NextSetupInstance.Resolve<IObterUsosOperacaoInternaPadraoUseCase>
    );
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
