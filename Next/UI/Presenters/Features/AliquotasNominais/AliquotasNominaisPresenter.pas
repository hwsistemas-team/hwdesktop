unit AliquotasNominaisPresenter;

interface

uses
  AuthorizationService, AliquotasNominaisView, AliquotasNominaisQueryDefinition,
  NextDatasetDefinition, PresenterConsultaBase, IExecutorSincronizacaoUnit,
  SincronizacaoTypesUnit, ExcluirAliquotaNominalUseCaseUnit, RevisarAliquotaNominalUseCaseUnit;

type
  TAliquotasNominaisPresenter = class(TPresenterConsultaBase)
  private
    FView: IAliquotasNominaisView;
    FQueryDefinition: INextDatasetDefinition<TAliquotaNominalSelecionada>;
    FExcluir: IExcluirAliquotaNominalUseCase;
    FRevisar: IRevisarAliquotaNominalUseCase;
    FSincronizador: IExecutorSincronizacao;
    function TryObterSelecionado(out ASelected: TAliquotaNominalSelecionada): Boolean;
    function ApresentarResultadoSincronizacao(const AResultado: TResultadoSincronizacao): Boolean;
  public
    constructor Create(const AView: IAliquotasNominaisView;
      const AQueryDefinition: INextDatasetDefinition<TAliquotaNominalSelecionada>;
      AAuthorization: IAuthorizationService;
      const AExcluir: IExcluirAliquotaNominalUseCase;
      const ARevisar: IRevisarAliquotaNominalUseCase;
      const ASincronizador: IExecutorSincronizacao);
    function SolicitarInclusao: Boolean;
    function SolicitarEdicao: Boolean;
    // True quando a consulta precisa ser atualizada.
    function Excluir: Boolean;
    function Revisar: Boolean;
    function Sincronizar: Boolean;
  end;

implementation

uses
  System.SysUtils, AliquotaNominalTypesUnit, AliquotaNominalConstantsUnit,
  AliquotasNominaisProcessos;

const
  SelecaoObrigatoriaMessage = 'Selecione uma alíquota nominal.';
  SincronizandoMessage = 'Sincronizando as alíquotas nominais do IBS e CBS...';
  FalhaSincronizacaoMessage = 'Não foi possível sincronizar as alíquotas nominais.';

constructor TAliquotasNominaisPresenter.Create(const AView: IAliquotasNominaisView;
  const AQueryDefinition: INextDatasetDefinition<TAliquotaNominalSelecionada>;
  AAuthorization: IAuthorizationService;
  const AExcluir: IExcluirAliquotaNominalUseCase;
  const ARevisar: IRevisarAliquotaNominalUseCase;
  const ASincronizador: IExecutorSincronizacao);
begin
  inherited Create(AAuthorization, ProcessoConsultarAliquotaNominal, ALIQUOTA_NOMINAL_TABELA);

  if AView = nil then
    raise Exception.Create('A view de Alíquotas Nominais não foi informada.');
  if AQueryDefinition = nil then
    raise Exception.Create('A consulta de Alíquotas Nominais não foi informada.');
  if AExcluir = nil then
    raise Exception.Create('O caso de uso de exclusão de Alíquotas Nominais não foi informado.');
  if ARevisar = nil then
    raise Exception.Create('O caso de uso de revisão de Alíquotas Nominais não foi informado.');
  if ASincronizador = nil then
    raise Exception.Create('O sincronizador de Alíquotas Nominais não foi informado.');

  FView := AView;
  FQueryDefinition := AQueryDefinition;
  FExcluir := AExcluir;
  FRevisar := ARevisar;
  FSincronizador := ASincronizador;
end;

function TAliquotasNominaisPresenter.TryObterSelecionado(
  out ASelected: TAliquotaNominalSelecionada): Boolean;
begin
  Result := FQueryDefinition.TryGetSelected(ASelected) and (Trim(ASelected.Id) <> '');
  if not Result then
    FView.ShowError(SelecaoObrigatoriaMessage);
end;

function TAliquotasNominaisPresenter.SolicitarInclusao: Boolean;
begin
  if FView.AtivarInclusao then
  begin
    Result := True;
    Exit;
  end;

  Result := False;
  if not Autorizar(ProcessoIncluirAliquotaNominal, aaInserir) then
    Exit;

  Result := FView.AbrirInclusao;
end;

function TAliquotasNominaisPresenter.SolicitarEdicao: Boolean;
var
  Selected: TAliquotaNominalSelecionada;
begin
  Result := False;

  if not TryObterSelecionado(Selected) then
    Exit;

  if Selected.Origem <> oanUsuario then
  begin
    FView.ShowWarning(AliquotaNominalApiNaoAlteravelMessage);
    Exit;
  end;

  if FView.AtivarEdicao(Selected.Id) then
  begin
    Result := True;
    Exit;
  end;

  if not Autorizar(ProcessoAlterarAliquotaNominal, aaAlterar, ALIQUOTA_NOMINAL_TABELA, Selected.Id) then
    Exit;

  Result := FView.AbrirEdicao(Selected.Id, Selected.Titulo);
end;

function TAliquotasNominaisPresenter.Excluir: Boolean;
var
  Selected: TAliquotaNominalSelecionada;
begin
  Result := False;

  if not TryObterSelecionado(Selected) then
    Exit;

  if Selected.Origem <> oanUsuario then
  begin
    FView.ShowWarning(AliquotaNominalApiNaoExcluivelMessage);
    Exit;
  end;

  if not FView.ShowDangerQuestion(Format('Deseja excluir a alíquota nominal %s?',
    [Selected.Descricao])) then
    Exit;

  if not Autorizar(ProcessoExcluirAliquotaNominal, aaExcluir, ALIQUOTA_NOMINAL_TABELA, Selected.Id) then
    Exit;

  try
    FExcluir.Executar(Selected.Id);
    Result := True;
    AuditarSucesso(ProcessoExcluirAliquotaNominal, aaExcluir, ALIQUOTA_NOMINAL_TABELA, Selected.Id,
      'Exclusão da alíquota nominal ' + Selected.Descricao);
  except
    on E: Exception do
      ResolverErro(E, FView, 'Não foi possível excluir a alíquota nominal.');
  end;
end;

function TAliquotasNominaisPresenter.Revisar: Boolean;
var
  Selected: TAliquotaNominalSelecionada;
begin
  Result := False;

  if not TryObterSelecionado(Selected) then
    Exit;

  if Selected.Origem <> oanUsuario then
  begin
    FView.ShowWarning(AliquotaNominalApiNaoRevisavelMessage);
    Exit;
  end;

  if not FView.ShowQuestion(Format(
    'Confirma que a alíquota nominal %s foi revisada e continua correta?', [Selected.Descricao])) then
    Exit;

  if not Autorizar(ProcessoRevisarAliquotaNominal, aaValidar, ALIQUOTA_NOMINAL_TABELA, Selected.Id) then
    Exit;

  try
    FRevisar.Executar(Selected.Id);
    Result := True;
    AuditarSucesso(ProcessoRevisarAliquotaNominal, aaValidar, ALIQUOTA_NOMINAL_TABELA, Selected.Id,
      'Revisão da alíquota nominal ' + Selected.Descricao);
  except
    on E: Exception do
      ResolverErro(E, FView, 'Não foi possível registrar a revisão da alíquota nominal.');
  end;
end;

function TAliquotasNominaisPresenter.Sincronizar: Boolean;
var
  Resultado: TResultadoSincronizacao;
begin
  Result := False;

  if not Autorizar(ProcessoSincronizarAliquotaNominal, aaValidar, ALIQUOTA_NOMINAL_TABELA) then
    Exit;

  try
    FView.StartWaiting(SincronizandoMessage);
    try
      // O comando manual ignora a cadência programada.
      Resultado := FSincronizador.Executar(msDireto);
    finally
      FView.EndWaiting;
    end;
  except
    on E: Exception do
    begin
      ResolverErro(E, FView, FalhaSincronizacaoMessage);
      Exit;
    end;
  end;

  Result := ApresentarResultadoSincronizacao(Resultado);
end;

function TAliquotasNominaisPresenter.ApresentarResultadoSincronizacao(
  const AResultado: TResultadoSincronizacao): Boolean;
var
  Mensagem: string;
begin
  // A consulta é atualizada em qualquer desfecho devolvido pelo sincronizador.
  Result := True;

  case AResultado.Tipo of
    trsSincronizado:
      Mensagem := Format('Sincronização concluída. Registros aplicados: %d.',
        [AResultado.RegistrosAplicados]);
    trsSemNovidades:
      Mensagem := 'Sincronização concluída. Não há novidades na fonte oficial.';
    trsOutraInstancia:
      begin
        FView.ShowWarning('Outra estação ou rotina está sincronizando as alíquotas. ' +
          'Aguarde alguns instantes e pesquise novamente.');
        Exit;
      end;
    trsFalha:
      begin
        Mensagem := FalhaSincronizacaoMessage;
        if Trim(AResultado.Mensagem) <> '' then
          Mensagem := Mensagem + sLineBreak + AResultado.Mensagem;
        AuditarFalha(ProcessoSincronizarAliquotaNominal, aaValidar, ALIQUOTA_NOMINAL_TABELA, '',
          Mensagem);
        FView.ShowError(Mensagem);
        Exit;
      end;
  else
    begin
      FView.ShowWarning('A sincronização não foi executada. ' + AResultado.Mensagem);
      Exit;
    end;
  end;

  AuditarSucesso(ProcessoSincronizarAliquotaNominal, aaValidar, ALIQUOTA_NOMINAL_TABELA, '', Mensagem);
  FView.ShowInformation(Mensagem);
end;

end.
