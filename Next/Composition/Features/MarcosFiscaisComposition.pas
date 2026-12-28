unit MarcosFiscaisComposition;

interface

uses
  Spring.Container;

type
  TMarcosFiscaisComposition = class
  public
    class procedure Registrar(const AContainer: TContainer); static;
  end;

implementation

uses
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
  MarcoFiscalSincronizacaoConfiguracaoUnit, NextCallContract, NextCallMarcoFiscal;

class procedure TMarcosFiscaisComposition.Registrar(const AContainer: TContainer);
begin
  // Marco fiscal: leitura/escrita e sincronizacao.
  AContainer.RegisterType<IMarcoFiscalRepository, MarcoFiscalRepository>.AsSingleton;
  AContainer.RegisterType<IMarcoFiscalCache, TMarcoFiscalCache>.AsSingleton;
  AContainer.RegisterType<IMarcoFiscalVigenciaResolver,
    MarcoFiscalVigenciaResolver>.AsTransient;
  AContainer.RegisterType<IInicioVigenciaRtcProvider,
    InicioVigenciaRtcResolverProvider>.AsSingleton;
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
  AContainer.RegisterType<INextCall, TNextCallMarcoFiscal>(
    'marco.fiscal.sincronizar').AsTransient;
end;

end.