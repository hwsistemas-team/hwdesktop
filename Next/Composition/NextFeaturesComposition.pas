unit NextFeaturesComposition;

interface

uses
  Spring.Container;

procedure RegisterNextFeatures(const AContainer: TContainer);

implementation

uses
  AuthorizationService, NextAuthorizationAdapter, GruposFiscaisComposition,
  RegrasFiscaisRtcComposition,
  ListarEmpresasUseCaseUnit, IEmpresasRepositoryUnit, EmpresasRepositoryUnit,
  IOperacoesFiscaisIbsCbsRepositoryUnit, OperacoesFiscaisIbsCbsRepositoryUnit,
  ObterOperacaoFiscalIbsCbsPorIdUseCaseUnit,
  SalvarOperacaoFiscalIbsCbsUseCaseUnit,
  RemoverOperacaoFiscalIbsCbsUseCaseUnit,
  OperacoesFiscaisRtcQueryDefinition,
  OperacoesInternasComposition,
  OpInternasTiposVendasComposition,
  NextDatasetDefinition,
  ColumnLayoutPreferences, ColumnLayoutPreferencesRepository,
  LocalPreferences, WindowsRegistryLocalPreferences,
  IConfiguracoesRepositoryUnit, ConfiguracoesRepositoryUnit,
  IProcessosProviderUnit, ProcessosProviderUnit,
  IProcessosRepositoryUnit, ProcessosRepositoryUnit,
  RegistrarProcessosUseCaseUnit,
  EventosDFeComposition,
  System.SysUtils,
  IErrorLoggerUnit, FileErrorLoggerUnit, FileConfigUnit,
  ErpFeaturesFactoryBaseUnit, ITokenDecryptorUnit, TwofishTokenDecryptorUnit,
  IHttpJsonClientUnit, MarcoFiscalHttpJsonClientUnit,
  IMarcoFiscalApiReaderUnit, MarcoFiscalApiReaderUnit,
  IMarcoFiscalRepositoryUnit, MarcoFiscalRepositoryUnit,
  IMarcoFiscalCacheUnit, MarcoFiscalCacheUnit,
  IMarcoFiscalVigenciaResolverUnit, MarcoFiscalVigenciaResolverUnit,
  InicioVigenciaRtcUnit, InicioVigenciaRtcResolverProviderUnit,
  ISincronizacaoEstadoRepositoryUnit, ISincronizacaoLockServiceUnit,
  ISincronizacaoConfiguracaoProviderUnit, ISincronizacaoUnit,
  IExecutorSincronizacaoUnit, ExecutorSincronizacaoUnit,
  SincronizarMarcosFiscaisUseCaseUnit, SincronizacaoRotinaRepositoryUnit,
  MarcoFiscalSincronizacaoConfiguracaoUnit,
  NextCallContract, NextCallMarcoFiscal,
  SincronizacaoDadosFiscaisComposition,
  IDataBaseConnectionUnit, IClassificacaoTributariaRepositoryUnit,
  ClassificacaoTributariaRepositoryUnit, ITratamentoClassificacaoRepositoryUnit,
  TratamentoClassificacaoRepositoryUnit, IPercentualReducaoRepositoryUnit,
  PercentualReducaoRepositoryUnit, ListarClassificacoesTributariasUseCaseUnit,
  ObterClassificacaoTributariaIbsCbsUseCaseUnit, ObterTratamentoClassificacaoUseCaseUnit,
  ObterPercentualDeReducaoUseCaseUnit,
  IOperacoesFiscaisIsRepositoryUnit, OperacoesFiscaisIsRepositoryUnit,
  SalvarOperacaoFiscalIsUseCaseUnit, ObterOperacaoFiscalIsPorIdUseCaseUnit,
  RemoverOperacaoFiscalIsUseCaseUnit, ListarGruposFiscaisIsUseCaseUnit,
  ObterClassificacaoTributariaIsUseCaseUnit,
  AtividadeSimplesServiceUnit, IAtividadeSimplesRepositoryUnit,
  AtividadeSimplesRepositoryUnit, IClassificacaoTributariaSimplesRepositoryUnit,
  ClassificacaoTributariaSimplesRepositoryUnit,
  RegimesSimplesNacionalComposition,
  AliquotasSimplesNacionalComposition;

procedure RegisterNextFeatures(const AContainer: TContainer);
begin
  // Autorizacao compartilhada pelas telas Next sobre o callback do host.
  AContainer.RegisterType<IAuthorizationComunicator, TNextAuthorizationComunicator>.AsTransient;
  AContainer.RegisterType<IAuthorizationService, TNextAuthorizationAdapter>.AsSingleton;

  // Sem estado entre chamadas: DatasetId e usuario sao lidos a cada operacao, por isso a instancia unica atende a troca
  // de usuario.
  AContainer.RegisterType<IColumnLayoutPreferences, TColumnLayoutPreferencesRepository>.AsSingleton;

  // A secao e a chave sao recebidas a cada operacao; a instancia unica atende todas as telas.
  AContainer.RegisterType<ILocalPreferences, TWindowsRegistryLocalPreferences>.AsSingleton;

  // O registro de processos usa a conexao do Setup e e resolvido a cada preparacao da empresa.
  AContainer.RegisterType<IProcessosRepository, ProcessosRepository>.AsSingleton;
  AContainer.RegisterType<IConfiguracoesRepository, ConfiguracoesRepository>.AsSingleton;
  AContainer.RegisterType<IProcessosProvider, TProcessosProvider>.AsSingleton;
  AContainer.RegisterType<IRegistrarProcessosUseCase, RegistrarProcessosUseCase>.AsTransient;


  // Repositorio e casos de uso sem estado usam a conexao e a sessao do Setup; a instancia unica pode ser reutilizada
  // por qualquer tela.
  AContainer.RegisterType<IEmpresasRepository, EmpresasRepository>.AsSingleton;
  AContainer.RegisterType<ListarEmpresasUseCase>.AsSingleton;

  // Grupos Fiscais: repositorio, casos de uso e definicao da consulta.
  TGruposFiscaisComposition.Registrar(AContainer);

  // Repositorios e casos de uso de leitura nao guardam estado e leem a conexao do Setup.
  AContainer.RegisterType<IOperacoesFiscaisIbsCbsRepository, OperacoesFiscaisIbsCbsRepository>.AsSingleton;
  AContainer.RegisterType<ObterOperacaoFiscalIbsCbsPorIdUseCase>.AsSingleton;

  // Operacoes Internas: repositorio, casos de uso e definicao da consulta.
  TOperacoesInternasComposition.Registrar(AContainer);

  // OpInternasTiposVendas: repositorios, casos de uso, launcher e Call.
  TOpInternasTiposVendasComposition.Registrar(AContainer);
  // Regras Fiscais RTC: repositorios, casos de uso, resolucao e definicao da consulta.
  TRegrasFiscaisRtcComposition.Registrar(AContainer);

  // A operacao fiscal de IS segue o padrao da IBS/CBS: repositorio e leituras sem estado; a gravacao usa apenas
  // variaveis locais e a instancia unica e do container.
  AContainer.RegisterType<IOperacoesFiscaisIsRepository, OperacoesFiscaisIsRepository>.AsSingleton;
  AContainer.RegisterType<ObterOperacaoFiscalIsPorIdUseCase>.AsSingleton;
  AContainer.RegisterType<SalvarOperacaoFiscalIsUseCase>.AsSingleton;
  AContainer.RegisterType<RemoverOperacaoFiscalIsUseCase>.AsSingleton;
  AContainer.RegisterType<ListarGruposFiscaisIsUseCase>.AsSingleton;

  // Os repositorios cacheaveis guardam o cache por instancia: o construtor de um parametro o inicializa e a instancia
  // unica e reutilizada pelas telas.
  AContainer.RegisterType<IClassificacaoTributariaRepository, ClassificacaoTributariaRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;
  AContainer.RegisterType<ITratamentoClassificacaoRepository, TratamentoClassificacaoRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;
  AContainer.RegisterType<IPercentualReducaoRepository, PercentualReducaoRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;

  // Os casos de uso usam apenas os repositorios e a sessao do Setup; cada tela recebe a propria instancia.
  AContainer.RegisterType<ListarClassificacoesTributariasUseCase>.AsTransient;
  AContainer.RegisterType<ObterClassificacaoTributariaIbsCbsUseCase>.AsTransient;
  AContainer.RegisterType<ObterClassificacaoTributariaIsUseCase>.AsTransient;
  AContainer.RegisterType<ObterTratamentoClassificacaoUseCase>.AsTransient;
  AContainer.RegisterType<ObterPercentualDeReducaoUseCase>.AsTransient;

  // A gravacao usa apenas variaveis locais; o container possui a instancia unica e o apresentador nao a libera.
  AContainer.RegisterType<SalvarOperacaoFiscalIbsCbsUseCase>.AsSingleton;
  AContainer.RegisterType<RemoverOperacaoFiscalIbsCbsUseCase>.AsSingleton;

  // A definicao e transiente: cada tela recebe a propria instancia com o leitor da consulta; o container nao a compartilha.
  AContainer.RegisterType<INextDatasetDefinition<TOperacaoFiscalSelecionada>,
    TOperacoesFiscaisRtcQueryDefinition>.AsTransient;

  // Eventos DF-e: repositorios, casos de uso, validacao e definicao da consulta.
  TEventosDFeComposition.Registrar(AContainer);

  // Regimes do Simples Nacional: repositorio, relogio, casos de uso e definicao da consulta.
  TRegimesSimplesNacionalComposition.Registrar(AContainer);

  // Catalogo de atividades do Simples Nacional: repositorios sem estado usam a conexao do Setup; o servico transiente
  // segue a mesma conexao e o repositorio de classificacao do motor.
  AContainer.RegisterType<IAtividadeSimplesRepository, AtividadeSimplesRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;
  AContainer.RegisterType<IClassificacaoTributariaSimplesRepository,
    ClassificacaoTributariaSimplesRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;
  AContainer.RegisterType<IAtividadeSimplesService, AtividadeSimplesService>.AsTransient;

  // Aliquotas efetivas do Simples Nacional: repositorio, casos de uso e definicao da consulta.
  TAliquotasSimplesNacionalComposition.Registrar(AContainer);

  // Marco fiscal: leitura/escrita e sincronizacao.
  AContainer.RegisterType<IMarcoFiscalRepository, MarcoFiscalRepository>.AsSingleton;
  AContainer.RegisterType<IMarcoFiscalCache, TMarcoFiscalCache>.AsSingleton;
  AContainer.RegisterType<IMarcoFiscalVigenciaResolver, MarcoFiscalVigenciaResolver>.AsTransient;
  AContainer.RegisterType<IInicioVigenciaRtcProvider, InicioVigenciaRtcResolverProvider>.AsSingleton;
  AContainer.RegisterType<IMarcoFiscalApiReader, MarcoFiscalApiReader>.AsTransient;
  AContainer.RegisterType<IHttpJsonClient, TMarcoFiscalHttpJsonClient>.AsTransient;

  // O estado e o lease da sincronizacao usam a mesma linha identificada pela chave da configuracao.
  AContainer.RegisterType<ISincronizacaoConfiguracaoProvider,
    TMarcoFiscalSincronizacaoConfiguracao>.AsSingleton;
  AContainer.RegisterType<ISincronizacaoEstadoRepository,
    SincronizacaoRotinaRepository>.AsSingleton;
  AContainer.RegisterType<ISincronizacaoLockService,
    SincronizacaoRotinaRepository>.AsSingleton;

  AContainer.RegisterType<ISincronizacao, SincronizarMarcosFiscaisUseCase>.AsTransient;
  AContainer.RegisterType<IExecutorSincronizacao, TExecutorSincronizacao>.AsTransient;

  AContainer.RegisterInstance<ITokenDecryptor>(
    TwofishTokenDecryptor.Create(ErpFeaturesFactoryBase.TokenSecretKey));

  AContainer.RegisterType<INextCall, TNextCallMarcoFiscal>(
    'marco.fiscal.sincronizar').AsTransient;

  // Sincronizacao de arquivos fiscais e base da calculadora RTC via ABI Next Call.
  TSincronizacaoDadosFiscaisComposition.Registrar(AContainer);
end;

end.
