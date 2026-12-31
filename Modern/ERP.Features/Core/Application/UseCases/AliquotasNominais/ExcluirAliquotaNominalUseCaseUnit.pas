unit ExcluirAliquotaNominalUseCaseUnit;

interface

uses
  IDataBaseConnectionUnit,
  IAliquotaNominalRepositoryUnit;

type
  IExcluirAliquotaNominalUseCase = interface
    ['{A91F3C62-8D40-4E19-B725-3C8E61F0A4D2}']
    procedure Executar(const AId: string);
  end;

  ExcluirAliquotaNominalUseCase = class(TInterfacedObject, IExcluirAliquotaNominalUseCase)
  private
    FConnection: IDataBaseConnection;
    FRepo: IAliquotaNominalRepository;
  public
    constructor Create(AConnection: IDataBaseConnection; ARepo: IAliquotaNominalRepository);

    procedure Executar(const AId: string);
  end;

implementation

uses
  SysUtils,
  ITransactionUnit,
  EValidacaoNegocioUnit,
  AliquotaNominalTypesUnit,
  AliquotaNominalEtdUnit;

{ ExcluirAliquotaNominalUseCase }

constructor ExcluirAliquotaNominalUseCase.Create(
  AConnection: IDataBaseConnection;
  ARepo: IAliquotaNominalRepository
);
begin
  inherited Create;
  FConnection := AConnection;
  FRepo := ARepo;
end;

procedure ExcluirAliquotaNominalUseCase.Executar(const AId: string);
var
  idLimpo: string;
  existente: AliquotaNominalEtd;
  transacao: ITransaction;
begin
  idLimpo := Trim(AId);
  if idLimpo = '' then
    raise EValidacaoNegocio.Create('Informe o identificador da alíquota nominal.');

  existente := nil;
  transacao := FConnection.BeginTransaction();
  try
    try
      existente := FRepo.ObterPorId(idLimpo);

      if existente = nil then
        raise EValidacaoNegocio.Create('Alíquota nominal não encontrada.');

      if existente.Origem <> oanUsuario then
        raise EValidacaoNegocio.Create(
          'Alíquotas sincronizadas pela API não podem ser excluídas.');

      FRepo.Excluir(idLimpo);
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
