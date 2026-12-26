unit SalvarRegimeSimplesUseCaseUnit;

interface

uses
  IDataBaseConnectionUnit,
  ISessionContextUnit,
  IDataAtualProviderUnit,
  IConfiguracoesRepositoryUnit,
  IRegimesSimplesRepositoryUnit,
  RegimeSimplesEtdUnit,
  RegimeSimplesTypesUnit,
  CreateEntityUseCaseOutputUnit;

type
  ISalvarRegimeSimplesUseCase = interface
    ['{4E3AC91C-994E-4217-B473-D7452042E173}']
    function Executar(ARascunho: RegimeSimplesEtd;
      AImpactoAutorizado: ImpactoSalvarRegime): CreateEntityUseCaseOutPut;
  end;

  SalvarRegimeSimplesUseCase = class(TInterfacedObject, ISalvarRegimeSimplesUseCase)
  private
    FConnection: IDataBaseConnection;
    FSession: ISessionContext;
    FRegimesRepo: IRegimesSimplesRepository;
    FDataAtual: IDataAtualProvider;
    FConfigsRepo: IConfiguracoesRepository;
  public
    constructor Create(AConnection: IDataBaseConnection; ASession: ISessionContext;
      ARegimesRepo: IRegimesSimplesRepository; ADataAtual: IDataAtualProvider;
      AConfigsRepo: IConfiguracoesRepository);

    function Executar(ARascunho: RegimeSimplesEtd;
      AImpactoAutorizado: ImpactoSalvarRegime): CreateEntityUseCaseOutPut;
  end;

implementation

uses
  SysUtils,
  TipoComunsUnit,
  ITransactionUnit,
  IEntityValidatorUnit,
  EValidacaoNegocioUnit,
  ConfigLegacyTypes,
  RegimeSimplesServiceUnit,
  RegimeSimplesValidacaoFactoryUnit;

{ SalvarRegimeSimplesUseCase }

constructor SalvarRegimeSimplesUseCase.Create(AConnection: IDataBaseConnection;
  ASession: ISessionContext; ARegimesRepo: IRegimesSimplesRepository; ADataAtual: IDataAtualProvider;
  AConfigsRepo: IConfiguracoesRepository);
begin
  FConnection := AConnection;
  FSession := ASession;
  FRegimesRepo := ARegimesRepo;
  FDataAtual := ADataAtual;
  FConfigsRepo := AConfigsRepo;
end;

function SalvarRegimeSimplesUseCase.Executar(ARascunho: RegimeSimplesEtd;
  AImpactoAutorizado: ImpactoSalvarRegime): CreateEntityUseCaseOutPut;
var
  empresaId: Integer;
  hoje: TDate;
  empresaTexto: string;
  configs: ConfigLegacyData;
  crt: Integer;
  validator: IEntityValidator;
  existentes: RegimeSimplesEtdList;
  plano: PlanoGravacaoRegime;
  salvo: RegimeSimplesEtd;
  transacao: ITransaction;
begin
  empresaId := FSession.EmpresaId;
  empresaTexto := RegimeSimplesService.TextoEmpresa(empresaId, FSession.EmpresaNome);
  ARascunho.CodEmpresa := empresaId;

  configs := FConfigsRepo.GetLegacy([ceRegimeFederal]);
  crt := CrtDoRegimeDaEmpresa(configs.GetString(ceRegimeFederal));
  validator := RegimeSimplesValidacaoFactory.Build(ARascunho, crt);

  if not validator.IsValid() then
  begin
    Result := CreateEntityUseCaseOutPut.Create(validator.Result());
    Exit;
  end;

  Result := nil;
  salvo := nil;
  existentes := nil;
  transacao := FConnection.BeginTransaction();
  try
    try
      existentes := FRegimesRepo.ListarPorEmpresaParaGravacao(empresaId);
      // A data é lida após o bloqueio e dentro da transação: todas as decisões usam o mesmo dia.
      hoje := FDataAtual.Hoje();
      plano := RegimeSimplesService.Planejar(ARascunho, existentes, hoje, empresaTexto, crt);

      if not plano.Validation.IsValid() then
      begin
        transacao.Rollback();
        Result := CreateEntityUseCaseOutPut.Create(plano.Validation);
      end
      else
      begin
        if plano.Impacto <> AImpactoAutorizado then
          raise EValidacaoNegocio.Create(
            'A situação da vigência mudou desde a conferência. Revise e salve novamente.');

        if (plano.EncerrarVigenciaId <> '') and
           not FRegimesRepo.DefinirFim(plano.EncerrarVigenciaId, empresaId, plano.NovoFim) then
          raise EValidacaoNegocio.Create('Empresa ' + empresaTexto + ': a vigência aberta foi alterada por ' +
            'outra estação enquanto a gravação era preparada. Revise e salve novamente.');

        if ARascunho.Id = '' then
          salvo := FRegimesRepo.Inserir(ARascunho)
        else
          salvo := FRegimesRepo.Atualizar(ARascunho);

        Result := CreateEntityUseCaseOutPut.Create(salvo);
        salvo := nil;

        transacao.Commit();
      end;
    except
      FreeAndNil(Result);
      transacao.Rollback();
      raise;
    end;
  finally
    FreeAndNil(salvo);
    existentes.Free();
    transacao.FreeTransaction();
  end;
end;

end.
