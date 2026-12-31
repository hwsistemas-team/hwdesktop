unit SalvarAliquotaNominalUseCaseUnit;

interface

uses
  IDataBaseConnectionUnit,
  ValidationEntityOutputUnit,
  IAliquotaNominalRepositoryUnit,
  IMunicipiosRepositoryUnit,
  AliquotaNominalEtdUnit;

type
  TSalvarAliquotaNominalOutput = record
  private
    FId: string;
    FValidation: ValidationEntityOutput;
  public
    class function Sucesso(
      const AId: string;
      const AValidation: ValidationEntityOutput
    ): TSalvarAliquotaNominalOutput; static;

    class function Invalido(
      const AValidation: ValidationEntityOutput
    ): TSalvarAliquotaNominalOutput; static;

    function IsValid(): Boolean;

    property Id: string read FId;
    property Validation: ValidationEntityOutput read FValidation;
  end;

  ISalvarAliquotaNominalUseCase = interface
    ['{E48A1D39-57B2-4F63-8C9E-102B7A54D91E}']
    function Executar(
      const AEntidade: AliquotaNominalEtd;
      ADataHoraAtual: TDateTime = 0
    ): TSalvarAliquotaNominalOutput;
  end;

  SalvarAliquotaNominalUseCase = class(TInterfacedObject, ISalvarAliquotaNominalUseCase)
  private
    FConnection: IDataBaseConnection;
    FRepo: IAliquotaNominalRepository;
    FMunicipiosRepo: IMunicipiosRepository;
  public
    constructor Create(
      AConnection: IDataBaseConnection;
      ARepo: IAliquotaNominalRepository;
      AMunicipiosRepo: IMunicipiosRepository
    );

    function Executar(
      const AEntidade: AliquotaNominalEtd;
      ADataHoraAtual: TDateTime = 0
    ): TSalvarAliquotaNominalOutput;
  end;

implementation

uses
  SysUtils,
  ITransactionUnit,
  IEntityValidatorUnit,
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  StatusRegistroEnumUnit,
  TipoTributoEnumUnit,
  EValidacaoNegocioUnit,
  AliquotaNominalTypesUnit,
  AliquotaNominalValidacaoFactoryUnit,
  AliquotaNominalVigenciaServiceUnit;

function TemErroNoCampo(
  const AValidacao: ValidationEntityOutput;
  const ACampo: string
): Boolean;
var
  indice: Integer;
begin
  Result := False;
  for indice := Low(AValidacao.Validations) to High(AValidacao.Validations) do
    if SameText(AValidacao.Validations[indice].FieldName, ACampo) then
    begin
      Result := True;
      Exit;
    end;
end;

function NormalizarData(AData: TDateTime): TDateTime;
begin
  if AData > 0 then
    Result := Trunc(AData)
  else
    Result := AData;
end;

function NormalizarDataNullable(const AData: DateTimeNullable): DateTimeNullable;
begin
  if not AData.HasValue then
    Result := DateTimeNullable.NullInstance()
  else if AData.Value > 0 then
    Result := DateTimeNullable.Create(Trunc(AData.Value))
  else
    Result := AData;
end;

{ TSalvarAliquotaNominalOutput }

class function TSalvarAliquotaNominalOutput.Sucesso(
  const AId: string;
  const AValidation: ValidationEntityOutput
): TSalvarAliquotaNominalOutput;
begin
  Result.FId := AId;
  Result.FValidation := AValidation;
end;

class function TSalvarAliquotaNominalOutput.Invalido(
  const AValidation: ValidationEntityOutput
): TSalvarAliquotaNominalOutput;
begin
  Result.FId := '';
  Result.FValidation := AValidation;
end;

function TSalvarAliquotaNominalOutput.IsValid(): Boolean;
begin
  Result := FValidation.IsValid();
end;

{ SalvarAliquotaNominalUseCase }

constructor SalvarAliquotaNominalUseCase.Create(
  AConnection: IDataBaseConnection;
  ARepo: IAliquotaNominalRepository;
  AMunicipiosRepo: IMunicipiosRepository
);
begin
  inherited Create;
  FConnection := AConnection;
  FRepo := ARepo;
  FMunicipiosRepo := AMunicipiosRepo;
end;

function SalvarAliquotaNominalUseCase.Executar(
  const AEntidade: AliquotaNominalEtd;
  ADataHoraAtual: TDateTime
): TSalvarAliquotaNominalOutput;
var
  entidade: AliquotaNominalEtd;
  existente: AliquotaNominalEtd;
  existentes: AliquotaNominalEtdList;
  validator: IEntityValidator;
  validacaoAtual: ValidationEntityOutput;
  transacao: ITransaction;
  agora: TDateTime;
  idSalvo: string;
begin
  if AEntidade = nil then
  begin
    validator := AliquotaNominalValidacaoFactory.Build(nil);
    Result := TSalvarAliquotaNominalOutput.Invalido(validator.Result());
    Exit;
  end;

  entidade := AliquotaNominalEtd.Create(
    Trim(AEntidade.Id),
    oanUsuario,
    AEntidade.TipoTributo,
    AEntidade.TipoAliquota,
    AEntidade.CodigoUfIbge,
    AEntidade.CodigoMunIbge,
    AEntidade.Aliquota,
    NormalizarData(AEntidade.InicioVigencia),
    NormalizarDataNullable(AEntidade.FimVigencia),
    Trim(AEntidade.FonteOficial),
    saAtivo,
    False,
    DateTimeNullable.NullInstance(),
    IntegerNullable.NullInstance(),
    DateTimeNullable.NullInstance()
  );
  try
    validator := AliquotaNominalValidacaoFactory.Build(entidade);

    if entidade.TipoAliquota = tanPadrao then
    begin
      validacaoAtual := validator.Result();

      if (not TemErroNoCampo(validacaoAtual, 'CodigoUfIbge')) and
         entidade.CodigoUfIbge.HasValue and
         (entidade.CodigoUfIbge.Value > 0) and
         (not FMunicipiosRepo.ExisteUfIbgeAtiva(entidade.CodigoUfIbge.Value)) then
        validator.Add('CodigoUfIbge', 'UF IBGE informada não encontrada ou inativa.');

      if (entidade.TipoTributo = tbtIBSMun) and
         (not TemErroNoCampo(validacaoAtual, 'CodigoUfIbge')) and
         (not TemErroNoCampo(validacaoAtual, 'CodigoMunIbge')) and
         entidade.CodigoUfIbge.HasValue and
         (entidade.CodigoUfIbge.Value > 0) and
         entidade.CodigoMunIbge.HasValue and
         (entidade.CodigoMunIbge.Value > 0) and
         (not FMunicipiosRepo.ExisteMunicipioIbgeAtivo(
           entidade.CodigoMunIbge.Value,
           entidade.CodigoUfIbge.Value
         )) then
        validator.Add(
          'CodigoMunIbge',
          'Município IBGE informado não encontrado ou inativo para a UF selecionada.'
        );
    end;

    if not validator.IsValid() then
    begin
      Result := TSalvarAliquotaNominalOutput.Invalido(validator.Result());
      Exit;
    end;

    if ADataHoraAtual > 0 then
      agora := ADataHoraAtual
    else
      agora := Now;

    existente := nil;
    existentes := nil;
    transacao := FConnection.BeginTransaction();
    try
      try
        if entidade.Id <> '' then
        begin
          existente := FRepo.ObterPorId(entidade.Id);

          if existente = nil then
            raise EValidacaoNegocio.Create('Alíquota nominal não encontrada.');

          if existente.Origem <> oanUsuario then
            raise EValidacaoNegocio.Create(
              'Alíquotas sincronizadas pela API não podem ser alteradas.');
        end;

        existentes := FRepo.ListarAtivasPorEscopo(
          oanUsuario,
          entidade.TipoTributo,
          entidade.TipoAliquota,
          entidade.CodigoUfIbge,
          entidade.CodigoMunIbge
        );

        AliquotaNominalVigenciaService.ValidarSemSobreposicao(
          entidade,
          existentes,
          validator,
          entidade.Id
        );

        if not validator.IsValid() then
        begin
          transacao.Rollback();
          Result := TSalvarAliquotaNominalOutput.Invalido(validator.Result());
        end
        else
        begin
          entidade.RevisaoPendente := False;
          entidade.RevisadoEm := DateTimeNullable.Create(agora);
          entidade.AtualizadoEm := DateTimeNullable.Create(agora);
          entidade.RelLogico := IntegerNullable.NullInstance();

          if entidade.Id = '' then
            idSalvo := FRepo.Inserir(entidade)
          else
          begin
            FRepo.Atualizar(entidade);
            idSalvo := entidade.Id;
          end;

          transacao.Commit();
          Result := TSalvarAliquotaNominalOutput.Sucesso(idSalvo, validator.Result());
        end;
      except
        transacao.Rollback();
        raise;
      end;
    finally
      existente.Free();
      existentes.Free();
      transacao.FreeTransaction();
    end;
  finally
    entidade.Free();
  end;
end;

end.
