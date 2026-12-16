unit BaseClassUnit;

interface

uses
  SysUtils;

type
  BaseClass = class
  public
    procedure FreeSafe();
  end;

implementation

{ BaseClass }

procedure BaseClass.FreeSafe;
begin
  Self.Free()
end;

end.
