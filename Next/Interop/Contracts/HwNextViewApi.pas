// Delphi 2006
unit HwNextViewApi;

interface

uses
  {$IFDEF VER180}
  Windows
  {$ELSE}
  Winapi.Windows
  {$ENDIF};

const
  HW_NEXT_VIEW_API_VERSION     = 13;
  HW_NEXT_ERROR_CAPACITY       = 1024; // buffer do chamador, incluindo #0
  HW_NEXT_IDENTIFIER_MAX_CHARS = 63;

  // Qualquer outro valor e tratado pelo modulo como indisponivel.
  HW_NEXT_AUTH_UNAVAILABLE = 0;
  HW_NEXT_AUTH_DENIED      = 1;
  HW_NEXT_AUTH_ALLOWED     = 2;

  // Qualquer outro valor e tratado pelo host como invalido (retorna False sem gravar).
  HW_NEXT_AUDIT_OUTCOME_NONE    = 0; // texto livre, sem prefixo de resultado
  HW_NEXT_AUDIT_OUTCOME_FAILURE = 1; // host resolve com strFalha ('FALHA')
  HW_NEXT_AUDIT_OUTCOME_SUCCESS = 2; // host resolve com strSucesso ('SUCESSO')

  // Bits de opcao passados em AOptions. Zero e o padrao das consultas: MDI, instancia unica, ocultar no fechamento
  // individual.
  HW_NEXT_OPT_MODAL    = $00000001;
  HW_NEXT_OPT_MULTIPLE = $00000002;
  HW_NEXT_OPT_DESTROY  = $00000004;
  HW_NEXT_OPT_KNOWN    = $00000007;

type
  THwNextApiVersion = function: Integer; stdcall;
  // A area cliente do proprio formulario; os dois valores so sao preenchidos quando a abertura conclui.
  THwNextOpenView = function(AIdentifier: PWideChar; AParent, ACloseTarget,
    AApplication: HWND; AOptions: Cardinal; AInstanceNumber: Integer;
    AInitialWidth, AInitialHeight: PInteger): HWND; stdcall;
  THwNextResizeView = function(AView: HWND; AWidth, AHeight: Integer): LongBool; stdcall;
  THwNextFocusView = function(AView: HWND): LongBool; stdcall;
  THwNextDestroyView = function(AView: HWND): LongBool; stdcall;
  // Verdadeiro quando a view pode fechar agora; False tambem cobre falha da consulta ou view desconhecida.
  THwNextCanCloseView = function(AView: HWND): LongBool; stdcall;
  THwNextProcessKey = function(AView, ATarget: HWND; AMessage: Cardinal;
    AWParam: WPARAM; ALParam: LPARAM): LongBool; stdcall;
  THwNextViewCount = function: Integer; stdcall;
  THwNextShutdown = function: LongBool; stdcall;
  THwNextLastError = function(ABuffer: PWideChar; ACapacity: Integer): Integer; stdcall;
  // Publica apenas a identidade da sessao, sem abrir conexao, consultar o banco ou montar a infraestrutura do Next.
  // Os buffers de caracteres pertencem ao chamador e sao validos somente durante a chamada.
  THwNextSetSession = function(ACompanyCode: Integer; AUserLogin: PWideChar): LongBool; stdcall;
  // Inicializa a infraestrutura e prepara a empresa atual. Repetivel; os buffers pertencem ao chamador.
  THwNextInitialize = function(ADatabaseName, ADatabaseUserName, ADatabasePassword: PWideChar): LongBool; stdcall;
  // Verdadeiro somente quando a empresa atual esta preparada para uso.
  THwNextIsAvailable = function: LongBool; stdcall;
  // Callback sincrono de autorizacao: recebe o codigo do processo, a acao ja convertida em texto, a tabela da regra e a
  // chave de negocio do registro, todos definidos pelo modulo. Os buffers pertencem ao chamador e valem somente durante
  // a chamada; o host aplica a regra do processo e da acao.
  THwNextAuthorizationCallbackV2 = function(AProcessCode, AAction, ATable,
    ABusinessKey: PWideChar): Integer; stdcall;
  THwNextSetAuthorizationCallbackV2 = function(
    ACallback: THwNextAuthorizationCallbackV2): LongBool; stdcall;
  // Callback sincrono de auditoria pos-operacao: recebe o codigo do processo, a acao ja convertida em texto, a tabela
  // da regra, a chave de negocio do registro, o indicador de resultado (HW_NEXT_AUDIT_OUTCOME_*) e uma mensagem.
  // A mensagem e opcional para HW_NEXT_AUDIT_OUTCOME_SUCCESS e HW_NEXT_AUDIT_OUTCOME_FAILURE, e obrigatoria (nao vazia
  // apos Trim) para HW_NEXT_AUDIT_OUTCOME_NONE. Os buffers pertencem ao chamador e valem somente durante a chamada; o
  // host grava no mecanismo legado (TAudit_OOP.GravarMensagemProcesso) usando a sessao corrente. Retorna True quando a
  // chamada ao mecanismo legado conclui sem excecao, e False em entrada invalida ou excecao no host.
  THwNextAuditCallback = function(AProcessCode, AAction, ATable, ABusinessKey: PWideChar;
    AOutcome: Integer; AMessage: PWideChar): LongBool; stdcall;
  THwNextSetAuditCallback = function(ACallback: THwNextAuditCallback): LongBool; stdcall;

implementation

end.
