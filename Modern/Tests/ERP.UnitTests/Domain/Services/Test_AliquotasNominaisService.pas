unit Test_AliquotasNominaisService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  DateAndTimeNullableUnit,
  IntegerNullableUnit,
  TipoTributoEnumUnit,
  StatusRegistroEnumUnit,
  AliquotaNominalTypesUnit,
  AliquotaNominalEtdUnit,
  AliquotasNominaisServiceUnit,
  FakeAliquotaNominalRepositoryUnit,
  StubSituacaoTributariaRepositoryUnit;

type
  [TestFixture]
  TTestAliquotasNominaisService = class
  private
    FRepo: TFakeAliquotaNominalRepository;
    FCstRepo: TSituacaoTributariaRepositoryStub;
    FService: IAliquotasNominaisService;

    procedure ConfigurarCst(const ACodigo: string; AInGrupoIbsCbs: Boolean);
    procedure SemearRegistro(
      const AId: string;
      AOrigem: OrigemAliquotaNominalEnum;
      ATipoTributo: TipoTributoEnum;
      ATipoAliquota: TipoAliquotaNominalEnum;
      ACodigoUf, ACodigoMun: Integer;
      AAliquota: Currency;
      AInicioVigencia: TDateTime;
      AFimVigencia: TDateTime = 0;
      AAtivo: StatusRegistroEnum = saAtivo;
      ARevisaoPendente: Boolean = False;
      ARevisadoEm: TDateTime = 0
    );
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveRetornarNuloAntesDe2027SemConsultarBanco;

    [Test]
    procedure DevePriorizarDhFatoGeradorSobreDataHoraEmissao;

    [Test]
    procedure DeveFalharQuandoNenhumaDataForInformada;

    [Test]
    procedure DeveRetornarNuloQuandoCstNaoExigeGrupoIbsCbsMesmoApos2029;

    [Test]
    procedure DeveRetornarNuloQuandoCstEstiverVazioOuNaoEncontrado;

    [Test]
    procedure DeveAplicarPrecedenciaCompletaEntrePadraoEReferenciaUsuarioEApi;

    [Test]
    procedure DeveDesempatarMesmaPrecedenciaPorInicioVigenciaMaisRecenteEMaiorId;

    [Test]
    procedure DeveResolverAliquotasPadraoPorUfEMunicipioCompartilhandoCbsNacional;

    [Test]
    procedure DeveDerivarCodigoUfDoMunicipioQuandoUfNaoForInformada;

    [Test]
    procedure DeveRespeitarAliquotaExplicitaZeroSemCairParaFallback;

    [Test]
    procedure DeveBloquearQuandoAliquotaVencedoraDoUsuarioTemRevisaoPendente;

    [Test]
    procedure DeveBloquearQuandoAliquotaVencedoraDoUsuarioExcedeu90DiasSemRevisao;

    [Test]
    procedure DevePermitirQuandoAliquotaVencedoraDoUsuarioFoiRevisadaHa89Dias;

    [Test]
    procedure NaoDeveBloquearQuandoRegistroUsuarioPendentePerdeNaPrecedencia;

    [Test]
    procedure DeveUsarFallbackDeCodigoAteOsPrazosLimiteComBancoVazio;

    [Test]
    procedure DeveBloquearAposPrazosLimiteDoFallbackQuandoBancoNaoPossuiRegistro;

    [Test]
    procedure DeveIgnorarRegistrosInativosEForaDeVigencia;
  end;

implementation

uses
  SituacaoTributariaEtdUnit,
  AliquotasNominaisInputUnit,
  EValidacaoNegocioUnit;

{ TTestAliquotasNominaisService }

procedure TTestAliquotasNominaisService.Setup;
begin
  FRepo := TFakeAliquotaNominalRepository.Create;
  FCstRepo := TSituacaoTributariaRepositoryStub.Create;
  ConfigurarCst('000', True);
  FService := AliquotasNominaisService.Create(FRepo, FCstRepo);
end;

procedure TTestAliquotasNominaisService.TearDown;
begin
  FService := nil;
  FreeAndNil(FCstRepo);
  FreeAndNil(FRepo);
end;

procedure TTestAliquotasNominaisService.ConfigurarCst(
  const ACodigo: string;
  AInGrupoIbsCbs: Boolean
);
begin
  FCstRepo.SituacaoToReturn := SituacaoTributariaEtd.Create(
    1,
    ACodigo,
    'CST ' + ACodigo,
    False,
    False,
    AInGrupoIbsCbs,
    False,
    False,
    False,
    False,
    EncodeDate(2026, 1, 1),
    DateNullable.NullInstance()
  );
end;

procedure TTestAliquotasNominaisService.SemearRegistro(
  const AId: string;
  AOrigem: OrigemAliquotaNominalEnum;
  ATipoTributo: TipoTributoEnum;
  ATipoAliquota: TipoAliquotaNominalEnum;
  ACodigoUf, ACodigoMun: Integer;
  AAliquota: Currency;
  AInicioVigencia: TDateTime;
  AFimVigencia: TDateTime;
  AAtivo: StatusRegistroEnum;
  ARevisaoPendente: Boolean;
  ARevisadoEm: TDateTime
);
var
  ufNullable, munNullable: IntegerNullable;
  fimNullable, revisadoNullable: DateTimeNullable;
  registro: AliquotaNominalEtd;
begin
  if ACodigoUf > 0 then
    ufNullable := IntegerNullable.Create(ACodigoUf)
  else
    ufNullable := IntegerNullable.NullInstance();

  if ACodigoMun > 0 then
    munNullable := IntegerNullable.Create(ACodigoMun)
  else
    munNullable := IntegerNullable.NullInstance();

  if AFimVigencia > 0 then
    fimNullable := DateTimeNullable.Create(AFimVigencia)
  else
    fimNullable := DateTimeNullable.NullInstance();

  if ARevisadoEm > 0 then
    revisadoNullable := DateTimeNullable.Create(ARevisadoEm)
  else
    revisadoNullable := DateTimeNullable.NullInstance();

  registro := AliquotaNominalEtd.Create(
    AId,
    AOrigem,
    ATipoTributo,
    ATipoAliquota,
    ufNullable,
    munNullable,
    AAliquota,
    AInicioVigencia,
    fimNullable,
    'Fonte de teste',
    AAtivo,
    ARevisaoPendente,
    revisadoNullable,
    IntegerNullable.NullInstance(),
    DateTimeNullable.NullInstance()
  );
  try
    FRepo.Semear(registro);
  finally
    registro.Free;
  end;
end;

procedure TTestAliquotasNominaisService.DeveRetornarNuloAntesDe2027SemConsultarBanco;
var
  resultado: AliquotasNominaisInput;
begin
  resultado := FService.Obter(AliquotasNominaisConsultaInput.Create(
    EncodeDate(2026, 12, 31) + EncodeTime(23, 59, 0, 0),
    'SP',
    3550308,
    '000'
  ));

  Assert.IsTrue(resultado.IsNull);
  Assert.IsFalse(resultado.HasAnyValue);
  Assert.AreEqual(0, FCstRepo.CallCount);
  Assert.AreEqual(0, FRepo.ListarVigentesChamadas);
end;

procedure TTestAliquotasNominaisService.DevePriorizarDhFatoGeradorSobreDataHoraEmissao;
var
  resultado2027, resultado2026: AliquotasNominaisInput;
begin
  resultado2027 := FService.Obter(AliquotasNominaisConsultaInput.Create(
    EncodeDate(2026, 12, 31),
    'SP',
    3550308,
    '000',
    EncodeDate(2027, 1, 2) + EncodeTime(10, 30, 0, 0)
  ));

  Assert.IsFalse(resultado2027.IsNull);
  Assert.AreEqual(Currency(10.40), resultado2027.Cbs.Value);
  Assert.AreEqual(Currency(0.05), resultado2027.IbsEstadual.Value);
  Assert.AreEqual(Currency(0.05), resultado2027.IbsMunicipal.Value);
  Assert.AreEqual(1, FRepo.ListarVigentesChamadas);
  Assert.AreEqual(EncodeDate(2027, 1, 2), FRepo.UltimaDataVigentes);

  resultado2026 := FService.Obter(AliquotasNominaisConsultaInput.Create(
    EncodeDate(2027, 1, 2),
    'SP',
    3550308,
    '000',
    EncodeDate(2026, 12, 31) + EncodeTime(18, 0, 0, 0)
  ));

  Assert.IsTrue(resultado2026.IsNull);
  Assert.IsFalse(resultado2026.HasAnyValue);
  Assert.AreEqual(1, FRepo.ListarVigentesChamadas);
end;

procedure TTestAliquotasNominaisService.DeveFalharQuandoNenhumaDataForInformada;
begin
  Assert.WillRaiseWithMessage(
    procedure
    begin
      FService.Obter(AliquotasNominaisConsultaInput.Create(0, 'SP', 3550308, '000', 0));
    end,
    Exception,
    'Data fato gerador não informada'
  );
end;

procedure TTestAliquotasNominaisService.DeveRetornarNuloQuandoCstNaoExigeGrupoIbsCbsMesmoApos2029;
var
  resultado: AliquotasNominaisInput;
begin
  ConfigurarCst('410', False);

  resultado := FService.Obter(AliquotasNominaisConsultaInput.Create(
    EncodeDate(2029, 6, 15),
    'SP',
    3550308,
    '410'
  ));

  Assert.IsTrue(resultado.IsNull);
  Assert.IsFalse(resultado.HasAnyValue);
  Assert.AreEqual(1, FCstRepo.CallCount);
  Assert.AreEqual('410', FCstRepo.LastCst);
  Assert.AreEqual(0, FRepo.ListarVigentesChamadas);
end;

procedure TTestAliquotasNominaisService.DeveRetornarNuloQuandoCstEstiverVazioOuNaoEncontrado;
var
  resultadoVazio, resultadoNaoEncontrado: AliquotasNominaisInput;
begin
  resultadoVazio := FService.Obter(AliquotasNominaisConsultaInput.Create(
    EncodeDate(2029, 6, 15),
    'SP',
    3550308,
    '   '
  ));
  Assert.IsTrue(resultadoVazio.IsNull);
  Assert.AreEqual(0, FCstRepo.CallCount);

  FCstRepo.SituacaoToReturn := SituacaoTributariaEtd.NullInstance();
  resultadoNaoEncontrado := FService.Obter(AliquotasNominaisConsultaInput.Create(
    EncodeDate(2029, 6, 15),
    'SP',
    3550308,
    '999'
  ));
  Assert.IsTrue(resultadoNaoEncontrado.IsNull);
  Assert.AreEqual(1, FCstRepo.CallCount);
  Assert.AreEqual(0, FRepo.ListarVigentesChamadas);
end;

procedure TTestAliquotasNominaisService.DeveAplicarPrecedenciaCompletaEntrePadraoEReferenciaUsuarioEApi;
var
  dataOp, dataRevisao: TDateTime;
  resultado: AliquotasNominaisInput;
begin
  dataOp := EncodeDate(2027, 6, 15);
  dataRevisao := EncodeDate(2027, 6, 15);

  // 4o lugar: Referência (API) vence fallback de código
  SemearRegistro('cbs-ref-api', oanApi, tbtCBS, tanReferencia, 0, 0, 9.80,
    EncodeDate(2027, 1, 1), EncodeDate(2027, 12, 31));
  SemearRegistro('uf-ref-api', oanApi, tbtIBSUF, tanReferencia, 0, 0, 1.10,
    EncodeDate(2027, 1, 1), EncodeDate(2027, 12, 31));
  SemearRegistro('mun-ref-api', oanApi, tbtIBSMun, tanReferencia, 0, 0, 2.10,
    EncodeDate(2027, 1, 1), EncodeDate(2027, 12, 31));

  resultado := FService.Obter(AliquotasNominaisConsultaInput.Create(
    dataOp, 'SP', 3550308, '000', 0, dataRevisao));
  Assert.AreEqual(Currency(9.80), resultado.Cbs.Value);
  Assert.AreEqual(Currency(1.10), resultado.IbsEstadual.Value);
  Assert.AreEqual(Currency(2.10), resultado.IbsMunicipal.Value);

  // 3o lugar: Referência (Usuário) vence Referência (API)
  SemearRegistro('cbs-ref-usr', oanUsuario, tbtCBS, tanReferencia, 0, 0, 9.50,
    EncodeDate(2027, 1, 1), EncodeDate(2027, 12, 31), saAtivo, False, dataRevisao);
  SemearRegistro('uf-ref-usr', oanUsuario, tbtIBSUF, tanReferencia, 0, 0, 1.20,
    EncodeDate(2027, 1, 1), EncodeDate(2027, 12, 31), saAtivo, False, dataRevisao);
  SemearRegistro('mun-ref-usr', oanUsuario, tbtIBSMun, tanReferencia, 0, 0, 2.20,
    EncodeDate(2027, 1, 1), EncodeDate(2027, 12, 31), saAtivo, False, dataRevisao);

  resultado := FService.Obter(AliquotasNominaisConsultaInput.Create(
    dataOp, 'SP', 3550308, '000', 0, dataRevisao));
  Assert.AreEqual(Currency(9.50), resultado.Cbs.Value);
  Assert.AreEqual(Currency(1.20), resultado.IbsEstadual.Value);
  Assert.AreEqual(Currency(2.20), resultado.IbsMunicipal.Value);

  // 2o lugar: Padrão (API) vence Referência (Usuário) e Referência (API)
  SemearRegistro('uf-pad-api', oanApi, tbtIBSUF, tanPadrao, 35, 0, 1.30,
    EncodeDate(2027, 1, 1), EncodeDate(2027, 12, 31));
  SemearRegistro('mun-pad-api', oanApi, tbtIBSMun, tanPadrao, 35, 3550308, 2.30,
    EncodeDate(2027, 1, 1), EncodeDate(2027, 12, 31));

  resultado := FService.Obter(AliquotasNominaisConsultaInput.Create(
    dataOp, 'SP', 3550308, '000', 0, dataRevisao));
  Assert.AreEqual(Currency(9.50), resultado.Cbs.Value);
  Assert.AreEqual(Currency(1.30), resultado.IbsEstadual.Value);
  Assert.AreEqual(Currency(2.30), resultado.IbsMunicipal.Value);

  // 1o lugar: Padrão (Usuário) vence Padrão (API)
  SemearRegistro('uf-pad-usr', oanUsuario, tbtIBSUF, tanPadrao, 35, 0, 1.40,
    EncodeDate(2027, 1, 1), EncodeDate(2027, 12, 31), saAtivo, False, dataRevisao);
  SemearRegistro('mun-pad-usr', oanUsuario, tbtIBSMun, tanPadrao, 35, 3550308, 2.40,
    EncodeDate(2027, 1, 1), EncodeDate(2027, 12, 31), saAtivo, False, dataRevisao);

  resultado := FService.Obter(AliquotasNominaisConsultaInput.Create(
    dataOp, 'SP', 3550308, '000', 0, dataRevisao));
  Assert.AreEqual(Currency(9.50), resultado.Cbs.Value);
  Assert.AreEqual(Currency(1.40), resultado.IbsEstadual.Value);
  Assert.AreEqual(Currency(2.40), resultado.IbsMunicipal.Value);
end;

procedure TTestAliquotasNominaisService.DeveDesempatarMesmaPrecedenciaPorInicioVigenciaMaisRecenteEMaiorId;
var
  dataOp: TDateTime;
  resultado: AliquotasNominaisInput;
begin
  dataOp := EncodeDate(2027, 6, 15);

  SemearRegistro('cbs-a', oanApi, tbtCBS, tanReferencia, 0, 0, 8.10,
    EncodeDate(2027, 1, 1));
  SemearRegistro('cbs-b', oanApi, tbtCBS, tanReferencia, 0, 0, 8.20,
    EncodeDate(2027, 3, 1));

  SemearRegistro('uf-id-1', oanApi, tbtIBSUF, tanPadrao, 35, 0, 1.11,
    EncodeDate(2027, 1, 1));
  SemearRegistro('uf-id-2', oanApi, tbtIBSUF, tanPadrao, 35, 0, 1.22,
    EncodeDate(2027, 1, 1));

  SemearRegistro('mun-ref', oanApi, tbtIBSMun, tanReferencia, 0, 0, 0.05,
    EncodeDate(2027, 1, 1));

  resultado := FService.Obter(AliquotasNominaisConsultaInput.Create(
    dataOp, 'SP', 3550308, '000'));

  Assert.AreEqual(Currency(8.20), resultado.Cbs.Value);
  Assert.AreEqual(Currency(1.22), resultado.IbsEstadual.Value);
  Assert.AreEqual(Currency(0.05), resultado.IbsMunicipal.Value);
end;

procedure TTestAliquotasNominaisService.DeveResolverAliquotasPadraoPorUfEMunicipioCompartilhandoCbsNacional;
var
  dataOp: TDateTime;
  resSp, resRj: AliquotasNominaisInput;
begin
  dataOp := EncodeDate(2027, 8, 1);

  SemearRegistro('cbs-nac', oanApi, tbtCBS, tanReferencia, 0, 0, 9.10,
    EncodeDate(2027, 1, 1));
  SemearRegistro('uf-sp', oanApi, tbtIBSUF, tanPadrao, 35, 0, 11.50,
    EncodeDate(2027, 1, 1));
  SemearRegistro('uf-rj', oanApi, tbtIBSUF, tanPadrao, 33, 0, 12.25,
    EncodeDate(2027, 1, 1));
  SemearRegistro('mun-sp', oanApi, tbtIBSMun, tanPadrao, 35, 3550308, 3.15,
    EncodeDate(2027, 1, 1));
  SemearRegistro('mun-rj', oanApi, tbtIBSMun, tanPadrao, 33, 3304557, 4.20,
    EncodeDate(2027, 1, 1));

  resSp := FService.Obter(AliquotasNominaisConsultaInput.Create(
    dataOp, 'SP', 3550308, '000'));
  resRj := FService.Obter(AliquotasNominaisConsultaInput.Create(
    dataOp, 'RJ', 3304557, '000'));

  Assert.AreEqual(Currency(9.10), resSp.Cbs.Value);
  Assert.AreEqual(Currency(11.50), resSp.IbsEstadual.Value);
  Assert.AreEqual(Currency(3.15), resSp.IbsMunicipal.Value);

  Assert.AreEqual(Currency(9.10), resRj.Cbs.Value);
  Assert.AreEqual(Currency(12.25), resRj.IbsEstadual.Value);
  Assert.AreEqual(Currency(4.20), resRj.IbsMunicipal.Value);
end;

procedure TTestAliquotasNominaisService.DeveDerivarCodigoUfDoMunicipioQuandoUfNaoForInformada;
var
  resultado: AliquotasNominaisInput;
begin
  SemearRegistro('cbs-nac', oanApi, tbtCBS, tanReferencia, 0, 0, 10.40,
    EncodeDate(2027, 1, 1));
  SemearRegistro('uf-sp', oanApi, tbtIBSUF, tanPadrao, 35, 0, 11.00,
    EncodeDate(2027, 1, 1));
  SemearRegistro('mun-sp', oanApi, tbtIBSMun, tanPadrao, 35, 3550308, 2.50,
    EncodeDate(2027, 1, 1));

  resultado := FService.Obter(AliquotasNominaisConsultaInput.Create(
    EncodeDate(2027, 5, 1), '', 3550308, '000'));

  Assert.AreEqual(35, FRepo.UltimoCodigoUfVigentes);
  Assert.AreEqual(Currency(11.00), resultado.IbsEstadual.Value);
  Assert.AreEqual(Currency(2.50), resultado.IbsMunicipal.Value);
end;

procedure TTestAliquotasNominaisService.DeveRespeitarAliquotaExplicitaZeroSemCairParaFallback;
var
  resultado: AliquotasNominaisInput;
begin
  SemearRegistro('cbs-zero', oanApi, tbtCBS, tanReferencia, 0, 0, 0,
    EncodeDate(2027, 1, 1));
  SemearRegistro('uf-zero', oanApi, tbtIBSUF, tanPadrao, 35, 0, 0,
    EncodeDate(2027, 1, 1));
  SemearRegistro('mun-zero', oanApi, tbtIBSMun, tanPadrao, 35, 3550308, 0,
    EncodeDate(2027, 1, 1));

  resultado := FService.Obter(AliquotasNominaisConsultaInput.Create(
    EncodeDate(2027, 5, 1), 'SP', 3550308, '000'));

  Assert.IsTrue(resultado.Cbs.HasValue);
  Assert.AreEqual(Currency(0), resultado.Cbs.Value);
  Assert.IsTrue(resultado.IbsEstadual.HasValue);
  Assert.AreEqual(Currency(0), resultado.IbsEstadual.Value);
  Assert.IsTrue(resultado.IbsMunicipal.HasValue);
  Assert.AreEqual(Currency(0), resultado.IbsMunicipal.Value);
end;

procedure TTestAliquotasNominaisService.DeveBloquearQuandoAliquotaVencedoraDoUsuarioTemRevisaoPendente;
var
  dataOp: TDateTime;
  mensagem: string;
begin
  dataOp := EncodeDate(2027, 6, 15);
  SemearRegistro('uf-pad-api', oanApi, tbtIBSUF, tanPadrao, 35, 0, 1.30,
    EncodeDate(2027, 1, 1));
  SemearRegistro('uf-pad-usr', oanUsuario, tbtIBSUF, tanPadrao, 35, 0, 1.40,
    EncodeDate(2027, 1, 1), 0, saAtivo, True, dataOp);

  mensagem := '';
  try
    FService.Obter(AliquotasNominaisConsultaInput.Create(
      dataOp, 'SP', 3550308, '000', 0, dataOp));
    Assert.Fail('Era esperado bloqueio por revisão pendente na alíquota vencedora do usuário.');
  except
    on E: EValidacaoNegocio do
      mensagem := E.Message;
  end;

  Assert.IsTrue(Pos('IBS Estadual', mensagem) > 0, mensagem);
  Assert.IsTrue(Pos('SP', mensagem) > 0, mensagem);
  Assert.IsTrue(Pos('revis', LowerCase(mensagem)) > 0, mensagem);
  Assert.IsTrue(Pos('cadastro de alíquotas nominais', LowerCase(mensagem)) > 0, mensagem);
end;

procedure TTestAliquotasNominaisService.DeveBloquearQuandoAliquotaVencedoraDoUsuarioExcedeu90DiasSemRevisao;
var
  dataOp, dataAtualRevisao: TDateTime;
  mensagem: string;
begin
  dataOp := EncodeDate(2027, 6, 15);
  dataAtualRevisao := EncodeDate(2027, 6, 15);

  SemearRegistro('cbs-api', oanApi, tbtCBS, tanReferencia, 0, 0, 10.40,
    EncodeDate(2027, 1, 1));
  SemearRegistro('cbs-usr-exp', oanUsuario, tbtCBS, tanReferencia, 0, 0, 10.20,
    EncodeDate(2027, 1, 1), 0, saAtivo, False, dataAtualRevisao - 90);

  mensagem := '';
  try
    FService.Obter(AliquotasNominaisConsultaInput.Create(
      dataOp, 'SP', 3550308, '000', 0, dataAtualRevisao));
    Assert.Fail('Era esperado bloqueio por vencimento do prazo de 90 dias sem revisão.');
  except
    on E: EValidacaoNegocio do
      mensagem := E.Message;
  end;

  Assert.IsTrue(Pos('CBS', mensagem) > 0, mensagem);
  Assert.IsTrue(Pos('revis', LowerCase(mensagem)) > 0, mensagem);
  Assert.IsTrue(Pos('cadastro de alíquotas nominais', LowerCase(mensagem)) > 0, mensagem);
end;

procedure TTestAliquotasNominaisService.DevePermitirQuandoAliquotaVencedoraDoUsuarioFoiRevisadaHa89Dias;
var
  dataOp, dataAtualRevisao: TDateTime;
  resultado: AliquotasNominaisInput;
begin
  dataOp := EncodeDate(2027, 6, 15);
  dataAtualRevisao := EncodeDate(2027, 6, 15);

  SemearRegistro('cbs-usr-ok', oanUsuario, tbtCBS, tanReferencia, 0, 0, 10.20,
    EncodeDate(2027, 1, 1), 0, saAtivo, False, dataAtualRevisao - 89);

  resultado := FService.Obter(AliquotasNominaisConsultaInput.Create(
    dataOp, 'SP', 3550308, '000', 0, dataAtualRevisao));

  Assert.AreEqual(Currency(10.20), resultado.Cbs.Value);
  Assert.AreEqual(Currency(0.05), resultado.IbsEstadual.Value);
  Assert.AreEqual(Currency(0.05), resultado.IbsMunicipal.Value);
end;

procedure TTestAliquotasNominaisService.NaoDeveBloquearQuandoRegistroUsuarioPendentePerdeNaPrecedencia;
var
  dataOp, dataAtualRevisao: TDateTime;
  resultado: AliquotasNominaisInput;
begin
  dataOp := EncodeDate(2027, 6, 15);
  dataAtualRevisao := EncodeDate(2027, 6, 15);

  // Registro de Referência (Usuário) está pendente e vencido, mas Padrão (API) tem maior precedência
  SemearRegistro('uf-ref-usr-pend', oanUsuario, tbtIBSUF, tanReferencia, 0, 0, 0.99,
    EncodeDate(2027, 1, 1), 0, saAtivo, True, dataAtualRevisao - 120);
  SemearRegistro('uf-pad-api', oanApi, tbtIBSUF, tanPadrao, 35, 0, 1.50,
    EncodeDate(2027, 1, 1));

  // Registro de Referência (Usuário) vencido para IBS Mun, mas Padrão (Usuário) em dia vence
  SemearRegistro('mun-ref-usr-pend', oanUsuario, tbtIBSMun, tanReferencia, 0, 0, 0.88,
    EncodeDate(2027, 1, 1), 0, saAtivo, True, dataAtualRevisao - 120);
  SemearRegistro('mun-pad-usr-ok', oanUsuario, tbtIBSMun, tanPadrao, 35, 3550308, 2.50,
    EncodeDate(2027, 1, 1), 0, saAtivo, False, dataAtualRevisao - 10);

  resultado := FService.Obter(AliquotasNominaisConsultaInput.Create(
    dataOp, 'SP', 3550308, '000', 0, dataAtualRevisao));

  Assert.AreEqual(Currency(10.40), resultado.Cbs.Value);
  Assert.AreEqual(Currency(1.50), resultado.IbsEstadual.Value);
  Assert.AreEqual(Currency(2.50), resultado.IbsMunicipal.Value);
end;

procedure TTestAliquotasNominaisService.DeveUsarFallbackDeCodigoAteOsPrazosLimiteComBancoVazio;
var
  res2027, res2028: AliquotasNominaisInput;
begin
  res2027 := FService.Obter(AliquotasNominaisConsultaInput.Create(
    EncodeDate(2027, 12, 31), 'SP', 3550308, '000'));

  Assert.AreEqual(Currency(10.40), res2027.Cbs.Value);
  Assert.AreEqual(Currency(0.05), res2027.IbsEstadual.Value);
  Assert.AreEqual(Currency(0.05), res2027.IbsMunicipal.Value);
  Assert.AreEqual(Currency(0), res2027.ImpostoSeletivo.AdValorem.Value);
  Assert.AreEqual(Currency(0), res2027.ImpostoSeletivo.AdRem.Value);

  // Em 2028, cadastrando apenas a CBS no banco, IBS UF e IBS Mun seguem no fallback até 31/12/2028
  SemearRegistro('cbs-2028', oanApi, tbtCBS, tanReferencia, 0, 0, 10.60,
    EncodeDate(2028, 1, 1), EncodeDate(2028, 12, 31));

  res2028 := FService.Obter(AliquotasNominaisConsultaInput.Create(
    EncodeDate(2028, 12, 31), 'SP', 3550308, '000'));

  Assert.AreEqual(Currency(10.60), res2028.Cbs.Value);
  Assert.AreEqual(Currency(0.05), res2028.IbsEstadual.Value);
  Assert.AreEqual(Currency(0.05), res2028.IbsMunicipal.Value);
end;

procedure TTestAliquotasNominaisService.DeveBloquearAposPrazosLimiteDoFallbackQuandoBancoNaoPossuiRegistro;
var
  mensagemCbs, mensagemIbsUf, mensagemIbsMun: string;
begin
  // 2028-01-01 sem CBS cadastrada
  mensagemCbs := '';
  try
    FService.Obter(AliquotasNominaisConsultaInput.Create(
      EncodeDate(2028, 1, 1), 'SP', 3550308, '000'));
    Assert.Fail('Era esperado bloqueio para CBS sem registro em 01/01/2028.');
  except
    on E: EValidacaoNegocio do
      mensagemCbs := E.Message;
  end;
  Assert.IsTrue(Pos('CBS', mensagemCbs) > 0, mensagemCbs);
  Assert.IsTrue(Pos('01/01/2028', mensagemCbs) > 0, mensagemCbs);

  // 2029-01-01 com apenas CBS cadastrada -> bloqueia no IBS Estadual
  SemearRegistro('cbs-2029', oanApi, tbtCBS, tanReferencia, 0, 0, 8.80,
    EncodeDate(2029, 1, 1));

  mensagemIbsUf := '';
  try
    FService.Obter(AliquotasNominaisConsultaInput.Create(
      EncodeDate(2029, 1, 1), 'SP', 3550308, '000'));
    Assert.Fail('Era esperado bloqueio para IBS Estadual sem registro em 01/01/2029.');
  except
    on E: EValidacaoNegocio do
      mensagemIbsUf := E.Message;
  end;
  Assert.IsTrue(Pos('IBS Estadual', mensagemIbsUf) > 0, mensagemIbsUf);
  Assert.IsTrue(Pos('SP', mensagemIbsUf) > 0, mensagemIbsUf);
  Assert.IsTrue(Pos('01/01/2029', mensagemIbsUf) > 0, mensagemIbsUf);

  // Com IBS Estadual cadastrado em 2029 -> bloqueia no IBS Municipal
  SemearRegistro('uf-2029', oanApi, tbtIBSUF, tanReferencia, 0, 0, 1.80,
    EncodeDate(2029, 1, 1));

  mensagemIbsMun := '';
  try
    FService.Obter(AliquotasNominaisConsultaInput.Create(
      EncodeDate(2029, 1, 1), 'SP', 3550308, '000'));
    Assert.Fail('Era esperado bloqueio para IBS Municipal sem registro em 01/01/2029.');
  except
    on E: EValidacaoNegocio do
      mensagemIbsMun := E.Message;
  end;
  Assert.IsTrue(Pos('IBS Municipal', mensagemIbsMun) > 0, mensagemIbsMun);
  Assert.IsTrue(Pos('3550308', mensagemIbsMun) > 0, mensagemIbsMun);
  Assert.IsTrue(Pos('01/01/2029', mensagemIbsMun) > 0, mensagemIbsMun);
end;

procedure TTestAliquotasNominaisService.DeveIgnorarRegistrosInativosEForaDeVigencia;
var
  resultado: AliquotasNominaisInput;
begin
  SemearRegistro('cbs-inativo', oanApi, tbtCBS, tanReferencia, 0, 0, 9.99,
    EncodeDate(2027, 1, 1), 0, saLixeira);
  SemearRegistro('uf-expirado', oanApi, tbtIBSUF, tanPadrao, 35, 0, 9.99,
    EncodeDate(2027, 1, 1), EncodeDate(2027, 5, 31));
  SemearRegistro('mun-futuro', oanApi, tbtIBSMun, tanPadrao, 35, 3550308, 9.99,
    EncodeDate(2027, 7, 1));

  resultado := FService.Obter(AliquotasNominaisConsultaInput.Create(
    EncodeDate(2027, 6, 15), 'SP', 3550308, '000'));

  Assert.AreEqual(Currency(10.40), resultado.Cbs.Value);
  Assert.AreEqual(Currency(0.05), resultado.IbsEstadual.Value);
  Assert.AreEqual(Currency(0.05), resultado.IbsMunicipal.Value);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestAliquotasNominaisService);

end.
