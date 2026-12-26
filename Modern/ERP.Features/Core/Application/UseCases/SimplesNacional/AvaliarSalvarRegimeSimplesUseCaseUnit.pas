unit AvaliarSalvarRegimeSimplesUseCaseUnit;

interface

uses
  ISessionContextUnit,
  IDataAtualProviderUnit,
  IConfiguracoesRepositoryUnit,
  IRegimesSimplesRepositoryUnit,
  RegimeSimplesEtdUnit,
  AvaliacaoSalvarRegimeModelUnit;

type
  IAvaliarSalvarRegimeSimplesUseCase = interface
    ['{0390C3B4-FDEF-4B42-9F68-113AD8ADFBB9}']
    function Executar(const ARascunho: RegimeSimplesEtd): AvaliacaoSalvarRegimeModel;
  end;

  AvaliarSalvarRegimeSimplesUseCase = class(TInterfacedObject, IAvaliarSalvarRegimeSimplesUseCase)
  private
    FSession: ISessionContext;
    FRegimesRepo: IRegimesSimplesRepository;
    FDataAtual: IDataAtualProvider;
    FConfigsRepo: IConfiguracoesRepository;
  public
    constructor Create(ASession: ISessionContext; ARegimesRepo: IRegimesSimplesRepository;
      ADataAtual: IDataAtualProvider; AConfigsRepo: IConfiguracoesRepository);
    function Executar(const ARascunho: RegimeSimplesEtd): AvaliacaoSalvarRegimeModel;
  end;

implementation

uses
  ConfigLegacyTypes,
  RegimeSimplesTypesUnit,
  RegimeSimplesServiceUnit;

{ AvaliarSalvarRegimeSimplesUseCase }

constructor AvaliarSalvarRegimeSimplesUseCase.Create(ASession: ISessionContext;
  ARegimesRepo: IRegimesSimplesRepository; ADataAtual: IDataAtualProvider;
  AConfigsRepo: IConfiguracoesRepository);
begin
  FSession := ASession;
  FRegimesRepo := ARegimesRepo;
  FDataAtual := ADataAtual;
  FConfigsRepo := AConfigsRepo;
end;

function AvaliarSalvarRegimeSimplesUseCase.Executar(const ARascunho: RegimeSimplesEtd): AvaliacaoSalvarRegimeModel;
var
  existentes: RegimeSimplesEtdList;
  plano: PlanoGravacaoRegime;
  configs: ConfigLegacyData;
begin
  configs := FConfigsRepo.GetLegacy([ceRegimeFederal]);
  existentes := FRegimesRepo.ListarPorEmpresa(FSession.EmpresaId);
  try
    plano := RegimeSimplesService.Planejar(ARascunho, existentes, FDataAtual.Hoje(),
      RegimeSimplesService.TextoEmpresa(FSession.EmpresaId, FSession.EmpresaNome),
      CrtDoRegimeDaEmpresa(configs.GetString(ceRegimeFederal)));
  finally
    existentes.Free();
  end;

  Result := AvaliacaoSalvarRegimeModel.Create(plano.Validation, plano.Impacto, plano.Aviso);
end;

end.
