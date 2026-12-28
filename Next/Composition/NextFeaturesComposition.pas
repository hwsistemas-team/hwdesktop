unit NextFeaturesComposition;

interface

uses
  Spring.Container;

procedure RegisterNextFeatures(const AContainer: TContainer);

implementation

uses
  AuthorizationService, NextAuthorizationAdapter,
  IGruposFiscaisRepositoryUnit, GruposFiscaisRepositoryUnit,
  RemoverGrupoFiscalUseCaseUnit, SalvarGrupoFiscalUseCaseUnit,
  ObterGruposFiscaisUseCaseUnit, ListarGruposFiscaisUseCaseUnit,
  ListarEmpresasUseCaseUnit, IEmpresasRepositoryUnit, EmpresasRepositoryUnit,
  IOperacoesFiscaisIbsCbsRepositoryUnit, OperacoesFiscaisIbsCbsRepositoryUnit,
  IOperacoesInternasRepositoryUnit, OperacoesInternasRepositoryUnit,
  IRegrasFiscaisIbsCbsRepositoryUnit, RegrasFiscaisIbsCbsRepositoryUnit,
  ObterOperacaoFiscalIbsCbsPorIdUseCaseUnit,
  SalvarOperacaoFiscalIbsCbsUseCaseUnit,
  RemoverOperacaoFiscalIbsCbsUseCaseUnit,
  ObterRegraFiscalIbsCbsPorIdUseCaseUnit, RemoverRegraFiscalIbsCbsUseCaseUnit,
  ResolverRegraFiscalIbsCbsUseCaseUnit, IResolverRegraFiscalIbsCbsServiceUnit,
  ResolverRegraFiscalIbsCbsServiceUnit,
  ResolverRegraFiscalIsUseCaseUnit, IResolverRegraFiscalIsServiceUnit,
  ResolverRegraFiscalIsServiceUnit,
  ListarOperacoesInternasUseCaseUnit, ListarRegrasFiscaisUseCaseUnit,
  GruposFiscaisQueryDefinition, OperacoesFiscaisRtcQueryDefinition, RegrasFiscaisRtcQueryDefinition,
  OperacoesInternasQueryDefinition,
  ObterOperacaoInternaPorIdUseCaseUnit, SalvarOperacaoInternaUseCaseUnit,
  RemoverOperacaoInternaUseCaseUnit, DefinirOperacaoInternaPadraoUseCaseUnit,
  ObterUsosOperacaoInternaPadraoUseCaseUnit,
  IOpInternasComTpVendasRepositoryUnit, OpInternasComTpVendasRepositoryUnit,
  ITiposVendasRepositoryUnit, TiposVendasRepositoryUnit,
  ListarOpIntComTpVendasUseCaseUnit, VincularTiposVendasAOpInternaUseCaseUnit,
  VincularOpInternasATipoVendaUseCaseUnit, ListarTiposVendasUseCaseUnit,
  ObterTiposVendasUseCaseUnit, OpInternasTiposVendasView,
  OpInternasTiposVendasComposition, NextCallOpInternasTiposVendas,
  EventosDFeQueryDefinition, NextDatasetDefinition,
  ColumnLayoutPreferences, ColumnLayoutPreferencesRepository,
  LocalPreferences, WindowsRegistryLocalPreferences,
  IConfiguracoesRepositoryUnit, ConfiguracoesRepositoryUnit,
  IProcessosProviderUnit, ProcessosProviderUnit,
  IProcessosRepositoryUnit, ProcessosRepositoryUnit,
  RegistrarProcessosUseCaseUnit,
  IEventosDFeRepositoryUnit, EventosDFeRepositoryUnit,
  IEventoDFe112150RepositoryUnit, EventoDFe112150RepositoryUnit,
  IEventoDFe211130RepositoryUnit, EventoDFe211130RepositoryUnit,
  IEventoDFeTransmissaoRepositoryUnit, EventoDFeTransmissaoRepositoryUnit,
  SalvarEventoDFe112150UseCaseUnit, ObterEventoDFe112150PorIdUseCaseUnit,
  SalvarEventoDFe211130UseCaseUnit, ObterEventoDFe211130PorIdUseCaseUnit,
  RemoverEventoDFeUseCaseUnit, ObterProximoSeqIdEventoDFeUseCaseUnit,
  EventoDFeEnvelopeResolverUnit, TransmitirEventoDFeUseCaseUnit,
  ConsultarSituacaoEventoDFeUseCaseUnit,
  EventosDFeComposition,
  ValidadorItemEventoDFe211130Unit,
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
  SincronizacaoDadosFiscaisContracts, SincronizacaoDadosFiscaisUiAdapter,
  SincronizacaoDadosFiscaisRunner, SincronizacaoDadosFiscaisComposition,
  NextCallFiscalSincDados,
  IDataBaseConnectionUnit, IClassificacaoTributariaRepositoryUnit,
  ClassificacaoTributariaRepositoryUnit, ITratamentoClassificacaoRepositoryUnit,
  TratamentoClassificacaoRepositoryUnit, IPercentualReducaoRepositoryUnit,
  PercentualReducaoRepositoryUnit, ListarClassificacoesTributariasUseCaseUnit,
  ObterClassificacaoTributariaIbsCbsUseCaseUnit, ObterTratamentoClassificacaoUseCaseUnit,
  ObterPercentualDeReducaoUseCaseUnit, SalvarRegraFiscalIbsCbsUseCaseUnit,
  IRegrasFiscaisIsRepositoryUnit, RegrasFiscaisIsRepositoryUnit,
  SalvarRegraFiscalIsUseCaseUnit, ObterRegraFiscalIsPorIdUseCaseUnit,
  ListarRegrasFiscaisIsUseCaseUnit, RemoverRegraFiscalIsUseCaseUnit,
  IOperacoesFiscaisIsRepositoryUnit, OperacoesFiscaisIsRepositoryUnit,
  SalvarOperacaoFiscalIsUseCaseUnit, ObterOperacaoFiscalIsPorIdUseCaseUnit,
  RemoverOperacaoFiscalIsUseCaseUnit, ListarGruposFiscaisIsUseCaseUnit,
  ObterClassificacaoTributariaIsUseCaseUnit,
  IRegimesSimplesRepositoryUnit, RegimesSimplesRepositoryUnit,
  IDataAtualProviderUnit, DataAtualProviderUnit,
  AtividadeSimplesServiceUnit, IAtividadeSimplesRepositoryUnit,
  AtividadeSimplesRepositoryUnit, IClassificacaoTributariaSimplesRepositoryUnit,
  ClassificacaoTributariaSimplesRepositoryUnit,
  ObterRegimeSimplesPorIdUseCaseUnit, ListarRegimesSimplesUseCaseUnit,
  AvaliarSalvarRegimeSimplesUseCaseUnit, SalvarRegimeSimplesUseCaseUnit,
  ExcluirRegimeSimplesUseCaseUnit, ResolverRegimeSimplesUseCaseUnit,
  RegimesSimplesNacionalQueryDefinition,
  IAliquotasEfetivasSimplesRepositoryUnit, AliquotasEfetivasSimplesRepositoryUnit,
  ObterAliquotasEfetivasSimplesPorIdUseCaseUnit, SalvarAliquotasEfetivasSimplesUseCaseUnit,
  ExcluirAliquotasEfetivasSimplesUseCaseUnit, AliquotasSimplesNacionalQueryDefinition;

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


  // A remocao reutiliza a conexao compartilhada do Setup; sem estado, o repositorio fica como instancia unica de posse
  // do container.
  AContainer.RegisterType<IGruposFiscaisRepository, GruposFiscaisRepository>.AsSingleton;
  AContainer.RegisterType<IRemoverGrupoFiscalUseCase, RemoverGrupoFiscalUseCase>.AsTransient;

  // A definicao e transiente: cada tela recebe a propria instancia com o leitor da consulta; o container nao a compartilha.
  AContainer.RegisterType<INextDatasetDefinition<TGrupoSelecionado>,
    TGruposFiscaisQueryDefinition>.AsTransient;

  // Repositorio e casos de uso sem estado usam a conexao e a sessao do Setup; a instancia unica pode ser reutilizada
  // por qualquer tela.
  AContainer.RegisterType<IEmpresasRepository, EmpresasRepository>.AsSingleton;
  AContainer.RegisterType<ListarEmpresasUseCase>.AsSingleton;
  AContainer.RegisterType<ISalvarGrupoFiscalUseCase, SalvarGrupoFiscalUseCase>.AsTransient;

  // Sem interface, a instancia nao e contada por referencia: o container a possui e o apresentador nao a libera.
  AContainer.RegisterType<ObterGrupoFiscalPorIdUseCase>.AsSingleton;

  // Repositorios e casos de uso de leitura nao guardam estado e leem a conexao do Setup.
  AContainer.RegisterType<IOperacoesFiscaisIbsCbsRepository, OperacoesFiscaisIbsCbsRepository>.AsSingleton;
  AContainer.RegisterType<IOperacoesInternasRepository, OperacoesInternasRepository>.AsSingleton;
  AContainer.RegisterType<IRegrasFiscaisIbsCbsRepository, RegrasFiscaisIbsCbsRepository>.AsSingleton;
  AContainer.RegisterType<ObterOperacaoFiscalIbsCbsPorIdUseCase>.AsSingleton;
  AContainer.RegisterType<ListarOperacoesInternasUseCase>.AsSingleton;
  AContainer.RegisterType<ObterOperacaoInternaPorIdUseCase>.AsSingleton;
  AContainer.RegisterType<SalvarOperacaoInternaUseCase>.AsSingleton;
  AContainer.RegisterType<RemoverOperacaoInternaUseCase>.AsSingleton;
  AContainer.RegisterType<IDefinirOperacaoInternaPadraoUseCase, DefinirOperacaoInternaPadraoUseCase>.AsTransient;
  AContainer.RegisterType<IObterUsosOperacaoInternaPadraoUseCase, ObterUsosOperacaoInternaPadraoUseCase>.AsTransient;
  AContainer.RegisterType<INextDatasetDefinition<TOperacaoInternaSelecionada>,
    TOperacoesInternasQueryDefinition>.AsTransient;
  AContainer.RegisterType<IOpInternasComTpVendasRepository, OpInternasComTpVendasRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;
  AContainer.RegisterType<ITiposVendasRepository, TiposVendasRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;
  AContainer.RegisterType<ListarOpInternasComTpVendasUseCase>.AsSingleton;
  AContainer.RegisterType<VincularTiposVendasAOpInternaUseCase>.AsSingleton;
  AContainer.RegisterType<VincularOpInternasATipoVendaUseCase>.AsSingleton;
  AContainer.RegisterType<IListarTiposVendasPermitidasUseCase, ListarTiposVendasUseCase>.AsTransient;
  AContainer.RegisterType<IObterTipoVendaPorIdUseCase, ObterTiposVendasUseCase>.AsTransient;
  AContainer.RegisterType<IOpInternasTiposVendasLauncher, TOpInternasTiposVendasComposition>.AsSingleton;
  AContainer.RegisterType<INextCall, TNextCallOpInternasTiposVendas>(
    NEXT_CALL_OP_INTERNAS_VINCULAR_TIPO_VENDA).AsTransient;
  AContainer.RegisterType<IListarAtualeTodosGruposFiscaisUseCase>.AsSingleton;
  AContainer.RegisterType<ListarRegrasFiscaisUseCase>.AsSingleton;
  AContainer.RegisterType<ObterRegraFiscalIbsCbsPorIdUseCase>.AsSingleton;
  AContainer.RegisterType<RemoverRegraFiscalIbsCbsUseCase>.AsSingleton;

  // As regras fiscais de IS seguem o padrao de IBS/CBS. A gravacao e a remocao recebem a conexao do Setup no
  // construtor, que e o dono da transacao; as leituras e o catalogo de IS nao guardam estado.
  AContainer.RegisterType<IRegrasFiscaisIsRepository, RegrasFiscaisIsRepository>.AsSingleton;
  AContainer.RegisterType<ObterRegraFiscalIsPorIdUseCase>.AsSingleton;
  AContainer.RegisterType<ListarRegrasFiscaisIsUseCase>.AsSingleton;
  AContainer.RegisterType<RemoverRegraFiscalIsUseCase>.AsSingleton;
  AContainer.RegisterType<SalvarRegraFiscalIsUseCase>.AsTransient;
  AContainer.RegisterType<ObterClassificacaoTributariaIsUseCase>.AsTransient;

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
  AContainer.RegisterType<ObterTratamentoClassificacaoUseCase>.AsTransient;
  AContainer.RegisterType<ObterPercentualDeReducaoUseCase>.AsTransient;
  AContainer.RegisterType<SalvarRegraFiscalIbsCbsUseCase>.AsTransient;

  // A gravacao usa apenas variaveis locais; o container possui a instancia unica e o apresentador nao a libera.
  AContainer.RegisterType<SalvarOperacaoFiscalIbsCbsUseCase>.AsSingleton;
  AContainer.RegisterType<RemoverOperacaoFiscalIbsCbsUseCase>.AsSingleton;

  // A definicao e transiente: cada tela recebe a propria instancia com o leitor da consulta; o container nao a compartilha.
  AContainer.RegisterType<INextDatasetDefinition<TOperacaoFiscalSelecionada>,
    TOperacoesFiscaisRtcQueryDefinition>.AsTransient;

  // A consulta de Regras Fiscais da RTC e global e recebe a mesma definicao transiente por tela.
  AContainer.RegisterType<INextDatasetDefinition<TRegraFiscalRtcSelecionada>,
    TRegrasFiscaisRtcQueryDefinition>.AsTransient;

  // A analise consulta os dois repositorios ja registrados; sem estado, o caso de uso fica como instancia unica.
  AContainer.RegisterType<IResolverRegraFiscalIbsCbsService, ResolverRegraFiscalIbsCbsService>.AsTransient;
  AContainer.RegisterType<ResolverRegraFiscalIbsCbsUseCase>.AsSingleton;

  // A analise de IS usa as portas de IS ja registradas; sem estado, o caso de uso fica como instancia unica.
  AContainer.RegisterType<IResolverRegraFiscalIsService, ResolverRegraFiscalIsService>.AsTransient;
  AContainer.RegisterType<ResolverRegraFiscalIsUseCase>.AsSingleton;

  // Eventos DF-e: repositorios e leituras nao guardam estado e usam a conexao do Setup;
  // as gravacoes usam variaveis locais e sao transientes.
  AContainer.RegisterType<IEventosDFeRepository, EventosDFeRepository>.AsSingleton;
  AContainer.RegisterType<IEventoDFe112150Repository, EventoDFe112150Repository>.AsSingleton;
  AContainer.RegisterType<IEventoDFe211130Repository, EventoDFe211130Repository>.AsSingleton;
  // O contrato fiscal e compilado com o DLL; a implementacao ACBr e criada e registrada pela composicao da feature.
  AContainer.RegisterType<IEventoDFeTransmissaoRepository, EventoDFeTransmissaoRepository>.AsSingleton;
  AContainer.RegisterType<ISalvarEventoDFe112150UseCase, SalvarEventoDFe112150UseCase>.AsTransient;
  AContainer.RegisterType<ObterEventoDFe112150PorIdUseCase>.AsSingleton;
  AContainer.RegisterType<ISalvarEventoDFe211130UseCase, SalvarEventoDFe211130UseCase>.AsTransient;
  AContainer.RegisterType<ObterEventoDFe211130PorIdUseCase>.AsSingleton;
  AContainer.RegisterType<IRemoverEventoDFeUseCase, RemoverEventoDFeUseCase>.AsTransient;
  AContainer.RegisterType<IObterProximoSeqIdEventoDFeUseCase, ObterProximoSeqIdEventoDFeUseCase>.AsTransient;
  // A resolucao do envelope usa a empresa da sessao; a transmissao usa a conexao e os repositorios do Setup.
  AContainer.RegisterType<IEventoDFeEnvelopeResolver, EventoDFeEnvelopeResolver>.AsSingleton;
  AContainer.RegisterType<TransmitirEventoDFeUseCase>.AsSingleton;
  AContainer.RegisterType<ConsultarSituacaoEventoDFeUseCase>.AsSingleton;

  // A definicao e transiente: cada tela recebe a propria instancia com o leitor da consulta; o container nao a compartilha.
  AContainer.RegisterType<INextDatasetDefinition<TEventoDFeSelecionado>,
    TEventosDFeQueryDefinition>.AsTransient;

  TEventosDFeComposition.Registrar(AContainer);

  // Regimes do Simples Nacional: repositorio e relogio compartilhados; os casos de uso sao transientes e o
  // apresentador mantem a instancia pela interface ate a tela ser liberada.
  AContainer.RegisterType<IRegimesSimplesRepository, RegimesSimplesRepository>.AsSingleton;
  AContainer.RegisterType<IDataAtualProvider, DataAtualProvider>.AsSingleton;
  AContainer.RegisterType<IObterRegimeSimplesPorIdUseCase, ObterRegimeSimplesPorIdUseCase>.AsTransient;
  AContainer.RegisterType<IListarRegimesSimplesUseCase, ListarRegimesSimplesUseCase>.AsTransient;
  AContainer.RegisterType<IAvaliarSalvarRegimeSimplesUseCase, AvaliarSalvarRegimeSimplesUseCase>.AsTransient;
  AContainer.RegisterType<ISalvarRegimeSimplesUseCase, SalvarRegimeSimplesUseCase>.AsTransient;
  AContainer.RegisterType<IExcluirRegimeSimplesUseCase, ExcluirRegimeSimplesUseCase>.AsTransient;
  // O contrato A usa o repositorio de regimes e o de empresas, ambos registrados acima; sem estado, e transiente.
  AContainer.RegisterType<IResolverRegimeSimplesUseCase, ResolverRegimeSimplesUseCase>.AsTransient;

  // Catalogo de atividades do Simples Nacional: repositorios sem estado usam a conexao do Setup; o servico transiente
  // segue a mesma conexao e o repositorio de classificacao do motor.
  AContainer.RegisterType<IAtividadeSimplesRepository, AtividadeSimplesRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;
  AContainer.RegisterType<IClassificacaoTributariaSimplesRepository,
    ClassificacaoTributariaSimplesRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;
  AContainer.RegisterType<IAtividadeSimplesService, AtividadeSimplesService>.AsTransient;

  // A definicao e transiente: cada tela recebe a propria instancia com o leitor da consulta; o container nao a compartilha.
  AContainer.RegisterType<INextDatasetDefinition<TRegimeSimplesSelecionado>,
    TRegimesSimplesNacionalQueryDefinition>.AsTransient;

  // Aliquotas efetivas do Simples Nacional: o repositorio nao guarda estado entre chamadas; os casos de uso sao
  // transientes e recebem a conexao e a sessao do Setup.
  AContainer.RegisterType<IAliquotasEfetivasSimplesRepository,
    AliquotasEfetivasSimplesRepository>.AsSingleton;
  AContainer.RegisterType<IObterAliquotasEfetivasSimplesPorIdUseCase,
    ObterAliquotasEfetivasSimplesPorIdUseCase>.AsTransient;
  AContainer.RegisterType<ISalvarAliquotasEfetivasSimplesUseCase,
    SalvarAliquotasEfetivasSimplesUseCase>.AsTransient;
  AContainer.RegisterType<IExcluirAliquotasEfetivasSimplesUseCase,
    ExcluirAliquotasEfetivasSimplesUseCase>.AsTransient;

  // A definicao e transiente: cada tela recebe a propria instancia com o leitor da consulta; o container nao a compartilha.
  AContainer.RegisterType<INextDatasetDefinition<TAliquotasSimplesNacionalSelecionado>,
    TAliquotasSimplesNacionalQueryDefinition>.AsTransient;

  // A validacao do item nao guarda estado; a instancia transiente e entregue a fabrica do editor.
  AContainer.RegisterType<IValidadorItemEventoDFe211130, ValidadorItemEventoDFe211130>.AsTransient;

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
  AContainer.RegisterType<ISincronizacaoDadosFiscaisFactory,
    TSincronizacaoDadosFiscaisComposition>.AsSingleton;
  AContainer.RegisterType<ISincronizacaoDadosFiscaisUi,
    TNextSincronizacaoDadosFiscaisUi>.AsSingleton;
  AContainer.RegisterType<ISincronizacaoDadosFiscaisRunner,
    TSincronizacaoDadosFiscaisRunner>.AsTransient;
  AContainer.RegisterType<INextCall, TNextCallFiscalSincDadosComandarAtualizacao>(
    NEXT_CALL_FISCAL_SINC_COMANDAR).AsTransient;
  AContainer.RegisterType<INextCall, TNextCallFiscalSincDadosResolverAtualizacao>(
    NEXT_CALL_FISCAL_SINC_RESOLVER).AsTransient;
end;

end.
