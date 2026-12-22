unit PreparacaoCalculoServiceInterUnit;

interface

uses
  IPreparacaoCalculoServiceUnit,
  CalcularTributoInputUnit,
  TipoComunsUnit,
  ValidacaoOutputUnit,
  ValidacaoItemOutputUnit,
  IMunicipiosRepositoryUnit,
  ITributoSituacaoTributariaRepositoryUnit,
  ITratamentoClassificacaoRepositoryUnit,
  IClassificacaoTributariaRepositoryUnit,
  ItemCalculoInputUnit,
  PreparacaoResultadoUnit,
  TipoTributoEnumUnit,
  TratamentoOperacaoModelUnit,
  ClassificacaoTributariaEtdUnit,
  TratamentoClassificacaoEtdUnit,
  INcmsRepositoryUnit,
  INbsRepositoryUnit,
  IAliquotaAdValoremProdutoRepositoryUnit,
  IAliquotaAdValoremServicoRepositoryUnit,
  IAliquotaAdRemProdutoRepositoryUnit,
  AliquotaImpostoSeletivoModelUnit,
  NcmAplicavelServiceUnit,
  NbsAplicavelServiceUnit, IClassificacaoTributariaServiceUnit, ClassificacaoTributariaModelUnit,
  TratamentoClassificacaoModelUnit, IRedutorCompraGovernamentalRepositoryUnit,
  IBaseCalculoUnificadaServiceUnit, IntegerNullableUnit, TipoDfeEtdUnit,
  TipoDfeClassificacaoServiceUnit, ValidacaoNomenclaturaServiceUnit, ModoValidacaoNomenclaturaEnumUnit,
  AliquotaImpostoSeletivoAnaliseUnit;

type
  PreparacaoCalculoServiceInter = class(TInterfacedObject, IPreparacaoCalculoServiceInter)
  private
    FNcmRepo: INcmsRepository;
    FNbsRepo: INbsRepository;
    FMunicipioRepo: IMunicipiosRepository;
    FTributoSituacaoTributariaRepo: ITributoSituacaoTributariaRepository;
    FClassificaoTribRepo: IClassificacaoTributariaRepository;
    FTratamentoClassRepo: ITratamentoClassificacaoRepository;
    FNcmAplicavelService: INcmAplicavelService;
    FNbsAplicavelService: INbsAplicavelService;
    FAliqAdValoremProdRepo: IAliquotaAdValoremProdutoRepository;
    FAliqAdValoremServRepo: IAliquotaAdValoremServicoRepository;
    FAliqAdRemProdRepo: IAliquotaAdRemProdutoRepository;
    FAliquotaAnalise: AliquotaImpostoSeletivoAnalise;
    FRedutorCompraGovernamentalRepo: IRedutorCompraGovernamentalRepository;
    FClassificacaoTributariaService: IClassificacaoTributariaService;
    FBaseCalculoUnificadaService: IBaseCalculoUnificadaService;
    FTipoDfeClassificacaoService: TipoDfeClassificacaoService;
    FValidacaoNomenclaturaService: ValidacaoNomenclaturaService;
    FValidacao: ValidacaoOutput;
    //FClassificacaoRepo: IClassificacaoTributariaRepository;
  private
    procedure ValidarUF(const UF: string; out CodigoUF: Integer);
    procedure ValidarMunicipio(Codigo: Integer; const UF: string);
    procedure ValidarNcmNbs(const Item: ItemCalculoInput; const NCM, NBS: string; Data: TDate);
    procedure ValidarCST(const Cst: string; Numero: Integer; TributoId: TipoTributoEnum;
      Data: TDate); overload;
    procedure ValidarCST(const Item: ItemCalculoInput; TributoId: TipoTributoEnum;
      Data: TDate); overload;
    procedure ValidarAliquotasNominais(const Item: ItemCalculoInput; Data: TDate);
    procedure ValidarQuantidadeEUnidade(const Item: ItemCalculoInput; Aliquota: AliquotaImpostoSeletivoModel);
    procedure ValidarDigitos(const Item: ItemCalculoInput);
    class function DentroLimitesDigitos(const Valor: Double; const MaxInt, MaxFrac: Integer): Boolean; static;
    function ValidarClassificacaoTributariaCbsIbs(const ClassificacaTrib: ClassificacaoTributariaModel; const cst, ncm, nbs, cClassTrib: string): Boolean;
    function ValidarTratamentoClassificacao(
      const TratamentoClass: TratamentoClassificacaoModel; ClassTribId: Integer; Data: TDate
    ): Boolean;
    procedure ValidarClassificacaoTributariaIS(const ClassificacaTrib: ClassificacaoTributariaModel; const cst: string);
    procedure ValidarVinculoTipoDfe(const TipoDfe: TipoDfeEtd; const Classificacao: ClassificacaoTributariaModel;
      Data: TDate);
    procedure ValidarNomenclaturaCbsIbs(const TipoDfe: TipoDfeEtd; const Classificacao: ClassificacaoTributariaModel;
      const Ncm, Nbs: string; Data: TDate);
  private
    function ObterTratamentoOperacao(const Item: ItemCalculoInput; Data: TDate;
      const TipoDfe: TipoDfeEtd): TratamentoOperacaoModel;
    function AnalisarAliquotaImpostoSeletivo(const Item: ItemCalculoInput; Data: TDate): AliquotaImpostoSeletivoModel;
    function PrepararInterno(const Documento: CalcularTributoInput; const Item: ItemCalculoInput;
      const TipoDfe: TipoDfeEtd; const TipoDocumento: IntegerNullable): PreparacaoResultado;
  public
    constructor Create(
      MunicipioRepo: IMunicipiosRepository;
      NcmRepo: INcmsRepository;
      NbsRepo: INbsRepository;
      TributoSituacaoTributariaRepo: ITributoSituacaoTributariaRepository;
      ClassificaoTribRepo: IClassificacaoTributariaRepository;
      TratamentoClassRepo: ITratamentoClassificacaoRepository;
      NcmAplicavelService: INcmAplicavelService;
      NbsAplicavelService: INbsAplicavelService;
      AliqAdValoremProdRepo: IAliquotaAdValoremProdutoRepository;
      AliqAdValoremServRepo: IAliquotaAdValoremServicoRepository;
      AliqAdRemProdRepo: IAliquotaAdRemProdutoRepository;
      RedutorCompraGovernamentalRepo: IRedutorCompraGovernamentalRepository;
      ClassificacaoTributariaService: IClassificacaoTributariaService;
      BaseCalculoUnificadaService: IBaseCalculoUnificadaService;
      TipoDfeClassificacaoService: TipoDfeClassificacaoService;
      ValidacaoNomenclaturaService: ValidacaoNomenclaturaService
    );
    destructor Destroy; override;
    function Preparar(const Documento: CalcularTributoInput; const Item: ItemCalculoInput): PreparacaoResultado; overload;
    function Preparar(const Documento: CalcularTributoInput; const Item: ItemCalculoInput;
      const TipoDocumento: IntegerNullable): PreparacaoResultado; overload;
    function Preparar(const Documento: CalcularTributoInput; const Item: ItemCalculoInput;
      const TipoDfe: TipoDfeEtd): PreparacaoResultado; overload;
  end;

implementation

uses
  SysUtils, StrUtils, DateUtils, InicioVigenciaRtcUnit,
  CodigosErroValidacao, MunicipioEtdUnit, TributoSituacaoTributariaEtdUnit, OperacaoTributacaoModelUnit,
  DoubleNullableUnit, NcmEtdUnit, NbsEtdUnit, CurrencyNullableUnit,
  EValidacaoRTCUnit, ValidacaoBaseCalculoComponentesUnit;

{ PreparacaoCalculoServiceInter }

function PreparacaoCalculoServiceInter.AnalisarAliquotaImpostoSeletivo(
  const Item: ItemCalculoInput; Data: TDate
): AliquotaImpostoSeletivoModel;
begin
  Result := FAliquotaAnalise.Analisar(Item, Data);
end;

constructor PreparacaoCalculoServiceInter.Create(
  MunicipioRepo: IMunicipiosRepository;
  NcmRepo: INcmsRepository;
  NbsRepo: INbsRepository;
  TributoSituacaoTributariaRepo: ITributoSituacaoTributariaRepository;
  ClassificaoTribRepo: IClassificacaoTributariaRepository;
  TratamentoClassRepo: ITratamentoClassificacaoRepository;
  NcmAplicavelService: INcmAplicavelService;
  NbsAplicavelService: INbsAplicavelService;
  AliqAdValoremProdRepo: IAliquotaAdValoremProdutoRepository;
  AliqAdValoremServRepo: IAliquotaAdValoremServicoRepository;
  AliqAdRemProdRepo: IAliquotaAdRemProdutoRepository;
  RedutorCompraGovernamentalRepo: IRedutorCompraGovernamentalRepository;
  ClassificacaoTributariaService: IClassificacaoTributariaService;
  BaseCalculoUnificadaService: IBaseCalculoUnificadaService;
  TipoDfeClassificacaoService: TipoDfeClassificacaoService;
  ValidacaoNomenclaturaService: ValidacaoNomenclaturaService
);
begin
  FMunicipioRepo := MunicipioRepo;
  FNcmRepo := NcmRepo;
  FNbsRepo := NbsRepo;
  FTributoSituacaoTributariaRepo := TributoSituacaoTributariaRepo;
  FClassificaoTribRepo := ClassificaoTribRepo;
  FTratamentoClassRepo := TratamentoClassRepo;
  FNcmAplicavelService := NcmAplicavelService;
  FNbsAplicavelService := NbsAplicavelService;
  FAliqAdValoremProdRepo := AliqAdValoremProdRepo;
  FAliqAdValoremServRepo := AliqAdValoremServRepo;
  FAliqAdRemProdRepo := AliqAdRemProdRepo;
  FAliquotaAnalise := AliquotaImpostoSeletivoAnalise.Create(
    FAliqAdValoremProdRepo, FAliqAdValoremServRepo, FAliqAdRemProdRepo);
  FRedutorCompraGovernamentalRepo := RedutorCompraGovernamentalRepo;
  FClassificacaoTributariaService := ClassificacaoTributariaService;
  FBaseCalculoUnificadaService := BaseCalculoUnificadaService;
  FTipoDfeClassificacaoService := TipoDfeClassificacaoService;
  FValidacaoNomenclaturaService := ValidacaoNomenclaturaService;
end;

destructor PreparacaoCalculoServiceInter.Destroy;
begin
  FAliquotaAnalise.Free();
  FValidacaoNomenclaturaService.Free();
  FTipoDfeClassificacaoService.Free();

  inherited;
end;

function PreparacaoCalculoServiceInter.ValidarClassificacaoTributariaCbsIbs(
  const ClassificacaTrib: ClassificacaoTributariaModel; const cst, ncm, nbs, cClassTrib: string): Boolean;
begin
  Result := True;

  if (ncm = '') and (nbs = '') then
    Exit;

  if ClassificacaTrib.IsNull then
  begin
    FValidacao.Add(ValidacaoItemOutput.CreateFmt(ECOD_CLASSTRIB_NAO_ENCONTRADA,
      '[cClassTrib %s]', [ cClassTrib ]
    ));
    Result := False; // Sem cClassTrib nao tem como continuar
    Exit;
  end;

  if ClassificacaTrib.CST <> cst then
    FValidacao.AddDistinct(ValidacaoItemOutput.CreateFmt(
      ECOD_CLASSTRIB_NAO_VINCULADA_COM_CST, 'cClassTrib %s - CST %s - CBS e IBS', [ClassificacaTrib.Codigo, cst]
    ));
end;

procedure PreparacaoCalculoServiceInter.ValidarClassificacaoTributariaIS(const ClassificacaTrib: ClassificacaoTributariaModel;
  const cst: string);
begin
  if ClassificacaTrib.CST <> cst then
    FValidacao.AddDistinct(ValidacaoItemOutput.CreateFmt(
      ECOD_CLASSTRIB_NAO_VINCULADA_COM_CST, 'cClassTrib %s - CST %s - IS', [ClassificacaTrib.CST, cst]
    ));
end;

procedure PreparacaoCalculoServiceInter.ValidarCST(const Cst: string; Numero: Integer; TributoId: TipoTributoEnum;
  Data: TDate);
var
  sitTrib: TributoSituacaoTributariaEtd;
begin
  sitTrib := FTributoSituacaoTributariaRepo.Obter(Cst, TributoId, Data);
  try
    if (sitTrib = nil) or sitTrib.SituacaoTributaria.IsNull() or (sitTrib.SituacaoTributaria.Codigo = '') then
      FValidacao.Add(
        ValidacaoItemOutput.Create(ECOD_SITUACAO_TRI_NAO_EXISTE,
          Format('[Item %d]', [Numero])
        )
      );
  finally
    sitTrib.Free();
  end;
end;

procedure PreparacaoCalculoServiceInter.ValidarCST(const Item: ItemCalculoInput; TributoId: TipoTributoEnum;
  Data: TDate);
begin
  ValidarCST(Item.CST, Item.Numero, TributoId, Data);
end;

procedure PreparacaoCalculoServiceInter.ValidarMunicipio(Codigo: Integer; const UF: string);
var
  municipio: MunicipioEtd;
begin
  municipio := FMunicipioRepo.ObterMunicipio(Codigo);
  try
    if municipio = nil then
    begin
      FValidacao.AddDistinct(ValidacaoItemOutput.Create(ECOD_MUNICIPIO_NAO_EXISTE));
      Exit;
    end

    else if (Copy(IntToStr(municipio.Codigo), 1, 2) <> IntToStr(municipio.Estado.Codigo)) or
      (municipio.Estado.Sigla <> UF)
    then
      FValidacao.AddDistinct(ValidacaoItemOutput.Create(ECOD_MUNICIPIO_NAO_PERTENCE_UF));
  finally
    municipio.Free();
  end;
end;

procedure PreparacaoCalculoServiceInter.ValidarAliquotasNominais(const Item: ItemCalculoInput; Data: TDate);
var
  sitTrib: TributoSituacaoTributariaEtd;
  cstExigeGrupo: Boolean;
begin
  // DEC-13: o espelho só fornece alíquotas até 2026; a exigência das nominais segue o ano do Java, não o Marco Fiscal.
  if YearOf(Data) < 2027 then
  begin
    if Item.AliquotasNominais.HasAnyValue then
      raise EValidacaoRTC.Create(CODIGO_ALIQUOTAS_NOMINAIS_INDEVIDAS,
        'As alíquotas nominais não podem ser informadas para operações com fato gerador anterior a ' +
        '01/01/2027, pois a calculadora resolve as alíquotas vigentes');
    Exit;
  end;

  sitTrib := FTributoSituacaoTributariaRepo.Obter(Item.CST, tbtCBS, Data);
  try
    cstExigeGrupo := (sitTrib <> nil) and not sitTrib.SituacaoTributaria.IsNull()
      and (sitTrib.SituacaoTributaria.Codigo <> '') and sitTrib.SituacaoTributaria.InGrupoIbsCbs;
  finally
    sitTrib.Free();
  end;

  if not cstExigeGrupo then
    Exit;

  if Item.AliquotasNominais.Cbs.IsNull or Item.AliquotasNominais.IbsEstadual.IsNull
    or Item.AliquotasNominais.IbsMunicipal.IsNull then
    raise EValidacaoRTC.Create(CODIGO_ALIQUOTAS_NOMINAIS_NAO_INFORMADAS,
      'As alíquotas nominais (os três campos cbs, ibsEstadual e ibsMunicipal) devem ser informadas ' +
      'para operações com fato gerador a partir de 01/01/2027');
end;

procedure PreparacaoCalculoServiceInter.ValidarNcmNbs(const Item: ItemCalculoInput;
  const NCM, NBS: string; Data: TDate);
var
  ncmObj: NcmEtd;
  nbsObj: NbsEtd;
begin
  if (Trim(NCM) <> '') and (Trim(NBS) <> '') then
    FValidacao.AddDistinct(ValidacaoItemOutput.Create(ECOD_NCM_E_NBS_SIMULTANEOS));

  if (Trim(NCM) <> '') then
  begin
    ncmObj := FNcmRepo.ObterNcm(NCM, Data);
    try
    if (ncmObj = nil) or (ncmObj.Codigo = '') then
      FValidacao.AddDistinct(ValidacaoItemOutput.CreateFmt(
        ECOD_NCM_NAO_ENCONTRADO, 'Item %d NCM %s - Data %s', [Item.Numero, NCM, FormatDateTime('dd/MM/yyyy', Data)]
      ));
    finally
      ncmObj.Free();
    end;
  end;

  if (Trim(NBS) <> '') then
  begin
    nbsObj := FNbsRepo.ObterNbs(NBS, Data);
    try
      if (nbsObj = nil) or (nbsObj.Codigo = '') then
        FValidacao.AddDistinct(ValidacaoItemOutput.CreateFmt(
          ECOD_NBS_NAO_ENCONTRADO, 'NBS %s - Data %s', [NBS, FormatDateTime('dd/MM/yyyy', Data)]
        ));
    finally
      nbsObj.Free();
    end;
  end;
end;

procedure PreparacaoCalculoServiceInter.ValidarQuantidadeEUnidade(const Item: ItemCalculoInput;
  Aliquota: AliquotaImpostoSeletivoModel);
begin
  // C08-03: validacao global de quantidade positiva do item (antes restrita ao bloco ad rem).
  // No RTC a quantidade ausente assume 1 antes desta validacao (ProcessamentoItemService:96).
  if not Item.Quantidade.IsNull and (Item.Quantidade.Value <= 0) then
    FValidacao.Add(
      ValidacaoItemOutput.Create( ECOD_VALIDACAO_GENERICA, 'A quantidade do item deve ser maior do que zero')
    );

  // C08-02: para IS com aliquota ad rem, a quantidade e a unidade validadas sao as do
  // Imposto Seletivo (espelho de ProcessamentoItemService.validarQuantidadeEUnidade).
  if not Aliquota.IsNull() and Aliquota.AliquotaAdRem.HasValue and not Item.ImpostoSeletivo.IsNull() then
  begin
    if Item.ImpostoSeletivo.Quantidade.IsNull then
      FValidacao.Add(
        ValidacaoItemOutput.Create( ECOD_VALIDACAO_GENERICA, 'A quantidade do Imposto Seletivo deve ser informada para alíquota ad rem')
      )
    else if (Item.ImpostoSeletivo.Quantidade.Value <= 0) then
      FValidacao.Add(
        ValidacaoItemOutput.Create( ECOD_VALIDACAO_GENERICA, 'A quantidade do Imposto Seletivo deve ser maior do que zero para alíquota ad rem')
      );

    if (Trim(Item.ImpostoSeletivo.Unidade) = '') then
      FValidacao.Add(
        ValidacaoItemOutput.Create( ECOD_VALIDACAO_GENERICA, 'A unidade de medida do Imposto Seletivo deve ser informada para alíquota ad rem')
      );
  end;
end;

class function PreparacaoCalculoServiceInter.DentroLimitesDigitos(
  const Valor: Double; const MaxInt, MaxFrac: Integer
): Boolean;
var
  valorStr: string;
  ponto, intDig, fracDig: Integer;
begin
  // @Digits(integer, fraction): o sinal nao conta e apenas os algarismos sao contados.
  // Valores tao grandes/pequenos que o Delphi representa em notacao cientifica excedem
  // necessariamente os limites aceitos (>= 1e15 inteiros ou < 1e-4 fracionarios).
  valorStr := Trim(FloatToStr(Abs(Valor)));

  if Pos('E', UpperCase(valorStr)) > 0 then
  begin
    Result := False;
    Exit;
  end;

  ponto := Pos(',', valorStr);
  if ponto = 0 then
  begin
    intDig := Length(valorStr);
    fracDig := 0;
  end
  else
  begin
    intDig := ponto - 1;
    fracDig := Length(valorStr) - ponto;
  end;

  Result := (intDig <= MaxInt) and (fracDig <= MaxFrac);
end;

procedure PreparacaoCalculoServiceInter.ValidarDigitos(const Item: ItemCalculoInput);
begin
  // C02-01: valores monetarios (13 inteiros / 2 fracionarios).
  if not DentroLimitesDigitos(Item.BaseCalculo.Value, 13, 2) then
    FValidacao.Add(
      ValidacaoItemOutput.Create( ECOD_VALIDACAO_DIGITOS, 'O campo baseCalculo deve ter no máximo 13 dígitos inteiros e 2 decimais')
    );

  // C02-02: quantidade (11 inteiros / 4 fracionarios).
  if not DentroLimitesDigitos(Item.Quantidade.Value, 11, 4) then
    FValidacao.Add(
      ValidacaoItemOutput.Create( ECOD_VALIDACAO_DIGITOS, 'O campo quantidade deve ter no máximo 11 dígitos inteiros e 4 decimais')
    );

  if not Item.ImpostoSeletivo.IsNull() then
  begin
    if not DentroLimitesDigitos(Item.ImpostoSeletivo.BaseCalculo.Value, 13, 2) then
      FValidacao.Add(
        ValidacaoItemOutput.Create( ECOD_VALIDACAO_DIGITOS, 'O campo baseCalculo do Imposto Seletivo deve ter no máximo 13 dígitos inteiros e 2 decimais')
      );

    if not DentroLimitesDigitos(Item.ImpostoSeletivo.Quantidade.Value, 11, 4) then
      FValidacao.Add(
        ValidacaoItemOutput.Create( ECOD_VALIDACAO_DIGITOS, 'O campo quantidade do Imposto Seletivo deve ter no máximo 11 dígitos inteiros e 4 decimais')
      );

    if not DentroLimitesDigitos(Item.ImpostoSeletivo.ImpostoInformado.Value, 13, 2) then
      FValidacao.Add(
        ValidacaoItemOutput.Create( ECOD_VALIDACAO_DIGITOS, 'O campo impostoInformado do Imposto Seletivo deve ter no máximo 13 dígitos inteiros e 2 decimais')
      );
  end;
end;

function PreparacaoCalculoServiceInter.ValidarTratamentoClassificacao(
  const TratamentoClass: TratamentoClassificacaoModel; ClassTribId: Integer; Data: TDate
): Boolean;
begin
  Result := not TratamentoClass.IsNull;
  if TratamentoClass.IsNull then
    FValidacao.Add('Tratamento tributário não encontrado para classificação tributária com id %d e data %s',
      [ClassTribId, DateToStr(Date)]
    );
end;

procedure PreparacaoCalculoServiceInter.ValidarUF(const UF: string; out CodigoUF: Integer);
const
  CODIGOS: array[0..27] of Integer = (
     12,   27,   13,   16,   29,   23,   53,   32,   52,   21,   31,   50,   51,   15,   25,   26,   22,   41,   33,   24,   11,   14,   43,   42,   28,   35,   17 ,  99 );
  SIGLAS: array[0..27] of string = (
    'AC', 'AL', 'AM', 'AP', 'BA', 'CE', 'DF', 'ES', 'GO', 'MA', 'MG', 'MS', 'MT', 'PA', 'PB', 'PE', 'PI', 'PR', 'RJ', 'RN', 'RO', 'RR', 'RS', 'SC', 'SE', 'SP', 'TO', 'EX');
var
  Indice: Integer;
begin
  Indice := IndexText(UF, SIGLAS);

  if Indice = -1 then
    FValidacao.AddDistinct(ValidacaoItemOutput.Create(ECOD_UF_INVALIDA))

  else
    CodigoUF := CODIGOS[Indice];
end;

procedure PreparacaoCalculoServiceInter.ValidarVinculoTipoDfe(
  const TipoDfe: TipoDfeEtd;
  const Classificacao: ClassificacaoTributariaModel;
  Data: TDate
);
begin
  if TipoDfe.IsNull then
    Exit;

  FTipoDfeClassificacaoService.ValidarVinculo(
    TipoDfe, Classificacao.Id, Classificacao.Codigo, 'CBS e IBS', Data);
end;

procedure PreparacaoCalculoServiceInter.ValidarNomenclaturaCbsIbs(
  const TipoDfe: TipoDfeEtd;
  const Classificacao: ClassificacaoTributariaModel;
  const Ncm, Nbs: string;
  Data: TDate
);
begin
  if TipoDfe.IsNull then
  begin
    if (Ncm = '') and (Nbs = '') then
    begin
      FNcmAplicavelService.Validar(Ncm, Classificacao.Id, Data, 'CBS e IBS');
      FNbsAplicavelService.Validar(Nbs, Classificacao.Id, Data, 'CBS e IBS');
    end;

    if Trim(Ncm) <> '' then
      FNcmAplicavelService.Validar(Ncm, Classificacao.Id, Data, 'CBS e IBS');

    if Trim(Nbs) <> '' then
      FNbsAplicavelService.Validar(Nbs, Classificacao.Id, Data, 'CBS e IBS');

    Exit;
  end;

  FValidacaoNomenclaturaService.Validar(
    TipoDfe.Sigla, Classificacao.Id, Classificacao.Codigo, Ncm, Nbs, 'CBS e IBS', Data, PERMISSIVO);
end;

function PreparacaoCalculoServiceInter.ObterTratamentoOperacao(
  const Item: ItemCalculoInput;
  Data: TDate;
  const TipoDfe: TipoDfeEtd
): TratamentoOperacaoModel;
var
  {
  classificacalCbsIbs: ClassificacaoTributariaEtd;
  classificacaoIS: ClassificacaoTributariaEtd;
  tratamentoCbsIbs: TratamentoClassificacaoEtd;
  tratamentoIS: TratamentoClassificacaoEtd;
  tratamentoDeson: TratamentoClassificacaoEtd;
  }
  classificacalCbsIbs: ClassificacaoTributariaModel;
  classificacaoRegular: ClassificacaoTributariaModel;
  classificacaoIS: ClassificacaoTributariaModel;
  tratamentoCbsIbs: TratamentoClassificacaoModel;
  tratamentoIS: TratamentoClassificacaoModel;
  tratamentoDeson: TratamentoClassificacaoModel;
  aliqImpostoSel: AliquotaImpostoSeletivoModel;
  temDeson: Boolean;
  cst, cClassTrib, ncm, nbs: string;
begin

  Result := TratamentoOperacaoModel.NullInstance();

  tratamentoDeson := TratamentoClassificacaoModel.NullInstance();
  tratamentoIS := TratamentoClassificacaoModel.NullInstance();
  classificacaoIS := ClassificacaoTributariaModel.NullInstance();

  cClassTrib := Item.cClassTrib;
  cst := Item.CST;
  ncm := item.NCM;
  nbs := item.NBS;
  temDeson := False;

  classificacalCbsIbs := FClassificacaoTributariaService.ObterClassificacaoTributariaCbsIbs(Item.cClassTrib, Data);
  if not ValidarClassificacaoTributariaCbsIbs(classificacalCbsIbs, cst, ncm, nbs, cClassTrib) then
    Exit;

  ValidarVinculoTipoDfe(TipoDfe, classificacalCbsIbs, Data);

  tratamentoCbsIbs := FTratamentoClassRepo.ObterTratamentoClassificacaomodel(classificacalCbsIbs.Id, Data);
  if not ValidarTratamentoClassificacao(tratamentoCbsIbs, classificacalCbsIbs.Id, Data) then
    Exit;

  if tratamentoCbsIbs.InExigeGrupoDesoneracao then
  begin
    if Item.TributacaoRegular.cClassTrib = '' then
      FValidacao.Add(ValidacaoItemOutput.Create(ECOD_TRIB_REGULAR_NAO_IFNFO_EM_DESON,
        Format('[Item %d]', [Item.Numero])
      ))

    else
    begin

      cClassTrib := Item.TributacaoRegular.cClassTrib;
      cst := Item.TributacaoRegular.CST;
      ncm := item.NCM;
      nbs := item.NBS;

      tratamentoDeson := tratamentoCbsIbs;

      classificacalCbsIbs := FClassificacaoTributariaService.ObterClassificacaoTributariaCbsIbs(cClassTrib, Data);
      if not ValidarClassificacaoTributariaCbsIbs(classificacalCbsIbs, cst, ncm, nbs, cClassTrib) then
        Exit;

      ValidarVinculoTipoDfe(TipoDfe, classificacalCbsIbs, Data);

      tratamentoCbsIbs := FTratamentoClassRepo.ObterTratamentoClassificacaomodel(classificacalCbsIbs.Id, Data);
      if not ValidarTratamentoClassificacao(tratamentoCbsIbs, classificacalCbsIbs.Id, Data) then
        Exit;

      if tratamentoCbsIbs.InIncompativelComSuspensao then
        FValidacao.Add(ValidacaoItemOutput.Create(ECOD_CLASSTRIB_INCOMPATIVEL_SUSPENSAO,
          Format('[Item %d]', [Item.Numero])
        ))

      else
         temDeson := True;
    end;
  enD

  else
  begin
    //if (item.getTributacaoRegular() != null)
        //throw new DesoneracaoInformadaIndevidamenteException(cClassTrib, cst);
    // O grupo regular nao participa do calculo; seu vinculo e validado quando o tpDoc e informado.
    if (Item.TributacaoRegular.cClassTrib <> '') and not TipoDfe.IsNull then
    begin
      classificacaoRegular := FClassificacaoTributariaService.ObterClassificacaoTributariaCbsIbs(
        Item.TributacaoRegular.cClassTrib, Data);
      if not classificacaoRegular.IsNull then
        ValidarVinculoTipoDfe(TipoDfe, classificacaoRegular, Data);
    end;
  end;

  ValidarNomenclaturaCbsIbs(TipoDfe, classificacalCbsIbs, ncm, nbs, Data);

  if not Item.ImpostoSeletivo.IsNull then
  begin
    ValidarCST(Item.ImpostoSeletivo.Cst, Item.Numero, tbtIS, Data);
    classificacaoIS := FClassificacaoTributariaService.ObterClassificacaoTributariaImpostoSeletivo(
      Item.ImpostoSeletivo.CClassTrib, Data);
    ValidarClassificacaoTributariaIS(classificacaoIS, Item.ImpostoSeletivo.Cst);
  end;

  aliqImpostoSel := AnalisarAliquotaImpostoSeletivo(Item, Data);
  // DEC-13: em 2027, antes do início do IS (Marco Fiscal), o IS é calculado quando enviado, mas não é exigido.
  if Item.ImpostoSeletivo.IsNull and (YearOf(Data) >= 2027) and InicioVigenciaRtc.AntesDoInicioImpostoSeletivo(Data) then
    aliqImpostoSel := AliquotaImpostoSeletivoModel.NullInstance();

  if not TipoDfe.IsNull and not TipoDfe.AceitaImpostoSeletivo
    and not aliqImpostoSel.IsNull then
    raise EValidacaoRTC.Create(CODIGO_IMPOSTO_SELETIVO_NAO_ADMITIDO_TIPO_DFE, Format(
      'O tipo de documento fiscal (tpDoc) %d não admite Imposto Seletivo, exigido para %s de código %s',
      [TipoDfe.Tipo.Value, IfThen(ncm <> '', 'NCM', 'NBS'), IfThen(ncm <> '', ncm, nbs)]
    ));

  if not aliqImpostoSel.IsNull then
  begin
    if Item.ImpostoSeletivo.IsNull then
      raise EValidacaoRTC.Create(CODIGO_IMPOSTO_SELETIVO_NAO_INFORMADO, Format(
        'Dados do Imposto Seletivo devem ser informados para %s %s e data %s',
        [IfThen(ncm <> '', 'NCM', 'NBS'), IfThen(ncm <> '', ncm, nbs), FormatDateTime('dd/MM/yyyy', Data)]
      ));

    ValidarQuantidadeEUnidade(Item, aliqImpostoSel);
    if not classificacaoIS.IsNull then
    begin
      tratamentoIS := FTratamentoClassRepo.ObterTratamentoClassificacaomodel(classificacaoIS.Id, Data);
      if not ValidarTratamentoClassificacao(tratamentoIS, classificacaoIS.Id, Data) then
        Exit;
    end;
  end
  else if (not InicioVigenciaRtc.AntesDoInicioImpostoSeletivo(Data)) and FAliquotaAnalise.ExisteIncidencia(ncm, nbs, Data) then
  begin
    if Item.ImpostoSeletivo.IsNull then
      raise EValidacaoRTC.Create(CODIGO_IMPOSTO_SELETIVO_NAO_INFORMADO, Format(
        'Dados do Imposto Seletivo devem ser informados para %s %s e data %s',
        [IfThen(ncm <> '', 'NCM', 'NBS'), IfThen(ncm <> '', ncm, nbs), FormatDateTime('dd/MM/yyyy', Data)]
      ))
    else
      raise EValidacaoRTC.Create(CODIGO_ALIQUOTA_IMPOSTO_SELETIVO_NAO_INFORMADA, Format(
        'A alíquota do Imposto Seletivo deve ser informada em aliquotasNominais.impostoSeletivo para ' +
        '%s %s e data %s, pois ainda não foi definida em lei',
        [IfThen(ncm <> '', 'NCM', 'NBS'), IfThen(ncm <> '', ncm, nbs), FormatDateTime('dd/MM/yyyy', Data)]
      ));
  end;

  Result := TratamentoOperacaoModel.Create(
    tratamentoCbsIbs,
    tratamentoIS,
    tratamentoDeson,
    aliqImpostoSel,
    temDeson
  );
end;

function PreparacaoCalculoServiceInter.Preparar(
  const Documento: CalcularTributoInput;
  const Item: ItemCalculoInput
): PreparacaoResultado;
begin
  Result := Preparar(Documento, Item, Documento.TpDoc);
end;

function PreparacaoCalculoServiceInter.Preparar(
  const Documento: CalcularTributoInput;
  const Item: ItemCalculoInput;
  const TipoDfe: TipoDfeEtd
): PreparacaoResultado;
var
  tipoDocumento: IntegerNullable;
begin
  tipoDocumento := Documento.TpDoc;
  if not TipoDfe.IsNull then
    tipoDocumento := TipoDfe.Tipo;

  Result := PrepararInterno(Documento, Item, TipoDfe, tipoDocumento);
end;

function PreparacaoCalculoServiceInter.Preparar(
  const Documento: CalcularTributoInput;
  const Item: ItemCalculoInput;
  const TipoDocumento: IntegerNullable
): PreparacaoResultado;
begin
  Result := PrepararInterno(Documento, Item, TipoDfeEtd.NullInstance(), TipoDocumento);
end;

function PreparacaoCalculoServiceInter.PrepararInterno(
  const Documento: CalcularTributoInput;
  const Item: ItemCalculoInput;
  const TipoDfe: TipoDfeEtd;
  const TipoDocumento: IntegerNullable
): PreparacaoResultado;
var
  codigoUF: Integer;
  tratamentoOp: TratamentoOperacaoModel;
  pRedutorCompraGov: Currency;
  itemAjustado: ItemCalculoInput;
begin

  codigoUF := -1;

  FValidacao := ValidacaoOutput.Create();

  ValidarDigitos( Item );

  itemAjustado := Item;
  itemAjustado.AjustarNcm(TipoDfe);

  if itemAjustado.Quantidade.IsNull then
    itemAjustado.Quantidade := CurrencyNullable.Create(1);

  if itemAjustado.HasGComponentesBC and itemAjustado.GComponentesBC.PossuiComponentes then
    itemAjustado := ValidacaoBaseCalculoComponentes.AjustarItem(
      Documento, itemAjustado, TipoDocumento, FBaseCalculoUnificadaService)
  else
    itemAjustado := ValidacaoBaseCalculoComponentes.AjustarBaseLegado(itemAjustado);

  ValidarUF( Documento.UF, codigoUF );

  ValidarMunicipio( Documento.Municipio, Documento.UF );

  ValidarNcmNbs( itemAjustado, itemAjustado.NCM, itemAjustado.NBS, Documento.GetFatoGeradorAplicavel() );

  ValidarCST( itemAjustado, tbtCBS, Documento.GetFatoGeradorAplicavel() );

  ValidarAliquotasNominais( itemAjustado, Documento.GetFatoGeradorAplicavel() );

  tratamentoOp := ObterTratamentoOperacao(itemAjustado, Documento.GetFatoGeradorAplicavel(), TipoDfe);

  // Sem compra governamental, pRedutor e ZERO e o repositorio nao e consultado
  // (espelho do guard nulo em RedutorCompraGovernamentalService.buscarValorRedutor).
  pRedutorCompraGov := 0;
  if not Documento.GCompraGov.IsNull() then
    pRedutorCompraGov := FRedutorCompraGovernamentalRepo.ObterValorRedutor(Documento.GetFatoGeradorAplicavel()).Value;

  Result := PreparacaoResultado.Create(
    OperacaoTributacaoModel.Create(
      Documento.GetFatoGeradorAplicavel(),
      Documento.Municipio,
      codigoUF,
      itemAjustado.NCM,
      itemAjustado.NBS,
      itemAjustado,
      tratamentoOp,
      Documento.GetTpEnteGov(),
      pRedutorCompraGov
    ),
    FValidacao
  );

end;

end.
