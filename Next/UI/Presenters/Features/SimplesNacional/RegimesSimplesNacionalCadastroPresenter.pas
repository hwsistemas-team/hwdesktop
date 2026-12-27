unit RegimesSimplesNacionalCadastroPresenter;

interface

uses
  AuthorizationService, ISessionContextUnit, RegimesSimplesNacionalCadastroView,
  AvaliarSalvarRegimeSimplesUseCaseUnit, SalvarRegimeSimplesUseCaseUnit, RegimeSimplesEtdUnit,
  PresenterCadastroBase;

type
  // Não conhece a consulta, a grade nem as abas; também não carrega o registro.
  TRegimesSimplesNacionalCadastroPresenter = class(TPresenterCadastroBase)
  private
    // A view pertence ao frame do editor; as dependências são mantidas pela interface e liberadas junto
    // com o apresentador.
    FView: IRegimesSimplesNacionalCadastroView;
    FSession: ISessionContext;
    FAvaliarSalvar: IAvaliarSalvarRegimeSimplesUseCase;
    FSalvar: ISalvarRegimeSimplesUseCase;
  public
    constructor Create(const AView: IRegimesSimplesNacionalCadastroView;
      const AAuthorization: IAuthorizationService; ASession: ISessionContext;
      AAvaliarSalvar: IAvaliarSalvarRegimeSimplesUseCase; ASalvar: ISalvarRegimeSimplesUseCase);
    function Salvar(const ARascunho: RegimeSimplesEtd): Boolean;
  end;

implementation

uses
  System.SysUtils, EValidacaoNegocioUnit, CreateEntityUseCaseOutputUnit, AvaliacaoSalvarRegimeModelUnit,
  RegimeSimplesTypesUnit, RegimesSimplesNacionalProcessos;

constructor TRegimesSimplesNacionalCadastroPresenter.Create(const AView: IRegimesSimplesNacionalCadastroView;
  const AAuthorization: IAuthorizationService; ASession: ISessionContext;
  AAvaliarSalvar: IAvaliarSalvarRegimeSimplesUseCase; ASalvar: ISalvarRegimeSimplesUseCase);
begin
  inherited Create(AAuthorization, TabelaRegimesSimples);
  if AView = nil then
    raise Exception.Create('A view do cadastro de Regimes do Simples Nacional não foi informada.');
  if ASession = nil then
    raise Exception.Create('A sessão do cadastro de Regimes do Simples Nacional não foi informada.');
  if AAvaliarSalvar = nil then
    raise Exception.Create('O caso de uso de avaliação de Regimes do Simples Nacional não foi informado.');
  if ASalvar = nil then
    raise Exception.Create('O caso de uso de gravação de Regimes do Simples Nacional não foi informado.');

  FView := AView;
  FSession := ASession;
  FAvaliarSalvar := AAvaliarSalvar;
  FSalvar := ASalvar;
end;

function TRegimesSimplesNacionalCadastroPresenter.Salvar(const ARascunho: RegimeSimplesEtd): Boolean;
var
  Avaliacao: AvaliacaoSalvarRegimeModel;
  Resultado: CreateEntityUseCaseOutPut;
  Chave: string;
begin
  Result := False;

  if ARascunho = nil then
  begin
    FView.ShowError('O rascunho da vigência não foi informado.');
    Exit;
  end;

  Chave := ChaveNegocioRegime(FSession, ARascunho.Regime, ARascunho.InicioVigencia, ARascunho.FimVigencia);

  if not Autorizar(ProcessoSalvarRegime, aaSalvar, TabelaRegimesSimples, Chave) then
    Exit;

  Resultado := nil;
  try
    try
      Avaliacao := FAvaliarSalvar.Executar(ARascunho);

      if not Avaliacao.Validation.IsValid then
      begin
        FView.ShowValidation(Avaliacao.Validation);
        Exit;
      end;

      case Avaliacao.Impacto of
        isrEncerraVigenciaIniciada:
          begin
            if not FView.ShowDangerQuestion(Avaliacao.Aviso + sLineBreak + sLineBreak + 'Deseja continuar?') then
              Exit;

            // A negativa do gerente não desfaz a autorização anterior: a aba e o rascunho permanecem sem persistir.
            if not Autorizar(ProcessoEncerrarVigenciaRegime, aaSalvar, TabelaRegimesSimples,
              Chave + ' / encerra vigência em curso') then
              Exit;
          end;
        isrEncerraVigenciaManual:
          begin
            if not FView.ShowDangerQuestion(Avaliacao.Aviso + sLineBreak + sLineBreak + 'Deseja continuar?') then
              Exit;

            if not Autorizar(ProcessoEncerrarVigenciaRegime, aaSalvar, TabelaRegimesSimples,
              Chave + ' / encerra vigência') then
              Exit;
          end;
        isrRemoveFimVigencia:
          begin
            if not FView.ShowDangerQuestion(Avaliacao.Aviso + sLineBreak + sLineBreak + 'Deseja continuar?') then
              Exit;

            if not Autorizar(ProcessoRemoverFimVigenciaRegime, aaSalvar, TabelaRegimesSimples,
              Chave + ' / remove fim da vigência') then
              Exit;
          end;
      end;

      Resultado := FSalvar.Executar(ARascunho, Avaliacao.Impacto);

      if Resultado.Validation.IsValid then
      begin
        Result := True;
        AuditarSucesso(ProcessoSalvarRegime, aaSalvar, TabelaRegimesSimples, Chave);
      end
      else
        FView.ShowValidation(Resultado.Validation);
    except
      on E: EValidacaoNegocio do
        FView.ShowError(E.Message);
      on E: Exception do
        // O texto técnico do banco não deve chegar à interface.
        FView.ShowError('Não foi possível salvar a vigência de regime.');
    end;
  finally
    // O resultado do caso de uso libera a entidade persistida; o apresentador nunca a devolve nem a retém.
    Resultado.Free;
  end;
end;

end.
