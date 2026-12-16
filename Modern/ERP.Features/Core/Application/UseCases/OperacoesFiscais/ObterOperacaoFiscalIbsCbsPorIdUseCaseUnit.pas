unit ObterOperacaoFiscalIbsCbsPorIdUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  IOperacoesFiscaisIbsCbsRepositoryUnit,
  OperacaoFiscalIbsCbsEtdUnit;

type       
  // TODO contrato: converter para interface (ver handoff INTF_ON)
  (*
  IObterOperacaoFiscalIbsCbsPorIdUseCase = interface
    ['{1C866EB6-6350-45CE-9CF1-6B933C3169B8}']
    function Executar(const Id: string): OperacaoFiscalIbsCbsEtd;
  end;
  *)

  ObterOperacaoFiscalIbsCbsPorIdUseCase = class(BaseUseCase)
  private
    FOperacoesFiscaisIbsCbsRepo: IOperacoesFiscaisIbsCbsRepository;
  public
    constructor Create(const OperacoesFiscaisIbsCbsRepo: IOperacoesFiscaisIbsCbsRepository);

    function Executar(const Id: string): OperacaoFiscalIbsCbsEtd;
  end;

implementation

{ ObterOperacaoFiscalIbsCbsPorIdUseCase }

constructor ObterOperacaoFiscalIbsCbsPorIdUseCase.Create(const OperacoesFiscaisIbsCbsRepo: IOperacoesFiscaisIbsCbsRepository);
begin
  FOperacoesFiscaisIbsCbsRepo := OperacoesFiscaisIbsCbsRepo;
end;

function ObterOperacaoFiscalIbsCbsPorIdUseCase.Executar(const Id: string): OperacaoFiscalIbsCbsEtd;
begin
  Result := FOperacoesFiscaisIbsCbsRepo.GetById(Id);
end;

end.
