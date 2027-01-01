unit Test_AvaliarSalvarRegimeSimplesUseCase;

interface

uses
  DUnitX.TestFramework,
  Contnrs,
  ISessionContextUnit,
  IDataAtualProviderUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit,
  AvaliacaoSalvarRegimeModelUnit,
  AvaliarSalvarRegimeSimplesUseCaseUnit,
  FakeDataAtualProviderUnit,
  FakeConfiguracoesRepositoryUnit,
  StubSessionContextUnit,
  StubRegimesSimplesRepositoryUnit;

type
  [TestFixture]
  TTestAvaliarSalvarRegimeSimplesUseCase = class
  private
    FSession: ISessionContext;
    FRegimesRepo: TRegimesSimplesRepositoryStub;
    FDataAtualIntf: IDataAtualProvider;
    FConfigsRepo: TFakeConfiguracoesRepository;
    FUseCase: IAvaliarSalvarRegimeSimplesUseCase;
    FRascunhos: TObjectList;
    function Rascunho(const AId: string; AInicio: TDate; AFim: TDateTime;
      ARegime: RegimeApuracaoSimples = rasIbsCbsNoDAS): RegimeSimplesEtd;
    procedure Semear(const AId: string; AEmpresaId: Integer; AInicio: TDate; AFim: TDateTime);
    function MensagemDe(const ARegimeEmpresa: string; ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
      ARegime: RegimeApuracaoSimples): string;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveInformarImpactoEAvisoAoRegistrarSobreVigenciaIniciada;

    [Test]
    procedure DevePermitirAlteracaoDeVigenciaIniciadaAberta;

    [Test]
    procedure DeveInformarImpactoAoEncerrarVigenciaManualmente;

    [Test]
    procedure DeveInformarImpactoAoRemoverFimDaVigenciaMaisRecente;

    [Test]
    procedure DeveInformarNenhumImpactoParaVigenciaFutura;

    [Test]
    procedure DeveDevolverValidacaoParaRascunhoInvalidoSemImpacto;

    [Test]
    procedure DeveDevolverValidacaoQuandoSobrepoeOutraVigencia;

    [Test]
    procedure NaoDeveEscreverNemUsarListagemDeGravacao;

    [Test]
    procedure DeveConsiderarSomenteVigenciasDaEmpresaDaSessao;

    [Test]
    procedure DeveAceitarCombinacoesCoerentesConformeORegimeDaEmpresa;

    [Test]
    procedure DeveRejeitarCombinacoesIncoerentesConformeORegimeDaEmpresa;
  end;

implementation

uses
  SysUtils;

const
  EMPRESA_ID = 3;
  OUTRA_EMPRESA_ID = 4;

{ TTestAvaliarSalvarRegimeSimplesUseCase }

procedure TTestAvaliarSalvarRegimeSimplesUseCase.Setup;
begin
  FSession := TSessionContextStub.Create(EMPRESA_ID);
  FSession.SetEmpresa(EMPRESA_ID, 'Alfa', '');
  FRegimesRepo := TRegimesSimplesRepositoryStub.Create;
  FDataAtualIntf := TFakeDataAtualProvider.Create(DataDeTeste(2026, 12, 2));
  FConfigsRepo := TFakeConfiguracoesRepository.Create;
  FConfigsRepo.RegimeEmpresa := 'SIMPLES';
  FUseCase := AvaliarSalvarRegimeSimplesUseCase.Create(FSession, FRegimesRepo, FDataAtualIntf, FConfigsRepo);
  FRascunhos := TObjectList.Create(True);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.TearDown;
begin
  FRascunhos.Free;
  FUseCase := nil;
  FDataAtualIntf := nil;
  FConfigsRepo.Free;
  FRegimesRepo.Free;
  FSession := nil;
end;

function TTestAvaliarSalvarRegimeSimplesUseCase.Rascunho(const AId: string; AInicio: TDate;
  AFim: TDateTime; ARegime: RegimeApuracaoSimples): RegimeSimplesEtd;
begin
  Result := NovaVigenciaDeTeste(AId, EMPRESA_ID, AInicio, AFim, ARegime);
  FRascunhos.Add(Result);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.Semear(const AId: string; AEmpresaId: Integer;
  AInicio: TDate; AFim: TDateTime);
var
  vigencia: RegimeSimplesEtd;
begin
  vigencia := NovaVigenciaDeTeste(AId, AEmpresaId, AInicio, AFim, rasIbsCbsNoDAS);
  try
    FRegimesRepo.Semear(vigencia);
  finally
    vigencia.Free;
  end;
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.DeveInformarImpactoEAvisoAoRegistrarSobreVigenciaIniciada;
var
  avaliacao: AvaliacaoSalvarRegimeModel;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM);

  avaliacao := FUseCase.Executar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM));

  Assert.IsTrue(avaliacao.Validation.IsValid());
  Assert.IsTrue(avaliacao.Impacto = isrEncerraVigenciaIniciada);
  Assert.IsTrue(Pos('31/12/2026', avaliacao.Aviso) > 0);
  Assert.IsTrue(Pos('Alfa', avaliacao.Aviso) > 0);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.DevePermitirAlteracaoDeVigenciaIniciadaAberta;
var
  avaliacao: AvaliacaoSalvarRegimeModel;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM);

  avaliacao := FUseCase.Executar(Rascunho('A1', DataDeTeste(2026, 1, 1), SEM_FIM));

  Assert.IsTrue(avaliacao.Validation.IsValid());
  Assert.IsTrue(avaliacao.Impacto = isrNenhum);
  Assert.AreEqual('', avaliacao.Aviso);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.DeveInformarImpactoAoEncerrarVigenciaManualmente;
var
  avaliacao: AvaliacaoSalvarRegimeModel;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM);

  avaliacao := FUseCase.Executar(Rascunho('A1', DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31)));

  Assert.IsTrue(avaliacao.Validation.IsValid());
  Assert.IsTrue(avaliacao.Impacto = isrEncerraVigenciaManual);
  Assert.IsTrue(Pos('31/12/2026', avaliacao.Aviso) > 0);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.DeveInformarImpactoAoRemoverFimDaVigenciaMaisRecente;
var
  avaliacao: AvaliacaoSalvarRegimeModel;
begin
  Semear('C1', EMPRESA_ID, DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31));

  avaliacao := FUseCase.Executar(Rascunho('C1', DataDeTeste(2026, 1, 1), SEM_FIM));

  Assert.IsTrue(avaliacao.Validation.IsValid());
  Assert.IsTrue(avaliacao.Impacto = isrRemoveFimVigencia);
  Assert.IsTrue(Pos('removido', avaliacao.Aviso) > 0);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.DeveInformarNenhumImpactoParaVigenciaFutura;
var
  avaliacao: AvaliacaoSalvarRegimeModel;
begin
  Semear('F1', EMPRESA_ID, DataDeTeste(2027, 1, 1), SEM_FIM);

  avaliacao := FUseCase.Executar(Rascunho('F1', DataDeTeste(2027, 7, 1), SEM_FIM));

  Assert.IsTrue(avaliacao.Validation.IsValid());
  Assert.IsTrue(avaliacao.Impacto = isrNenhum);
  Assert.AreEqual('', avaliacao.Aviso);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.DeveDevolverValidacaoParaRascunhoInvalidoSemImpacto;
var
  avaliacao: AvaliacaoSalvarRegimeModel;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM);

  avaliacao := FUseCase.Executar(Rascunho('', 0, SEM_FIM));

  Assert.IsFalse(avaliacao.Validation.IsValid());
  Assert.IsTrue(avaliacao.Impacto = isrNenhum);
  Assert.AreEqual('', avaliacao.Aviso);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.DeveDevolverValidacaoQuandoSobrepoeOutraVigencia;
var
  avaliacao: AvaliacaoSalvarRegimeModel;
begin
  Semear('E1', EMPRESA_ID, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31));

  avaliacao := FUseCase.Executar(Rascunho('', DataDeTeste(2027, 6, 1), SEM_FIM));

  Assert.IsFalse(avaliacao.Validation.IsValid());
  Assert.IsTrue(avaliacao.Impacto = isrNenhum);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.NaoDeveEscreverNemUsarListagemDeGravacao;
begin
  Semear('A1', EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM);

  FUseCase.Executar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM));

  Assert.AreEqual(1, FRegimesRepo.ListarChamadas);
  Assert.AreEqual(0, FRegimesRepo.ListarParaGravacaoChamadas);
  Assert.AreEqual(0, FRegimesRepo.InserirChamadas);
  Assert.AreEqual(0, FRegimesRepo.AtualizarChamadas);
  Assert.AreEqual(0, FRegimesRepo.DefinirFimChamadas);
  Assert.AreEqual(0, FRegimesRepo.ExcluirChamadas);
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.DeveConsiderarSomenteVigenciasDaEmpresaDaSessao;
var
  avaliacao: AvaliacaoSalvarRegimeModel;
begin
  Semear('X1', OUTRA_EMPRESA_ID, DataDeTeste(2026, 1, 1), SEM_FIM);

  avaliacao := FUseCase.Executar(Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM));

  Assert.IsTrue(avaliacao.Validation.IsValid());
  Assert.IsTrue(avaliacao.Impacto = isrNenhum);
  Assert.AreEqual(EMPRESA_ID, FRegimesRepo.UltimaEmpresaListada);
end;

function TTestAvaliarSalvarRegimeSimplesUseCase.MensagemDe(const ARegimeEmpresa: string;
  ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples; ARegime: RegimeApuracaoSimples): string;
var
  vigencia: RegimeSimplesEtd;
  avaliacao: AvaliacaoSalvarRegimeModel;
begin
  FConfigsRepo.RegimeEmpresa := ARegimeEmpresa;
  vigencia := Rascunho('', DataDeTeste(2027, 1, 1), SEM_FIM, ARegime);
  vigencia.TpRegimeIbsCbs := ATpRegimeIbsCbs;

  avaliacao := FUseCase.Executar(vigencia);

  if avaliacao.Validation.IsValid() then
    Result := ''
  else
    Result := avaliacao.Validation.Validations[0].Detail;
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.DeveAceitarCombinacoesCoerentesConformeORegimeDaEmpresa;
begin
  Assert.AreEqual('', MensagemDe('SIMPLES', trisSnRegimeRegular, rasAmbosRegulares));
  Assert.AreEqual('', MensagemDe('SIMPLES / EXCESSO', trisSnRegimeRegular, rasAmbosRegulares));
  Assert.AreEqual('', MensagemDe('SIMPLES', trisNaoInformado, rasIbsCbsNoDAS));
  Assert.AreEqual('', MensagemDe('SIMPLES / EXCESSO', trisNaoInformado, rasIbsCbsNoDAS));
  Assert.AreEqual('', MensagemDe('SIMPLES / EXCESSO', trisNaoInformado, rasCbsNoDASIbsRegular));
  Assert.AreEqual('', MensagemDe('SIMPLES', trisSnRegimeRegular, rasCbsNoDASIbsRegular));
  Assert.AreEqual('', MensagemDe('LUCRO REAL', trisPendenteCrt1, rasIbsCbsNoDAS));
  Assert.AreEqual('', MensagemDe('LUCRO PRESUMIDO', trisPendenteCrt2, rasIbsCbsNoDAS));
  Assert.AreEqual('', MensagemDe('LUCRO REAL', trisPendenteRegimeRegular, rasAmbosRegulares));
end;

procedure TTestAvaliarSalvarRegimeSimplesUseCase.DeveRejeitarCombinacoesIncoerentesConformeORegimeDaEmpresa;
begin
  Assert.AreEqual(
    'Com o tipo de regime IBS/CBS (NF-e / NFC-e) não informado, o regime IBS/CBS (NFS-e) deve ser "1 - IBS/CBS no DAS" ou ' +
      '"2 - IBS regular e CBS no DAS".',
    MensagemDe('SIMPLES', trisNaoInformado, rasAmbosRegulares));
  Assert.AreEqual('Para o CRT 2, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser não informado ou 1.',
    MensagemDe('SIMPLES / EXCESSO', trisPendenteCrt2, rasCbsNoDASIbsRegular));
  Assert.AreEqual('Para o CRT 3, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser 2, 3 ou 4.',
    MensagemDe('LUCRO REAL', trisNaoInformado, rasIbsCbsNoDAS));
  Assert.AreEqual('Para o CRT 3, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser 2, 3 ou 4.',
    MensagemDe('LUCRO PRESUMIDO', trisSnRegimeRegular, rasAmbosRegulares));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestAvaliarSalvarRegimeSimplesUseCase);

end.
