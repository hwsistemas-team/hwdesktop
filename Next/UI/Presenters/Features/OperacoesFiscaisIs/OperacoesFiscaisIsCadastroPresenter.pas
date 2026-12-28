unit OperacoesFiscaisIsCadastroPresenter;

interface

uses
  AuthorizationService, OperacoesFiscaisIsCadastroView, SalvarOperacaoFiscalIsUseCaseUnit,
  ResolverRegraFiscalIsUseCaseUnit, OperacaoFiscalIsEtdUnit, PresenterCadastroBase;

type
  // Nao conhece a consulta, a grade nem as abas; tambem nao carrega o registro.
  TOperacoesFiscaisIsCadastroPresenter = class(TPresenterCadastroBase)
  private
    // A view pertence ao frame do editor e as demais dependencias ao container de composicao: o apresentador apenas as
    // utiliza e nunca as libera.
    FView: IOperacoesFiscaisIsCadastroView;
    FSalvar: SalvarOperacaoFiscalIsUseCase;
    FResolver: ResolverRegraFiscalIsUseCase;
  public
    constructor Create(const AView: IOperacoesFiscaisIsCadastroView;
      const AAuthorization: IAuthorizationService; ASalvar: SalvarOperacaoFiscalIsUseCase;
      AResolver: ResolverRegraFiscalIsUseCase);
    function Salvar(const ARascunho: OperacaoFiscalIsEtd): Boolean;
    function AnalisarCondicoes(const ARascunho: OperacaoFiscalIsEtd): Boolean;
  end;

implementation

uses
  System.SysUtils, ResolverRegraFiscalIsTypesUnit, CreateEntityUseCaseOutputUnit;

const
  // Codigos do cadastro legado usados por esta funcionalidade. O host recebe o processo, a acao e a tabela e nao os
  // conhece.
  ProcessoGravacao = 'IS010';
  // A operacao padrao (sem grupo fiscal) exige uma autorizacao adicional de gerente.
  ProcessoGravacaoPadrao = 'IS013';
  TabelaOperacoesFiscaisIs = 'OP_FISCAIS_IS';

// A chave de negocio usada na auditoria identifica a operacao e a regra sem depender do identificador interno.
function IdentificacaoOperacao(const AOperacao: OperacaoFiscalIsEtd): string;
var
  OperacaoInterna: string;
  RegraFiscal: string;
begin
  OperacaoInterna := Trim(AOperacao.OperacaoInternaDescricao);
  if OperacaoInterna = '' then
    OperacaoInterna := 'não identificada';

  RegraFiscal := Trim(AOperacao.RegraFiscalDescricao);
  if RegraFiscal = '' then
    RegraFiscal := 'não identificada';

  Result := 'IS - ' + OperacaoInterna + ' / ' + RegraFiscal;

  if not AOperacao.GrupoFiscalId.IsNullOrWhiteSpace() then
    Result := Result + ' / ' + Trim(AOperacao.GrupoFiscalDescricao);
end;

// A operacao padrao nao possui grupo fiscal; o rotulo a distingue das operacoes especificas.
function IdentificacaoOperacaoPadrao(const AOperacao: OperacaoFiscalIsEtd): string;
begin
  Result := IdentificacaoOperacao(AOperacao) + ' / IS - Padrão';
end;

function DescricaoConfiguracao(const ARascunho: OperacaoFiscalIsEtd): string;
var
  OperacaoInterna: string;
  GrupoFiscal: string;
  RegraFiscal: string;
begin
  OperacaoInterna := Trim(ARascunho.OperacaoInternaDescricao);
  if OperacaoInterna = '' then
    OperacaoInterna := 'não identificada';

  GrupoFiscal := Trim(ARascunho.GrupoFiscalDescricao);
  if GrupoFiscal = '' then
    GrupoFiscal := 'Nenhum';

  RegraFiscal := Trim(ARascunho.RegraFiscalDescricao);
  if RegraFiscal = '' then
    RegraFiscal := 'não identificada';

  Result := Format('Op Interna [%s] / Grupo Fiscal [%s] / Regra fiscal [%s]',
    [OperacaoInterna, GrupoFiscal, RegraFiscal]);
end;

function SecaoApontamentos(const ATitulo: string; const AApontamentos: ResolverRegraFiscalIsApontamentoArray;
  ATipo: ResolverRegraFiscalIsApontamentoTipo): string;
var
  I: Integer;
  Quantidade: Integer;
  TituloSecao: string;
begin
  Result := '';
  Quantidade := 0;
  for I := 0 to High(AApontamentos) do
    if AApontamentos[I].Tipo = ATipo then
      Inc(Quantidade);

  if Quantidade = 0 then
    Exit;

  if ATipo = ratIsObservacaoOpcoes then
  begin
    if Quantidade = 1 then
      TituloSecao := 'Uma observação sobre as opções selecionadas'
    else
      TituloSecao := Format('%d observações sobre as opções selecionadas', [Quantidade]);
  end
  else
    TituloSecao := ATitulo;

  Result := TituloSecao;
  for I := 0 to High(AApontamentos) do
    if AApontamentos[I].Tipo = ATipo then
      Result := Result + sLineBreak + #149 + ' ' + AApontamentos[I].Texto;

  if ATipo = ratIsObservacaoOpcoes then
    Result := Result + sLineBreak + 'Esses campos aceitam todas as opções disponíveis. Por isso, a aplicação ' +
      'desta configuração depende dos demais critérios. Se essa abrangência é a ' +
      'desejada, mantenha as opções. Para limitar a configuração, marque somente ' +
      'as opções que ela deve aceitar.';
end;

procedure AdicionarBloco(var ATexto: string; const ABloco: string);
begin
  if ABloco = '' then
    Exit;

  if ATexto <> '' then
    ATexto := ATexto + sLineBreak + sLineBreak;
  ATexto := ATexto + ABloco;
end;

constructor TOperacoesFiscaisIsCadastroPresenter.Create(const AView: IOperacoesFiscaisIsCadastroView;
  const AAuthorization: IAuthorizationService; ASalvar: SalvarOperacaoFiscalIsUseCase;
  AResolver: ResolverRegraFiscalIsUseCase);
begin
  inherited Create(AAuthorization, TabelaOperacoesFiscaisIs);
  if AView = nil then
    raise Exception.Create('A view do cadastro de Operações Fiscais de IS não foi informada.');
  if ASalvar = nil then
    raise Exception.Create('O caso de uso de gravação de Operações Fiscais de IS não foi informado.');
  if AResolver = nil then
    raise Exception.Create('O caso de uso de análise das condições de Operações Fiscais de IS não foi informado.');

  FView := AView;
  FSalvar := ASalvar;
  FResolver := AResolver;
end;

function TOperacoesFiscaisIsCadastroPresenter.Salvar(const ARascunho: OperacaoFiscalIsEtd): Boolean;
var
  Resultado: CreateEntityUseCaseOutPut;
begin
  Result := False;

  if ARascunho = nil then
  begin
    FView.ShowError('O rascunho da operação fiscal não foi informado.');
    Exit;
  end;

  if not Autorizar(ProcessoGravacao, aaSalvar, TabelaOperacoesFiscaisIs, IdentificacaoOperacao(ARascunho)) then
    Exit;

  // A negativa da operacao padrao nao desfaz a autorizacao anterior: a aba e o rascunho permanecem sem persistir.
  if ARascunho.GrupoFiscalId.IsNull then
    if not Autorizar(ProcessoGravacaoPadrao, aaSalvar, TabelaOperacoesFiscaisIs,
      IdentificacaoOperacaoPadrao(ARascunho)) then
      Exit;

  Resultado := nil;
  try
    try
      Resultado := FSalvar.Executar(ARascunho);

      if Resultado.Validation.IsValid then
        Result := True
      else
        // A validacao volta para o editor que iniciou a gravacao.
        FView.ShowValidation(Resultado.Validation);
    except
      on E: Exception do
        ResolverErro(E, FView, 'Não foi possível salvar a operação fiscal.');
    end;
  finally
    // O resultado do caso de uso libera a entidade persistida; o apresentador nunca a devolve nem a retem.
    Resultado.Free;
  end;
end;

function TOperacoesFiscaisIsCadastroPresenter.AnalisarCondicoes(const ARascunho: OperacaoFiscalIsEtd): Boolean;
var
  Analise: ResolverRegraFiscalIsAnalise;
  EmpresaId: Integer;
  EmpresaTexto: string;
  DataTexto: string;
  Relatorio: string;
  Corpo: string;
  Resumo: string;
begin
  Result := False;
  Analise := nil;

  try
    try
      EmpresaId := 0;
      if Length(ARascunho.EmpresasId) > 0 then
        EmpresaId := ARascunho.EmpresasId[0];

      Analise := FResolver.Analisar(
        ResolverRegraFiscalIsInput.CreateParaAnalise(
          ARascunho.OperacaoInternaId, ARascunho.GrupoFiscalId.Value,
          EmpresaId, ARascunho.InicioVigencia, ARascunho));

      if EmpresaId > 0 then
        EmpresaTexto := Format('Código [%d]', [EmpresaId])
      else
        EmpresaTexto := 'Empresa não selecionada';

      if ARascunho.InicioVigencia > 0 then
        DataTexto := FormatDateTime('dd/mm/yyyy', ARascunho.InicioVigencia)
      else
        DataTexto := 'data não informada';

      Relatorio := 'Conferência da configuração do Imposto Seletivo' + sLineBreak + sLineBreak +
        'Configuração analisada' + sLineBreak + DescricaoConfiguracao(ARascunho) +
        sLineBreak + sLineBreak +
        'Empresa analisada: ' + EmpresaTexto + sLineBreak + sLineBreak +
        'Data considerada' + sLineBreak + DataTexto;

      Corpo := '';
      AdicionarBloco(Corpo, SecaoApontamentos('Uma observação sobre as opções selecionadas',
        Analise.Apontamentos, ratIsObservacaoOpcoes));
      AdicionarBloco(Corpo, SecaoApontamentos('Possível duplicidade', Analise.Apontamentos, ratIsDuplicidade));
      AdicionarBloco(Corpo, SecaoApontamentos('Possível conflito', Analise.Apontamentos, ratIsConflito));
      AdicionarBloco(Corpo, SecaoApontamentos('Regra fiscal não encontrada', Analise.Apontamentos,
        ratIsRegraAusente));
      AdicionarBloco(Corpo, SecaoApontamentos('Valor inválido', Analise.Apontamentos, ratIsValorInvalido));

      if Corpo = '' then
        Corpo := 'Nenhuma inconsistência ou possível duplicidade foi encontrada ' +
          'nas configurações consideradas para esta empresa e esta data.';

      Relatorio := Relatorio + sLineBreak + sLineBreak + Corpo + sLineBreak +
        sLineBreak + 'A conferência considera as alterações deste cadastro e os demais ' +
        'cadastros do Imposto Seletivo já salvos para a empresa e a data indicadas. As outras ' +
        'empresas selecionadas precisam de uma conferência própria.';

      if Length(Analise.Apontamentos) = 0 then
        Resumo := 'Nenhum problema encontrado'
      else
        Resumo := Format('%d ponto(s) para revisar', [Length(Analise.Apontamentos)]);

      FView.ExibirAnaliseCondicoes(Resumo, Relatorio);
      Result := True;
    except
      on E: Exception do
        ResolverErro(E, FView, 'Não foi possível analisar as condições da operação fiscal.');
    end;
  finally
    Analise.Free;
  end;
end;

end.
