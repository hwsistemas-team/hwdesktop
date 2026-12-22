unit IEventoDFe112150RepositoryUnit;

interface

uses
  BaseRepositoryUnit;

type
  IEventoDFe112150Repository = class(BaseRepository)
  public
    procedure Inserir(const AEventoId: string; ADataPrevisaoEntrega: TDate); virtual; abstract;
    procedure Atualizar(const AEventoId: string; ADataPrevisaoEntrega: TDate); virtual; abstract;
    function ObterDataPrevisao(const AEventoId: string;
      out ADataPrevisaoEntrega: TDate): Boolean; virtual; abstract;
  end;

implementation

end.
