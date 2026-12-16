unit Test_ObterAtividadeSimplesEmitenteUseCase;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  StringNullableUnit,
  DateAndTimeNullableUnit,
  CurrencyNullableUnit,
  IntegerNullableUnit,
  DFeTypesUnit,
  TipoComunsUnit,
  MarcoFiscalTypesUnit,
  StatusRegistroEnumUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit,
  RegraFiscalIbsCbsEtdUnit,
  OperacaoFiscalIbsCbsEtdUnit,
  OperacaoFiscalCondicaoEtdUnit,
  ResolverRegimeSimplesUseCaseUnit,
  ResolverRegimeDocumentoUseCaseUnit,
  ResolverRegraFiscalIbsCbsTypesUnit,
  ResolverRegraFiscalIbsCbsUseCaseUnit,
  ResolverRegraFiscalIbsCbsServiceUnit,
  ObterAtividadeSimplesEmitenteUseCaseUnit,
  StubRegimesSimplesRepositoryUnit,
  StubEmpresasRepositoryUnit,
  StubOperacoesFiscaisIbsCbsRepositoryUnit,
  StubRegrasFiscaisIbsCbsRepositoryUnit,
  FakeMarcoFiscalVigenciaResolverUnit;

type
  [TestFixture]
  TTestObterAtividadeSimplesEmitenteUseCase = class
  private
    FRegimesRepo: TRegimesSimplesRepositoryStub;
    FEmpresasRepo: TEmpresasRepositoryStub;
    FOperacoesRepo: TOperacoesFiscaisIbsCbsRepositoryStub;
    FRegrasRepo: TRegrasFiscaisIbsCbsRepositoryStub;
    FMarco: TFakeMarcoFiscalVigenciaResolver;
    FUseCase: IObterAtividadeSimplesEmitenteUseCase;
    procedure SemearRegime(ARegime: RegimeApuracaoSimples);
    procedure SemearOperacao(const ACAtivSN: StringNullable);
    function Executar(ACrt: Integer; AData: TDate;
      const AOperacaoInternaId: string = 'OPINT-1'): StringNullable;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveObterAtividadeDaOperacaoNoSimples;
    [Test]
    procedure DeveRetornarNuloSemOperacaoInterna;
    [Test]
    procedure DeveRetornarNuloQuandoAOperacaoNaoTemAtividade;
    [Test]
    procedure DeveRetornarNuloQuandoARegraNaoEDeterminada;
    [Test]
    procedure DeveRetornarNuloSemRtc;
    [Test]
    procedure DeveRetornarNuloNoRegimeNormalSemTp;
    [Test]
    procedure DeveRetornarNuloParaCrt4;
  end;

implementation

procedure TTestObterAtividadeSimplesEmitenteUseCase.Setup;
begin
  FRegimesRepo := TRegimesSimplesRepositoryStub.Create;
  FEmpresasRepo := TEmpresasRepositoryStub.Create;
  FOperacoesRepo := TOperacoesFiscaisIbsCbsRepositoryStub.Create;
  FRegrasRepo := TRegrasFiscaisIbsCbsRepositoryStub.Create;
  FMarco := TFakeMarcoFiscalVigenciaResolver.Create;
  FMarco.ConfigurarAtivacao(True);

  FRegrasRepo.AdicionarRegra(RegraFiscalIbsCbsEtd.Create(
    'REGRA-1', 'Regra 1', '000001',
    CurrencyNullable.Create(0), CurrencyNullable.Create(0),
    CurrencyNullable.Create(0), IntegerNullable.Create(0),
    EncodeDate(2024, 1, 1), DateNullable.NullInstance(),
    EncodeDate(2024, 1, 1), EncodeDate(2024, 1, 1), saAtivo,
    StringNullable.NullInstance(), StringNullable.NullInstance(), nil));

  FUseCase := ObterAtividadeSimplesEmitenteUseCase.Create(
    ResolverRegimeDocumentoUseCase.Create(
      ResolverRegimeSimplesUseCase.Create(FRegimesRepo, FEmpresasRepo), FMarco),
    ResolverRegraFiscalIbsCbsUseCase.Create(
      ResolverRegraFiscalIbsCbsService.Create(FOperacoesRepo, FRegrasRepo)));
end;

procedure TTestObterAtividadeSimplesEmitenteUseCase.TearDown;
begin
  FUseCase := nil;
  FMarco := nil;
  FRegrasRepo.Free;
  FOperacoesRepo.Free;
  FEmpresasRepo.Free;
  FRegimesRepo.Free;
end;

procedure TTestObterAtividadeSimplesEmitenteUseCase.SemearRegime(
  ARegime: RegimeApuracaoSimples);
var
  Vigencia: RegimeSimplesEtd;
begin
  Vigencia := NovaVigenciaDeTeste('REG-1', 1, EncodeDate(2027, 1, 1), 0,
    ARegime, trisNaoInformado);
  try
    FRegimesRepo.Semear(Vigencia);
  finally
    Vigencia.Free;
  end;
end;

procedure TTestObterAtividadeSimplesEmitenteUseCase.SemearOperacao(
  const ACAtivSN: StringNullable);
var
  Operacao: OperacaoFiscalIbsCbsEtd;
begin
  Operacao := OperacaoFiscalIbsCbsEtd.Create(
    'OP-1', 'OPINT-1', 'REGRA-1', StringNullable.NullInstance(),
    EncodeDate(2024, 1, 1), DateNullable.NullInstance(),
    EncodeDate(2024, 1, 1), EncodeDate(2024, 1, 1), saAtivo, nil);
  Operacao.CAtivSN := ACAtivSN;
  FOperacoesRepo.AdicionarCandidato(Operacao);
end;

function TTestObterAtividadeSimplesEmitenteUseCase.Executar(ACrt: Integer;
  AData: TDate; const AOperacaoInternaId: string): StringNullable;
begin
  Result := FUseCase.Executar(ACrt, AmbienteExecucao.DeProducao(True),
    ResolverRegraFiscalIbsCbsInput.Create(AOperacaoInternaId, '', 1, AData,
      OperacaoFiscalCondicoes.TipoEmissaoDePropria(True),
      OperacaoFiscalCondicoes.NaturezaDeSaida(True), tgvNenhum));
end;

procedure TTestObterAtividadeSimplesEmitenteUseCase.DeveObterAtividadeDaOperacaoNoSimples;
begin
  SemearRegime(rasIbsCbsNoDAS);
  SemearOperacao(StringNullable.Create('03'));

  Assert.AreEqual('03', Executar(1, EncodeDate(2027, 2, 15)).Value);
end;

procedure TTestObterAtividadeSimplesEmitenteUseCase.DeveRetornarNuloSemOperacaoInterna;
begin
  SemearRegime(rasIbsCbsNoDAS);
  SemearOperacao(StringNullable.Create('03'));

  Assert.IsTrue(Executar(1, EncodeDate(2027, 2, 15), '').IsNull);
  Assert.IsFalse(FOperacoesRepo.GetByOpInternaGrupoFiscalChamado);
end;

procedure TTestObterAtividadeSimplesEmitenteUseCase.DeveRetornarNuloQuandoAOperacaoNaoTemAtividade;
begin
  SemearRegime(rasIbsCbsNoDAS);
  SemearOperacao(StringNullable.NullInstance);

  Assert.IsTrue(Executar(1, EncodeDate(2027, 2, 15)).IsNull);
  Assert.IsTrue(FOperacoesRepo.GetByOpInternaGrupoFiscalChamado);
end;

procedure TTestObterAtividadeSimplesEmitenteUseCase.DeveRetornarNuloQuandoARegraNaoEDeterminada;
begin
  SemearRegime(rasIbsCbsNoDAS);

  Assert.IsTrue(Executar(1, EncodeDate(2027, 2, 15)).IsNull);
  Assert.IsTrue(FOperacoesRepo.GetByOpInternaGrupoFiscalChamado);
end;

procedure TTestObterAtividadeSimplesEmitenteUseCase.DeveRetornarNuloSemRtc;
begin
  FMarco.ConfigurarAtivacao(False);
  SemearOperacao(StringNullable.Create('03'));

  Assert.IsTrue(Executar(1, EncodeDate(2026, 6, 15)).IsNull);
  Assert.IsFalse(FOperacoesRepo.GetByOpInternaGrupoFiscalChamado);
end;

procedure TTestObterAtividadeSimplesEmitenteUseCase.DeveRetornarNuloNoRegimeNormalSemTp;
begin
  SemearOperacao(StringNullable.Create('03'));

  Assert.IsTrue(Executar(3, EncodeDate(2027, 2, 15)).IsNull);
  Assert.IsFalse(FOperacoesRepo.GetByOpInternaGrupoFiscalChamado);
end;

procedure TTestObterAtividadeSimplesEmitenteUseCase.DeveRetornarNuloParaCrt4;
begin
  SemearOperacao(StringNullable.Create('03'));

  Assert.IsTrue(Executar(4, EncodeDate(2027, 2, 15)).IsNull);
  Assert.IsFalse(FOperacoesRepo.GetByOpInternaGrupoFiscalChamado);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestObterAtividadeSimplesEmitenteUseCase);

end.
