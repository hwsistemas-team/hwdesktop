unit IMarcoFiscalCacheUnit;

interface

uses
  TipoComunsUnit;

type
  TVigenciasMarcoFiscal = record
    Producao: TDate;
    Homologacao: TDate;
  end;

  IMarcoFiscalCache = interface
    ['{E419C327-DC4E-4169-AF19-9E8F7D05F1FF}']
    function TentarObter(const AChave: string;
      out AVigencias: TVigenciasMarcoFiscal): Boolean;
    // Associa as vigências ao estado validado pelo TentarObter que precedeu a leitura no banco.
    procedure Guardar(const AChave: string;
      const AVigencias: TVigenciasMarcoFiscal);
  end;

implementation

end.
