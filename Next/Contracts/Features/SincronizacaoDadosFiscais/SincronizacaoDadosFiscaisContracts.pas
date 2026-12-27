unit SincronizacaoDadosFiscaisContracts;

interface

uses
  IProgressObserverUnit,
  AtualizacaoCalculadoraModelUnit,
  ObterArquivosFiscaisModificadosUseCaseUnit,
  ObterAtualizacaoCalculadoraUseCaseUnit,
  ISincronizarDadosFiscaisUseCaseUnit,
  ISincronizarCalculadoraUseCaseUnit;

type
  ISincronizacaoDadosFiscaisFactory = interface
    ['{D7E84A43-4F0F-41A5-8AC3-F7C861C95429}']
    function CreateObterArquivosFiscaisModificadosUseCase: IObterArquivosFiscaisModificadosUseCase;
    function CreateObterAtualizacaoCalculadoraUseCase(
      const AObserver: IProgressObserver): IObterAtualizacaoCalculadoraUseCase;
    function CreateSincronizarDadosFiscaisUseCase(
      const AObserver: IProgressObserver): ISincronizarDadosFiscaisUseCase;
    function CreateSincronizarCalculadoraUseCase(
      const AObserver: IProgressObserver): ISincronizarCalculadoraUseCase;
  end;

  ISincronizacaoDadosFiscaisUi = interface
    ['{7B4C13A2-A037-470C-8D2B-482E061DF685}']
    function CreateVerificacaoObserver(const ATitle: string): IProgressObserver;
    procedure MostrarAviso(const AMensagem: string);
    function ConfirmarAtualizacao(const AMensagem: string): Boolean;
    procedure ExecutarModalAtualizacao(
      const AFactory: ISincronizacaoDadosFiscaisFactory;
      const AFiscalDist: TArquivosDownload;
      const AAtualizacaoCalculadora: AtualizacaoCalculadoraModel);
  end;

  ISincronizacaoDadosFiscaisRunner = interface
    ['{5C4D0E8F-9A14-4F09-838D-1B9619773F8E}']
    procedure Executar(ASilenciarSemAtualizacao: Boolean);
  end;

implementation

end.