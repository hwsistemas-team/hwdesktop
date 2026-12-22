unit Teste_ValidacaoImpostoSeletivo;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  IPreparacaoCalculoServiceUnit,
  PreparacaoCalculoServiceInterUnit,
  CalcularTributoInputUnit,
  CompraGovernamentalInputUnit,
  ItemCalculoInputUnit,
  ImpostoSeletivoInputUnit,
  TributacaoRegularInputUnit,
  PreparacaoResultadoUnit,
  ValidacaoOutputUnit,
  ValidacaoItemOutputUnit,
  TipoTributoEnumUnit,
  IMunicipiosRepositoryUnit,
  MunicipioEtdUnit,
  INcmsRepositoryUnit,
  NcmEtdUnit,
  INbsRepositoryUnit,
  NbsEtdUnit,
  ITributoSituacaoTributariaRepositoryUnit,
  TributoSituacaoTributariaEtdUnit,
  SituacaoTributariaEtdUnit,
  ITratamentoClassificacaoRepositoryUnit,
  TratamentoClassificacaoEtdUnit,
  AliquotaAdValoremDTOUnit,
  IAliquotaAdValoremProdutoRepositoryUnit,
  IAliquotaAdValoremServicoRepositoryUnit,
  IAliquotaAdRemProdutoRepositoryUnit,
  AliquotaAdRemModelUnit,
  IClassificacaoTributariaServiceUnit,
  NcmAplicavelServiceUnit,
  NbsAplicavelServiceUnit,
  ClassificacaoTributariaModelUnit,
  ClassificacaoTributariaCalculoModelUnit,
  TratamentoClassificacaoModelUnit,
  CurrencyNullableUnit,
  DateAndTimeNullableUnit,
  StringNullableUnit,
  IntegerNullableUnit,
  BaseCalculoUnificadaServiceUnit,
  TipoDfeEtdUnit,
  TipoDfeClassificacaoServiceUnit,
  TipoDfeClassificacaoEtdUnit,
  ITipoDfeClassificacaoRepositoryUnit,
  NomenclaturaServiceUnit,
  ValidacaoNomenclaturaServiceUnit,
  INcmAplicavelRepositoryUnit,
  INbsAplicavelRepositoryUnit,
  NcmAplicavelEtdUnit,
  NbsAplicavelEtdUnit,
  CodigosErroValidacao,
  EValidacaoRTCUnit;

type
  TFakeMunicipiosRepositoryIS = class(IMunicipiosRepository)
  public
    constructor Create; reintroduce;
    function ObterMunicipio(Codigo: Integer): MunicipioEtd; override;
    function ListarTodos(): MunicipiosEtd; override;
  end;

  TFakeNcmsRepositoryIS = class(INcmsRepository)
  public
    constructor Create; reintroduce;
    function ObterNcm(const Ncm: string; Data: TDate): NcmEtd; override;
    function ObterNcmMaisRecente(const Ncm: string): NcmEtd; override;
  end;

  TFakeNbsRepositoryIS = class(INbsRepository)
  public
    constructor Create; reintroduce;
    function ObterNbs(const Nbs: string; Data: TDate): NbsEtd; override;
  end;

  TFakeTributoSituacaoRepositoryIS = class(ITributoSituacaoTributariaRepository)
  private
    FCstValido: string;
  public
    constructor Create(const ACstValido: string); reintroduce;
    function Obter(const CST: string; TipoTributoId: TipoTributoEnum; Data: TDate):
      TributoSituacaoTributariaEtd; override;
  end;

  TFakeTratamentoClassificacaoRepositoryIS = class(ITratamentoClassificacaoRepository)
  public
    constructor Create; reintroduce;
    function ObterTratamentoClassificacaomodel(ClassificacaoFiscalId: Integer;
      Data: TDate): TratamentoClassificacaoModel; override;
    function ObterTratamentoClassificacao(ClassificacaoFiscalId: Integer;
      Data: TDate): TratamentoClassificacaoEtd; override;
    function ObterTratamentoClassificacao(const cClassTrib: string;
      TipoTributo: TipoTributoEnum; Data: TDate): TratamentoClassificacaoEtd; override;
  end;

  TFakeAliquotaAdValoremProdutoRepositoryIS = class(IAliquotaAdValoremProdutoRepository)
  private
    FAliquota: CurrencyNullable;
    FExisteIncidencia: Boolean;
  public
    constructor Create(const AAliquota: CurrencyNullable; AExisteIncidencia: Boolean); reintroduce;
    function ObterAliquota(const Ncm: string; TipoTributo: TipoTributoEnum;
      Data: TDate): CurrencyNullable; override;
    function ExisteNcmAdValorem(const Ncm: string; Data: TDate): Boolean; override;
    function BuscarAliquotaAdValorem(const Ncm: string; Data: TDate): AliquotaAdValoremDTO; override;
  end;

  TFakeAliquotaAdValoremServicoRepositoryIS = class(IAliquotaAdValoremServicoRepository)
  public
    constructor Create; reintroduce;
    function ObterAliquotaAdValorem(const Nbs: string; TipoTributo: TipoTributoEnum;
      ClassifiscacaoTributariaId: Integer; Data: TDate): CurrencyNullable; override;
    function ObterAliquotaAdValoremPorClassificacaoTributaria(TipoTributo: TipoTributoEnum;
      ClassifiscacaoTributariaId: Integer; Data: TDate): CurrencyNullable; override;
    function ExisteNbsAdValorem(const Nbs: string; Data: TDate): Boolean; override;
    function BuscarAliquotaAdValorem(const Nbs: string; Data: TDate): AliquotaAdValoremDTO; override;
  end;

  TFakeAliquotaAdRemProdutoRepositoryIS = class(IAliquotaAdRemProdutoRepository)
  private
    FAdRem: AliquotaAdRemModel;
  public
    constructor Create(const AAdRem: AliquotaAdRemModel); reintroduce;
    function ObterAliquotaAdRem(const Ncm: string; TipoTributo: TipoTributoEnum;
      Data: TDate): AliquotaAdRemModel; override;
    function ExisteAliquotaAdRem(const Ncm: string; Data: TDate): Boolean; override;
  end;

  TFakeClassificacaoTributariaServiceIS = class(TInterfacedObject, IClassificacaoTributariaService)
  private
    FCbsIbs: ClassificacaoTributariaModel;
    FImpostoSeletivo: ClassificacaoTributariaModel;
  public
    constructor Create(const ACbsIbs, AImpostoSeletivo: ClassificacaoTributariaModel);
    function ObterClassificacaoTributariaCbsIbs(const CClassTrib: string;
      Data: TDate): ClassificacaoTributariaModel;
    function ObterClassificacaoTributariaImpostoSeletivo(const CClassTrib: string;
      Data: TDate): ClassificacaoTributariaModel;
    function ObterClassificacaoTributariaCalculo(Id: Integer): ClassificacaoTributariaCalculoModel;
  end;

  TFakeNcmAplicavelServiceIS = class(TInterfacedObject, INcmAplicavelService)
  public
    function Validar(const Ncm: string; ClassificacaoId: Integer; Data: TDate;
      Tributos: string): ValidacaoOutput;
    function CriticarNcmContraAnexo(const Ncm: string; ClassificacaoId: Integer;
      Data: TDate; Tributos: string): ValidacaoOutput;
  end;

  TFakeNbsAplicavelServiceIS = class(TInterfacedObject, INbsAplicavelService)
  public
    function Validar(const Nbs: string; ClassificacaoId: Integer; Data: TDate;
      const Tributos: string): ValidacaoOutput;
    function CriticarNbsContraAnexo(const Nbs: string; ClassificacaoId: Integer;
      Data: TDate; const Tributos: string): ValidacaoOutput;
  end;

  TFakeNcmAplicavelRepositoryIS = class(INcmAplicavelRepository)
  public
    constructor Create; reintroduce;
    function ObterPorNcmeClassificacaoId(NCM: string; ClassificacaoId: Integer;
      Data: TDate): NcmsAplicaveisEtd; override;
    function ExistePorClassificacaoId(ClassificacaoId: Integer; Data: TDate): Boolean; override;
  end;

  TFakeNbsAplicavelRepositoryIS = class(INbsAplicavelRepository)
  public
    constructor Create; reintroduce;
    function ObterPorNbseClassificacaoId(NCM: string; ClassificacaoId: Integer;
      Data: TDate): NbssAplicaveisEtd; override;
    function ExistePorClassificacaoId(ClassificacaoId: Integer; Data: TDate): Boolean; override;
  end;

  TFakeTipoDfeClassificacaoRepositoryIS = class(ITipoDfeClassificacaoRepository)
  private
    FTipoDfe: TipoDfeEtd;
  public
    constructor Create(const ATipoDfe: TipoDfeEtd); reintroduce;
    function Buscar(ClassificacaoId: Integer; Data: TDate): TipoDfeClassificacaoEtdList; override;
  end;

  [TestFixture]
  TTeste_ValidacaoImpostoSeletivo = class
  private
    FService: IPreparacaoCalculoServiceInter;
    FMunicipiosRepo: TFakeMunicipiosRepositoryIS;
    FNcmsRepo: TFakeNcmsRepositoryIS;
    FNbsRepo: TFakeNbsRepositoryIS;
    FTributoSituacaoRepo: TFakeTributoSituacaoRepositoryIS;
    FTratamentoClassRepo: TFakeTratamentoClassificacaoRepositoryIS;
    FAliqAdValoremProdRepo: TFakeAliquotaAdValoremProdutoRepositoryIS;
    FAliqAdValoremServRepo: TFakeAliquotaAdValoremServicoRepositoryIS;
    FAliqAdRemProdRepo: TFakeAliquotaAdRemProdutoRepositoryIS;
    FNcmAplicavelRepo: TFakeNcmAplicavelRepositoryIS;
    FNbsAplicavelRepo: TFakeNbsAplicavelRepositoryIS;
    FTipoDfeClassificacaoRepo: TFakeTipoDfeClassificacaoRepositoryIS;
    FTipoDfe: TipoDfeEtd;

    procedure CriarService(const AAdValorem: CurrencyNullable; const AAdRem: AliquotaAdRemModel;
      const AClassificacaoIS: ClassificacaoTributariaModel; AExisteIncidencia: Boolean);
    function CriarDocumento(AData: TDate): CalcularTributoInput;
    function CriarItem(const AIS: ImpostoSeletivoInput): ItemCalculoInput;
    function CriarIS(const ACst, ACClassTrib: string; const AQuantidade: CurrencyNullable;
      const AUnidade: string): ImpostoSeletivoInput;
    function CriarTipoDfe(const ASigla: string; ATipo: Integer): TipoDfeEtd;
    procedure ExecutarEsperandoErro(const ATipoDfe: TipoDfeEtd; out ACodigo, AMensagem: string);
    function ContarCodigo(const V: ValidacaoOutput; ACodigo: Integer): Integer;
    function DetalhesComCodigo(const V: ValidacaoOutput; ACodigo: Integer): string;
    function PossuiMensagem(const V: ValidacaoOutput; const ATrecho: string): Boolean;
  public
    [TearDown]
    procedure TearDown;

    [Test]
    procedure teste_D10_2026_ValidaCstEClassificacaoDoIS;

    [Test]
    procedure teste_Whitelist_Nfse_Reg032;

    [Test]
    procedure teste_Whitelist_Cte_Reg032;

    [Test]
    procedure teste_Whitelist_Nfe_NaoRejeita;


    [Test]
    procedure teste_Incidencia_2027_SemGrupo_Reg013;

    [Test]
    procedure teste_Incidencia_2027_ComGrupoSemAliquota_Reg035;

    [Test]
    procedure teste_SemIncidencia_2027_NaoRejeita;

    [Test]
    procedure teste_UnidadeDiferente_NaoCritica;

    [Test]
    procedure teste_AntesDoMarcoIS_AliquotaSemGrupo_NaoExige;

    [Test]
    procedure teste_AntesDoMarcoIS_ComGrupo_ResolveAliquota;

    [Test]
    procedure teste_NoMarcoIS_AliquotaSemGrupo_Reg013;

  end;

implementation

uses
  InicioVigenciaRtcUnit;

type
  TInicioVigenciaRtcProviderFixoIS = class(TInterfacedObject, IInicioVigenciaRtcProvider)
  private
    FData: TDate;
  public
    constructor Create(const AData: TDate);
    function ObterIbsCbs: TDate;
    function ObterImpostoSeletivo: TDate;
  end;

constructor TInicioVigenciaRtcProviderFixoIS.Create(const AData: TDate);
begin
  inherited Create;
  FData := AData;
end;

function TInicioVigenciaRtcProviderFixoIS.ObterIbsCbs: TDate;
begin
  Result := FData;
end;

function TInicioVigenciaRtcProviderFixoIS.ObterImpostoSeletivo: TDate;
begin
  Result := FData;
end;

const
  CST_VALIDO = '000';
  NCM_ITEM = '24021000';
  CCLASS_TRIB_CBS_IBS = '000001';
  CCLASS_TRIB_IS = '000002';

{ TFakeMunicipiosRepositoryIS }

constructor TFakeMunicipiosRepositoryIS.Create;
begin
  inherited Create(nil);
end;

function TFakeMunicipiosRepositoryIS.ObterMunicipio(Codigo: Integer): MunicipioEtd;
begin
  Result := nil;
end;

function TFakeMunicipiosRepositoryIS.ListarTodos: MunicipiosEtd;
begin
  Result := nil;
end;

{ TFakeNcmsRepositoryIS }

constructor TFakeNcmsRepositoryIS.Create;
begin
  inherited Create(nil);
end;

function TFakeNcmsRepositoryIS.ObterNcm(const Ncm: string; Data: TDate): NcmEtd;
begin
  Result := NcmEtd.Create(
    Ncm,
    'NCM de teste',
    EncodeDate(2020, 1, 1),
    DateNullable.NullInstance(),
    '',
    StringNullable.NullInstance(),
    '',
    StringNullable.NullInstance(),
    nsPresent
  );
end;

function TFakeNcmsRepositoryIS.ObterNcmMaisRecente(const Ncm: string): NcmEtd;
begin
  Result := nil;
end;

{ TFakeNbsRepositoryIS }

constructor TFakeNbsRepositoryIS.Create;
begin
  inherited Create(nil);
end;

function TFakeNbsRepositoryIS.ObterNbs(const Nbs: string; Data: TDate): NbsEtd;
begin
  Result := nil;
end;

{ TFakeTributoSituacaoRepositoryIS }

constructor TFakeTributoSituacaoRepositoryIS.Create(const ACstValido: string);
begin
  inherited Create(nil);
  FCstValido := ACstValido;
end;

function TFakeTributoSituacaoRepositoryIS.Obter(const CST: string; TipoTributoId: TipoTributoEnum;
  Data: TDate): TributoSituacaoTributariaEtd;
var
  situacao: SituacaoTributariaEtd;
begin
  if CST <> FCstValido then
    Exit(nil);

  situacao := SituacaoTributariaEtd.Create(
    1, CST, 'Situacao tributaria de teste',
    False, False, False, False, False, False, False,
    EncodeDate(2020, 1, 1), DateNullable.NullInstance());
  Result := TributoSituacaoTributariaEtd.Create(
    1, 1, TipoTributoId, EncodeDate(2020, 1, 1), DateNullable.NullInstance(), situacao);
end;

{ TFakeTratamentoClassificacaoRepositoryIS }

constructor TFakeTratamentoClassificacaoRepositoryIS.Create;
begin
  inherited Create(nil);
end;

function TFakeTratamentoClassificacaoRepositoryIS.ObterTratamentoClassificacaomodel(
  ClassificacaoFiscalId: Integer; Data: TDate): TratamentoClassificacaoModel;
begin
  Result := TratamentoClassificacaoModel.Create(1, ClassificacaoFiscalId, False, False);
end;

function TFakeTratamentoClassificacaoRepositoryIS.ObterTratamentoClassificacao(
  ClassificacaoFiscalId: Integer; Data: TDate): TratamentoClassificacaoEtd;
begin
  Result := nil;
end;

function TFakeTratamentoClassificacaoRepositoryIS.ObterTratamentoClassificacao(
  const cClassTrib: string; TipoTributo: TipoTributoEnum; Data: TDate): TratamentoClassificacaoEtd;
begin
  Result := nil;
end;

{ TFakeAliquotaAdValoremProdutoRepositoryIS }

constructor TFakeAliquotaAdValoremProdutoRepositoryIS.Create(const AAliquota: CurrencyNullable;
  AExisteIncidencia: Boolean);
begin
  inherited Create(nil);
  FAliquota := AAliquota;
  FExisteIncidencia := AExisteIncidencia;
end;

function TFakeAliquotaAdValoremProdutoRepositoryIS.ObterAliquota(const Ncm: string;
  TipoTributo: TipoTributoEnum; Data: TDate): CurrencyNullable;
begin
  Result := FAliquota;
end;

function TFakeAliquotaAdValoremProdutoRepositoryIS.ExisteNcmAdValorem(const Ncm: string;
  Data: TDate): Boolean;
begin
  Result := FExisteIncidencia;
end;

function TFakeAliquotaAdValoremProdutoRepositoryIS.BuscarAliquotaAdValorem(const Ncm: string;
  Data: TDate): AliquotaAdValoremDTO;
begin
  Result := AliquotaAdValoremDTO.NullInstance();
end;

{ TFakeAliquotaAdValoremServicoRepositoryIS }

constructor TFakeAliquotaAdValoremServicoRepositoryIS.Create;
begin
  inherited Create(nil);
end;

function TFakeAliquotaAdValoremServicoRepositoryIS.ObterAliquotaAdValorem(const Nbs: string;
  TipoTributo: TipoTributoEnum; ClassifiscacaoTributariaId: Integer; Data: TDate): CurrencyNullable;
begin
  Result := CurrencyNullable.NullInstance();
end;

function TFakeAliquotaAdValoremServicoRepositoryIS.ObterAliquotaAdValoremPorClassificacaoTributaria(
  TipoTributo: TipoTributoEnum; ClassifiscacaoTributariaId: Integer; Data: TDate): CurrencyNullable;
begin
  Result := CurrencyNullable.NullInstance();
end;

function TFakeAliquotaAdValoremServicoRepositoryIS.ExisteNbsAdValorem(const Nbs: string;
  Data: TDate): Boolean;
begin
  Result := False;
end;

function TFakeAliquotaAdValoremServicoRepositoryIS.BuscarAliquotaAdValorem(const Nbs: string;
  Data: TDate): AliquotaAdValoremDTO;
begin
  Result := AliquotaAdValoremDTO.NullInstance();
end;

{ TFakeAliquotaAdRemProdutoRepositoryIS }

constructor TFakeAliquotaAdRemProdutoRepositoryIS.Create(const AAdRem: AliquotaAdRemModel);
begin
  inherited Create(nil);
  FAdRem := AAdRem;
end;

function TFakeAliquotaAdRemProdutoRepositoryIS.ObterAliquotaAdRem(const Ncm: string;
  TipoTributo: TipoTributoEnum; Data: TDate): AliquotaAdRemModel;
begin
  Result := FAdRem;
end;

function TFakeAliquotaAdRemProdutoRepositoryIS.ExisteAliquotaAdRem(const Ncm: string;
  Data: TDate): Boolean;
begin
  Result := False;
end;

{ TFakeClassificacaoTributariaServiceIS }

constructor TFakeClassificacaoTributariaServiceIS.Create(const ACbsIbs,
  AImpostoSeletivo: ClassificacaoTributariaModel);
begin
  inherited Create();
  FCbsIbs := ACbsIbs;
  FImpostoSeletivo := AImpostoSeletivo;
end;

function TFakeClassificacaoTributariaServiceIS.ObterClassificacaoTributariaCbsIbs(
  const CClassTrib: string; Data: TDate): ClassificacaoTributariaModel;
begin
  Result := FCbsIbs;
end;

function TFakeClassificacaoTributariaServiceIS.ObterClassificacaoTributariaImpostoSeletivo(
  const CClassTrib: string; Data: TDate): ClassificacaoTributariaModel;
begin
  Result := FImpostoSeletivo;
end;

function TFakeClassificacaoTributariaServiceIS.ObterClassificacaoTributariaCalculo(
  Id: Integer): ClassificacaoTributariaCalculoModel;
begin
  Result := ClassificacaoTributariaCalculoModel.NullInstance();
end;

{ TFakeNcmAplicavelServiceIS }

function TFakeNcmAplicavelServiceIS.Validar(const Ncm: string; ClassificacaoId: Integer;
  Data: TDate; Tributos: string): ValidacaoOutput;
begin
  Result := ValidacaoOutput.Create();
end;

function TFakeNcmAplicavelServiceIS.CriticarNcmContraAnexo(const Ncm: string;
  ClassificacaoId: Integer; Data: TDate; Tributos: string): ValidacaoOutput;
begin
  Result := ValidacaoOutput.Create();
end;

{ TFakeNbsAplicavelServiceIS }

function TFakeNbsAplicavelServiceIS.Validar(const Nbs: string; ClassificacaoId: Integer;
  Data: TDate; const Tributos: string): ValidacaoOutput;
begin
  Result := ValidacaoOutput.Create();
end;

function TFakeNbsAplicavelServiceIS.CriticarNbsContraAnexo(const Nbs: string;
  ClassificacaoId: Integer; Data: TDate; const Tributos: string): ValidacaoOutput;
begin
  Result := ValidacaoOutput.Create();
end;

{ TFakeNcmAplicavelRepositoryIS }

constructor TFakeNcmAplicavelRepositoryIS.Create;
begin
  inherited Create(nil);
end;

function TFakeNcmAplicavelRepositoryIS.ObterPorNcmeClassificacaoId(NCM: string;
  ClassificacaoId: Integer; Data: TDate): NcmsAplicaveisEtd;
begin
  Result := nil;
end;

function TFakeNcmAplicavelRepositoryIS.ExistePorClassificacaoId(ClassificacaoId: Integer;
  Data: TDate): Boolean;
begin
  Result := True;
end;

{ TFakeNbsAplicavelRepositoryIS }

constructor TFakeNbsAplicavelRepositoryIS.Create;
begin
  inherited Create(nil);
end;

function TFakeNbsAplicavelRepositoryIS.ObterPorNbseClassificacaoId(NCM: string;
  ClassificacaoId: Integer; Data: TDate): NbssAplicaveisEtd;
begin
  Result := nil;
end;

function TFakeNbsAplicavelRepositoryIS.ExistePorClassificacaoId(ClassificacaoId: Integer;
  Data: TDate): Boolean;
begin
  Result := False;
end;

{ TFakeTipoDfeClassificacaoRepositoryIS }

constructor TFakeTipoDfeClassificacaoRepositoryIS.Create(const ATipoDfe: TipoDfeEtd);
begin
  inherited Create(nil);
  FTipoDfe := ATipoDfe;
end;

function TFakeTipoDfeClassificacaoRepositoryIS.Buscar(ClassificacaoId: Integer;
  Data: TDate): TipoDfeClassificacaoEtdList;
begin
  Result := TipoDfeClassificacaoEtdList.Create(True);
  Result.Add(TipoDfeClassificacaoEtd.CreateEtd(
    1, ClassificacaoId, FTipoDfe.Id, EncodeDate(2020, 1, 1), DateNullable.NullInstance(), FTipoDfe));
end;

{ TTeste_ValidacaoImpostoSeletivo }

procedure TTeste_ValidacaoImpostoSeletivo.TearDown;
begin
  InicioVigenciaRtc.Registrar(nil);
  FService := nil;
  FTipoDfeClassificacaoRepo.Free;
  FNbsAplicavelRepo.Free;
  FNcmAplicavelRepo.Free;
  FAliqAdRemProdRepo.Free;
  FAliqAdValoremServRepo.Free;
  FAliqAdValoremProdRepo.Free;
  FTratamentoClassRepo.Free;
  FTributoSituacaoRepo.Free;
  FNbsRepo.Free;
  FNcmsRepo.Free;
  FMunicipiosRepo.Free;
end;

procedure TTeste_ValidacaoImpostoSeletivo.CriarService(const AAdValorem: CurrencyNullable;
  const AAdRem: AliquotaAdRemModel; const AClassificacaoIS: ClassificacaoTributariaModel;
  AExisteIncidencia: Boolean);
var
  classTribService: IClassificacaoTributariaService;
  ncmAplicavelService: INcmAplicavelService;
  nbsAplicavelService: INbsAplicavelService;
  nomenclatura: NomenclaturaService;
  validacaoNomenclatura: ValidacaoNomenclaturaService;
  tipoDfeClassificacao: TipoDfeClassificacaoService;
begin
  FMunicipiosRepo := TFakeMunicipiosRepositoryIS.Create();
  FNcmsRepo := TFakeNcmsRepositoryIS.Create();
  FNbsRepo := TFakeNbsRepositoryIS.Create();
  FTributoSituacaoRepo := TFakeTributoSituacaoRepositoryIS.Create(CST_VALIDO);
  FTratamentoClassRepo := TFakeTratamentoClassificacaoRepositoryIS.Create();
  FAliqAdValoremProdRepo := TFakeAliquotaAdValoremProdutoRepositoryIS.Create(AAdValorem, AExisteIncidencia);
  FAliqAdValoremServRepo := TFakeAliquotaAdValoremServicoRepositoryIS.Create();
  FAliqAdRemProdRepo := TFakeAliquotaAdRemProdutoRepositoryIS.Create(AAdRem);
  FNcmAplicavelRepo := TFakeNcmAplicavelRepositoryIS.Create();
  FNbsAplicavelRepo := TFakeNbsAplicavelRepositoryIS.Create();
  FTipoDfeClassificacaoRepo := TFakeTipoDfeClassificacaoRepositoryIS.Create(FTipoDfe);

  classTribService := TFakeClassificacaoTributariaServiceIS.Create(
    ClassificacaoTributariaModel.Create(1, CCLASS_TRIB_CBS_IBS, '', CST_VALIDO), AClassificacaoIS);
  ncmAplicavelService := TFakeNcmAplicavelServiceIS.Create();
  nbsAplicavelService := TFakeNbsAplicavelServiceIS.Create();

  nomenclatura := NomenclaturaService.Create(
    classTribService, FNcmAplicavelRepo, FNbsAplicavelRepo, FTipoDfeClassificacaoRepo);
  validacaoNomenclatura := ValidacaoNomenclaturaService.Create(
    nomenclatura, ncmAplicavelService, nbsAplicavelService);
  tipoDfeClassificacao := TipoDfeClassificacaoService.Create(FTipoDfeClassificacaoRepo);

  FService := PreparacaoCalculoServiceInter.Create(
    FMunicipiosRepo,
    FNcmsRepo,
    FNbsRepo,
    FTributoSituacaoRepo,
    nil,
    FTratamentoClassRepo,
    ncmAplicavelService,
    nbsAplicavelService,
    FAliqAdValoremProdRepo,
    FAliqAdValoremServRepo,
    FAliqAdRemProdRepo,
    nil,
    classTribService,
    BaseCalculoUnificadaService.Create(),
    tipoDfeClassificacao,
    validacaoNomenclatura
  );
end;

function TTeste_ValidacaoImpostoSeletivo.CriarDocumento(AData: TDate): CalcularTributoInput;
begin
  Result := CalcularTributoInput.Create(
    AData, 4314902, 'RS', nil, CompraGovernamentalInput.NullInstance(), 0);
end;

function TTeste_ValidacaoImpostoSeletivo.CriarItem(const AIS: ImpostoSeletivoInput): ItemCalculoInput;
begin
  Result := ItemCalculoInput.Create(
    1,
    NCM_ITEM,
    CCLASS_TRIB_CBS_IBS,
    CST_VALIDO,
    AIS,
    TributacaoRegularInput.NullInstance(),
    CurrencyNullable.Create(200),
    CurrencyNullable.Create(1),
    'UN'
  );
end;

function TTeste_ValidacaoImpostoSeletivo.CriarIS(const ACst, ACClassTrib: string;
  const AQuantidade: CurrencyNullable; const AUnidade: string): ImpostoSeletivoInput;
begin
  Result := ImpostoSeletivoInput.Create(
    ACst, ACClassTrib, CurrencyNullable.Create(200), AQuantidade, AUnidade,
    CurrencyNullable.Create(0));
end;

function TTeste_ValidacaoImpostoSeletivo.CriarTipoDfe(const ASigla: string;
  ATipo: Integer): TipoDfeEtd;
begin
  Result := TipoDfeEtd.CreateEtd(
    1, IntegerNullable.Create(ATipo), ASigla, ASigla, EncodeDate(2020, 1, 1),
    DateNullable.NullInstance());
end;

procedure TTeste_ValidacaoImpostoSeletivo.ExecutarEsperandoErro(const ATipoDfe: TipoDfeEtd;
  out ACodigo, AMensagem: string);
var
  documento: CalcularTributoInput;
  item: ItemCalculoInput;
begin
  ACodigo := '';
  AMensagem := '';
  documento := CriarDocumento(EncodeDate(2026, 1, 1));
  item := CriarItem(CriarIS(CST_VALIDO, CCLASS_TRIB_IS, CurrencyNullable.Create(1), 'UN'));

  try
    FService.Preparar(documento, item, ATipoDfe);
    Assert.Fail('A validacao do Imposto Seletivo deveria interromper o item');
  except
    on E: EValidacaoRTC do
    begin
      ACodigo := E.Codigo;
      AMensagem := E.Message;
    end;
  end;
end;

function TTeste_ValidacaoImpostoSeletivo.ContarCodigo(const V: ValidacaoOutput;
  ACodigo: Integer): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to High(V.Validacoes) do
    if V.Validacoes[I].Codigo = ACodigo then
      Inc(Result);
end;

function TTeste_ValidacaoImpostoSeletivo.DetalhesComCodigo(const V: ValidacaoOutput;
  ACodigo: Integer): string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to High(V.Validacoes) do
    if V.Validacoes[I].Codigo = ACodigo then
      Result := Result + ' | ' + V.Validacoes[I].Detalhe;
end;

function TTeste_ValidacaoImpostoSeletivo.PossuiMensagem(const V: ValidacaoOutput;
  const ATrecho: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to High(V.Validacoes) do
    if Pos(ATrecho, V.Validacoes[I].Detalhe) > 0 then
    begin
      Result := True;
      Exit;
    end;
end;

procedure TTeste_ValidacaoImpostoSeletivo.teste_D10_2026_ValidaCstEClassificacaoDoIS;
var
  documento: CalcularTributoInput;
  item: ItemCalculoInput;
  resultado: PreparacaoResultado;
begin
  // 2026 sem aliquota resolvida: CST e classificacao do IS ainda sao validados (D10).
  FTipoDfe := TipoDfeEtd.NullInstance();
  CriarService(CurrencyNullable.NullInstance(), AliquotaAdRemModel.NullInstance(),
    ClassificacaoTributariaModel.Create(2, CCLASS_TRIB_IS, '', '200'), False);

  documento := CriarDocumento(EncodeDate(2026, 1, 1));
  item := CriarItem(CriarIS('100', CCLASS_TRIB_IS, CurrencyNullable.Create(1), 'UN'));
  resultado := FService.Preparar(documento, item);

  Assert.AreEqual(1, ContarCodigo(resultado.Validacoes, ECOD_CLASSTRIB_NAO_VINCULADA_COM_CST),
    'a classificacao do IS divergente do CST do IS deve ser criticada em 2026');
  Assert.IsTrue(Pos('IS', DetalhesComCodigo(resultado.Validacoes, ECOD_CLASSTRIB_NAO_VINCULADA_COM_CST)) > 0,
    'a mensagem da classificacao do IS deve identificar o Imposto Seletivo');
  Assert.AreEqual(1, ContarCodigo(resultado.Validacoes, ECOD_SITUACAO_TRI_NAO_EXISTE),
    'o CST do grupo IS deve ser validado com o valor do proprio grupo');
end;

procedure TTeste_ValidacaoImpostoSeletivo.teste_Whitelist_Nfse_Reg032;
var
  codigo, mensagem: string;
begin
  FTipoDfe := CriarTipoDfe('NFS-e', 99);
  CriarService(CurrencyNullable.Create(13), AliquotaAdRemModel.NullInstance(),
    ClassificacaoTributariaModel.Create(2, CCLASS_TRIB_IS, '', CST_VALIDO), False);

  ExecutarEsperandoErro(FTipoDfe, codigo, mensagem);

  Assert.AreEqual(CODIGO_IMPOSTO_SELETIVO_NAO_ADMITIDO_TIPO_DFE, codigo);
  Assert.IsTrue(Pos('(tpDoc) 99', mensagem) > 0, 'a mensagem deve citar o tpDoc do documento');
end;

procedure TTeste_ValidacaoImpostoSeletivo.teste_Whitelist_Cte_Reg032;
var
  codigo, mensagem: string;
begin
  FTipoDfe := CriarTipoDfe('CT-e', 57);
  CriarService(CurrencyNullable.Create(13), AliquotaAdRemModel.NullInstance(),
    ClassificacaoTributariaModel.Create(2, CCLASS_TRIB_IS, '', CST_VALIDO), False);

  ExecutarEsperandoErro(FTipoDfe, codigo, mensagem);

  Assert.AreEqual(CODIGO_IMPOSTO_SELETIVO_NAO_ADMITIDO_TIPO_DFE, codigo);
  Assert.IsTrue(Pos('(tpDoc) 57', mensagem) > 0, 'a mensagem deve citar o tpDoc do documento');
end;

procedure TTeste_ValidacaoImpostoSeletivo.teste_Whitelist_Nfe_NaoRejeita;
var
  documento: CalcularTributoInput;
  item: ItemCalculoInput;
begin
  FTipoDfe := CriarTipoDfe('NF-e', 55);
  CriarService(CurrencyNullable.Create(13), AliquotaAdRemModel.NullInstance(),
    ClassificacaoTributariaModel.Create(2, CCLASS_TRIB_IS, '', CST_VALIDO), False);

  documento := CriarDocumento(EncodeDate(2026, 1, 1));
  item := CriarItem(CriarIS(CST_VALIDO, CCLASS_TRIB_IS, CurrencyNullable.Create(1), 'UN'));

  // NF-e admite Imposto Seletivo: nenhuma excecao deve interromper o item.
  FService.Preparar(documento, item, FTipoDfe);
  Assert.IsTrue(True);
end;

procedure TTeste_ValidacaoImpostoSeletivo.teste_Incidencia_2027_SemGrupo_Reg013;
var
  codigo, mensagem: string;
  documento: CalcularTributoInput;
  item: ItemCalculoInput;
begin
  FTipoDfe := TipoDfeEtd.NullInstance();
  CriarService(CurrencyNullable.NullInstance(), AliquotaAdRemModel.NullInstance(),
    ClassificacaoTributariaModel.Create(2, CCLASS_TRIB_IS, '', CST_VALIDO), True);

  documento := CriarDocumento(EncodeDate(2027, 1, 1));
  item := CriarItem(ImpostoSeletivoInput.NullInstance());

  codigo := '';
  mensagem := '';
  try
    FService.Preparar(documento, item);
    Assert.Fail('incidencia sem grupo do Imposto Seletivo deveria interromper o item');
  except
    on E: EValidacaoRTC do
    begin
      codigo := E.Codigo;
      mensagem := E.Message;
    end;
  end;

  Assert.AreEqual(CODIGO_IMPOSTO_SELETIVO_NAO_INFORMADO, codigo);
  Assert.IsTrue(Pos('Dados do Imposto Seletivo devem ser informados para NCM ' + NCM_ITEM, mensagem) > 0,
    'a mensagem deve preservar o texto oficial com a nomenclatura e o codigo');
  Assert.IsTrue(Pos('01/01/2027', mensagem) > 0, 'a mensagem deve citar a data do fato gerador');
end;

procedure TTeste_ValidacaoImpostoSeletivo.teste_Incidencia_2027_ComGrupoSemAliquota_Reg035;
var
  codigo, mensagem: string;
  documento: CalcularTributoInput;
  item: ItemCalculoInput;
begin
  FTipoDfe := TipoDfeEtd.NullInstance();
  CriarService(CurrencyNullable.NullInstance(), AliquotaAdRemModel.NullInstance(),
    ClassificacaoTributariaModel.Create(2, CCLASS_TRIB_IS, '', CST_VALIDO), True);

  documento := CriarDocumento(EncodeDate(2027, 1, 1));
  item := CriarItem(CriarIS(CST_VALIDO, CCLASS_TRIB_IS, CurrencyNullable.Create(1), 'UN'));

  codigo := '';
  mensagem := '';
  try
    FService.Preparar(documento, item);
    Assert.Fail('grupo do IS sem aliquota em ano de incidencia deveria interromper o item');
  except
    on E: EValidacaoRTC do
    begin
      codigo := E.Codigo;
      mensagem := E.Message;
    end;
  end;

  Assert.AreEqual(CODIGO_ALIQUOTA_IMPOSTO_SELETIVO_NAO_INFORMADA, codigo);
  Assert.IsTrue(Pos('aliquotasNominais.impostoSeletivo', mensagem) > 0,
    'a mensagem deve indicar onde a aliquota nominal deve ser informada');
  Assert.IsTrue(Pos('NCM ' + NCM_ITEM, mensagem) > 0,
    'a mensagem deve citar a nomenclatura e o codigo');
end;

procedure TTeste_ValidacaoImpostoSeletivo.teste_SemIncidencia_2027_NaoRejeita;
var
  documento: CalcularTributoInput;
  item: ItemCalculoInput;
begin
  FTipoDfe := TipoDfeEtd.NullInstance();
  CriarService(CurrencyNullable.NullInstance(), AliquotaAdRemModel.NullInstance(),
    ClassificacaoTributariaModel.Create(2, CCLASS_TRIB_IS, '', CST_VALIDO), False);

  documento := CriarDocumento(EncodeDate(2027, 1, 1));
  item := CriarItem(ImpostoSeletivoInput.NullInstance());

  // Sem cadastro de incidencia para o NCM, a ausencia do grupo IS nao e criticada.
  FService.Preparar(documento, item);
  Assert.IsTrue(True);
end;

procedure TTeste_ValidacaoImpostoSeletivo.teste_AntesDoMarcoIS_AliquotaSemGrupo_NaoExige;
var
  documento: CalcularTributoInput;
  item: ItemCalculoInput;
  resultado: PreparacaoResultado;
begin
  // DEC-13: antes do marco do IS a aliquota cadastrada nao torna o grupo IS obrigatorio.
  InicioVigenciaRtc.Registrar(TInicioVigenciaRtcProviderFixoIS.Create(EncodeDate(2027, 3, 1)));
  FTipoDfe := TipoDfeEtd.NullInstance();
  CriarService(CurrencyNullable.Create(13), AliquotaAdRemModel.NullInstance(),
    ClassificacaoTributariaModel.Create(2, CCLASS_TRIB_IS, '', CST_VALIDO), True);

  documento := CriarDocumento(EncodeDate(2027, 2, 28));
  item := CriarItem(ImpostoSeletivoInput.NullInstance());
  resultado := FService.Preparar(documento, item);

  Assert.IsTrue(resultado.Operacao.TratamentoClassificacao.AliquotaImpostoSeletivo.IsNull,
    'sem grupo IS antes do marco nao deve haver aliquota do IS');
end;

procedure TTeste_ValidacaoImpostoSeletivo.teste_AntesDoMarcoIS_ComGrupo_ResolveAliquota;
var
  documento: CalcularTributoInput;
  item: ItemCalculoInput;
  resultado: PreparacaoResultado;
begin
  // DEC-13: antes do marco do IS o IS enviado pelo ERP continua sendo calculado.
  InicioVigenciaRtc.Registrar(TInicioVigenciaRtcProviderFixoIS.Create(EncodeDate(2027, 3, 1)));
  FTipoDfe := TipoDfeEtd.NullInstance();
  CriarService(CurrencyNullable.Create(13), AliquotaAdRemModel.NullInstance(),
    ClassificacaoTributariaModel.Create(2, CCLASS_TRIB_IS, '', CST_VALIDO), True);

  documento := CriarDocumento(EncodeDate(2027, 2, 28));
  item := CriarItem(CriarIS(CST_VALIDO, CCLASS_TRIB_IS, CurrencyNullable.Create(1), 'UN'));
  resultado := FService.Preparar(documento, item);

  Assert.IsFalse(resultado.Operacao.TratamentoClassificacao.AliquotaImpostoSeletivo.IsNull,
    'o grupo IS enviado antes do marco deve resolver a aliquota do IS');
end;

procedure TTeste_ValidacaoImpostoSeletivo.teste_NoMarcoIS_AliquotaSemGrupo_Reg013;
var
  codigo: string;
  documento: CalcularTributoInput;
  item: ItemCalculoInput;
begin
  InicioVigenciaRtc.Registrar(TInicioVigenciaRtcProviderFixoIS.Create(EncodeDate(2027, 3, 1)));
  FTipoDfe := TipoDfeEtd.NullInstance();
  CriarService(CurrencyNullable.Create(13), AliquotaAdRemModel.NullInstance(),
    ClassificacaoTributariaModel.Create(2, CCLASS_TRIB_IS, '', CST_VALIDO), True);

  documento := CriarDocumento(EncodeDate(2027, 3, 1));
  item := CriarItem(ImpostoSeletivoInput.NullInstance());

  codigo := '';
  try
    FService.Preparar(documento, item);
    Assert.Fail('a partir do marco do IS a aliquota cadastrada exige o grupo IS');
  except
    on E: EValidacaoRTC do
      codigo := E.Codigo;
  end;

  Assert.AreEqual(CODIGO_IMPOSTO_SELETIVO_NAO_INFORMADO, codigo);
end;

procedure TTeste_ValidacaoImpostoSeletivo.teste_UnidadeDiferente_NaoCritica;
var
  documento: CalcularTributoInput;
  item: ItemCalculoInput;
  resultado: PreparacaoResultado;
begin
  FTipoDfe := TipoDfeEtd.NullInstance();
  CriarService(CurrencyNullable.NullInstance(), AliquotaAdRemModel.Create(21.30, 'UN'),
    ClassificacaoTributariaModel.Create(2, CCLASS_TRIB_IS, '', CST_VALIDO), False);

  documento := CriarDocumento(EncodeDate(2026, 1, 1));
  item := CriarItem(CriarIS(CST_VALIDO, CCLASS_TRIB_IS, CurrencyNullable.Create(2), 'KG'));
  resultado := FService.Preparar(documento, item);

  Assert.IsFalse(PossuiMensagem(resultado.Validacoes, 'diferente da unidade'),
    'a unidade do IS nao deve ser comparada com a unidade da aliquota');
  Assert.IsFalse(PossuiMensagem(resultado.Validacoes, 'unidade de medida do Imposto Seletivo'),
    'a unidade informada deve ser aceita mesmo quando difere da unidade da aliquota');
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_ValidacaoImpostoSeletivo);

end.
