unit IErrorLoggerUnit;

interface

type      
  IErrorLogger = class abstract
  public
    procedure LogError(const Value: string); overload; virtual; abstract;
    procedure LogError(const Value: string; const Args: array of const); overload; virtual; abstract;
  end;

implementation

end.
