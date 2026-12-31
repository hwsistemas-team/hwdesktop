unit AliquotasNominaisComposition;

interface

uses
  Winapi.Windows, Vcl.Controls, NextBaseForm, EditorCadastro, Spring.Container;

const
  ALIQUOTA_NOMINAL_SINC_CONFIG_SERVICE = 'aliquota.nominal.sinc.config';
  ALIQUOTA_NOMINAL_SINC_USECASE_SERVICE = 'aliquota.nominal.sinc.usecase';
  ALIQUOTA_NOMINAL_SINC_EXECUTOR_SERVICE = 'aliquota.nominal.sinc.executor';
  ALIQUOTA_NOMINAL_SINC_CALL_OPERATION = 'aliquota.nominal.sincronizar';

type
  TAliquotasNominaisComposition = class
  public
    class procedure Registrar(const AContainer: TContainer); static;
    class function CriarConsulta(AParent: HWND): TfrmNextBase; static;
    class function CriarEditor(const AChave: string; AParent: TWinControl;
      const AHost: IEditorCadastroHost): TWinControl; static;
  end;

implementation

uses
  IDataBaseConnectionUnit,
  IErrorLoggerUnit,
  NetHttpJsonClientUnit,
  AliquotaNominalConstantsUnit,
  IAliquotaNominalRepositoryUnit,
  AliquotaNominalRepositoryUnit,
  IAliquotaNominalApiReaderUnit,
  AliquotaNominalApiReaderUnit,
  ISincronizacaoConfiguracaoProviderUnit,
  AliquotaNominalSincronizacaoConfiguracaoUnit,
  ISincronizacaoEstadoRepositoryUnit,
  ISincronizacaoLockServiceUnit,
  ISincronizacaoUnit,
  IExecutorSincronizacaoUnit,
  ExecutorSincronizacaoUnit,
  SincronizacaoTypesUnit,
  SincronizarAliquotasNominaisUseCaseUnit,
  NextCallContract,
  NextCallAliquotaNominal,
  NextSetup,
  LocalPreferences,
  AuthorizationService,
  NextDatasetDefinition,
  IMunicipiosRepositoryUnit,
  MunicipiosRepositoryUnit,
  ObterAliquotaNominalPorIdUseCaseUnit,
  SalvarAliquotaNominalUseCaseUnit,
  ExcluirAliquotaNominalUseCaseUnit,
  RevisarAliquotaNominalUseCaseUnit,
  LocalidadesIbgeSelecoesBuilder,
  AliquotasNominaisQueryDefinition,
  AliquotasNominaisPresenter,
  AliquotasNominaisCadastroPresenter,
  AliquotasNominaisForm,
  AliquotaNominalCadastroFrame;

type
  // O IExecutorSincronizacao sem nome pertence ao Marco Fiscal e a resolução do Next é somente por tipo: este
  // contrato entrega à tela o executor das alíquotas nominais.
  IExecutorSincronizacaoAliquotaNominal = interface(IExecutorSincronizacao)
    ['{1D6F4B27-8C3A-4E95-B0D2-5A7E91C46F38}']
  end;

  TExecutorSincronizacaoAliquotaNominal = class(TInterfacedObject,
    IExecutorSincronizacaoAliquotaNominal, IExecutorSincronizacao)
  private
    FExecutor: IExecutorSincronizacao;
  public
    constructor Create(const AExecutor: IExecutorSincronizacao);
    function Executar(const AModo: TModoSincronizacao): TResultadoSincronizacao;
  end;

constructor TExecutorSincronizacaoAliquotaNominal.Create(const AExecutor: IExecutorSincronizacao);
begin
  inherited Create;
  FExecutor := AExecutor;
end;

function TExecutorSincronizacaoAliquotaNominal.Executar(
  const AModo: TModoSincronizacao): TResultadoSincronizacao;
begin
  Result := FExecutor.Executar(AModo);
end;

class procedure TAliquotasNominaisComposition.Registrar(const AContainer: TContainer);
begin
  AContainer.RegisterType<IAliquotaNominalRepository, AliquotaNominalRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;

  // Instancia cliente HTTP dedicado sem sobrescrever o IHttpJsonClient de MarcosFiscaisComposition.
  AContainer.RegisterType<IAliquotaNominalApiReader>(
    function: IAliquotaNominalApiReader
    begin
      Result := AliquotaNominalApiReader.Create(
        NetHttpJsonClient.Create(
          ALIQUOTA_NOMINAL_HTTP_CONNECT_TIMEOUT_MS,
          ALIQUOTA_NOMINAL_HTTP_RESPONSE_TIMEOUT_MS
        )
      );
    end,
    ''
  ).AsTransient;

  // Registros nomeados preservam os registros padrão de TMarcosFiscaisComposition.
  AContainer.RegisterType<ISincronizacaoConfiguracaoProvider,
    TAliquotaNominalSincronizacaoConfiguracao>(
    ALIQUOTA_NOMINAL_SINC_CONFIG_SERVICE).AsSingleton;

  AContainer.RegisterType<ISincronizacao, SincronizarAliquotasNominaisUseCase>(
    ALIQUOTA_NOMINAL_SINC_USECASE_SERVICE).AsTransient;

  AContainer.RegisterType<IExecutorSincronizacao>(
    function: IExecutorSincronizacao
    begin
      Result := TExecutorSincronizacao.Create(
        AContainer.Resolve<IDataBaseConnection>,
        AContainer.Resolve<ISincronizacaoConfiguracaoProvider>(
          ALIQUOTA_NOMINAL_SINC_CONFIG_SERVICE),
        AContainer.Resolve<ISincronizacaoEstadoRepository>,
        AContainer.Resolve<ISincronizacaoLockService>,
        AContainer.Resolve<ISincronizacao>(
          ALIQUOTA_NOMINAL_SINC_USECASE_SERVICE),
        AContainer.Resolve<IErrorLogger>
      );
    end,
    ALIQUOTA_NOMINAL_SINC_EXECUTOR_SERVICE
  ).AsTransient;

  AContainer.RegisterType<INextCall>(
    function: INextCall
    begin
      Result := TNextCallAliquotaNominal.Create(
        AContainer.Resolve<IExecutorSincronizacao>(
          ALIQUOTA_NOMINAL_SINC_EXECUTOR_SERVICE)
      );
    end,
    ALIQUOTA_NOMINAL_SINC_CALL_OPERATION
  ).AsTransient;

  AContainer.RegisterType<IExecutorSincronizacaoAliquotaNominal>(
    function: IExecutorSincronizacaoAliquotaNominal
    begin
      Result := TExecutorSincronizacaoAliquotaNominal.Create(
        AContainer.Resolve<IExecutorSincronizacao>(
          ALIQUOTA_NOMINAL_SINC_EXECUTOR_SERVICE)
      );
    end,
    ''
  ).AsTransient;

  // Consulta, cadastro e revisão.
  AContainer.RegisterType<IMunicipiosRepository, MunicipiosRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;
  AContainer.RegisterType<IObterAliquotaNominalPorIdUseCase,
    ObterAliquotaNominalPorIdUseCase>.AsTransient;
  AContainer.RegisterType<ISalvarAliquotaNominalUseCase,
    SalvarAliquotaNominalUseCase>.AsTransient;
  AContainer.RegisterType<IExcluirAliquotaNominalUseCase,
    ExcluirAliquotaNominalUseCase>.AsTransient;
  AContainer.RegisterType<IRevisarAliquotaNominalUseCase,
    RevisarAliquotaNominalUseCase>.AsTransient;
  AContainer.RegisterType<INextDatasetDefinition<TAliquotaNominalSelecionada>,
    TAliquotasNominaisQueryDefinition>.AsTransient;
end;

class function TAliquotasNominaisComposition.CriarConsulta(AParent: HWND): TfrmNextBase;
var
  View: TfrmAliquotasNominais;
  Preferences: ILocalPreferences;
  Definition: INextDatasetDefinition<TAliquotaNominalSelecionada>;
  Presenter: TAliquotasNominaisPresenter;
begin
  Preferences := NextSetupInstance.Resolve<ILocalPreferences>;

  View := TfrmAliquotasNominais.CreateParented(AParent);
  try
    Definition := NextSetupInstance.Resolve<INextDatasetDefinition<TAliquotaNominalSelecionada>>;

    Presenter := TAliquotasNominaisPresenter.Create(
      View,
      Definition,
      NextSetupInstance.Resolve<IAuthorizationService>,
      NextSetupInstance.Resolve<IExcluirAliquotaNominalUseCase>,
      NextSetupInstance.Resolve<IRevisarAliquotaNominalUseCase>,
      NextSetupInstance.Resolve<IExecutorSincronizacaoAliquotaNominal>
    );
    try
      View.ConfigurarTela(Definition, Presenter, Preferences, TAliquotasNominaisComposition.CriarEditor);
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

class function TAliquotasNominaisComposition.CriarEditor(const AChave: string;
  AParent: TWinControl; const AHost: IEditorCadastroHost): TWinControl;
var
  Frame: TfrmAliquotaNominalCadastroFrame;
  Presenter: TAliquotasNominaisCadastroPresenter;
  Municipios: IMunicipiosRepository;
begin
  Municipios := NextSetupInstance.Resolve<IMunicipiosRepository>;

  Frame := TfrmAliquotaNominalCadastroFrame.Create(AParent, AHost);
  try
    Frame.ConfigurarSeletores(
      CriarCarregadorUfs(Municipios),
      CriarCarregadorMunicipios(Municipios,
        function: Integer
        begin
          Result := Frame.CodigoUfSelecionado;
        end));

    Presenter := TAliquotasNominaisCadastroPresenter.Create(
      Frame,
      NextSetupInstance.Resolve<IAuthorizationService>,
      NextSetupInstance.Resolve<IObterAliquotaNominalPorIdUseCase>,
      NextSetupInstance.Resolve<ISalvarAliquotaNominalUseCase>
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
