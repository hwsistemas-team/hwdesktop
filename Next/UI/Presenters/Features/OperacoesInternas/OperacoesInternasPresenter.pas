unit OperacoesInternasPresenter;

interface

uses
  AuthorizationService, OperacoesInternasView, OperacoesInternasQueryDefinition,
  NextDatasetDefinition, PresenterConsultaBase,
  ObterOperacaoInternaPorIdUseCaseUnit, RemoverOperacaoInternaUseCaseUnit,
  DefinirOperacaoInternaPadraoUseCaseUnit, TipoOperacaoInternaPadraoEnumUnit;

type
  TOperacoesInternasPresenter = class(TPresenterConsultaBase)
  private
    FView: IOperacoesInternasView;
    FQueryDefinition: INextDatasetDefinition<TOperacaoInternaSelecionada>;
    FObterOperacaoInterna: ObterOperacaoInternaPorIdUseCase;
    FRemoverOperacaoInterna: RemoverOperacaoInternaUseCase;
    FDefinirOperacaoPadrao: IDefinirOperacaoInternaPadraoUseCase;
  public
    constructor Create(AView: IOperacoesInternasView;
      AQueryDefinition: INextDatasetDefinition<TOperacaoInternaSelecionada>;
      AAuthorization: IAuthorizationService;
      AObterOperacaoInterna: ObterOperacaoInternaPorIdUseCase;
      ARemoverOperacaoInterna: RemoverOperacaoInternaUseCase;
      ADefinirOperacaoPadrao: IDefinirOperacaoInternaPadraoUseCase);
    function SolicitarInclusao: Boolean;
    function SolicitarEdicao: Boolean;
    function EnviarParaLixeira: Boolean;
    function DefinirComoPadrao(ATipo: TipoOperacaoInternaPadraoEnum): Boolean;
    function SolicitarVinculoTiposVendas: Boolean;
  end;

implementation

uses
  System.SysUtils, OperacaoInternaEtdUnit, StatusRegistroEnumUnit;

const
  ProcessoConsulta = 'MOD001';
  ProcessoInclusao = 'MOD002';
  ProcessoAlteracao = 'MOD003';
  ProcessoExclusao = 'MOD005';
  ProcessoRestauracao = 'MOD006';
  ProcessoVinculoTiposVendas = 'MOD007';
  ProcessoDefinirPadrao = 'MOD031';
  TabelaOperacoesInternas = 'OP_INTERNAS';

  SelecaoObrigatoriaMessage = 'Selecione uma operação interna na grade.';

constructor TOperacoesInternasPresenter.Create(AView: IOperacoesInternasView;
  AQueryDefinition: INextDatasetDefinition<TOperacaoInternaSelecionada>;
  AAuthorization: IAuthorizationService;
  AObterOperacaoInterna: ObterOperacaoInternaPorIdUseCase;
  ARemoverOperacaoInterna: RemoverOperacaoInternaUseCase;
  ADefinirOperacaoPadrao: IDefinirOperacaoInternaPadraoUseCase);
begin
  inherited Create(AAuthorization, ProcessoConsulta, TabelaOperacoesInternas);
  if AView = nil then
    raise Exception.Create('A view de Operações Internas não foi informada.');
  if AQueryDefinition = nil then
    raise Exception.Create('A consulta de Operações Internas não foi informada.');
  if AObterOperacaoInterna = nil then
    raise Exception.Create('O caso de uso de carregamento de Operações Internas não foi informado.');
  if ARemoverOperacaoInterna = nil then
    raise Exception.Create('O caso de uso de remoção de Operações Internas não foi informado.');
  if ADefinirOperacaoPadrao = nil then
    raise Exception.Create('O caso de uso de definição da operação interna padrão não foi informado.');

  FView := AView;
  FQueryDefinition := AQueryDefinition;
  FObterOperacaoInterna := AObterOperacaoInterna;
  FRemoverOperacaoInterna := ARemoverOperacaoInterna;
  FDefinirOperacaoPadrao := ADefinirOperacaoPadrao;
end;

function TOperacoesInternasPresenter.SolicitarInclusao: Boolean;
begin
  Result := False;

  if FView.AtivarInclusao then
  begin
    Result := True;
    Exit;
  end;

  if not Autorizar(ProcessoInclusao, aaInserir) then
    Exit;

  Result := FView.AbrirInclusao;
end;

function TOperacoesInternasPresenter.SolicitarEdicao: Boolean;
var
  Selected: TOperacaoInternaSelecionada;
  Id: string;
  Carregado: OperacaoInternaEtd;
begin
  Result := False;

  if not FQueryDefinition.TryGetSelected(Selected) then
  begin
    FView.ShowError(SelecaoObrigatoriaMessage);
    Exit;
  end;

  Id := Trim(Selected.Id);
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

  if not Autorizar(ProcessoAlteracao, aaAlterar, TabelaOperacoesInternas, IntToStr(Selected.SeqId)) then
    Exit;

  Carregado := nil;
  try
    try
      Carregado := FObterOperacaoInterna.Executar(Id);
      if Carregado = nil then
      begin
        FView.ShowWarning('Registro não se encontra mais disponível.');
        Exit;
      end;

      if Carregado.Ativo <> saAtivo then
      begin
        if not FView.ShowQuestion(Format('A operação interna "%d - %s" está na lixeira. Deseja restaurar o registro?',
          [Carregado.SeqId, Trim(Carregado.Descricao)])) then
          Exit;

        if not Autorizar(ProcessoRestauracao, aaAlterar, TabelaOperacoesInternas, IntToStr(Carregado.SeqId)) then
          Exit;

        Carregado.Ativo := saAtivo;
      end;
    except
      on E: Exception do
      begin
        ResolverErro(E, FView, 'Não foi possível carregar a operação interna para alteração.');
        Exit;
      end;
    end;

    Result := FView.AbrirEdicao(Carregado);
  finally
    Carregado.Free;
  end;
end;

function TOperacoesInternasPresenter.EnviarParaLixeira: Boolean;
var
  Selected: TOperacaoInternaSelecionada;
begin
  Result := False;

  if (not FQueryDefinition.TryGetSelected(Selected)) or (Trim(Selected.Id) = '') then
  begin
    FView.ShowError('A operação interna a enviar para a lixeira não foi identificada.');
    Exit;
  end;

  if not FView.ShowDangerQuestion(Format('Deseja enviar a operação interna "%d - %s" para a lixeira?',
    [Selected.SeqId, Trim(Selected.Descricao)])) then
    Exit;

  if not Autorizar(ProcessoExclusao, aaExcluir, TabelaOperacoesInternas, IntToStr(Selected.SeqId)) then
    Exit;

  try
    FRemoverOperacaoInterna.Executar(Selected.Id);
    Result := True;
  except
    on E: Exception do
      ResolverErro(E, FView, 'Não foi possível enviar a operação interna para a lixeira.');
  end;
end;

function TOperacoesInternasPresenter.DefinirComoPadrao(ATipo: TipoOperacaoInternaPadraoEnum): Boolean;
var
  Selected: TOperacaoInternaSelecionada;
  ChaveNegocio: string;
  MensagemAuditoria: string;
begin
  Result := False;

  if (not FQueryDefinition.TryGetSelected(Selected)) or (Trim(Selected.Id) = '') then
  begin
    FView.ShowError(SelecaoObrigatoriaMessage);
    Exit;
  end;

  ChaveNegocio := IntToStr(Selected.SeqId);
  if not Autorizar(ProcessoDefinirPadrao, aaValidar, TabelaOperacoesInternas, ChaveNegocio) then
    Exit;

  try
    FDefinirOperacaoPadrao.Executar(ATipo, Selected.Id);

    if ATipo = toipNFCe then
      MensagemAuditoria := Format('%d - %s', [Selected.SeqId, Trim(Selected.Descricao)])
    else
      MensagemAuditoria := Format('%d - %s - %s', [Selected.SeqId, Trim(Selected.Descricao),
        ROTULOS_OP_INTERNA_PADRAO[ATipo]]);

    AuditarSucesso(ProcessoDefinirPadrao, aaValidar, TabelaOperacoesInternas, ChaveNegocio, MensagemAuditoria);
    FView.AtualizarIndicadoresPadrao;
    FView.ShowInformation(Format('Operação interna "%d - %s" definida como padrão para %s.',
      [Selected.SeqId, Trim(Selected.Descricao), ROTULOS_OP_INTERNA_PADRAO[ATipo]]));
    Result := True;
  except
    on E: Exception do
      ResolverErro(E, FView, 'Não foi possível definir a operação interna padrão.');
  end;
end;


function TOperacoesInternasPresenter.SolicitarVinculoTiposVendas: Boolean;
var
  Selected: TOperacaoInternaSelecionada;
  Id: string;
begin
  Result := False;

  if not FQueryDefinition.TryGetSelected(Selected) then
  begin
    FView.ShowError(SelecaoObrigatoriaMessage);
    Exit;
  end;

  Id := Trim(Selected.Id);
  if Id = '' then
  begin
    FView.ShowError(SelecaoObrigatoriaMessage);
    Exit;
  end;

  if not Autorizar(ProcessoVinculoTiposVendas, aaVisualizar, TabelaOperacoesInternas,
    IntToStr(Selected.SeqId)) then
    Exit;

  try
    FView.AbrirVinculoTiposVendas(Id);
    Result := True;
  except
    on E: Exception do
      ResolverErro(E, FView, 'Não foi possível abrir os vínculos com tipos de venda.');
  end;
end;

end.
