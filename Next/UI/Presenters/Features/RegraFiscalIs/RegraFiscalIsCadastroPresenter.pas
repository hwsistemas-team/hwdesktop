unit RegraFiscalIsCadastroPresenter;

interface

uses
  AuthorizationService, RegraFiscalIsCadastroView, SalvarRegraFiscalIsUseCaseUnit,
  RegraFiscalIsEtdUnit, PresenterCadastroBase;

type
  // Nao conhece a consulta, a grade nem as abas; tambem nao carrega o registro.
  TRegraFiscalIsCadastroPresenter = class(TPresenterCadastroBase)
  private
    // A view pertence ao frame do editor e as demais dependencias ao container de composicao: o apresentador apenas as
    // utiliza e nunca as libera.
    FView: IRegraFiscalIsCadastroView;
    FSalvar: SalvarRegraFiscalIsUseCase;
  public
    constructor Create(const AView: IRegraFiscalIsCadastroView;
      const AAuthorization: IAuthorizationService; ASalvar: SalvarRegraFiscalIsUseCase);
    function Salvar(const ARascunho: RegraFiscalIsEtd): Boolean;
  end;

implementation

uses
  System.SysUtils, CreateEntityUseCaseOutputUnit;

const
  // Codigos do cadastro legado usados por esta funcionalidade. O host recebe o processo, a acao e a tabela e nao os
  // conhece.
  ProcessoGravacao = 'IS004';
  TabelaRegrasFiscaisIs = 'REGRAS_FISCAIS_IS';

// A chave de negocio usada na auditoria identifica o tributo e a regra sem depender do identificador interno.
function IdentificacaoRegra(const ACClassTrib, ADescricao: string): string;
begin
  Result := 'IS - ' + Trim(ACClassTrib) + ' - ' + Trim(ADescricao);
end;

constructor TRegraFiscalIsCadastroPresenter.Create(const AView: IRegraFiscalIsCadastroView;
  const AAuthorization: IAuthorizationService; ASalvar: SalvarRegraFiscalIsUseCase);
begin
  inherited Create(AAuthorization, TabelaRegrasFiscaisIs);
  if AView = nil then
    raise Exception.Create('A view do cadastro de Regra Fiscal de IS não foi informada.');
  if ASalvar = nil then
    raise Exception.Create('O caso de uso de gravação de Regra Fiscal de IS não foi informado.');

  FView := AView;
  FSalvar := ASalvar;
end;

function TRegraFiscalIsCadastroPresenter.Salvar(const ARascunho: RegraFiscalIsEtd): Boolean;
var
  Resultado: CreateEntityUseCaseOutPut;
begin
  Result := False;

  if ARascunho = nil then
  begin
    FView.ShowError('O rascunho da regra fiscal não foi informado.');
    Exit;
  end;

  if not Autorizar(ProcessoGravacao, aaSalvar, TabelaRegrasFiscaisIs,
    IdentificacaoRegra(ARascunho.CClassTrib, ARascunho.Descricao)) then
    Exit;

  Resultado := nil;
  try
    try
      Resultado := FSalvar.Executar(ARascunho);

      if Resultado.Validation.IsValid then
        Result := True
      else
        // A validacao volta para o editor que iniciou a gravacao.
        FView.ShowValidation(Resultado.Validation);
    except
      on E: Exception do
        ResolverErro(E, FView, 'Não foi possível salvar a regra fiscal.')
    end;
  finally
    // O resultado do caso de uso libera a entidade persistida; o apresentador nunca a devolve nem a retem.
    Resultado.Free;
  end;
end;

end.
