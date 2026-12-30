unit IOperacoesInternasRepositoryUnit;

interface

uses
  BaseRepositoryUnit,
  OperacaoInternaEtdUnit;

type
  IOperacoesInternasRepository = class(BaseRepository)
  public
    function Post(Input: OperacaoInternaEtd): OperacaoInternaEtd; virtual; abstract;
    function Put(Input: OperacaoInternaEtd): OperacaoInternaEtd; virtual; abstract;
    function GetById(const Id: string): OperacaoInternaEtd; virtual; abstract;
    function ListCurrentAndActives(const CurrentId: string): OperacoesInternasEtd; virtual; abstract;
    function PossuiUsoEmDocumentos(const Id: string): Boolean; virtual; abstract;
  end;

implementation

end.