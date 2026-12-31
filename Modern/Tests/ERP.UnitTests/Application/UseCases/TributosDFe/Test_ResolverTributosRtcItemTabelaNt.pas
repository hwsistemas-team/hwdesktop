unit Test_ResolverTributosRtcItemTabelaNt;

// Cada teste reproduz uma linha da tabela "Como Preencher" da NT 2026.005 com o motor do Simples real.
// O motor regular continua sendo um dublê: só importa quais grupos o item mantém, descarta ou zera.

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  FmtBcd,
  BcdNullableUnit,
  DateAndTimeNullableUnit,
  CurrencyNullableUnit,
  StringNullableUnit,
  IntegerNullableUnit,
  BooleanNullableUnit,
  DoubleNullableUnit,
  AliquotasSimplesTypesUnit,
  AliquotasEfetivasSimplesEtdUnit,
  AliquotasEfetivasInputUnit,
  CalcularBaseCalculoModelUnit,
  CompraGovernamentalInputUnit,
  DFeTypesUnit,
  ROCDomainUnit,
  ROCItemDomainUnit,
  TributosModelUnit,
  IBSCBSModelUnit,
  GrupoIBSCBSModelUnit,
  IBSUFModelUnit,
  IBSMunModelUnit,
  CBSModelUnit,
  DiferimentoModelUnit,
  DevolucaoTributosModelUnit,
  ReducaoAliquotaModelUnit,
  TributacaoRegularModelUnit,
  TributacaoCompraGovernamentalModelUnit,
  TransferenciaCreditoModelUnit,
  AjusteCompetenciaModelUnit,
  EstornoCreditoModelUnit,
  CreditoPresumidoOperacaoModelUnit,
  CreditoPresumidoIBSZFMModelUnit,
  ImpostoSeletivoModelUnit,
  ValoresTotaisDomainUnit,
  OperacaoConsumoModelUnit,
  ValidacaoOutputUnit,
  SituacaoTributariaEtdUnit,
  StubSituacaoTributariaRepositoryUnit,
  TributoDFeContextEtdUnit,
  TributoDFeOrigemEnumUnit,
  TributoDFeIbsCbsEtdUnit,
  TributoDFeGrupoIbsCbsEtdUnit,
  TributoDFeTribSNIbsCbsEtdUnit,
  TipoRegraTributoDFeEnumUnit,
  CalcularBCIbsCbsUseCaseUnit,
  CalculaTributoUseCaseUnit,
  StatusRegistroEnumUnit,
  ResolverRegimeSimplesUseCaseUnit,
  MarcoFiscalTypesUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit,
  RegraFiscalIbsCbsEtdUnit,
  OperacaoFiscalIbsCbsEtdUnit,
  OperacaoFiscalCondicaoEtdUnit,
  ResolverRegimeDocumentoUseCaseUnit,
  ResolverRegraFiscalIbsCbsUseCaseUnit,
  ResolverRegraFiscalIbsCbsServiceUnit,
  ObterRegraFiscalIbsCbsPorIdUseCaseUnit,
  ObterLinhaAliquotasSimplesUseCaseUnit,
  SimplesNacionalNaoAssistidoServiceUnit,
  OperacaoSimplesNaoAssistidaInputUnit,
  ObservabilidadeSimplesDomainUnit,
  CodigoValidacaoSimplesUnit,
  ResolverTributosRtcItemInputUnit,
  ResolverTributosRtcItemResultUnit,
  ResolverTributosRtcItemUseCaseUnit,
  SituacaoSimplesDocumentoTypesUnit,
  StubRegimesSimplesRepositoryUnit,
  StubEmpresasRepositoryUnit,
  StubAliquotasEfetivasSimplesRepositoryUnit,
  StubOperacoesFiscaisIbsCbsRepositoryUnit,
  StubRegrasFiscaisIbsCbsRepositoryUnit,
  FakeMarcoFiscalVigenciaResolverUnit,
  FakeAliquotasNominaisServiceUnit,
  CargaSimplesNacionalTesteUnit,
  FakeParametrizacaoSimplesNacionalRepositoryUnit,
  StubClassificacaoTributariaSimplesRepositoryUnit,
  Test_ResolverTributosRtcItemUseCase;

type
  TGrupoRegularEsperado = (greAusente, greRegular, greCbsZerada);
  TGrupoSimplesEsperado = (gseAusente, gseIbsECbs, gseSomenteCbs);

  [TestFixture]
  TTestResolverTributosRtcItemTabelaNt = class
  private
    FRegimesRepo: TRegimesSimplesRepositoryStub;
    FEmpresasRepo: TEmpresasRepositoryStub;
    FAliquotasRepo: TAliquotasEfetivasSimplesRepositoryStub;
    FOperacoesRepo: TOperacoesFiscaisIbsCbsRepositoryStub;
    FRegrasRepo: TRegrasFiscaisIbsCbsRepositoryStub;
    FCstRepo: TSituacaoTributariaRepositoryStub;
    FCalcula: TCalculaTributoStub;
    FUseCase: ResolverTributosRtcItemUseCase;
    procedure SemearRegime(ARegime: RegimeApuracaoSimples;
      ATp: TipoRegimeIbsCbsSimples);
    procedure SemearAliquotas;
    function CriarRoc(ACst: Integer; AVibs, AVcbs: Currency): ROCDomain;
    function SituacaoCst(const ACst: string; AGIbsCbs,
      AMono: Boolean): SituacaoTributariaEtd;
    function Executar(ACrt: Integer; ATp: TipoRegimeIbsCbsSimples;
      AApuracao: RegimeApuracaoSimples;
      ASemLinha: Boolean): ResolverTributosRtcItemResult;
    function Mensagens(const AResultado: ResolverTributosRtcItemResult): string;
    procedure AssertIbsRegular(const AGrupo: TributoDFeGrupoIbsCbsEtd);
    procedure AssertGrupos(const AResultado: ResolverTributosRtcItemResult;
      ASituacao: SituacaoSimplesDocumento;
      AGrupoRegular: TGrupoRegularEsperado;
      AGrupoSimples: TGrupoSimplesEsperado);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure Linha1DeveGerarGIbsCbsSemGTribSNParaCrt1ComTpRegimeRegular;
    [Test]
    procedure Linha2DeveGerarGIbsCbsSemGTribSNParaCrt2ComTpRegimeRegular;
    [Test]
    procedure Linha3DeveGerarSoGTribSNParaCrt1SemLinhaDeRegime;
    [Test]
    procedure Linha3DeveGerarSoGTribSNParaCrt1ComRegimeIbsCbsNoDas;
    [Test]
    procedure Linha4DeveGerarGIbsCbsComCbsZeradaESoCbsNoGTribSNParaCrt2SemLinhaDeRegime;
    [Test]
    procedure Linha4DeveGerarGIbsCbsComCbsZeradaESoCbsNoGTribSNParaCrt2ComRegimeCbsNoDas;
    [Test]
    procedure Linha5DeveGerarGIbsCbsEGTribSNComIbsECbsParaCrt3ComTp2;
    [Test]
    procedure Linha6DeveRecusarCrt3ComTp3PeloMotorDoSimples;
    [Test]
    procedure Linha6DeveGerarGIbsCbsESoCbsNoGTribSNParaCrt3ComTp3;
    [Test]
    procedure Linha7DeveGerarGIbsCbsSemGTribSNParaCrt3ComTp4;
    [Test]
    procedure DeveGerarGIbsCbsSemGTribSNParaCrt3SemLinhaDeRegime;
  end;

implementation

const
  // Retorno do motor regular dublê (CriarRoc), mantido, descartado ou zerado pelo item.
  IBS_UF_PERCENTUAL = 10;
  IBS_UF_VALOR = 100;
  IBS_MUN_PERCENTUAL = 5;
  IBS_MUN_VALOR = 50;
  CBS_PERCENTUAL = 9;
  CBS_VALOR = 50;
  // Alíquotas efetivas semeadas em SemearAliquotas (CBS 1%, IBS 0,5%) sobre a base de 1000.
  CBS_SIMPLES_PERCENTUAL = 1;
  CBS_SIMPLES_VALOR = 10;
  IBS_SIMPLES_PERCENTUAL = 0.5;
  IBS_SIMPLES_VALOR = 5;
  TOLERANCIA = 0.0001;

function DataDoDocumento: TDate;
begin
  Result := EncodeDate(2027, 2, 15);
end;

procedure TTestResolverTributosRtcItemTabelaNt.Setup;
var
  Regra: RegraFiscalIbsCbsEtd;
  Operacao: OperacaoFiscalIbsCbsEtd;
  Marco: TFakeMarcoFiscalVigenciaResolver;
  CalcularBC: TCalcularBCStub;
  Atividade: TAtividadeSimplesStub;
begin
  FRegimesRepo := TRegimesSimplesRepositoryStub.Create;
  FEmpresasRepo := TEmpresasRepositoryStub.Create;
  FAliquotasRepo := TAliquotasEfetivasSimplesRepositoryStub.Create;
  FOperacoesRepo := TOperacoesFiscaisIbsCbsRepositoryStub.Create;
  FRegrasRepo := TRegrasFiscaisIbsCbsRepositoryStub.Create;
  FCstRepo := TSituacaoTributariaRepositoryStub.Create;
  FCstRepo.SituacaoToReturn := SituacaoCst('000', True, False);
  Marco := TFakeMarcoFiscalVigenciaResolver.Create;
  Marco.ConfigurarAtivacao(True);

  Regra := RegraFiscalIbsCbsEtd.Create(
    'REGRA-1', 'Regra 1', '000001',
    CurrencyNullable.Create(0), CurrencyNullable.Create(0),
    CurrencyNullable.Create(0), IntegerNullable.Create(0),
    EncodeDate(2024, 1, 1), DateNullable.NullInstance(),
    EncodeDate(2024, 1, 1), EncodeDate(2024, 1, 1), saAtivo,
    StringNullable.NullInstance(), StringNullable.NullInstance(), nil);
  FRegrasRepo.AdicionarRegra(Regra);

  Operacao := OperacaoFiscalIbsCbsEtd.Create(
    'OP-1', 'OPINT-1', 'REGRA-1', StringNullable.NullInstance(),
    EncodeDate(2024, 1, 1), DateNullable.NullInstance(),
    EncodeDate(2024, 1, 1), EncodeDate(2024, 1, 1), saAtivo, nil);
  Operacao.CAtivSN := StringNullable.Create('01');
  FOperacoesRepo.AdicionarCandidato(Operacao);

  CalcularBC := TCalcularBCStub.Create;
  CalcularBC.Valor := 1000;
  FCalcula := TCalculaTributoStub.Create;
  FCalcula.Resultado := CriarRoc(0, 100, 50);
  Atividade := TAtividadeSimplesStub.Create;
  Atividade.CodigoExistente := '01';
  Atividade.Admissivel := BooleanNullable.NullInstance;
  Atividade.Compativel := BooleanNullable.NullInstance;

  FUseCase := ResolverTributosRtcItemUseCase.Create(
    ResolverRegimeDocumentoUseCase.Create(
      ResolverRegimeSimplesUseCase.Create(FRegimesRepo, FEmpresasRepo), Marco),
    ResolverRegraFiscalIbsCbsUseCase.Create(
      ResolverRegraFiscalIbsCbsService.Create(FOperacoesRepo, FRegrasRepo)),
    ObterRegraFiscalIbsCbsPorIdUseCase.Create(FRegrasRepo),
    CalcularBC,
    FCalcula,
    ObterLinhaAliquotasSimplesUseCase.Create(FAliquotasRepo),
    SimplesNacionalNaoAssistidoService.Create(
      FakeParametrizacaoSimplesNacionalRepository.Create(
        CargaSimplesNacionalTeste),
      StubClassificacaoTributariaSimplesRepository.Create),
    Atividade,
    FCstRepo,
    TFakeAliquotasNominaisService.Create);
end;

procedure TTestResolverTributosRtcItemTabelaNt.TearDown;
begin
  if Assigned(FCalcula.Resultado) then
    FCalcula.Resultado.Free;
  FUseCase.Free;
  FCstRepo.Free;
  FRegrasRepo.Free;
  FOperacoesRepo.Free;
  FAliquotasRepo.Free;
  FEmpresasRepo.Free;
  FRegimesRepo.Free;
end;

procedure TTestResolverTributosRtcItemTabelaNt.SemearRegime(
  ARegime: RegimeApuracaoSimples; ATp: TipoRegimeIbsCbsSimples);
var
  Vigencia: RegimeSimplesEtd;
begin
  Vigencia := NovaVigenciaDeTeste('REG-1', 1,
    EncodeDate(2027, 1, 1), 0, ARegime, ATp);
  try
    FRegimesRepo.Semear(Vigencia);
  finally
    Vigencia.Free;
  end;
end;

procedure TTestResolverTributosRtcItemTabelaNt.SemearAliquotas;
var
  Aliquotas: AliquotasEfetivasSimplesEtd;
begin
  Aliquotas := NovaAliquotaDeTeste('ALIQ-2', 1, '202702');
  Aliquotas.AnexoI := ParAliquotasSimples.Create(
    BcdNullable.Create(DoubleToBcd(1)),
    BcdNullable.Create(DoubleToBcd(0.5)));
  FAliquotasRepo.Semear(Aliquotas);
  Aliquotas.Free;
end;

function TTestResolverTributosRtcItemTabelaNt.CriarRoc(ACst: Integer;
  AVibs, AVcbs: Currency): ROCDomain;
var
  Grupo: GrupoIBSCBSModel;
  IbsCbs: IBSCBSModel;
  Trib: TributosModel;
  ItemRoc: ROCItemDomain;
begin
  Grupo := GrupoIBSCBSModel.Create(
    CurrencyNullable.Create(1000),
    IBSUFModel.Create(10, DiferimentoModel.NullInstance,
      DevolucaoTributosModel.NullInstance, ReducaoAliquotaModel.NullInstance,
      AVibs),
    IBSMunModel.Create(5, DiferimentoModel.NullInstance,
      DevolucaoTributosModel.NullInstance, ReducaoAliquotaModel.NullInstance,
      AVibs / 2),
    AVibs,
    CBSModel.Create(9, DiferimentoModel.NullInstance,
      DevolucaoTributosModel.NullInstance, ReducaoAliquotaModel.NullInstance,
      AVcbs),
    TributacaoRegularModel.NullInstance,
    TributacaoCompraGovernamentalModel.NullInstance);

  IbsCbs := IBSCBSModel.Create(ACst, '000001', Grupo, nil,
    TransferenciaCreditoModel.NullInstance,
    AjusteCompetenciaModel.NullInstance, EstornoCreditoModel.NullInstance,
    CreditoPresumidoOperacaoModel.NullInstance,
    CreditoPresumidoIBSZFMModel.NullInstance);
  Trib := TributosModel.Create(ImpostoSeletivoModel.NullInstance, IbsCbs);
  ItemRoc := ROCItemDomain.Create(1, Trib);
  Result := ROCDomain.Create(OperacaoConsumoModel.NullInstance, [ItemRoc],
    ValoresTotaisDomain.CreateVazio, ValidacaoOutput.Create);
end;

function TTestResolverTributosRtcItemTabelaNt.SituacaoCst(const ACst: string;
  AGIbsCbs, AMono: Boolean): SituacaoTributariaEtd;
begin
  Result := SituacaoTributariaEtd.Create(1, ACst, 'CST ' + ACst, False, False,
    AGIbsCbs, False, False, False, AMono, EncodeDate(2026, 1, 1),
    DateNullable.NullInstance);
end;

function TTestResolverTributosRtcItemTabelaNt.Executar(ACrt: Integer;
  ATp: TipoRegimeIbsCbsSimples; AApuracao: RegimeApuracaoSimples;
  ASemLinha: Boolean): ResolverTributosRtcItemResult;
var
  Documento: ResolverTributosRtcDocumentoInput;
  Base: BaseCalculoIbsCbsModel;
  Item: ResolverTributosRtcItemDadosInput;
begin
  SemearAliquotas;
  if not ASemLinha then
    SemearRegime(AApuracao, ATp);

  Documento := ResolverTributosRtcDocumentoInput.Create(
    55, tdfoNotaFiscal, 1, ACrt, ATp, DataDoDocumento,
    AmbienteExecucao.DeProducao(True), terNormal,
    OperacaoFiscalCondicoes.TipoEmissaoDePropria(True),
    OperacaoFiscalCondicoes.NaturezaDeSaida(True),
    tgvNenhum, 3550308, 'SP', CompraGovernamentalInput.NullInstance);
  Base := BaseCalculoIbsCbsModel.Create(2027, 1000, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0);
  Item := ResolverTributosRtcItemDadosInput.Create(
    1, '00000001', '', Base, CurrencyNullable.Create(1), 'UN',
    tctAutomatica, StringNullable.NullInstance, StringNullable.Create('01'),
    False, 'CTX-1', nil);

  Result := FUseCase.Executar(
    ResolverTributosRtcItemInput.Create(Documento, 'OPINT-1', Item));
end;

function TTestResolverTributosRtcItemTabelaNt.Mensagens(
  const AResultado: ResolverTributosRtcItemResult): string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to High(AResultado.Validacoes.Validacoes) do
    Result := Result + AResultado.Validacoes.Validacoes[I].Detalhe + ' ';
end;

procedure TTestResolverTributosRtcItemTabelaNt.AssertIbsRegular(
  const AGrupo: TributoDFeGrupoIbsCbsEtd);
begin
  Assert.AreEqual(Double(IBS_UF_PERCENTUAL), AGrupo.PIbsUf, TOLERANCIA, 'pIBSUF');
  Assert.AreEqual(Double(IBS_UF_VALOR), AGrupo.VIbsUf, TOLERANCIA, 'vIBSUF');
  Assert.AreEqual(Double(IBS_MUN_PERCENTUAL), AGrupo.Pibsmun, TOLERANCIA, 'pIBSMun');
  Assert.AreEqual(Double(IBS_MUN_VALOR), AGrupo.VIbsmun, TOLERANCIA, 'vIBSMun');
  Assert.AreEqual(Double(IBS_UF_VALOR + IBS_MUN_VALOR), AGrupo.VIbs, TOLERANCIA, 'vIBS');
end;

procedure TTestResolverTributosRtcItemTabelaNt.AssertGrupos(
  const AResultado: ResolverTributosRtcItemResult;
  ASituacao: SituacaoSimplesDocumento;
  AGrupoRegular: TGrupoRegularEsperado;
  AGrupoSimples: TGrupoSimplesEsperado);
var
  IbsCbs: TributoDFeIbsCbsEtd;
  TribSN: TributoDFeTribSNIbsCbsEtd;
begin
  Assert.AreEqual(Ord(rtrTributos), Ord(AResultado.Situacao),
    Mensagens(AResultado));
  Assert.AreEqual(Ord(ASituacao), Ord(AResultado.SituacaoSimples));
  Assert.IsNotNull(AResultado.Tributos);
  IbsCbs := AResultado.Tributos.IbsCbs;
  Assert.IsNotNull(IbsCbs);
  Assert.AreEqual('000', IbsCbs.Cst, 'CST');
  Assert.AreEqual('000001', IbsCbs.CClasstrib, 'cClassTrib');
  if ASituacao <> ssdRegimeNormal then
    Assert.AreEqual('01', IbsCbs.CAtivSN.Value);

  case AGrupoRegular of
    greAusente:
      Assert.IsNull(IbsCbs.GIbsCbs);
    greRegular:
      begin
        Assert.IsNotNull(IbsCbs.GIbsCbs);
        AssertIbsRegular(IbsCbs.GIbsCbs);
        Assert.AreEqual(Double(CBS_PERCENTUAL), IbsCbs.GIbsCbs.PCbs, TOLERANCIA, 'pCBS');
        Assert.AreEqual(Double(CBS_VALOR), IbsCbs.GIbsCbs.VCbs, TOLERANCIA, 'vCBS');
      end;
    greCbsZerada:
      begin
        Assert.IsNotNull(IbsCbs.GIbsCbs);
        AssertIbsRegular(IbsCbs.GIbsCbs);
        Assert.AreEqual(Double(0), IbsCbs.GIbsCbs.PCbs, TOLERANCIA, 'pCBS');
        Assert.AreEqual(Double(0), IbsCbs.GIbsCbs.VCbs, TOLERANCIA, 'vCBS');
      end;
  end;

  case AGrupoSimples of
    gseAusente:
      Assert.IsNull(IbsCbs.TribSN);
    gseIbsECbs:
      begin
        TribSN := IbsCbs.TribSN;
        Assert.IsNotNull(TribSN);
        Assert.IsFalse(TribSN.PIbsSN.IsNull, 'pIBSSN');
        Assert.IsFalse(TribSN.VIbsSN.IsNull, 'vIBSSN');
        Assert.AreEqual(IBS_SIMPLES_PERCENTUAL, TribSN.PIbsSN.Value, TOLERANCIA, 'pIBSSN');
        Assert.AreEqual(IBS_SIMPLES_VALOR, TribSN.VIbsSN.Value, TOLERANCIA, 'vIBSSN');
        Assert.AreEqual(Double(CBS_SIMPLES_PERCENTUAL), TribSN.PCbsSN, TOLERANCIA, 'pCBSSN');
        Assert.AreEqual(Double(CBS_SIMPLES_VALOR), TribSN.VCbsSN, TOLERANCIA, 'vCBSSN');
      end;
    gseSomenteCbs:
      begin
        TribSN := IbsCbs.TribSN;
        Assert.IsNotNull(TribSN);
        Assert.IsTrue(TribSN.PIbsSN.IsNull, 'pIBSSN deve ficar ausente');
        Assert.IsTrue(TribSN.VIbsSN.IsNull, 'vIBSSN deve ficar ausente');
        Assert.AreEqual(Double(CBS_SIMPLES_PERCENTUAL), TribSN.PCbsSN, TOLERANCIA, 'pCBSSN');
        Assert.AreEqual(Double(CBS_SIMPLES_VALOR), TribSN.VCbsSN, TOLERANCIA, 'vCBSSN');
      end;
  end;
end;

procedure TTestResolverTributosRtcItemTabelaNt.
  Linha1DeveGerarGIbsCbsSemGTribSNParaCrt1ComTpRegimeRegular;
var
  R: ResolverTributosRtcItemResult;
begin
  R := Executar(1, trisSnRegimeRegular, rasAmbosRegulares, False);
  try
    AssertGrupos(R, ssdSnRegimeRegular, greRegular, gseAusente);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemTabelaNt.
  Linha2DeveGerarGIbsCbsSemGTribSNParaCrt2ComTpRegimeRegular;
var
  R: ResolverTributosRtcItemResult;
begin
  R := Executar(2, trisSnRegimeRegular, rasAmbosRegulares, False);
  try
    AssertGrupos(R, ssdSnRegimeRegular, greRegular, gseAusente);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemTabelaNt.
  Linha3DeveGerarSoGTribSNParaCrt1SemLinhaDeRegime;
var
  R: ResolverTributosRtcItemResult;
begin
  R := Executar(1, trisNaoInformado, rasNaoDefinido, True);
  try
    AssertGrupos(R, ssdSnPleno, greAusente, gseIbsECbs);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemTabelaNt.
  Linha3DeveGerarSoGTribSNParaCrt1ComRegimeIbsCbsNoDas;
var
  R: ResolverTributosRtcItemResult;
begin
  R := Executar(1, trisNaoInformado, rasIbsCbsNoDAS, False);
  try
    AssertGrupos(R, ssdSnPleno, greAusente, gseIbsECbs);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemTabelaNt.
  Linha4DeveGerarGIbsCbsComCbsZeradaESoCbsNoGTribSNParaCrt2SemLinhaDeRegime;
var
  R: ResolverTributosRtcItemResult;
begin
  R := Executar(2, trisNaoInformado, rasNaoDefinido, True);
  try
    AssertGrupos(R, ssdSnSublimite, greCbsZerada, gseSomenteCbs);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemTabelaNt.
  Linha4DeveGerarGIbsCbsComCbsZeradaESoCbsNoGTribSNParaCrt2ComRegimeCbsNoDas;
var
  R: ResolverTributosRtcItemResult;
begin
  R := Executar(2, trisNaoInformado, rasCbsNoDASIbsRegular, False);
  try
    AssertGrupos(R, ssdSnSublimite, greCbsZerada, gseSomenteCbs);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemTabelaNt.
  Linha5DeveGerarGIbsCbsEGTribSNComIbsECbsParaCrt3ComTp2;
var
  R: ResolverTributosRtcItemResult;
begin
  R := Executar(3, trisPendenteCrt1, rasIbsCbsNoDAS, False);
  try
    AssertGrupos(R, ssdPendenteCrt1, greRegular, gseIbsECbs);
  finally
    R.Tributos.Free;
  end;
end;

// Sentinela da emulação da linha 6 (ver TpRegimeMotorSimples): o motor oficial do
// Simples recusa tpRegimeIBSCBS 3 (VSN-017). Se este teste falhar, o motor mudou o
// tratamento do tipo 3 (a carga de teste não tem enquadramento para ele): investigar
// e, se o motor atualizado calcular a linha 6, remover a emulação e este teste; a
// expectativa da NT é o teste seguinte.
procedure TTestResolverTributosRtcItemTabelaNt.
  Linha6DeveRecusarCrt3ComTp3PeloMotorDoSimples;
var
  Servico: SimplesNacionalNaoAssistidoService;
  Itens: ItemSimplesUnificadoInputArray;
  Operacao: OperacaoSimplesNaoAssistidaInput;
  Resultado: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := ItemSimplesUnificadoInput.Create(
    IntegerNullable.Create(1), StringNullable.Create('01'),
    StringNullable.Create('000001'), CurrencyNullable.Create(1000),
    CurrencyNullable.Create(0));
  Operacao := OperacaoSimplesNaoAssistidaInput.Create(
    DateNullable.Create(EncodeDate(2027, 2, 15)),
    IntegerNullable.Create(55), IntegerNullable.Create(3),
    IntegerNullable.Create(3), IntegerNullable.NullInstance,
    AliquotasEfetivasInput.NullInstance, Itens);
  Servico := SimplesNacionalNaoAssistidoService.Create(
    FakeParametrizacaoSimplesNacionalRepository.Create(
      CargaSimplesNacionalTeste),
    StubClassificacaoTributariaSimplesRepository.Create);
  try
    Resultado := Servico.ProcessarOperacao(Operacao);
    Assert.IsTrue(Resultado.Rejeitada);
    Assert.IsTrue(Length(Resultado.Erros) > 0);
    Assert.AreEqual(Ord(cvsVsn017), Ord(Resultado.Erros[0].Codigo));
    Assert.IsTrue(Pos('recebido: ''3''', Resultado.Erros[0].Detalhe) > 0,
      Resultado.Erros[0].Detalhe);
  finally
    Servico.Free;
  end;
end;

procedure TTestResolverTributosRtcItemTabelaNt.
  Linha6DeveGerarGIbsCbsESoCbsNoGTribSNParaCrt3ComTp3;
var
  R: ResolverTributosRtcItemResult;
begin
  R := Executar(3, trisPendenteCrt2, rasCbsNoDASIbsRegular, False);
  try
    AssertGrupos(R, ssdPendenteCrt2, greRegular, gseSomenteCbs);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemTabelaNt.
  Linha7DeveGerarGIbsCbsSemGTribSNParaCrt3ComTp4;
var
  R: ResolverTributosRtcItemResult;
begin
  R := Executar(3, trisPendenteRegimeRegular, rasAmbosRegulares, False);
  try
    AssertGrupos(R, ssdPendenteRegimeRegular, greRegular, gseAusente);
  finally
    R.Tributos.Free;
  end;
end;

procedure TTestResolverTributosRtcItemTabelaNt.
  DeveGerarGIbsCbsSemGTribSNParaCrt3SemLinhaDeRegime;
var
  R: ResolverTributosRtcItemResult;
begin
  R := Executar(3, trisNaoInformado, rasNaoDefinido, True);
  try
    AssertGrupos(R, ssdRegimeNormal, greRegular, gseAusente);
  finally
    R.Tributos.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestResolverTributosRtcItemTabelaNt);

end.
