unit OperacoesFiscaisRtcPresenter;

interface

uses
  AuthorizationService, OperacoesFiscaisRtcView,
  ObterOperacaoFiscalIbsCbsPorIdUseCaseUnit, RemoverOperacaoFiscalIbsCbsUseCaseUnit,
  ObterOperacaoFiscalIsPorIdUseCaseUnit, RemoverOperacaoFiscalIsUseCaseUnit,
  NextDatasetDefinition, OperacoesFiscaisRtcQueryDefinition, PresenterConsultaBase;

type
  // A consulta autoriza, carrega e abre a aba; a gravacao e a conferencia do registro pertencem ao apresentador do
  // cadastro.
  TOperacoesFiscaisRtcPresenter = class(TPresenterConsultaBase)
  private
    // A view pertence a tela e as demais dependencias ao container de composicao: o apresentador apenas as utiliza e
    // nunca as libera.
    FView: IOperacoesFiscaisRtcView;
    FQueryDefinition: INextDatasetDefinition<TOperacaoFiscalSelecionada>;
    FRemover: RemoverOperacaoFiscalIbsCbsUseCase;
    FObter: ObterOperacaoFiscalIbsCbsPorIdUseCase;
    FRemoverIs: RemoverOperacaoFiscalIsUseCase;
    FObterIs: ObterOperacaoFiscalIsPorIdUseCase;
    function EditarIbsCbs(const AId: string): Boolean;
    function EditarIs(const AId: string): Boolean;
  public
    constructor Create(const AView: IOperacoesFiscaisRtcView;
      const AQueryDefinition: INextDatasetDefinition<TOperacaoFiscalSelecionada>;
      const AAuthorization: IAuthorizationService; AObter: ObterOperacaoFiscalIbsCbsPorIdUseCase;
      ARemover: RemoverOperacaoFiscalIbsCbsUseCase; AObterIs: ObterOperacaoFiscalIsPorIdUseCase;
      ARemoverIs: RemoverOperacaoFiscalIsUseCase);
    function EnviarParaLixeira: Boolean;
    function SolicitarInclusao: Boolean;
    function SolicitarEdicao: Boolean;
  end;

implementation

uses
  System.SysUtils, OperacaoFiscalIbsCbsEtdUnit, OperacaoFiscalIsEtdUnit,
  StatusRegistroEnumUnit, ChaveEditorTributo, TipoTributoFiscalEnumUnit;

const
  // Codigos do cadastro legado usados por esta funcionalidade. O host recebe o processo, a acao e a tabela e nao os
  // conhece.
  ProcessoConsulta = 'MOD020';
  ProcessoInclusao = 'MOD021';
  ProcessoAlteracao = 'MOD022';
  ProcessoExclusao = 'MOD024';
  ProcessoRestauracao = 'MOD025';
  TabelaOperacoesFiscais = 'OP_FISCAIS_IBSCBS';
  // Processos proprios da manutencao de IS; a consulta continua sob MOD020.
  ProcessoInclusaoIs = 'IS008';
  ProcessoAlteracaoIs = 'IS009';
  ProcessoExclusaoIs = 'IS011';
  ProcessoRestauracaoIs = 'IS012';
  TabelaOperacoesFiscaisIs = 'OP_FISCAIS_IS';
  SelecaoObrigatoriaMessage = 'Selecione uma operação fiscal na grade.';
  TributoDesconhecidoMessage = 'Não foi possível determinar o tributo da operação fiscal selecionada.';

// Acrescenta apenas a descricao existente, sem separador solto no inicio ou no fim.
function DescricaoOperacao(const AOperacaoInterna, ARegraFiscal, AGrupoFiscal: string): string;

  procedure Adicionar(const ATexto: string);
  begin
    if Trim(ATexto) = '' then
      Exit;
    if Result <> '' then
      Result := Result + ' / ';
    Result := Result + Trim(ATexto);
  end;

begin
  Result := '';
  Adicionar(AOperacaoInterna);
  Adicionar(ARegraFiscal);
  Adicionar(AGrupoFiscal);
end;

// A chave de negocio da auditoria identifica a operacao sem depender do identificador interno.
function ChaveNegocio(const ASelected: TOperacaoFiscalSelecionada): string;
var
  Descricao: string;
begin
  Descricao := DescricaoOperacao(ASelected.OperacaoInternaDescricao, ASelected.RegraFiscalDescricao,
    ASelected.GrupoFiscalDescricao);

  if ASelected.Tributo = tfIS then
    Result := 'IS - ' + Descricao
  else
    Result := Descricao;
end;

function TituloInclusao(ATributo: TipoTributoFiscalEnum): string;
begin
  Result := 'Inclusão - ' + TipoTributoFiscalEnumDisplay[ATributo];
end;

constructor TOperacoesFiscaisRtcPresenter.Create(
  const AView: IOperacoesFiscaisRtcView;
  const AQueryDefinition: INextDatasetDefinition<TOperacaoFiscalSelecionada>;
  const AAuthorization: IAuthorizationService; AObter: ObterOperacaoFiscalIbsCbsPorIdUseCase;
  ARemover: RemoverOperacaoFiscalIbsCbsUseCase; AObterIs: ObterOperacaoFiscalIsPorIdUseCase;
  ARemoverIs: RemoverOperacaoFiscalIsUseCase);
begin
  // O processo de pesquisa e a tabela padrao ficam na base, que tambem responde pela permissao da consulta.
  inherited Create(AAuthorization, ProcessoConsulta, TabelaOperacoesFiscais);
  if AView = nil then
    raise Exception.Create('A view de Operações Fiscais da RTC não foi informada.');
  if AQueryDefinition = nil then
    raise Exception.Create('A consulta de Operações Fiscais da RTC não foi informada.');
  if AObter = nil then
    raise Exception.Create('O caso de uso de carregamento de Operações Fiscais IBS/CBS não foi informado.');
  if ARemover = nil then
    raise Exception.Create('O caso de uso de remoção de Operações Fiscais IBS/CBS não foi informado.');
  if AObterIs = nil then
    raise Exception.Create('O caso de uso de carregamento de Operações Fiscais de IS não foi informado.');
  if ARemoverIs = nil then
    raise Exception.Create('O caso de uso de remoção de Operações Fiscais de IS não foi informado.');

  FView := AView;
  FQueryDefinition := AQueryDefinition;
  FObter := AObter;
  FRemover := ARemover;
  FObterIs := AObterIs;
  FRemoverIs := ARemoverIs;
end;

function TOperacoesFiscaisRtcPresenter.EnviarParaLixeira: Boolean;
var
  Selected: TOperacaoFiscalSelecionada;
  Chave: string;
begin
  Result := False;

  if not FQueryDefinition.TryGetSelected(Selected) then
    Exit;

  if (Selected.Tributo <> tfIBSCBS) and (Selected.Tributo <> tfIS) then
  begin
    FView.ShowError(TributoDesconhecidoMessage);
    Exit;
  end;

  Chave := ChaveNegocio(Selected);

  if not FView.ShowDangerQuestion(Format('Deseja enviar a operação fiscal "%s" para a lixeira?', [Chave])) then
    Exit;

  try
    if Selected.Tributo = tfIS then
    begin
      if not Autorizar(ProcessoExclusaoIs, aaExcluir, TabelaOperacoesFiscaisIs, Chave) then
        Exit;

      FRemoverIs.Executar(Selected.Id);
    end
    else
    begin
      // A exclusao IBS/CBS preserva a chamada sem chave de negocio usada pelo fluxo atual.
      if not Autorizar(ProcessoExclusao, aaExcluir) then
        Exit;

      FRemover.Executar(Selected.Id);
    end;

    Result := True;
  except
    on E: Exception do
      ResolverErro(E, FView, 'Não foi possível enviar a operação fiscal para a lixeira.');
  end;
end;

function TOperacoesFiscaisRtcPresenter.SolicitarInclusao: Boolean;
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
    if not Autorizar(ProcessoInclusaoIs, aaInserir, TabelaOperacoesFiscaisIs) then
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

function TOperacoesFiscaisRtcPresenter.SolicitarEdicao: Boolean;
var
  Selected: TOperacaoFiscalSelecionada;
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

function TOperacoesFiscaisRtcPresenter.EditarIbsCbs(const AId: string): Boolean;
var
  Operacao: OperacaoFiscalIbsCbsEtd;
  Descricao: string;
begin
  Result := False;

  // A permissao de alteracao e verificada antes de qualquer leitura.
  if not Autorizar(ProcessoAlteracao, aaAlterar) then
    Exit;

  Operacao := nil;
  try
    try
      Operacao := FObter.Executar(AId);
      if Operacao = nil then
      begin
        FView.ShowError('A operação fiscal selecionada não foi encontrada.');
        Exit;
      end;

      Descricao := DescricaoOperacao(Operacao.OperacaoInternaDescricao, Operacao.RegraFiscalDescricao,
        Operacao.GrupoFiscalDescricao);

      if Operacao.Ativo <> saAtivo then
      begin
        if not FView.ShowQuestion(Format('A operação fiscal "%s" está na lixeira. Deseja restaurar o registro?',
          [Descricao])) then
          Exit;

        if not Autorizar(ProcessoRestauracao, aaAlterar) then
          Exit;

        // A restauracao so e persistida pela gravacao.
        Operacao.Ativo := saAtivo;
      end;
    except
      on E: Exception do
      begin
        ResolverErro(E, FView, 'Não foi possível carregar a operação fiscal para alteração.');
        Exit;
      end;
    end;

    Result := FView.AbrirEdicao(Operacao);
  finally
    // A view copia a operacao para o rascunho do frame; a entidade continua pertencendo a este metodo e e liberada no
    // finally.
    Operacao.Free;
  end;
end;

function TOperacoesFiscaisRtcPresenter.EditarIs(const AId: string): Boolean;
var
  Operacao: OperacaoFiscalIsEtd;
  Descricao: string;
begin
  Result := False;

  // A permissao de alteracao e verificada antes de qualquer leitura do registro IS.
  if not Autorizar(ProcessoAlteracaoIs, aaAlterar, TabelaOperacoesFiscaisIs) then
    Exit;

  Operacao := nil;
  try
    try
      Operacao := FObterIs.Executar(AId);
      if Operacao = nil then
      begin
        FView.ShowError('A operação fiscal selecionada não foi encontrada.');
        Exit;
      end;

      Descricao := 'IS - ' + DescricaoOperacao(Operacao.OperacaoInternaDescricao, Operacao.RegraFiscalDescricao,
        Operacao.GrupoFiscalDescricao);

      if Operacao.Ativo <> saAtivo then
      begin
        if not FView.ShowQuestion(Format('A operação fiscal "%s" está na lixeira. Deseja restaurar o registro?',
          [Descricao])) then
          Exit;

        if not Autorizar(ProcessoRestauracaoIs, aaAlterar, TabelaOperacoesFiscaisIs, Descricao) then
          Exit;

        // A restauracao so e persistida pela gravacao.
        Operacao.Ativo := saAtivo;
      end;
    except
      on E: Exception do
      begin
        ResolverErro(E, FView, 'Não foi possível carregar a operação fiscal para alteração.');
        Exit;
      end;
    end;

    Result := FView.AbrirEdicaoIs(Operacao);
  finally
    Operacao.Free;
  end;
end;

end.
