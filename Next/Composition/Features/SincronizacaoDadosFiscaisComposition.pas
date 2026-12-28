unit SincronizacaoDadosFiscaisComposition;

interface

uses
  IDataBaseConnectionUnit, IConfiguracoesRepositoryUnit, ITokenDecryptorUnit, IProgressObserverUnit,
  ObterArquivosFiscaisModificadosUseCaseUnit, ObterAtualizacaoCalculadoraUseCaseUnit,
  ISincronizarDadosFiscaisUseCaseUnit, ISincronizarCalculadoraUseCaseUnit,
  SincronizacaoDadosFiscaisContracts, Spring.Container;

type
  TSincronizacaoDadosFiscaisComposition = class(TInterfacedObject, ISincronizacaoDadosFiscaisFactory)
  private
    FConnection: IDataBaseConnection;
    FConfigRepo: IConfiguracoesRepository;
    FTokenDecryptor: ITokenDecryptor;
  public
    constructor Create(
      const AConnection: IDataBaseConnection;
      const AConfigRepo: IConfiguracoesRepository;
      const ATokenDecryptor: ITokenDecryptor);

    class procedure Registrar(const AContainer: TContainer); static;
    function CreateObterArquivosFiscaisModificadosUseCase: IObterArquivosFiscaisModificadosUseCase;
    function CreateObterAtualizacaoCalculadoraUseCase(
      const AObserver: IProgressObserver): IObterAtualizacaoCalculadoraUseCase;
    function CreateSincronizarDadosFiscaisUseCase(
      const AObserver: IProgressObserver): ISincronizarDadosFiscaisUseCase;
    function CreateSincronizarCalculadoraUseCase(
      const AObserver: IProgressObserver): ISincronizarCalculadoraUseCase;
  end;

implementation

uses
  IHttpJsonClientUnit, NetHttpJsonClientUnit, IControleVersaoCalculadoraApiUnit,
  ControleVersaoCalculadoraApiUnit, IDadosFiscaisReaderUnit, CalculadoraApiReaderUnit,
  IDadosFiscaisWriterUnit, ERPWriterUnit, ISincronizadorCalculadoraServiceUnit,
  SincronizadorCalculadoraServiceUnit, ISincronizacaoCalculadoraLockServiceUnit,
  SincronizacaoCalculadoraLockServiceUnit, SincronizarCalculadoraUseCaseUnit, IDownloadServiceUnit,
  DownloadServiceUnit, INcmReaderUnit, NCMJsonReaderUnit, INcmWriterUnit,
  ISincronizadorNCMsSICOMEXServiceUnit, SincronizadorNCMsSICOMEXServiceUnit, ICSVReaderUnit,
  CSVFileReaderUnit, IIbptReaderUnit, IbptCsvReaderUnit, IIbptWriterUnit,
  ISincronizadorTabelaIbptServiceUnit, SincronizadorTabelaIbptServiceUnit,
  ITabelasFiscaisNFSeReaderUnit, TabelasFiscaisNFSeCsvReaderUnit, ITabelasFiscaisNFSeWriterUnit,
  ISincronizadorFiscalNFSeServiceUnit, SincronizadorFiscalNFSeServiceUnit,
  SincronizarDadosFiscaisUseCaseUnit, NextCallContract, NextCallFiscalSincDados,
  SincronizacaoDadosFiscaisRunner, SincronizacaoDadosFiscaisUiAdapter;

constructor TSincronizacaoDadosFiscaisComposition.Create(
  const AConnection: IDataBaseConnection;
  const AConfigRepo: IConfiguracoesRepository;
  const ATokenDecryptor: ITokenDecryptor);
begin
  inherited Create;
  FConnection := AConnection;
  FConfigRepo := AConfigRepo;
  FTokenDecryptor := ATokenDecryptor;
end;

class procedure TSincronizacaoDadosFiscaisComposition.Registrar(const AContainer: TContainer);
begin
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

function TSincronizacaoDadosFiscaisComposition.CreateObterArquivosFiscaisModificadosUseCase:
  IObterArquivosFiscaisModificadosUseCase;
begin
  Result := ObterArquivosFiscaisModificadosUseCase.Create(FConfigRepo);
end;

function TSincronizacaoDadosFiscaisComposition.CreateObterAtualizacaoCalculadoraUseCase(
  const AObserver: IProgressObserver): IObterAtualizacaoCalculadoraUseCase;
var
  Http: IHttpJsonClient;
  ControleApi: IControleVersaoCalculadoraApi;
begin
  // Instancia NetHttpJsonClient proprio (timeout padrao) sem colidir com o
  // TMarcoFiscalHttpJsonClient registrado para o Marco Fiscal.
  Http := NetHttpJsonClient.Create;
  ControleApi := ControleVersaoCalculadoraApi.Create(Http);

  Result := ObterAtualizacaoCalculadoraUseCase.Create(
    FConfigRepo,
    ControleApi,
    FTokenDecryptor,
    AObserver
  );
end;

function TSincronizacaoDadosFiscaisComposition.CreateSincronizarCalculadoraUseCase(
  const AObserver: IProgressObserver): ISincronizarCalculadoraUseCase;
var
  Http: IHttpJsonClient;
  ControleApi: IControleVersaoCalculadoraApi;
  Reader: IDadosFiscaisReader;
  Writer: IDadosFiscaisWriter;
  Sincronizador: ISincronizadorCalculadoraService;
  Lock: ISincronizacaoCalculadoraLockService;
begin
  Http := NetHttpJsonClient.Create;
  ControleApi := ControleVersaoCalculadoraApi.Create(Http);
  Reader := CalculadoraApiReader.Create(Http);
  Writer := ERPWriter.Create(FConnection);
  Sincronizador := SincronizadorCalculadoraService.Create(AObserver, Reader, Writer);
  Lock := SincronizacaoCalculadoraLockService.Create(FConfigRepo);

  Result := SincronizarCalculadoraUseCase.Create(
    FConnection,
    FConfigRepo,
    AObserver,
    Sincronizador,
    Lock,
    ControleApi,
    FTokenDecryptor,
    Reader
  );
end;

function TSincronizacaoDadosFiscaisComposition.CreateSincronizarDadosFiscaisUseCase(
  const AObserver: IProgressObserver): ISincronizarDadosFiscaisUseCase;
var
  Downloader: IDownloadService;
  WriterERP: IDadosFiscaisWriter;
  WriterNCM: INcmWriter;
  WriterIBPT: IIbptWriter;
  WriterCorrelNFSe: ITabelasFiscaisNFSeWriter;
  ReaderNCM: INcmReader;
  SincronizadorNCM: ISincronizadorNCMsSICOMEXService;
  ReaderCSV: ICSVReader;
  ReaderIBPT: IIbptReader;
  SincronizadorIBPT: ISincronizadorTabelaIbptService;
  ReaderNFSe: ITabelasFiscaisNFSeReader;
  SincronizadorNFSe: ISincronizadorFiscalNFSeService;
begin
  Downloader := DownloadService.Create;
  WriterERP := ERPWriter.Create(FConnection);
  WriterNCM := WriterERP as INcmWriter;
  WriterIBPT := WriterERP as IIbptWriter;
  WriterCorrelNFSe := WriterERP as ITabelasFiscaisNFSeWriter;

  ReaderNCM := NCMJsonReader.Create;
  SincronizadorNCM := SincronizadorNCMsSICOMEXService.Create(
    AObserver,
    ReaderNCM,
    WriterNCM
  );

  ReaderCSV := CSVFileReader.Create;
  ReaderIBPT := IbptCsvReader.Create(ReaderCSV);
  SincronizadorIBPT := SincronizadorTabelaIbptService.Create(
    ReaderIBPT,
    WriterIBPT,
    AObserver
  );

  ReaderNFSe := TabelasFiscaisNFSeCsvReader.Create(ReaderCSV);
  SincronizadorNFSe := SincronizadorFiscalNFSeService.Create(
    ReaderNFSe,
    WriterCorrelNFSe,
    AObserver
  );

  Result := SincronizarDadosFiscaisUseCase.Create(
    FConnection,
    FConfigRepo,
    AObserver,
    Downloader,
    SincronizadorNCM,
    SincronizadorIBPT,
    SincronizadorNFSe
  );
end;

end.
