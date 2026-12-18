unit Test_ChecarPossivelRetencaoNFSeUseCase;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  ChecarPossivelRetencaoNFSeUseCaseUnit,
  IParametrosFiscaisNFSeServiceUnit,
  ParametrosFiscaisNFSeCommandUnit,
  IPedVendaRepositoryUnit,
  OSItemFiscalEtdUnit,
  TipoComunsUnit,
  UpdatePedvendaVinculoNFSeCommandsUnit,
  UpdatePedvendaEmissaoNFSeCommandsUnit,
  UpdatePedvendaVinculoDpsNFSeCommandUnit,
  UpdatePedvendaVinculoNFSeSubstituidaCommandUnit,
  INFSeAgrupamentoServiceUnit,
  IConfiguracaoNFSeServiceUnit,
  ConfiguracaoNFSeModelUnit,
  NFSeTypesUnit,
  CertificadoDigitalConfigUnit,
  WebServiceDFeModelUnit,
  StringNullableUnit,
  CurrencyNullableUnit,
  DateAndTimeNullableUnit,
  ISessionContextUnit,
  StubSessionContextUnit,
  StubConfiguracaoNFSeServiceUnit,
  ICalcularRetenFederalServiceUnit,
  CalcularRetenFederalServiceUnit,
  ICalcularISSQNServiceUnit,
  CalcularISSQNServiceUnit,
  IAplicarRegrasTributosNFSeServiceUnit,
  AplicarRegrasTributosNFSeServiceUnit,
  IDecisaoCortePisCofinsServiceUnit,
  DecisaoCortePisCofinsTypesUnit,
  FakeDecisaoCortePisCofinsServiceUnit,
  TipoRetencaoFederalPJEnumUnit;

type
  TPedVendaRepositoryFake = class(IPedVendaRepository)
  private
    FListarChamadas: Integer;
  public
    constructor Create;
    function ListarItensFiscaisOS(const NumerosOS: TArrayInteger): OSItemFiscalEtdlList; override;
    procedure VincularComNFSe(const Input: UpdatePedvendaVinculoNFSeCommand); override;
    procedure RemoverVinculoComNFSe(const Input: UpdatePedvendaRemoverVinculoNFSeCommand); override;
    procedure AtualizarVinculoEmissaoNFSe(const Input: UpdatePedvendaEmissaoNFSeCommand); override;
    procedure AtualizarVinculoDPS(const Input: UpdatePedvendaVinculoDpsNFSeCommand); override;
    procedure AtualizarVinculoNFSeSubstituicao(
      const Input: UpdatePedvendaVinculoNFSeSubstituidaCommand
    ); override;
    property ListarChamadas: Integer read FListarChamadas;
  end;

  TParametrosFiscaisNFSeStub = class(TInterfacedObject, IParametrosFiscaisNFSeService)
  private
    FResultado: ParametrosFiscaisNFSeResult;
  public
    procedure Configurar(const AResultado: ParametrosFiscaisNFSeResult);
    function Executar(const Input: ParametrosFiscaisNFSeCommand): ParametrosFiscaisNFSeResult;
  end;

  TNFSeAgrupamentoStub = class(TInterfacedObject, INFSeAgrupamentoService)
  private
    FGrupos: NFSeAgrupamentosOS;
  public
    procedure Configurar(const AGrupos: NFSeAgrupamentosOS);
    function AgruparItensParaNFSe(
      const Itens: OSItemFiscalEtdlList; AgruparPorCTribNac: Boolean
    ): NFSeAgrupamentosOS;
  end;

  [TestFixture]
  TTestChecarPossivelRetencaoNFSeUseCase = class
  private
    FSession: ISessionContext;
    FOSRepo: TPedVendaRepositoryFake;
    FConfigService: IConfiguracaoNFSeService;
    FParametrosStub: TParametrosFiscaisNFSeStub;
    FParametros: IParametrosFiscaisNFSeService;
    FAgrupamentoStub: TNFSeAgrupamentoStub;
    FAgrupamento: INFSeAgrupamentoService;
    FCalcularISSQN: ICalcularISSQNService;
    FCalcularRetenFederal: ICalcularRetenFederalService;
    FAplicarRegrasTributos: IAplicarRegrasTributosNFSeService;
    FDecisaoFake: TFakeDecisaoCortePisCofinsService;
    FDecisao: IDecisaoCortePisCofinsService;
    FUseCase: IChecarPossivelRetencaoNFSeUseCase;

    function CriarConfiguracao(ADComptIgualDataAtual: Boolean): ConfiguracaoNFSeModel;
    function CriarParametros(
      const AAliqRetPis, AAliqRetCofins, AAliqRetIrrf, AAliqRetCsll, AAliqRetCP: Currency;
      AIsSimplesNacional: Boolean;
      const ARetsFedCliente: TipoRetencaoFederalPJEnumSet;
      ATipoRetIss: TipoRetencaoISSQNEnum;
      AAliqIssServico: Currency
    ): ParametrosFiscaisNFSeResult;
    function CriarCaso(
      ADComptIgualDataAtual: Boolean;
      const ADataPrestacao: TDate;
      AValorServicos: Currency;
      const AParametros: ParametrosFiscaisNFSeResult
    ): IChecarPossivelRetencaoNFSeUseCase;
    procedure AssertDecididoComDataAtual(const ADataAntes, ADataDepois: TDate);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure NaoDeveIndicarRetencaoQuandoExtintoEZerarPisCofins;

    [Test]
    procedure DeveIndicarRetencaoExtintaQuandoHaIrrf;

    [Test]
    procedure DeveIndicarRetencaoExtintaQuandoHaCsll;

    [Test]
    procedure DeveIndicarRetencaoExtintaQuandoHaCp;

    [Test]
    procedure DeveIndicarRetencaoExtintaQuandoIssForRetido;

    [Test]
    procedure DeveIndicarRetencaoQuandoDecisaoAplicaEHaPis;

    [Test]
    procedure DeveManterComportamentoDe2026QuandoDataAusente;

    [Test]
    procedure DeveManterComportamentoDe2026QuandoMarcoIndisponivel;

    [Test]
    procedure DeveManterComportamentoDe2026QuandoIndicioArt408;

    [Test]
    procedure DeveUsarDataAtualComDComptIgualDataAtualLigado;

    [Test]
    procedure DeveUsarDataAtualMesmoQuandoDComptIgualDataAtualFalso;
  end;

implementation

const
  EMPRESA_ID = 1;
  NUMERO_OS = 10;
  CLIENTE_ID = 20;
  SERVICO_ID = 30;

{ TPedVendaRepositoryFake }

constructor TPedVendaRepositoryFake.Create;
begin
  inherited Create(nil);
end;

function TPedVendaRepositoryFake.ListarItensFiscaisOS(
  const NumerosOS: TArrayInteger
): OSItemFiscalEtdlList;
begin
  Inc(FListarChamadas);
  Result := OSItemFiscalEtdlList.Create();
end;

procedure TPedVendaRepositoryFake.VincularComNFSe(
  const Input: UpdatePedvendaVinculoNFSeCommand);
begin
  raise Exception.Create('Unexpected call to TPedVendaRepositoryFake.VincularComNFSe');
end;

procedure TPedVendaRepositoryFake.RemoverVinculoComNFSe(
  const Input: UpdatePedvendaRemoverVinculoNFSeCommand);
begin
  raise Exception.Create('Unexpected call to TPedVendaRepositoryFake.RemoverVinculoComNFSe');
end;

procedure TPedVendaRepositoryFake.AtualizarVinculoEmissaoNFSe(
  const Input: UpdatePedvendaEmissaoNFSeCommand);
begin
  raise Exception.Create('Unexpected call to TPedVendaRepositoryFake.AtualizarVinculoEmissaoNFSe');
end;

procedure TPedVendaRepositoryFake.AtualizarVinculoDPS(
  const Input: UpdatePedvendaVinculoDpsNFSeCommand);
begin
  raise Exception.Create('Unexpected call to TPedVendaRepositoryFake.AtualizarVinculoDPS');
end;

procedure TPedVendaRepositoryFake.AtualizarVinculoNFSeSubstituicao(
  const Input: UpdatePedvendaVinculoNFSeSubstituidaCommand);
begin
  raise Exception.Create('Unexpected call to TPedVendaRepositoryFake.AtualizarVinculoNFSeSubstituicao');
end;

{ TParametrosFiscaisNFSeStub }

procedure TParametrosFiscaisNFSeStub.Configurar(const AResultado: ParametrosFiscaisNFSeResult);
begin
  FResultado := AResultado;
end;

function TParametrosFiscaisNFSeStub.Executar(
  const Input: ParametrosFiscaisNFSeCommand
): ParametrosFiscaisNFSeResult;
begin
  Result := FResultado;
end;

{ TNFSeAgrupamentoStub }

procedure TNFSeAgrupamentoStub.Configurar(const AGrupos: NFSeAgrupamentosOS);
begin
  FGrupos := AGrupos;
end;

function TNFSeAgrupamentoStub.AgruparItensParaNFSe(
  const Itens: OSItemFiscalEtdlList; AgruparPorCTribNac: Boolean
): NFSeAgrupamentosOS;
begin
  Result := FGrupos;
end;

{ TTestChecarPossivelRetencaoNFSeUseCase }

function TTestChecarPossivelRetencaoNFSeUseCase.CriarConfiguracao(
  ADComptIgualDataAtual: Boolean
): ConfiguracaoNFSeModel;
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
    OpcoesDiscriminacaoModel.Create(False, ADComptIgualDataAtual, sLineBreak),
    OpcoesImpressaoModel.Create(False, ''),
    DateTimeNullable.NullInstance(),
    False
  );
end;

function TTestChecarPossivelRetencaoNFSeUseCase.CriarParametros(
  const AAliqRetPis, AAliqRetCofins, AAliqRetIrrf, AAliqRetCsll, AAliqRetCP: Currency;
  AIsSimplesNacional: Boolean;
  const ARetsFedCliente: TipoRetencaoFederalPJEnumSet;
  ATipoRetIss: TipoRetencaoISSQNEnum;
  AAliqIssServico: Currency
): ParametrosFiscaisNFSeResult;
begin
  Result := ParametrosFiscaisNFSeResult.Create(
    0.65, 3,
    AAliqRetPis, AAliqRetCofins, AAliqRetIrrf, AAliqRetCsll, AAliqRetCP,
    0, 0, AAliqIssServico,
    AIsSimplesNacional, False,
    '', '', '01',
    tiOperacaoTributavel, ATipoRetIss, trpiscofinscsllNaoRetido,
    ARetsFedCliente
  );
end;

function TTestChecarPossivelRetencaoNFSeUseCase.CriarCaso(
  ADComptIgualDataAtual: Boolean;
  const ADataPrestacao: TDate;
  AValorServicos: Currency;
  const AParametros: ParametrosFiscaisNFSeResult
): IChecarPossivelRetencaoNFSeUseCase;
var
  Agrupamentos: NFSeAgrupamentosOS;
  Registros: NFSeRegistroOSArray;
begin
  FConfigService := TStubConfiguracaoNFSeService.Create(CriarConfiguracao(ADComptIgualDataAtual));

  SetLength(Registros, 1);
  Registros[0] := NFSeRegistroOS.Create(NUMERO_OS);
  Registros[0].Acumular(AValorServicos, 0);

  SetLength(Agrupamentos, 1);
  Agrupamentos[0] := NFSeAgrupamentoOS.Create(
    CLIENTE_ID, SERVICO_ID, ADataPrestacao, AValorServicos, 0, '010701', Registros
  );

  FAgrupamentoStub.Configurar(Agrupamentos);
  FParametrosStub.Configurar(AParametros);

  Result := ChecarPossivelRetencaoNFSeUseCase.Create(
    FSession,
    FOSRepo,
    FConfigService,
    FParametros,
    FAgrupamento,
    FCalcularISSQN,
    FCalcularRetenFederal,
    FAplicarRegrasTributos,
    FDecisao
  );
end;

procedure TTestChecarPossivelRetencaoNFSeUseCase.AssertDecididoComDataAtual(
  const ADataAntes, ADataDepois: TDate
);
begin
  Assert.IsTrue(
    (FDecisaoFake.UltimaDataFatoGerador = ADataAntes) or
    (FDecisaoFake.UltimaDataFatoGerador = ADataDepois),
    'Data registrada deve ser a data atual observada antes ou depois de Executar'
  );
end;

procedure TTestChecarPossivelRetencaoNFSeUseCase.Setup;
begin
  FSession := TSessionContextStub.Create(EMPRESA_ID);
  FOSRepo := TPedVendaRepositoryFake.Create;
  FParametrosStub := TParametrosFiscaisNFSeStub.Create;
  FParametros := FParametrosStub;
  FAgrupamentoStub := TNFSeAgrupamentoStub.Create;
  FAgrupamento := FAgrupamentoStub;
  FCalcularISSQN := CalcularISSQNService.Create;
  FCalcularRetenFederal := CalcularRetenFederalService.Create;
  FAplicarRegrasTributos := AplicarRegrasTributosNFSeService.Create;
  FDecisaoFake := TFakeDecisaoCortePisCofinsService.Create;
  FDecisao := FDecisaoFake;
end;

procedure TTestChecarPossivelRetencaoNFSeUseCase.TearDown;
begin
  FUseCase := nil;
  FDecisao := nil;
  FDecisaoFake := nil;
  FAplicarRegrasTributos := nil;
  FCalcularRetenFederal := nil;
  FCalcularISSQN := nil;
  FAgrupamento := nil;
  FAgrupamentoStub := nil;
  FParametros := nil;
  FParametrosStub := nil;
  FConfigService := nil;
  FOSRepo.Free;
  FSession := nil;
end;

procedure TTestChecarPossivelRetencaoNFSeUseCase.NaoDeveIndicarRetencaoQuandoExtintoEZerarPisCofins;
var
  DataAntes, DataDepois: TDate;
  Parametros: ParametrosFiscaisNFSeResult;
begin
  FDecisaoFake.ConfigurarSituacao(scpExtinto);
  Parametros := CriarParametros(
    1.65, 7.6, 0, 0, 0, False,
    [trfIRRF, trfPIS, trfCOFINS, trfCSLL, trfCP], trNaoRetido, 5
  );
  DataAntes := Date;
  FUseCase := CriarCaso(False, EncodeDate(2026, 12, 15), 1000, Parametros);

  Assert.IsFalse(FUseCase.Executar(NUMERO_OS));
  DataDepois := Date;
  Assert.AreEqual(1, FOSRepo.ListarChamadas);
  Assert.AreEqual(1, FDecisaoFake.Chamadas);
  AssertDecididoComDataAtual(DataAntes, DataDepois);
  Assert.AreEqual('Data atual (pré-checagem de retenção)', FDecisaoFake.UltimaOrigemData);
  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = 0);
end;

procedure TTestChecarPossivelRetencaoNFSeUseCase.DeveIndicarRetencaoExtintaQuandoHaIrrf;
var
  DataAntes, DataDepois: TDate;
  Parametros: ParametrosFiscaisNFSeResult;
begin
  FDecisaoFake.ConfigurarSituacao(scpExtinto);
  Parametros := CriarParametros(
    1.65, 7.6, 1.5, 0, 0, False,
    [trfIRRF, trfPIS, trfCOFINS], trNaoRetido, 5
  );
  DataAntes := Date;
  FUseCase := CriarCaso(False, EncodeDate(2026, 12, 15), 1000, Parametros);

  Assert.IsTrue(FUseCase.Executar(NUMERO_OS));
  DataDepois := Date;
  AssertDecididoComDataAtual(DataAntes, DataDepois);
end;

procedure TTestChecarPossivelRetencaoNFSeUseCase.DeveIndicarRetencaoExtintaQuandoHaCsll;
var
  Parametros: ParametrosFiscaisNFSeResult;
begin
  FDecisaoFake.ConfigurarSituacao(scpExtinto);
  Parametros := CriarParametros(
    1.65, 7.6, 0, 2, 0, False,
    [trfIRRF, trfPIS, trfCOFINS, trfCSLL], trNaoRetido, 5
  );
  FUseCase := CriarCaso(False, EncodeDate(2026, 12, 15), 1000, Parametros);

  Assert.IsTrue(FUseCase.Executar(NUMERO_OS));
end;

procedure TTestChecarPossivelRetencaoNFSeUseCase.DeveIndicarRetencaoExtintaQuandoHaCp;
var
  Parametros: ParametrosFiscaisNFSeResult;
begin
  FDecisaoFake.ConfigurarSituacao(scpExtinto);
  Parametros := CriarParametros(
    1.65, 7.6, 0, 0, 2, False,
    [trfPIS, trfCOFINS, trfCP], trNaoRetido, 5
  );
  FUseCase := CriarCaso(False, EncodeDate(2026, 12, 15), 1000, Parametros);

  Assert.IsTrue(FUseCase.Executar(NUMERO_OS));
end;

procedure TTestChecarPossivelRetencaoNFSeUseCase.DeveIndicarRetencaoExtintaQuandoIssForRetido;
var
  Parametros: ParametrosFiscaisNFSeResult;
begin
  FDecisaoFake.ConfigurarSituacao(scpExtinto);
  Parametros := CriarParametros(
    1.65, 7.6, 0, 0, 0, False,
    [trfPIS, trfCOFINS], trRetidoPeloTomador, 5
  );
  FUseCase := CriarCaso(False, EncodeDate(2026, 12, 15), 100, Parametros);

  Assert.IsTrue(FUseCase.Executar(NUMERO_OS));
end;

procedure TTestChecarPossivelRetencaoNFSeUseCase.DeveIndicarRetencaoQuandoDecisaoAplicaEHaPis;
var
  DataAntes, DataDepois: TDate;
  Parametros: ParametrosFiscaisNFSeResult;
begin
  FDecisaoFake.ConfigurarSituacao(scpAplica);
  Parametros := CriarParametros(
    1.65, 7.6, 0, 0, 0, False,
    [trfPIS], trNaoRetido, 5
  );
  DataAntes := Date;
  FUseCase := CriarCaso(False, EncodeDate(2026, 12, 15), 1000, Parametros);

  Assert.IsTrue(FUseCase.Executar(NUMERO_OS));
  DataDepois := Date;
  AssertDecididoComDataAtual(DataAntes, DataDepois);
end;

procedure TTestChecarPossivelRetencaoNFSeUseCase.DeveManterComportamentoDe2026QuandoDataAusente;
var
  DataAntes, DataDepois: TDate;
  Parametros: ParametrosFiscaisNFSeResult;
begin
  FDecisaoFake.ConfigurarSituacao(scpDataAusente);
  Parametros := CriarParametros(
    1.65, 7.6, 0, 0, 0, False,
    [trfPIS], trNaoRetido, 5
  );
  DataAntes := Date;
  FUseCase := CriarCaso(False, EncodeDate(2026, 12, 15), 1000, Parametros);

  Assert.IsTrue(FUseCase.Executar(NUMERO_OS));
  DataDepois := Date;
  AssertDecididoComDataAtual(DataAntes, DataDepois);
end;

procedure TTestChecarPossivelRetencaoNFSeUseCase.DeveManterComportamentoDe2026QuandoMarcoIndisponivel;
var
  Parametros: ParametrosFiscaisNFSeResult;
begin
  FDecisaoFake.ConfigurarSituacao(scpMarcoIndisponivel);
  Parametros := CriarParametros(
    1.65, 7.6, 0, 0, 0, False,
    [trfPIS], trNaoRetido, 5
  );
  FUseCase := CriarCaso(False, EncodeDate(2026, 12, 15), 1000, Parametros);

  Assert.IsTrue(FUseCase.Executar(NUMERO_OS));
end;

procedure TTestChecarPossivelRetencaoNFSeUseCase.DeveManterComportamentoDe2026QuandoIndicioArt408;
var
  Parametros: ParametrosFiscaisNFSeResult;
begin
  FDecisaoFake.ConfigurarSituacao(scpIndicioArt408);
  Parametros := CriarParametros(
    1.65, 7.6, 0, 0, 0, False,
    [trfPIS], trNaoRetido, 5
  );
  FUseCase := CriarCaso(False, EncodeDate(2026, 12, 15), 1000, Parametros);

  Assert.IsTrue(FUseCase.Executar(NUMERO_OS));
  Assert.IsTrue(FDecisaoFake.UltimaDataIndicio = 0);
end;

procedure TTestChecarPossivelRetencaoNFSeUseCase.DeveUsarDataAtualComDComptIgualDataAtualLigado;
var
  DataAntes, DataDepois: TDate;
  Parametros: ParametrosFiscaisNFSeResult;
begin
  FDecisaoFake.ConfigurarSituacao(scpAplica);
  Parametros := CriarParametros(
    1.65, 7.6, 0, 0, 0, False,
    [trfPIS], trNaoRetido, 5
  );
  DataAntes := Date;
  FUseCase := CriarCaso(True, EncodeDate(2020, 5, 5), 1000, Parametros);

  Assert.IsTrue(FUseCase.Executar(NUMERO_OS));
  DataDepois := Date;
  AssertDecididoComDataAtual(DataAntes, DataDepois);
  Assert.IsFalse(
    FDecisaoFake.UltimaDataFatoGerador = EncodeDate(2020, 5, 5),
    'A data de prestação da O.S. não deve ser usada na decisão'
  );
end;

procedure TTestChecarPossivelRetencaoNFSeUseCase.DeveUsarDataAtualMesmoQuandoDComptIgualDataAtualFalso;
var
  DataAntes, DataDepois: TDate;
  Parametros: ParametrosFiscaisNFSeResult;
begin
  FDecisaoFake.ConfigurarSituacao(scpAplica);
  Parametros := CriarParametros(
    1.65, 7.6, 0, 0, 0, False,
    [trfPIS], trNaoRetido, 5
  );
  DataAntes := Date;
  FUseCase := CriarCaso(False, EncodeDate(2026, 3, 15), 1000, Parametros);

  Assert.IsTrue(FUseCase.Executar(NUMERO_OS));
  DataDepois := Date;
  AssertDecididoComDataAtual(DataAntes, DataDepois);
  Assert.IsFalse(
    FDecisaoFake.UltimaDataFatoGerador = EncodeDate(2026, 3, 15),
    'A data de prestação da O.S. não deve ser usada na decisão'
  );
end;

initialization
  TDUnitX.RegisterTestFixture(TTestChecarPossivelRetencaoNFSeUseCase);

end.
