unit AliquotasNominaisCadastroPresenter;

interface

uses
  AuthorizationService, AliquotasNominaisCadastroView, PresenterCadastroBase,
  ObterAliquotaNominalPorIdUseCaseUnit, SalvarAliquotaNominalUseCaseUnit,
  AliquotaNominalEtdUnit;

type
  TAliquotasNominaisCadastroPresenter = class(TPresenterCadastroBase)
  private
    FView: IAliquotasNominaisCadastroView;
    FObter: IObterAliquotaNominalPorIdUseCase;
    FSalvar: ISalvarAliquotaNominalUseCase;
  public
    constructor Create(const AView: IAliquotasNominaisCadastroView;
      const AAuthorization: IAuthorizationService;
      const AObter: IObterAliquotaNominalPorIdUseCase;
      const ASalvar: ISalvarAliquotaNominalUseCase);
    function PrepararInclusao: Boolean; override;
    function PrepararAlteracao(const AId: string): Boolean; override;
    function Salvar(const ARascunho: AliquotaNominalEtd): Boolean;
  end;

implementation

uses
  System.SysUtils, AliquotaNominalTypesUnit, AliquotaNominalConstantsUnit,
  AliquotasNominaisProcessos;

const
  FalhaCarregarOpcoesMessage =
    'Não foi possível carregar a UF ou o município deste cadastro.';

constructor TAliquotasNominaisCadastroPresenter.Create(
  const AView: IAliquotasNominaisCadastroView;
  const AAuthorization: IAuthorizationService;
  const AObter: IObterAliquotaNominalPorIdUseCase;
  const ASalvar: ISalvarAliquotaNominalUseCase);
begin
  inherited Create(AAuthorization, ALIQUOTA_NOMINAL_TABELA);

  if AView = nil then
    raise Exception.Create('A view do cadastro de Alíquotas Nominais não foi informada.');
  if AObter = nil then
    raise Exception.Create('O caso de uso de carregamento de Alíquotas Nominais não foi informado.');
  if ASalvar = nil then
    raise Exception.Create('O caso de uso de gravação de Alíquotas Nominais não foi informado.');

  FView := AView;
  FObter := AObter;
  FSalvar := ASalvar;
end;

function TAliquotasNominaisCadastroPresenter.PrepararInclusao: Boolean;
var
  Nova: AliquotaNominalEtd;
begin
  Result := False;

  Nova := AliquotaNominalEtd.Create;
  try
    try
      Nova.Origem := oanUsuario;
      Result := FView.CarregarRascunho(Nova);
      if not Result then
        FView.ShowWarning(FalhaCarregarOpcoesMessage);
    except
      on E: Exception do
        ResolverErro(E, FView, 'Não foi possível iniciar a inclusão da alíquota nominal.');
    end;
  finally
    Nova.Free;
  end;
end;

function TAliquotasNominaisCadastroPresenter.PrepararAlteracao(const AId: string): Boolean;
var
  Carregada: AliquotaNominalEtd;
begin
  Result := False;
  Carregada := nil;
  try
    try
      Carregada := FObter.Executar(AId);

      if Carregada = nil then
      begin
        FView.ShowWarning(AliquotaNominalIndisponivelMessage);
        Exit;
      end;

      if Carregada.Origem <> oanUsuario then
      begin
        FView.ShowWarning(AliquotaNominalApiNaoAlteravelMessage);
        Exit;
      end;

      Result := FView.CarregarRascunho(Carregada);
      if not Result then
        FView.ShowWarning(FalhaCarregarOpcoesMessage);
    except
      on E: Exception do
        ResolverErro(E, FView, 'Não foi possível carregar a alíquota nominal para alteração.');
    end;
  finally
    Carregada.Free;
  end;
end;

function TAliquotasNominaisCadastroPresenter.Salvar(const ARascunho: AliquotaNominalEtd): Boolean;
var
  Saida: TSalvarAliquotaNominalOutput;
begin
  Result := False;

  if ARascunho = nil then
  begin
    FView.ShowError('O rascunho da alíquota nominal não foi informado.');
    Exit;
  end;

  if not Autorizar(ProcessoSalvarAliquotaNominal, aaSalvar, ALIQUOTA_NOMINAL_TABELA, ARascunho.Id) then
    Exit;

  try
    Saida := FSalvar.Executar(ARascunho);

    if not Saida.IsValid then
    begin
      FView.ShowValidation(Saida.Validation);
      Exit;
    end;

    Result := True;
    AuditarSucesso(ProcessoSalvarAliquotaNominal, aaSalvar, ALIQUOTA_NOMINAL_TABELA, Saida.Id,
      ARascunho.GetAuditLabel);
  except
    on E: Exception do
      ResolverErro(E, FView, 'Não foi possível salvar a alíquota nominal.');
  end;
end;

end.
