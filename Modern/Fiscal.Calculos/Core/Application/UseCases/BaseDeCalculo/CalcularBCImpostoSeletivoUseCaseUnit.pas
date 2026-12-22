unit CalcularBCImpostoSeletivoUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  ICalculoBaseCalculoServiceUnit,
  CalcularBaseCalculoModelUnit;

type
  ICalcularBCImpostoSeletivoUseCase = interface
    ['{37F8DE14-B03A-4A17-B5DA-04AC23C21ED7}']
    function Executar(const Input: BaseCalculoISMercadoriasModel): Currency;
  end;

  CalcularBCImpostoSeletivoUseCase = class(TInterfacedObject, ICalcularBCImpostoSeletivoUseCase)
  private
    FCalculo: ICalculoBaseCalculoService;
  public
    constructor Create(Calculo: ICalculoBaseCalculoService);
    function Executar(const Input: BaseCalculoISMercadoriasModel): Currency;
  end;

implementation

{ CalcularBCImpostoSeletivoUseCase }

constructor CalcularBCImpostoSeletivoUseCase.Create(Calculo: ICalculoBaseCalculoService);
begin
  FCalculo := Calculo;
end;

function CalcularBCImpostoSeletivoUseCase.Executar(
  const Input: BaseCalculoISMercadoriasModel): Currency;
begin
  Result := FCalculo.CalculaIS(Input);
end;

end.
