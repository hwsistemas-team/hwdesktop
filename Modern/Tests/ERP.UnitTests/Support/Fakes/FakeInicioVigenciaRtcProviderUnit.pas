unit FakeInicioVigenciaRtcProviderUnit;

interface

uses
  InicioVigenciaRtcUnit;

type
  TFakeInicioVigenciaRtcProvider = class(TInterfacedObject, IInicioVigenciaRtcProvider)
  private
    FDataIbsCbs: TDate;
    FDataImpostoSeletivo: TDate;
  public
    constructor Create(const AData: TDate); overload;
    constructor Create(const ADataIbsCbs, ADataImpostoSeletivo: TDate); overload;
    function ObterIbsCbs: TDate;
    function ObterImpostoSeletivo: TDate;
  end;

implementation

constructor TFakeInicioVigenciaRtcProvider.Create(const AData: TDate);
begin
  Create(AData, AData);
end;

constructor TFakeInicioVigenciaRtcProvider.Create(const ADataIbsCbs, ADataImpostoSeletivo: TDate);
begin
  inherited Create;
  FDataIbsCbs := ADataIbsCbs;
  FDataImpostoSeletivo := ADataImpostoSeletivo;
end;

function TFakeInicioVigenciaRtcProvider.ObterIbsCbs: TDate;
begin
  Result := FDataIbsCbs;
end;

function TFakeInicioVigenciaRtcProvider.ObterImpostoSeletivo: TDate;
begin
  Result := FDataImpostoSeletivo;
end;

end.
