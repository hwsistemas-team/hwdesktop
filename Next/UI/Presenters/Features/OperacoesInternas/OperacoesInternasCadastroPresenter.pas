unit OperacoesInternasCadastroPresenter;

interface

uses
  AuthorizationService, OperacoesInternasCadastroView, PresenterCadastroBase,
  SalvarOperacaoInternaUseCaseUnit, ObterUsosOperacaoInternaPadraoUseCaseUnit,
  OperacaoInternaEtdUnit, TipoOperacaoInternaPadraoEnumUnit;

type
  TOperacoesInternasCadastroPresenter = class(TPresenterCadastroBase)
  private
    FView: IOperacoesInternasCadastroView;
    FSalvarOperacaoInterna: SalvarOperacaoInternaUseCase;
    FObterUsosPadrao: IObterUsosOperacaoInternaPadraoUseCase;
  public
    constructor Create(const AView: IOperacoesInternasCadastroView;
      const AAuthorization: IAuthorizationService;
      ASalvarOperacaoInterna: SalvarOperacaoInternaUseCase;
      AObterUsosPadrao: IObterUsosOperacaoInternaPadraoUseCase);
    function Salvar(const ARascunho: OperacaoInternaEtd): Boolean;
    function ObterUsosPadrao(const AOperacaoInternaId: string): TipoOperacaoInternaPadraoSet;
  end;

implementation

uses
  System.SysUtils, CreateEntityUseCaseOutputUnit;

const
  ProcessoGravacao = 'MOD004';
  TabelaOperacoesInternas = 'OP_INTERNAS';

constructor TOperacoesInternasCadastroPresenter.Create(
  const AView: IOperacoesInternasCadastroView;
  const AAuthorization: IAuthorizationService;
  ASalvarOperacaoInterna: SalvarOperacaoInternaUseCase;
  AObterUsosPadrao: IObterUsosOperacaoInternaPadraoUseCase);
begin
  inherited Create(AAuthorization, TabelaOperacoesInternas);
  if AView = nil then
    raise Exception.Create('A view do cadastro de Operações Internas não foi informada.');
  if ASalvarOperacaoInterna = nil then
    raise Exception.Create('O caso de uso de gravação de Operações Internas não foi informado.');
  if AObterUsosPadrao = nil then
    raise Exception.Create('O caso de uso de consulta de usos padrão não foi informado.');

  FView := AView;
  FSalvarOperacaoInterna := ASalvarOperacaoInterna;
  FObterUsosPadrao := AObterUsosPadrao;
end;

function TOperacoesInternasCadastroPresenter.Salvar(const ARascunho: OperacaoInternaEtd): Boolean;
var
  Resultado: CreateEntityUseCaseOutPut;
  ChaveNegocio: string;
begin
  Result := False;

  if ARascunho = nil then
  begin
    FView.ShowError('O rascunho da operação interna não foi informado.');
    Exit;
  end;

  if ARascunho.SeqId > 0 then
    ChaveNegocio := IntToStr(ARascunho.SeqId)
  else
    ChaveNegocio := '';

  if not Autorizar(ProcessoGravacao, aaSalvar, TabelaOperacoesInternas, ChaveNegocio) then
    Exit;

  Resultado := nil;
  try
    try
      Resultado := FSalvarOperacaoInterna.Executar(ARascunho);

      if Resultado.Validation.IsValid then
      begin
        if (ChaveNegocio = '') and (Resultado.OutputObj is OperacaoInternaEtd) and
           (OperacaoInternaEtd(Resultado.OutputObj).SeqId > 0) then
          ChaveNegocio := IntToStr(OperacaoInternaEtd(Resultado.OutputObj).SeqId);

        Result := True;
        AuditarSucesso(ProcessoGravacao, aaSalvar, TabelaOperacoesInternas, ChaveNegocio);
      end
      else
        FView.ShowValidation(Resultado.Validation);
    except
      on E: Exception do
        ResolverErro(E, FView, 'Não foi possível salvar a operação interna.');
    end;
  finally
    Resultado.Free;
  end;
end;

function TOperacoesInternasCadastroPresenter.ObterUsosPadrao(
  const AOperacaoInternaId: string): TipoOperacaoInternaPadraoSet;
begin
  Result := [];
  if Trim(AOperacaoInternaId) = '' then
    Exit;

  try
    Result := FObterUsosPadrao.Executar(AOperacaoInternaId);
  except
    on E: Exception do
      ResolverErro(E, FView, 'Não foi possível consultar se a operação interna está configurada como padrão.');
  end;
end;

end.
