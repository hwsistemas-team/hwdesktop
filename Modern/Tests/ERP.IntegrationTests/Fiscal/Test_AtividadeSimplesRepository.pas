unit Test_AtividadeSimplesRepository;

interface

uses
  DUnitX.TestFramework,
  IDataBaseConnectionUnit,
  IAtividadeSimplesRepositoryUnit;

type
  [TestFixture]
  TTestAtividadeSimplesRepository = class
  private
    FConnection: IDataBaseConnection;
    FRepository: IAtividadeSimplesRepository;
    function DataCatalogo: TDateTime;
    function AtividadeId(const ACodigo: string): Integer;
    function ContarVinculos(ATpDoc: Integer): Integer;
    function Vinculada(AAtividadeId, ATpDoc: Integer): Boolean;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveListarAsQuinzeAtividadesVigentesNaOrdem;

    [Test]
    procedure DeveRetornarVazioAntesDoCatalogo;

    [Test]
    procedure DeveRetornarOsVinculosVigentesDeNFeENFCe;

    [Test]
    procedure DeveResolverTipoReceitaBrutaPadraoPorVigencia;

    [Test]
    procedure DeveReconhecerSomenteTiposDeDfeExistentes;
  end;

implementation

uses
  SysUtils,
  SetupTestUnit,
  SetupUnit,
  AtividadeSimplesCatalogoUnit,
  TipoReceitaBrutaSimplesUnit,
  AtividadeSimplesRepositoryUnit;

function TTestAtividadeSimplesRepository.DataCatalogo: TDateTime;
begin
  Result := EncodeDate(2027, 3, 15);
end;

function TTestAtividadeSimplesRepository.AtividadeId(
  const ACodigo: string): Integer;
var
  Atividades: AtividadeSimplesCatalogoArray;
  I: Integer;
begin
  Result := 0;
  Atividades := FRepository.BuscarVigentes(DataCatalogo);
  for I := 0 to High(Atividades) do
    if (not Atividades[I].Codigo.IsNull) and
      (Atividades[I].Codigo.Value = ACodigo) then
      Exit(Atividades[I].Id);
end;

function TTestAtividadeSimplesRepository.ContarVinculos(
  ATpDoc: Integer): Integer;
var
  Vinculos: VinculoTpDocAtividadeArray;
  I: Integer;
begin
  Result := 0;
  Vinculos := FRepository.BuscarVinculosTpDocVigentes(DataCatalogo);
  for I := 0 to High(Vinculos) do
    if Vinculos[I].TpDoc = ATpDoc then
      Inc(Result);
end;

function TTestAtividadeSimplesRepository.Vinculada(AAtividadeId,
  ATpDoc: Integer): Boolean;
var
  Vinculos: VinculoTpDocAtividadeArray;
  I: Integer;
begin
  Result := False;
  Vinculos := FRepository.BuscarVinculosTpDocVigentes(DataCatalogo);
  for I := 0 to High(Vinculos) do
    if (Vinculos[I].AtividadeId = AAtividadeId) and
      (Vinculos[I].TpDoc = ATpDoc) then
      Exit(True);
end;

procedure TTestAtividadeSimplesRepository.Setup;
begin
  ModernInitialize();
  FConnection := AppSetup.DatabaseConnection;
  FRepository := AtividadeSimplesRepository.Create(FConnection);
end;

procedure TTestAtividadeSimplesRepository.TearDown;
begin
  FRepository := nil;
  FConnection := nil;
  ModernShutDown();
end;

procedure TTestAtividadeSimplesRepository.
  DeveListarAsQuinzeAtividadesVigentesNaOrdem;
const
  CODIGOS: array[0..14] of string = (
    '01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12',
    '13', '14', '90');
var
  Atividades: AtividadeSimplesCatalogoArray;
  I: Integer;
begin
  Atividades := FRepository.BuscarVigentes(DataCatalogo);

  Assert.AreEqual(15, Length(Atividades),
    'O catalogo espelho deveria ter as quinze atividades da carga v0073.');
  for I := 0 to High(CODIGOS) do
  begin
    Assert.AreEqual(CODIGOS[I], Atividades[I].Codigo.Value);
    Assert.AreEqual(I + 1, Atividades[I].Ordem);
  end;

  Assert.IsTrue(Atividades[8].SujeitaFatorR,
    'A atividade 09 deveria ter anexo com Fator R.');
  Assert.IsTrue(Atividades[14].NaoTributavel,
    'A atividade 90 deveria ser nao tributavel.');
end;

procedure TTestAtividadeSimplesRepository.
  DeveRetornarVazioAntesDoCatalogo;
var
  Atividades: AtividadeSimplesCatalogoArray;
begin
  Atividades := FRepository.BuscarVigentes(EncodeDate(2026, 12, 31));
  Assert.AreEqual(0, Length(Atividades));
end;

procedure TTestAtividadeSimplesRepository.
  DeveRetornarOsVinculosVigentesDeNFeENFCe;
begin
  Assert.AreEqual(5, ContarVinculos(55),
    'A carga v0073 tem cinco vinculos vigentes com NF-e.');
  Assert.AreEqual(5, ContarVinculos(65),
    'A carga v0073 tem cinco vinculos vigentes com NFC-e.');

  Assert.IsTrue(Vinculada(AtividadeId('01'), 55));
  Assert.IsTrue(Vinculada(AtividadeId('01'), 65));
  Assert.IsTrue(Vinculada(AtividadeId('90'), 55));
  Assert.IsTrue(Vinculada(AtividadeId('90'), 65));
  Assert.IsFalse(Vinculada(AtividadeId('05'), 55));
  Assert.IsFalse(Vinculada(AtividadeId('05'), 65));
end;

procedure TTestAtividadeSimplesRepository.
  DeveResolverTipoReceitaBrutaPadraoPorVigencia;
var
  Tipo: TipoReceitaBrutaSimples;
begin
  Assert.IsTrue(FRepository.BuscarTipoReceitaBrutaPadrao(1, DataCatalogo,
    Tipo));
  Assert.IsTrue(Tipo.VedadoNaoTributavel);

  Assert.IsTrue(FRepository.BuscarTipoReceitaBrutaPadrao(0, DataCatalogo,
    Tipo));
  Assert.IsFalse(Tipo.VedadoNaoTributavel);

  Assert.IsFalse(FRepository.BuscarTipoReceitaBrutaPadrao(7, DataCatalogo,
    Tipo));
end;

procedure TTestAtividadeSimplesRepository.
  DeveReconhecerSomenteTiposDeDfeExistentes;
begin
  Assert.IsTrue(FRepository.ExisteTipoDfe(55));
  Assert.IsTrue(FRepository.ExisteTipoDfe(65));
  Assert.IsFalse(FRepository.ExisteTipoDfe(77));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestAtividadeSimplesRepository);

end.
