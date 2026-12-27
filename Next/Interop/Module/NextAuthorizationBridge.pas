unit NextAuthorizationBridge;

interface

uses
  HwNextViewApi;

// Ponte dos callbacks de autorizacao V2 e auditoria pos-operacao informados pelo host; o modulo apenas guarda os
// ponteiros recebidos. A troca ocorre na thread visual, antes de qualquer tela ser criada e depois que todas forem
// liberadas, por isso nao ha sincronizacao.

procedure SetAuthorizationCallbackV2(ACallback: THwNextAuthorizationCallbackV2);
function GetAuthorizationCallbackV2: THwNextAuthorizationCallbackV2;
procedure SetAuditCallback(ACallback: THwNextAuditCallback);
function GetAuditCallback: THwNextAuditCallback;

implementation

var
  AuthorizationCallbackV2: THwNextAuthorizationCallbackV2;
  AuditCallback: THwNextAuditCallback;

procedure SetAuthorizationCallbackV2(ACallback: THwNextAuthorizationCallbackV2);
begin
  AuthorizationCallbackV2 := ACallback;
end;

function GetAuthorizationCallbackV2: THwNextAuthorizationCallbackV2;
begin
  Result := AuthorizationCallbackV2;
end;

procedure SetAuditCallback(ACallback: THwNextAuditCallback);
begin
  AuditCallback := ACallback;
end;

function GetAuditCallback: THwNextAuditCallback;
begin
  Result := AuditCallback;
end;

end.