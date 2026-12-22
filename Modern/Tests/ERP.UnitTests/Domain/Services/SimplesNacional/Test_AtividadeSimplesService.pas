unit Test_AtividadeSimplesService;

interface

uses
  SysUtils,
  DUnitX.TestFramework,
  DateAndTimeNullableUnit,
  IntegerNullableUnit,
  StringNullableUnit,
  BooleanNullableUnit,
  DecimalCalculoUnit,
  VocabularioRegimeSimplesEnumUnit,
  TipoReceitaBrutaSimplesUnit,
  AtividadeSimplesCatalogoUnit,
  AtividadeSimplesDomainUnit,
  AtividadeSimplesServiceUnit,
  CatalogoAtividadeSimplesInvalidoUnit,
  IClassificacaoTributariaSimplesRepositoryUnit,
  IAtividadeSimplesRepositoryUnit,
  StubClassificacaoTributariaSimplesRepositoryUnit,
  StubAtividadeSimplesRepositoryUnit;

type
  [TestFixture]
  TTestAtividadeSimplesService = class
  private
    FAtividadeRepository: IAtividadeSimplesRepository;
    FClassificacao: IClassificacaoTributariaSimplesRepository;
    FService: IAtividadeSimplesService;
    function CriarRepositorio: IAtividadeSimplesRepository;
    procedure AdicionarAtividade(ARepositorio: StubAtividadeSimplesRepository;
      const ACodigo: string; AOrdem: Integer; const ADescricao: string;
      const AAnexoSemFatorR, AAnexoComFatorR: string;
      const ARotuloAnexo, ARotuloCurtoAnexo: string;
      ANaoTributavel: Boolean);
    procedure AdicionarTipoReceita(ARepositorio: StubAtividadeSimplesRepository;
      ACodigo: Integer; AVedadoNaoTributavel: Boolean);
    function DataFatoGerador: TDateTime;
    function IndiceDoCodigo(const AAtividades: AtividadeSimplesDomainArray;
      const ACodigo: string): Integer;
    function Listar(const ATpDoc: IntegerNullable;
      const ACClassTrib: StringNullable): AtividadeSimplesDomainArray;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveListarAsQuinzeAtividadesNaOrdemDoCatalogo;

    [Test]
    procedure DeveMarcarAdmissibilidadeDeNFeENFCe;

    [Test]
    procedure DeveListarOsDocumentosAdmissiveisOrdenados;

    [Test]
    procedure DeveTornarAtividadeNoventaIncompativelComTpRBSNDeUmACinco;

    [Test]
    procedure DeveTornarAtividadeNoventaCompativelComTpRBSNZeroENove;

    [Test]
    procedure DeveRetornarListaVaziaAntesDeDoisMilEVinteESete;

    [Test]
    procedure DeveFalharComClassificacaoDesconhecida;

    [Test]
    procedure DeveFalharComTipoDeDocumentoDesconhecido;

    [Test]
    procedure DeveAceitarTipoDeDocumentoConhecido;

    [Test]
    procedure DeveRetornarFalsoParaCodigoDesconhecidoSemNormalizar;

    [Test]
    procedure DeveEncontrarAtividadePorCodigo;

    [Test]
    procedure DeveRetornarFalsoParaCodigoAntesDoCatalogo;
  end;

implementation

function InicioCatalogo: TDateTime;
begin
  Result := EncodeDate(2027, 1, 1);
end;

function TTestAtividadeSimplesService.DataFatoGerador: TDateTime;
begin
  Result := EncodeDate(2027, 3, 15);
end;

procedure TTestAtividadeSimplesService.AdicionarAtividade(
  ARepositorio: StubAtividadeSimplesRepository; const ACodigo: string;
  AOrdem: Integer; const ADescricao: string;
  const AAnexoSemFatorR, AAnexoComFatorR: string;
  const ARotuloAnexo, ARotuloCurtoAnexo: string;
  ANaoTributavel: Boolean);
begin
  ARepositorio.AdicionarAtividade(AtividadeSimplesCatalogo.Create(
    AOrdem, StringNullable.Create(ACodigo), AOrdem, ADescricao,
    StringNullable.CreateOrNull(AAnexoSemFatorR),
    StringNullable.CreateOrNull(AAnexoComFatorR),
    ARotuloAnexo, ARotuloCurtoAnexo, ANaoTributavel, InicioCatalogo,
    DateNullable.NullInstance));
end;

procedure TTestAtividadeSimplesService.AdicionarTipoReceita(
  ARepositorio: StubAtividadeSimplesRepository; ACodigo: Integer;
  AVedadoNaoTributavel: Boolean);
begin
  ARepositorio.AdicionarTipoReceita(TipoReceitaBrutaSimples.Create(
    ACodigo, vrsCrt, False, 'Receita ' + IntToStr(ACodigo), True,
    DecimalCalculo.DeTexto('1.0'), False, True, AVedadoNaoTributavel, False,
    InicioCatalogo, DateNullable.NullInstance));
end;

function TTestAtividadeSimplesService.CriarRepositorio:
  IAtividadeSimplesRepository;
var
  Repositorio: StubAtividadeSimplesRepository;
begin
  Repositorio := StubAtividadeSimplesRepository.Create;
  try
    AdicionarTipoReceita(Repositorio, 0, False);
    AdicionarTipoReceita(Repositorio, 1, True);
    AdicionarTipoReceita(Repositorio, 2, True);
    AdicionarTipoReceita(Repositorio, 3, True);
    AdicionarTipoReceita(Repositorio, 4, True);
    AdicionarTipoReceita(Repositorio, 5, True);
    AdicionarTipoReceita(Repositorio, 9, False);

    Repositorio.AdicionarTipoDfe(55);
    Repositorio.AdicionarTipoDfe(57);
    Repositorio.AdicionarTipoDfe(62);
    Repositorio.AdicionarTipoDfe(63);
    Repositorio.AdicionarTipoDfe(65);
    Repositorio.AdicionarTipoDfe(67);
    Repositorio.AdicionarTipoDfe(91);
    Repositorio.AdicionarTipoDfe(93);

    AdicionarAtividade(Repositorio, '01', 1,
      'Revenda de mercadorias, venda de mercadorias industrializadas pelo contribuinte',
      'I', '', 'I', 'I', False);
    AdicionarAtividade(Repositorio, '02', 2,
      'Operações com os demais bens materiais, sem incidência de ICMS',
      'I', '', 'I, menos ICMS', 'I', False);
    AdicionarAtividade(Repositorio, '03', 3,
      'Venda de mercadorias industrializadas pelo contribuinte, com industrialização incentivada na Zona Franca de Manaus',
      'II', '', 'II', 'II', False);
    AdicionarAtividade(Repositorio, '04', 4,
      'Operações com os demais bens materiais, com industrialização incentivada na Zona Franca de Manaus, sem incidência de ICMS',
      'II', '', 'II, menos ICMS', 'II', False);
    AdicionarAtividade(Repositorio, '05', 5,
      'Prestação de serviços de transporte intermunicipal e interestadual de carga ou de passageiros autorizados no inciso VI do art. 17 da LC 123',
      'III', '', 'III, menos ISS, mais ICMS do I', 'III', False);
    AdicionarAtividade(Repositorio, '06', 6,
      'Prestação de serviços de comunicação',
      'III', '', 'III, menos ISS, mais ICMS do I', 'III', False);
    AdicionarAtividade(Repositorio, '07', 7,
      'Prestação de serviços, cessão de direitos, de uso ou de espaço com incidência do ISS, tributados exclusivamente pelo Anexo III',
      'III', '', 'III', 'III', False);
    AdicionarAtividade(Repositorio, '08', 8,
      'Prestação de serviços contábeis autorizados a pagar o ISS em valor fixo em guia do Município',
      'III', '', 'III, menos o ISS', 'III', False);
    AdicionarAtividade(Repositorio, '09', 9,
      'Prestação de serviços - Sujeitos ao Fator "R"',
      'V', 'III', 'III ou V', 'III ou V', False);
    AdicionarAtividade(Repositorio, '10', 10,
      'Prestação de serviços de transporte municipal rodoviário, metroviário, ferroviário e aquaviário de passageiros relacionados no subitem 16.01 da lista anexa à LC 116/2003',
      'III', '', 'III', 'III', False);
    AdicionarAtividade(Repositorio, '11', 11,
      'Locação de bens móveis e operações com serviços, bens imateriais e direitos, inclusive com bens imóveis, sem incidência de ISS',
      'III', '', 'III, menos o ISS', 'III', False);
    AdicionarAtividade(Repositorio, '12', 12,
      'Prestação de serviços da área da construção civil relacionados nos subitens 7.02 e 7.05 da lista anexa à LC 116/2003',
      'III', '', 'III', 'III', False);
    AdicionarAtividade(Repositorio, '13', 13,
      'Prestação de serviços da área da construção civil relacionados nos subitens 7.02 e 7.05 da lista anexa à LC 116/2003',
      'IV', '', 'IV', 'IV', False);
    AdicionarAtividade(Repositorio, '14', 14,
      'Prestação de serviços', 'IV', '', 'IV', 'IV', False);
    AdicionarAtividade(Repositorio, '90', 15,
      'Operações não Tributáveis', '', '', 'Não tributável', 'Não tributável',
      True);

    Repositorio.AdicionarVinculo(1, 55);
    Repositorio.AdicionarVinculo(1, 65);
    Repositorio.AdicionarVinculo(2, 55);
    Repositorio.AdicionarVinculo(2, 65);
    Repositorio.AdicionarVinculo(3, 55);
    Repositorio.AdicionarVinculo(3, 65);
    Repositorio.AdicionarVinculo(4, 55);
    Repositorio.AdicionarVinculo(4, 65);
    Repositorio.AdicionarVinculo(5, 57);
    Repositorio.AdicionarVinculo(5, 63);
    Repositorio.AdicionarVinculo(5, 67);
    Repositorio.AdicionarVinculo(5, 93);
    Repositorio.AdicionarVinculo(6, 62);
    Repositorio.AdicionarVinculo(7, 91);
    Repositorio.AdicionarVinculo(8, 91);
    Repositorio.AdicionarVinculo(9, 91);
    Repositorio.AdicionarVinculo(10, 91);
    Repositorio.AdicionarVinculo(11, 91);
    Repositorio.AdicionarVinculo(12, 91);
    Repositorio.AdicionarVinculo(13, 91);
    Repositorio.AdicionarVinculo(14, 91);
    Repositorio.AdicionarVinculo(15, 55);
    Repositorio.AdicionarVinculo(15, 57);
    Repositorio.AdicionarVinculo(15, 62);
    Repositorio.AdicionarVinculo(15, 63);
    Repositorio.AdicionarVinculo(15, 65);
    Repositorio.AdicionarVinculo(15, 67);
    Repositorio.AdicionarVinculo(15, 91);
    Repositorio.AdicionarVinculo(15, 93);

    Result := Repositorio;
  except
    Repositorio.Free;
    raise;
  end;
end;

procedure TTestAtividadeSimplesService.Setup;
begin
  FAtividadeRepository := CriarRepositorio;
  FClassificacao := StubClassificacaoTributariaSimplesRepository.Create;
  FService := AtividadeSimplesService.Create(FAtividadeRepository,
    FClassificacao);
end;

procedure TTestAtividadeSimplesService.TearDown;
begin
  FService := nil;
  FClassificacao := nil;
  FAtividadeRepository := nil;
end;

function TTestAtividadeSimplesService.IndiceDoCodigo(
  const AAtividades: AtividadeSimplesDomainArray;
  const ACodigo: string): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to High(AAtividades) do
    if (not AAtividades[I].Codigo.IsNull) and
      (AAtividades[I].Codigo.Value = ACodigo) then
      Exit(I);
end;

function TTestAtividadeSimplesService.Listar(const ATpDoc: IntegerNullable;
  const ACClassTrib: StringNullable): AtividadeSimplesDomainArray;
begin
  Result := FService.Listar(DataFatoGerador, ATpDoc, ACClassTrib);
end;

procedure TTestAtividadeSimplesService.
  DeveListarAsQuinzeAtividadesNaOrdemDoCatalogo;
const
  CODIGOS: array[0..14] of string = (
    '01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12',
    '13', '14', '90');
var
  Atividades: AtividadeSimplesDomainArray;
  I: Integer;
begin
  Atividades := Listar(IntegerNullable.NullInstance,
    StringNullable.NullInstance);

  Assert.AreEqual(15, Length(Atividades));
  for I := 0 to High(CODIGOS) do
  begin
    Assert.AreEqual(CODIGOS[I], Atividades[I].Codigo.Value);
    Assert.AreEqual(I + 1, Atividades[I].Ordem);
  end;

  Assert.IsTrue(Atividades[8].SujeitaFatorR);
  Assert.IsFalse(Atividades[0].SujeitaFatorR);
  Assert.IsFalse(Atividades[14].SujeitaFatorR);
end;

procedure TTestAtividadeSimplesService.DeveMarcarAdmissibilidadeDeNFeENFCe;
var
  Atividades: AtividadeSimplesDomainArray;
  Indice: Integer;
begin
  Atividades := Listar(IntegerNullable.Create(55),
    StringNullable.NullInstance);
  Assert.AreEqual(15, Length(Atividades));

  for Indice in [0, 1, 2, 3, 14] do
  begin
    Assert.IsFalse(Atividades[Indice].AdmissivelNoDocumento.IsNull);
    Assert.IsTrue(Atividades[Indice].AdmissivelNoDocumento.Value);
    Assert.IsTrue(Atividades[Indice].Disponivel);
  end;

  Assert.IsFalse(Atividades[4].AdmissivelNoDocumento.Value);
  Assert.IsFalse(Atividades[4].Disponivel);
  Assert.IsFalse(Atividades[6].AdmissivelNoDocumento.Value);
  Assert.IsFalse(Atividades[6].Disponivel);

  Atividades := Listar(IntegerNullable.Create(65),
    StringNullable.NullInstance);
  Assert.IsTrue(Atividades[0].AdmissivelNoDocumento.Value);
  Assert.IsTrue(Atividades[14].AdmissivelNoDocumento.Value);
  Assert.IsFalse(Atividades[4].AdmissivelNoDocumento.Value);
end;

procedure TTestAtividadeSimplesService.
  DeveListarOsDocumentosAdmissiveisOrdenados;
var
  Atividades: AtividadeSimplesDomainArray;
  Indice: Integer;
begin
  Atividades := Listar(IntegerNullable.NullInstance,
    StringNullable.NullInstance);

  Indice := IndiceDoCodigo(Atividades, '90');
  Assert.AreEqual(8, Length(Atividades[Indice].TpDocsAdmissiveis));
  Assert.AreEqual(55, Atividades[Indice].TpDocsAdmissiveis[0]);
  Assert.AreEqual(57, Atividades[Indice].TpDocsAdmissiveis[1]);
  Assert.AreEqual(62, Atividades[Indice].TpDocsAdmissiveis[2]);
  Assert.AreEqual(63, Atividades[Indice].TpDocsAdmissiveis[3]);
  Assert.AreEqual(65, Atividades[Indice].TpDocsAdmissiveis[4]);
  Assert.AreEqual(67, Atividades[Indice].TpDocsAdmissiveis[5]);
  Assert.AreEqual(91, Atividades[Indice].TpDocsAdmissiveis[6]);
  Assert.AreEqual(93, Atividades[Indice].TpDocsAdmissiveis[7]);

  Indice := IndiceDoCodigo(Atividades, '05');
  Assert.AreEqual(4, Length(Atividades[Indice].TpDocsAdmissiveis));
  Assert.AreEqual(57, Atividades[Indice].TpDocsAdmissiveis[0]);
  Assert.AreEqual(63, Atividades[Indice].TpDocsAdmissiveis[1]);
  Assert.AreEqual(67, Atividades[Indice].TpDocsAdmissiveis[2]);
  Assert.AreEqual(93, Atividades[Indice].TpDocsAdmissiveis[3]);

  Indice := IndiceDoCodigo(Atividades, '07');
  Assert.AreEqual(1, Length(Atividades[Indice].TpDocsAdmissiveis));
  Assert.AreEqual(91, Atividades[Indice].TpDocsAdmissiveis[0]);
end;

procedure TTestAtividadeSimplesService.
  DeveTornarAtividadeNoventaIncompativelComTpRBSNDeUmACinco;
const
  CLASSIFICACOES: array[0..4] of string = (
    '000001', '000002', '000003', '550001', '000005');
var
  Atividades: AtividadeSimplesDomainArray;
  Codigo: string;
  Indice: Integer;
begin
  for Codigo in CLASSIFICACOES do
  begin
    Atividades := Listar(IntegerNullable.NullInstance,
      StringNullable.Create(Codigo));
    Indice := IndiceDoCodigo(Atividades, '90');
    Assert.IsFalse(Atividades[Indice].CompativelComClassTrib.IsNull, Codigo);
    Assert.IsFalse(Atividades[Indice].CompativelComClassTrib.Value, Codigo);
    Assert.IsFalse(Atividades[Indice].Disponivel, Codigo);

    Indice := IndiceDoCodigo(Atividades, '01');
    Assert.IsTrue(Atividades[Indice].CompativelComClassTrib.Value, Codigo);
    Assert.IsTrue(Atividades[Indice].Disponivel, Codigo);
  end;
end;

procedure TTestAtividadeSimplesService.
  DeveTornarAtividadeNoventaCompativelComTpRBSNZeroENove;
const
  CLASSIFICACOES: array[0..1] of string = ('410001', '000009');
var
  Atividades: AtividadeSimplesDomainArray;
  Codigo: string;
  Indice: Integer;
begin
  for Codigo in CLASSIFICACOES do
  begin
    Atividades := Listar(IntegerNullable.NullInstance,
      StringNullable.Create(Codigo));
    Indice := IndiceDoCodigo(Atividades, '90');
    Assert.IsTrue(Atividades[Indice].CompativelComClassTrib.Value, Codigo);
    Assert.IsTrue(Atividades[Indice].Disponivel, Codigo);
    Assert.AreEqual(15, Length(Atividades));
  end;
end;

procedure TTestAtividadeSimplesService.
  DeveRetornarListaVaziaAntesDeDoisMilEVinteESete;
var
  Atividades: AtividadeSimplesDomainArray;
begin
  Atividades := FService.Listar(EncodeDate(2026, 12, 31),
    IntegerNullable.NullInstance, StringNullable.NullInstance);
  Assert.AreEqual(0, Length(Atividades));
end;

procedure TTestAtividadeSimplesService.DeveFalharComClassificacaoDesconhecida;
begin
  Assert.WillRaise(
    procedure
    begin
      FService.Listar(DataFatoGerador, IntegerNullable.NullInstance,
        StringNullable.Create('999999'));
    end,
    ECatalogoAtividadeSimplesInvalido);
end;

procedure TTestAtividadeSimplesService.
  DeveFalharComTipoDeDocumentoDesconhecido;
begin
  Assert.WillRaise(
    procedure
    begin
      FService.Listar(DataFatoGerador, IntegerNullable.Create(77),
        StringNullable.NullInstance);
    end,
    ECatalogoAtividadeSimplesInvalido);
end;

procedure TTestAtividadeSimplesService.DeveAceitarTipoDeDocumentoConhecido;
var
  Atividades: AtividadeSimplesDomainArray;
begin
  Atividades := Listar(IntegerNullable.Create(55),
    StringNullable.NullInstance);
  Assert.AreEqual(15, Length(Atividades));
end;

procedure TTestAtividadeSimplesService.
  DeveRetornarFalsoParaCodigoDesconhecidoSemNormalizar;
var
  Atividade: AtividadeSimplesDomain;
begin
  Assert.IsFalse(FService.BuscarPorCodigo('99', DataFatoGerador,
    IntegerNullable.NullInstance, StringNullable.NullInstance, Atividade));
  Assert.IsFalse(FService.BuscarPorCodigo('7', DataFatoGerador,
    IntegerNullable.NullInstance, StringNullable.NullInstance, Atividade));
end;

procedure TTestAtividadeSimplesService.DeveEncontrarAtividadePorCodigo;
var
  Atividade: AtividadeSimplesDomain;
begin
  Assert.IsTrue(FService.BuscarPorCodigo('09', DataFatoGerador,
    IntegerNullable.NullInstance, StringNullable.NullInstance, Atividade));
  Assert.AreEqual('09', Atividade.Codigo.Value);
  Assert.IsTrue(Atividade.SujeitaFatorR);
end;

procedure TTestAtividadeSimplesService.DeveRetornarFalsoParaCodigoAntesDoCatalogo;
var
  Atividade: AtividadeSimplesDomain;
begin
  Assert.IsFalse(FService.BuscarPorCodigo('09', EncodeDate(2026, 12, 31),
    IntegerNullable.NullInstance, StringNullable.NullInstance, Atividade));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestAtividadeSimplesService);

end.
