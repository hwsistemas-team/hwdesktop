unit AliquotasSimplesNacionalCadastroPresenter;

interface

uses
  AuthorizationService, ISessionContextUnit, AliquotasSimplesNacionalCadastroView,
  SalvarAliquotasEfetivasSimplesUseCaseUnit, AliquotasEfetivasSimplesEtdUnit,
  PresenterCadastroBase;

type
  // Não conhece a consulta, a grade nem as abas; também não carrega o registro.
  TAliquotasSimplesNacionalCadastroPresenter = class(TPresenterCadastroBase)
  private
    // A view pertence ao frame do editor; as dependências são mantidas pela interface e liberadas junto
    // com o apresentador.
    FView: IAliquotasSimplesNacionalCadastroView;
    FSession: ISessionContext;
    FSalvar: ISalvarAliquotasEfetivasSimplesUseCase;
  public
    constructor Create(const AView: IAliquotasSimplesNacionalCadastroView;
      const AAuthorization: IAuthorizationService; ASession: ISessionContext;
      ASalvar: ISalvarAliquotasEfetivasSimplesUseCase);
    function Salvar(const ARascunho: AliquotasEfetivasSimplesEtd): Boolean;
  end;

implementation

uses
  System.SysUtils, AliquotasEfetivasSimplesSalvarOutputUnit,
  AliquotasSimplesNacionalProcessos;

constructor TAliquotasSimplesNacionalCadastroPresenter.Create(
  const AView: IAliquotasSimplesNacionalCadastroView; const AAuthorization: IAuthorizationService;
  ASession: ISessionContext; ASalvar: ISalvarAliquotasEfetivasSimplesUseCase);
begin
  inherited Create(AAuthorization, TabelaAliquotasSimples);
  if AView = nil then
    raise Exception.Create('A view do cadastro de Alíquotas do Simples Nacional não foi informada.');
  if ASession = nil then
    raise Exception.Create('A sessão do cadastro de Alíquotas do Simples Nacional não foi informada.');
  if ASalvar = nil then
    raise Exception.Create('O caso de uso de gravação de Alíquotas do Simples Nacional não foi informado.');

  FView := AView;
  FSession := ASession;
  FSalvar := ASalvar;
end;

function TAliquotasSimplesNacionalCadastroPresenter.Salvar(
  const ARascunho: AliquotasEfetivasSimplesEtd): Boolean;
var
  Resultado: AliquotasEfetivasSimplesSalvarOutput;
  I: Integer;
begin
  Result := False;

  if ARascunho = nil then
  begin
    FView.ShowError('O rascunho da linha de alíquotas não foi informado.');
    Exit;
  end;

  if not Autorizar(ProcessoSalvarAliquotas, aaSalvar, TabelaAliquotasSimples,
    ChaveNegocioAliquotas(FSession, ARascunho.Periodo)) then
    Exit;

  Resultado := nil;
  try
    try
      Resultado := FSalvar.Executar(ARascunho);

      if not Resultado.Validation.IsValid then
      begin
        // A validação volta para o editor que iniciou a gravação.
        FView.ShowValidation(Resultado.Validation);
        Exit;
      end;

      // Os avisos são informativos: a gravação já foi confirmada.
      for I := 0 to High(Resultado.Avisos) do
        FView.ShowWarning(Resultado.Avisos[I]);

      Result := True;
    except
      on E: Exception do
        ResolverErro(E, FView, 'Não foi possível salvar o registro de alíquotas.')
    end;
  finally
    // A saída libera a entidade persistida; o apresentador nunca a devolve nem a retém.
    Resultado.Free;
  end;
end;

end.
