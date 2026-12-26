unit ObterLinhaAliquotasSimplesUseCaseUnit;

interface

uses
  TipoComunsUnit,
  IAliquotasEfetivasSimplesRepositoryUnit,
  LinhaAliquotasSimplesModelUnit;

type
  IObterLinhaAliquotasSimplesUseCase = interface
    ['{8A4776A2-D18B-4D50-8A0D-E9AABBB060EC}']
    function Executar(AEmpresaId: Integer; ADataFiscal: TDate): LinhaAliquotasSimplesModel;
  end;

  ObterLinhaAliquotasSimplesUseCase = class(TInterfacedObject, IObterLinhaAliquotasSimplesUseCase)
  private
    FAliquotasRepo: IAliquotasEfetivasSimplesRepository;
  public
    constructor Create(AAliquotasRepo: IAliquotasEfetivasSimplesRepository);
    function Executar(AEmpresaId: Integer; ADataFiscal: TDate): LinhaAliquotasSimplesModel;
  end;

implementation

uses
  SysUtils,
  AliquotasEfetivasSimplesEtdUnit;

{ ObterLinhaAliquotasSimplesUseCase }

constructor ObterLinhaAliquotasSimplesUseCase.Create(
  AAliquotasRepo: IAliquotasEfetivasSimplesRepository);
begin
  FAliquotasRepo := AAliquotasRepo;
end;

function ObterLinhaAliquotasSimplesUseCase.Executar(AEmpresaId: Integer;
  ADataFiscal: TDate): LinhaAliquotasSimplesModel;
var
  periodo: string;
  aliquotas: AliquotasEfetivasSimplesEtd;
begin
  periodo := FormatDateTime('yyyymm', ADataFiscal);
  aliquotas := FAliquotasRepo.ObterPorPeriodo(AEmpresaId, periodo);

  if aliquotas = nil then
  begin
    Result := LinhaAliquotasSimplesModel.CriarAusente(periodo);
    Exit;
  end;

  try
    Result := LinhaAliquotasSimplesModel.CriarEncontrada(aliquotas);
  finally
    aliquotas.Free();
  end;
end;

end.
