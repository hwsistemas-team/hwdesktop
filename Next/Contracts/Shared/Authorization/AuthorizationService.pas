unit AuthorizationService;

interface

type
  TAuthorizationAction = (aaVisualizar, aaExcluir, aaInserir, aaSalvar, aaAlterar, aaValidar);

  // aoUnavailable cobre callback ausente, acao desconhecida e falha na chamada.
  TAuthorizationOutcome = (aoAllowed, aoDenied, aoUnavailable);

  TAuthorizationResult = record
    Outcome: TAuthorizationOutcome;
  end;

  // Os consumidores prosseguem apenas com aoAllowed; negativa e cancelamento continuam com o mecanismo legado.
  IAuthorizationComunicator = interface
    ['{85fd6012-cbc5-4366-bb80-905967ff24e3}']
    procedure Comunicate(const AMessage: string);
  end;

  // O host aplica as regras de autorizacao e registra a auditoria pos-operacao do processo solicitado; o adaptador
  // cuida do protocolo textual. A chave de negocio acompanha a auditoria.
  IAuthorizationService = interface
    ['{A1D4C7E2-5B8F-4F63-9E27-0C6B3D8A5F19}']
    function Authorize(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable: string): TAuthorizationResult; overload;
    function Authorize(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable, ABusinessKey: string): TAuthorizationResult; overload;
    procedure RecordSuccess(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable, ABusinessKey: string; const AMessage: string = '');
    procedure RecordFailure(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable, ABusinessKey: string; const AMessage: string = '');
    procedure RecordMessage(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable, ABusinessKey, AMessage: string);
    procedure SetComunicator(AComunicator: IAuthorizationComunicator);
  end;

implementation

end.