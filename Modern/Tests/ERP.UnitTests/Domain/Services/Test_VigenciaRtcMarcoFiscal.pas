unit Test_VigenciaRtcMarcoFiscal;

interface

uses
  DUnitX.TestFramework,
  System.SysUtils,
  InicioVigenciaRtcUnit;

type
  [TestFixture]
  TTestVigenciaRtcMarcoFiscal = class
  private
    procedure RegistrarMarco(const AData: TDate);
  public
    [TearDown]
    procedure TearDown;

    [Test]
    procedure SemProvedorDeveUsarADataDaCalculadoraJava;

    [Test]
    procedure DeveFicarAntesDoInicioAteAVesperaDoMarco;

    [Test]
    procedure DeveCompararSomenteOAnoQuandoADataDoFatoGeradorEstaAusente;

    [Test]
    procedure DeveDescreverOMarcoPelaDataQuandoNaoForInicioDeAno;

    [Test]
    procedure InicioDaTributacaoSnEDoCustoRtcDevemSeguirOMarco;

    [Test]
    procedure AliquotasNominaisDe2027DevemSerIguaisAntesEDepoisDoMarco;

    [Test]
    procedure ProvedorPorResolverDeveLerAsChavesDoIbsCbsEDoImpostoSeletivo;

    [Test]
    procedure InicioDoImpostoSeletivoDeveSerIndependenteDoIbsCbs;
  end;

implementation

uses
  SituacaoSimplesDocumentoTypesUnit,
  CustoEntradaRtcTypesUnit,
  AliquotasNominaisInputUnit,
  AliquotasNominaisServiceUnit,
  IMarcoFiscalVigenciaResolverUnit,
  MarcoFiscalConstantsUnit,
  InicioVigenciaRtcResolverProviderUnit,
  DateAndTimeNullableUnit,
  SituacaoTributariaEtdUnit,
  FakeAliquotaNominalRepositoryUnit,
  StubSituacaoTributariaRepositoryUnit,
  FakeInicioVigenciaRtcProviderUnit,
  FakeMarcoFiscalVigenciaResolverUnit;

{ TTestVigenciaRtcMarcoFiscal }

procedure TTestVigenciaRtcMarcoFiscal.RegistrarMarco(const AData: TDate);
begin
  InicioVigenciaRtc.Registrar(TFakeInicioVigenciaRtcProvider.Create(AData));
end;

procedure TTestVigenciaRtcMarcoFiscal.TearDown;
begin
  InicioVigenciaRtc.Registrar(nil);
end;

procedure TTestVigenciaRtcMarcoFiscal.SemProvedorDeveUsarADataDaCalculadoraJava;
begin
  Assert.AreEqual('2027-01-01', FormatDateTime('yyyy-mm-dd', InicioVigenciaRtc.DataIbsCbs));
  Assert.AreEqual('2027', InicioVigenciaRtc.DescricaoIbsCbs);
  Assert.IsTrue(InicioVigenciaRtc.AntesDoInicioIbsCbs(EncodeDate(2026, 12, 31)));
  Assert.IsFalse(InicioVigenciaRtc.AntesDoInicioIbsCbs(EncodeDate(2027, 1, 1)));
  Assert.AreEqual('2027-01-01', FormatDateTime('yyyy-mm-dd', InicioVigenciaRtc.DataImpostoSeletivo));
  Assert.IsFalse(InicioVigenciaRtc.AntesDoInicioImpostoSeletivo(EncodeDate(2027, 1, 1)));
end;

procedure TTestVigenciaRtcMarcoFiscal.DeveFicarAntesDoInicioAteAVesperaDoMarco;
begin
  RegistrarMarco(EncodeDate(2027, 3, 1));

  Assert.IsTrue(InicioVigenciaRtc.AntesDoInicioIbsCbs(EncodeDate(2027, 1, 1)));
  Assert.IsTrue(InicioVigenciaRtc.AntesDoInicioIbsCbs(EncodeDate(2027, 2, 28) + EncodeTime(23, 59, 0, 0)));
  Assert.IsFalse(InicioVigenciaRtc.AntesDoInicioIbsCbs(EncodeDate(2027, 3, 1)));
  Assert.IsTrue(InicioVigenciaRtc.AntesDoInicioIbsCbsFatoGerador(2027, EncodeDate(2027, 2, 15)));
  Assert.IsFalse(InicioVigenciaRtc.AntesDoInicioIbsCbsFatoGerador(2027, EncodeDate(2027, 3, 15)));
end;

procedure TTestVigenciaRtcMarcoFiscal.DeveCompararSomenteOAnoQuandoADataDoFatoGeradorEstaAusente;
begin
  RegistrarMarco(EncodeDate(2027, 3, 1));

  Assert.IsTrue(InicioVigenciaRtc.AntesDoInicioIbsCbsFatoGerador(2026, 0));
  Assert.IsFalse(InicioVigenciaRtc.AntesDoInicioIbsCbsFatoGerador(2027, 0));
end;

procedure TTestVigenciaRtcMarcoFiscal.DeveDescreverOMarcoPelaDataQuandoNaoForInicioDeAno;
begin
  RegistrarMarco(EncodeDate(2027, 3, 1));

  Assert.AreEqual('01/03/2027', InicioVigenciaRtc.DescricaoIbsCbs);
end;

procedure TTestVigenciaRtcMarcoFiscal.InicioDaTributacaoSnEDoCustoRtcDevemSeguirOMarco;
begin
  RegistrarMarco(EncodeDate(2027, 3, 1));

  Assert.AreEqual('2027-03-01', FormatDateTime('yyyy-mm-dd', InicioTributacaoSnRtc));
  Assert.AreEqual('2027-03-01', FormatDateTime('yyyy-mm-dd', InicioCustoRtcEntradas));
end;

procedure TTestVigenciaRtcMarcoFiscal.AliquotasNominaisDe2027DevemSerIguaisAntesEDepoisDoMarco;
var
  Repo: TFakeAliquotaNominalRepository;
  CstRepo: TSituacaoTributariaRepositoryStub;
  Servico: IAliquotasNominaisService;
  Aliquotas: AliquotasNominaisInput;
begin
  RegistrarMarco(EncodeDate(2027, 3, 1));

  Repo := TFakeAliquotaNominalRepository.Create;
  CstRepo := TSituacaoTributariaRepositoryStub.Create;
  try
    CstRepo.SituacaoToReturn := SituacaoTributariaEtd.Create(
      1, '000', 'Tributacao integral', False, False, True, False, False, False, False,
      EncodeDate(2026, 1, 1), DateNullable.NullInstance());
    Servico := AliquotasNominaisService.Create(Repo, CstRepo);
    try
      Aliquotas := Servico.Obter(AliquotasNominaisConsultaInput.Create(
        EncodeDate(2026, 12, 31), 'SP', 3550308, '000'));
      Assert.IsFalse(Aliquotas.HasAnyValue);

      Aliquotas := Servico.Obter(AliquotasNominaisConsultaInput.Create(
        EncodeDate(2027, 1, 1), 'SP', 3550308, '000'));
      Assert.AreEqual(Currency(10.40), Aliquotas.Cbs.Value);
      Assert.AreEqual(Currency(0.05), Aliquotas.IbsEstadual.Value);
      Assert.AreEqual(Currency(0.05), Aliquotas.IbsMunicipal.Value);

      Aliquotas := Servico.Obter(AliquotasNominaisConsultaInput.Create(
        EncodeDate(2027, 2, 28), 'SP', 3550308, '000'));
      Assert.AreEqual(Currency(10.40), Aliquotas.Cbs.Value);

      Aliquotas := Servico.Obter(AliquotasNominaisConsultaInput.Create(
        EncodeDate(2027, 3, 1), 'SP', 3550308, '000'));
      Assert.AreEqual(Currency(10.40), Aliquotas.Cbs.Value);
      Assert.AreEqual(Currency(0.05), Aliquotas.IbsEstadual.Value);
      Assert.AreEqual(Currency(0.05), Aliquotas.IbsMunicipal.Value);
    finally
      Servico := nil;
    end;
  finally
    CstRepo.Free;
    Repo.Free;
  end;
end;

procedure TTestVigenciaRtcMarcoFiscal.ProvedorPorResolverDeveLerAsChavesDoIbsCbsEDoImpostoSeletivo;
var
  Resolver: TFakeMarcoFiscalVigenciaResolver;
  ResolverIntf: IMarcoFiscalVigenciaResolver;
  Provedor: IInicioVigenciaRtcProvider;
begin
  Resolver := TFakeMarcoFiscalVigenciaResolver.Create;
  ResolverIntf := Resolver;
  Resolver.ConfigurarDataMarco(EncodeDate(2027, 3, 1));
  Provedor := InicioVigenciaRtcResolverProvider.Create(ResolverIntf);

  Assert.AreEqual('2027-03-01', FormatDateTime('yyyy-mm-dd', Provedor.ObterIbsCbs));
  Assert.AreEqual(CHAVE_RTC_IBSCBS_VIGENCIA, Resolver.UltimaChave);

  Assert.AreEqual('2027-03-01', FormatDateTime('yyyy-mm-dd', Provedor.ObterImpostoSeletivo));
  Assert.AreEqual(CHAVE_RTC_IS_VIGENCIA, Resolver.UltimaChave);
end;

procedure TTestVigenciaRtcMarcoFiscal.InicioDoImpostoSeletivoDeveSerIndependenteDoIbsCbs;
begin
  InicioVigenciaRtc.Registrar(TFakeInicioVigenciaRtcProvider.Create(EncodeDate(2027, 3, 1), EncodeDate(2027, 7, 1)));

  Assert.IsFalse(InicioVigenciaRtc.AntesDoInicioIbsCbs(EncodeDate(2027, 3, 1)));
  Assert.IsTrue(InicioVigenciaRtc.AntesDoInicioImpostoSeletivo(EncodeDate(2027, 6, 30)));
  Assert.IsFalse(InicioVigenciaRtc.AntesDoInicioImpostoSeletivo(EncodeDate(2027, 7, 1)));
  Assert.AreEqual('2027-07-01', FormatDateTime('yyyy-mm-dd', InicioVigenciaRtc.DataImpostoSeletivo));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestVigenciaRtcMarcoFiscal);

end.
