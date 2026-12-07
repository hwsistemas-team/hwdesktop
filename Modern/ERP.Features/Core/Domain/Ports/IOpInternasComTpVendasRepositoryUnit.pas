unit IOpInternasComTpVendasRepositoryUnit;

interface

uses                   
  CacheableRepositoryUnit,
  OpInternaComTpVendaEtdUnit, OpInternaTpVendaVinculoModelUnit;

type                                 
  IOpInternasComTpVendasRepository = class(CacheableRepository)
  public
    function ListarPorTpVenda(CodTpVenda: Integer; const TipoTpVenda: string): OpInternasComTpVendasEtd; virtual; abstract;
    function ListarPorOpInterna(const OpInternaId: string): OpInternasComTpVendasEtd; virtual; abstract;
    function ListarPorVenda(const TipoVenda, TipoSigla: string; EmpresaId: Integer): OpInternasComTpVendasEtd; virtual; abstract;
    procedure VincularOperacoesInternasATipoVenda(const TipoVenda: OpInternaTpVendaVinculoModel; const OpInternas: OpInternaTpVendaVinculoModelArray); virtual; abstract;
    procedure VincularTiposVendasAOperacaoInterna(const OpInternaId: string; const TiposVendas: OpInternaTpVendaVinculoModelArray); virtual; abstract;
  end;

implementation

end.
