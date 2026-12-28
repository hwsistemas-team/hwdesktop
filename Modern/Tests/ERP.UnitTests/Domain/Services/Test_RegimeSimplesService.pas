unit Test_RegimeSimplesService;

interface

uses
  DUnitX.TestFramework,
  Contnrs,
  ValidationEntityOutputUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit,
  RegimeSimplesServiceUnit;

type
  TCenarioRegimes = class
  private
    FExistentes: RegimeSimplesEtdList;
    FRascunhos: TObjectList;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Existe(const AId: string; AInicio: TDate; AFim: TDateTime;
      ARegime: RegimeApuracaoSimples = rasIbsCbsNoDAS);
    function Rascunho(const AId: string; AInicio: TDate; AFim: TDateTime;
      ARegime: RegimeApuracaoSimples = rasIbsCbsNoDAS): RegimeSimplesEtd;
    function Planejar(const ARascunho: RegimeSimplesEtd): PlanoGravacaoRegime;

    property Existentes: RegimeSimplesEtdList read FExistentes;
  end;

  [TestFixture]
  TTestRegimeSimplesSobreposicao = class
  private
    FCenario: TCenarioRegimes;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveAceitarVigenciasDisjuntasConsecutivas;

    [Test]
    procedure DeveRejeitarQuandoFimDaAnteriorIgualAoInicioDaNova;

    [Test]
    procedure DeveRejeitarNovoInicioDentroDeVigenciaFechada;

    [Test]
    procedure DeveRejeitarNovaVigenciaContidaEmExistente;

    [Test]
    procedure DeveRejeitarNovaAbertaAnteriorAVigenciaFuturaFechada;

    [Test]
    procedure DeveEncerrarVigenciaAbertaFuturaNaVesperaDoNovoInicio;

    [Test]
    procedure DeveEncerrarVigenciaAbertaIniciadaERequerGerente;

    [Test]
    procedure DeveAceitarInicioRetroativoEEncerrarVigenciaIniciadaNaVespera;

    [Test]
    procedure DeveRejeitarInicioIgualOuAnteriorAoDaVigenciaAberta;

    [Test]
    procedure DeveRejeitarAlterarFuturaParaSobreporOutra;

    [Test]
    procedure NaoDeveConflitarVigenciaFuturaAlteradaComElaMesma;

    [Test]
    procedure DeveCitarEmpresaEPeriodosNaMensagemDeSobreposicao;

    [Test]
    procedure DeveRejeitarQuandoHaMaisDeUmaVigenciaAberta;
  end;

  [TestFixture]
  TTestRegimeSimplesEstadoEFim = class
  private
    FCenario: TCenarioRegimes;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveClassificarFuturaQuandoInicioEPosteriorAHoje;

    [Test]
    procedure DeveClassificarIniciadaAbertaNoDiaDeHoje;

    [Test]
    procedure DeveClassificarIniciadaAbertaQuandoInicioEAnteriorAHoje;

    [Test]
    procedure DeveClassificarIniciadaComFimQuandoHaFim;

    [Test]
    procedure DevePermitirExcluirSomenteVigenciaComMaiorInicio;

    [Test]
    procedure DeveRejeitarFimInformadoNaInclusao;

    [Test]
    procedure DeveRejeitarRegimeNaoDefinido;

    [Test]
    procedure DeveRejeitarInicioNaoInformado;

    [Test]
    procedure DeveAceitarInicioRetroativoQuandoNaoHaVigenciaAberta;

    [Test]
    procedure DevePermitirAlteracaoDeVigenciaIniciadaComFim;

    [Test]
    procedure DevePermitirAlterarRegimeDeVigenciaIniciadaAberta;

    [Test]
    procedure DevePermitirAlterarInicioDeVigenciaIniciadaAberta;

    [Test]
    procedure DeveInformarImpactoManualAoEncerrarVigenciaNaAlteracao;

    [Test]
    procedure DeveInformarImpactoRemoverFimQuandoNaoHaVigenciaPosterior;

    [Test]
    procedure DeveRejeitarRemoverFimQuandoExisteVigenciaPosterior;

    [Test]
    procedure DeveRejeitarRemoverFimQuandoExisteOutraVigenciaAberta;

    [Test]
    procedure DeveRejeitarAlteracaoDeVigenciaInexistente;

    [Test]
    procedure DeveInformarImpactoApenasQuandoHaImpactoDeVigencia;

    [Test]
    procedure DeveRejeitarAlteracaoComFimAnteriorAoNovoInicio;

    [Test]
    procedure DeveRejeitarAlteracaoQueSobrepoeVigenciaSeguintePeloFim;
  end;

  [TestFixture]
  TTestRegimeSimplesMudancaRegime = class
  private
    FCenario: TCenarioRegimes;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveRejeitarMudancaDeRegimeForaDeJaneiroEJulho;

    [Test]
    procedure DeveRejeitarMudancaDeRegimeNaAlteracaoForaDeJaneiroEJulho;

    [Test]
    procedure DeveAceitarMudancaDeRegimeEmPrimeiroDeJaneiro;

    [Test]
    procedure DeveAceitarMudancaDeRegimeEmPrimeiroDeJulho;

    [Test]
    procedure DeveRejeitarPrimeiroRegistroForaDeJaneiroOuJulho;

    [Test]
    procedure DeveRejeitarMesmoRegimeForaDeJaneiroOuJulho;

    [Test]
    procedure DeveAceitarMudancaDeRegimeEmPrimeiroDeJulhoNaAlteracao;

    [Test]
    procedure DeveRejeitarMesmoRegimeNaAlteracaoForaDeJaneiroOuJulho;

    [Test]
    procedure DeveRejeitarFimDeVigenciaForaDeJunhoOuDezembro;
  end;

  [TestFixture]
  TTestRegimeSimplesResolucao = class
  private
    FLista: RegimeSimplesEtdList;
    procedure Existe(const AId: string; AInicio: TDate; AFim: TDateTime; ARegime: RegimeApuracaoSimples);
    procedure VerificarHabilitadoEmQualquerData(ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
      ARegime: RegimeApuracaoSimples);
    function Resolver(ADataFiscal: TDate): ResultadoRegimeSimples;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveFicarDesligadoNaVesperaDoInicio;

    [Test]
    procedure DeveHabilitarNoDiaDoInicio;

    [Test]
    procedure DeveHabilitarNoDiaDoFim;

    [Test]
    procedure DeveFicarDesligadoNoDiaSeguinteAoFim;

    [Test]
    procedure DeveFicarDesligadoSemExcecaoQuandoNaoHaVigencia;

    [Test]
    procedure DeveInformarErroQuandoDuasVigenciasCobremAData;

    [Test]
    procedure DeveInformarErroQuandoRegimeEInvalido;

    [Test]
    procedure DeveInformarErroQuandoFimEAnteriorAoInicio;

    [Test]
    procedure DeveHabilitarEmQualquerDataQuandoRegimeETipoSaoIncoerentes;

    [Test]
    procedure DeveHabilitarCadaParDeRegimeETipoGravado;

    [Test]
    procedure DeveHabilitarComCadaUmDosRegimes;

    [Test]
    procedure DeveDevolverRegimeAntigoParaDataAnteriorAMudanca;

    [Test]
    procedure DeveResponderHabilitadoSomenteQuandoSituacaoEHabilitado;
  end;

implementation

uses
  SysUtils,
  StubRegimesSimplesRepositoryUnit;

const
  EMPRESA_ID = 1;
  EMPRESA_TEXTO = 'Alfa';
  CRT_SIMPLES = 1;

function Hoje: TDate;
begin
  Result := DataDeTeste(2026, 12, 2);
end;

function Mensagens(const AValidation: ValidationEntityOutput): string;
var
  indice: Integer;
begin
  Result := '';

  for indice := 0 to High(AValidation.Validations) do
    Result := Result + AValidation.Validations[indice].Detail + ' | ';
end;

procedure ContemTexto(const ATexto, AFragmento: string);
begin
  Assert.IsTrue(Pos(AFragmento, ATexto) > 0, 'Esperado "' + AFragmento + '" em: ' + ATexto);
end;

procedure MesmoDia(AEsperado, AAtual: TDate);
begin
  Assert.IsTrue(Trunc(AEsperado) = Trunc(AAtual),
    'Esperado ' + DateToStr(AEsperado) + ' e obtido ' + DateToStr(AAtual));
end;

{ TCenarioRegimes }

constructor TCenarioRegimes.Create;
begin
  inherited Create;

  FExistentes := RegimeSimplesEtdList.Create;
  FRascunhos := TObjectList.Create(True);
end;

destructor TCenarioRegimes.Destroy;
begin
  FRascunhos.Free;
  FExistentes.Free;
  inherited;
end;

procedure TCenarioRegimes.Existe(const AId: string; AInicio: TDate; AFim: TDateTime;
  ARegime: RegimeApuracaoSimples);
begin
  FExistentes.Add(NovaVigenciaDeTeste(AId, EMPRESA_ID, AInicio, AFim, ARegime));
end;

function TCenarioRegimes.Rascunho(const AId: string; AInicio: TDate; AFim: TDateTime;
  ARegime: RegimeApuracaoSimples): RegimeSimplesEtd;
begin
  Result := NovaVigenciaDeTeste(AId, EMPRESA_ID, AInicio, AFim, ARegime);
  FRascunhos.Add(Result);
end;

function TCenarioRegimes.Planejar(const ARascunho: RegimeSimplesEtd): PlanoGravacaoRegime;
begin
  Result := RegimeSimplesService.Planejar(ARascunho, FExistentes, Hoje, EMPRESA_TEXTO, CRT_SIMPLES);
end;

{ TTestRegimeSimplesSobreposicao }

procedure TTestRegimeSimplesSobreposicao.Setup;
begin
  FCenario := TCenarioRegimes.Create;
end;

procedure TTestRegimeSimplesSobreposicao.TearDown;
begin
  FCenario.Free;
end;

procedure TTestRegimeSimplesSobreposicao.DeveAceitarVigenciasDisjuntasConsecutivas;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('E1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 6, 30));
  FCenario.Existe('E2', DataDeTeste(2028, 1, 1), DataDeTeste(2028, 12, 31));

  plano := FCenario.Planejar(FCenario.Rascunho('E2', DataDeTeste(2027, 7, 1), DataDeTeste(2028, 12, 31)));
  Assert.IsTrue(plano.Validation.IsValid(), 'Posterior consecutiva: ' + Mensagens(plano.Validation));
end;

procedure TTestRegimeSimplesSobreposicao.DeveRejeitarQuandoFimDaAnteriorIgualAoInicioDaNova;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('E1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 7, 1));
  FCenario.Existe('E2', DataDeTeste(2028, 1, 1), DataDeTeste(2028, 12, 31));

  plano := FCenario.Planejar(FCenario.Rascunho('E2', DataDeTeste(2027, 7, 1), DataDeTeste(2028, 12, 31)));

  Assert.IsFalse(plano.Validation.IsValid());
  ContemTexto(Mensagens(plano.Validation), 'se sobrepõe');
end;

procedure TTestRegimeSimplesSobreposicao.DeveRejeitarNovoInicioDentroDeVigenciaFechada;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('E1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31));
  FCenario.Existe('E2', DataDeTeste(2028, 1, 1), DataDeTeste(2028, 12, 31));

  plano := FCenario.Planejar(FCenario.Rascunho('E2', DataDeTeste(2027, 7, 1), DataDeTeste(2028, 12, 31)));

  Assert.IsFalse(plano.Validation.IsValid());
  ContemTexto(Mensagens(plano.Validation), 'se sobrepõe');
end;

procedure TTestRegimeSimplesSobreposicao.DeveRejeitarNovaVigenciaContidaEmExistente;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('E1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31));

  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2027, 7, 1), SEM_FIM));

  Assert.IsFalse(plano.Validation.IsValid());
  ContemTexto(Mensagens(plano.Validation), 'se sobrepõe');
end;

procedure TTestRegimeSimplesSobreposicao.DeveRejeitarNovaAbertaAnteriorAVigenciaFuturaFechada;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('E1', DataDeTeste(2027, 7, 1), DataDeTeste(2027, 12, 31));

  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM));

  Assert.IsFalse(plano.Validation.IsValid());
  ContemTexto(Mensagens(plano.Validation), 'se sobrepõe');
end;

procedure TTestRegimeSimplesSobreposicao.DeveEncerrarVigenciaAbertaFuturaNaVesperaDoNovoInicio;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('A1', DataDeTeste(2027, 1, 1), SEM_FIM);

  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2027, 7, 1), SEM_FIM, rasAmbosRegulares));

  Assert.IsTrue(plano.Validation.IsValid(), Mensagens(plano.Validation));
  Assert.AreEqual('A1', plano.EncerrarVigenciaId);
  MesmoDia(DataDeTeste(2027, 6, 30), plano.NovoFim);
  Assert.IsTrue(plano.Impacto = isrNenhum);
end;

procedure TTestRegimeSimplesSobreposicao.DeveEncerrarVigenciaAbertaIniciadaERequerGerente;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('A1', DataDeTeste(2026, 1, 1), SEM_FIM);

  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM, rasAmbosRegulares));

  Assert.IsTrue(plano.Validation.IsValid(), Mensagens(plano.Validation));
  Assert.AreEqual('A1', plano.EncerrarVigenciaId);
  MesmoDia(DataDeTeste(2026, 12, 31), plano.NovoFim);
  Assert.IsTrue(plano.Impacto = isrEncerraVigenciaIniciada);
  ContemTexto(plano.Aviso, '31/12/2026');
  ContemTexto(plano.Aviso, 'Alfa');
end;

procedure TTestRegimeSimplesSobreposicao.DeveAceitarInicioRetroativoEEncerrarVigenciaIniciadaNaVespera;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('A1', DataDeTeste(2026, 1, 1), SEM_FIM);

  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2026, 7, 1), SEM_FIM));
  Assert.IsTrue(plano.Validation.IsValid(), 'Inicio retroativo: ' + Mensagens(plano.Validation));
  Assert.AreEqual('A1', plano.EncerrarVigenciaId);
  MesmoDia(DataDeTeste(2026, 6, 30), plano.NovoFim);
  Assert.IsTrue(plano.Impacto = isrEncerraVigenciaIniciada);
  ContemTexto(plano.Aviso, '30/06/2026');

  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2025, 7, 1), SEM_FIM));
  Assert.IsFalse(plano.Validation.IsValid());
  Assert.AreEqual('', plano.EncerrarVigenciaId);
end;

procedure TTestRegimeSimplesSobreposicao.DeveRejeitarInicioIgualOuAnteriorAoDaVigenciaAberta;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('A1', DataDeTeste(2027, 1, 1), SEM_FIM);

  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM));
  Assert.IsFalse(plano.Validation.IsValid(), 'Inicio igual ao da aberta');
  ContemTexto(Mensagens(plano.Validation), 'já existe uma vigência aberta');

  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2026, 7, 1), SEM_FIM));
  Assert.IsFalse(plano.Validation.IsValid(), 'Inicio anterior ao da aberta');
  ContemTexto(Mensagens(plano.Validation), 'já existe uma vigência aberta');
end;

procedure TTestRegimeSimplesSobreposicao.DeveRejeitarAlterarFuturaParaSobreporOutra;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('E1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 6, 30));
  FCenario.Existe('E2', DataDeTeste(2027, 7, 1), DataDeTeste(2027, 12, 31));

  plano := FCenario.Planejar(FCenario.Rascunho('E2', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31)));

  Assert.IsFalse(plano.Validation.IsValid());
  ContemTexto(Mensagens(plano.Validation), 'se sobrepõe');
end;

procedure TTestRegimeSimplesSobreposicao.NaoDeveConflitarVigenciaFuturaAlteradaComElaMesma;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('E1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 6, 30), rasAmbosRegulares);
  FCenario.Existe('E2', DataDeTeste(2027, 7, 1), DataDeTeste(2027, 12, 31), rasIbsCbsNoDAS);

  plano := FCenario.Planejar(FCenario.Rascunho('E2', DataDeTeste(2027, 7, 1), DataDeTeste(2027, 12, 31),
    rasAmbosRegulares));

  Assert.IsTrue(plano.Validation.IsValid(), Mensagens(plano.Validation));
  Assert.IsTrue(plano.Impacto = isrNenhum);
  Assert.AreEqual('', plano.EncerrarVigenciaId);
end;

procedure TTestRegimeSimplesSobreposicao.DeveCitarEmpresaEPeriodosNaMensagemDeSobreposicao;
var
  plano: PlanoGravacaoRegime;
  texto: string;
begin
  FCenario.Existe('E1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31));

  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2027, 7, 1), SEM_FIM));

  Assert.IsFalse(plano.Validation.IsValid());
  texto := Mensagens(plano.Validation);
  ContemTexto(texto, 'Empresa Alfa');
  ContemTexto(texto, '01/07/2027');
  ContemTexto(texto, '01/01/2027');
  ContemTexto(texto, '31/12/2027');
end;

procedure TTestRegimeSimplesSobreposicao.DeveRejeitarQuandoHaMaisDeUmaVigenciaAberta;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('A1', DataDeTeste(2027, 1, 1), SEM_FIM);
  FCenario.Existe('A2', DataDeTeste(2027, 7, 1), SEM_FIM);

  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2028, 1, 1), SEM_FIM));

  Assert.IsFalse(plano.Validation.IsValid());
  ContemTexto(Mensagens(plano.Validation), 'Empresa Alfa');
  Assert.AreEqual('', plano.EncerrarVigenciaId);
end;

{ TTestRegimeSimplesEstadoEFim }

procedure TTestRegimeSimplesEstadoEFim.Setup;
begin
  FCenario := TCenarioRegimes.Create;
end;

procedure TTestRegimeSimplesEstadoEFim.TearDown;
begin
  FCenario.Free;
end;

procedure TTestRegimeSimplesEstadoEFim.DeveClassificarFuturaQuandoInicioEPosteriorAHoje;
begin
  Assert.IsTrue(RegimeSimplesService.ClassificarEstado(
    FCenario.Rascunho('', Hoje + 1, SEM_FIM), Hoje) = evsFutura);
  Assert.IsTrue(RegimeSimplesService.ClassificarEstado(
    FCenario.Rascunho('', Hoje + 1, Hoje + 30), Hoje) = evsFutura);
end;

procedure TTestRegimeSimplesEstadoEFim.DeveClassificarIniciadaAbertaNoDiaDeHoje;
begin
  Assert.IsTrue(RegimeSimplesService.ClassificarEstado(
    FCenario.Rascunho('', Hoje, SEM_FIM), Hoje) = evsIniciadaAberta);
end;

procedure TTestRegimeSimplesEstadoEFim.DeveClassificarIniciadaAbertaQuandoInicioEAnteriorAHoje;
begin
  Assert.IsTrue(RegimeSimplesService.ClassificarEstado(
    FCenario.Rascunho('', Hoje - 1, SEM_FIM), Hoje) = evsIniciadaAberta);
end;

procedure TTestRegimeSimplesEstadoEFim.DeveClassificarIniciadaComFimQuandoHaFim;
begin
  Assert.IsTrue(RegimeSimplesService.ClassificarEstado(
    FCenario.Rascunho('', Hoje - 1, Hoje + 10), Hoje) = evsIniciadaComFim);
  Assert.IsTrue(RegimeSimplesService.ClassificarEstado(
    FCenario.Rascunho('', Hoje, Hoje), Hoje) = evsIniciadaComFim);
end;

procedure TTestRegimeSimplesEstadoEFim.DevePermitirExcluirSomenteVigenciaComMaiorInicio;
begin
  FCenario.Existe('A1', Hoje - 10, Hoje - 1);
  FCenario.Existe('A2', Hoje, SEM_FIM);

  Assert.IsFalse(RegimeSimplesService.PodeExcluir(RegimeSimplesEtd(FCenario.Existentes[0]), FCenario.Existentes));
  Assert.IsTrue(RegimeSimplesService.PodeExcluir(RegimeSimplesEtd(FCenario.Existentes[1]), FCenario.Existentes));
end;

procedure TTestRegimeSimplesEstadoEFim.DeveRejeitarFimInformadoNaInclusao;
var
  plano: PlanoGravacaoRegime;
begin
  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31)));

  Assert.IsFalse(plano.Validation.IsValid());
  ContemTexto(Mensagens(plano.Validation), 'Não informe o fim da vigência');
end;

procedure TTestRegimeSimplesEstadoEFim.DeveRejeitarRegimeNaoDefinido;
var
  plano: PlanoGravacaoRegime;
begin
  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM, rasNaoDefinido));

  Assert.IsFalse(plano.Validation.IsValid());
  ContemTexto(Mensagens(plano.Validation), 'Informe o regime IBS/CBS (NFS-e) no Simples Nacional.');
end;

procedure TTestRegimeSimplesEstadoEFim.DeveRejeitarInicioNaoInformado;
var
  plano: PlanoGravacaoRegime;
begin
  plano := FCenario.Planejar(FCenario.Rascunho('', 0, SEM_FIM));

  Assert.IsFalse(plano.Validation.IsValid());
end;

procedure TTestRegimeSimplesEstadoEFim.DeveAceitarInicioRetroativoQuandoNaoHaVigenciaAberta;
var
  plano: PlanoGravacaoRegime;
begin
  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2026, 7, 1), SEM_FIM));

  Assert.IsTrue(plano.Validation.IsValid(), Mensagens(plano.Validation));
  Assert.IsTrue(plano.Impacto = isrNenhum);
  Assert.AreEqual('', plano.EncerrarVigenciaId);
end;

procedure TTestRegimeSimplesEstadoEFim.DevePermitirAlteracaoDeVigenciaIniciadaComFim;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('C1', DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31));

  plano := FCenario.Planejar(FCenario.Rascunho('C1', DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31)));

  Assert.IsTrue(plano.Validation.IsValid(), Mensagens(plano.Validation));
  Assert.IsTrue(plano.Impacto = isrNenhum);
end;

procedure TTestRegimeSimplesEstadoEFim.DevePermitirAlterarRegimeDeVigenciaIniciadaAberta;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('A1', DataDeTeste(2026, 1, 1), SEM_FIM, rasIbsCbsNoDAS);

  plano := FCenario.Planejar(FCenario.Rascunho('A1', DataDeTeste(2026, 1, 1), SEM_FIM,
    rasAmbosRegulares));

  Assert.IsTrue(plano.Validation.IsValid(), Mensagens(plano.Validation));
  Assert.IsTrue(plano.Impacto = isrNenhum);
end;

procedure TTestRegimeSimplesEstadoEFim.DevePermitirAlterarInicioDeVigenciaIniciadaAberta;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('A1', DataDeTeste(2026, 1, 1), SEM_FIM);

  plano := FCenario.Planejar(FCenario.Rascunho('A1', DataDeTeste(2026, 7, 1), SEM_FIM));

  Assert.IsTrue(plano.Validation.IsValid(), Mensagens(plano.Validation));
  Assert.IsTrue(plano.Impacto = isrNenhum);
end;

procedure TTestRegimeSimplesEstadoEFim.DeveInformarImpactoManualAoEncerrarVigenciaNaAlteracao;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('A1', DataDeTeste(2026, 1, 1), SEM_FIM);

  plano := FCenario.Planejar(FCenario.Rascunho('A1', DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31)));

  Assert.IsTrue(plano.Validation.IsValid(), Mensagens(plano.Validation));
  Assert.IsTrue(plano.Impacto = isrEncerraVigenciaManual);
  ContemTexto(plano.Aviso, '31/12/2026');
end;

procedure TTestRegimeSimplesEstadoEFim.DeveInformarImpactoRemoverFimQuandoNaoHaVigenciaPosterior;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('C1', DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31));

  plano := FCenario.Planejar(FCenario.Rascunho('C1', DataDeTeste(2026, 1, 1), SEM_FIM));

  Assert.IsTrue(plano.Validation.IsValid(), Mensagens(plano.Validation));
  Assert.IsTrue(plano.Impacto = isrRemoveFimVigencia);
  ContemTexto(plano.Aviso, 'removido');
end;

procedure TTestRegimeSimplesEstadoEFim.DeveRejeitarRemoverFimQuandoExisteVigenciaPosterior;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('C1', DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31));
  FCenario.Existe('C2', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 6, 30));

  plano := FCenario.Planejar(FCenario.Rascunho('C1', DataDeTeste(2026, 1, 1), SEM_FIM));

  Assert.IsFalse(plano.Validation.IsValid());
  Assert.IsTrue(plano.Impacto = isrNenhum);
  ContemTexto(Mensagens(plano.Validation), 'vigência posterior');
end;

procedure TTestRegimeSimplesEstadoEFim.DeveRejeitarRemoverFimQuandoExisteOutraVigenciaAberta;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('A0', DataDeTeste(2025, 1, 1), SEM_FIM);
  FCenario.Existe('C1', DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31));

  plano := FCenario.Planejar(FCenario.Rascunho('C1', DataDeTeste(2026, 1, 1), SEM_FIM));

  Assert.IsFalse(plano.Validation.IsValid());
  Assert.IsTrue(plano.Impacto = isrNenhum);
  Assert.AreEqual('FimVigencia', plano.Validation.Validations[0].FieldName);
  ContemTexto(Mensagens(plano.Validation), 'outra vigência aberta');
end;

procedure TTestRegimeSimplesEstadoEFim.DeveRejeitarAlteracaoDeVigenciaInexistente;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('E1', DataDeTeste(2027, 1, 1), SEM_FIM);

  plano := FCenario.Planejar(FCenario.Rascunho('INEXISTENTE', DataDeTeste(2027, 1, 1), SEM_FIM));

  Assert.IsFalse(plano.Validation.IsValid());
end;

procedure TTestRegimeSimplesEstadoEFim.DeveInformarImpactoApenasQuandoHaImpactoDeVigencia;
var
  plano: PlanoGravacaoRegime;
begin
  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM));
  Assert.IsTrue(plano.Validation.IsValid(), 'Registrar sem vigencia aberta: ' + Mensagens(plano.Validation));
  Assert.IsTrue(plano.Impacto = isrNenhum, 'Registrar sem vigencia aberta');

  FCenario.Existe('F1', DataDeTeste(2027, 1, 1), SEM_FIM);
  plano := FCenario.Planejar(FCenario.Rascunho('F1', DataDeTeste(2027, 7, 1), SEM_FIM));
  Assert.IsTrue(plano.Validation.IsValid(), 'Alterar vigencia futura sem mexer no fim: ' + Mensagens(plano.Validation));
  Assert.IsTrue(plano.Impacto = isrNenhum, 'Alterar vigencia futura sem mexer no fim');

  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2027, 7, 1), SEM_FIM));
  Assert.IsTrue(plano.Validation.IsValid(), 'Registrar sobre aberta futura: ' + Mensagens(plano.Validation));
  Assert.IsTrue(plano.Impacto = isrNenhum, 'Registrar sobre aberta futura');

  FCenario.Existe('A1', DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31));
  plano := FCenario.Planejar(FCenario.Rascunho('A1', DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31)));
  Assert.IsTrue(plano.Validation.IsValid(), 'Alterar iniciada mantendo mesmo fim: ' + Mensagens(plano.Validation));
  Assert.IsTrue(plano.Impacto = isrNenhum, 'Alterar iniciada mantendo mesmo fim');
end;

procedure TTestRegimeSimplesEstadoEFim.DeveRejeitarAlteracaoComFimAnteriorAoNovoInicio;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('F1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31));

  plano := FCenario.Planejar(FCenario.Rascunho('F1', DataDeTeste(2027, 7, 1), DataDeTeste(2027, 6, 30)));

  Assert.IsFalse(plano.Validation.IsValid());
  Assert.IsTrue(plano.Impacto = isrNenhum);
end;

procedure TTestRegimeSimplesEstadoEFim.DeveRejeitarAlteracaoQueSobrepoeVigenciaSeguintePeloFim;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('F1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 6, 30));
  FCenario.Existe('F2', DataDeTeste(2027, 7, 1), SEM_FIM);

  plano := FCenario.Planejar(FCenario.Rascunho('F1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31)));

  Assert.IsFalse(plano.Validation.IsValid());
  Assert.AreEqual('FimVigencia', plano.Validation.Validations[0].FieldName);
end;

{ TTestRegimeSimplesMudancaRegime }

procedure TTestRegimeSimplesMudancaRegime.Setup;
begin
  FCenario := TCenarioRegimes.Create;
end;

procedure TTestRegimeSimplesMudancaRegime.TearDown;
begin
  FCenario.Free;
end;

procedure TTestRegimeSimplesMudancaRegime.DeveRejeitarMudancaDeRegimeForaDeJaneiroEJulho;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('A1', DataDeTeste(2027, 1, 1), SEM_FIM, rasIbsCbsNoDAS);

  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2027, 3, 1), SEM_FIM, rasAmbosRegulares));

  Assert.IsFalse(plano.Validation.IsValid());
  ContemTexto(Mensagens(plano.Validation), '01/01 ou 01/07');

  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2027, 7, 2), SEM_FIM, rasAmbosRegulares));

  Assert.IsFalse(plano.Validation.IsValid());
  ContemTexto(Mensagens(plano.Validation), '01/01 ou 01/07');
end;

procedure TTestRegimeSimplesMudancaRegime.DeveRejeitarMudancaDeRegimeNaAlteracaoForaDeJaneiroEJulho;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('E1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 3, 31), rasIbsCbsNoDAS);
  FCenario.Existe('E2', DataDeTeste(2027, 4, 1), SEM_FIM, rasIbsCbsNoDAS);

  plano := FCenario.Planejar(FCenario.Rascunho('E2', DataDeTeste(2027, 5, 1), SEM_FIM, rasAmbosRegulares));

  Assert.IsFalse(plano.Validation.IsValid());
  ContemTexto(Mensagens(plano.Validation), '01/01 ou 01/07');
end;

procedure TTestRegimeSimplesMudancaRegime.DeveAceitarMudancaDeRegimeEmPrimeiroDeJaneiro;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('A1', DataDeTeste(2026, 1, 1), SEM_FIM, rasIbsCbsNoDAS);

  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM, rasAmbosRegulares));

  Assert.IsTrue(plano.Validation.IsValid(), Mensagens(plano.Validation));
  Assert.AreEqual('A1', plano.EncerrarVigenciaId);
  MesmoDia(DataDeTeste(2026, 12, 31), plano.NovoFim);
end;

procedure TTestRegimeSimplesMudancaRegime.DeveAceitarMudancaDeRegimeEmPrimeiroDeJulho;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('A1', DataDeTeste(2027, 1, 1), SEM_FIM, rasIbsCbsNoDAS);

  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2027, 7, 1), SEM_FIM, rasAmbosRegulares));

  Assert.IsTrue(plano.Validation.IsValid(), Mensagens(plano.Validation));
  Assert.AreEqual('A1', plano.EncerrarVigenciaId);
  MesmoDia(DataDeTeste(2027, 6, 30), plano.NovoFim);
end;

procedure TTestRegimeSimplesMudancaRegime.DeveRejeitarPrimeiroRegistroForaDeJaneiroOuJulho;
var
  plano: PlanoGravacaoRegime;
begin
  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2027, 3, 15), SEM_FIM, rasAmbosRegulares));

  Assert.IsFalse(plano.Validation.IsValid());
  ContemTexto(Mensagens(plano.Validation), '01/01 ou 01/07');
end;

procedure TTestRegimeSimplesMudancaRegime.DeveRejeitarMesmoRegimeForaDeJaneiroOuJulho;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('A1', DataDeTeste(2027, 1, 1), SEM_FIM, rasAmbosRegulares);

  plano := FCenario.Planejar(FCenario.Rascunho('', DataDeTeste(2027, 3, 1), SEM_FIM, rasAmbosRegulares));

  Assert.IsFalse(plano.Validation.IsValid());
  ContemTexto(Mensagens(plano.Validation), '01/01 ou 01/07');
end;

procedure TTestRegimeSimplesMudancaRegime.DeveAceitarMudancaDeRegimeEmPrimeiroDeJulhoNaAlteracao;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('E1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 6, 30), rasIbsCbsNoDAS);
  FCenario.Existe('E2', DataDeTeste(2027, 7, 1), SEM_FIM, rasIbsCbsNoDAS);

  plano := FCenario.Planejar(FCenario.Rascunho('E2', DataDeTeste(2027, 7, 1), SEM_FIM, rasAmbosRegulares));

  Assert.IsTrue(plano.Validation.IsValid(), Mensagens(plano.Validation));
end;

procedure TTestRegimeSimplesMudancaRegime.DeveRejeitarMesmoRegimeNaAlteracaoForaDeJaneiroOuJulho;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('E1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 6, 30), rasIbsCbsNoDAS);
  FCenario.Existe('E2', DataDeTeste(2027, 7, 1), SEM_FIM, rasIbsCbsNoDAS);

  plano := FCenario.Planejar(FCenario.Rascunho('E2', DataDeTeste(2027, 8, 1), SEM_FIM, rasIbsCbsNoDAS));

  Assert.IsFalse(plano.Validation.IsValid());
  ContemTexto(Mensagens(plano.Validation), '01/01 ou 01/07');
end;

procedure TTestRegimeSimplesMudancaRegime.DeveRejeitarFimDeVigenciaForaDeJunhoOuDezembro;
var
  plano: PlanoGravacaoRegime;
begin
  FCenario.Existe('A1', DataDeTeste(2027, 1, 1), SEM_FIM, rasIbsCbsNoDAS);

  plano := FCenario.Planejar(FCenario.Rascunho('A1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 3, 31), rasIbsCbsNoDAS));

  Assert.IsFalse(plano.Validation.IsValid());
  ContemTexto(Mensagens(plano.Validation), '30/06 ou 31/12');
end;

{ TTestRegimeSimplesResolucao }

procedure TTestRegimeSimplesResolucao.Setup;
begin
  FLista := RegimeSimplesEtdList.Create;
end;

procedure TTestRegimeSimplesResolucao.TearDown;
begin
  FLista.Free;
end;

procedure TTestRegimeSimplesResolucao.Existe(const AId: string; AInicio: TDate; AFim: TDateTime;
  ARegime: RegimeApuracaoSimples);
begin
  FLista.Add(NovaVigenciaDeTeste(AId, EMPRESA_ID, AInicio, AFim, ARegime));
end;

function TTestRegimeSimplesResolucao.Resolver(ADataFiscal: TDate): ResultadoRegimeSimples;
begin
  Result := RegimeSimplesService.Resolver(EMPRESA_ID, EMPRESA_TEXTO, FLista, ADataFiscal);
end;

procedure TTestRegimeSimplesResolucao.DeveFicarDesligadoNaVesperaDoInicio;
begin
  Existe('V1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31), rasIbsCbsNoDAS);

  Assert.IsTrue(Resolver(DataDeTeste(2026, 12, 31)).Situacao = srsDesligado);
end;

procedure TTestRegimeSimplesResolucao.DeveHabilitarNoDiaDoInicio;
var
  resultado: ResultadoRegimeSimples;
begin
  Existe('V1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31), rasIbsCbsNoDAS);

  resultado := Resolver(DataDeTeste(2027, 1, 1));

  Assert.IsTrue(resultado.Situacao = srsHabilitado);
  Assert.IsTrue(resultado.Regime = rasIbsCbsNoDAS);
  MesmoDia(DataDeTeste(2027, 1, 1), resultado.InicioVigencia);
  Assert.IsTrue(resultado.FimVigencia.HasValue);
  MesmoDia(DataDeTeste(2027, 12, 31), resultado.FimVigencia.Value);
  Assert.AreEqual(EMPRESA_ID, resultado.EmpresaId);
end;

procedure TTestRegimeSimplesResolucao.DeveHabilitarNoDiaDoFim;
begin
  Existe('V1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31), rasIbsCbsNoDAS);

  Assert.IsTrue(Resolver(DataDeTeste(2027, 12, 31)).Situacao = srsHabilitado);
end;

procedure TTestRegimeSimplesResolucao.DeveFicarDesligadoNoDiaSeguinteAoFim;
begin
  Existe('V1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31), rasIbsCbsNoDAS);

  Assert.IsTrue(Resolver(DataDeTeste(2028, 1, 1)).Situacao = srsDesligado);
end;

procedure TTestRegimeSimplesResolucao.DeveFicarDesligadoSemExcecaoQuandoNaoHaVigencia;
var
  resultado: ResultadoRegimeSimples;
begin
  resultado := Resolver(DataDeTeste(2027, 5, 10));

  Assert.IsTrue(resultado.Situacao = srsDesligado);
  Assert.IsTrue(resultado.Regime = rasNaoDefinido);
  ContemTexto(resultado.Mensagem, 'Empresa Alfa');
  ContemTexto(resultado.Mensagem, '10/05/2027');
end;

procedure TTestRegimeSimplesResolucao.DeveInformarErroQuandoDuasVigenciasCobremAData;
var
  resultado: ResultadoRegimeSimples;
begin
  Existe('V1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31), rasIbsCbsNoDAS);
  Existe('V2', DataDeTeste(2027, 6, 1), SEM_FIM, rasAmbosRegulares);

  resultado := Resolver(DataDeTeste(2027, 7, 1));

  Assert.IsTrue(resultado.Situacao = srsErro);
  Assert.IsTrue(resultado.Regime = rasNaoDefinido);
  ContemTexto(resultado.Mensagem, 'Empresa Alfa');
  ContemTexto(resultado.Mensagem, '01/01/2027');
  ContemTexto(resultado.Mensagem, '01/06/2027');
end;

procedure TTestRegimeSimplesResolucao.DeveInformarErroQuandoRegimeEInvalido;
var
  resultado: ResultadoRegimeSimples;
begin
  Existe('V1', DataDeTeste(2027, 1, 1), SEM_FIM, rasNaoDefinido);

  resultado := Resolver(DataDeTeste(2027, 7, 1));

  Assert.IsTrue(resultado.Situacao = srsErro);
  ContemTexto(resultado.Mensagem, 'Empresa Alfa');
  ContemTexto(resultado.Mensagem, '01/01/2027');
end;

procedure TTestRegimeSimplesResolucao.DeveInformarErroQuandoFimEAnteriorAoInicio;
var
  resultado: ResultadoRegimeSimples;
begin
  Existe('V1', DataDeTeste(2027, 6, 1), DataDeTeste(2027, 1, 1), rasIbsCbsNoDAS);

  resultado := Resolver(DataDeTeste(2027, 7, 1));

  Assert.IsTrue(resultado.Situacao = srsErro);
  ContemTexto(resultado.Mensagem, '01/06/2027');
end;

procedure TTestRegimeSimplesResolucao.VerificarHabilitadoEmQualquerData(
  ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples; ARegime: RegimeApuracaoSimples);
var
  ano: Integer;
  resultado: ResultadoRegimeSimples;
begin
  FLista.Clear;
  FLista.Add(NovaVigenciaDeTeste('V1', EMPRESA_ID, DataDeTeste(2025, 1, 1), SEM_FIM, ARegime, ATpRegimeIbsCbs));

  for ano := 2025 to 2028 do
  begin
    resultado := Resolver(DataDeTeste(ano, 6, 1));

    Assert.IsTrue(resultado.Situacao = srsHabilitado, resultado.Mensagem);
    Assert.IsTrue(resultado.Regime = ARegime);
    Assert.IsTrue(resultado.TpRegimeIbsCbs = ATpRegimeIbsCbs);
    Assert.AreEqual('', resultado.Mensagem);
  end;
end;

procedure TTestRegimeSimplesResolucao.DeveHabilitarEmQualquerDataQuandoRegimeETipoSaoIncoerentes;
begin
  VerificarHabilitadoEmQualquerData(trisNaoInformado, rasAmbosRegulares);
  VerificarHabilitadoEmQualquerData(trisSnRegimeRegular, rasIbsCbsNoDAS);
  VerificarHabilitadoEmQualquerData(trisPendenteCrt1, rasCbsNoDASIbsRegular);
  VerificarHabilitadoEmQualquerData(trisPendenteCrt2, rasCbsNoDASIbsRegular);
  VerificarHabilitadoEmQualquerData(trisPendenteRegimeRegular, rasIbsCbsNoDAS);
end;

procedure TTestRegimeSimplesResolucao.DeveHabilitarCadaParDeRegimeETipoGravado;

  procedure Verificar(ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples; ARegime: RegimeApuracaoSimples);
  var
    resultado: ResultadoRegimeSimples;
  begin
    FLista.Clear;
    FLista.Add(NovaVigenciaDeTeste('V1', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM, ARegime, ATpRegimeIbsCbs));

    resultado := Resolver(DataDeTeste(2027, 6, 1));

    Assert.IsTrue(resultado.Habilitado, resultado.Mensagem);
    Assert.IsTrue(resultado.Regime = ARegime);
    Assert.IsTrue(resultado.TpRegimeIbsCbs = ATpRegimeIbsCbs);
  end;

begin
  Verificar(trisNaoInformado, rasIbsCbsNoDAS);
  Verificar(trisNaoInformado, rasCbsNoDASIbsRegular);
  Verificar(trisSnRegimeRegular, rasAmbosRegulares);
  Verificar(trisPendenteCrt1, rasIbsCbsNoDAS);
  Verificar(trisPendenteCrt2, rasCbsNoDASIbsRegular);
  Verificar(trisPendenteRegimeRegular, rasAmbosRegulares);
end;

procedure TTestRegimeSimplesResolucao.DeveHabilitarComCadaUmDosRegimes;
begin
  Existe('V1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 3, 31), rasIbsCbsNoDAS);
  Existe('V2', DataDeTeste(2027, 4, 1), DataDeTeste(2027, 6, 30), rasCbsNoDASIbsRegular);
  Existe('V3', DataDeTeste(2027, 7, 1), SEM_FIM, rasAmbosRegulares);

  Assert.IsTrue(Resolver(DataDeTeste(2027, 2, 1)).Regime = rasIbsCbsNoDAS);
  Assert.IsTrue(Resolver(DataDeTeste(2027, 5, 1)).Regime = rasCbsNoDASIbsRegular);
  Assert.IsTrue(Resolver(DataDeTeste(2027, 8, 1)).Regime = rasAmbosRegulares);
  Assert.IsTrue(Resolver(DataDeTeste(2027, 8, 1)).Situacao = srsHabilitado);
end;

procedure TTestRegimeSimplesResolucao.DeveDevolverRegimeAntigoParaDataAnteriorAMudanca;
begin
  Existe('V1', DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31), rasIbsCbsNoDAS);
  Existe('V2', DataDeTeste(2027, 1, 1), SEM_FIM, rasCbsNoDASIbsRegular);

  Assert.IsTrue(Resolver(DataDeTeste(2026, 6, 1)).Regime = rasIbsCbsNoDAS);
  Assert.IsTrue(Resolver(DataDeTeste(2027, 2, 1)).Regime = rasCbsNoDASIbsRegular);
  Assert.AreEqual(2, FLista.Count);
end;

procedure TTestRegimeSimplesResolucao.DeveResponderHabilitadoSomenteQuandoSituacaoEHabilitado;
begin
  Existe('V1', DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31), rasIbsCbsNoDAS);

  Assert.IsTrue(Resolver(DataDeTeste(2027, 6, 1)).Habilitado);
  Assert.IsFalse(Resolver(DataDeTeste(2026, 6, 1)).Habilitado);

  Existe('V2', DataDeTeste(2027, 6, 1), SEM_FIM, rasAmbosRegulares);
  Assert.IsFalse(Resolver(DataDeTeste(2027, 7, 1)).Habilitado);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestRegimeSimplesSobreposicao);
  TDUnitX.RegisterTestFixture(TTestRegimeSimplesEstadoEFim);
  TDUnitX.RegisterTestFixture(TTestRegimeSimplesMudancaRegime);
  TDUnitX.RegisterTestFixture(TTestRegimeSimplesResolucao);

end.
