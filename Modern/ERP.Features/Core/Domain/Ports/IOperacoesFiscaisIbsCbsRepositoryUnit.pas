unit IOperacoesFiscaisIbsCbsRepositoryUnit;

interface

uses
  BaseRepositoryUnit,
  TipoComunsUnit,
  OperacaoFiscalIbsCbsEtdUnit;

type                                  
  IOperacoesFiscaisIbsCbsRepository = class(BaseRepository)
  public
    function Post(Input: OperacaoFiscalIbsCbsEtd): OperacaoFiscalIbsCbsEtd; virtual; abstract;
    function Put(Input: OperacaoFiscalIbsCbsEtd): OperacaoFiscalIbsCbsEtd; virtual; abstract;
    function GetById(const Id: string): OperacaoFiscalIbsCbsEtd; virtual; abstract;
    function GetByOpInternaGrupoFiscal(
      const OpInternaId, GrupoFiscalId: string;
      EmpresaId: Integer;
      Data: TDate
    ): OperacaoFiscalIbsCbsEtdList; virtual; abstract;
  end;

implementation

end.
