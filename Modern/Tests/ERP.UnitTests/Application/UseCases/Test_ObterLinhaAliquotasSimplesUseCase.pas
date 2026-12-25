unit Test_ObterLinhaAliquotasSimplesUseCase;

interface

uses
  DUnitX.TestFramework,
  BooleanNullableUnit,
  BcdNullableUnit,
  BcdTestSupportUnit,
  AliquotasSimplesTypesUnit,
  AliquotasEfetivasSimplesEtdUnit,
  LinhaAliquotasSimplesModelUnit,
  ObterLinhaAliquotasSimplesUseCaseUnit,
  StubRegimesSimplesRepositoryUnit,
  StubAliquotasEfetivasSimplesRepositoryUnit;

type
  [TestFixture]
  TTestObterLinhaAliquotasSimplesUseCase = class
  private
    FAliquotasRepo: TAliquotasEfetivasSimplesRepositoryStub;
    FUseCase: IObterLinhaAliquotasSimplesUseCase;
    procedure SemearAliquota(const AId: string; AEmpresaId: Integer; const APeriodo: string);
    function Obter(AEmpresaId: Integer; ADataFiscal: TDate): LinhaAliquotasSimplesModel;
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
    procedure DeveInformarAnexosComAlgumValor;

    [Test]
    procedure DevePreservarFatorRTriEstado;

    [Test]
    procedure DeveDerivarPeriodoDaDataFiscalNasViradasDeMes;

    [Test]
    procedure DevePropagarFalhaTecnicaDaConsultaDeAliquotas;

    [Test]
    procedure DeveConsultarSomenteAEmpresaInformada;

    [Test]
    procedure DeveCopiarAliquotasComCincoCasasParaOModelo;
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
  FAliquotasRepo := TAliquotasEfetivasSimplesRepositoryStub.Create;
  FUseCase := ObterLinhaAliquotasSimplesUseCase.Create(FAliquotasRepo);
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.TearDown;
begin
  FUseCase := nil;
  FAliquotasRepo.Free;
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

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveRetornarEncontradaComValoresExatos;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  model: LinhaAliquotasSimplesModel;
begin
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
  model := Obter(EMPRESA_ALFA, DataDeTeste(2027, 2, 10));
  try
    Assert.IsTrue(model.Situacao = slaAusente);
    Assert.AreEqual('202702', model.Periodo);
    Assert.AreEqual(1, FAliquotasRepo.ObterPorPeriodoChamadas);
    Assert.AreEqual(EMPRESA_ALFA, FAliquotasRepo.UltimaEmpresaObtida);
    Assert.AreEqual('202702', FAliquotasRepo.UltimoPeriodoObtido);
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveInformarAnexosComAlgumValor;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  model: LinhaAliquotasSimplesModel;
begin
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
    Assert.IsTrue(model.AnexoI.TemValor);
    Assert.IsFalse(model.AnexoII.TemValor);
    Assert.IsTrue(model.AnexoIII.TemValor);
    Assert.IsFalse(model.AnexoIIISemRedistribuicao.TemValor);
    Assert.IsFalse(model.AnexoIV.TemValor);
    Assert.IsFalse(model.AnexoIVSemRedistribuicao.TemValor);
    Assert.IsFalse(model.AnexoV.TemValor);
    Assert.IsTrue(model.AnexoVSemRedistribuicao.TemValor);
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DevePreservarFatorRTriEstado;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  model: LinhaAliquotasSimplesModel;
begin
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

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveDerivarPeriodoDaDataFiscalNasViradasDeMes;
var
  model: LinhaAliquotasSimplesModel;
begin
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

procedure TTestObterLinhaAliquotasSimplesUseCase.DevePropagarFalhaTecnicaDaConsultaDeAliquotas;
begin
  FAliquotasRepo.FalharNaObtencao := True;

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
  SemearAliquota('L1', EMPRESA_ALFA, '202701');

  model := Obter(EMPRESA_BETA, DataDeTeste(2027, 1, 15));
  try
    Assert.IsTrue(model.Situacao = slaAusente);
    Assert.AreEqual(1, FAliquotasRepo.ObterPorPeriodoChamadas);
    Assert.AreEqual(EMPRESA_BETA, FAliquotasRepo.UltimaEmpresaObtida);
  finally
    model.Free();
  end;
end;

procedure TTestObterLinhaAliquotasSimplesUseCase.DeveCopiarAliquotasComCincoCasasParaOModelo;
var
  aliquotas: AliquotasEfetivasSimplesEtd;
  model: LinhaAliquotasSimplesModel;
begin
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

initialization
  TDUnitX.RegisterTestFixture(TTestObterLinhaAliquotasSimplesUseCase);

end.
