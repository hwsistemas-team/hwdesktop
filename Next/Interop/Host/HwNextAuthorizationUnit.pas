// Delphi 2006
unit HwNextAuthorizationUnit;

interface

uses
  HwNextViewApi;

// Callbacks sincronos consultados pelo modulo Next para autorizar operacoes e registrar auditoria pos-operacao.
// Ambos usam TAudit_OOP, que obtem empresa, usuario e conexao da sessao ERP corrente. Na autorizacao, o host nao abre
// dialogo: negativa, senha de gerente e cancelamento continuam no mecanismo legado. Nenhuma excecao cruza a DLL.

function HwNextAuthorizeV2(AProcessCode, AAction, ATable,
  ABusinessKey: PWideChar): Integer; stdcall;
function HwNextRecordAudit(AProcessCode, AAction, ATable, ABusinessKey: PWideChar;
  AOutcome: Integer; AMessage: PWideChar): LongBool; stdcall;

implementation

uses
  SysUtils, hw_audit_utils;

// Os buffers pertencem ao chamador e valem somente durante a chamada. A conversao e sincrona e nenhum ponteiro e
// retido.
function CallbackText(AValue: PWideChar): string;
begin
  if AValue = nil then
    Result := ''
  else
    Result := string(WideString(AValue));
end;

function HwNextAuthorizeV2(AProcessCode, AAction, ATable,
  ABusinessKey: PWideChar): Integer; stdcall;
var
  ProcessCode, Action, TableName, BusinessKey: string;
  Auditor: TAudit_OOP;
begin
  // Padrao seguro: dado incompleto ou falha mantem a operacao bloqueada.
  Result := HW_NEXT_AUTH_UNAVAILABLE;
  try
    ProcessCode := CallbackText(AProcessCode);
    Action := CallbackText(AAction);
    TableName := CallbackText(ATable);
    BusinessKey := CallbackText(ABusinessKey);

    // O processo e a acao identificam a regra consultada; a tabela e a chave apenas acompanham a auditoria e podem vir
    // vazias.
    if (ProcessCode = '') or (Action = '') then
      Exit;

    Auditor := TAudit_OOP.Create;
    try
      Auditor.Tabela := TableName;
      // Processo limpa a chave; a chave de negocio do registro e definida depois.
      Auditor.Processo(ProcessCode);
      Auditor.Chave := BusinessKey;
      // A senha de gerente e as mensagens de negativa ou cancelamento pertencem a AcaoPermitida.
      if Auditor.AcaoPermitida(Action) then
        Result := HW_NEXT_AUTH_ALLOWED
      else
        Result := HW_NEXT_AUTH_DENIED;
    finally
      Auditor.Free;
    end;
  except
    // Nenhuma falha de autorizacao pode atravessar a fronteira da DLL.
    Result := HW_NEXT_AUTH_UNAVAILABLE;
  end;
end;

function HwNextRecordAudit(AProcessCode, AAction, ATable, ABusinessKey: PWideChar;
  AOutcome: Integer; AMessage: PWideChar): LongBool; stdcall;
var
  ProcessCode, Action, TableName, BusinessKey, MessageText, FinalMessage: string;
  Auditor: TAudit_OOP;
begin
  Result := False;
  try
    ProcessCode := AnsiUpperCase(Trim(CallbackText(AProcessCode)));
    Action := AnsiUpperCase(Trim(CallbackText(AAction)));
    TableName := CallbackText(ATable);
    BusinessKey := CallbackText(ABusinessKey);
    MessageText := AnsiUpperCase(Trim(CallbackText(AMessage)));

    if (ProcessCode = '') or (Action = '') then
      Exit;

    case AOutcome of
      HW_NEXT_AUDIT_OUTCOME_NONE:
        begin
          if MessageText = '' then
            Exit;
          FinalMessage := MessageText;
        end;
      HW_NEXT_AUDIT_OUTCOME_FAILURE:
        FinalMessage := Trim(strFalha + ' ' + MessageText);
      HW_NEXT_AUDIT_OUTCOME_SUCCESS:
        FinalMessage := Trim(strSucesso + ' ' + MessageText);
    else
      Exit;
    end;

    Auditor := TAudit_OOP.Create;
    try
      Auditor.Tabela := TableName;
      // Processo limpa a chave; a chave de negocio do registro e definida depois.
      Auditor.Processo(ProcessCode);
      Auditor.Chave := BusinessKey;
      Auditor.Acao := Action;
      Auditor.GravarMensagemProcesso(FinalMessage);
      Result := True;
    finally
      Auditor.Free;
    end;
  except
    // Nenhuma falha de auditoria pode atravessar a fronteira da DLL.
    Result := False;
  end;
end;

end.
