unit SalvarOperacaoFiscalIbsCbsUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  IDataBaseConnectionUnit,
  IOperacoesFiscaisIbsCbsRepositoryUnit,
  OperacaoFiscalIbsCbsEtdUnit,
  AtividadeSimplesServiceUnit,
  CreateEntityUseCaseOutputUnit;

type                                         
  {$IFDEF INTF_ON}
  ISalvarOperacaoFiscalIbsCbsUseCase = interface
    ['{2A910E0B-C2C8-4E81-9169-A088283A8063}']
    function Executar(Input: OperacaoFiscalIbsCbsEtd): CreateEntityUseCaseOutPut;
  end;
  {$ENDIF}

  {$IFDEF INTF_ON}
  SalvarOperacaoFiscalIbsCbsUseCase = class(BaseUseCase, ISalvarOperacaoFiscalIbsCbsUseCase)
  {$ELSE}
  SalvarOperacaoFiscalIbsCbsUseCase = class(BaseUseCase)
  {$ENDIF}
  private
    FConnection: IDataBaseConnection;
    FOperacoesFiscaisIbsCbsRepo: IOperacoesFiscaisIbsCbsRepository;
    FAtividadeSimplesService: IAtividadeSimplesService;
  public
    constructor Create(AConnection: IDataBaseConnection;
      AOperacoesFiscaisIbsCbsRepo: IOperacoesFiscaisIbsCbsRepository;
      AAtividadeSimplesService: IAtividadeSimplesService);

    function Executar(Input: OperacaoFiscalIbsCbsEtd): CreateEntityUseCaseOutPut;
  end;

implementation

uses
  Sysutils, EntityValidatorFactoryUnit, IEntityValidatorUnit, ITransactionUnit,
  LimitesBasicosUnit, TipoComunsUnit, IntegerNullableUnit, StringNullableUnit,
  DateTimeServiceUnit, AtividadeSimplesDomainUnit,
  SituacaoSimplesDocumentoTypesUnit,
  OperacaoFiscalCondicaoEtdUnit, OperacaoFiscalIbsCbsMetadataUnit;

{ SalvarOperacaoFiscalIbsCbsUseCase }

constructor SalvarOperacaoFiscalIbsCbsUseCase.Create(AConnection: IDataBaseConnection;
  AOperacoesFiscaisIbsCbsRepo: IOperacoesFiscaisIbsCbsRepository;
  AAtividadeSimplesService: IAtividadeSimplesService);
begin
  FConnection := AConnection;
  FOperacoesFiscaisIbsCbsRepo := AOperacoesFiscaisIbsCbsRepo;
  FAtividadeSimplesService := AAtividadeSimplesService;
end;

function DataReferenciaAtividade(AInicioVigencia: TDate): TDate;
begin
  Result := Trunc(AInicioVigencia);
  if Result < InicioTributacaoSnRtc then
    Result := InicioTributacaoSnRtc;
end;

function SalvarOperacaoFiscalIbsCbsUseCase.Executar(Input: OperacaoFiscalIbsCbsEtd): CreateEntityUseCaseOutPut;
var
  validator: IEntityValidator;
  erros: TArrayString;
  i: Integer;
  saida: CreateEntityUseCaseOutPut;
  transacao: ITransaction;
  Atividade: AtividadeSimplesDomain;
  DataReferencia: TDate;
begin
  // Normaliza antes de validar: duplicatas de valor sao removidas e a ordem
  // passa a ser canonica; o conjunto universal e mantido.
  Input.Condicoes := OperacaoFiscalCondicoes.Normalizar(Input.Condicoes);

  validator := EntityValidatorFactory.Builder(TOperacaoFiscalIbsCbsMetadata.GetMetadata());

  validator.Field('OperacaoInternaId', Input.OperacaoInternaId)
    .IsRequired();

  validator.Field('RegraFiscalId', Input.RegraFiscalId)
    .IsRequired();

  validator.FieldD('InicioVigencia', Input.InicioVigencia)
    .IsRequired();

  validator.Field('FimVigencia', Input.FimVigencia)
    .HasMinValue( Input.InicioVigencia, 'Final da vigência [@Value] menor que início [@MinValue] ' );

  if not Input.CAtivSN.IsNullOrWhiteSpace then
  begin
    DataReferencia := DataReferenciaAtividade(Input.InicioVigencia);
    if not FAtividadeSimplesService.BuscarPorCodigo(
      Trim(Input.CAtivSN.Value), DataReferencia,
      IntegerNullable.NullInstance, StringNullable.NullInstance, Atividade) then
      validator.Add('CAtivSN', Format(
        'Atividade do Simples Nacional %s não está vigente em %s.',
        [Trim(Input.CAtivSN.Value), DateService.ParseLocal(DataReferencia)]));
  end;

  if not OperacaoFiscalCondicoes.Validar(Input.Condicoes, erros) then
    for i := 0 to High(erros) do
      validator.Add('Condicoes', erros[i]);

  if not validator.IsValid() then
    Result := CreateEntityUseCaseOutPut.Create( validator.Result() )

  else
  begin
    // A transacao cobre a gravacao e a releitura feita pelo repositorio; a
    // saida so e confirmada depois de montada com a entidade devolvida.
    saida := nil;
    transacao := FConnection.BeginTransaction();
    try
      try
        if Input.Id = '' then
          saida := CreateEntityUseCaseOutPut.Create(
            FOperacoesFiscaisIbsCbsRepo.Post( input )
          )
        else
          saida := CreateEntityUseCaseOutPut.Create(
            FOperacoesFiscaisIbsCbsRepo.Put( input )
          );

        transacao.Commit();
        Result := saida;
      except
        on E: Exception do
        begin
          transacao.Rollback();
          FreeAndNil(saida);
          raise;
        end;
      end;
    finally
      transacao.FreeTransaction();
    end;
  end;
end;

end.
