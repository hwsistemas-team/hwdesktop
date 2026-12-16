unit ISqlLoggerUnit;

interface

uses ParameterValueUnit;

type
  SqlLoggerOption = (loQuery, loParam);
  SqlLoggerOptions = set of SqlLoggerOption;
                    
  ISqlLogger = class abstract
  public
    procedure BeginQuery(const SQL: string; const Parameters: ParametersValues); overload; virtual; abstract;
    procedure BeginQuery(const SQL: string; BatchCount: Integer; const Parameters: ParametersValues); overload; virtual; abstract;
    procedure EndQuerySuccess(RowsAffected: Integer = 0); virtual; abstract;
    procedure EndQueryError(const Error: string; const Parameters: ParametersValues; BatchIndex: Integer = -1); virtual; abstract;
    procedure SetOptions(Options: SqlLoggerOptions = [ loQuery ]); virtual; abstract;
    procedure WriteToLog(const Content: string); virtual; abstract;
  end;

implementation

end.
