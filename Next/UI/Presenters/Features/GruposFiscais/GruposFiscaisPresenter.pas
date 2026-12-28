unit GruposFiscaisPresenter;

interface

uses
  AuthorizationService, RemoverGrupoFiscalUseCaseUnit, GruposFiscaisView,
  ObterGruposFiscaisUseCaseUnit, NextDatasetDefinition, GruposFiscaisQueryDefinition,
  PresenterConsultaBase;

type
  // A consulta autoriza, carrega e abre a aba; a gravacao e a validacao pertencem ao apresentador do cadastro.
  TGruposFiscaisPresenter = class(TPresenterConsultaBase)
  private
    // A view pertence a tela e as demais dependencias ao container de composicao: o apresentador apenas as utiliza e
    // nunca as libera.
    FView: IGruposFiscaisView;
    FQueryDefinition: INextDatasetDefinition<TGrupoSelecionado>;
    FObterGrupoFiscal: ObterGrupoFiscalPorIdUseCase;
    FRemoverGrupoFiscal: IRemoverGrupoFiscalUseCase;
  public
    constructor Create(AView: IGruposFiscaisView; AQueryDefinition: INextDatasetDefinition<TGrupoSelecionado>;
      AAuthorization: IAuthorizationService; AObterGrupoFiscal: ObterGrupoFiscalPorIdUseCase;
      ARemoverGrupoFiscal: IRemoverGrupoFiscalUseCase);
    function EnviarParaLixeira(): Boolean;
    function SolicitarInclusao: Boolean;
    function SolicitarEdicao: Boolean;
  end;

implementation

uses
  System.SysUtils, GrupoFiscalEtdUnit, StatusRegistroEnumUnit;

const
  // Codigos do cadastro legado usados por esta funcionalidade. O host recebe o processo, a acao e a tabela e nao os
  // conhece.
  ProcessoConsulta = 'MOD008';
  ProcessoInclusao = 'MOD009';
  ProcessoAlteracao = 'MOD010';
  ProcessoExclusao = 'MOD012';
  ProcessoRestauracao = 'MOD013';
  TabelaGruposFiscais = 'GRUPOS_FISCAIS';

  SelecaoObrigatoriaMessage = 'Selecione um grupo fiscal na grade.';

constructor TGruposFiscaisPresenter.Create(AView: IGruposFiscaisView;
  AQueryDefinition: INextDatasetDefinition<TGrupoSelecionado>;
  AAuthorization: IAuthorizationService; AObterGrupoFiscal: ObterGrupoFiscalPorIdUseCase;
  ARemoverGrupoFiscal: IRemoverGrupoFiscalUseCase);
begin
  // O processo de pesquisa e a tabela padrao ficam na base, que tambem responde pela permissao da consulta.
  inherited Create(AAuthorization, ProcessoConsulta, TabelaGruposFiscais);
  if AView = nil then
    raise Exception.Create('A view de Grupos Fiscais não foi informada.');
  if AQueryDefinition = nil then
    raise Exception.Create('A consulta de Grupos Fiscais não foi informada.');
  if AObterGrupoFiscal = nil then
    raise Exception.Create('O caso de uso de carregamento de Grupos Fiscais não foi informado.');
  if ARemoverGrupoFiscal = nil then
    raise Exception.Create('O caso de uso de remoção de Grupos Fiscais não foi informado.');

  FView := AView;
  FQueryDefinition := AQueryDefinition;
  FObterGrupoFiscal := AObterGrupoFiscal;
  FRemoverGrupoFiscal := ARemoverGrupoFiscal;
end;

function TGruposFiscaisPresenter.EnviarParaLixeira(): Boolean;
var
  Selected: TGrupoSelecionado;
begin
  Result := False;

  // A linha corrente e lida uma unica vez; o mesmo registro identificado na confirmacao e enviado para a lixeira.
  if not FQueryDefinition.TryGetSelected(Selected) then
  begin
    FView.ShowError('O grupo fiscal a enviar para a lixeira não foi identificado.');
    Exit;
  end;

  if not FView.ShowDangerQuestion(Format('Deseja enviar o grupo fiscal "%s" para a lixeira?',
      [Selected.Descricao])) then
    Exit;

  if not Autorizar(ProcessoExclusao, aaExcluir) then
    Exit;

  try
    FRemoverGrupoFiscal.Executar(Selected.Id);
    Result := True;
  except
    on E: Exception do
      ResolverErro(E, FView, 'Não foi possível enviar o grupo fiscal para a lixeira.');
  end;
end;

function TGruposFiscaisPresenter.SolicitarInclusao: Boolean;
begin
  Result := False;

  if FView.AtivarInclusao then
  begin
    Result := True;
    Exit;
  end;

  // A negativa ou o cancelamento ja foi apresentado pelo legado.
  if not Autorizar(ProcessoInclusao, aaInserir) then
    Exit;

  Result := FView.AbrirInclusao;
end;

function TGruposFiscaisPresenter.SolicitarEdicao: Boolean;
var
  Selected: TGrupoSelecionado;
  Id: string;
  Carregado: GrupoFiscalEtd;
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

  if not Autorizar(ProcessoAlteracao, aaAlterar) then
    Exit;

  Carregado := nil;
  try
    try
      Carregado := FObterGrupoFiscal.Executar(Id);
      if Carregado = nil then
      begin
        FView.ShowError('O grupo fiscal selecionado não foi encontrado.');
        Exit;
      end;

      if Carregado.Ativo <> saAtivo then
      begin
        if not FView.ShowQuestion(Format('O grupo fiscal "%s" está na lixeira. Deseja restaurar o registro?',
          [Trim(Carregado.Descricao)])) then
          Exit;

        if not Autorizar(ProcessoRestauracao, aaAlterar, TabelaGruposFiscais, IntToStr(Carregado.SeqId)) then
          Exit;

        // A restauracao e persistida somente pela gravacao.
        Carregado.Ativo := saAtivo;
      end;
    except
      on E: Exception do
      begin
        ResolverErro(E, FView, 'Não foi possível carregar o grupo fiscal para alteração.');
        Exit;
      end;
    end;

    Result := FView.AbrirEdicao(Carregado);
  finally
    Carregado.Free;
  end;
end;

end.
