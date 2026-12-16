unit Test_ListarRegimesSimplesUseCase;

interface

uses
  DUnitX.TestFramework,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit,
  ListarRegimesSimplesUseCaseUnit,
  StubRegimesSimplesRepositoryUnit;

type
  [TestFixture]
  TTestListarRegimesSimplesUseCase = class
  private
    FRegimesRepo: TRegimesSimplesRepositoryStub;
    FUseCase: ListarRegimesSimplesUseCase;
    procedure Semear(const AId: string; AInicio: TDate; ARegime: RegimeApuracaoSimples;
      ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples = trisNaoInformado);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveListarVigenciasDaEmpresaPorInicioDecrescente;

    [Test]
    procedure DeveRetornarListaVaziaQuandoEmpresaSemVigencia;

    [Test]
    procedure DeveTransferirPosseDosItensAoChamador;
  end;

implementation

uses
  SysUtils;

const
  EMPRESA_ID = 7;

{ TTestListarRegimesSimplesUseCase }

procedure TTestListarRegimesSimplesUseCase.Setup;
begin
  FRegimesRepo := TRegimesSimplesRepositoryStub.Create;
  FUseCase := ListarRegimesSimplesUseCase.Create(FRegimesRepo);
end;

procedure TTestListarRegimesSimplesUseCase.TearDown;
begin
  FUseCase.Free;
  FRegimesRepo.Free;
end;

procedure TTestListarRegimesSimplesUseCase.Semear(const AId: string; AInicio: TDate;
  ARegime: RegimeApuracaoSimples; ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples);
var
  vigencia: RegimeSimplesEtd;
begin
  vigencia := NovaVigenciaDeTeste(AId, EMPRESA_ID, AInicio, SEM_FIM, ARegime, ATpRegimeIbsCbs);
  try
    FRegimesRepo.Semear(vigencia);
  finally
    vigencia.Free;
  end;
end;

procedure TTestListarRegimesSimplesUseCase.DeveListarVigenciasDaEmpresaPorInicioDecrescente;
var
  lista: RegimeSimplesEtdList;
begin
  Semear('A', DataDeTeste(2026, 1, 1), rasIbsCbsNoDAS, trisNaoInformado);
  Semear('C', DataDeTeste(2027, 1, 1), rasAmbosRegulares, trisSnRegimeRegular);
  Semear('B', DataDeTeste(2026, 7, 1), rasCbsNoDASIbsRegular, trisPendenteCrt2);

  lista := FUseCase.Executar(EMPRESA_ID);
  try
    Assert.AreEqual(3, lista.Count);
    Assert.AreEqual('C', RegimeSimplesEtd(lista[0]).Id);
    Assert.AreEqual('B', RegimeSimplesEtd(lista[1]).Id);
    Assert.AreEqual('A', RegimeSimplesEtd(lista[2]).Id);
    Assert.IsTrue(RegimeSimplesEtd(lista[0]).TpRegimeIbsCbs = trisSnRegimeRegular);
    Assert.IsTrue(RegimeSimplesEtd(lista[1]).TpRegimeIbsCbs = trisPendenteCrt2);
  finally
    lista.Free;
  end;
end;

procedure TTestListarRegimesSimplesUseCase.DeveRetornarListaVaziaQuandoEmpresaSemVigencia;
var
  lista: RegimeSimplesEtdList;
begin
  lista := FUseCase.Executar(EMPRESA_ID + 1);
  try
    Assert.IsNotNull(lista);
    Assert.AreEqual(0, lista.Count);
  finally
    lista.Free;
  end;
end;

procedure TTestListarRegimesSimplesUseCase.DeveTransferirPosseDosItensAoChamador;
var
  lista: RegimeSimplesEtdList;
begin
  Semear('A', DataDeTeste(2027, 1, 1), rasAmbosRegulares, trisPendenteRegimeRegular);

  lista := FUseCase.Executar(EMPRESA_ID);

  Assert.IsTrue(lista.OwnsObjects, 'a lista devolvida deve ser dona dos itens');
  Assert.AreEqual(1, lista.Count);
  lista.Free;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestListarRegimesSimplesUseCase);

end.
