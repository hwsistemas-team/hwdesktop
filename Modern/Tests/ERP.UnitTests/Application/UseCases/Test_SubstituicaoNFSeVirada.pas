unit Test_SubstituicaoNFSeVirada;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  IniciarSubstuicaoNFSeUseCaseUnit,
  IConfiguracaoNFSeServiceUnit,
  ConfiguracaoNFSeModelUnit,
  NFSeModelUnit,
  NFSeEtdUnit,
  NFSeSubstEtdUnit,
  NFSeTypesUnit,
  StringNullableUnit,
  IntegerNullableUnit,
  CurrencyNullableUnit,
  DateAndTimeNullableUnit,
  TipoComunsUnit,
  CertificadoDigitalConfigUnit,
  WebServiceDFeModelUnit,
  StubConfiguracaoNFSeServiceUnit,
  StubNFSeRepositoryUnit,
  StubTributosDFeRepositoryUnit,
  TributoDFeContextEtdUnit,
  TributoDFeOrigemEnumUnit,
  CalcularTributosNFSeServiceUnit,
  ICalcularTributosNFSeServiceUnit,
  CalculoTributosNFSeInputUnit,
  CalculoTributosNFSeOutputUnit,
  NFSeCalculoAplicadorServiceUnit,
  IParametrosFiscaisNFSeServiceUnit,
  ParametrosFiscaisNFSeCommandUnit,
  ICalcularRetenFederalServiceUnit,
  CalcularRetenFederalServiceUnit,
  ICalcularISSQNServiceUnit,
  CalcularISSQNServiceUnit,
  ICalcularPisCofinsServiceUnit,
  CalcularPisCofinsServiceUnit,
  CalculoPisCofinsInputUnit,
  CalculoPisCofinsResultUnit,
  IAplicarRegrasTributosNFSeServiceUnit,
  AplicarRegrasTributosNFSeServiceUnit,
  ICalcularTributosAproximadosServiceUnit,
  CalcularTributosAproximadosTypesUnit,
  ICalculoTotaisNFSeServiceUnit,
  CalculoTotaisNFSeTypes,
  TributoNFSeAproximadosOutputUnit,
  IDecisaoCortePisCofinsServiceUnit,
  DecisaoCortePisCofinsTypesUnit,
  FakeDecisaoCortePisCofinsServiceUnit,
  TipoRetencaoFederalPJEnumUnit,
  ValidacaoNFSeFactoryUnit,
  IEntityValidatorUnit,
  ValidationEntityOutputUnit;

type
  TParametrosFiscaisStub = class(TInterfacedObject, IParametrosFiscaisNFSeService)
  private
    FAliqRetPis: Currency;
    FAliqRetCofins: Currency;
    FAliqRetIrrf: Currency;
    FAliqRetCsll: Currency;
    FAliqRetCP: Currency;
    FIsSimplesNacional: Boolean;
    FRetsFedCliente: TipoRetencaoFederalPJEnumSet;
  public
    function Executar(const Input: ParametrosFiscaisNFSeCommand): ParametrosFiscaisNFSeResult;
    property AliqRetPis: Currency read FAliqRetPis write FAliqRetPis;
    property AliqRetCofins: Currency read FAliqRetCofins write FAliqRetCofins;
    property AliqRetIrrf: Currency read FAliqRetIrrf write FAliqRetIrrf;
    property AliqRetCsll: Currency read FAliqRetCsll write FAliqRetCsll;
    property AliqRetCP: Currency read FAliqRetCP write FAliqRetCP;
    property IsSimplesNacional: Boolean read FIsSimplesNacional write FIsSimplesNacional;
    property RetsFedCliente: TipoRetencaoFederalPJEnumSet read FRetsFedCliente write FRetsFedCliente;
  end;

  TCalcularPisCofinsStub = class(TInterfacedObject, ICalcularPisCofinsService)
  private
    FChamadas: Integer;
    FUltimaEntrada: CalculoPisCofinsInput;
  public
    function Executar(const Input: CalculoPisCofinsInput): CalculoPisCofinsResult;
    property Chamadas: Integer read FChamadas;
    property UltimaEntrada: CalculoPisCofinsInput read FUltimaEntrada;
  end;

  TCalcularTributosAproximadosStub = class(TInterfacedObject, ICalcularTributosAproximadosService)
  public
    function Executar(const Input: CalcularTributosAproximadosInput): CalcularTributosAproximadosResult;
  end;

  TCalculoTotaisStub = class(TInterfacedObject, ICalculoTotaisNFSeService)
  public
    function Executar(Input: CalculoTotaisNFSeInput): CalculoTotaisNFSeResult; overload;
    function Executar(Input: NFSeModel): CalculoTotaisNFSeResult; overload;
  end;

  [TestFixture]
  TTestSubstituicaoNFSeVirada = class
  private
    FNFSeRepository: TNFSeRepositoryStub;
    FTributosRepository: TTributosDFeRepositoryStub;
    FConfiguracaoService: IConfiguracaoNFSeService;
    FSubstituicaoUseCase: IIniciarSubstuicaoNFSeUseCase;
    FModelo: NFSeModel;
    FSaida: CalculoTributosNFSeOutput;
    FDecisaoFake: TFakeDecisaoCortePisCofinsService;
    FDecisao: IDecisaoCortePisCofinsService;
    FParametrosStub: TParametrosFiscaisStub;
    FParametros: IParametrosFiscaisNFSeService;
    FPisCofinsStub: TCalcularPisCofinsStub;
    FPisCofins: ICalcularPisCofinsService;
    FUsarPisCofinsReal: Boolean;

    function CriarConfiguracao: ConfiguracaoNFSeModel;
    function CriarNFSeBase: NFSeEtd;
    function CriarCalculo: ICalcularTributosNFSeService;
    procedure ExecutarSubstituicao;
    procedure ConfigurarRetencoes;
    procedure PrepararSubstituicao2027;
    procedure Calcular(ALegado: Boolean);
    procedure LiberarSaida;
    procedure AssertMoeda(const AEsperado, AAtual: Currency; const AMensagem: string);
    function ContemValidacao(const ASaida: ValidationEntityOutput; const AChave: string): Boolean;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveManterCompetenciaEChaveDaOriginalNoRascunhoDeSubstituicao;

    [Test]
    procedure DeveRecalcularSubstituicaoDe2026ComoAplicaComPisCofinsERetencoesPreservados;

    [Test]
    procedure DeveDeixarPendenteEBloquearEmissaoQuandoCompetenciaAlteradaPara2027ComIndicio;

    [Test]
    procedure DeveZerarPisCofinsAoEscolherNormal2027NoCombo;

    [Test]
    procedure DeveManterRegrasDe2026AoEscolherAnteriorNoCombo;

    [Test]
    procedure DeveRecalcularSubstituicaoDe2026ComValorCorrigidoPeloPisCofinsReal;
  end;

implementation

const
  NFSE_ID = 'NFSE-ORIGINAL-2026';
  EMPRESA_ID = 1;
  CHAVE_ORIGINAL = 'NFS355030821122233300018100001000000000000001';
  ORIGEM_RETENCAO_DATA_ATUAL = 'Data atual (reten' + #231 + #227 + 'o de PIS/Cofins)';

{ TParametrosFiscaisStub }

function TParametrosFiscaisStub.Executar(
  const Input: ParametrosFiscaisNFSeCommand
): ParametrosFiscaisNFSeResult;
begin
  Result := ParametrosFiscaisNFSeResult.Create(
    0.65, 3, FAliqRetPis, FAliqRetCofins, FAliqRetIrrf, FAliqRetCsll, FAliqRetCP,
    0, 0, 5, FIsSimplesNacional, False,
    '', '', '01', tiOperacaoTributavel, trNaoRetido, trpiscofinscsllNaoRetido, FRetsFedCliente
  );
end;

{ TCalcularPisCofinsStub }

function TCalcularPisCofinsStub.Executar(
  const Input: CalculoPisCofinsInput
): CalculoPisCofinsResult;
begin
  Inc(FChamadas);
  FUltimaEntrada := Input;
  Result := CalculoPisCofinsResult.Create('01', 100, 0.65, 3, 3, 14);
end;

{ TCalcularTributosAproximadosStub }

function TCalcularTributosAproximadosStub.Executar(
  const Input: CalcularTributosAproximadosInput
): CalcularTributosAproximadosResult;
begin
  Result := CalcularTributosAproximadosResult.Create(0, 0, 0, 0, 0, 0, 0, 0);
end;

{ TCalculoTotaisStub }

function TCalculoTotaisStub.Executar(Input: CalculoTotaisNFSeInput): CalculoTotaisNFSeResult;
begin
  Result := CalculoTotaisNFSeResult.Create(0, 0, 0);
end;

function TCalculoTotaisStub.Executar(Input: NFSeModel): CalculoTotaisNFSeResult;
begin
  Result := CalculoTotaisNFSeResult.Create(0, 0, 0);
end;

{ TTestSubstituicaoNFSeVirada }

procedure TTestSubstituicaoNFSeVirada.Setup;
begin
  FUsarPisCofinsReal := False;
  FNFSeRepository := TNFSeRepositoryStub.Create;
  FTributosRepository := TTributosDFeRepositoryStub.Create;
  FConfiguracaoService := TStubConfiguracaoNFSeService.Create(CriarConfiguracao);
  FSubstituicaoUseCase := IniciarSubstuicaoNFSeUseCase.Create(
    FNFSeRepository, FTributosRepository, FConfiguracaoService
  );
  FParametrosStub := TParametrosFiscaisStub.Create;
  FParametros := FParametrosStub;
  FPisCofinsStub := TCalcularPisCofinsStub.Create;
  FPisCofins := FPisCofinsStub;
  FDecisaoFake := TFakeDecisaoCortePisCofinsService.Create;
  FDecisao := FDecisaoFake;
end;

procedure TTestSubstituicaoNFSeVirada.TearDown;
begin
  LiberarSaida();
  FreeAndNil(FModelo);
  FSubstituicaoUseCase := nil;
  FConfiguracaoService := nil;
  FDecisao := nil;
  FDecisaoFake := nil;
  FPisCofins := nil;
  FPisCofinsStub := nil;
  FParametros := nil;
  FParametrosStub := nil;
  FreeAndNil(FNFSeRepository);
  FreeAndNil(FTributosRepository);
end;

function TTestSubstituicaoNFSeVirada.CriarConfiguracao: ConfiguracaoNFSeModel;
begin
  Result := ConfiguracaoNFSeModel.Create(
    '1',
    False,
    False,
    True,
    False,
    False,
    False,
    3550308,
    raNaoDefinido,
    0,
    StringNullable.NullInstance(),
    osnNaoDefinido,
    CurrencyNullable.NullInstance(),
    lytNacionalSemIbsCbs,
    CertificadoDigitalConfig.Create('', '', '', ''),
    WebServiceDFeModel.Create(False, 3550308, '', '', '', '', False, False, 0, 0, 0, 0),
    OpcoesDiscriminacaoModel.Create(False, False, sLineBreak),
    OpcoesImpressaoModel.Create(False, ''),
    DateTimeNullable.NullInstance(),
    False
  );
end;

function TTestSubstituicaoNFSeVirada.CriarNFSeBase: NFSeEtd;
begin
  Result := NFSeEtd.Create();
  Result.Id := NFSE_ID;
  Result.CodEmpresa := EMPRESA_ID;
  Result.CodCliente := IntegerNullable.Create(10);
  Result.CodServico := IntegerNullable.Create(1);
  Result.LayoutNFSe := lytNacionalSemIbsCbs;
  Result.Situacao := sdpsAutorizada;
  Result.NaturezaEmissao := nemtPrestadorWS;
  Result.DCompet := DateNullable.Create(EncodeDate(2026, 12, 15));
  Result.CTribNac := StringNullable.Create('010701');
  Result.XDescServ := StringNullable.Create('Servico prestado');
  Result.ChaveNFSe := StringNullable.Create(CHAVE_ORIGINAL);
  Result.Serie := StringNullable.Create('1');
  Result.NDps := IntegerNullable.Create(1);
  Result.VServ := CurrencyNullable.Create(1000);
  Result.VDescIncond := CurrencyNullable.Create(0);
  Result.TribIssQn := tiOperacaoTributavel;
  Result.TpRetIssQn := trNaoRetido;
  Result.IssPAliq := CurrencyNullable.Create(0);
  Result.IssVBC := CurrencyNullable.Create(0);
  Result.VIss := CurrencyNullable.Create(0);
  Result.PCCst := StringNullable.Create('01');
  Result.PCVBcPisCofins := CurrencyNullable.Create(1000);
  Result.PCPAliqPis := CurrencyNullable.Create(0.65);
  Result.PCPAliqCofins := CurrencyNullable.Create(3);
  Result.PCVPis := CurrencyNullable.Create(6.5);
  Result.PCVCofins := CurrencyNullable.Create(30);
  Result.TpRetPisCofins := trpiscofinscsllRetido;
  Result.VRetIrrf := CurrencyNullable.Create(15);
  Result.VRetCsll := CurrencyNullable.Create(20);
  Result.VRetCP := CurrencyNullable.Create(0);
  Result.VRetPis := CurrencyNullable.Create(5);
  Result.VRetCofins := CurrencyNullable.Create(10);
end;

function TTestSubstituicaoNFSeVirada.CriarCalculo: ICalcularTributosNFSeService;
var
  CalculoPisCofins: ICalcularPisCofinsService;
begin
  if FUsarPisCofinsReal then
    CalculoPisCofins := CalcularPisCofinsService.Create
  else
    CalculoPisCofins := FPisCofins;

  Result := CalcularTributosNFSeService.Create(
    nil, nil, nil, nil,
    FParametros,
    AplicarRegrasTributosNFSeService.Create,
    TCalculoTotaisStub.Create,
    CalcularISSQNService.Create,
    CalculoPisCofins,
    CalcularRetenFederalService.Create,
    nil, nil,
    TCalcularTributosAproximadosStub.Create,
    nil,
    FDecisao,
    FNFSeRepository
  );
end;

procedure TTestSubstituicaoNFSeVirada.ExecutarSubstituicao;
begin
  FNFSeRepository.NFSeToReturn := CriarNFSeBase;
  FTributosRepository.TributoToReturn := TributoDFeContextEtd.Create(NFSE_ID, tdfoNFSe, nil, nil);
  FModelo := FSubstituicaoUseCase.Executar(NFSE_ID, EMPRESA_ID);
end;

procedure TTestSubstituicaoNFSeVirada.ConfigurarRetencoes;
begin
  FParametrosStub.AliqRetPis := 1.65;
  FParametrosStub.AliqRetCofins := 7.6;
  FParametrosStub.AliqRetIrrf := 1.5;
  FParametrosStub.AliqRetCsll := 2;
  FParametrosStub.AliqRetCP := 0.5;
  FParametrosStub.RetsFedCliente := [trfIRRF, trfPIS, trfCOFINS, trfCSLL, trfCP];
end;

procedure TTestSubstituicaoNFSeVirada.PrepararSubstituicao2027;
begin
  ExecutarSubstituicao;
  FModelo.NFSe.DCompet := DateNullable.Create(EncodeDate(2027, 1, 10));
  FModelo.NFSe.DhEmi := DateTimeNullable.Create(EncodeDate(2027, 1, 10));
  if FModelo.NFSe.Substituida <> nil then
  begin
    FModelo.NFSe.Substituida.CMotivo := StringNullable.Create('1');
    FModelo.NFSe.Substituida.XMotivo := StringNullable.Create('Substituicao de NFS-e de 2026');
  end;
  FDecisaoFake.ConfigurarSituacaoPorOrigem(ORIGEM_RETENCAO_DATA_ATUAL, scpExtinto);
  FDecisaoFake.ConfigurarSituacao(scpIndicioArt408);
  ConfigurarRetencoes;
  FModelo.NFSe.PCCst := StringNullable.Create('01');
end;

procedure TTestSubstituicaoNFSeVirada.Calcular(ALegado: Boolean);
var
  Calculo: ICalcularTributosNFSeService;
  Aplicador: NFSeCalculoAplicadorService;
begin
  LiberarSaida();
  FNFSeRepository.NFSeToReturn := CriarNFSeBase;
  Calculo := CriarCalculo;
  FSaida := Calculo.Executar(CalculoTributosNFSeInput.Create(FModelo, True, ALegado));
  Aplicador := NFSeCalculoAplicadorService.Create;
  try
    Aplicador.AplicarCalculo(FModelo, FSaida, False, ALegado);
  finally
    Aplicador.Free();
  end;
end;

procedure TTestSubstituicaoNFSeVirada.LiberarSaida;
var
  TribAprox: TributoNFSeAproximadosOutput;
begin
  if FSaida <> nil then
  begin
    TribAprox := FSaida.TribAprox;
    FSaida.Free();
    FSaida := nil;
    TribAprox.Free();
  end;
end;

procedure TTestSubstituicaoNFSeVirada.AssertMoeda(
  const AEsperado, AAtual: Currency; const AMensagem: string);
begin
  Assert.IsTrue(AEsperado = AAtual,
    AMensagem + ': esperado ' + CurrToStr(AEsperado) + ' e obtido ' + CurrToStr(AAtual));
end;

function TTestSubstituicaoNFSeVirada.ContemValidacao(
  const ASaida: ValidationEntityOutput; const AChave: string): Boolean;
var
  I: Integer;
begin
  for I := 0 to High(ASaida.Validations) do
    if SameText(ASaida.Validations[I].FieldName, AChave) then
    begin
      Result := True;
      Exit;
    end;

  Result := False;
end;

procedure TTestSubstituicaoNFSeVirada.DeveManterCompetenciaEChaveDaOriginalNoRascunhoDeSubstituicao;
begin
  ExecutarSubstituicao;

  Assert.IsNotNull(FModelo);
  Assert.IsNotNull(FModelo.NFSe);
  Assert.IsTrue(FModelo.NFSe.Situacao = sdpsRascunho);
  Assert.IsTrue(FModelo.NFSe.DCompet.Value = EncodeDate(2026, 12, 15));
  Assert.IsNotNull(FModelo.NFSe.Substituida);
  Assert.AreEqual(NFSE_ID, FModelo.NFSe.Substituida.SubstituidaId.Value);
  Assert.AreEqual(CHAVE_ORIGINAL, FModelo.NFSe.Substituida.Chave.Value);
  Assert.IsTrue(FModelo.NFSe.PCCorteSit = sccNenhuma);
  Assert.AreEqual('01', FModelo.NFSe.PCCst.Value);
  AssertMoeda(6.5, FModelo.NFSe.PCVPis.Value, 'PIS proprio copiado');
  AssertMoeda(30, FModelo.NFSe.PCVCofins.Value, 'Cofins propria copiada');
  AssertMoeda(5, FModelo.NFSe.VRetPis.Value, 'PIS retido copiado');
  AssertMoeda(10, FModelo.NFSe.VRetCofins.Value, 'Cofins retida copiada');
  AssertMoeda(20, FModelo.NFSe.VRetCsll.Value, 'CSLL retida copiada');
  Assert.IsTrue(FModelo.NFSe.TpRetPisCofins = trpiscofinscsllRetido);
end;

procedure TTestSubstituicaoNFSeVirada.DeveRecalcularSubstituicaoDe2026ComoAplicaComPisCofinsERetencoesPreservados;
begin
  ExecutarSubstituicao;
  FDecisaoFake.ConfigurarSituacao(scpAplica);
  ConfigurarRetencoes;
  FModelo.NFSe.PCCst := StringNullable.Create('01');

  Calcular(True);

  Assert.IsTrue(FSaida.DecisaoCorte.Situacao = scpAplica);
  Assert.IsFalse(FSaida.Bloqueado);
  Assert.IsFalse(FSaida.PisCofinsPropriosZerados);
  Assert.IsFalse(FSaida.PisCofinsRetidosZerados);
  Assert.IsTrue(FSaida.SituacaoConferenciaCorte = sccNenhuma);
  Assert.IsTrue(FDecisaoFake.UltimaDataFatoGerador = EncodeDate(2026, 12, 15));
  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = EncodeDate(2026, 12, 15));
  AssertMoeda(3, FSaida.PISCOFINS.VPis.Value, 'PIS proprio');
  AssertMoeda(14, FSaida.PISCOFINS.VCofins.Value, 'Cofins propria');
  AssertMoeda(16.5, FSaida.RetenFederal.ValorPIS.Value, 'PIS retido');
  AssertMoeda(76, FSaida.RetenFederal.ValorCOFINS.Value, 'Cofins retida');
  AssertMoeda(20, FSaida.RetenFederal.ValorCSLL.Value, 'CSLL retida');
  AssertMoeda(15, FSaida.RetenFederal.ValorIRRF.Value, 'IRRF retido');
  Assert.IsTrue(FSaida.PISCOFINS.TipoRetencao = trpiscofinscsllRetido);
  Assert.IsTrue(FModelo.NFSe.PCCorteSit = sccNenhuma);
  Assert.AreEqual(1, FPisCofinsStub.Chamadas);
  Assert.AreEqual('01', FPisCofinsStub.UltimaEntrada.CSTPisCofins);
  AssertMoeda(1000, FPisCofinsStub.UltimaEntrada.ValorLiquidoCobrado, 'Base enviada ao calculo proprio');
  AssertMoeda(0.65, FPisCofinsStub.UltimaEntrada.PPisOuReais, 'Aliquota de PIS enviada ao calculo proprio');
  AssertMoeda(3, FPisCofinsStub.UltimaEntrada.PCofinsOuReais, 'Aliquota de Cofins enviada ao calculo proprio');
end;

procedure TTestSubstituicaoNFSeVirada.DeveDeixarPendenteEBloquearEmissaoQuandoCompetenciaAlteradaPara2027ComIndicio;
var
  Validador: IEntityValidator;
  SaidaValidacao: ValidationEntityOutput;
  DataAntes, DataDepois: TDate;
begin
  PrepararSubstituicao2027;
  DataAntes := Date;

  Calcular(True);
  DataDepois := Date;

  Assert.IsTrue(FSaida.DecisaoCorte.Situacao = scpIndicioArt408);
  Assert.IsTrue(FSaida.SituacaoConferenciaCorte = sccPendente);
  Assert.IsTrue(FModelo.NFSe.PCCorteSit = sccPendente);
  Assert.IsFalse(FSaida.PisCofinsPropriosZerados);
  Assert.IsTrue(FSaida.PisCofinsRetidosZerados);
  AssertMoeda(3, FSaida.PISCOFINS.VPis.Value, 'PIS proprio mantido');
  AssertMoeda(14, FSaida.PISCOFINS.VCofins.Value, 'Cofins propria mantida');
  AssertMoeda(0, FSaida.RetenFederal.ValorPIS.Value, 'PIS retido zerado');
  AssertMoeda(0, FSaida.RetenFederal.ValorCOFINS.Value, 'Cofins retida zerada');
  AssertMoeda(20, FSaida.RetenFederal.ValorCSLL.Value, 'CSLL retida preservada');
  AssertMoeda(15, FSaida.RetenFederal.ValorIRRF.Value, 'IRRF retido preservado');
  Assert.IsTrue(FSaida.PISCOFINS.TipoRetencao = trCsllRetidoPisCofinsNaoRetido);
  Assert.AreEqual(2, FDecisaoFake.Chamadas);
  Assert.IsTrue((FDecisaoFake.PrimeiraDataFatoGerador = DataAntes) or
    (FDecisaoFake.PrimeiraDataFatoGerador = DataDepois));
  Assert.AreEqual(ORIGEM_RETENCAO_DATA_ATUAL, FDecisaoFake.PrimeiraOrigemData);
  Assert.IsTrue(FDecisaoFake.PrimeiraDataIndicio = 0);
  Assert.IsTrue(FDecisaoFake.UltimaDataFatoGerador = EncodeDate(2027, 1, 10));
  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = EncodeDate(2026, 12, 15));
  Assert.IsTrue(Pos('dCompet', FDecisaoFake.UltimaOrigemData) > 0);

  Validador := ValidacaoNFSeFactory.BuildEmitirNoWebService(FModelo.NFSe);
  SaidaValidacao := Validador.Result();
  Assert.IsFalse(Validador.IsValid());
  Assert.IsTrue(ContemValidacao(SaidaValidacao, 'PCCorteSit'));
end;

procedure TTestSubstituicaoNFSeVirada.DeveZerarPisCofinsAoEscolherNormal2027NoCombo;
var
  Validador: IEntityValidator;
begin
  PrepararSubstituicao2027;
  Calcular(True);
  Assert.IsTrue(FModelo.NFSe.PCCorteSit = sccPendente);

  FModelo.NFSe.PCCorteSit := sccNormal2027;
  Calcular(True);

  Assert.IsTrue(FSaida.DecisaoCorte.Situacao = scpIndicioArt408);
  Assert.IsTrue(FSaida.SituacaoConferenciaCorte = sccNormal2027);
  Assert.IsTrue(FSaida.PisCofinsPropriosZerados);
  Assert.IsTrue(FSaida.PisCofinsRetidosZerados);
  Assert.IsTrue(FSaida.PISCOFINS.VPis.IsNull);
  Assert.IsTrue(FSaida.PISCOFINS.VCofins.IsNull);
  AssertMoeda(0, FSaida.RetenFederal.ValorPIS.Value, 'PIS retido');
  AssertMoeda(0, FSaida.RetenFederal.ValorCOFINS.Value, 'Cofins retida');
  AssertMoeda(20, FSaida.RetenFederal.ValorCSLL.Value, 'CSLL retida');
  AssertMoeda(15, FSaida.RetenFederal.ValorIRRF.Value, 'IRRF retido');
  Assert.IsTrue(FSaida.PISCOFINS.TipoRetencao = trCsllRetidoPisCofinsNaoRetido);
  Assert.IsTrue(FModelo.NFSe.PCCorteSit = sccNormal2027);

  Validador := ValidacaoNFSeFactory.BuildEmitirNoWebService(FModelo.NFSe);
  Assert.IsTrue(Validador.IsValid());
end;

procedure TTestSubstituicaoNFSeVirada.DeveManterRegrasDe2026AoEscolherAnteriorNoCombo;
var
  Validador: IEntityValidator;
begin
  PrepararSubstituicao2027;
  Calcular(True);
  Assert.IsTrue(FModelo.NFSe.PCCorteSit = sccPendente);

  FModelo.NFSe.PCCorteSit := sccAnterior;
  Calcular(True);

  Assert.IsTrue(FSaida.DecisaoCorte.Situacao = scpIndicioArt408);
  Assert.IsTrue(FSaida.SituacaoConferenciaCorte = sccAnterior);
  Assert.IsFalse(FSaida.PisCofinsPropriosZerados);
  Assert.IsTrue(FSaida.PisCofinsRetidosZerados);
  AssertMoeda(3, FSaida.PISCOFINS.VPis.Value, 'PIS proprio');
  AssertMoeda(14, FSaida.PISCOFINS.VCofins.Value, 'Cofins propria');
  AssertMoeda(0, FSaida.RetenFederal.ValorPIS.Value, 'PIS retido zerado');
  AssertMoeda(0, FSaida.RetenFederal.ValorCOFINS.Value, 'Cofins retida zerada');
  AssertMoeda(20, FSaida.RetenFederal.ValorCSLL.Value, 'CSLL retida');
  AssertMoeda(15, FSaida.RetenFederal.ValorIRRF.Value, 'IRRF retido');
  Assert.IsTrue(FSaida.PISCOFINS.TipoRetencao = trCsllRetidoPisCofinsNaoRetido);
  Assert.IsTrue(FModelo.NFSe.PCCorteSit = sccAnterior);

  Validador := ValidacaoNFSeFactory.BuildEmitirNoWebService(FModelo.NFSe);
  Assert.IsTrue(Validador.IsValid());
end;

procedure TTestSubstituicaoNFSeVirada.DeveRecalcularSubstituicaoDe2026ComValorCorrigidoPeloPisCofinsReal;
const
  VALOR_CORRIGIDO = 1500;
begin
  ExecutarSubstituicao;
  Assert.IsTrue(FModelo.NFSe.DCompet.Value = EncodeDate(2026, 12, 15));
  Assert.IsTrue(FModelo.NFSe.Substituida <> nil);
  Assert.AreEqual(CHAVE_ORIGINAL, FModelo.NFSe.Substituida.Chave.Value);
  AssertMoeda(1000, FModelo.NFSe.VServ.Value, 'Valor original da NFS-e substituida');

  FModelo.NFSe.DhEmi := DateTimeNullable.Create(EncodeDate(2027, 1, 10));
  FModelo.NFSe.VServ := CurrencyNullable.Create(VALOR_CORRIGIDO);
  FModelo.NFSe.PCCst := StringNullable.Create('01');
  FDecisaoFake.ConfigurarSituacao(scpAplica);
  ConfigurarRetencoes;
  FUsarPisCofinsReal := True;

  Calcular(True);

  Assert.IsTrue(FSaida.DecisaoCorte.Situacao = scpAplica);
  Assert.IsTrue(FDecisaoFake.UltimaDataFatoGerador = EncodeDate(2026, 12, 15));
  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = EncodeDate(2026, 12, 15));
  Assert.IsTrue(FModelo.NFSe.DCompet.Value = EncodeDate(2026, 12, 15));
  Assert.IsTrue(FModelo.NFSe.DhEmi.Value = EncodeDate(2027, 1, 10));
  Assert.IsNotNull(FModelo.NFSe.Substituida);
  Assert.AreEqual(NFSE_ID, FModelo.NFSe.Substituida.SubstituidaId.Value);
  Assert.AreEqual(CHAVE_ORIGINAL, FModelo.NFSe.Substituida.Chave.Value);
  Assert.AreEqual('01', FModelo.NFSe.PCCst.Value);
  AssertMoeda(VALOR_CORRIGIDO, FModelo.NFSe.PCVBcPisCofins.Value, 'Base do PIS/Cofins proprio');
  AssertMoeda(0.65, FModelo.NFSe.PCPAliqPis.Value, 'Aliquota de PIS proprio');
  AssertMoeda(3, FModelo.NFSe.PCPAliqCofins.Value, 'Aliquota de Cofins propria');
  AssertMoeda(9.75, FModelo.NFSe.PCVPis.Value, 'PIS proprio calculado sobre o valor corrigido');
  AssertMoeda(45, FModelo.NFSe.PCVCofins.Value, 'Cofins propria calculada sobre o valor corrigido');
  AssertMoeda(24.75, FModelo.NFSe.VRetPis.Value, 'PIS retido');
  AssertMoeda(114, FModelo.NFSe.VRetCofins.Value, 'Cofins retida');
  AssertMoeda(22.5, FModelo.NFSe.VRetIrrf.Value, 'IRRF retido');
  AssertMoeda(30, FModelo.NFSe.VRetCsll.Value, 'CSLL retida');
  Assert.IsTrue(FModelo.NFSe.VRetCP.IsNull);
  Assert.IsTrue(FModelo.NFSe.TpRetPisCofins = trpiscofinscsllRetido);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSubstituicaoNFSeVirada);

end.
