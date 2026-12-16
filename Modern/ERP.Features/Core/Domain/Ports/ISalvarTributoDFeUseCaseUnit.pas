unit ISalvarTributoDFeUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  TributoDFeContextEtdUnit,
  CreateEntityUseCaseOutPutUnit;

type       
  // TODO contrato: converter para interface (ver handoff INTF_ON)
  (*
  ISalvarTributoDFeUseCase = interface
    ['{0283B8C8-062B-4A6F-B389-35B64986D262}']
    function Executar(Input: TributoDFeContextEtd): CreateEntityUseCaseOutPut;
  end;
  *)
  ISalvarTributoDFeUseCase = class(BaseUseCase)
  public
    function Executar(Input: TributoDFeContextEtd): CreateEntityUseCaseOutPut; virtual; abstract;
  end;

implementation

end.
