unit IRecordCacheUnit;

interface

type
  IRecordCache = class abstract
  public
    procedure Add(const Key: string; Value: Pointer); virtual; abstract;
    function TryGetValue(const Key: string; out Value: Pointer): Boolean; virtual; abstract;
    function NewRecord(RecordSize: Integer): Pointer; virtual; abstract;
  end;

implementation

end.
