unit INbsRepositoryUnit;

interface

uses
  CacheableRepositoryUnit,
  NbsEtdUnit,
  TipoComunsUnit;

type
  INbsRepository = class(CacheableRepository)
  public
    function ObterNbs(const Nbs: string; Data: TDate): NbsEtd; virtual; abstract;
    // Nao abstrato (default nil) para preservar os test doubles existentes sem
    // alteracao fora do escopo do incremento.
    function ListarNbs(Data: TDate): NbssEtd; virtual;
  end;

implementation

function INbsRepository.ListarNbs(Data: TDate): NbssEtd;
begin
  Result := nil;
end;

end.
