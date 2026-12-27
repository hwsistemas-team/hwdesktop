unit RegraFiscalIbsCbsCadastroPresenter;

interface

uses
  AuthorizationService, RegraFiscalIbsCbsCadastroView, SalvarRegraFiscalIbsCbsUseCaseUnit,
  RegraFiscalIbsCbsEtdUnit, PresenterCadastroBase, ObterTratamentoClassificacaoUseCaseUnit;

type
  // Nao conhece a consulta, a grade nem as abas; tambem nao carrega o registro.
  TRegraFiscalIbsCbsCadastroPresenter = class(TPresenterCadastroBase)
  private
    // A view pertence ao frame do editor e as demais dependencias ao container de composicao: o apresentador apenas as
    // utiliza e nunca as libera.
    FView: IRegraFiscalIbsCbsCadastroView;
    FSalvar: SalvarRegraFiscalIbsCbsUseCase;
    FObterTratamento: ObterTratamentoClassificacaoUseCase;
    // A data e capturada na preparacao: mudar a vigencia digitada so afeta a revalidacao da gravacao.
    FDataAvaliacao: TDate;
    FCClassTrib: string;
    FTemClassificacao: Boolean;
    FRegraFiscalId: string;
    FExigeTribRegENaoInformada: Boolean;
    FTribRegInformadaIndevidamente: Boolean;
    FEstado: TRegraFiscalIbsCbsEstadoTributacaoRegular;
    procedure RecalcularTributacaoRegular;
  public
    constructor Create(const AView: IRegraFiscalIbsCbsCadastroView; const AAuthorization: IAuthorizationService;
      ASalvar: SalvarRegraFiscalIbsCbsUseCase; AObterTratamento: ObterTratamentoClassificacaoUseCase);
    function Salvar(const ARascunho: RegraFiscalIbsCbsEtd): Boolean;
    procedure IniciarTributacaoRegular(const ACClassTrib: string; ATemClassificacao: Boolean;
      const ARegraFiscalId: string; ADataAvaliacao: TDate);
    procedure ClassificacaoAlterada(const ACClassTrib: string; ATemClassificacao: Boolean);
    procedure RegraFiscalAlterada(const ARegraFiscalId: string);
    procedure LiberarSelecaoTributacaoRegular(const ADescricao: string);
    procedure LiberarIncompatibilidadeTributacaoRegular(const ADescricao: string);
  end;

implementation

uses
  System.SysUtils, SalvarRegraFiscalIbsCbsTypesUnit, CreateEntityUseCaseOutputUnit,
  TratamentoClassificacaoEtdUnit, TipoTributoEnumUnit;

const
  // Codigos do cadastro legado usados por esta funcionalidade. O host recebe o processo, a acao e a tabela e nao os
  // conhece.
  ProcessoGravacao = 'MOD017';
  ProcessoLiberarSelecao = 'MOD029';
  ProcessoLiberarIncompatibilidade = 'MOD030';
  TabelaRegrasFiscais = 'REGRAS_FISCAIS_IBSCBS';

// A chave de negocio usada na auditoria identifica a regra sem depender do identificador interno.
function IdentificacaoRegra(const ACClassTrib, ADescricao: string): string;
begin
  Result := Trim(ACClassTrib) + ' - ' + Trim(ADescricao);
end;

constructor TRegraFiscalIbsCbsCadastroPresenter.Create(const AView: IRegraFiscalIbsCbsCadastroView;
  const AAuthorization: IAuthorizationService; ASalvar: SalvarRegraFiscalIbsCbsUseCase;
  AObterTratamento: ObterTratamentoClassificacaoUseCase);
begin
  inherited Create(AAuthorization, TabelaRegrasFiscais);
  if AView = nil then
    raise Exception.Create('A view do cadastro de Regra Fiscal IBS/CBS não foi informada.');
  if ASalvar = nil then
    raise Exception.Create('O caso de uso de gravação de Regra Fiscal IBS/CBS não foi informado.');
  if AObterTratamento = nil then
    raise Exception.Create('O caso de uso de tratamento da classificação não foi informado.');

  FView := AView;
  FSalvar := ASalvar;
  FObterTratamento := AObterTratamento;
end;

function TRegraFiscalIbsCbsCadastroPresenter.Salvar(const ARascunho: RegraFiscalIbsCbsEtd): Boolean;
var
  Resultado: CreateEntityUseCaseOutPut;
begin
  Result := False;

  if ARascunho = nil then
  begin
    FView.ShowError('O rascunho da regra fiscal não foi informado.');
    Exit;
  end;

  if not Autorizar(ProcessoGravacao, aaSalvar, TabelaRegrasFiscais,
    IdentificacaoRegra(ARascunho.CClassTrib, ARascunho.Descricao)) then
    Exit;

  Resultado := nil;
  try
    try
      Resultado := FSalvar.Executar(SalvarRegraFiscalIbsCbsUseCaseInput.Create(ARascunho,
        FTribRegInformadaIndevidamente, FExigeTribRegENaoInformada));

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

procedure TRegraFiscalIbsCbsCadastroPresenter.RecalcularTributacaoRegular;
var
  Tratamento: TratamentoClassificacaoEtd;
  ExigeGrupoDesoneracao: Boolean;
  InformadaIndevidamente: Boolean;
begin
  if not FTemClassificacao then
  begin
    FEstado.SelecaoHabilitada := False;
    FView.AplicarEstadoTributacaoRegular(FEstado);
    Exit;
  end;

  Tratamento := nil;
  try
    Tratamento := FObterTratamento.Executar(FCClassTrib, tbtCBS, FDataAvaliacao);

    // Sem tratamento vigente a tela mantem a situacao anterior, como no cadastro legado.
    if (Tratamento = nil) or Tratamento.TratamentoTributario.IsNull then
    begin
      FView.AplicarEstadoTributacaoRegular(FEstado);
      Exit;
    end;

    ExigeGrupoDesoneracao := Tratamento.TratamentoTributario.InExigeGrupoDesoneracao;
    InformadaIndevidamente := False;
    FEstado.Problema := ptrNenhum;

    if (not FExigeTribRegENaoInformada) and ExigeGrupoDesoneracao and (FRegraFiscalId = '') then
      FEstado.Problema := ptrExigeNaoInformada;

    if (not FTribRegInformadaIndevidamente) and (not ExigeGrupoDesoneracao) and (FRegraFiscalId <> '') then
    begin
      FEstado.Problema := ptrInformadaIndevidamente;
      InformadaIndevidamente := True;
    end;

    FEstado.SelecaoHabilitada := ExigeGrupoDesoneracao or InformadaIndevidamente;
  finally
    Tratamento.Free;
  end;

  FView.AplicarEstadoTributacaoRegular(FEstado);
end;

procedure TRegraFiscalIbsCbsCadastroPresenter.IniciarTributacaoRegular(const ACClassTrib: string;
  ATemClassificacao: Boolean; const ARegraFiscalId: string; ADataAvaliacao: TDate);
begin
  FExigeTribRegENaoInformada := False;
  FTribRegInformadaIndevidamente := False;
  FCClassTrib := Trim(ACClassTrib);
  FTemClassificacao := ATemClassificacao;
  FRegraFiscalId := Trim(ARegraFiscalId);
  FDataAvaliacao := ADataAvaliacao;

  FEstado.SelecaoHabilitada := True;
  FEstado.Problema := ptrNenhum;
  RecalcularTributacaoRegular;
end;

procedure TRegraFiscalIbsCbsCadastroPresenter.ClassificacaoAlterada(const ACClassTrib: string;
  ATemClassificacao: Boolean);
begin
  FCClassTrib := Trim(ACClassTrib);
  FTemClassificacao := ATemClassificacao;
  RecalcularTributacaoRegular;
end;

procedure TRegraFiscalIbsCbsCadastroPresenter.RegraFiscalAlterada(const ARegraFiscalId: string);
begin
  FRegraFiscalId := Trim(ARegraFiscalId);
  RecalcularTributacaoRegular;
end;

procedure TRegraFiscalIbsCbsCadastroPresenter.LiberarSelecaoTributacaoRegular(const ADescricao: string);
begin
  if FEstado.SelecaoHabilitada then
    Exit;

  if not Autorizar(ProcessoLiberarSelecao, aaExcluir, TabelaRegrasFiscais,
    IdentificacaoRegra(FCClassTrib, ADescricao)) then
    Exit;

  FEstado.SelecaoHabilitada := True;
  FView.AplicarEstadoTributacaoRegular(FEstado);
end;

procedure TRegraFiscalIbsCbsCadastroPresenter.LiberarIncompatibilidadeTributacaoRegular(
  const ADescricao: string);
begin
  if FEstado.Problema = ptrNenhum then
    Exit;

  if not Autorizar(ProcessoLiberarIncompatibilidade, aaExcluir, TabelaRegrasFiscais,
    IdentificacaoRegra(FCClassTrib, ADescricao)) then
    Exit;

  case FEstado.Problema of
    ptrExigeNaoInformada:
      FExigeTribRegENaoInformada := True;
    ptrInformadaIndevidamente:
      FTribRegInformadaIndevidamente := True;
  end;

  FEstado.Problema := ptrNenhum;
  FView.OcultarProblemaTributacaoRegular;
  FView.ShowInformation('Agora seu cadastro já pode ser salvo');
end;

end.
