unit ListarOperacoesInternasUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  OperacaoInternaEtdUnit, IOperacoesInternasRepositoryUnit;

type    
  // TODO contrato: converter para interface (ver handoff INTF_ON)
  (*
  IListarAtualeTodasOperacoesInternasUseCase = interface
    ['{DF14C1B9-4E5A-46B8-9D60-4B7E2DDF840E}']
    function Executar(const OperacaoAtualId: string): OperacoesInternasEtd;
  end;
  *)

  ListarOperacoesInternasUseCase = class(BaseUseCase)
  private
    FOperacaoInternaRepo: IOperacoesInternasRepository;
  public
    constructor Create(const OperacaoInternaRepo: IOperacoesInternasRepository);

    function Executar(const OperacaoAtualId: string): OperacoesInternasEtd;
  end;

implementation

{ ListarOperacoesInternasPermitidasUseCase }

constructor ListarOperacoesInternasUseCase.Create(const OperacaoInternaRepo: IOperacoesInternasRepository);
begin
  FOperacaoInternaRepo := OperacaoInternaRepo;
end;

function ListarOperacoesInternasUseCase.Executar(const OperacaoAtualId: string): OperacoesInternasEtd;
begin
  Result := FOperacaoInternaRepo.ListCurrentAndActives(OperacaoAtualId);
end;

end.
