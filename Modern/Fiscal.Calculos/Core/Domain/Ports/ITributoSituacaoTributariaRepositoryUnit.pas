unit ITributoSituacaoTributariaRepositoryUnit;

interface

uses              
  CacheableRepositoryUnit,
  TributoSituacaoTributariaEtdUnit,
  TipoTributoEnumUnit,
  TipoComunsUnit;

type
  ITributoSituacaoTributariaRepository = class(CacheableRepository)
  public
    function Obter(const CST: string; TipoTributoId: TipoTributoEnum; Data: TDate): TributoSituacaoTributariaEtd; virtual; abstract;
  end;

implementation

end.
