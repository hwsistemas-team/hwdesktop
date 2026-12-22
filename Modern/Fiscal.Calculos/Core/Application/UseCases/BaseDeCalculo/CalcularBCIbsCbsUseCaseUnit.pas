unit CalcularBCIbsCbsUseCaseUnit;

interface

uses      
  BaseUseCaseUnit,
  ICalculoBaseCalculoServiceUnit,
  CalcularBaseCalculoModelUnit;

type
  ICalcularBCIbsCbsUseCase = interface
    ['{81B07BFD-7D64-4470-853E-23C464990367}']
    function Executar(const Input: BaseCalculoIbsCbsModel): Currency;
  end;
  
  CalcularBCIbsCbsUseCase = class(TInterfacedObject, ICalcularBCIbsCbsUseCase)
  private
    FCalculo: ICalculoBaseCalculoService;
  public
    constructor Create(Calculo: ICalculoBaseCalculoService);
    function Executar(const Input: BaseCalculoIbsCbsModel): Currency;
  end;

implementation

{ CalcularBCIbsCbsUseCase }

constructor CalcularBCIbsCbsUseCase.Create(Calculo: ICalculoBaseCalculoService);
begin
  FCalculo := Calculo;
end;

function CalcularBCIbsCbsUseCase.Executar(
  const Input: BaseCalculoIbsCbsModel): Currency;
begin
  Result := FCalculo.CalculaIbsCbs(Input);
end;

end.

