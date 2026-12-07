unit IObjectCacheUnit;

interface

type
  IObjectCache = class abstract
  public
    procedure Add(const Key: string; Obj: TObject; TTLMinutes: Integer = 0); virtual; abstract;
    function TryGetValue(const Key: string; out ClonedObj: TObject): Boolean; virtual; abstract;
    procedure Invalidate(); virtual; abstract;
  end;

implementation

end.
