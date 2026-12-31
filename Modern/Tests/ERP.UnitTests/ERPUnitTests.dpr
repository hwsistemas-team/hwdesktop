program ERPUnitTests;

{$IFDEF TESTINSIGHT}
  {$IFNDEF CI}
    {$DEFINE USE_TESTINSIGHT}
  {$ENDIF}
{$ENDIF}

{$IFNDEF USE_TESTINSIGHT}
{$APPTYPE CONSOLE}
{$ENDIF}
{$STRONGLINKTYPES ON}

uses
  FastMM5,
  DUnitX.MemoryLeakMonitor.FastMM5,
  System.SysUtils,
  {$IFDEF USE_TESTINSIGHT}
  TestInsight.DUnitX,
  {$ELSE}
  DUnitX.Loggers.Console,
  DUnitX.Loggers.XML.NUnit,
  {$ENDIF }
  DUnitX.TestFramework,
  FakeTransactionUnit in 'Support\Fakes\FakeTransactionUnit.pas',
  FakeDatabaseConnectionUnit in 'Support\Fakes\FakeDatabaseConnectionUnit.pas',
  StubNFSeRepositoryUnit in 'Support\Fakes\StubNFSeRepositoryUnit.pas',
  StubTributosDFeRepositoryUnit in 'Support\Fakes\StubTributosDFeRepositoryUnit.pas',
  StubOperacoesFiscaisIbsCbsRepositoryUnit in 'Support\Fakes\StubOperacoesFiscaisIbsCbsRepositoryUnit.pas',
  StubRegrasFiscaisIbsCbsRepositoryUnit in 'Support\Fakes\StubRegrasFiscaisIbsCbsRepositoryUnit.pas',
  StubRegrasFiscaisIsRepositoryUnit in 'Support\Fakes\StubRegrasFiscaisIsRepositoryUnit.pas',
  StubGruposFiscaisRepositoryUnit in 'Support\Fakes\StubGruposFiscaisRepositoryUnit.pas',
  StubClassificacaoTributariaRepositoryUnit in 'Support\Fakes\StubClassificacaoTributariaRepositoryUnit.pas',
  StubOperacoesFiscaisIsRepositoryUnit in 'Support\Fakes\StubOperacoesFiscaisIsRepositoryUnit.pas',
  FakeAtualizarSituacaoNFSeServiceUnit in 'Support\Fakes\FakeAtualizarSituacaoNFSeServiceUnit.pas',
  FakeHttpJsonClientUnit in 'Support\Fakes\FakeHttpJsonClientUnit.pas',
  FakeConfiguracoesRepositoryUnit in 'Support\Fakes\FakeConfiguracoesRepositoryUnit.pas',
  FakeControleVersaoCalculadoraApiUnit in 'Support\Fakes\FakeControleVersaoCalculadoraApiUnit.pas',
  FakeSincronizadorCalculadoraServiceUnit in 'Support\Fakes\FakeSincronizadorCalculadoraServiceUnit.pas',
  FakeEventoDFeFiscalGatewayUnit in 'Support\Fakes\FakeEventoDFeFiscalGatewayUnit.pas',
  Test_ReverterAutorizacaoPortalNFSeUseCase in 'Application\UseCases\Test_ReverterAutorizacaoPortalNFSeUseCase.pas',
  Test_ControleVersaoCalculadoraApi in 'Adapters\Test_ControleVersaoCalculadoraApi.pas',
  Test_JsonQueryResult in 'Adapters\Test_JsonQueryResult.pas',
  Test_CalculadoraApiReader in 'Adapters\Test_CalculadoraApiReader.pas',
  Test_ObterAtualizacaoCalculadoraUseCase in 'Application\UseCases\Test_ObterAtualizacaoCalculadoraUseCase.pas',
  Test_SincronizarCalculadoraUseCase in 'Application\UseCases\Test_SincronizarCalculadoraUseCase.pas',
  Test_SincronizarDadosFiscaisSemCalculadora in 'Application\UseCases\Test_SincronizarDadosFiscaisSemCalculadora.pas',
  Test_SincronizacaoCalculadoraLockService in 'Domain\Services\Test_SincronizacaoCalculadoraLockService.pas',
  Test_SincronizadorCalculadoraService in 'Domain\Services\Test_SincronizadorCalculadoraService.pas',
  Test_OperacaoFiscalCondicaoEtd in 'Domain\Entities\Test_OperacaoFiscalCondicaoEtd.pas',
  Test_TributoDFeIbsCbsEtdTribSN in 'Domain\Entities\Test_TributoDFeIbsCbsEtdTribSN.pas',
  Test_ResolverRegraFiscalIbsCbsService in 'Domain\Services\Test_ResolverRegraFiscalIbsCbsService.pas',
  Test_ResolverRegraFiscalIsService in 'Domain\Services\Test_ResolverRegraFiscalIsService.pas',
  Test_SalvarOperacaoFiscalIbsCbsUseCase in 'Application\UseCases\Test_SalvarOperacaoFiscalIbsCbsUseCase.pas',
  Test_SalvarRegraFiscalIsUseCase in 'Application\UseCases\Test_SalvarRegraFiscalIsUseCase.pas',
  Test_SalvarOperacaoFiscalIsUseCase in 'Application\UseCases\Test_SalvarOperacaoFiscalIsUseCase.pas',
  Test_ListarGruposFiscaisUseCase in 'Application\UseCases\Test_ListarGruposFiscaisUseCase.pas',
  FakeDataAtualProviderUnit in 'Support\Fakes\FakeDataAtualProviderUnit.pas',
  StubRegimesSimplesRepositoryUnit in 'Support\Fakes\StubRegimesSimplesRepositoryUnit.pas',
  Test_RegimeSimplesTypes in 'Domain\Types\Test_RegimeSimplesTypes.pas',
  Test_RegimeSimplesService in 'Domain\Services\Test_RegimeSimplesService.pas',
  Test_RegimeSimplesValidacaoFactory in 'Domain\Services\Test_RegimeSimplesValidacaoFactory.pas',
  Test_SalvarRegimeSimplesUseCase in 'Application\UseCases\Test_SalvarRegimeSimplesUseCase.pas',
  Test_AvaliarSalvarRegimeSimplesUseCase in 'Application\UseCases\Test_AvaliarSalvarRegimeSimplesUseCase.pas',
  Test_ExcluirRegimeSimplesUseCase in 'Application\UseCases\Test_ExcluirRegimeSimplesUseCase.pas',
  Test_ObterRegimeSimplesPorIdUseCase in 'Application\UseCases\Test_ObterRegimeSimplesPorIdUseCase.pas',
  Test_ResolverRegimeSimplesUseCase in 'Application\UseCases\Test_ResolverRegimeSimplesUseCase.pas',
  Test_ResolverRegimeDocumentoUseCase in 'Application\UseCases\SimplesNacional\Test_ResolverRegimeDocumentoUseCase.pas',
  Test_ResolverTributosRtcItemUseCase in 'Application\UseCases\TributosDFe\Test_ResolverTributosRtcItemUseCase.pas',
  Test_ResolverTributosRtcItemTabelaNt in 'Application\UseCases\TributosDFe\Test_ResolverTributosRtcItemTabelaNt.pas',
  Test_ObterAtividadeSimplesEmitenteUseCase in 'Application\UseCases\TributosDFe\Test_ObterAtividadeSimplesEmitenteUseCase.pas',
  Test_SituacaoSimplesDocumentoService in 'Domain\Services\TributosDFe\Test_SituacaoSimplesDocumentoService.pas',
  Test_ExigenciaGruposRtcService in 'Domain\Services\TributosDFe\Test_ExigenciaGruposRtcService.pas',
  Test_CustoEntradaRtcService in 'Domain\Services\TributosDFe\Test_CustoEntradaRtcService.pas',
  Test_TipoRegraInclusaoService in 'Domain\Services\TributosDFe\Test_TipoRegraInclusaoService.pas',
  Test_TributacaoSimplesMapper in 'Domain\Services\TributosDFe\Test_TributacaoSimplesMapper.pas',
  Test_ValidarTotaisTributacaoSimplesService in 'Domain\Services\TributosDFe\Test_ValidarTotaisTributacaoSimplesService.pas',
  PresencaGruposXmlNFeServiceUnit in '..\..\ERP.Features\Core\Domain\Services\TributosDFe\PresencaGruposXmlNFeServiceUnit.pas',
  Test_PresencaGruposXmlNFeService in 'Domain\Services\TributosDFe\Test_PresencaGruposXmlNFeService.pas',
  Test_ValidarIbsSimplesRegimeEmissaoService in 'Domain\Services\TributosDFe\Test_ValidarIbsSimplesRegimeEmissaoService.pas',
  Test_ValidarIcmsItensEmissaoNFCeService in 'Domain\Services\TributosDFe\Test_ValidarIcmsItensEmissaoNFCeService.pas',
  Test_ValidarDevolucaoGruposRtcService in 'Domain\Services\TributosDFe\Test_ValidarDevolucaoGruposRtcService.pas',
  Test_ListarRegimesSimplesUseCase in 'Application\UseCases\Test_ListarRegimesSimplesUseCase.pas',
  StubAliquotasEfetivasSimplesRepositoryUnit in 'Support\Fakes\StubAliquotasEfetivasSimplesRepositoryUnit.pas',
  Test_AliquotasEfetivasSimplesValidacao in 'Domain\Validation\Test_AliquotasEfetivasSimplesValidacao.pas',
  Test_SalvarAliquotasEfetivasSimplesUseCase in 'Application\UseCases\Test_SalvarAliquotasEfetivasSimplesUseCase.pas',
  Test_ObterAliquotasEfetivasSimplesPorIdUseCase in 'Application\UseCases\Test_ObterAliquotasEfetivasSimplesPorIdUseCase.pas',
  Test_ExcluirAliquotasEfetivasSimplesUseCase in 'Application\UseCases\Test_ExcluirAliquotasEfetivasSimplesUseCase.pas',
  Test_ObterLinhaAliquotasSimplesUseCase in 'Application\UseCases\Test_ObterLinhaAliquotasSimplesUseCase.pas',
  Test_CalcularTributosNFSeService in 'Application\Services\Test_CalcularTributosNFSeService.pas',
  Test_ConformidadeCalculadoraPisCofins in 'Application\Services\Test_ConformidadeCalculadoraPisCofins.pas',
  Test_NFSeCalculoAplicadorService in 'Domain\Services\Test_NFSeCalculoAplicadorService.pas',
  Test_AjustarRetencaoPisCofinsNFSeService in 'Domain\Services\Test_AjustarRetencaoPisCofinsNFSeService.pas',
  Test_ValidadorItemEventoDFe211130 in 'Application\Services\Test_ValidadorItemEventoDFe211130.pas',
  ObterProximoSeqIdEventoDFeUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\EventosDFe\ObterProximoSeqIdEventoDFeUseCaseUnit.pas',
  SalvarEventoDFe112150UseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\EventosDFe\SalvarEventoDFe112150UseCaseUnit.pas',
  ObterEventoDFe112150PorIdUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\EventosDFe\ObterEventoDFe112150PorIdUseCaseUnit.pas',
  SalvarEventoDFe211130UseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\EventosDFe\SalvarEventoDFe211130UseCaseUnit.pas',
  ObterEventoDFe211130PorIdUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\EventosDFe\ObterEventoDFe211130PorIdUseCaseUnit.pas',
  RemoverEventoDFeUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\EventosDFe\RemoverEventoDFeUseCaseUnit.pas',
  TransmitirEventoDFeUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\EventosDFe\TransmitirEventoDFeUseCaseUnit.pas',
  ConsultarSituacaoEventoDFeUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\EventosDFe\ConsultarSituacaoEventoDFeUseCaseUnit.pas',
  EventoDFeConsultaDecisaoUnit in '..\..\ERP.Features\Core\Application\Services\EventosDFe\EventoDFeConsultaDecisaoUnit.pas',
  EventoDFeConclusaoTentativaUnit in '..\..\ERP.Features\Core\Application\Services\EventosDFe\EventoDFeConclusaoTentativaUnit.pas',
  ListarGruposFiscaisUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\GruposFiscais\ListarGruposFiscaisUseCaseUnit.pas',
  ListarGruposFiscaisIsUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\GruposFiscais\ListarGruposFiscaisIsUseCaseUnit.pas',
  FakeTokenDecryptorUnit in 'Support\Fakes\FakeTokenDecryptorUnit.pas',
  StubSessionContextUnit in 'Support\Fakes\StubSessionContextUnit.pas',
  StubEventosDFeRepositoryUnit in 'Support\Fakes\StubEventosDFeRepositoryUnit.pas',
  StubEventoDFe112150RepositoryUnit in 'Support\Fakes\StubEventoDFe112150RepositoryUnit.pas',
  StubEventoDFe211130RepositoryUnit in 'Support\Fakes\StubEventoDFe211130RepositoryUnit.pas',
  StubEventoDFeTransmissaoRepositoryUnit in 'Support\Fakes\StubEventoDFeTransmissaoRepositoryUnit.pas',
  StubEmpresasRepositoryUnit in 'Support\Fakes\StubEmpresasRepositoryUnit.pas',
  Test_SalvarEventoDFe112150UseCase in 'Application\UseCases\Test_SalvarEventoDFe112150UseCase.pas',
  Test_ObterEventoDFe112150PorIdUseCase in 'Application\UseCases\Test_ObterEventoDFe112150PorIdUseCase.pas',
  Test_SalvarEventoDFe211130UseCase in 'Application\UseCases\Test_SalvarEventoDFe211130UseCase.pas',
  Test_ObterEventoDFe211130PorIdUseCase in 'Application\UseCases\Test_ObterEventoDFe211130PorIdUseCase.pas',
  Test_RemoverEventoDFeUseCase in 'Application\UseCases\Test_RemoverEventoDFeUseCase.pas',
  Test_ObterProximoSeqIdEventoDFeUseCase in 'Application\UseCases\Test_ObterProximoSeqIdEventoDFeUseCase.pas',
  Test_TransmitirEventoDFeUseCase in 'Application\UseCases\Test_TransmitirEventoDFeUseCase.pas',
  Test_ConsultarSituacaoEventoDFeUseCase in 'Application\UseCases\Test_ConsultarSituacaoEventoDFeUseCase.pas',
  Test_EventoDFeEnvelopeResolver in 'Application\Services\Test_EventoDFeEnvelopeResolver.pas',
  Test_EventoDFe211130Itens in 'Domain\Entities\Test_EventoDFe211130Itens.pas',
  Test_EventoDFeEtd in 'Domain\Entities\Test_EventoDFeEtd.pas',
  Test_EventoDFeMetadata in 'Domain\Validation\Test_EventoDFeMetadata.pas',
  Test_EventoDFeStatus in 'Domain\Types\Test_EventoDFeStatus.pas',
  Test_TipoEventoDFeTpAutor in 'Domain\Types\Test_TipoEventoDFeTpAutor.pas',
  Test_EventoDFeEvidenciaDoLote in 'Domain\Types\Test_EventoDFeEvidenciaDoLote.pas',
  Test_EstadosService in 'Domain\Services\Test_EstadosService.pas',
  Test_NFSeXInfComp in 'Domain\Entities\Test_NFSeXInfComp.pas',
  Test_NFSePCCorteSit in 'Domain\Entities\Test_NFSePCCorteSit.pas',
  StubConfiguracaoNFSeServiceUnit in 'Support\Fakes\StubConfiguracaoNFSeServiceUnit.pas',
  Test_IniciarSubstuicaoNFSeXInfComp in 'Application\UseCases\Test_IniciarSubstuicaoNFSeXInfComp.pas',
  Test_ValidacaoNFSeSalvarRascunhoXInfComp in 'Application\UseCases\Test_ValidacaoNFSeSalvarRascunhoXInfComp.pas',
  Test_TributosDFeServiceGetGrupoIbsCbs in 'Domain\Services\Test_TributosDFeServiceGetGrupoIbsCbs.pas',
  Test_ValidacaoNFSeFactoryIbsCbs in 'Application\UseCases\Test_ValidacaoNFSeFactoryIbsCbs.pas',
  FakeCalculoTributosNFSeUnit in 'Support\Fakes\FakeCalculoTributosNFSeUnit.pas',
  Test_RemoverNFSeOSUseCase in 'Application\UseCases\Test_RemoverNFSeOSUseCase.pas',
  Test_ChecarPossivelRetencaoNFSeUseCase in 'Application\UseCases\Test_ChecarPossivelRetencaoNFSeUseCase.pas',
  Test_SubstituicaoNFSeVirada in 'Application\UseCases\Test_SubstituicaoNFSeVirada.pas',
  CriarNFSeAgrupadasInputUnit in '..\..\ERP.Features\Core\Application\InputPorts\NFSe\CriarNFSeAgrupadasInputUnit.pas',
  ResultadoOperacaoDFeUnit in '..\..\ERP.Features\Core\Domain\Types\DFe\ResultadoOperacaoDFeUnit.pas',
  CodigosErroValidacao in '..\..\Fiscal.Calculos\Core\Domain\Constants\CodigosErroValidacao.pas',
  Test_CriarEmitirNFSeAgrupadasUseCase in 'Application\UseCases\Test_CriarEmitirNFSeAgrupadasUseCase.pas',
  StubSituacaoTributariaRepositoryUnit in 'Support\Fakes\StubSituacaoTributariaRepositoryUnit.pas',
  StubTratamentoClassificacaoRepositoryUnit in 'Support\Fakes\StubTratamentoClassificacaoRepositoryUnit.pas',
  Test_PrepararNFSeParaEmissaoServiceIndicador in 'Application\Services\Test_PrepararNFSeParaEmissaoServiceIndicador.pas',
  FakeErrorLoggerUnit in 'Support\Fakes\FakeErrorLoggerUnit.pas',
  FakeMarcoFiscalRepositoryUnit in 'Support\Fakes\FakeMarcoFiscalRepositoryUnit.pas',
  FakeMarcoFiscalApiReaderUnit in 'Support\Fakes\FakeMarcoFiscalApiReaderUnit.pas',
  FakeSincronizacaoEstadoRepositoryUnit in 'Support\Fakes\FakeSincronizacaoEstadoRepositoryUnit.pas',
  FakeContextoSincronizacaoUnit in 'Support\Fakes\FakeContextoSincronizacaoUnit.pas',
  FakeSincronizacaoLockServiceUnit in 'Support\Fakes\FakeSincronizacaoLockServiceUnit.pas',
  FakeMarcoFiscalCacheUnit in 'Support\Fakes\FakeMarcoFiscalCacheUnit.pas',
  FakeInicioVigenciaRtcProviderUnit in 'Support\Fakes\FakeInicioVigenciaRtcProviderUnit.pas',
  FakeMarcoFiscalVigenciaResolverUnit in 'Support\Fakes\FakeMarcoFiscalVigenciaResolverUnit.pas',
  FakeDecisaoCortePisCofinsServiceUnit in 'Support\Fakes\FakeDecisaoCortePisCofinsServiceUnit.pas',
  Test_MarcoFiscalTypes in 'Domain\Types\Test_MarcoFiscalTypes.pas',
  Test_SincronizacaoTypes in 'Domain\Types\Test_SincronizacaoTypes.pas',
  Test_MarcoFiscalPadraoRegistry in 'Domain\Services\Test_MarcoFiscalPadraoRegistry.pas',
  Test_VigenciaRtcMarcoFiscal in 'Domain\Services\Test_VigenciaRtcMarcoFiscal.pas',
  Test_MarcoFiscalVigenciaResolver in 'Domain\Services\Test_MarcoFiscalVigenciaResolver.pas',
  Test_MarcoFiscalCache in 'Domain\Services\Test_MarcoFiscalCache.pas',
  Test_DecisaoCortePisCofinsService in 'Domain\Services\Test_DecisaoCortePisCofinsService.pas',
  Test_MarcoFiscalApiReader in 'Adapters\Test_MarcoFiscalApiReader.pas',
  Test_MarcoFiscalApiReaderOrigem in 'Adapters\Test_MarcoFiscalApiReaderOrigem.pas',
  Test_MarcoFiscalHttpJsonClient in 'Adapters\Test_MarcoFiscalHttpJsonClient.pas',
  Test_SincronizarMarcosFiscaisUseCase in 'Application\UseCases\Test_SincronizarMarcosFiscaisUseCase.pas',
  Test_DateTimeServiceUnit in 'Core\Infrastructure\Services\Test_DateTimeServiceUnit.pas',
  MarcoFiscalConstantsUnit in '..\..\ERP.Features\Core\Domain\Constants\Fiscal\MarcoFiscalConstantsUnit.pas',
  MarcoFiscalTypesUnit in '..\..\ERP.Features\Core\Domain\Types\Fiscal\MarcoFiscalTypesUnit.pas',
  SincronizacaoTypesUnit in '..\..\ERP.Features\Core\Domain\Types\Sincronizacao\SincronizacaoTypesUnit.pas',
  MarcoFiscalEtdUnit in '..\..\ERP.Features\Core\Domain\Entities\Fiscal\MarcoFiscalEtdUnit.pas',
  IMarcoFiscalApiReaderUnit in '..\..\ERP.Features\Core\Domain\Ports\IMarcoFiscalApiReaderUnit.pas',
  IMarcoFiscalRepositoryUnit in '..\..\ERP.Features\Core\Domain\Ports\IMarcoFiscalRepositoryUnit.pas',
  ISincronizacaoEstadoRepositoryUnit in '..\..\ERP.Features\Core\Domain\Ports\ISincronizacaoEstadoRepositoryUnit.pas',
  ISincronizacaoUnit in '..\..\ERP.Features\Core\Domain\Ports\ISincronizacaoUnit.pas',
  IExecutorSincronizacaoUnit in '..\..\ERP.Features\Core\Domain\Ports\IExecutorSincronizacaoUnit.pas',
  IMarcoFiscalVigenciaResolverUnit in '..\..\ERP.Features\Core\Domain\Services\Fiscal\IMarcoFiscalVigenciaResolverUnit.pas',
  MarcoFiscalPadraoRegistryUnit in '..\..\ERP.Features\Core\Domain\Services\Fiscal\MarcoFiscalPadraoRegistryUnit.pas',
  MarcoFiscalVigenciaResolverUnit in '..\..\ERP.Features\Core\Domain\Services\Fiscal\MarcoFiscalVigenciaResolverUnit.pas',
  IMarcoFiscalCacheUnit in '..\..\ERP.Features\Core\Domain\Services\Fiscal\IMarcoFiscalCacheUnit.pas',
  MarcoFiscalCacheUnit in '..\..\ERP.Features\Core\Domain\Services\Fiscal\MarcoFiscalCacheUnit.pas',
  InicioVigenciaRtcResolverProviderUnit in '..\..\ERP.Features\Core\Domain\Services\Fiscal\InicioVigenciaRtcResolverProviderUnit.pas',
  DecisaoCortePisCofinsTypesUnit in '..\..\ERP.Features\Core\Domain\Types\Fiscal\DecisaoCortePisCofinsTypesUnit.pas',
  IDecisaoCortePisCofinsServiceUnit in '..\..\ERP.Features\Core\Domain\Services\Fiscal\IDecisaoCortePisCofinsServiceUnit.pas',
  DecisaoCortePisCofinsServiceUnit in '..\..\ERP.Features\Core\Domain\Services\Fiscal\DecisaoCortePisCofinsServiceUnit.pas',
  MarcoFiscalRepositoryUnit in '..\..\ERP.Features\Adapters\Secondary\Repositories\MarcoFiscalRepositoryUnit.pas',
  SincronizacaoRotinaRepositoryUnit in '..\..\ERP.Features\Adapters\Secondary\Repositories\SincronizacaoRotinaRepositoryUnit.pas',
  MarcoFiscalApiReaderUnit in '..\..\ERP.Features\Adapters\Secondary\Services\MarcoFiscalApiReaderUnit.pas',
  MarcoFiscalHttpJsonClientUnit in '..\..\ERP.Features\Adapters\Secondary\Services\MarcoFiscalHttpJsonClientUnit.pas',
  NetHttpJsonClientUnit in '..\..\Adapters\Secondary\Services\HttpJsonClient\NetHttpJsonClientUnit.pas',
  SincronizarMarcosFiscaisUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\NuvemHW\Fiscal\SincronizarMarcosFiscaisUseCaseUnit.pas',
  ExecutorSincronizacaoUnit in '..\..\ERP.Features\Core\Application\Services\Sincronizacao\ExecutorSincronizacaoUnit.pas',
  Test_ExecutorSincronizacao in 'Adapters\Test_ExecutorSincronizacao.pas',
  Test_SincronizacaoRotinaRepository in 'Adapters\Test_SincronizacaoRotinaRepository.pas',
  Test_MarcoFiscalRepositoryUnit in 'Adapters\Test_MarcoFiscalRepositoryUnit.pas',
  Test_MarcoFiscalSincronizacaoConfiguracao in 'Adapters\Test_MarcoFiscalSincronizacaoConfiguracao.pas',
  InsumoSimplesFixturesUnit in 'Support\Fakes\InsumoSimplesFixturesUnit.pas',
  Test_DecimalCalculoNullable in 'Domain\Services\SimplesNacional\Test_DecimalCalculoNullable.pas',
  Test_SimplesNacionalCalculoService in 'Domain\Services\SimplesNacional\Test_SimplesNacionalCalculoService.pas',
  CargaSimplesNacionalTesteUnit in 'Support\Fakes\CargaSimplesNacionalTesteUnit.pas',
  FakeParametrizacaoSimplesNacionalRepositoryUnit in 'Support\Fakes\FakeParametrizacaoSimplesNacionalRepositoryUnit.pas',
  StubClassificacaoTributariaSimplesRepositoryUnit in 'Support\Fakes\StubClassificacaoTributariaSimplesRepositoryUnit.pas',
  StubAtividadeSimplesRepositoryUnit in 'Support\Fakes\StubAtividadeSimplesRepositoryUnit.pas',
  StubAtividadeSimplesServiceUnit in 'Support\Fakes\StubAtividadeSimplesServiceUnit.pas',
  Test_ParametroCalculoSimplesService in 'Domain\Services\SimplesNacional\Test_ParametroCalculoSimplesService.pas',
  Test_AtividadeSimplesService in 'Domain\Services\SimplesNacional\Test_AtividadeSimplesService.pas',
  FakeFonteRequisicaoSimplesUnit in 'Support\Fakes\FakeFonteRequisicaoSimplesUnit.pas',
  Test_CalculoSimplesUnificadoService in 'Application\UseCases\SimplesNacional\Test_CalculoSimplesUnificadoService.pas',
  Test_EscolhaParAliquotasService in 'Domain\Services\SimplesNacional\Test_EscolhaParAliquotasService.pas',
  Test_SimplesNacionalNaoAssistidoService in 'Application\UseCases\SimplesNacional\Test_SimplesNacionalNaoAssistidoService.pas',
  Test_ClassificacaoTributariaSimplesRepositoryGuard in 'Application\UseCases\SimplesNacional\Test_ClassificacaoTributariaSimplesRepositoryGuard.pas',
  BcdTestSupportUnit in '..\Common\Services\BcdTestSupportUnit.pas',
  BaseSqlLoggerUnit in '..\..\Core\Infrastructure\Logging\BaseSqlLoggerUnit.pas',
  Test_BcdNullable in 'Domain\Types\Test_BcdNullable.pas',
  Test_BcdService in 'Domain\Types\Test_BcdService.pas',
  Test_ParametersBuilderBcd in 'Core\Infrastructure\Data\Test_ParametersBuilderBcd.pas',
  Test_QueryResultBcd in 'Core\Infrastructure\Data\Test_QueryResultBcd.pas',
  Test_BaseSqlLoggerBcd in 'Core\Infrastructure\Logging\Test_BaseSqlLoggerBcd.pas',
  Test_EntityValidatorBcd in 'Core\Infrastructure\Services\Test_EntityValidatorBcd.pas',
  TipoOperacaoInternaPadraoEnumUnit in '..\..\ERP.Features\Core\Domain\Types\TipoOperacaoInternaPadraoEnumUnit.pas',
  OperacaoInternaTypesUnit in '..\..\ERP.Features\Core\Domain\Types\OperacaoInternaTypesUnit.pas',
  OperacaoInternaValidacaoFactoryUnit in '..\..\ERP.Features\Core\Application\UseCases\OperacoesInternas\OperacaoInternaValidacaoFactoryUnit.pas',
  SalvarOperacaoInternaUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\OperacoesInternas\SalvarOperacaoInternaUseCaseUnit.pas',
  RemoverOperacaoInternaUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\OperacoesInternas\RemoverOperacaoInternaUseCaseUnit.pas',
  DefinirOperacaoInternaPadraoUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\OperacoesInternas\DefinirOperacaoInternaPadraoUseCaseUnit.pas',
  ObterUsosOperacaoInternaPadraoUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\OperacoesInternas\ObterUsosOperacaoInternaPadraoUseCaseUnit.pas',
  Test_OperacaoInternaPadraoUseCases in 'Application\UseCases\Test_OperacaoInternaPadraoUseCases.pas',
  Test_SalvarOperacaoInternaUseCase in 'Application\UseCases\Test_SalvarOperacaoInternaUseCase.pas',
  AliquotaNominalConstantsUnit in '..\..\ERP.Features\Core\Domain\Constants\Fiscal\AliquotaNominalConstantsUnit.pas',
  AliquotaNominalTypesUnit in '..\..\ERP.Features\Core\Domain\Types\Fiscal\AliquotaNominalTypesUnit.pas',
  AliquotaNominalEtdUnit in '..\..\ERP.Features\Core\Domain\Entities\Fiscal\AliquotaNominalEtdUnit.pas',
  AliquotaNominalMetadataUnit in '..\..\ERP.Features\Core\Domain\Metadata\AliquotaNominalMetadataUnit.pas',
  IAliquotaNominalRepositoryUnit in '..\..\ERP.Features\Core\Domain\Ports\IAliquotaNominalRepositoryUnit.pas',
  AliquotaNominalValidacaoFactoryUnit in '..\..\ERP.Features\Core\Domain\Services\Fiscal\AliquotaNominalValidacaoFactoryUnit.pas',
  AliquotaNominalVigenciaServiceUnit in '..\..\ERP.Features\Core\Domain\Services\Fiscal\AliquotaNominalVigenciaServiceUnit.pas',
  ObterAliquotaNominalPorIdUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\AliquotasNominais\ObterAliquotaNominalPorIdUseCaseUnit.pas',
  SalvarAliquotaNominalUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\AliquotasNominais\SalvarAliquotaNominalUseCaseUnit.pas',
  ExcluirAliquotaNominalUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\AliquotasNominais\ExcluirAliquotaNominalUseCaseUnit.pas',
  RevisarAliquotaNominalUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\AliquotasNominais\RevisarAliquotaNominalUseCaseUnit.pas',
  FakeAliquotaNominalRepositoryUnit in 'Support\Fakes\FakeAliquotaNominalRepositoryUnit.pas',
  FakeAliquotasNominaisServiceUnit in 'Support\Fakes\FakeAliquotasNominaisServiceUnit.pas',
  FakeMunicipiosRepositoryUnit in 'Support\Fakes\FakeMunicipiosRepositoryUnit.pas',
  Test_AliquotaNominalValidacao in 'Domain\Validation\Test_AliquotaNominalValidacao.pas',
  Test_SalvarAliquotaNominalUseCase in 'Application\UseCases\Test_SalvarAliquotaNominalUseCase.pas',
  Test_RevisarExcluirAliquotaNominalUseCase in 'Application\UseCases\Test_RevisarExcluirAliquotaNominalUseCase.pas',
  Test_AliquotasNominaisService in 'Domain\Services\Test_AliquotasNominaisService.pas',
  IAliquotaNominalApiReaderUnit in '..\..\ERP.Features\Core\Domain\Ports\IAliquotaNominalApiReaderUnit.pas',
  AliquotaNominalApiReaderUnit in '..\..\ERP.Features\Adapters\Secondary\Services\AliquotaNominalApiReaderUnit.pas',
  AliquotaNominalSincronizacaoConfiguracaoUnit in '..\..\ERP.Features\Adapters\Secondary\Services\AliquotaNominalSincronizacaoConfiguracaoUnit.pas',
  SincronizarAliquotasNominaisUseCaseUnit in '..\..\ERP.Features\Core\Application\UseCases\NuvemHW\Fiscal\SincronizarAliquotasNominaisUseCaseUnit.pas',
  FakeAliquotaNominalApiReaderUnit in 'Support\Fakes\FakeAliquotaNominalApiReaderUnit.pas',
  Test_AliquotaNominalApiReader in 'Adapters\Test_AliquotaNominalApiReader.pas',
  Test_SincronizarAliquotasNominaisUseCase in 'Application\UseCases\Test_SincronizarAliquotasNominaisUseCase.pas';

{ Keep this comment to prevent the IDE from removing the conditional below when adding a unit. }
{$IFNDEF USE_TESTINSIGHT}
var
  Runner: ITestRunner;
  Results: IRunResults;
  Logger: ITestLogger;
  NUnitLogger: ITestLogger;
{$ENDIF}

begin
  ReportMemoryLeaksOnShutdown := True;
{$IFDEF USE_TESTINSIGHT}
  TestInsight.DUnitX.RunRegisteredTests;
{$ELSE}
  try
    TDUnitX.CheckCommandLine;
    Runner := TDUnitX.CreateRunner;
    Runner.UseRTTI := True;
    Runner.FailsOnNoAsserts := False;

    if TDUnitX.Options.ConsoleMode <> TDUnitXConsoleMode.Off then
    begin
      Logger := TDUnitXConsoleLogger.Create(
        TDUnitX.Options.ConsoleMode = TDUnitXConsoleMode.Quiet
      );
      Runner.AddLogger(Logger);
    end;

    NUnitLogger := TDUnitXXMLNUnitFileLogger.Create(TDUnitX.Options.XMLOutputFile);
    Runner.AddLogger(NUnitLogger);

    Results := Runner.Execute;
    if not Results.AllPassed then
      System.ExitCode := EXIT_ERRORS;

    {$IFNDEF CI}
    if TDUnitX.Options.ExitBehavior = TDUnitXExitBehavior.Pause then
    begin
      System.Write('Done.. press <Enter> key to quit.');
      System.Readln;
    end;
    {$ENDIF}
  except
    on E: Exception do
    begin
      System.Writeln(E.ClassName, ': ', E.Message);
      System.ExitCode := EXIT_ERRORS;
    end;
  end;
{$ENDIF}
end.
