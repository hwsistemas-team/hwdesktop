unit IMunicipiosRepositoryUnit;

interface

uses             
  CacheableRepositoryUnit,
  MunicipioEtdUnit;

type
  IMunicipiosRepository = class(CacheableRepository)
  public
    function ObterMunicipio(Codigo: Integer): MunicipioEtd; virtual; abstract;
    function ListarTodos(): MunicipiosEtd; virtual; abstract;
  end;

implementation

end.
