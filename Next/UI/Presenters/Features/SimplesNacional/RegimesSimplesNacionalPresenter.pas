unit RegimesSimplesNacionalPresenter;

interface

uses
  AuthorizationService, ISessionContextUnit, NextDatasetDefinition, PresenterConsultaBase,
  ObterRegimeSimplesPorIdUseCaseUnit, ListarRegimesSimplesUseCaseUnit,
  ExcluirRegimeSimplesUseCaseUnit, RegimeSimplesModelUnit,
  RegimesSimplesNacionalView, RegimesSimplesNacionalQueryDefinition;

type
  // A consulta autoriza, carrega e abre a aba; a gravação e a validação pertencem ao apresentador do cadastro.
  TRegimesSimplesNacionalPresenter = class(TPresenterConsultaBase)
  private
    // A view pertence à tela; as dependências são mantidas pela interface e liberadas junto com o
    // apresentador.
    FView: IRegimesSimplesNacionalView;
    FQueryDefinition: INextDatasetDefinition<TRegimeSimplesSelecionado>;
    FSession: ISessionContext;
    FObterRegime: IObterRegimeSimplesPorIdUseCase;
    FListarRegimes: IListarRegimesSimplesUseCase;
    FExcluirRegime: IExcluirRegimeSimplesUseCase;
    function ChaveNegocio(const ASelecao: TRegimeSimplesSelecionado): string;
    // Devolve nil depois de apresentar o motivo; o chamador libera o modelo recebido.
    function Carregar(const AId: string): RegimeSimplesModel;
  public
    constructor Create(AView: IRegimesSimplesNacionalView;
      AQueryDefinition: INextDatasetDefinition<TRegimeSimplesSelecionado>; AAuthorization: IAuthorizationService;
      ASession: ISessionContext; AObterRegime: IObterRegimeSimplesPorIdUseCase;
      AListarRegimes: IListarRegimesSimplesUseCase; AExcluirRegime: IExcluirRegimeSimplesUseCase);
    function SolicitarInclusao: Boolean;
    function SolicitarEdicao: Boolean;
    function SolicitarExclusao: Boolean;
  end;

implementation

uses
  System.SysUtils, DateAndTimeNullableUnit, EValidacaoNegocioUnit, RegimeSimplesEtdUnit,
  RegimeSimplesTypesUnit, RegimeSimplesServiceUnit, RegimesSimplesNacionalProcessos;

const
  SelecaoObrigatoriaMessage = 'Selecione uma vigência de regime na grade.';

constructor TRegimesSimplesNacionalPresenter.Create(AView: IRegimesSimplesNacionalView;
  AQueryDefinition: INextDatasetDefinition<TRegimeSimplesSelecionado>; AAuthorization: IAuthorizationService;
  ASession: ISessionContext; AObterRegime: IObterRegimeSimplesPorIdUseCase;
  AListarRegimes: IListarRegimesSimplesUseCase; AExcluirRegime: IExcluirRegimeSimplesUseCase);
begin
  inherited Create(AAuthorization, ProcessoPesquisarRegime, TabelaRegimesSimples);
  if AView = nil then
    raise Exception.Create('A view de Regimes do Simples Nacional não foi informada.');
  if AQueryDefinition = nil then
    raise Exception.Create('A consulta de Regimes do Simples Nacional não foi informada.');
  if ASession = nil then
    raise Exception.Create('A sessão de Regimes do Simples Nacional não foi informada.');
  if AObterRegime = nil then
    raise Exception.Create('O caso de uso de carregamento de Regimes do Simples Nacional não foi informado.');
  if AListarRegimes = nil then
    raise Exception.Create('O caso de uso de listagem de Regimes do Simples Nacional não foi informado.');
  if AExcluirRegime = nil then
    raise Exception.Create('O caso de uso de exclusão de Regimes do Simples Nacional não foi informado.');

  FView := AView;
  FQueryDefinition := AQueryDefinition;
  FSession := ASession;
  FObterRegime := AObterRegime;
  FListarRegimes := AListarRegimes;
  FExcluirRegime := AExcluirRegime;
end;

function TRegimesSimplesNacionalPresenter.ChaveNegocio(const ASelecao: TRegimeSimplesSelecionado): string;
begin
  Result := ChaveNegocioRegime(FSession, ASelecao.Regime, ASelecao.InicioVigencia, ASelecao.FimVigencia);
end;

function TRegimesSimplesNacionalPresenter.Carregar(const AId: string): RegimeSimplesModel;
begin
  Result := nil;
  try
    Result := FObterRegime.Executar(AId);
    if Result = nil then
      FView.ShowError('A vigência selecionada não foi encontrada.');
  except
    on E: EValidacaoNegocio do
      FView.ShowError(E.Message);
    on E: Exception do
      // O texto técnico do banco não deve chegar à interface.
      FView.ShowError('Não foi possível carregar a vigência selecionada.');
  end;
end;

function TRegimesSimplesNacionalPresenter.SolicitarInclusao: Boolean;
begin
  Result := False;

  if FView.AtivarInclusao then
  begin
    Result := True;
    Exit;
  end;

  if not Autorizar(ProcessoIncluirRegime, aaInserir, TabelaRegimesSimples) then
    Exit;

  Result := FView.AbrirInclusao;
end;

function TRegimesSimplesNacionalPresenter.SolicitarEdicao: Boolean;
var
  Selecao: TRegimeSimplesSelecionado;
  Id: string;
  Carregado: RegimeSimplesModel;
begin
  Result := False;

  if not FQueryDefinition.TryGetSelected(Selecao) then
  begin
    FView.ShowError(SelecaoObrigatoriaMessage);
    Exit;
  end;

  Id := Trim(Selecao.Id);
  if Id = '' then
  begin
    FView.ShowError(SelecaoObrigatoriaMessage);
    Exit;
  end;

  if FView.AtivarEdicao(Id) then
  begin
    Result := True;
    Exit;
  end;

  if not Autorizar(ProcessoAlterarRegime, aaAlterar, TabelaRegimesSimples, ChaveNegocio(Selecao)) then
    Exit;

  Carregado := Carregar(Id);
  try
    if Carregado = nil then
      Exit;

    Result := FView.AbrirEdicao(Carregado.Vigencia, Carregado.Estado);
  finally
    Carregado.Free;
  end;
end;

function TRegimesSimplesNacionalPresenter.SolicitarExclusao: Boolean;
var
  Selecao: TRegimeSimplesSelecionado;
  Carregado: RegimeSimplesModel;
  Existentes: RegimeSimplesEtdList;
  Posterior: RegimeSimplesEtd;
  Id: string;
  Periodo: string;
  Pergunta: string;
  InicioVigencia: TDate;
  FimVigencia: DateNullable;
  Regime: RegimeApuracaoSimples;
begin
  Result := False;

  if not FQueryDefinition.TryGetSelected(Selecao) then
  begin
    FView.ShowError(SelecaoObrigatoriaMessage);
    Exit;
  end;

  Id := Trim(Selecao.Id);

  // A confirmação e a autorização usam a vigência carregada, não a linha selecionada na grade.
  Carregado := Carregar(Id);
  try
    if Carregado = nil then
      Exit;

    InicioVigencia := Carregado.Vigencia.InicioVigencia;
    FimVigencia := Carregado.Vigencia.FimVigencia;
    Regime := Carregado.Vigencia.Regime;
    Periodo := RegimeSimplesService.DescreverPeriodo(InicioVigencia, FimVigencia);

    try
      Existentes := FListarRegimes.Executar(FSession.EmpresaId);
    except
      on E: EValidacaoNegocio do
      begin
        FView.ShowError(E.Message);
        Exit;
      end;
      on E: Exception do
      begin
        FView.ShowError('Não foi possível conferir as vigências cadastradas.');
        Exit;
      end;
    end;

    try
      Posterior := RegimeSimplesService.EncontrarVigenciaPosterior(Carregado.Vigencia, Existentes);
      if Posterior <> nil then
      begin
        FView.ShowWarning(Format('A vigência %s não pode ser excluída porque existe uma vigência posterior (%s). ' +
          'Exclua primeiro a vigência mais recente.',
          [Periodo, RegimeSimplesService.DescreverPeriodo(Posterior.InicioVigencia, Posterior.FimVigencia)]));
        Exit;
      end;
    finally
      Existentes.Free;
    end;

    if Carregado.Estado <> evsFutura then
      Pergunta := Format('Deseja excluir a vigência %s (%s)? Ela já foi iniciada e a exclusão é definitiva, ' +
        'não podendo ser desfeita.', [Periodo, RegimeApuracaoSimplesDescricao(Regime)])
    else
      Pergunta := Format('Deseja excluir a vigência %s (%s)? A exclusão é definitiva e não pode ser desfeita.',
        [Periodo, RegimeApuracaoSimplesDescricao(Regime)]);

    if not FView.ShowDangerQuestion(Pergunta) then
      Exit;

    if not Autorizar(ProcessoExcluirRegime, aaExcluir, TabelaRegimesSimples,
      ChaveNegocioRegime(FSession, Regime, InicioVigencia, FimVigencia)) then
      Exit;
  finally
    Carregado.Free;
  end;

  try
    FExcluirRegime.Executar(Id, InicioVigencia, FimVigencia, Regime);
    Result := True;
  except
    on E: EValidacaoNegocio do
      FView.ShowError(E.Message);
    on E: Exception do
      // O texto técnico do banco não deve chegar à interface.
      FView.ShowError('Não foi possível excluir a vigência de regime.');
  end;
end;

end.
