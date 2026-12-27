unit RegrasFiscaisRtcPresenter;

interface

uses
  AuthorizationService, RegrasFiscaisRtcView, ObterRegraFiscalIbsCbsPorIdUseCaseUnit,
  RemoverRegraFiscalIbsCbsUseCaseUnit, ObterRegraFiscalIsPorIdUseCaseUnit,
  RemoverRegraFiscalIsUseCaseUnit, NextDatasetDefinition, RegrasFiscaisRtcQueryDefinition,
  PresenterConsultaBase;

type
  // A consulta autoriza, carrega e abre a aba; a gravacao e a validacao pertencem ao apresentador do cadastro.
  TRegrasFiscaisRtcPresenter = class(TPresenterConsultaBase)
  private
    // A view pertence a tela e as demais dependencias ao container de composicao: o apresentador apenas as utiliza e
    // nunca as libera.
    FView: IRegrasFiscaisRtcView;
    FQueryDefinition: INextDatasetDefinition<TRegraFiscalRtcSelecionada>;
    FObter: ObterRegraFiscalIbsCbsPorIdUseCase;
    FRemover: RemoverRegraFiscalIbsCbsUseCase;
    FObterIs: ObterRegraFiscalIsPorIdUseCase;
    FRemoverIs: RemoverRegraFiscalIsUseCase;
    function ChaveNegocio(const ASelected: TRegraFiscalRtcSelecionada): string;
    function EditarIbsCbs(const AId: string): Boolean;
    function EditarIs(const AId: string): Boolean;
  public
    constructor Create(const AView: IRegrasFiscaisRtcView;
      const AQueryDefinition: INextDatasetDefinition<TRegraFiscalRtcSelecionada>;
      const AAuthorization: IAuthorizationService; AObter: ObterRegraFiscalIbsCbsPorIdUseCase;
      ARemover: RemoverRegraFiscalIbsCbsUseCase; AObterIs: ObterRegraFiscalIsPorIdUseCase;
      ARemoverIs: RemoverRegraFiscalIsUseCase);
    function EnviarParaLixeira: Boolean;
    function SolicitarInclusao: Boolean;
    function SolicitarEdicao: Boolean;
  end;

implementation

uses
  System.SysUtils, RegraFiscalIbsCbsEtdUnit, RegraFiscalIsEtdUnit,
  StatusRegistroEnumUnit, ChaveEditorTributo, TipoTributoFiscalEnumUnit;

const
  // Codigos do cadastro legado usados por esta funcionalidade. O host recebe o processo, a acao e a tabela e nao os
  // conhece.
  ProcessoConsulta = 'MOD014';
  ProcessoInclusao = 'MOD015';
  ProcessoAlteracao = 'MOD016';
  ProcessoExclusao = 'MOD018';
  ProcessoRestauracao = 'MOD019';
  TabelaRegrasFiscais = 'REGRAS_FISCAIS_IBSCBS';
  // Processos proprios da manutencao de IS; a consulta continua sob MOD014.
  ProcessoInclusaoIs = 'IS002';
  ProcessoAlteracaoIs = 'IS003';
  ProcessoExclusaoIs = 'IS005';
  ProcessoRestauracaoIs = 'IS006';
  TabelaRegrasFiscaisIs = 'REGRAS_FISCAIS_IS';
  SelecaoObrigatoriaMessage = 'Selecione uma regra fiscal na grade.';
  TributoDesconhecidoMessage = 'Não foi possível determinar o tributo da regra fiscal selecionada.';

// A chave de negocio usada na confirmacao e na auditoria identifica a regra sem depender do identificador interno.
function IdentificacaoRegra(const ACClassTrib, ADescricao: string): string;
begin
  Result := Trim(ACClassTrib) + ' - ' + Trim(ADescricao);
end;

function IdentificacaoRegraIs(const ACClassTrib, ADescricao: string): string;
begin
  Result := 'IS - ' + IdentificacaoRegra(ACClassTrib, ADescricao);
end;

function TituloInclusao(ATributo: TipoTributoFiscalEnum): string;
begin
  Result := 'Inclusão - ' + TipoTributoFiscalEnumDisplay[ATributo];
end;

constructor TRegrasFiscaisRtcPresenter.Create(const AView: IRegrasFiscaisRtcView;
  const AQueryDefinition: INextDatasetDefinition<TRegraFiscalRtcSelecionada>;
  const AAuthorization: IAuthorizationService; AObter: ObterRegraFiscalIbsCbsPorIdUseCase;
  ARemover: RemoverRegraFiscalIbsCbsUseCase; AObterIs: ObterRegraFiscalIsPorIdUseCase;
  ARemoverIs: RemoverRegraFiscalIsUseCase);
begin
  // O processo de pesquisa e a tabela padrao ficam na base, que tambem responde pela permissao da consulta.
  inherited Create(AAuthorization, ProcessoConsulta, TabelaRegrasFiscais);
  if AView = nil then
    raise Exception.Create('A view de Regras Fiscais da RTC não foi informada.');
  if AQueryDefinition = nil then
    raise Exception.Create('A consulta de Regras Fiscais da RTC não foi informada.');
  if AObter = nil then
    raise Exception.Create('O caso de uso de carregamento de Regras Fiscais da RTC não foi informado.');
  if ARemover = nil then
    raise Exception.Create('O caso de uso de remoção de Regras Fiscais da RTC não foi informado.');
  if AObterIs = nil then
    raise Exception.Create('O caso de uso de carregamento de Regras Fiscais de IS não foi informado.');
  if ARemoverIs = nil then
    raise Exception.Create('O caso de uso de remoção de Regras Fiscais de IS não foi informado.');

  FView := AView;
  FQueryDefinition := AQueryDefinition;
  FObter := AObter;
  FRemover := ARemover;
  FObterIs := AObterIs;
  FRemoverIs := ARemoverIs;
end;

function TRegrasFiscaisRtcPresenter.ChaveNegocio(
  const ASelected: TRegraFiscalRtcSelecionada): string;
begin
  if ASelected.Tributo = tfIS then
    Result := IdentificacaoRegraIs(ASelected.CClassTrib, ASelected.Descricao)
  else
    Result := IdentificacaoRegra(ASelected.CClassTrib, ASelected.Descricao);
end;

function TRegrasFiscaisRtcPresenter.EnviarParaLixeira: Boolean;
var
  Selected: TRegraFiscalRtcSelecionada;
  Chave: string;
begin
  Result := False;

  if not FQueryDefinition.TryGetSelected(Selected) then
  begin
    FView.ShowError('A regra fiscal a enviar para a lixeira não foi identificada.');
    Exit;
  end;

  if (Selected.Tributo <> tfIBSCBS) and (Selected.Tributo <> tfIS) then
  begin
    FView.ShowError(TributoDesconhecidoMessage);
    Exit;
  end;

  Chave := ChaveNegocio(Selected);

  if not FView.ShowDangerQuestion(Format('Deseja enviar a regra fiscal "%s" para a lixeira?', [Chave])) then
    Exit;

  try
    if Selected.Tributo = tfIS then
    begin
      if not Autorizar(ProcessoExclusaoIs, aaExcluir, TabelaRegrasFiscaisIs, Chave) then
        Exit;

      FRemoverIs.Executar(Selected.Id);
    end
    else
    begin
      if not Autorizar(ProcessoExclusao, aaExcluir, TabelaRegrasFiscais, Chave) then
        Exit;

      FRemover.Executar(Selected.Id);
    end;

    Result := True;
  except
    on E: Exception do
      ResolverErro(E, FView, 'Não foi possível enviar a regra fiscal para a lixeira.');
  end;
end;

function TRegrasFiscaisRtcPresenter.SolicitarInclusao: Boolean;
var
  Tributo: TipoTributoFiscalEnum;
  Chave: string;
begin
  Result := False;

  // A escolha do tributo vem antes da autorizacao para que o processo corresponda ao registro incluido.
  if not FView.SelecionarTributo(Tributo) then
    Exit;

  Chave := ChaveInclusaoTributo(Tributo);

  if Tributo = tfIS then
  begin
    if not Autorizar(ProcessoInclusaoIs, aaInserir, TabelaRegrasFiscaisIs) then
      Exit;

    Result := FView.AbrirInclusao(Chave, TituloInclusao(Tributo));
    Exit;
  end;

  // A reativacao da aba IBS/CBS ocorre antes da autorizacao, como no fluxo atual.
  if FView.AtivarInclusao(Chave) then
  begin
    Result := True;
    Exit;
  end;

  // A negativa ou o cancelamento ja foi apresentado pelo legado.
  if not Autorizar(ProcessoInclusao, aaInserir) then
    Exit;

  Result := FView.AbrirInclusao(Chave, TituloInclusao(Tributo));
end;

function TRegrasFiscaisRtcPresenter.SolicitarEdicao: Boolean;
var
  Selected: TRegraFiscalRtcSelecionada;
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

  if (Selected.Tributo <> tfIBSCBS) and (Selected.Tributo <> tfIS) then
  begin
    FView.ShowError(TributoDesconhecidoMessage);
    Exit;
  end;

  if FView.AtivarEdicao(ChaveRegistroTributo(Selected.Tributo, Id)) then
  begin
    Result := True;
    Exit;
  end;

  if Selected.Tributo = tfIS then
    Result := EditarIs(Id)
  else
    Result := EditarIbsCbs(Id);
end;

function TRegrasFiscaisRtcPresenter.EditarIbsCbs(const AId: string): Boolean;
var
  Regra: RegraFiscalIbsCbsEtd;
  Descricao: string;
begin
  Result := False;

  Regra := nil;
  try
    try
      Regra := FObter.Executar(AId);
      if Regra = nil then
      begin
        FView.ShowError('A regra fiscal selecionada não foi encontrada.');
        Exit;
      end;

      Descricao := IdentificacaoRegra(Regra.CClassTrib, Regra.Descricao);

      if Regra.Ativo <> saAtivo then
      begin
        if not FView.ShowQuestion(Format('A regra fiscal "%s" está na lixeira. Deseja restaurar o registro?',
          [Descricao])) then
          Exit;

        if not Autorizar(ProcessoRestauracao, aaAlterar, TabelaRegrasFiscais, Descricao) then
          Exit;

        // A restauracao e persistida somente pela gravacao.
        Regra.Ativo := saAtivo;
      end;

      if not Autorizar(ProcessoAlteracao, aaAlterar, TabelaRegrasFiscais, Descricao) then
        Exit;
    except
      on E: Exception do
      begin
        ResolverErro(E, FView, 'Não foi possível carregar a regra fiscal para alteração.');
        Exit;
      end;
    end;

    Result := FView.AbrirEdicao(Regra);
  finally
    // A view copia a regra para o rascunho do frame; a entidade continua pertencendo a este metodo e e liberada no
    // finally.
    Regra.Free;
  end;
end;

function TRegrasFiscaisRtcPresenter.EditarIs(const AId: string): Boolean;
var
  Regra: RegraFiscalIsEtd;
  Descricao: string;
begin
  Result := False;

  Regra := nil;
  try
    try
      Regra := FObterIs.Executar(AId);
      if Regra = nil then
      begin
        FView.ShowError('A regra fiscal selecionada não foi encontrada.');
        Exit;
      end;

      Descricao := IdentificacaoRegraIs(Regra.CClassTrib, Regra.Descricao);

      if Regra.Ativo <> saAtivo then
      begin
        if not FView.ShowQuestion(Format('A regra fiscal "%s" está na lixeira. Deseja restaurar o registro?',
          [Descricao])) then
          Exit;

        if not Autorizar(ProcessoRestauracaoIs, aaAlterar, TabelaRegrasFiscaisIs, Descricao) then
          Exit;

        // A restauracao e persistida somente pela gravacao.
        Regra.Ativo := saAtivo;
      end;

      if not Autorizar(ProcessoAlteracaoIs, aaAlterar, TabelaRegrasFiscaisIs, Descricao) then
        Exit;
    except
      on E: Exception do
      begin
        ResolverErro(E, FView, 'Não foi possível carregar a regra fiscal para alteração.');
        Exit;
      end;
    end;

    Result := FView.AbrirEdicaoIs(Regra);
  finally
    Regra.Free;
  end;
end;

end.
