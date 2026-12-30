unit NextFeaturesComposition;

interface

uses
  Spring.Container;

procedure RegisterNextFeatures(const AContainer: TContainer);

implementation

uses
  AuthorizationService, NextAuthorizationAdapter, GruposFiscaisComposition,
  RegrasFiscaisRtcComposition, OperacoesFiscaisRtcComposition, MarcosFiscaisComposition,
  ListarEmpresasUseCaseUnit, IEmpresasRepositoryUnit, EmpresasRepositoryUnit,
  OperacoesInternasComposition, OpInternasTiposVendasComposition, NextDatasetDefinition,
  ColumnLayoutPreferences, ColumnLayoutPreferencesRepository, LocalPreferences,
  WindowsRegistryLocalPreferences, IConfiguracoesRepositoryUnit, ConfiguracoesRepositoryUnit,
  IProcessosProviderUnit, ProcessosProviderUnit, IProcessosRepositoryUnit, ProcessosRepositoryUnit,
  RegistrarProcessosUseCaseUnit, EventosDFeComposition, System.SysUtils, IErrorLoggerUnit,
  FileErrorLoggerUnit, FileConfigUnit, ErpFeaturesFactoryBaseUnit, ITokenDecryptorUnit,
  TwofishTokenDecryptorUnit, SincronizacaoDadosFiscaisComposition, IDataBaseConnectionUnit,
  IClassificacaoTributariaRepositoryUnit, ClassificacaoTributariaRepositoryUnit,
  ITratamentoClassificacaoRepositoryUnit, TratamentoClassificacaoRepositoryUnit,
  IPercentualReducaoRepositoryUnit, PercentualReducaoRepositoryUnit,
  ListarClassificacoesTributariasUseCaseUnit, ObterClassificacaoTributariaIbsCbsUseCaseUnit,
  ObterTratamentoClassificacaoUseCaseUnit, ObterPercentualDeReducaoUseCaseUnit,
  ObterClassificacaoTributariaIsUseCaseUnit, AtividadeSimplesServiceUnit,
  IAtividadeSimplesRepositoryUnit, AtividadeSimplesRepositoryUnit,
  IClassificacaoTributariaSimplesRepositoryUnit, ClassificacaoTributariaSimplesRepositoryUnit,
  RegimesSimplesNacionalComposition, AliquotasSimplesNacionalComposition,
  AliquotasNominaisComposition;

procedure RegisterNextFeatures(const AContainer: TContainer);
begin
  // Autorizacao compartilhada pelas telas Next sobre o callback do host.
  AContainer.RegisterType<IAuthorizationComunicator, TNextAuthorizationComunicator>.AsTransient;
  AContainer.RegisterType<IAuthorizationService, TNextAuthorizationAdapter>.AsSingleton;

  // Sem estado entre chamadas: DatasetId e usuario sao lidos a cada operacao, por isso a instancia
  // unica atende a troca de usuario.
  AContainer.RegisterType<IColumnLayoutPreferences, TColumnLayoutPreferencesRepository>.AsSingleton;

  // A secao e a chave sao recebidas a cada operacao; a instancia unica atende todas as telas.
  AContainer.RegisterType<ILocalPreferences, TWindowsRegistryLocalPreferences>.AsSingleton;

  // O registro de processos usa a conexao do Setup e e resolvido a cada preparacao da empresa.
  AContainer.RegisterType<IProcessosRepository, ProcessosRepository>.AsSingleton;
  AContainer.RegisterType<IConfiguracoesRepository, ConfiguracoesRepository>.AsSingleton;
  AContainer.RegisterType<IProcessosProvider, TProcessosProvider>.AsSingleton;
  AContainer.RegisterType<IRegistrarProcessosUseCase, RegistrarProcessosUseCase>.AsTransient;

  // Repositorio e casos de uso sem estado usam a conexao e a sessao do Setup; a instancia unica
  // pode ser reutilizada por qualquer tela.
  AContainer.RegisterType<IEmpresasRepository, EmpresasRepository>.AsSingleton;
  AContainer.RegisterType<ListarEmpresasUseCase>.AsSingleton;

  // Os repositorios cacheaveis guardam o cache por instancia: o construtor de um parametro o
  // inicializa e a instancia unica e reutilizada pelas telas.
  AContainer.RegisterType<IClassificacaoTributariaRepository, ClassificacaoTributariaRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;
  AContainer.RegisterType<ITratamentoClassificacaoRepository, TratamentoClassificacaoRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;
  AContainer.RegisterType<IPercentualReducaoRepository, PercentualReducaoRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;

  // Os casos de uso usam apenas os repositorios e a sessao do Setup; cada tela recebe a propria
  // instancia.
  AContainer.RegisterType<ListarClassificacoesTributariasUseCase>.AsTransient;
  AContainer.RegisterType<ObterClassificacaoTributariaIbsCbsUseCase>.AsTransient;
  AContainer.RegisterType<ObterClassificacaoTributariaIsUseCase>.AsTransient;
  AContainer.RegisterType<ObterTratamentoClassificacaoUseCase>.AsTransient;
  AContainer.RegisterType<ObterPercentualDeReducaoUseCase>.AsTransient;

  // Catalogo de atividades do Simples Nacional: repositorios sem estado usam a conexao do Setup;
  // o servico transiente segue a mesma conexao e o repositorio de classificacao do motor.
  AContainer.RegisterType<IAtividadeSimplesRepository, AtividadeSimplesRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;
  AContainer.RegisterType<IClassificacaoTributariaSimplesRepository,
    ClassificacaoTributariaSimplesRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;
  AContainer.RegisterType<IAtividadeSimplesService, AtividadeSimplesService>.AsTransient;

  AContainer.RegisterInstance<ITokenDecryptor>(
    TwofishTokenDecryptor.Create(ErpFeaturesFactoryBase.TokenSecretKey));

  TGruposFiscaisComposition.Registrar(AContainer);
  TOperacoesInternasComposition.Registrar(AContainer);
  TOpInternasTiposVendasComposition.Registrar(AContainer);
  TRegrasFiscaisRtcComposition.Registrar(AContainer);
  TOperacoesFiscaisRtcComposition.Registrar(AContainer);
  TMarcosFiscaisComposition.Registrar(AContainer);
  TAliquotasNominaisComposition.Registrar(AContainer);
  TEventosDFeComposition.Registrar(AContainer);
  TRegimesSimplesNacionalComposition.Registrar(AContainer);
  TAliquotasSimplesNacionalComposition.Registrar(AContainer);
  TSincronizacaoDadosFiscaisComposition.Registrar(AContainer);
end;

end.
