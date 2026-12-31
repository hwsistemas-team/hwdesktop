unit RevisarAliquotaNominalUseCaseUnit;

interface

uses
  IDataBaseConnectionUnit,
  IAliquotaNominalRepositoryUnit;

type
  IRevisarAliquotaNominalUseCase = interface
    ['{C35E7A14-90B8-4A52-8E1D-74F2B6C91A83}']
    procedure Executar(const AId: string; ADataHoraAtual: TDateTime = 0);
  end;

  RevisarAliquotaNominalUseCase = class(TInterfacedObject, IRevisarAliquotaNominalUseCase)
  private
    FConnection: IDataBaseConnection;
    FRepo: IAliquotaNominalRepository;
  public
    constructor Create(AConnection: IDataBaseConnection; ARepo: IAliquotaNominalRepository);

    procedure Executar(const AId: string; ADataHoraAtual: TDateTime = 0);
  end;

implementation

uses
  SysUtils,
  ITransactionUnit,
  EValidacaoNegocioUnit,
  AliquotaNominalTypesUnit,
  AliquotaNominalEtdUnit;

{ RevisarAliquotaNominalUseCase }

constructor RevisarAliquotaNominalUseCase.Create(
  AConnection: IDataBaseConnection;
  ARepo: IAliquotaNominalRepository
);
begin
  inherited Create;
  FConnection := AConnection;
  FRepo := ARepo;
end;

procedure RevisarAliquotaNominalUseCase.Executar(
  const AId: string;
  ADataHoraAtual: TDateTime
);
var
  idLimpo: string;
  agora: TDateTime;
  existente: AliquotaNominalEtd;
  transacao: ITransaction;
begin
  idLimpo := Trim(AId);
  if idLimpo = '' then
    raise EValidacaoNegocio.Create('Informe o identificador da alíquota nominal.');

  if ADataHoraAtual > 0 then
    agora := ADataHoraAtual
  else
    agora := Now;

  existente := nil;
  transacao := FConnection.BeginTransaction();
  try
    try
      existente := FRepo.ObterPorId(idLimpo);

      if existente = nil then
        raise EValidacaoNegocio.Create('Alíquota nominal não encontrada.');

      if existente.Origem <> oanUsuario then
        raise EValidacaoNegocio.Create(
          'Apenas alíquotas cadastradas pelo usuário podem ser revisadas.');

      FRepo.AtualizarRevisao(idLimpo, False, agora);
      transacao.Commit();
    except
      transacao.Rollback();
      raise;
    end;
  finally
    existente.Free();
    transacao.FreeTransaction();
  end;
end;

end.
