unit IRegimesSimplesRepositoryUnit;

interface

uses
  TipoComunsUnit,
  DateAndTimeNullableUnit,
  BaseRepositoryUnit,
  RegimeSimplesEtdUnit,
  RegimeSimplesTypesUnit;

type
  IRegimesSimplesRepository = class(BaseRepository)
  public
    function ObterPorId(const AId: string; AEmpresaId: Integer): RegimeSimplesEtd; virtual; abstract;
    function ListarPorEmpresa(AEmpresaId: Integer): RegimeSimplesEtdList; virtual; abstract;
    function ListarPorEmpresaParaGravacao(AEmpresaId: Integer): RegimeSimplesEtdList; virtual; abstract;
    function Inserir(const AVigencia: RegimeSimplesEtd): RegimeSimplesEtd; virtual; abstract;
    function Atualizar(const AVigencia: RegimeSimplesEtd): RegimeSimplesEtd; virtual; abstract;
    function DefinirFim(const AId: string; AEmpresaId: Integer; AFim: TDate): Boolean; virtual; abstract;
    function LimparFim(const AId: string; AEmpresaId: Integer): Boolean; virtual; abstract;
    function Excluir(const AId: string; AEmpresaId: Integer; AInicioVigencia: TDate;
      const AFimVigencia: DateNullable; ARegime: RegimeApuracaoSimples): Boolean; virtual; abstract;
  end;

implementation

end.
