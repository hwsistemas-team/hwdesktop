unit FakeMarcoFiscalCacheUnit;

interface

uses
  IMarcoFiscalCacheUnit;

type
  TFakeMarcoFiscalCache = class(TInterfacedObject, IMarcoFiscalCache)
  public
    function TentarObter(const AChave: string;
      out AVigencias: TVigenciasMarcoFiscal): Boolean;
    procedure Guardar(const AChave: string;
      const AVigencias: TVigenciasMarcoFiscal);
  end;

implementation

function TFakeMarcoFiscalCache.TentarObter(const AChave: string;
  out AVigencias: TVigenciasMarcoFiscal): Boolean;
begin
  AVigencias.Producao := 0;
  AVigencias.Homologacao := 0;
  Result := False;
end;

procedure TFakeMarcoFiscalCache.Guardar(const AChave: string;
  const AVigencias: TVigenciasMarcoFiscal);
begin
end;

end.
