unit Test_ObterLinhaAliquotasSimplesUseCase;

interface

uses
  DUnitX.TestFramework,
  BooleanNullableUnit,
  BcdNullableUnit,
  BcdTestSupportUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit,
  EmpresaEtdUnit,
  AliquotasSimplesTypesUnit,
  AliquotasEfetivasSimplesEtdUnit,
  LinhaAliquotasSimplesModelUnit,
  ResolverRegimeSimplesUseCaseUnit,
  ObterLinhaAliquotasSimplesUseCaseUnit,
  StubEmpresasRepositoryUnit,
  StubRegimesSimplesRepositoryUnit,
  StubAliquotasEfetivasSimplesRepositoryUnit;

type
  [TestFixture]
  TTestObterLinhaAliquotasSimplesUseCase = class
  private
    FRegimesRepo: TRegimesSimplesRepositoryStub;
    FEmpresasRepo: TEmpresasRepositoryStub;
    FAliquotasRepo: TAliquotasEfetivasSimplesRepositoryStub;
    FResolver: IResolverRegimeSimplesUseCase;
    FUseCase: IObterLinhaAliquotasSimplesUseCase;
    procedure AdicionarEmpresa(AId: Integer; const AIdentificacao: string);
    procedure SemearRegime(const AId: string; AEmpresaId: Integer; AInicio: TDate; AFim: TDateTime;
      ARegime: RegimeApuracaoSimples);
    procedure SemearAliquota(const AId: string; AEmpresaId: Integer; const APeriodo: string);
    function Obter(AEmpresaId: Integer; ADataFiscal: TDate): LinhaAliquotasSimplesModel;
    function ObterComApuracao(AEmpresaId: Integer; ADataFiscal: TDate;
      AApuracao: RegimeApuracaoSimples): LinhaAliquotasSimplesModel;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveRetornarEncontradaComValoresExatos;

    [Test]
    procedure DevePreservarZeroEAusente;

    [Test]
    procedure DeveRetornarAusenteQuandoNaoHaLinhaNoPeriodo;

    [Test]
    procedure DeveRetornarNaoSeAplicaQuandoRegimeDesligado;

    [Test]
    procedure DeveRetornarNaoSeAplicaQuandoRegimeE3;

    [Test]
    procedure DeveRetornarErroQuandoRegimeTemSobreposicao;

    [Test]
    procedure DeveDerivarImpedimentoSublimiteSomenteNoRegime2;

    [Test]
    procedure DeveInformarAnexosComAlgumValor;

    [Test]
    procedure DevePreservarFatorRTriEstado;

    [Test]
    procedure DeveGerarAvisoQuandoIbsComRegime2;

    [Test]
    procedure NaoDeveGerarAvisoQuandoRegime1;

    [Test]
    procedure DeveDerivarPeriodoDaDataFiscalNasViradasDeMes;

    [Test]
    procedure DevePropagarFalhaTecnicaDaListagemDeRegimes;

    [Test]
    procedure DeveConsultarSomenteAEmpresaInformada;

    [Test]
    procedure DeveCopiarAliquotasComCincoCasasParaOModelo;

    [Test]
    procedure DeveBuscarLinhaComApuracaoResolvidaSemRegimeVigente;

    [Test]
    procedure DeveRetornarAusenteComApuracaoResolvida;

    [Test]
    procedure DeveGerarAvisoComApuracaoResolvida;
  end;

implementation

uses
  SysUtils;

const
  EMPRESA_ALFA = 1;
  EMPRESA_BETA = 2;

{ TTestObterLinhaAliquotasSimplesUseCase }

procedure TTestObterLinhaAliquotasSimplesUseCase.Setup;
begin
  FRegimesRepo := TRegimesSimplesRepositoryStub.Create;
  FEmpresasRepo := TEmpresasRepositoryStub.Create;
  FAliquotasRepo := TAliquotasEfetivasSimplesRepositoryStub.Create;
  FResolver := ResolverRegimeSimplesUseCase.Create(FRegimesRepo, FEmpresasRepo);
  FUseCase := ObterLinhaAliquotasSimplesUseCase.Create(FAliquotasRepo, FResolver);
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.TearDown;
begin
  FUseCase := nil;
  FResolver := nil;
  FAliquotasRepo.Free;
  FEmpresasRepo.Free;
  FRegimesRepo.Free;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.AdicionarEmpresa(AId: Integer;
  const AIdentificacao: string);
var
  empresa: EmpresaEtd;
begin
  empresa := EmpresaEtd.Create(AId, '', '', '', AIdentificacao, '', '', '', '', '', '', '', '',
    '', 0, '', '');
  try
    FEmpresasRepo.Adicionar(empresa);
  finally
    empresa.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.SemearRegime(const AId: string;
  AEmpresaId: Integer; AInicio: TDate; AFim: TDateTime; ARegime: RegimeApuracaoSimples);
var
  vigencia: RegimeSimplesEtd;
begin
  vigencia := NovaVigenciaDeTeste(AId, AEmpresaId, AInicio, AFim, ARegime);
  try
    FRegimesRepo.Semear(vigencia);
  finally
    vigencia.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.SemearAliquota(const AId: string;
  AEmpresaId: Integer; const APeriodo: string);
var
  aliquotas: AliquotasEfetivasSimplesEtd;
begin
  aliquotas := NovaAliquotaDeTeste(AId, AEmpresaId, APeriodo);
  try
    FAliquotasRepo.Semear(aliquotas);
  finally
    aliquotas.Free();
  end;
end;

function TTestObterLinhaAliquotasSimplesUseCase.Obter(AEmpresaId: Integer;
  ADataFiscal: TDate): LinhaAliquotasSimplesModel;
begin
  Result := FUseCase.Executar(AEmpresaId, ADataFiscal);
end;

function TTestObterLinhaAliquotasSimplesUseCase.ObterComApuracao(
  AEmpresaId: Integer; ADataFiscal: TDate;
  AApuracao: RegimeApuracaoSimples): LinhaAliquotasSimplesModel;
begin
  Result := FUseCase.ExecutarComApuracao(AEmpresaId, ADataFiscal, AApuracao);
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveRetornarEncontradaComValoresExatos;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  model: LinhaAliquotasSimplesModel;
begin
  SemearRegime('R1', EMPRESA_ALFA, DataDeTeste(2025, 1, 1), SEM_FIM, rasIbsCbsNoDAS);
  SemearAliquota('L1', EMPRESA_ALFA, '202701');
  aliquotas := FAliquotasRepo.Armazenada('L1');
  aliquotas.FatorR := BooleanNullable.Create(True);
  aliquotas.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('0.0001'),
    BcdNullableDe('999.9999'));

  model := Obter(EMPRESA_ALFA, DataDeTeste(2027, 1, 15));
  try
    Assert.IsTrue(model.Situacao = slaEncontrada);
    Assert.AreEqual('202701', model.Periodo);
    Assert.IsTrue(model.FatorR.Value);
    Assert.IsFalse(model.ImpedimentoSublimite);
    Assert.IsTrue(model.AnexoI.PCBS.IsEqualTo(BcdNullableDe('0.0001')));
    Assert.IsTrue(model.AnexoI.PIBS.IsEqualTo(BcdNullableDe('999.9999')));
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DevePreservarZeroEAusente;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  model: LinhaAliquotasSimplesModel;
begin
  SemearRegime('R1', EMPRESA_ALFA, DataDeTeste(2025, 1, 1), SEM_FIM, rasIbsCbsNoDAS);
  SemearAliquota('L1', EMPRESA_ALFA, '202701');
  aliquotas := FAliquotasRepo.Armazenada('L1');
  aliquotas.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('0'),
    BcdNullable.NullInstance());

  model := Obter(EMPRESA_ALFA, DataDeTeste(2027, 1, 15));
  try
    Assert.IsTrue(model.AnexoI.PCBS.HasValue);
    Assert.IsTrue(model.AnexoI.PCBS.IsEqualTo(BcdNullableDe('0')));
    Assert.IsFalse(model.AnexoI.PIBS.HasValue);
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveRetornarAusenteQuandoNaoHaLinhaNoPeriodo;
var
  model: LinhaAliquotasSimplesModel;
begin
  SemearRegime('R1', EMPRESA_ALFA, DataDeTeste(2025, 1, 1), SEM_FIM, rasIbsCbsNoDAS);

  model := Obter(EMPRESA_ALFA, DataDeTeste(2027, 2, 10));
  try
    Assert.IsTrue(model.Situacao = slaAusente);
    Assert.AreEqual('202702', model.Periodo);
    Assert.IsTrue(Pos('02/2027', model.Mensagem) > 0, model.Mensagem);
    Assert.IsTrue(Pos('Empresa c', model.Mensagem) = 1, model.Mensagem);
    Assert.AreEqual(1, FAliquotasRepo.ObterPorPeriodoChamadas);
    Assert.AreEqual(EMPRESA_ALFA, FAliquotasRepo.UltimaEmpresaObtida);
    Assert.AreEqual('202702', FAliquotasRepo.UltimoPeriodoObtido);
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveRetornarNaoSeAplicaQuandoRegimeDesligado;
var
  model: LinhaAliquotasSimplesModel;
begin
  AdicionarEmpresa(EMPRESA_ALFA, 'ALFA MATRIZ');

  model := Obter(EMPRESA_ALFA, DataDeTeste(2027, 1, 15));
  try
    Assert.IsTrue(model.Situacao = slaNaoSeAplica);
    Assert.IsTrue(Pos('ALFA MATRIZ', model.Mensagem) > 0, model.Mensagem);
    Assert.IsTrue(Pos('não há regime', model.Mensagem) > 0, model.Mensagem);
    Assert.AreEqual(0, FAliquotasRepo.ObterPorPeriodoChamadas);
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveRetornarNaoSeAplicaQuandoRegimeE3;
var
  model: LinhaAliquotasSimplesModel;
begin
  SemearRegime('R1', EMPRESA_ALFA, DataDeTeste(2025, 1, 1), SEM_FIM, rasAmbosRegulares);

  model := Obter(EMPRESA_ALFA, DataDeTeste(2027, 1, 15));
  try
    Assert.IsTrue(model.Situacao = slaNaoSeAplica);
    Assert.IsTrue(model.Regime = rasAmbosRegulares);
    Assert.IsTrue(Pos('não se aplica', model.Mensagem) > 0, model.Mensagem);
    Assert.AreEqual(0, FAliquotasRepo.ObterPorPeriodoChamadas);
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveRetornarErroQuandoRegimeTemSobreposicao;
var
  model: LinhaAliquotasSimplesModel;
begin
  SemearRegime('R1', EMPRESA_ALFA, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31), rasIbsCbsNoDAS);
  SemearRegime('R2', EMPRESA_ALFA, DataDeTeste(2027, 6, 1), SEM_FIM, rasAmbosRegulares);

  model := Obter(EMPRESA_ALFA, DataDeTeste(2027, 7, 1));
  try
    Assert.IsTrue(model.Situacao = slaErro);
    Assert.IsTrue(Pos('mais de um regime', model.Mensagem) > 0, model.Mensagem);
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveDerivarImpedimentoSublimiteSomenteNoRegime2;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  model: LinhaAliquotasSimplesModel;
begin
  SemearRegime('R1', EMPRESA_ALFA, DataDeTeste(2025, 1, 1), SEM_FIM, rasCbsNoDASIbsRegular);
  SemearAliquota('L1', EMPRESA_ALFA, '202701');
  aliquotas := FAliquotasRepo.Armazenada('L1');
  aliquotas.AnexoI := ParAliquotasSimples.Create(BcdNullable.NullInstance(),
    BcdNullableDe('1'));

  model := Obter(EMPRESA_ALFA, DataDeTeste(2027, 1, 15));
  try
    Assert.IsTrue(model.Situacao = slaEncontrada);
    Assert.IsTrue(model.Regime = rasCbsNoDASIbsRegular);
    Assert.IsTrue(model.ImpedimentoSublimite);
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveInformarAnexosComAlgumValor;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  model: LinhaAliquotasSimplesModel;
begin
  SemearRegime('R1', EMPRESA_ALFA, DataDeTeste(2025, 1, 1), SEM_FIM, rasIbsCbsNoDAS);
  SemearAliquota('L1', EMPRESA_ALFA, '202701');
  aliquotas := FAliquotasRepo.Armazenada('L1');
  aliquotas.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('1'),
    BcdNullable.NullInstance());
  aliquotas.AnexoIII := ParAliquotasSimples.Create(BcdNullable.NullInstance(),
    BcdNullableDe('2'));
  aliquotas.AnexoVSemRedistribuicao := ParAliquotasSimples.Create(BcdNullableDe('3'),
    BcdNullable.NullInstance());

  model := Obter(EMPRESA_ALFA, DataDeTeste(2027, 1, 15));
  try
    Assert.IsTrue(model.Situacao = slaEncontrada);
    Assert.AreEqual(2, Length(model.AnexosInformados));
    Assert.AreEqual('AnexoI', model.AnexosInformados[0]);
    Assert.AreEqual('AnexoIII', model.AnexosInformados[1]);
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DevePreservarFatorRTriEstado;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  model: LinhaAliquotasSimplesModel;
begin
  SemearRegime('R1', EMPRESA_ALFA, DataDeTeste(2025, 1, 1), SEM_FIM, rasIbsCbsNoDAS);
  SemearAliquota('L1', EMPRESA_ALFA, '202601');
  SemearAliquota('L2', EMPRESA_ALFA, '202602');
  SemearAliquota('L3', EMPRESA_ALFA, '202603');

  aliquotas := FAliquotasRepo.Armazenada('L2');
  aliquotas.FatorR := BooleanNullable.Create(True);
  aliquotas := FAliquotasRepo.Armazenada('L3');
  aliquotas.FatorR := BooleanNullable.Create(False);

  model := Obter(EMPRESA_ALFA, DataDeTeste(2026, 1, 15));
  try
    Assert.IsTrue(model.FatorR.IsNull);
  finally
    model.Free();
  end;

  model := Obter(EMPRESA_ALFA, DataDeTeste(2026, 2, 15));
  try
    Assert.IsTrue(model.FatorR.Value);
  finally
    model.Free();
  end;

  model := Obter(EMPRESA_ALFA, DataDeTeste(2026, 3, 15));
  try
    Assert.IsFalse(model.FatorR.IsNull);
    Assert.IsFalse(model.FatorR.Value);
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveGerarAvisoQuandoIbsComRegime2;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  model: LinhaAliquotasSimplesModel;
begin
  SemearRegime('R1', EMPRESA_ALFA, DataDeTeste(2025, 1, 1), SEM_FIM, rasCbsNoDASIbsRegular);
  SemearAliquota('L1', EMPRESA_ALFA, '202701');
  aliquotas := FAliquotasRepo.Armazenada('L1');
  aliquotas.AnexoII := ParAliquotasSimples.Create(BcdNullable.NullInstance(),
    BcdNullableDe('2'));

  model := Obter(EMPRESA_ALFA, DataDeTeste(2027, 1, 15));
  try
    Assert.IsTrue(model.Situacao = slaEncontrada);
    Assert.AreEqual(1, Length(model.Avisos));
    Assert.IsTrue(Pos('IBS', model.Avisos[0]) > 0, model.Avisos[0]);
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.NaoDeveGerarAvisoQuandoRegime1;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  model: LinhaAliquotasSimplesModel;
begin
  SemearRegime('R1', EMPRESA_ALFA, DataDeTeste(2025, 1, 1), SEM_FIM, rasIbsCbsNoDAS);
  SemearAliquota('L1', EMPRESA_ALFA, '202701');
  aliquotas := FAliquotasRepo.Armazenada('L1');
  aliquotas.AnexoII := ParAliquotasSimples.Create(BcdNullable.NullInstance(),
    BcdNullableDe('2'));

  model := Obter(EMPRESA_ALFA, DataDeTeste(2027, 1, 15));
  try
    Assert.AreEqual(0, Length(model.Avisos));
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveDerivarPeriodoDaDataFiscalNasViradasDeMes;
var
  model: LinhaAliquotasSimplesModel;
begin
  SemearRegime('R1', EMPRESA_ALFA, DataDeTeste(2025, 1, 1), SEM_FIM, rasIbsCbsNoDAS);
  SemearAliquota('L1', EMPRESA_ALFA, '202612');
  SemearAliquota('L2', EMPRESA_ALFA, '202701');

  model := Obter(EMPRESA_ALFA, DataDeTeste(2026, 12, 31));
  try
    Assert.IsTrue(model.Situacao = slaEncontrada);
    Assert.AreEqual('202612', model.Periodo);
  finally
    model.Free();
  end;

  model := Obter(EMPRESA_ALFA, DataDeTeste(2027, 1, 1));
  try
    Assert.IsTrue(model.Situacao = slaEncontrada);
    Assert.AreEqual('202701', model.Periodo);
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DevePropagarFalhaTecnicaDaListagemDeRegimes;
begin
  FRegimesRepo.FalharNaListagem := True;

  Assert.WillRaise(
    procedure
    begin
      Obter(EMPRESA_ALFA, DataDeTeste(2027, 1, 15)).Free;
    end,
    Exception
  );
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveConsultarSomenteAEmpresaInformada;
var
  model: LinhaAliquotasSimplesModel;
begin
  SemearRegime('R1', EMPRESA_ALFA, DataDeTeste(2025, 1, 1), SEM_FIM, rasIbsCbsNoDAS);

  model := Obter(EMPRESA_BETA, DataDeTeste(2027, 1, 15));
  try
    Assert.IsTrue(model.Situacao = slaNaoSeAplica);
    Assert.AreEqual(EMPRESA_BETA, FRegimesRepo.UltimaEmpresaListada);
    Assert.AreEqual(0, FAliquotasRepo.ObterPorPeriodoChamadas);
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveCopiarAliquotasComCincoCasasParaOModelo;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  model: LinhaAliquotasSimplesModel;
begin
  SemearRegime('R1', EMPRESA_ALFA, DataDeTeste(2025, 1, 1), SEM_FIM, rasIbsCbsNoDAS);
  SemearAliquota('L1', EMPRESA_ALFA, '202701');
  aliquotas := FAliquotasRepo.Armazenada('L1');
  aliquotas.AnexoI := ParAliquotasSimples.Create(BcdNullableDe('1.23456'),
    BcdNullableDe('0.00001'));

  model := Obter(EMPRESA_ALFA, DataDeTeste(2027, 1, 15));
  try
    Assert.IsTrue(model.Situacao = slaEncontrada);
    Assert.IsTrue(model.AnexoI.PCBS.IsEqualTo(BcdNullableDe('1.23456')));
    Assert.IsTrue(model.AnexoI.PIBS.IsEqualTo(BcdNullableDe('0.00001')));
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveBuscarLinhaComApuracaoResolvidaSemRegimeVigente;
var
  model: LinhaAliquotasSimplesModel;
begin
  SemearAliquota('L1', EMPRESA_ALFA, '202701');

  model := ObterComApuracao(EMPRESA_ALFA, DataDeTeste(2027, 1, 15),
    rasIbsCbsNoDAS);
  try
    Assert.IsTrue(model.Situacao = slaEncontrada);
    Assert.AreEqual('202701', model.Periodo);
    Assert.AreEqual(Ord(rasIbsCbsNoDAS), Ord(model.Regime));
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveRetornarAusenteComApuracaoResolvida;
var
  model: LinhaAliquotasSimplesModel;
begin
  model := ObterComApuracao(EMPRESA_ALFA, DataDeTeste(2027, 3, 15),
    rasCbsNoDASIbsRegular);
  try
    Assert.IsTrue(model.Situacao = slaAusente);
    Assert.AreEqual('202703', model.Periodo);
    Assert.AreEqual(Ord(rasCbsNoDASIbsRegular), Ord(model.Regime));
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveGerarAvisoComApuracaoResolvida;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  model: LinhaAliquotasSimplesModel;
begin
  SemearAliquota('L1', EMPRESA_ALFA, '202701');
  aliquotas := FAliquotasRepo.Armazenada('L1');
  aliquotas.AnexoII := ParAliquotasSimples.Create(BcdNullable.NullInstance(),
    BcdNullableDe('2'));

  model := ObterComApuracao(EMPRESA_ALFA, DataDeTeste(2027, 1, 15),
    rasCbsNoDASIbsRegular);
  try
    Assert.IsTrue(model.Situacao = slaEncontrada);
    Assert.AreEqual(1, Length(model.Avisos));
  finally
    model.Free();
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestObterLinhaAliquotasSimplesUseCase);

end.
