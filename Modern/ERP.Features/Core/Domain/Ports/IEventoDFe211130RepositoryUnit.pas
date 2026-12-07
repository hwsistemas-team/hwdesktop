unit IEventoDFe211130RepositoryUnit;

interface

uses
  BaseRepositoryUnit,
  EventoDFe211130ItemEtdUnit;

type
  IEventoDFe211130Repository = class(BaseRepository)
  public
    procedure SubstituirItens(const AEventoId: string;
      const AItens: EventoDFe211130ItemEtdArray); virtual; abstract;
    function ObterItens(const AEventoId: string): EventoDFe211130ItemEtdArray; virtual; abstract;
  end;

implementation

end.
