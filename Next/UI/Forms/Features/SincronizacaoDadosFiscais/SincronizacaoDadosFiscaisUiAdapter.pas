unit SincronizacaoDadosFiscaisUiAdapter;

interface

uses
  IProgressObserverUnit,
  AtualizacaoCalculadoraModelUnit,
  ObterArquivosFiscaisModificadosUseCaseUnit,
  SincronizacaoDadosFiscaisContracts;

type
  TNextSincronizacaoDadosFiscaisUi = class(TInterfacedObject, ISincronizacaoDadosFiscaisUi)
  public
    function CreateVerificacaoObserver(const ATitle: string): IProgressObserver;
    procedure MostrarAviso(const AMensagem: string);
    function ConfirmarAtualizacao(const AMensagem: string): Boolean;
    procedure ExecutarModalAtualizacao(
      const AFactory: ISincronizacaoDadosFiscaisFactory;
      const AFiscalDist: TArquivosDownload;
      const AAtualizacaoCalculadora: AtualizacaoCalculadoraModel);
  end;

implementation

uses
  System.SysUtils,
  NextDialogs,
  NextProgressObserverFactory,
  SincronizacaoDadosFiscaisForm;

function TNextSincronizacaoDadosFiscaisUi.CreateVerificacaoObserver(
  const ATitle: string): IProgressObserver;
begin
  Result := TNextProgressObserverFactory.CreateSimple(ATitle, False);
end;

procedure TNextSincronizacaoDadosFiscaisUi.MostrarAviso(const AMensagem: string);
begin
  TNextDialogs.ShowWarning(AMensagem);
end;

function TNextSincronizacaoDadosFiscaisUi.ConfirmarAtualizacao(
  const AMensagem: string): Boolean;
begin
  Result := TNextDialogs.ShowQuestion(AMensagem);
end;

procedure TNextSincronizacaoDadosFiscaisUi.ExecutarModalAtualizacao(
  const AFactory: ISincronizacaoDadosFiscaisFactory;
  const AFiscalDist: TArquivosDownload;
  const AAtualizacaoCalculadora: AtualizacaoCalculadoraModel);
var
  Form: TfrmSincronizacaoDadosFiscais;
  FatalError: string;
begin
  FatalError := '';
  Form := TfrmSincronizacaoDadosFiscais.Create(nil);
  try
    Form.Setup(
      AFactory.CreateSincronizarDadosFiscaisUseCase(Form.UIProgress),
      AFactory.CreateSincronizarCalculadoraUseCase(Form.UIProgress),
      AFiscalDist,
      AAtualizacaoCalculadora
    );
    Form.ShowModal;
    FatalError := Form.FatalError;
  finally
    Form.Free;
  end;

  if FatalError <> '' then
    raise Exception.Create(FatalError);
end;

end.