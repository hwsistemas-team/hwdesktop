unit IMunicipiosRepositoryUnit;

interface

uses
  CacheableRepositoryUnit,
  EstadoEtdUnit,
  MunicipioEtdUnit;

type
  IMunicipiosRepository = class(CacheableRepository)
  public
    function ObterMunicipio(Codigo: Integer): MunicipioEtd; virtual; abstract;
    function ListarTodos(): MunicipiosEtd; virtual; abstract;
    function ExisteUfIbgeAtiva(ACodigoUfIbge: Integer): Boolean; virtual;
    function ExisteMunicipioIbgeAtivo(ACodigoMunIbge, ACodigoUfIbge: Integer): Boolean; virtual;
    function ListarUfsAtivas(): EstadosEtd; virtual;
    function ListarMunicipiosAtivosPorUf(ACodigoUfIbge: Integer): MunicipiosEtd; virtual;
  end;

implementation

uses
  SysUtils;

{ IMunicipiosRepository }

function IMunicipiosRepository.ExisteUfIbgeAtiva(ACodigoUfIbge: Integer): Boolean;
begin
  raise Exception.Create('IMunicipiosRepository.ExisteUfIbgeAtiva não implementado.');
end;

function IMunicipiosRepository.ExisteMunicipioIbgeAtivo(
  ACodigoMunIbge, ACodigoUfIbge: Integer
): Boolean;
begin
  raise Exception.Create('IMunicipiosRepository.ExisteMunicipioIbgeAtivo não implementado.');
end;

function IMunicipiosRepository.ListarUfsAtivas(): EstadosEtd;
begin
  raise Exception.Create('IMunicipiosRepository.ListarUfsAtivas não implementado.');
end;

function IMunicipiosRepository.ListarMunicipiosAtivosPorUf(
  ACodigoUfIbge: Integer
): MunicipiosEtd;
begin
  raise Exception.Create('IMunicipiosRepository.ListarMunicipiosAtivosPorUf não implementado.');
end;

end.
