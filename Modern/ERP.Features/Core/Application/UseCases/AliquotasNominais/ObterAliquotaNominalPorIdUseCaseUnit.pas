unit ObterAliquotaNominalPorIdUseCaseUnit;

interface

uses
  IAliquotaNominalRepositoryUnit,
  AliquotaNominalEtdUnit;

type
  IObterAliquotaNominalPorIdUseCase = interface
    ['{7B4C93E1-2F15-4D88-9B41-61E5F8A2C304}']
    function Executar(const AId: string): AliquotaNominalEtd;
  end;

  ObterAliquotaNominalPorIdUseCase = class(TInterfacedObject, IObterAliquotaNominalPorIdUseCase)
  private
    FRepo: IAliquotaNominalRepository;
  public
    constructor Create(ARepo: IAliquotaNominalRepository);

    function Executar(const AId: string): AliquotaNominalEtd;
  end;

implementation

uses
  SysUtils,
  EValidacaoNegocioUnit;

{ ObterAliquotaNominalPorIdUseCase }

constructor ObterAliquotaNominalPorIdUseCase.Create(ARepo: IAliquotaNominalRepository);
begin
  inherited Create;
  FRepo := ARepo;
end;

function ObterAliquotaNominalPorIdUseCase.Executar(const AId: string): AliquotaNominalEtd;
var
  idLimpo: string;
begin
  idLimpo := Trim(AId);
  if idLimpo = '' then
    raise EValidacaoNegocio.Create('Informe o identificador da alíquota nominal.');

  Result := FRepo.ObterPorId(idLimpo);
end;

end.
