unit SalvarOperacaoInternaUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  IOperacoesInternasRepositoryUnit,
  OperacaoInternaEtdUnit,
  CreateEntityUseCaseOutputUnit;

type    
  // TODO contrato: converter para interface (ver handoff INTF_ON)
  (*
  ISalvarOperacaoInternaUseCase = interface
    ['{DF713185-ACF4-4255-BFA6-41F044C5B3C1}']
    function Executar(Input: OperacaoInternaEtd): CreateEntityUseCaseOutPut;
  end;
  *)
        
  SalvarOperacaoInternaUseCase = class(BaseUseCase)
  private
    FOperacoesInternasRepo: IOperacoesInternasRepository;
  public
    constructor Create(const OperacoesInternasRepo: IOperacoesInternasRepository);

    function Executar(Input: OperacaoInternaEtd): CreateEntityUseCaseOutPut;
  end;

implementation

uses
  SysUtils,
  EValidacaoNegocioUnit,
  IEntityValidatorUnit,
  OperacaoInternaTypesUnit,
  OperacaoInternaValidacaoFactoryUnit;

{ SalvarOperacaoInternaUseCase }

constructor SalvarOperacaoInternaUseCase.Create(
  const OperacoesInternasRepo: IOperacoesInternasRepository
);
begin
  FOperacoesInternasRepo := OperacoesInternasRepo;
end;

function SalvarOperacaoInternaUseCase.Executar(
  Input: OperacaoInternaEtd
): CreateEntityUseCaseOutPut;
var
  Validator: IEntityValidator;
  Atual: OperacaoInternaEtd;
begin
  if (Input <> nil) and (not Input.ConfiguracoesCarregadas) then
    raise EValidacaoNegocio.Create(
      'A operação interna foi carregada sem suas configurações e não pode ser gravada.'
    );

  Validator := TOperacaoInternaValidacaoFactory.Build(Input);
  if not Validator.IsValid() then
  begin
    Result := CreateEntityUseCaseOutPut.Create(Validator.Result());
    Exit;
  end;

  if Trim(Input.Id) <> '' then
  begin
    Atual := FOperacoesInternasRepo.GetById(Input.Id);
    try
      if Atual = nil then
        raise EValidacaoNegocio.Create('Operação interna não encontrada.');

      if SentidoOperacaoInternaClassificado(Atual.Sentido) and (Input.Sentido <> Atual.Sentido) then
      begin
        if FOperacoesInternasRepo.PossuiUsoEmDocumentos(Input.Id) then
        begin
          Validator.Add(
            'Sentido',
            'Não é possível alterar o sentido de uma operação interna já classificada e utilizada em documentos fiscais.'
          );
          Result := CreateEntityUseCaseOutPut.Create(Validator.Result());
          Exit;
        end;
      end;
    finally
      Atual.Free;
    end;
  end;

  if Input.Sentido = soiSaida then
    Input.ConfiguracaoCusto := ConfiguracaoCustoOperacaoInterna.Vazia;

  if Trim(Input.Id) = '' then
    Result := CreateEntityUseCaseOutPut.Create(FOperacoesInternasRepo.Post(Input))
  else
    Result := CreateEntityUseCaseOutPut.Create(FOperacoesInternasRepo.Put(Input));
end;

end.