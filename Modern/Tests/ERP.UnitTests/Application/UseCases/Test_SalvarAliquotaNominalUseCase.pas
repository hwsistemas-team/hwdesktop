unit Test_SalvarAliquotaNominalUseCase;

interface

uses
  DUnitX.TestFramework,
  AliquotaNominalEtdUnit,
  SalvarAliquotaNominalUseCaseUnit,
  FakeTransactionUnit,
  FakeDatabaseConnectionUnit,
  FakeAliquotaNominalRepositoryUnit,
  FakeMunicipiosRepositoryUnit;

type
  [TestFixture]
  TTestSalvarAliquotaNominalUseCase = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: TFakeDatabaseConnection;
    FRepo: TFakeAliquotaNominalRepository;
    FMunicipiosRepo: TFakeMunicipiosRepository;
    FUseCase: ISalvarAliquotaNominalUseCase;
    function NovaReferenciaCbs(const AId: string = ''): AliquotaNominalEtd;
    function TemErroNoCampo(
      const AOutput: TSalvarAliquotaNominalOutput;
      const ACampo: string
    ): Boolean;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveIncluirAliquotaValidaEConfirmarTransacao;

    [Test]
    procedure DeveEditarAliquotaDoUsuarioLimparRevisaoEConfirmar;

    [Test]
    procedure DeveRejeitarEdicaoDeAliquotaDaApiComRollback;

    [Test]
    procedure DeveRejeitarEdicaoDeAliquotaInexistenteComRollback;

    [Test]
    procedure DeveRejeitarUfEMunicipioInexistentesNaBaseIbge;

    [Test]
    procedure DevePermitirIbsMunicipalPadraoComLocalidadeValida;

    [Test]
    procedure DeveRejeitarSobreposicaoComOutroRegistroDoUsuario;

    [Test]
    procedure DevePermitirSobreposicaoComRegistroDaApi;

    [Test]
    procedure DeveFazerRollbackQuandoRepositorioFalha;
  end;

implementation

uses
  SysUtils,
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  StatusRegistroEnumUnit,
  TipoTributoEnumUnit,
  EValidacaoNegocioUnit,
  AliquotaNominalTypesUnit;

{ TTestSalvarAliquotaNominalUseCase }

procedure TTestSalvarAliquotaNominalUseCase.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FConnection := TFakeDatabaseConnection.Create(FTransactionState);
  FRepo := TFakeAliquotaNominalRepository.Create;
  FMunicipiosRepo := TFakeMunicipiosRepository.Create;
  FMunicipiosRepo.AdicionarUf(35, 'SP', 'São Paulo');
  FMunicipiosRepo.AdicionarMunicipio(3550308, 35, 'São Paulo');

  FUseCase := SalvarAliquotaNominalUseCase.Create(FConnection, FRepo, FMunicipiosRepo);
end;

procedure TTestSalvarAliquotaNominalUseCase.TearDown;
begin
  FUseCase := nil;
  FMunicipiosRepo.Free;
  FRepo.Free;
  FConnection.Free;
  FTransactionState.Free;
end;

function TTestSalvarAliquotaNominalUseCase.NovaReferenciaCbs(
  const AId: string
): AliquotaNominalEtd;
begin
  Result := AliquotaNominalEtd.Create(
    AId,
    oanUsuario,
    tbtCBS,
    tanReferencia,
    IntegerNullable.NullInstance(),
    IntegerNullable.NullInstance(),
    10.40,
    EncodeDate(2027, 1, 1) + EncodeTime(14, 30, 0, 0),
    DateTimeNullable.Create(EncodeDate(2027, 12, 31) + EncodeTime(23, 59, 0, 0)),
    '  Resolução SF nº 61/2026  ',
    saAtivo,
    False,
    DateTimeNullable.NullInstance(),
    IntegerNullable.NullInstance(),
    DateTimeNullable.NullInstance()
  );
end;

function TTestSalvarAliquotaNominalUseCase.TemErroNoCampo(
  const AOutput: TSalvarAliquotaNominalOutput;
  const ACampo: string
): Boolean;
var
  indice: Integer;
begin
  Result := False;
  for indice := Low(AOutput.Validation.Validations) to High(AOutput.Validation.Validations) do
    if SameText(AOutput.Validation.Validations[indice].FieldName, ACampo) then
    begin
      Result := True;
      Exit;
    end;
end;

procedure TTestSalvarAliquotaNominalUseCase.DeveIncluirAliquotaValidaEConfirmarTransacao;
var
  entidade: AliquotaNominalEtd;
  agora: TDateTime;
  saida: TSalvarAliquotaNominalOutput;
  salvo: AliquotaNominalEtd;
begin
  agora := EncodeDate(2027, 2, 10) + EncodeTime(9, 15, 0, 0);
  entidade := NovaReferenciaCbs();
  try
    saida := FUseCase.Executar(entidade, agora);

    Assert.IsTrue(saida.IsValid());
    Assert.IsNotEmpty(saida.Id);
    Assert.AreEqual(1, FRepo.InserirChamadas);
    Assert.AreEqual(0, FRepo.AtualizarChamadas);
    Assert.IsTrue(FTransactionState.CommitCalled);
    Assert.IsFalse(FTransactionState.RollbackCalled);
    Assert.IsTrue(FTransactionState.FreeTransactionCalled);

    salvo := FRepo.ObterArmazenado(saida.Id);
    Assert.IsNotNull(salvo);
    Assert.AreEqual(Ord(oanUsuario), Ord(salvo.Origem));
    Assert.AreEqual('Resolução SF nº 61/2026', salvo.FonteOficial);
    Assert.AreEqual(Double(EncodeDate(2027, 1, 1)), Double(salvo.InicioVigencia), 0.00001);
    Assert.IsTrue(salvo.FimVigencia.HasValue);
    Assert.AreEqual(Double(EncodeDate(2027, 12, 31)), Double(salvo.FimVigencia.Value), 0.00001);
    Assert.IsFalse(salvo.RevisaoPendente);
    Assert.IsTrue(salvo.RevisadoEm.HasValue);
    Assert.AreEqual(Double(agora), Double(salvo.RevisadoEm.Value), 0.00001);
    Assert.IsTrue(salvo.RelLogico.IsNull);
  finally
    entidade.Free;
  end;
end;

procedure TTestSalvarAliquotaNominalUseCase.DeveEditarAliquotaDoUsuarioLimparRevisaoEConfirmar;
var
  existente: AliquotaNominalEtd;
  alterada: AliquotaNominalEtd;
  agora: TDateTime;
  saida: TSalvarAliquotaNominalOutput;
  salvo: AliquotaNominalEtd;
begin
  existente := NovaReferenciaCbs('ID-USR-1');
  try
    existente.RevisaoPendente := True;
    existente.RevisadoEm := DateTimeNullable.Create(EncodeDate(2026, 10, 1));
    FRepo.Semear(existente);
  finally
    existente.Free;
  end;

  agora := EncodeDate(2027, 3, 20) + EncodeTime(11, 0, 0, 0);
  alterada := NovaReferenciaCbs('ID-USR-1');
  try
    alterada.Aliquota := 11.25;
    saida := FUseCase.Executar(alterada, agora);

    Assert.IsTrue(saida.IsValid());
    Assert.AreEqual('ID-USR-1', saida.Id);
    Assert.AreEqual(0, FRepo.InserirChamadas);
    Assert.AreEqual(1, FRepo.AtualizarChamadas);
    Assert.IsTrue(FTransactionState.CommitCalled);
    Assert.IsFalse(FTransactionState.RollbackCalled);

    salvo := FRepo.ObterArmazenado('ID-USR-1');
    Assert.IsNotNull(salvo);
    Assert.AreEqual(Currency(11.25), salvo.Aliquota);
    Assert.IsFalse(salvo.RevisaoPendente);
    Assert.AreEqual(Double(agora), Double(salvo.RevisadoEm.Value), 0.00001);
  finally
    alterada.Free;
  end;
end;

procedure TTestSalvarAliquotaNominalUseCase.DeveRejeitarEdicaoDeAliquotaDaApiComRollback;
var
  apiItem: AliquotaNominalEtd;
  tentativa: AliquotaNominalEtd;
begin
  apiItem := NovaReferenciaCbs('ID-API-1');
  try
    apiItem.Origem := oanApi;
    apiItem.RelLogico := IntegerNullable.Create(1);
    FRepo.Semear(apiItem);
  finally
    apiItem.Free;
  end;

  tentativa := NovaReferenciaCbs('ID-API-1');
  try
    Assert.WillRaise(
      procedure
      begin
        FUseCase.Executar(tentativa, EncodeDate(2027, 3, 1));
      end,
      EValidacaoNegocio
    );

    Assert.AreEqual(0, FRepo.AtualizarChamadas);
    Assert.IsTrue(FTransactionState.RollbackCalled);
    Assert.IsFalse(FTransactionState.CommitCalled);
    Assert.IsTrue(FTransactionState.FreeTransactionCalled);
  finally
    tentativa.Free;
  end;
end;

procedure TTestSalvarAliquotaNominalUseCase.DeveRejeitarEdicaoDeAliquotaInexistenteComRollback;
var
  tentativa: AliquotaNominalEtd;
begin
  tentativa := NovaReferenciaCbs('ID-INEXISTENTE');
  try
    Assert.WillRaise(
      procedure
      begin
        FUseCase.Executar(tentativa, EncodeDate(2027, 3, 1));
      end,
      EValidacaoNegocio
    );

    Assert.AreEqual(0, FRepo.AtualizarChamadas);
    Assert.IsTrue(FTransactionState.RollbackCalled);
    Assert.IsFalse(FTransactionState.CommitCalled);
  finally
    tentativa.Free;
  end;
end;

procedure TTestSalvarAliquotaNominalUseCase.DeveRejeitarUfEMunicipioInexistentesNaBaseIbge;
var
  entidade: AliquotaNominalEtd;
  saida: TSalvarAliquotaNominalOutput;
begin
  entidade := NovaReferenciaCbs();
  try
    entidade.TipoTributo := tbtIBSUF;
    entidade.TipoAliquota := tanPadrao;
    entidade.CodigoUfIbge := IntegerNullable.Create(99);
    saida := FUseCase.Executar(entidade, EncodeDate(2027, 3, 1));

    Assert.IsFalse(saida.IsValid());
    Assert.IsTrue(TemErroNoCampo(saida, 'CodigoUfIbge'));
    Assert.IsFalse(FConnection.BeginTransactionCalled);

    entidade.TipoTributo := tbtIBSMun;
    entidade.CodigoUfIbge := IntegerNullable.Create(35);
    entidade.CodigoMunIbge := IntegerNullable.Create(3599999);
    saida := FUseCase.Executar(entidade, EncodeDate(2027, 3, 1));

    Assert.IsFalse(saida.IsValid());
    Assert.IsTrue(TemErroNoCampo(saida, 'CodigoMunIbge'));
    Assert.IsFalse(FConnection.BeginTransactionCalled);
  finally
    entidade.Free;
  end;
end;

procedure TTestSalvarAliquotaNominalUseCase.DevePermitirIbsMunicipalPadraoComLocalidadeValida;
var
  entidade: AliquotaNominalEtd;
  saida: TSalvarAliquotaNominalOutput;
begin
  entidade := NovaReferenciaCbs();
  try
    entidade.TipoTributo := tbtIBSMun;
    entidade.TipoAliquota := tanPadrao;
    entidade.CodigoUfIbge := IntegerNullable.Create(35);
    entidade.CodigoMunIbge := IntegerNullable.Create(3550308);
    entidade.Aliquota := 0;

    saida := FUseCase.Executar(entidade, EncodeDate(2027, 3, 1));

    Assert.IsTrue(saida.IsValid());
    Assert.AreEqual(1, FRepo.InserirChamadas);
    Assert.IsTrue(FTransactionState.CommitCalled);
  finally
    entidade.Free;
  end;
end;

procedure TTestSalvarAliquotaNominalUseCase.DeveRejeitarSobreposicaoComOutroRegistroDoUsuario;
var
  existente: AliquotaNominalEtd;
  candidata: AliquotaNominalEtd;
  saida: TSalvarAliquotaNominalOutput;
begin
  existente := NovaReferenciaCbs('ID-USR-EXISTENTE');
  try
    FRepo.Semear(existente);
  finally
    existente.Free;
  end;

  candidata := NovaReferenciaCbs();
  try
    candidata.InicioVigencia := EncodeDate(2027, 6, 1);
    candidata.FimVigencia := DateTimeNullable.NullInstance();
    saida := FUseCase.Executar(candidata, EncodeDate(2027, 3, 1));

    Assert.IsFalse(saida.IsValid());
    Assert.IsTrue(TemErroNoCampo(saida, 'InicioVigencia'));
    Assert.AreEqual(0, FRepo.InserirChamadas);
    Assert.IsTrue(FTransactionState.RollbackCalled);
    Assert.IsFalse(FTransactionState.CommitCalled);
    Assert.IsTrue(FTransactionState.FreeTransactionCalled);
  finally
    candidata.Free;
  end;
end;

procedure TTestSalvarAliquotaNominalUseCase.DevePermitirSobreposicaoComRegistroDaApi;
var
  apiItem: AliquotaNominalEtd;
  candidata: AliquotaNominalEtd;
  saida: TSalvarAliquotaNominalOutput;
begin
  apiItem := NovaReferenciaCbs('ID-API-2027');
  try
    apiItem.Origem := oanApi;
    apiItem.RelLogico := IntegerNullable.Create(1);
    FRepo.Semear(apiItem);
  finally
    apiItem.Free;
  end;

  candidata := NovaReferenciaCbs();
  try
    saida := FUseCase.Executar(candidata, EncodeDate(2027, 3, 1));

    Assert.IsTrue(saida.IsValid());
    Assert.AreEqual(1, FRepo.InserirChamadas);
    Assert.AreEqual(2, FRepo.Quantidade);
    Assert.IsTrue(FTransactionState.CommitCalled);
  finally
    candidata.Free;
  end;
end;

procedure TTestSalvarAliquotaNominalUseCase.DeveFazerRollbackQuandoRepositorioFalha;
var
  entidade: AliquotaNominalEtd;
begin
  FRepo.FalharNoInserir := True;
  entidade := NovaReferenciaCbs();
  try
    Assert.WillRaise(
      procedure
      begin
        FUseCase.Executar(entidade, EncodeDate(2027, 3, 1));
      end,
      Exception
    );

    Assert.IsTrue(FTransactionState.RollbackCalled);
    Assert.IsFalse(FTransactionState.CommitCalled);
    Assert.IsTrue(FTransactionState.FreeTransactionCalled);
  finally
    entidade.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSalvarAliquotaNominalUseCase);

end.
