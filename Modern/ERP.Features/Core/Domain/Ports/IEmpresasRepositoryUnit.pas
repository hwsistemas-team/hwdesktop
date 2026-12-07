unit IEmpresasRepositoryUnit;

interface

uses              
  CacheableRepositoryUnit,
  EmpresaEtdUnit;

type
  IEmpresasRepository = class(CacheableRepository)
  public
    function ListarPorUsuarioPermitido(const Usuario: string): EmpresasEtd; virtual; abstract;
    function ListarTodas(): EmpresasEtd; virtual; abstract;
    function GetByKey(EmpresaId: Integer): EmpresaEtd; virtual; abstract;
  end;

implementation

end.
