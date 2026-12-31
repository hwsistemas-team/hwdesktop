unit Test_SincronizarAliquotasNominaisUseCase;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  StatusRegistroEnumUnit,
  TipoTributoEnumUnit,
  AliquotaNominalTypesUnit,
  AliquotaNominalEtdUnit,
  AliquotaNominalConstantsUnit,
  IDataBaseConnectionUnit,
  ITransactionUnit,
  IConfiguracoesRepositoryUnit,
  IAliquotaNominalApiReaderUnit,
  ISincronizacaoEstadoRepositoryUnit,
  ISincronizacaoUnit,
  ITokenDecryptorUnit,
  SincronizacaoTypesUnit,
  SincronizarAliquotasNominaisUseCaseUnit,
  FakeDatabaseConnectionUnit,
  FakeTransactionUnit,
  FakeConfiguracoesRepositoryUnit,
  FakeTokenDecryptorUnit,
  FakeAliquotaNominalApiReaderUnit,
  FakeAliquotaNominalRepositoryUnit,
  FakeSincronizacaoEstadoRepositoryUnit,
  FakeContextoSincronizacaoUnit,
  FakeErrorLoggerUnit;

type
  TChamadaMarcarRevisao = record
    TipoTributo: TipoTributoEnum;
    TipoAliquota: TipoAliquotaNominalEnum;
    CodigoUfIbge: IntegerNullable;
    CodigoMunIbge: IntegerNullable;
    InicioVigencia: TDateTime;
    FimVigencia: DateTimeNullable;
  end;

  TFakeAliquotaNominalSincRepository = class(TFakeAliquotaNominalRepository)
  private
    FChamadasSalvarApi: Integer;
    FChamadasMarcarRevisao: Integer;
    FFalharGravacaoApi: Boolean;
    FMarcacoes: array of TChamadaMarcarRevisao;
  public
    function SalvarDaApiSeMaisRecente(
      const AEntidade: AliquotaNominalEtd
    ): TResultadoSalvarAliquotaNominalApi; override;

    procedure MarcarRevisaoUsuariosAfetados(
      ATipoTributo: TipoTributoEnum;
      ATipoAliquota: TipoAliquotaNominalEnum;
      const ACodigoUfIbge, ACodigoMunIbge: IntegerNullable;
      AInicioVigencia: TDateTime;
      const AFimVigencia: DateTimeNullable
    ); override;

    function Marcacao(const AIndice: Integer): TChamadaMarcarRevisao;

    property ChamadasSalvarApi: Integer read FChamadasSalvarApi;
    property ChamadasMarcarRevisao: Integer read FChamadasMarcarRevisao;
    property FalharGravacaoApi: Boolean read FFalharGravacaoApi write FFalharGravacaoApi;
  end;

  TFakeAliquotaNominalTransacao = class(TFakeTransaction)
  private
    FRepository: TFakeAliquotaNominalRepository;
    FRegistrosAnteriores: AliquotaNominalEtdList;
  public
    constructor Create(AState: TTransactionSpyState;
      ARepository: TFakeAliquotaNominalRepository);
    destructor Destroy; override;

    procedure Rollback(); override;
  end;

  TFakeAliquotaNominalConexao = class(TFakeDatabaseConnection)
  private
    FState: TTransactionSpyState;
    FRepository: TFakeAliquotaNominalRepository;
  public
    constructor Create(AState: TTransactionSpyState;
      ARepository: TFakeAliquotaNominalRepository);

    function BeginTransaction(): ITransaction; override;
  end;

  [TestFixture]
  TTestSincronizarAliquotasNominaisUseCase = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: TFakeDatabaseConnection;
    FConfigRepo: TFakeConfiguracoesRepository;
    FReader: TFakeAliquotaNominalApiReader;
    FReaderIntf: IAliquotaNominalApiReader;
    FRepository: TFakeAliquotaNominalSincRepository;
    FEstado: TFakeSincronizacaoEstadoRepository;
    FEstadoIntf: ISincronizacaoEstadoRepository;
    FDecryptor: ITokenDecryptor;
    FLogger: TFakeErrorLogger;
    FContexto: IContextoSincronizacao;
    FContextoFake: TFakeContextoSincronizacao;
    FUseCase: ISincronizacao;

    procedure ConfigurarContexto(
      const AChave: string = ALIQUOTA_NOMINAL_SINCRONIZACAO_KEY;
      const AEmpresaId: Integer = 0);
    function Executar: TResultadoSincronizacao;
    function CriarUsuarioReferencia(
      const AId: string;
      ATipoTributo: TipoTributoEnum;
      AInicio: TDate;
      const AFim: DateTimeNullable): AliquotaNominalEtd;
    function CriarUsuarioPadrao(
      const AId: string;
      ATipoTributo: TipoTributoEnum;
      const AUf, AMun: IntegerNullable;
      AInicio: TDate;
      const AFim: DateTimeNullable): AliquotaNominalEtd;
    function CriarApiReferencia(
      const AId: string;
      ATipoTributo: TipoTributoEnum;
      AAliquota: Currency;
      AInicio: TDate;
      const AFim: DateTimeNullable;
      ARelogio: Integer;
      AAtivo: StatusRegistroEnum = saAtivo): AliquotaNominalEtd;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveGravarSucessoSemNovidadesNaMesmaTransacao;

    [Test]
    procedure DeveAplicarLinhaNovaEAvancarCursor;

    [Test]
    procedure DeveAvancarCursorMesmoQuandoLinhaLocalMaisRecenteIgnorada;

    [Test]
    procedure DeveMarcarRevisaoSimetricaApenasParaReferenciaDoMesmoTributo;

    [Test]
    procedure DeveMarcarRevisaoSimetricaApenasParaPadraoDaMesmaUfEMunicipio;

    [Test]
    procedure DeveMarcarRevisaoNaJanelaAnteriorENovaQuandoVigenciaApiAlterada;

    [Test]
    procedure DeveFazerRollbackQuandoApiIntroduzSobreposicaoNoMesmoEscopo;

    [Test]
    procedure DeveRejeitarSobreposicaoQuandoIdDifereApenasNaCaixa;

    [Test]
    procedure DevePermitirFechamentoEAberturaAdjacenteNoMesmoLote;

    [Test]
    procedure DevePermitirCoexistenciaComAliquotaDeUsuarioEMarcarRevisao;

    [Test]
    procedure DeveFazerRollbackQuandoLeaseFoiPerdido;

    [Test]
    procedure DeveFalharSemChamarApiQuandoCursorInvalido;

    [Test]
    procedure DeveFalharSemChamarApiQuandoConfiguracaoAusente;

    [Test]
    procedure DeveFalharSemEscreverQuandoApiFalhaESemExporToken;

    [Test]
    procedure DeveFazerRollbackQuandoGravacaoFalha;

    [Test]
    procedure DeveRejeitarLinhaComRelogioMenorOuIgualAoCursor;

    [Test]
    procedure DeveRejeitarIdVazio;

    [Test]
    procedure DeveRejeitarIdAcimaDe36Caracteres;

    [Test]
    procedure DeveRejeitarIdDuplicadoNoLote;

    [Test]
    procedure DeveRejeitarCbsComTipoPadrao;

    [Test]
    procedure DeveRejeitarReferenciaComUfPreenchida;

    [Test]
    procedure DeveRejeitarIbsUfPadraoComMunicipioPreenchido;

    [Test]
    procedure DeveRejeitarIbsMunicipalComMunicipioDeOutraUf;

    [Test]
    procedure DeveRejeitarAliquotaAcimaDe100;

    [Test]
    procedure DeveRejeitarFimVigenciaAnteriorAoInicio;

    [Test]
    procedure DeveRejeitarFonteOficialVazia;

    [Test]
    procedure DeveRejeitarFonteOficialAcimaDoLimite;

    [Test]
    procedure NaoDeveGravarFalhaNoCasoDeUso;
  end;

implementation

uses
  DateUtils,
  ConfiguracaoRtcUnit,
  AliquotaNominalVigenciaServiceUnit;

const
  URL_TESTE = 'https://data.exemplo.test';
  TOKEN_CRIPTOGRAFADO = 'token-criptografado-de-teste';

{ TFakeAliquotaNominalSincRepository }

function TFakeAliquotaNominalSincRepository.SalvarDaApiSeMaisRecente(
  const AEntidade: AliquotaNominalEtd
): TResultadoSalvarAliquotaNominalApi;
var
  Existente: AliquotaNominalEtd;
  InicioAnterior: TDateTime;
  FimAnterior: DateTimeNullable;
  Copia: AliquotaNominalEtd;
begin
  Inc(FChamadasSalvarApi);

  if FFalharGravacaoApi then
    raise Exception.Create('Falha simulada ao persistir alíquota nominal da API.');

  Existente := ObterArmazenado(AEntidade.Id);

  if Existente = nil then
  begin
    Copia := AliquotaNominalEtd(AEntidade.Clone());
    try
      Copia.Origem := oanApi;
      Copia.RevisaoPendente := False;
      Copia.RevisadoEm := DateTimeNullable.NullInstance();
      Inserir(Copia);
    finally
      Copia.Free;
    end;

    Result := TResultadoSalvarAliquotaNominalApi.Aplicada(
      False, 0, DateTimeNullable.NullInstance());
    Exit;
  end;

  if Existente.RelLogico.HasValue and AEntidade.RelLogico.HasValue and
     (Existente.RelLogico.Value >= AEntidade.RelLogico.Value) then
  begin
    Result := TResultadoSalvarAliquotaNominalApi.Ignorada(
      True, Existente.InicioVigencia, Existente.FimVigencia, 'relogio_menor_ou_igual');
    Exit;
  end;

  InicioAnterior := Existente.InicioVigencia;
  FimAnterior := Existente.FimVigencia;

  Copia := AliquotaNominalEtd(AEntidade.Clone());
  try
    Copia.Origem := oanApi;
    Copia.RevisaoPendente := False;
    Copia.RevisadoEm := DateTimeNullable.NullInstance();
    Atualizar(Copia);
  finally
    Copia.Free;
  end;

  Result := TResultadoSalvarAliquotaNominalApi.Aplicada(True, InicioAnterior, FimAnterior);
end;

procedure TFakeAliquotaNominalSincRepository.MarcarRevisaoUsuariosAfetados(
  ATipoTributo: TipoTributoEnum;
  ATipoAliquota: TipoAliquotaNominalEnum;
  const ACodigoUfIbge, ACodigoMunIbge: IntegerNullable;
  AInicioVigencia: TDateTime;
  const AFimVigencia: DateTimeNullable);
var
  Idx: Integer;
  Candidatos: AliquotaNominalEtdList;
  I: Integer;
  Armazenado: AliquotaNominalEtd;
begin
  Idx := Length(FMarcacoes);
  SetLength(FMarcacoes, Idx + 1);
  FMarcacoes[Idx].TipoTributo := ATipoTributo;
  FMarcacoes[Idx].TipoAliquota := ATipoAliquota;
  FMarcacoes[Idx].CodigoUfIbge := ACodigoUfIbge;
  FMarcacoes[Idx].CodigoMunIbge := ACodigoMunIbge;
  FMarcacoes[Idx].InicioVigencia := AInicioVigencia;
  FMarcacoes[Idx].FimVigencia := AFimVigencia;
  Inc(FChamadasMarcarRevisao);

  Candidatos := ListarAtivasPorEscopo(
    oanUsuario, ATipoTributo, ATipoAliquota, ACodigoUfIbge, ACodigoMunIbge);
  try
    for I := 0 to Candidatos.Count - 1 do
    begin
      if AliquotaNominalVigenciaService.IntervalosSobrepoem(
        Candidatos[I].InicioVigencia, Candidatos[I].FimVigencia,
        AInicioVigencia, AFimVigencia) then
      begin
        Armazenado := ObterArmazenado(Candidatos[I].Id);
        if Armazenado <> nil then
          Armazenado.RevisaoPendente := True;
      end;
    end;
  finally
    Candidatos.Free;
  end;
end;

function TFakeAliquotaNominalSincRepository.Marcacao(
  const AIndice: Integer): TChamadaMarcarRevisao;
begin
  Result := FMarcacoes[AIndice];
end;

{ TFakeAliquotaNominalTransacao }

constructor TFakeAliquotaNominalTransacao.Create(AState: TTransactionSpyState;
  ARepository: TFakeAliquotaNominalRepository);
begin
  inherited Create(AState);
  FRepository := ARepository;
  FRegistrosAnteriores := ARepository.CopiarRegistros;
end;

destructor TFakeAliquotaNominalTransacao.Destroy;
begin
  FRegistrosAnteriores.Free;
  inherited;
end;

procedure TFakeAliquotaNominalTransacao.Rollback;
begin
  inherited;
  FRepository.RestaurarRegistros(FRegistrosAnteriores);
end;

{ TFakeAliquotaNominalConexao }

constructor TFakeAliquotaNominalConexao.Create(AState: TTransactionSpyState;
  ARepository: TFakeAliquotaNominalRepository);
begin
  inherited Create(AState);
  FState := AState;
  FRepository := ARepository;
end;

function TFakeAliquotaNominalConexao.BeginTransaction: ITransaction;
begin
  Result := TFakeAliquotaNominalTransacao.Create(FState, FRepository);
end;

{ TTestSincronizarAliquotasNominaisUseCase }

procedure TTestSincronizarAliquotasNominaisUseCase.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FConnection := TFakeDatabaseConnection.Create(FTransactionState);
  FConfigRepo := TFakeConfiguracoesRepository.Create;
  FConfigRepo.ConfigurarString(RTC_API_URL_KEY, URL_TESTE);
  FConfigRepo.ConfigurarString(RTC_API_TOKEN_KEY, TOKEN_CRIPTOGRAFADO);

  FReader := TFakeAliquotaNominalApiReader.Create;
  FReaderIntf := FReader;
  FRepository := TFakeAliquotaNominalSincRepository.Create;
  FEstado := TFakeSincronizacaoEstadoRepository.Create;
  FEstadoIntf := FEstado;
  FDecryptor := TFakeTokenDecryptor.Create;
  FLogger := TFakeErrorLogger.Create;

  ConfigurarContexto;

  FUseCase := SincronizarAliquotasNominaisUseCase.Create(
    FConnection, FConfigRepo, FReaderIntf, FRepository, FEstadoIntf,
    FDecryptor, FLogger);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.TearDown;
begin
  FUseCase := nil;
  FContexto := nil;
  FContextoFake := nil;
  FDecryptor := nil;
  FEstadoIntf := nil;
  FReaderIntf := nil;
  FLogger.Free;
  FRepository.Free;
  FConfigRepo.Free;
  FConnection.Free;
  FTransactionState.Free;
end;

procedure TTestSincronizarAliquotasNominaisUseCase.ConfigurarContexto(
  const AChave: string; const AEmpresaId: Integer);
var
  Lease: SincronizacaoLease;
begin
  Lease := SincronizacaoLease.Create('token-contexto-' + AChave,
    IncMinute(Now, 10));
  FEstado.ConfigurarDono(AChave, Lease.Token, Lease.ExpiraEm, AEmpresaId);

  FContextoFake := TFakeContextoSincronizacao.Create(
    msProgramado,
    EncodeDate(2026, 12, 30) + EncodeTime(10, 0, 0, 0),
    AChave,
    AEmpresaId,
    Lease
  );
  FContexto := FContextoFake;
end;

function TTestSincronizarAliquotasNominaisUseCase.Executar: TResultadoSincronizacao;
begin
  Result := FUseCase.Executar(FContexto);
end;

function TTestSincronizarAliquotasNominaisUseCase.CriarUsuarioReferencia(
  const AId: string;
  ATipoTributo: TipoTributoEnum;
  AInicio: TDate;
  const AFim: DateTimeNullable): AliquotaNominalEtd;
begin
  Result := AliquotaNominalEtd.Create(
    AId, oanUsuario, ATipoTributo, tanReferencia,
    IntegerNullable.NullInstance(), IntegerNullable.NullInstance(),
    10.00, AInicio, AFim, 'Cadastro manual', saAtivo, False,
    DateTimeNullable.Create(EncodeDate(2026, 12, 1)),
    IntegerNullable.NullInstance(), DateTimeNullable.NullInstance()
  );
end;

function TTestSincronizarAliquotasNominaisUseCase.CriarUsuarioPadrao(
  const AId: string;
  ATipoTributo: TipoTributoEnum;
  const AUf, AMun: IntegerNullable;
  AInicio: TDate;
  const AFim: DateTimeNullable): AliquotaNominalEtd;
begin
  Result := AliquotaNominalEtd.Create(
    AId, oanUsuario, ATipoTributo, tanPadrao,
    AUf, AMun, 1.50, AInicio, AFim, 'Lei local', saAtivo, False,
    DateTimeNullable.Create(EncodeDate(2026, 12, 1)),
    IntegerNullable.NullInstance(), DateTimeNullable.NullInstance()
  );
end;

function TTestSincronizarAliquotasNominaisUseCase.CriarApiReferencia(
  const AId: string;
  ATipoTributo: TipoTributoEnum;
  AAliquota: Currency;
  AInicio: TDate;
  const AFim: DateTimeNullable;
  ARelogio: Integer;
  AAtivo: StatusRegistroEnum): AliquotaNominalEtd;
begin
  Result := AliquotaNominalEtd.Create(
    AId, oanApi, ATipoTributo, tanReferencia,
    IntegerNullable.NullInstance(), IntegerNullable.NullInstance(),
    AAliquota, AInicio, AFim, 'LC 214/2025', AAtivo, False,
    DateTimeNullable.NullInstance(), IntegerNullable.Create(ARelogio),
    DateTimeNullable.NullInstance()
  );
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveGravarSucessoSemNovidadesNaMesmaTransacao;
var
  Resultado: TResultadoSincronizacao;
  Estado: TEstadoSincronizacaoFake;
begin
  Resultado := Executar;

  Assert.IsTrue(Resultado.Sucesso);
  Assert.IsTrue(Resultado.Executou);
  Assert.IsTrue(Resultado.Tipo = trsSemNovidades);
  Assert.AreEqual(0, Resultado.RegistrosAplicados);
  Assert.IsTrue(Resultado.RelogioLogico = 0);

  Assert.AreEqual(1, FEstado.GravacoesSucesso);
  Assert.AreEqual(0, FRepository.ChamadasSalvarApi);
  Assert.AreEqual(0, FRepository.ChamadasMarcarRevisao);
  Assert.AreEqual('sem_novidades', FEstado.UltimoResultado);

  Estado := FEstado.EstadoDe(ALIQUOTA_NOMINAL_SINCRONIZACAO_KEY);
  Assert.IsTrue(Estado.Cursor = 0);
  Assert.IsTrue(Estado.UltimaSincronizacao = FContexto.Agora);

  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
  Assert.AreEqual(0, FTransactionState.TransacoesAbertas);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveAplicarLinhaNovaEAvancarCursor;
var
  Resultado: TResultadoSincronizacao;
  Estado: TEstadoSincronizacaoFake;
  Salvo: AliquotaNominalEtd;
begin
  FReader.AdicionarReferencia(
    ALIQUOTA_NOMINAL_ID_SEED_CBS_2027, tbtCBS, 10.40,
    EncodeDate(2027, 1, 1), DateTimeNullable.Create(EncodeDate(2027, 12, 31)), 5);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.AreEqual(1, Resultado.RegistrosAplicados);
  Assert.IsTrue(Resultado.RelogioLogico = 5);
  Assert.AreEqual(1, FRepository.ChamadasSalvarApi);
  Assert.AreEqual(1, FRepository.ChamadasMarcarRevisao);
  Assert.AreEqual(1, FEstado.GravacoesSucesso);
  Assert.IsTrue(FTransactionState.CommitCalled);

  Estado := FEstado.EstadoDe(ALIQUOTA_NOMINAL_SINCRONIZACAO_KEY);
  Assert.IsTrue(Estado.Cursor = 5);

  Salvo := FRepository.ObterPorId(ALIQUOTA_NOMINAL_ID_SEED_CBS_2027);
  try
    Assert.IsNotNull(Salvo);
    Assert.AreEqual(Currency(10.40), Salvo.Aliquota);
    Assert.AreEqual(5, Salvo.RelLogico.Value);
  finally
    Salvo.Free;
  end;
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveAvancarCursorMesmoQuandoLinhaLocalMaisRecenteIgnorada;
var
  Local: AliquotaNominalEtd;
  Resultado: TResultadoSincronizacao;
  Estado: TEstadoSincronizacaoFake;
begin
  Local := CriarApiReferencia(
    '01940000-0000-7000-8000-000000000201', tbtCBS, 10.50,
    EncodeDate(2027, 1, 1), DateTimeNullable.Create(EncodeDate(2027, 12, 31)), 100);
  try
    FRepository.Semear(Local);
  finally
    Local.Free;
  end;

  FEstado.ConfigurarCursor(ALIQUOTA_NOMINAL_SINCRONIZACAO_KEY, 10);
  FReader.AdicionarReferencia(
    '01940000-0000-7000-8000-000000000201', tbtCBS, 10.40,
    EncodeDate(2027, 1, 1), DateTimeNullable.Create(EncodeDate(2027, 12, 31)), 50);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.AreEqual(0, Resultado.RegistrosAplicados);
  Assert.IsTrue(Resultado.RelogioLogico = 50);
  Assert.AreEqual(0, FRepository.ChamadasMarcarRevisao);

  Estado := FEstado.EstadoDe(ALIQUOTA_NOMINAL_SINCRONIZACAO_KEY);
  Assert.IsTrue(Estado.Cursor = 50);
  Assert.AreEqual(100, FRepository.ObterArmazenado('01940000-0000-7000-8000-000000000201').RelLogico.Value);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveMarcarRevisaoSimetricaApenasParaReferenciaDoMesmoTributo;
var
  UserCbsSobrepoe, UserCbsFora, UserIbsUfRef: AliquotaNominalEtd;
  Resultado: TResultadoSincronizacao;
begin
  UserCbsSobrepoe := CriarUsuarioReferencia(
    'user-cbs-2027', tbtCBS, EncodeDate(2027, 6, 1),
    DateTimeNullable.Create(EncodeDate(2027, 12, 31)));
  UserCbsFora := CriarUsuarioReferencia(
    'user-cbs-2028', tbtCBS, EncodeDate(2028, 1, 1),
    DateTimeNullable.Create(EncodeDate(2028, 12, 31)));
  UserIbsUfRef := CriarUsuarioReferencia(
    'user-ibsuf-2027', tbtIBSUF, EncodeDate(2027, 1, 1),
    DateTimeNullable.Create(EncodeDate(2027, 12, 31)));
  try
    FRepository.Semear(UserCbsSobrepoe);
    FRepository.Semear(UserCbsFora);
    FRepository.Semear(UserIbsUfRef);
  finally
    UserCbsSobrepoe.Free;
    UserCbsFora.Free;
    UserIbsUfRef.Free;
  end;

  FReader.AdicionarReferencia(
    'api-cbs-2027', tbtCBS, 10.40,
    EncodeDate(2027, 1, 1), DateTimeNullable.Create(EncodeDate(2027, 12, 31)), 1);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.IsTrue(FRepository.ObterArmazenado('user-cbs-2027').RevisaoPendente);
  Assert.IsFalse(FRepository.ObterArmazenado('user-cbs-2028').RevisaoPendente);
  Assert.IsFalse(FRepository.ObterArmazenado('user-ibsuf-2027').RevisaoPendente);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveMarcarRevisaoSimetricaApenasParaPadraoDaMesmaUfEMunicipio;
var
  UserSp, UserRj, UserRefIbsUf, UserMunSp, UserMunCampinas: AliquotaNominalEtd;
  Resultado: TResultadoSincronizacao;
begin
  UserSp := CriarUsuarioPadrao(
    'user-uf-sp', tbtIBSUF, IntegerNullable.Create(35), IntegerNullable.NullInstance(),
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance());
  UserRj := CriarUsuarioPadrao(
    'user-uf-rj', tbtIBSUF, IntegerNullable.Create(33), IntegerNullable.NullInstance(),
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance());
  UserRefIbsUf := CriarUsuarioReferencia(
    'user-ref-ibsuf', tbtIBSUF, EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance());
  UserMunSp := CriarUsuarioPadrao(
    'user-mun-sp', tbtIBSMun, IntegerNullable.Create(35), IntegerNullable.Create(3550308),
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance());
  UserMunCampinas := CriarUsuarioPadrao(
    'user-mun-campinas', tbtIBSMun, IntegerNullable.Create(35), IntegerNullable.Create(3509502),
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance());
  try
    FRepository.Semear(UserSp);
    FRepository.Semear(UserRj);
    FRepository.Semear(UserRefIbsUf);
    FRepository.Semear(UserMunSp);
    FRepository.Semear(UserMunCampinas);
  finally
    UserSp.Free;
    UserRj.Free;
    UserRefIbsUf.Free;
    UserMunSp.Free;
    UserMunCampinas.Free;
  end;

  FReader.AdicionarPadrao(
    'api-uf-sp', tbtIBSUF, IntegerNullable.Create(35), IntegerNullable.NullInstance(),
    1.20, EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance(), 1);
  FReader.AdicionarPadrao(
    'api-mun-sp', tbtIBSMun, IntegerNullable.Create(35), IntegerNullable.Create(3550308),
    0.40, EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance(), 2);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.AreEqual(2, Resultado.RegistrosAplicados);
  Assert.IsTrue(FRepository.ObterArmazenado('user-uf-sp').RevisaoPendente);
  Assert.IsFalse(FRepository.ObterArmazenado('user-uf-rj').RevisaoPendente);
  Assert.IsFalse(FRepository.ObterArmazenado('user-ref-ibsuf').RevisaoPendente);
  Assert.IsTrue(FRepository.ObterArmazenado('user-mun-sp').RevisaoPendente);
  Assert.IsFalse(FRepository.ObterArmazenado('user-mun-campinas').RevisaoPendente);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveMarcarRevisaoNaJanelaAnteriorENovaQuandoVigenciaApiAlterada;
var
  ApiAnterior, UserJanelaAnterior, UserJanelaNova, UserFora: AliquotaNominalEtd;
  Resultado: TResultadoSincronizacao;
begin
  ApiAnterior := CriarApiReferencia(
    'api-cbs-1', tbtCBS, 10.40,
    EncodeDate(2027, 1, 1), DateTimeNullable.Create(EncodeDate(2027, 12, 31)), 1);
  UserJanelaAnterior := CriarUsuarioReferencia(
    'user-cbs-jan-mar', tbtCBS, EncodeDate(2027, 1, 1),
    DateTimeNullable.Create(EncodeDate(2027, 3, 31)));
  UserJanelaNova := CriarUsuarioReferencia(
    'user-cbs-ago-set', tbtCBS, EncodeDate(2027, 8, 1),
    DateTimeNullable.Create(EncodeDate(2027, 9, 30)));
  UserFora := CriarUsuarioReferencia(
    'user-cbs-2029', tbtCBS, EncodeDate(2029, 1, 1),
    DateTimeNullable.Create(EncodeDate(2029, 12, 31)));
  try
    FRepository.Semear(ApiAnterior);
    FRepository.Semear(UserJanelaAnterior);
    FRepository.Semear(UserJanelaNova);
    FRepository.Semear(UserFora);
  finally
    ApiAnterior.Free;
    UserJanelaAnterior.Free;
    UserJanelaNova.Free;
    UserFora.Free;
  end;

  FEstado.ConfigurarCursor(ALIQUOTA_NOMINAL_SINCRONIZACAO_KEY, 1);

  // API posterga início de vigência para 01/07/2027: ambas as janelas devem marcar revisão.
  FReader.AdicionarReferencia(
    'api-cbs-1', tbtCBS, 10.50,
    EncodeDate(2027, 7, 1), DateTimeNullable.Create(EncodeDate(2027, 12, 31)), 2);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.AreEqual(2, FRepository.ChamadasMarcarRevisao);
  Assert.AreEqual(TDateTime(EncodeDate(2027, 7, 1)), FRepository.Marcacao(0).InicioVigencia);
  Assert.AreEqual(TDateTime(EncodeDate(2027, 1, 1)), FRepository.Marcacao(1).InicioVigencia);
  Assert.IsTrue(FRepository.ObterArmazenado('user-cbs-jan-mar').RevisaoPendente);
  Assert.IsTrue(FRepository.ObterArmazenado('user-cbs-ago-set').RevisaoPendente);
  Assert.IsFalse(FRepository.ObterArmazenado('user-cbs-2029').RevisaoPendente);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveFazerRollbackQuandoApiIntroduzSobreposicaoNoMesmoEscopo;
var
  ApiExistente: AliquotaNominalEtd;
  Resultado: TResultadoSincronizacao;
begin
  ApiExistente := CriarApiReferencia(
    'api-cbs-1', tbtCBS, 10.40,
    EncodeDate(2027, 1, 1), DateTimeNullable.Create(EncodeDate(2027, 12, 31)), 1);
  try
    FRepository.Semear(ApiExistente);
  finally
    ApiExistente.Free;
  end;

  FEstado.ConfigurarCursor(ALIQUOTA_NOMINAL_SINCRONIZACAO_KEY, 1);

  FReader.AdicionarReferencia(
    'api-cbs-2', tbtCBS, 10.50,
    EncodeDate(2027, 6, 1), DateTimeNullable.Create(EncodeDate(2028, 12, 31)), 2);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.IsTrue(FLogger.Contem('Sobreposição'));
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveRejeitarSobreposicaoQuandoIdDifereApenasNaCaixa;
var
  Conexao: TFakeAliquotaNominalConexao;
  UseCase: ISincronizacao;
  UserMun: AliquotaNominalEtd;
  Resultado: TResultadoSincronizacao;
begin
  UserMun := CriarUsuarioPadrao(
    'user-mun-sp', tbtIBSMun, IntegerNullable.Create(35), IntegerNullable.Create(3550308),
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance());
  try
    FRepository.Semear(UserMun);
  finally
    UserMun.Free;
  end;

  Conexao := TFakeAliquotaNominalConexao.Create(FTransactionState, FRepository);
  try
    UseCase := SincronizarAliquotasNominaisUseCase.Create(
      Conexao, FConfigRepo, FReaderIntf, FRepository, FEstadoIntf,
      FDecryptor, FLogger);

    FReader.AdicionarPadrao(
      'api-mun-sp', tbtIBSMun, IntegerNullable.Create(35), IntegerNullable.Create(3550308),
      0.08, EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance(), 2);
    Resultado := UseCase.Executar(FContexto);

    Assert.IsTrue(Resultado.Tipo = trsSincronizado);
    Assert.IsTrue(FRepository.ObterArmazenado('user-mun-sp').RevisaoPendente);
    FRepository.AtualizarRevisao('user-mun-sp', False, EncodeDate(2026, 12, 30));

    FReader.LimparLinhas;
    FReader.AdicionarPadrao(
      'API-MUN-SP', tbtIBSMun, IntegerNullable.Create(35), IntegerNullable.Create(3550308),
      0.10, EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance(), 3);
    Resultado := UseCase.Executar(FContexto);
  finally
    UseCase := nil;
    Conexao.Free;
  end;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.IsTrue(FLogger.Contem('Sobreposição'));
  Assert.AreEqual(1, FTransactionState.CommitChamadas);
  Assert.AreEqual(1, FTransactionState.RollbackChamadas);
  Assert.AreEqual(1, FEstado.GravacoesSucesso);
  Assert.IsTrue(FEstado.EstadoDe(ALIQUOTA_NOMINAL_SINCRONIZACAO_KEY).Cursor = 2);
  Assert.AreEqual(2, FRepository.Quantidade);
  Assert.IsNull(FRepository.ObterArmazenado('API-MUN-SP'));
  Assert.AreEqual(Currency(0.08), FRepository.ObterArmazenado('api-mun-sp').Aliquota);
  Assert.AreEqual(2, FRepository.ObterArmazenado('api-mun-sp').RelLogico.Value);
  Assert.IsFalse(FRepository.ObterArmazenado('user-mun-sp').RevisaoPendente);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DevePermitirFechamentoEAberturaAdjacenteNoMesmoLote;
var
  ApiExistente: AliquotaNominalEtd;
  Resultado: TResultadoSincronizacao;
begin
  ApiExistente := CriarApiReferencia(
    'api-cbs-1', tbtCBS, 10.40,
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance(), 1);
  try
    FRepository.Semear(ApiExistente);
  finally
    ApiExistente.Free;
  end;

  FEstado.ConfigurarCursor(ALIQUOTA_NOMINAL_SINCRONIZACAO_KEY, 1);

  // Novo registro chega antes do fechamento do antigo no mesmo lote: estado final é válido.
  FReader.AdicionarReferencia(
    'api-cbs-2', tbtCBS, 10.80,
    EncodeDate(2028, 1, 1), DateTimeNullable.NullInstance(), 2);
  FReader.AdicionarReferencia(
    'api-cbs-1', tbtCBS, 10.40,
    EncodeDate(2027, 1, 1), DateTimeNullable.Create(EncodeDate(2027, 12, 31)), 3);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.AreEqual(2, Resultado.RegistrosAplicados);
  Assert.IsTrue(Resultado.RelogioLogico = 3);
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsFalse(FTransactionState.RollbackCalled);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DevePermitirCoexistenciaComAliquotaDeUsuarioEMarcarRevisao;
var
  UserCbs: AliquotaNominalEtd;
  Resultado: TResultadoSincronizacao;
begin
  UserCbs := CriarUsuarioReferencia(
    'user-cbs-2027', tbtCBS, EncodeDate(2027, 1, 1),
    DateTimeNullable.Create(EncodeDate(2027, 12, 31)));
  try
    FRepository.Semear(UserCbs);
  finally
    UserCbs.Free;
  end;

  FReader.AdicionarReferencia(
    'api-cbs-2027', tbtCBS, 10.40,
    EncodeDate(2027, 1, 1), DateTimeNullable.Create(EncodeDate(2027, 12, 31)), 1);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.IsTrue(FTransactionState.CommitCalled);
  Assert.IsTrue(FRepository.ObterArmazenado('user-cbs-2027').RevisaoPendente);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveFazerRollbackQuandoLeaseFoiPerdido;
var
  Resultado: TResultadoSincronizacao;
begin
  FEstado.SimularLeasePerdido := True;
  FReader.AdicionarReferencia(
    'api-cbs-1', tbtCBS, 10.40,
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance(), 1);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
  Assert.IsTrue(FLogger.Contem('Lease'));
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveFalharSemChamarApiQuandoCursorInvalido;
var
  Resultado: TResultadoSincronizacao;
begin
  FEstado.ConfigurarCursor(ALIQUOTA_NOMINAL_SINCRONIZACAO_KEY, -1);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(0, FReader.Chamadas);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveFalharSemChamarApiQuandoConfiguracaoAusente;
var
  ConfigRepo: TFakeConfiguracoesRepository;
  UseCase: ISincronizacao;
  Resultado: TResultadoSincronizacao;
begin
  ConfigRepo := TFakeConfiguracoesRepository.Create;
  try
    UseCase := SincronizarAliquotasNominaisUseCase.Create(
      FConnection, ConfigRepo, FReaderIntf, FRepository, FEstadoIntf,
      FDecryptor, FLogger);

    Resultado := UseCase.Executar(FContexto);
    UseCase := nil;

    Assert.IsTrue(Resultado.Tipo = trsFalha);
    Assert.AreEqual(0, FReader.Chamadas);
    Assert.AreEqual(0, FEstado.GravacoesSucesso);
  finally
    ConfigRepo.Free;
  end;
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveFalharSemEscreverQuandoApiFalhaESemExporToken;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.FalharLeitura := True;
  FReader.MensagemFalha := 'API indisponivel';

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(0, FRepository.ChamadasSalvarApi);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
  Assert.AreEqual(TOKEN_CRIPTOGRAFADO, FReader.Token);
  Assert.IsTrue(FLogger.Contem('aliquota nominal: falha na sincronizacao:'));
  Assert.IsFalse(FLogger.Contem(TOKEN_CRIPTOGRAFADO));
  Assert.IsFalse(FLogger.Contem(FContexto.Lease.Token));
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveFazerRollbackQuandoGravacaoFalha;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.AdicionarReferencia(
    'api-cbs-1', tbtCBS, 10.40,
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance(), 1);
  FRepository.FalharGravacaoApi := True;

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
  Assert.IsTrue(FTransactionState.RollbackCalled);
  Assert.IsFalse(FTransactionState.CommitCalled);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveRejeitarLinhaComRelogioMenorOuIgualAoCursor;
var
  Resultado: TResultadoSincronizacao;
begin
  FEstado.ConfigurarCursor(ALIQUOTA_NOMINAL_SINCRONIZACAO_KEY, 10);
  FReader.AdicionarReferencia(
    'api-cbs-1', tbtCBS, 10.40,
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance(), 10);

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(0, FRepository.ChamadasSalvarApi);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveRejeitarIdVazio;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.AdicionarReferencia('   ', tbtCBS, 10.40,
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance(), 1);
  Resultado := Executar;
  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveRejeitarIdAcimaDe36Caracteres;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.AdicionarReferencia(StringOfChar('A', 37), tbtCBS, 10.40,
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance(), 1);
  Resultado := Executar;
  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveRejeitarIdDuplicadoNoLote;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.AdicionarReferencia('mesmo-id', tbtCBS, 10.40,
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance(), 1);
  FReader.AdicionarReferencia('MESMO-ID', tbtIBSUF, 0.05,
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance(), 2);
  Resultado := Executar;
  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveRejeitarCbsComTipoPadrao;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.AdicionarPadrao('id-1', tbtCBS, IntegerNullable.Create(35),
    IntegerNullable.NullInstance(), 10.0, EncodeDate(2027, 1, 1),
    DateTimeNullable.NullInstance(), 1);
  Resultado := Executar;
  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveRejeitarReferenciaComUfPreenchida;
var
  Ent: AliquotaNominalEtd;
  Resultado: TResultadoSincronizacao;
begin
  Ent := AliquotaNominalEtd.Create('id-2', oanApi, tbtCBS, tanReferencia,
    IntegerNullable.Create(35), IntegerNullable.NullInstance(), 10.0,
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance(), 'LC 214',
    saAtivo, False, DateTimeNullable.NullInstance(), IntegerNullable.Create(1),
    DateTimeNullable.NullInstance());
  try
    FReader.AdicionarEntidade(Ent);
  finally
    Ent.Free;
  end;
  Resultado := Executar;
  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveRejeitarIbsUfPadraoComMunicipioPreenchido;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.AdicionarPadrao('id-3', tbtIBSUF, IntegerNullable.Create(35),
    IntegerNullable.Create(3550308), 1.0, EncodeDate(2027, 1, 1),
    DateTimeNullable.NullInstance(), 1);
  Resultado := Executar;
  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveRejeitarIbsMunicipalComMunicipioDeOutraUf;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.AdicionarPadrao('id-4', tbtIBSMun, IntegerNullable.Create(33),
    IntegerNullable.Create(3550308), 0.5, EncodeDate(2027, 1, 1),
    DateTimeNullable.NullInstance(), 1);
  Resultado := Executar;
  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveRejeitarAliquotaAcimaDe100;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.AdicionarReferencia('id-1', tbtCBS, 100.01,
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance(), 1);
  Resultado := Executar;
  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveRejeitarFimVigenciaAnteriorAoInicio;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.AdicionarReferencia('id-2', tbtCBS, 10.40,
    EncodeDate(2027, 12, 31), DateTimeNullable.Create(EncodeDate(2027, 1, 1)), 1);
  Resultado := Executar;
  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveRejeitarFonteOficialVazia;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.AdicionarReferencia('id-3', tbtCBS, 10.40,
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance(), 1, '   ');
  Resultado := Executar;
  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.DeveRejeitarFonteOficialAcimaDoLimite;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.AdicionarReferencia('id-4', tbtCBS, 10.40,
    EncodeDate(2027, 1, 1), DateTimeNullable.NullInstance(), 1,
    StringOfChar('X', ALIQUOTA_NOMINAL_FONTE_MAX_LEN + 1));
  Resultado := Executar;
  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizarAliquotasNominaisUseCase.NaoDeveGravarFalhaNoCasoDeUso;
var
  Resultado: TResultadoSincronizacao;
begin
  FReader.FalharLeitura := True;
  FReader.MensagemFalha := 'API indisponivel';

  Resultado := Executar;

  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual(0, FEstado.GravacoesFalha);
  Assert.AreEqual(0, FEstado.GravacoesSucesso);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSincronizarAliquotasNominaisUseCase);

end.
