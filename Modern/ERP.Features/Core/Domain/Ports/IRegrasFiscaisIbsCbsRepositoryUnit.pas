unit IRegrasFiscaisIbsCbsRepositoryUnit;

interface

uses
  BaseRepositoryUnit,
  RegraFiscalIbsCbsEtdUnit;

type
  IRegrasFiscaisIbsCbsRepository= class(BaseRepository)
  public
    function Post(Input: RegraFiscalIbsCbsEtd): RegraFiscalIbsCbsEtd; virtual; abstract;
    function Put(Input: RegraFiscalIbsCbsEtd): RegraFiscalIbsCbsEtd; virtual; abstract;
    function GetById(const Id: string): RegraFiscalIbsCbsEtd; virtual; abstract;
    function ListCurrentAndActives(const CurrentId: string): RegrasFiscaisIbsCbsEtd; virtual; abstract;
  end;

implementation

end.
