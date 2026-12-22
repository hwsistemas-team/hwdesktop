unit TributoDFeTribSNIbsCbsEtdUnit;

interface

uses
  SysUtils,
  DoubleNullableUnit;

type
  TributoDFeTribSNIbsCbsEtd = class
  private
    FId: string;
    FPIbsSN: DoubleNullable;
    FVIbsSN: DoubleNullable;
    FPCbsSN: Double;
    FVCbsSN: Double;
  public
    constructor Create; overload;
    constructor Create(
      const AId: string;
      const APIbsSN: DoubleNullable;
      const AVIbsSN: DoubleNullable;
      APCbsSN: Double;
      AVCbsSN: Double
    ); overload;

    function Clone(): TributoDFeTribSNIbsCbsEtd;
    function IsEqualTo(const Other: TributoDFeTribSNIbsCbsEtd): Boolean;

    property Id: string read FId write FId;
    property PIbsSN: DoubleNullable read FPIbsSN write FPIbsSN;
    property VIbsSN: DoubleNullable read FVIbsSN write FVIbsSN;
    property PCbsSN: Double read FPCbsSN write FPCbsSN;
    property VCbsSN: Double read FVCbsSN write FVCbsSN;
  end;

implementation

constructor TributoDFeTribSNIbsCbsEtd.Create;
begin
  // Construtor vazio
end;

function TributoDFeTribSNIbsCbsEtd.Clone: TributoDFeTribSNIbsCbsEtd;
begin
  if Self = nil then
    Result := nil
  else
    Result := TributoDFeTribSNIbsCbsEtd.Create(
      FId,
      FPIbsSN,
      FVIbsSN,
      FPCbsSN,
      FVCbsSN
    );
end;

constructor TributoDFeTribSNIbsCbsEtd.Create(
  const AId: string;
  const APIbsSN: DoubleNullable;
  const AVIbsSN: DoubleNullable;
  APCbsSN: Double;
  AVCbsSN: Double
);
begin
  FId := AId;
  FPIbsSN := APIbsSN;
  FVIbsSN := AVIbsSN;
  FPCbsSN := APCbsSN;
  FVCbsSN := AVCbsSN;
end;

function TributoDFeTribSNIbsCbsEtd.IsEqualTo(
  const Other: TributoDFeTribSNIbsCbsEtd): Boolean;
begin
  if (Self = nil) or (Other = nil) then
    Result := (Self = nil) and (Other = nil)
  else
    Result := (Self.Id = Other.Id)
      and Self.PIbsSN.IsEqualTo(Other.PIbsSN)
      and Self.VIbsSN.IsEqualTo(Other.VIbsSN)
      and (Self.PCbsSN = Other.PCbsSN)
      and (Self.VCbsSN = Other.VCbsSN);
end;

end.
