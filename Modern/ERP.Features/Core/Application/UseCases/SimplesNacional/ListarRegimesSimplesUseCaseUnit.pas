unit ListarRegimesSimplesUseCaseUnit;

interface

uses
  IRegimesSimplesRepositoryUnit,
  RegimeSimplesEtdUnit;

type
  IListarRegimesSimplesUseCase = interface
    ['{A7E1C4D2-5B3F-4D8A-9E21-6C0F7B9D4A13}']
    function Executar(AEmpresaId: Integer): RegimeSimplesEtdList;
  end;

  ListarRegimesSimplesUseCase = class(TInterfacedObject, IListarRegimesSimplesUseCase)
  private
    FRegimesRepo: IRegimesSimplesRepository;
  public
    constructor Create(const ARegimesRepo: IRegimesSimplesRepository);

    function Executar(AEmpresaId: Integer): RegimeSimplesEtdList;
  end;

implementation

function CompararInicioDecrescente(Item1, Item2: Pointer): Integer;
var
  Vigencia1: RegimeSimplesEtd;
  Vigencia2: RegimeSimplesEtd;
begin
  Vigencia1 := RegimeSimplesEtd(Item1);
  Vigencia2 := RegimeSimplesEtd(Item2);

  if Vigencia1.InicioVigencia > Vigencia2.InicioVigencia then
    Result := -1
  else if Vigencia1.InicioVigencia < Vigencia2.InicioVigencia then
    Result := 1
  else
    Result := 0;
end;

{ ListarRegimesSimplesUseCase }

constructor ListarRegimesSimplesUseCase.Create(const ARegimesRepo: IRegimesSimplesRepository);
begin
  FRegimesRepo := ARegimesRepo;
end;

function ListarRegimesSimplesUseCase.Executar(AEmpresaId: Integer): RegimeSimplesEtdList;
begin
  Result := FRegimesRepo.ListarPorEmpresa(AEmpresaId);
  Result.Sort(CompararInicioDecrescente);
end;

end.
