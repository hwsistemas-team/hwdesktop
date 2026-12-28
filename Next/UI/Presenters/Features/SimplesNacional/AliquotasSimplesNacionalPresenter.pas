unit AliquotasSimplesNacionalPresenter;

interface

uses
  AuthorizationService, ISessionContextUnit, NextDatasetDefinition, PresenterConsultaBase,
  ObterAliquotasEfetivasSimplesPorIdUseCaseUnit, ExcluirAliquotasEfetivasSimplesUseCaseUnit,
  AliquotasEfetivasSimplesEtdUnit, AliquotasSimplesNacionalView,
  AliquotasSimplesNacionalQueryDefinition;

type
  // A consulta autoriza, carrega e abre a aba; a gravação e a validação pertencem ao apresentador do cadastro.
  TAliquotasSimplesNacionalPresenter = class(TPresenterConsultaBase)
  private
    // A view pertence à tela; as dependências são mantidas pela interface e liberadas junto com o
    // apresentador.
    FView: IAliquotasSimplesNacionalView;
    FQueryDefinition: INextDatasetDefinition<TAliquotasSimplesNacionalSelecionado>;
    FSession: ISessionContext;
    FObterAliquotas: IObterAliquotasEfetivasSimplesPorIdUseCase;
    FExcluirAliquotas: IExcluirAliquotasEfetivasSimplesUseCase;
    function ChaveNegocio(const ASelecao: TAliquotasSimplesNacionalSelecionado): string;
    // Devolve nil depois de apresentar o motivo; o chamador libera o modelo recebido.
    function Carregar(const AId: string): AliquotasEfetivasSimplesEtd;
  public
    constructor Create(AView: IAliquotasSimplesNacionalView;
      AQueryDefinition: INextDatasetDefinition<TAliquotasSimplesNacionalSelecionado>;
      AAuthorization: IAuthorizationService; ASession: ISessionContext;
      AObterAliquotas: IObterAliquotasEfetivasSimplesPorIdUseCase;
      AExcluirAliquotas: IExcluirAliquotasEfetivasSimplesUseCase);
    function SolicitarInclusao: Boolean;
    function SolicitarEdicao: Boolean;
    function SolicitarExclusao: Boolean;
  end;

implementation

uses
  System.SysUtils, AliquotasSimplesTypesUnit, AliquotasSimplesNacionalProcessos;

const
  SelecaoObrigatoriaMessage = 'Selecione uma linha de alíquotas na grade.';

constructor TAliquotasSimplesNacionalPresenter.Create(AView: IAliquotasSimplesNacionalView;
  AQueryDefinition: INextDatasetDefinition<TAliquotasSimplesNacionalSelecionado>;
  AAuthorization: IAuthorizationService; ASession: ISessionContext;
  AObterAliquotas: IObterAliquotasEfetivasSimplesPorIdUseCase;
  AExcluirAliquotas: IExcluirAliquotasEfetivasSimplesUseCase);
begin
  inherited Create(AAuthorization, ProcessoPesquisarAliquotas, TabelaAliquotasSimples);
  if AView = nil then
    raise Exception.Create('A view de Alíquotas do Simples Nacional não foi informada.');
  if AQueryDefinition = nil then
    raise Exception.Create('A consulta de Alíquotas do Simples Nacional não foi informada.');
  if ASession = nil then
    raise Exception.Create('A sessão de Alíquotas do Simples Nacional não foi informada.');
  if AObterAliquotas = nil then
    raise Exception.Create('O caso de uso de carregamento de Alíquotas do Simples Nacional não foi informado.');
  if AExcluirAliquotas = nil then
    raise Exception.Create('O caso de uso de exclusão de Alíquotas do Simples Nacional não foi informado.');

  FView := AView;
  FQueryDefinition := AQueryDefinition;
  FSession := ASession;
  FObterAliquotas := AObterAliquotas;
  FExcluirAliquotas := AExcluirAliquotas;
end;

function TAliquotasSimplesNacionalPresenter.ChaveNegocio(
  const ASelecao: TAliquotasSimplesNacionalSelecionado): string;
begin
  Result := ChaveNegocioAliquotas(FSession, ASelecao.Periodo);
end;

function TAliquotasSimplesNacionalPresenter.Carregar(const AId: string): AliquotasEfetivasSimplesEtd;
begin
  Result := nil;
  try
    Result := FObterAliquotas.Executar(AId);
    if Result = nil then
      FView.ShowError('A linha de alíquotas selecionada não foi encontrada.');
  except
    on E: Exception do
      ResolverErro(E, FView, 'Não foi possível carregar a linha de alíquotas selecionada.');
  end;
end;

function TAliquotasSimplesNacionalPresenter.SolicitarInclusao: Boolean;
begin
  Result := False;

  if FView.AtivarInclusao then
  begin
    Result := True;
    Exit;
  end;

  if not Autorizar(ProcessoIncluirAliquotas, aaInserir, TabelaAliquotasSimples) then
    Exit;

  Result := FView.AbrirInclusao;
end;

function TAliquotasSimplesNacionalPresenter.SolicitarEdicao: Boolean;
var
  Selecao: TAliquotasSimplesNacionalSelecionado;
  Id: string;
  Carregado: AliquotasEfetivasSimplesEtd;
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

  if not Autorizar(ProcessoAlterarAliquotas, aaAlterar, TabelaAliquotasSimples, ChaveNegocio(Selecao)) then
    Exit;

  Carregado := Carregar(Id);
  try
    if Carregado = nil then
      Exit;

    Result := FView.AbrirEdicao(Carregado);
  finally
    Carregado.Free;
  end;
end;

function TAliquotasSimplesNacionalPresenter.SolicitarExclusao: Boolean;
var
  Selecao: TAliquotasSimplesNacionalSelecionado;
  Id: string;
  Carregado: AliquotasEfetivasSimplesEtd;
  Periodo: string;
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

  // A confirmação e a autorização usam a linha carregada, não os textos da grade.
  Carregado := Carregar(Id);
  try
    if Carregado = nil then
      Exit;

    Periodo := PeriodoSimplesExibicao(Carregado.Periodo);

    if not FView.ShowDangerQuestion('Deseja excluir a linha de alíquotas do período ' + Periodo +
      '? A exclusão é definitiva e não pode ser desfeita.') then
      Exit;

    if not Autorizar(ProcessoExcluirAliquotas, aaExcluir, TabelaAliquotasSimples,
      ChaveNegocioAliquotas(FSession, Carregado.Periodo)) then
      Exit;
  finally
    Carregado.Free;
  end;

  try
    FExcluirAliquotas.Executar(Id);
    Result := True;
  except
    on E: Exception do
      ResolverErro(E, FView, 'Não foi possível excluir a linha de alíquotas.');
  end;
end;

end.
