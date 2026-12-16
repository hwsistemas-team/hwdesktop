unit ITiposVendasRepositoryUnit;

interface

uses  
  CacheableRepositoryUnit,
  TipoVendaEtdUnit, TipoComunsUnit;

type                                                                                                                                             
  ITiposVendasRepository = class(CacheableRepository)
  public
    function ListarPorTipo(const Tipos: TArrayString): TipoVendaEtdList; virtual; abstract;
    function GetById(Codigo: Integer; const Tipo: string): TipoVendaEtd; virtual; abstract;
  end;

implementation

end.
