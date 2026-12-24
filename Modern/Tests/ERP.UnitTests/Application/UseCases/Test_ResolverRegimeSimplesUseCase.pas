unit Test_ResolverRegimeSimplesUseCase;

interface

uses
  DUnitX.TestFramework,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit,
  EmpresaEtdUnit,
  ResolverRegimeSimplesUseCaseUnit,
  StubEmpresasRepositoryUnit,
  StubRegimesSimplesRepositoryUnit;

type
  [TestFixture]
  TTestResolverRegimeSimplesUseCase = class
  private
    FRegimesRepo: TRegimesSimplesRepositoryStub;
    FEmpresasRepo: TEmpresasRepositoryStub;
    FUseCase: IResolverRegimeSimplesUseCase;
    procedure Semear(const AId: string; AEmpresaId: Integer; AInicio: TDate; AFim: TDateTime;
      ARegime: RegimeApuracaoSimples; ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples = trisNaoInformado);
    procedure AdicionarEmpresa(AId: Integer; const ARazao, AFantasia, AIdentificacao: string);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveResponderCadaEmpresaComOSeuRegimeNaMesmaData;

    [Test]
    procedure DeveFicarDesligadoParaEmpresaSemVigencia;

    [Test]
    procedure DeveDevolverRegimeAntigoParaDataAnteriorEONovoAPartirDoInicio;

    [Test]
    procedure DeveInformarErroComNomeDaEmpresaQuandoVigenciasConflitam;

    [Test]
    procedure DeveUsarFantasiaQuandoNaoHaIdentificacao;

    [Test]
    procedure DeveUsarCodigoDaEmpresaQuandoNaoHaNome;

    [Test]
    procedure DeveUsarCodigoDaEmpresaQuandoEmpresaNaoExiste;

    [Test]
    procedure DeveConsultarSomenteAEmpresaInformada;

    [Test]
    procedure DeveExporTipoRegimeIbsCbsDaVigencia;

    [Test]
    procedure DeveInformarErroComNomeDaEmpresaQuandoVigenciaEIncoerente;

    [Test]
    procedure DevePropagarFalhaTecnicaComoExcecao;
  end;

implementation

uses
  SysUtils;

const
  EMPRESA_ALFA = 1;
  EMPRESA_BETA = 2;

{ TTestResolverRegimeSimplesUseCase }

procedure TTestResolverRegimeSimplesUseCase.Setup;
begin
  FRegimesRepo := TRegimesSimplesRepositoryStub.Create;
  FEmpresasRepo := TEmpresasRepositoryStub.Create;
  FUseCase := ResolverRegimeSimplesUseCase.Create(FRegimesRepo, FEmpresasRepo);
end;

procedure TTestResolverRegimeSimplesUseCase.TearDown;
begin
  FUseCase := nil;
  FEmpresasRepo.Free;
  FRegimesRepo.Free;
end;

procedure TTestResolverRegimeSimplesUseCase.Semear(const AId: string; AEmpresaId: Integer;
  AInicio: TDate; AFim: TDateTime; ARegime: RegimeApuracaoSimples;
  ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples);
var
  vigencia: RegimeSimplesEtd;
begin
  vigencia := NovaVigenciaDeTeste(AId, AEmpresaId, AInicio, AFim, ARegime, ATpRegimeIbsCbs);
  try
    FRegimesRepo.Semear(vigencia);
  finally
    vigencia.Free;
  end;
end;

procedure TTestResolverRegimeSimplesUseCase.AdicionarEmpresa(AId: Integer;
  const ARazao, AFantasia, AIdentificacao: string);
var
  empresa: EmpresaEtd;
begin
  empresa := EmpresaEtd.Create(AId, '', ARazao, AFantasia, AIdentificacao, '', '', '', '', '', '', '', '',
    '', 0, '', '');
  try
    FEmpresasRepo.Adicionar(empresa);
  finally
    empresa.Free;
  end;
end;

procedure TTestResolverRegimeSimplesUseCase.DeveResponderCadaEmpresaComOSeuRegimeNaMesmaData;
var
  alfa: ResultadoRegimeSimples;
  beta: ResultadoRegimeSimples;
begin
  Semear('A1', EMPRESA_ALFA, DataDeTeste(2027, 1, 1), SEM_FIM, rasIbsCbsNoDAS);
  Semear('B1', EMPRESA_BETA, DataDeTeste(2027, 1, 1), SEM_FIM, rasAmbosRegulares, trisSnRegimeRegular);

  alfa := FUseCase.Executar(EMPRESA_ALFA, DataDeTeste(2027, 6, 1));
  beta := FUseCase.Executar(EMPRESA_BETA, DataDeTeste(2027, 6, 1));

  Assert.IsTrue(alfa.Habilitado);
  Assert.IsTrue(alfa.Regime = rasIbsCbsNoDAS);
  Assert.AreEqual(EMPRESA_ALFA, alfa.EmpresaId);
  Assert.IsTrue(beta.Habilitado);
  Assert.IsTrue(beta.Regime = rasAmbosRegulares);
  Assert.AreEqual(EMPRESA_BETA, beta.EmpresaId);
end;

procedure TTestResolverRegimeSimplesUseCase.DeveFicarDesligadoParaEmpresaSemVigencia;
var
  resultado: ResultadoRegimeSimples;
begin
  Semear('B1', EMPRESA_BETA, DataDeTeste(2027, 1, 1), SEM_FIM, rasIbsCbsNoDAS);
  AdicionarEmpresa(EMPRESA_ALFA, 'Alfa Comercio Ltda', 'Alfa', 'ALFA MATRIZ');

  resultado := FUseCase.Executar(EMPRESA_ALFA, DataDeTeste(2027, 6, 1));

  Assert.IsTrue(resultado.Situacao = srsDesligado);
  Assert.IsFalse(resultado.Habilitado);
  Assert.IsTrue(Pos('ALFA MATRIZ', resultado.Mensagem) > 0);
  Assert.IsTrue(Pos('01/06/2027', resultado.Mensagem) > 0);
end;

procedure TTestResolverRegimeSimplesUseCase.DeveDevolverRegimeAntigoParaDataAnteriorEONovoAPartirDoInicio;
begin
  Semear('A1', EMPRESA_ALFA, DataDeTeste(2026, 1, 1), DataDeTeste(2026, 12, 31), rasIbsCbsNoDAS);
  Semear('A2', EMPRESA_ALFA, DataDeTeste(2027, 1, 1), SEM_FIM, rasCbsNoDASIbsRegular);

  Assert.IsTrue(FUseCase.Executar(EMPRESA_ALFA, DataDeTeste(2026, 12, 31)).Regime = rasIbsCbsNoDAS);
  Assert.IsTrue(FUseCase.Executar(EMPRESA_ALFA, DataDeTeste(2027, 1, 1)).Regime = rasCbsNoDASIbsRegular);
  Assert.AreEqual(2, FRegimesRepo.Quantidade);
end;

procedure TTestResolverRegimeSimplesUseCase.DeveInformarErroComNomeDaEmpresaQuandoVigenciasConflitam;
var
  resultado: ResultadoRegimeSimples;
begin
  AdicionarEmpresa(EMPRESA_ALFA, 'Alfa Comercio Ltda', 'Alfa', 'ALFA MATRIZ');
  Semear('A1', EMPRESA_ALFA, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 12, 31), rasIbsCbsNoDAS);
  Semear('A2', EMPRESA_ALFA, DataDeTeste(2027, 6, 1), SEM_FIM, rasAmbosRegulares);

  resultado := FUseCase.Executar(EMPRESA_ALFA, DataDeTeste(2027, 7, 1));

  Assert.IsTrue(resultado.Situacao = srsErro);
  Assert.IsTrue(Pos('ALFA MATRIZ', resultado.Mensagem) > 0);
  Assert.IsTrue(Pos('01/06/2027', resultado.Mensagem) > 0);
end;

procedure TTestResolverRegimeSimplesUseCase.DeveUsarFantasiaQuandoNaoHaIdentificacao;
var
  resultado: ResultadoRegimeSimples;
begin
  AdicionarEmpresa(EMPRESA_ALFA, 'Alfa Comercio Ltda', 'Alfa Fantasia', '');

  resultado := FUseCase.Executar(EMPRESA_ALFA, DataDeTeste(2027, 6, 1));

  Assert.IsTrue(Pos('Alfa Fantasia', resultado.Mensagem) > 0);
end;

procedure TTestResolverRegimeSimplesUseCase.DeveUsarCodigoDaEmpresaQuandoNaoHaNome;
var
  resultado: ResultadoRegimeSimples;
begin
  AdicionarEmpresa(EMPRESA_ALFA, '', '', '');

  resultado := FUseCase.Executar(EMPRESA_ALFA, DataDeTeste(2027, 6, 1));

  Assert.IsTrue(Pos('Empresa c', resultado.Mensagem) = 1);
  Assert.IsTrue(Pos('digo 1:', resultado.Mensagem) > 0);
end;

procedure TTestResolverRegimeSimplesUseCase.DeveUsarCodigoDaEmpresaQuandoEmpresaNaoExiste;
var
  resultado: ResultadoRegimeSimples;
begin
  resultado := FUseCase.Executar(EMPRESA_BETA, DataDeTeste(2027, 6, 1));

  Assert.IsTrue(resultado.Situacao = srsDesligado);
  Assert.IsTrue(Pos('digo 2:', resultado.Mensagem) > 0);
end;

procedure TTestResolverRegimeSimplesUseCase.DeveConsultarSomenteAEmpresaInformada;
begin
  Semear('B1', EMPRESA_BETA, DataDeTeste(2027, 1, 1), SEM_FIM, rasIbsCbsNoDAS);

  FUseCase.Executar(EMPRESA_ALFA, DataDeTeste(2027, 6, 1));

  Assert.AreEqual(EMPRESA_ALFA, FRegimesRepo.UltimaEmpresaListada);
  Assert.AreEqual(0, FRegimesRepo.ListarParaGravacaoChamadas);
end;

procedure TTestResolverRegimeSimplesUseCase.DeveExporTipoRegimeIbsCbsDaVigencia;
var
  resultado: ResultadoRegimeSimples;
begin
  Semear('A1', EMPRESA_ALFA, DataDeTeste(2027, 1, 1), SEM_FIM, rasCbsNoDASIbsRegular, trisPendenteCrt2);

  resultado := FUseCase.Executar(EMPRESA_ALFA, DataDeTeste(2027, 6, 1));

  Assert.IsTrue(resultado.Habilitado);
  Assert.IsTrue(resultado.TpRegimeIbsCbs = trisPendenteCrt2);
end;

procedure TTestResolverRegimeSimplesUseCase.DeveInformarErroComNomeDaEmpresaQuandoVigenciaEIncoerente;
var
  resultado: ResultadoRegimeSimples;
begin
  AdicionarEmpresa(EMPRESA_ALFA, 'Alfa Comercio Ltda', 'Alfa', 'ALFA MATRIZ');
  Semear('A1', EMPRESA_ALFA, DataDeTeste(2027, 1, 1), SEM_FIM, rasIbsCbsNoDAS, trisPendenteCrt2);

  resultado := FUseCase.Executar(EMPRESA_ALFA, DataDeTeste(2027, 6, 1));

  Assert.IsTrue(resultado.Situacao = srsErro);
  Assert.IsTrue(resultado.Regime = rasNaoDefinido);
  Assert.IsTrue(Pos('ALFA MATRIZ', resultado.Mensagem) > 0, resultado.Mensagem);
  Assert.IsTrue(Pos('tpRegimeIBSCBS 3', resultado.Mensagem) > 0, resultado.Mensagem);
end;

procedure TTestResolverRegimeSimplesUseCase.DevePropagarFalhaTecnicaComoExcecao;
begin
  FRegimesRepo.FalharNaListagem := True;

  Assert.WillRaise(
    procedure
    begin
      FUseCase.Executar(EMPRESA_ALFA, DataDeTeste(2027, 6, 1));
    end,
    Exception
  );
end;

initialization
  TDUnitX.RegisterTestFixture(TTestResolverRegimeSimplesUseCase);

end.
