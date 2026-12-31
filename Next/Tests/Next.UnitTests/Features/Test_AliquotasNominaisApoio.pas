unit Test_AliquotasNominaisApoio;

interface

uses
  System.SysUtils, Data.DB, DUnitX.TestFramework,
  AliquotaNominalCamposRegras, AliquotaNominalEtdUnit, AliquotaNominalTypesUnit,
  TipoTributoEnumUnit, ValidationEntityOutputUnit, SelecaoEntidadeOption,
  LocalidadesIbgeSelecoesBuilder, FakeMunicipiosRepositoryUnit,
  AliquotasNominaisQueryDefinition, FilterCriterion, IDataSetReaderUnit, ParameterValueUnit,
  DatasetResultOperations, ColumnLayoutPreferences, IDataAtualProviderUnit,
  FilterDefinition, ProcessosProviderUnit;

type
  TDataFixaStub = class(TInterfacedObject, IDataAtualProvider)
  public
    Data: TDate;
    function Hoje: TDate;
  end;

  TLeitorFabricaStub = class(TInterfacedObject, ISqlDataSetReaderFactory)
  public
    function CreateReader(const SQL: string; const Params: ParametersValues): IDataSetReader;
  end;

  TPreferenciasColunasStub = class(TInterfacedObject, IColumnLayoutPreferences)
  public
    function Load(const ADatasetId: string): TColumnLayoutEntries;
    procedure Save(const ADatasetId: string; const AEntries: TColumnLayoutEntries);
    procedure Reset(const ADatasetId: string);
  end;

  [TestFixture]
  TTestAliquotasNominaisApoio = class
  private
    function CamposValidos: TCamposAliquotaNominal;
    procedure ConferirOpcoes(const ACampo: TFilterFieldDefinition; const ACodigos: array of Integer;
      const ARotulos: array of string);
  public
    [Test]
    procedure CbsAceitaSomenteReferenciaSemEnte;
    [Test]
    procedure UfEMunicipioDependemDoTributoEDoTipo;
    [Test]
    procedure FimDaVigenciaEmBrancoFicaEmAberto;
    [Test]
    procedure TextoInvalidoEReportadoSemAlterarORascunho;
    [Test]
    procedure CamposDesabilitadosNaoVaoParaORascunho;
    [Test]
    procedure AliquotaAceitaAteQuatroCasas;
    [Test]
    procedure SeletoresUsamOCodigoIbge;
    [Test]
    procedure ConsultaCalculaSituacaoPelaDataAtual;
    [Test]
    procedure FiltrosEnumeradosUsamOCodigoGravado;
    [Test]
    procedure FiltroRapidoUsaOsRotulosDasColunas;
    [Test]
    procedure ProcessosAliqSaoRegistradosNoLoteOnze;
  end;

implementation

uses
  ProcessoAtualizacaoModelUnit;

type
  TConsultaExposta = class(TAliquotasNominaisQueryDefinition)
  public
    procedure Montar(const ACriterios: TFilterCriteria; out ASql: string;
      out AParametros: ParametersValues);
  end;

procedure TConsultaExposta.Montar(const ACriterios: TFilterCriteria; out ASql: string;
  out AParametros: ParametersValues);
begin
  with CreateQueryDefinition(ACriterios) do
  begin
    ASql := Sql;
    AParametros := Parameters;
  end;
end;

{ Stubs }

function TDataFixaStub.Hoje: TDate;
begin
  Result := Data;
end;

function TLeitorFabricaStub.CreateReader(const SQL: string;
  const Params: ParametersValues): IDataSetReader;
begin
  Result := nil;
end;

function TPreferenciasColunasStub.Load(const ADatasetId: string): TColumnLayoutEntries;
begin
  Result := nil;
end;

procedure TPreferenciasColunasStub.Save(const ADatasetId: string;
  const AEntries: TColumnLayoutEntries);
begin
end;

procedure TPreferenciasColunasStub.Reset(const ADatasetId: string);
begin
end;

{ TTestAliquotasNominaisApoio }

function TTestAliquotasNominaisApoio.CamposValidos: TCamposAliquotaNominal;
begin
  Result := Default(TCamposAliquotaNominal);
  Result.TipoTributo := tbtIBSMun;
  Result.TipoAliquota := tanPadrao;
  Result.CodigoUf := '35';
  Result.CodigoMunicipio := '3509502';
  Result.Aliquota := '2,5';
  Result.InicioVigencia := '01/01/2027';
  Result.FimVigencia := '  /  /    ';
  Result.FonteOficial := ' Lei municipal ';
end;

procedure TTestAliquotasNominaisApoio.CbsAceitaSomenteReferenciaSemEnte;
var
  Estado: TEstadoCamposAliquotaNominal;
begin
  Estado := TEstadoCamposAliquotaNominal.De(tbtCBS, tanPadrao);

  Assert.IsTrue(Estado.TipoAliquotaFixo);
  Assert.AreEqual(Ord(tanReferencia), Ord(Estado.TipoAliquota));
  Assert.IsFalse(Estado.UfHabilitada);
  Assert.IsFalse(Estado.MunicipioHabilitado);
end;

procedure TTestAliquotasNominaisApoio.UfEMunicipioDependemDoTributoEDoTipo;
var
  Estado: TEstadoCamposAliquotaNominal;
begin
  Estado := TEstadoCamposAliquotaNominal.De(tbtIBSUF, tanPadrao);
  Assert.IsFalse(Estado.TipoAliquotaFixo);
  Assert.IsTrue(Estado.UfHabilitada);
  Assert.IsFalse(Estado.MunicipioHabilitado);

  Estado := TEstadoCamposAliquotaNominal.De(tbtIBSMun, tanPadrao);
  Assert.IsTrue(Estado.UfHabilitada);
  Assert.IsTrue(Estado.MunicipioHabilitado);

  Estado := TEstadoCamposAliquotaNominal.De(tbtIBSMun, tanReferencia);
  Assert.IsFalse(Estado.UfHabilitada);
  Assert.IsFalse(Estado.MunicipioHabilitado);
end;

procedure TTestAliquotasNominaisApoio.FimDaVigenciaEmBrancoFicaEmAberto;
var
  Campos: TCamposAliquotaNominal;
  Rascunho: AliquotaNominalEtd;
  Validacao: ValidationEntityOutput;
begin
  Campos := CamposValidos;
  Rascunho := AliquotaNominalEtd.Create;
  try
    Assert.IsTrue(Campos.AplicarEm(Rascunho, Validacao));
    Assert.IsFalse(Rascunho.FimVigencia.HasValue);
    Assert.AreEqual(EncodeDate(2027, 1, 1), TDate(Rascunho.InicioVigencia));
    Assert.AreEqual(35, Rascunho.CodigoUfIbge.Value);
    Assert.AreEqual(3509502, Rascunho.CodigoMunIbge.Value);
    Assert.IsTrue(Rascunho.Aliquota = 2.5);
    Assert.AreEqual('Lei municipal', Rascunho.FonteOficial);

    Campos.FimVigencia := '31/12/2027';
    Assert.IsTrue(Campos.AplicarEm(Rascunho, Validacao));
    Assert.IsTrue(Rascunho.FimVigencia.HasValue);
    Assert.AreEqual(EncodeDate(2027, 12, 31), TDate(Rascunho.FimVigencia.Value));
  finally
    Rascunho.Free;
  end;
end;

procedure TTestAliquotasNominaisApoio.TextoInvalidoEReportadoSemAlterarORascunho;
var
  Campos: TCamposAliquotaNominal;
  Rascunho: AliquotaNominalEtd;
  Validacao: ValidationEntityOutput;
begin
  Campos := CamposValidos;
  Campos.Aliquota := '';
  Campos.FimVigencia := '31/02/2027';

  Rascunho := AliquotaNominalEtd.Create;
  try
    Assert.IsFalse(Campos.AplicarEm(Rascunho, Validacao));
    Assert.AreEqual(2, Integer(Length(Validacao.Validations)));
    Assert.AreEqual('Aliquota', Validacao.Validations[0].FieldName);
    Assert.AreEqual('FimVigencia', Validacao.Validations[1].FieldName);
    Assert.AreEqual(Ord(tbtUnassigned), Ord(Rascunho.TipoTributo));
    Assert.AreEqual('', Rascunho.FonteOficial);
  finally
    Rascunho.Free;
  end;
end;

procedure TTestAliquotasNominaisApoio.CamposDesabilitadosNaoVaoParaORascunho;
var
  Campos: TCamposAliquotaNominal;
  Rascunho: AliquotaNominalEtd;
  Validacao: ValidationEntityOutput;
begin
  Campos := CamposValidos;
  Campos.TipoTributo := tbtCBS;

  Rascunho := AliquotaNominalEtd.Create;
  try
    Assert.IsTrue(Campos.AplicarEm(Rascunho, Validacao));
    Assert.AreEqual(Ord(tanReferencia), Ord(Rascunho.TipoAliquota));
    Assert.IsFalse(Rascunho.CodigoUfIbge.HasValue);
    Assert.IsFalse(Rascunho.CodigoMunIbge.HasValue);
  finally
    Rascunho.Free;
  end;
end;

procedure TTestAliquotasNominaisApoio.AliquotaAceitaAteQuatroCasas;
var
  Valor: Currency;
begin
  Assert.IsTrue(TryLerAliquotaNominal('17,7005', Valor));
  Assert.IsTrue(Valor = 17.7005);
  Assert.IsTrue(TryLerAliquotaNominal('0.1', Valor));
  Assert.IsTrue(Valor = 0.1);
  Assert.IsFalse(TryLerAliquotaNominal('1,00001', Valor));
  Assert.IsFalse(TryLerAliquotaNominal('1.000,5', Valor));
  Assert.IsFalse(TryLerAliquotaNominal('abc', Valor));
  Assert.AreEqual('8,8000', FormatarAliquotaNominal(8.8));
end;

procedure TTestAliquotasNominaisApoio.SeletoresUsamOCodigoIbge;
var
  Municipios: TFakeMunicipiosRepository;
  CarregarUfs: TCarregarSelecaoEntidade;
  CarregarMunicipios: TCarregarSelecaoEntidade;
  Opcoes: TSelecaoEntidadeOptions;
  CodigoUf: Integer;
begin
  Municipios := TFakeMunicipiosRepository.Create;
  try
    Municipios.AdicionarUf(35, 'SP', 'São Paulo');
    Municipios.AdicionarMunicipio(3509502, 35, 'Campinas');

    CarregarUfs := CriarCarregadorUfs(Municipios);
    CarregarMunicipios := CriarCarregadorMunicipios(Municipios,
      function: Integer
      begin
        Result := CodigoUf;
      end);

    Assert.IsTrue(CarregarUfs('', Opcoes));
    Assert.AreEqual(1, Integer(Length(Opcoes)));
    Assert.AreEqual('35', Opcoes[0].Id);
    Assert.AreEqual('SP - São Paulo', Opcoes[0].Texto);

    CodigoUf := 0;
    Assert.IsTrue(CarregarMunicipios('', Opcoes));
    Assert.AreEqual(0, Integer(Length(Opcoes)));

    CodigoUf := 35;
    Assert.IsTrue(CarregarMunicipios('', Opcoes));
    Assert.AreEqual(1, Integer(Length(Opcoes)));
    Assert.AreEqual('3509502', Opcoes[0].Id);
    Assert.AreEqual('Campinas (3509502)', Opcoes[0].Texto);
  finally
    CarregarUfs := nil;
    CarregarMunicipios := nil;
    Municipios.Free;
  end;
end;

procedure TTestAliquotasNominaisApoio.ConsultaCalculaSituacaoPelaDataAtual;
var
  Data: TDataFixaStub;
  DataIntf: IDataAtualProvider;
  Consulta: TConsultaExposta;
  Sql: string;
  Parametros: ParametersValues;
begin
  Data := TDataFixaStub.Create;
  DataIntf := Data;
  Data.Data := EncodeDate(2027, 6, 30);

  Consulta := TConsultaExposta.Create(TLeitorFabricaStub.Create,
    TDataSetResultOperations.Create(nil), TPreferenciasColunasStub.Create, DataIntf);
  try
    Consulta.Montar(nil, Sql, Parametros);

    Assert.Contains(Sql, 'from ALIQUOTA_NOMINAL a');
    Assert.Contains(Sql, 'where a.ATIVO = 1');
    Assert.Contains(Sql, 'left join CIDADES_IBGE');
    Assert.Contains(Sql, 'from ESTADOS');
    Assert.Contains(Sql, 'order by TIPO_TRIBUTO');
    Assert.AreEqual(2, Integer(Length(Parametros)));
    Assert.AreEqual('HOJE', Parametros[0].Name);
    Assert.AreEqual(EncodeDate(2027, 6, 30), TDate(Parametros[0].AsDateTime));
    Assert.AreEqual('DATA_LIMITE_REVISAO', Parametros[1].Name);
    Assert.AreEqual(EncodeDate(2027, 4, 1), TDate(Parametros[1].AsDateTime));
  finally
    Consulta.Free;
  end;
end;

procedure TTestAliquotasNominaisApoio.ConferirOpcoes(const ACampo: TFilterFieldDefinition;
  const ACodigos: array of Integer; const ARotulos: array of string);
var
  Indice: Integer;
begin
  Assert.AreEqual(Integer(Length(ACodigos)), Integer(Length(ACampo.Options)), ACampo.Id);
  for Indice := 0 to High(ACodigos) do
  begin
    Assert.AreEqual(ACodigos[Indice], ACampo.Options[Indice].Code, ACampo.Id);
    Assert.AreEqual(ARotulos[Indice], ACampo.Options[Indice].Label_, ACampo.Id);
  end;
end;

procedure TTestAliquotasNominaisApoio.FiltrosEnumeradosUsamOCodigoGravado;
var
  Consulta: TConsultaExposta;
  Filtros: TFilterDefinition;
  Criterios: TFilterCriteria;
  Sql: string;
  Parametros: ParametersValues;
begin
  Consulta := TConsultaExposta.Create(TLeitorFabricaStub.Create,
    TDataSetResultOperations.Create(nil), TPreferenciasColunasStub.Create, TDataFixaStub.Create);
  try
    Filtros := Consulta.GetFiltersDef;
    Assert.AreEqual(0, Filtros.FieldIndex('ORIGEM'));
    Assert.AreEqual(1, Filtros.FieldIndex('TIPO_TRIBUTO'));
    Assert.AreEqual(2, Filtros.FieldIndex('TIPO_ALIQUOTA'));
    Assert.AreEqual(-1, Filtros.FieldIndex('ORIGEM_DESCRICAO'));
    Assert.AreEqual(-1, Filtros.FieldIndex('TRIBUTO_DESCRICAO'));
    Assert.AreEqual(-1, Filtros.FieldIndex('TIPO_ALIQUOTA_DESCRICAO'));
    ConferirOpcoes(Filtros.Fields[0], [1, 2], ['API', 'Usuário']);
    ConferirOpcoes(Filtros.Fields[1], [2, 3, 4], ['CBS', 'IBS Estadual', 'IBS Municipal']);
    ConferirOpcoes(Filtros.Fields[2], [1, 2], ['Referência', 'Padrão']);

    Criterios := [CreateCriterion('TIPO_TRIBUTO', foIn, TFilterValue.FromInteger(Ord(tbtIBSUF)))];
    Consulta.Montar(Criterios, Sql, Parametros);

    Assert.Contains(Sql, 'TIPO_TRIBUTO in (:');
    Assert.AreEqual(3, Integer(Length(Parametros)));
    Assert.AreEqual(3, Parametros[2].AsInteger);
  finally
    Consulta.Free;
  end;
end;

procedure TTestAliquotasNominaisApoio.FiltroRapidoUsaOsRotulosDasColunas;
var
  Consulta: TConsultaExposta;

  procedure Conferir(const ACampo: string; const ACodigo: Integer; const ARotulo: string);
  var
    Coluna: TStringField;
    Definicao: TFilterFieldDefinition;
  begin
    Coluna := TStringField.Create(nil);
    try
      Coluna.FieldName := ACampo;
      Definicao := Consulta.GetResultOperation.QuickFilterFieldDefinition(Coluna);
      Assert.IsTrue(Definicao.IsEnumerated, ACampo);
      Assert.AreEqual(ARotulo, Definicao.OptionLabel(ACodigo), ACampo);
    finally
      Coluna.Free;
    end;
  end;

begin
  Consulta := TConsultaExposta.Create(TLeitorFabricaStub.Create,
    TDataSetResultOperations.Create(nil), TPreferenciasColunasStub.Create, TDataFixaStub.Create);
  try
    Conferir('ORIGEM_DESCRICAO', Ord(oanUsuario), 'Usuário');
    Conferir('TRIBUTO_DESCRICAO', Ord(tbtIBSMun), 'IBS Municipal');
    Conferir('TIPO_ALIQUOTA_DESCRICAO', Ord(tanPadrao), 'Padrão');
  finally
    Consulta.Free;
  end;
end;

procedure TTestAliquotasNominaisApoio.ProcessosAliqSaoRegistradosNoLoteOnze;
var
  Provider: TProcessosProvider;
  Pendentes: AtualizacaoProcessosModel;
  Indice: Integer;
begin
  Provider := TProcessosProvider.Create;
  try
    Pendentes := Provider.ObterPendentes(10);

    Assert.AreEqual(11, Pendentes.UltimaVersao);
    Assert.AreEqual(7, Integer(Length(Pendentes.Processos)));
    for Indice := 0 to High(Pendentes.Processos) do
    begin
      Assert.AreEqual(Format('ALIQ%.3d', [Indice + 1]), Pendentes.Processos[Indice].Codigo);
      Assert.IsTrue(Pendentes.Processos[Indice].GravaAuditoria);
      Assert.AreEqual(Indice = 4, Pendentes.Processos[Indice].ExigeGerente,
        Pendentes.Processos[Indice].Codigo);
    end;
  finally
    Provider.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestAliquotasNominaisApoio);

end.
