unit PresenterAutorizacao;

interface

uses
  System.SysUtils, AuthorizationService, ViewFeedback, IErrorLoggerUnit;

type
  // Cada funcionalidade informa a tabela padrao usada nas verificacoes.
  TPresenterAutorizacao = class
  private
    class var FLogger: IErrorLogger;
  private
    FAuthorization: IAuthorizationService;
    FTabelaPadrao: string;
  protected
    function Autorizar(const AProcessCode: string; AAction: TAuthorizationAction): Boolean; overload;
    function Autorizar(const AProcessCode: string;
      AAction: TAuthorizationAction; const ATabela: string): Boolean; overload;
    function Autorizar(const AProcessCode: string;
      AAction: TAuthorizationAction; const ATabela, AChaveNegocio: string): Boolean; overload;
    procedure AuditarSucesso(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATabela, AChaveNegocio: string; const AMessage: string = '');
    procedure AuditarFalha(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATabela, AChaveNegocio: string; const AMessage: string = '');
    procedure AuditarMensagem(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATabela, AChaveNegocio, AMessage: string);
    procedure ResolverErro(E: Exception; AViewFeedback: IViewFeedback;
      AMensagem: string = '');
  public
    constructor Create(AAuthorization: IAuthorizationService; const ATabelaPadrao: string);
    class procedure ConfigurarLogger(ALogger: IErrorLogger); static;
  end;

implementation

uses
  EValidacaoNegocioUnit, System.StrUtils;

constructor TPresenterAutorizacao.Create(AAuthorization: IAuthorizationService;
  const ATabelaPadrao: string);
begin
  inherited Create;
  if AAuthorization = nil then
    raise Exception.Create('O servico de autorizacao do apresentador nao foi informado.');
  if Trim(ATabelaPadrao) = '' then
    raise Exception.Create('A tabela padrao do apresentador nao foi informada.');

  FAuthorization := AAuthorization;
  FTabelaPadrao := ATabelaPadrao;
end;

class procedure TPresenterAutorizacao.ConfigurarLogger(ALogger: IErrorLogger);
begin
  FLogger := ALogger;
end;

function TPresenterAutorizacao.Autorizar(const AProcessCode: string; AAction: TAuthorizationAction): Boolean;
begin
  Result := Autorizar(AProcessCode, AAction, FTabelaPadrao);
end;

function TPresenterAutorizacao.Autorizar(const AProcessCode: string;
  AAction: TAuthorizationAction; const ATabela: string): Boolean;
begin
  Result := Autorizar(AProcessCode, AAction, ATabela, '');
end;

function TPresenterAutorizacao.Autorizar(const AProcessCode: string;
  AAction: TAuthorizationAction; const ATabela, AChaveNegocio: string): Boolean;
begin
  Result := FAuthorization.Authorize(AProcessCode, AAction, ATabela, AChaveNegocio).Outcome = aoAllowed;
end;

procedure TPresenterAutorizacao.AuditarSucesso(const AProcessCode: string; AAction: TAuthorizationAction;
  const ATabela, AChaveNegocio, AMessage: string);
begin
  FAuthorization.RecordSuccess(AProcessCode, AAction, ATabela, AChaveNegocio, AMessage);
end;

procedure TPresenterAutorizacao.AuditarFalha(const AProcessCode: string; AAction: TAuthorizationAction;
  const ATabela, AChaveNegocio, AMessage: string);
begin
  FAuthorization.RecordFailure(AProcessCode, AAction, ATabela, AChaveNegocio, AMessage);
end;

procedure TPresenterAutorizacao.AuditarMensagem(const AProcessCode: string; AAction: TAuthorizationAction;
  const ATabela, AChaveNegocio, AMessage: string);
begin
  FAuthorization.RecordMessage(AProcessCode, AAction, ATabela, AChaveNegocio, AMessage);
end;

procedure TPresenterAutorizacao.ResolverErro(E: Exception; AViewFeedback: IViewFeedback; AMensagem: string);
begin
  if E is EValidacaoNegocio then
    AMensagem := E.Message
  else if Assigned(FLogger) then
  begin
    AMensagem := IfThen(Trim(AMensagem) <> '',  AMensagem + sLineBreak) +
      'Erro inesperado registrado no log. Contacte o suporte técnico para mais detalhes';
    FLogger.LogError('%s/%s - %s', [Self.ClassName, E.ClassName, E.Message]);
  end;

  if Trim(AMensagem) = '' then
    AMensagem := 'A mensagem de erro capturada está vazia';

  AViewFeedback.ShowError(AMensagem);
end;

end.
