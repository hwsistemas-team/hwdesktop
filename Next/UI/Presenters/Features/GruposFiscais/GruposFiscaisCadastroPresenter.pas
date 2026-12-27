unit GruposFiscaisCadastroPresenter;

interface

uses
  AuthorizationService, GruposFiscaisCadastroView, SalvarGrupoFiscalUseCaseUnit,
  GrupoFiscalEtdUnit, PresenterCadastroBase;

type
  // Nao conhece a consulta, a grade nem as abas; tambem nao carrega mais o registro.
  TGruposFiscaisCadastroPresenter = class(TPresenterCadastroBase)
  private
    // A view pertence ao frame do editor e as demais dependencias ao container de composicao: o apresentador apenas as
    // utiliza e nunca as libera.
    FView: IGruposFiscaisCadastroView;
    FSalvarGrupoFiscal: ISalvarGrupoFiscalUseCase;
  public
    constructor Create(const AView: IGruposFiscaisCadastroView; const AAuthorization: IAuthorizationService;
      ASalvarGrupoFiscal: ISalvarGrupoFiscalUseCase);
    function Salvar(const ARascunho: GrupoFiscalEtd): Boolean;
  end;

implementation

uses
  System.SysUtils, CreateEntityUseCaseOutputUnit;

const
  // Codigo do cadastro legado usado por esta funcionalidade. O host recebe o processo, a acao e a tabela e nao os
  // conhece.
  ProcessoGravacao = 'MOD011';
  TabelaGruposFiscais = 'GRUPOS_FISCAIS';

constructor TGruposFiscaisCadastroPresenter.Create(const AView: IGruposFiscaisCadastroView;
  const AAuthorization: IAuthorizationService; ASalvarGrupoFiscal: ISalvarGrupoFiscalUseCase);
begin
  inherited Create(AAuthorization, TabelaGruposFiscais);
  if AView = nil then
    raise Exception.Create('A view do cadastro de Grupos Fiscais não foi informada.');
  if ASalvarGrupoFiscal = nil then
    raise Exception.Create('O caso de uso de gravação de Grupos Fiscais não foi informado.');

  FView := AView;
  FSalvarGrupoFiscal := ASalvarGrupoFiscal;
end;

function TGruposFiscaisCadastroPresenter.Salvar(const ARascunho: GrupoFiscalEtd): Boolean;
var
  Resultado: CreateEntityUseCaseOutPut;
begin
  Result := False;

  if ARascunho = nil then
  begin
    FView.ShowError('O rascunho do grupo fiscal não foi informado.');
    Exit;
  end;

  if not Autorizar(ProcessoGravacao, aaSalvar) then
    Exit;

  Resultado := nil;
  try
    try
      Resultado := FSalvarGrupoFiscal.Executar(ARascunho);

      if Resultado.Validation.IsValid then
        Result := True
      else
        // A validacao volta para o editor que iniciou a gravacao.
        FView.ShowValidation(Resultado.Validation);
    except
      on E: Exception do
        ResolverErro(E, FView, 'Não foi possível salvar o grupo fiscal.');
    end;
  finally
    // O resultado do caso de uso libera a entidade persistida; o apresentador nunca a devolve nem a retem.
    Resultado.Free;
  end;
end;

end.
