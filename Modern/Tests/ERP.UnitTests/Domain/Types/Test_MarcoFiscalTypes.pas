unit Test_MarcoFiscalTypes;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  DateUtils,
  MarcoFiscalTypesUnit;

type
  [TestFixture]
  TTestMarcoFiscalTypes = class
  public
    [Test]
    procedure DeveMapearAmbienteDeProducao;

    [Test]
    procedure DeveMapearAmbienteDeHomologacao;

    [Test]
    procedure DeveCriarChaveAparandoEspacos;

    [Test]
    procedure DeveAceitarRelogioNosLimites;

    [Test]
    procedure DeveRejeitarRelogioForaDaFaixa;

    [Test]
    procedure DeveExporResultadoDeGravacao;
  end;

implementation

uses
  MarcoFiscalConstantsUnit;

procedure TTestMarcoFiscalTypes.DeveMapearAmbienteDeProducao;
begin
  Assert.IsTrue(AmbienteExecucao.DeProducao(True).Tipo = aeProducao);
  Assert.IsTrue(AmbienteExecucao.Producao.Tipo = aeProducao);
end;

procedure TTestMarcoFiscalTypes.DeveMapearAmbienteDeHomologacao;
begin
  Assert.IsTrue(AmbienteExecucao.DeProducao(False).Tipo = aeHomologacao);
  Assert.IsTrue(AmbienteExecucao.Homologacao.Tipo = aeHomologacao);
end;

procedure TTestMarcoFiscalTypes.DeveCriarChaveAparandoEspacos;
var
  Chave: ChaveMarcoFiscal;
begin
  Chave := ChaveMarcoFiscal.Create('  NFSE.NT009.CINDOP  ');
  Assert.AreEqual('NFSE.NT009.CINDOP', Chave.Valor);
  Assert.IsFalse(Chave.IsEmpty);
  Assert.IsTrue(ChaveMarcoFiscal.Create('   ').IsEmpty);
end;

procedure TTestMarcoFiscalTypes.DeveAceitarRelogioNosLimites;
begin
  Assert.IsTrue(RelogioLogico.Create(0).Valor = 0);
  Assert.IsTrue(RelogioLogico.Create(1).Valor = 1);
  Assert.IsTrue(RelogioLogico.Create(32767).Valor = 32767);
  Assert.IsTrue(RelogioLogico.Create(32767).Valor = MARCO_FISCAL_RELOGIO_MAX);
end;

procedure TTestMarcoFiscalTypes.DeveRejeitarRelogioForaDaFaixa;
begin
  Assert.WillRaise(
    procedure
    begin
      RelogioLogico.Create(-1);
    end,
    ERangeError
  );

  Assert.WillRaise(
    procedure
    begin
      RelogioLogico.Create(32768);
    end,
    ERangeError
  );
end;

procedure TTestMarcoFiscalTypes.DeveExporResultadoDeGravacao;
var
  Resultado: TResultadoSalvarMarcoFiscal;
begin
  Resultado := TResultadoSalvarMarcoFiscal.Aplicada(42, 10,
    EncodeDate(2026, 1, 1), EncodeDate(2026, 2, 1));

  Assert.IsTrue(Resultado.Aplicado);
  Assert.IsTrue(Resultado.RelogioEfetivo = 42);
  Assert.IsTrue(Resultado.RelogioAnterior = 10);
  Assert.AreEqual(EncodeDate(2026, 1, 1), Resultado.VigenciaProducaoAnterior);
  Assert.AreEqual(EncodeDate(2026, 2, 1), Resultado.VigenciaHomologacaoAnterior);
  Assert.AreEqual('', Resultado.MotivoIgnorado);

  Resultado := TResultadoSalvarMarcoFiscal.Ignorada(10, 10,
    EncodeDate(2026, 1, 1), EncodeDate(2026, 2, 1), 'relogio_menor_ou_igual');

  Assert.IsFalse(Resultado.Aplicado);
  Assert.AreEqual('relogio_menor_ou_igual', Resultado.MotivoIgnorado);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestMarcoFiscalTypes);

end.
