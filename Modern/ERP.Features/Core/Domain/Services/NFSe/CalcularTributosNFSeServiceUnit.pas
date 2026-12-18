unit CalcularTributosNFSeServiceUnit;

interface

uses
  SysUtils, Classes, BaseUseCaseUnit,
  ICalcularTributosNFSeServiceUnit,
	ITiposServicosRepositoryUnit,
  IClientesRepositoryUnit,
  IConfiguracoesRepositoryUnit,
  IRegrasFiscaisIbsCbsRepositoryUnit,
  ICalcularISSQNServiceUnit,
  ICalcularPisCofinsServiceUnit,
  ICalcularRetenFederalServiceUnit,
  IResolverRegraFiscalIbsCbsServiceUnit,
  TributoNFSePisCofinsOutputUnit,
  CalculoPisCofinsResultUnit,
  CalculoTributosNFSeInputUnit,
  CalculoTributosNFSeOutputUnit,
  ICalculoTotaisNFSeServiceUnit,
  ICalculadorROCServiceUnit,
  ICalcularTributosAproximadosServiceUnit,
  NFSeTypesUnit,
  NFSeModelUnit,
  NFSeEtdUnit,
  TributoDFeContextEtdUnit,
  ICalculadorBaseCalculoServiceUnit,
  IParametrosFiscaisNFSeServiceUnit,
  ValidacaoOutputUnit,
  ParametrosFiscaisNFSeCommandUnit,
  IAplicarRegrasTributosNFSeServiceUnit,
  DecisaoCortePisCofinsTypesUnit,
  IDecisaoCortePisCofinsServiceUnit,
  AliquotasNominaisServiceUnit,
  INFSeRepositoryUnit;

type
  TratamentoCortePisCofins = record
    Decisao: DecisaoCortePisCofins;
    Estado: TSituacaoConferenciaCorte;
    ZerarPisCofinsProprio: Boolean;
    ZerarPisCofinsRetido: Boolean;
    AnoFatoGerador: SmallInt;
    Bloqueado: Boolean;
  end;

  CalcularTributosNFSeService = class(TInterfacedBaseUseCase, ICalcularTributosNFSeService)
  private
		FTiposServicosRepo: ITiposServicosRepository;
		FClientesRepo: IClientesRepository;
		FConfigsRepo: IConfiguracoesRepository;
    FRegrasFiscaisIbsCbsRepo: IRegrasFiscaisIbsCbsRepository;
    FCalculoTotais: ICalculoTotaisNFSeService;
		FCalcularISSQN: ICalcularISSQNService;
		FCalcularPisCofins: ICalcularPisCofinsService;
		FCalcularRetebFed: ICalcularRetenFederalService;
    FCalculadorROCService: ICalculadorROCService;
    FCalculadorBC: ICalculadorBaseCalculoService;
    FCalcularTribAprox: ICalcularTributosAproximadosService;
    FResolvedorRegras: IResolverRegraFiscalIbsCbsService;
    FParametrosFiscaisNFSe: IParametrosFiscaisNFSeService;
    FAplicarRegrasTributos: IAplicarRegrasTributosNFSeService;
    FDecisaoCorte: IDecisaoCortePisCofinsService;
    FNFSeRepo: INFSeRepository;

    FValidacoes: ValidacaoOutput;
	private
		function GetTributoPisCofins(const Tributo: CalculoPisCofinsResult;
			ATipoRetencao: TipoRetencaoPisCofinsEnum
		): TributoNFSePisCofinsOutput;
    function ObterDataIndicio(ANFSe: NFSeEtd): TDateTime;
    function ResolverTratamento(ANFSe: NFSeEtd): TratamentoCortePisCofins;
    function CriarSaidaBloqueada(const ATratamento: TratamentoCortePisCofins): CalculoTributosNFSeOutput;
    function ValidarPisCofinsParaCalculadora(AValorPis, AValorCofins: Currency; AAnoFatoGerador: SmallInt): Boolean;
    function CalcularIbsCbsIS(
      Input: NFSeModel; ValorLiquido, ValorIss, ValorPis, ValorCofins: Currency; AAnoFatoGerador: SmallInt
    ): TributoDFeContextEtd;
		function CalcularTodos(const Input: NFSeModel; const ATratamento: TratamentoCortePisCofins): CalculoTributosNFSeOutput;
		function CalcularSomenteIbsCbs(
      const Input: NFSeModel; const ATratamento: TratamentoCortePisCofins
    ): CalculoTributosNFSeOutput;
	public
		constructor Create(
			TiposServicosRepo: ITiposServicosRepository;
			ClientesRepo: IClientesRepository;
			ConfigsRepo: IConfiguracoesRepository;
      RegrasFiscaisIbsCbsRepo: IRegrasFiscaisIbsCbsRepository;
      ParametrosFiscaisNFSe: IParametrosFiscaisNFSeService;
      AplicarRegrasTributos: IAplicarRegrasTributosNFSeService;
      CalculoTotais: ICalculoTotaisNFSeService;
			CalcularISSQN: ICalcularISSQNService;
      CalcularPisCofins: ICalcularPisCofinsService;
      CalcularRetebFed: ICalcularRetenFederalService;
      CalculadorROCService: ICalculadorROCService;
      CalculadorBC: ICalculadorBaseCalculoService;
      CalcularTribAprox: ICalcularTributosAproximadosService;
      ResolvedorRegras: IResolverRegraFiscalIbsCbsService;
      DecisaoCorte: IDecisaoCortePisCofinsService;
      NFSeRepo: INFSeRepository
    );
		function Executar(const Input: CalculoTributosNFSeInput): CalculoTributosNFSeOutput;
	end;

implementation

uses
	StrUtils, DateUtils, Math,
	NumberServiceUnit,
	CalculoISSQNResultUnit, CalculoPisCofinsInputUnit,
  TributoNFSeIssQnOutputUnit,
  CurrencyNullableUnit, CalculoRetenFederalInputUnit,
	TipoServicoEtdUnit, EValidacaoNegocioUnit, ClienteEtdUnit, ConfigLegacyTypes,
	CalculoRetenFederalResultUnit, TributoNFSeRetenFederalOutputUnit,
	ConfiguracaoEtdUnit, StringNullableUnit, CalculoTotaisNFSeTypes, EstadosServiceUnit, CalcularTributoInputUnit,
  ICalculoBaseCalculoServiceUnit, CalcularBaseCalculoModelUnit, ImpostoSeletivoInputUnit, ROCDomainUnit,
  TributosDFeSerivceUnit, TributosDFeServiceTypes, TributoDFeOrigemEnumUnit, ItemCalculoInputUnit,
  TributoDFeImpostoSeletivoEtdUnit, DoubleNullableUnit, TributoDFeIbsCbsEtdUnit, OperacaoFiscalCondicaoEtdUnit,
  TributoDFeGrupoIbsCbsEtdUnit,
  TributoDFeMonofasiaIbsCbsEtdUnit, TipoRegraTributoDFeEnumUnit, ResolverRegraFiscalIbsCbsTypesUnit,
  RegraFiscalIbsCbsEtdUnit, TributacaoRegularInputUnit, CalcularTributosAproximadosTypesUnit,
  TributoNFSeAproximadosOutputUnit, StringServiceUnit, TipoRetencaoFederalPJEnumUnit, CompraGovernamentalInputUnit,
  TipoEnteGovernamentalEnumUnit, TipoOperacaoGovernamentalEnumUnit, DFeTypesUnit, CalculadoraFiscalLimitesUnit;

const
  ANO_NFSE_SUBSTITUIDA_INDICIO_CORTE = 2026;

{ CalcularTributosNFSeService }

constructor CalcularTributosNFSeService.Create(
	TiposServicosRepo: ITiposServicosRepository;
	ClientesRepo: IClientesRepository;
	ConfigsRepo: IConfiguracoesRepository;
  RegrasFiscaisIbsCbsRepo: IRegrasFiscaisIbsCbsRepository;
  ParametrosFiscaisNFSe: IParametrosFiscaisNFSeService;
  AplicarRegrasTributos: IAplicarRegrasTributosNFSeService;
  CalculoTotais: ICalculoTotaisNFSeService;
	CalcularISSQN: ICalcularISSQNService;
	CalcularPisCofins: ICalcularPisCofinsService;
	CalcularRetebFed: ICalcularRetenFederalService;
  CalculadorROCService: ICalculadorROCService;
  CalculadorBC: ICalculadorBaseCalculoService;
  CalcularTribAprox: ICalcularTributosAproximadosService;
  ResolvedorRegras: IResolverRegraFiscalIbsCbsService;
  DecisaoCorte: IDecisaoCortePisCofinsService;
  NFSeRepo: INFSeRepository
);
begin
	FTiposServicosRepo := TiposServicosRepo;
	FClientesRepo := ClientesRepo;
	FConfigsRepo := ConfigsRepo;
  FRegrasFiscaisIbsCbsRepo := RegrasFiscaisIbsCbsRepo;
  FParametrosFiscaisNFSe := ParametrosFiscaisNFSe;
  FAplicarRegrasTributos := AplicarRegrasTributos;
  FCalculoTotais := CalculoTotais;
	FCalcularISSQN := CalcularISSQN;
  FCalcularPisCofins := CalcularPisCofins;
  FCalcularRetebFed := CalcularRetebFed;
  FCalculadorROCService := CalculadorROCService;
  FCalculadorBC := CalculadorBC;
  FCalcularTribAprox := CalcularTribAprox;
  FResolvedorRegras := ResolvedorRegras;
  FDecisaoCorte := DecisaoCorte;
  FNFSeRepo := NFSeRepo;

  FValidacoes := ValidacaoOutput.Create();
end;

function CalcularTributosNFSeService.Executar(const Input: CalculoTributosNFSeInput): CalculoTributosNFSeOutput;
var
  tratamento: TratamentoCortePisCofins;
begin
  if not Input.CalcularRTC then
    raise Exception.Create('Erro de implementação CalcularTributosNFSeService.Executar Input inválido');

  FValidacoes := ValidacaoOutput.Create();

  tratamento := ResolverTratamento( Input.Nota.NFSe );

  if tratamento.Bloqueado then
  begin
    if tratamento.Decisao.Situacao = scpDataAusente then
      FValidacoes.Add('Informe a competência da NFS-e para calcular os tributos.')
    else
      FValidacoes.Add(
        'O marco fiscal da extinção do PIS/Cofins não está disponível. ' +
        'Sincronize os marcos fiscais e calcule novamente.'
      );

    Result := CriarSaidaBloqueada( tratamento );
  end

  else if Input.CalcularLegado then
    Result := Self.CalcularTodos( Input.Nota, tratamento )

  else
    Result := Self.CalcularSomenteIbsCbs( Input.Nota, tratamento );
end;

function CalcularTributosNFSeService.ObterDataIndicio(ANFSe: NFSeEtd): TDateTime;
var
  substituida: NFSeEtd;
begin
  Result := 0;

  if (ANFSe.Substituida = nil) or ANFSe.Substituida.SubstituidaId.IsNull then
    Exit;

  substituida := FNFSeRepo.GetNFSe( ANFSe.Substituida.SubstituidaId.Value, ANFSe.CodEmpresa );
  try
    if (substituida <> nil) and substituida.DCompet.HasValue
      and (YearOf(substituida.DCompet.Value) = ANO_NFSE_SUBSTITUIDA_INDICIO_CORTE) then
      Result := DateOf( substituida.DCompet.Value );
  finally
    substituida.Free();
  end;
end;

function CalcularTributosNFSeService.ResolverTratamento(ANFSe: NFSeEtd): TratamentoCortePisCofins;
var
  dataCompet, dataIndicio: TDateTime;
  DecisaoRetencao: DecisaoCortePisCofins;
begin
  if ANFSe.DCompet.HasValue then
    dataCompet := ANFSe.DCompet.Value
  else
    dataCompet := 0;

  if dataCompet > 0 then
    dataIndicio := ObterDataIndicio( ANFSe )
  else
    dataIndicio := 0;

  DecisaoRetencao := FDecisaoCorte.Decidir(Date, 'Data atual (retenção de PIS/Cofins)', 0);
  Result.ZerarPisCofinsRetido := DecisaoRetencao.Situacao = scpExtinto;

  Result.Decisao := FDecisaoCorte.Decidir( dataCompet, 'Competência da NFS-e (dCompet)', dataIndicio );
  Result.Estado := ANFSe.PCCorteSit;
  Result.ZerarPisCofinsProprio := False;
  Result.AnoFatoGerador := 0;
  Result.Bloqueado := Result.Decisao.Situacao in [scpDataAusente, scpMarcoIndisponivel];

  if Result.Bloqueado then
    Exit;

  Result.AnoFatoGerador := ANFSe.GetAnoFatoGerador();

  case Result.Decisao.Situacao of
    scpAplica, scpExtinto:
      begin
        Result.ZerarPisCofinsProprio := Result.Decisao.Situacao = scpExtinto;

        if Result.Estado = sccPendente then
          Result.Estado := sccNenhuma;
      end;

    scpIndicioArt408:
      if Result.Estado = sccNormal2027 then
        Result.ZerarPisCofinsProprio := True
      else
      begin
        Result.AnoFatoGerador := YearOf( dataIndicio );

        if Result.Estado = sccNenhuma then
          Result.Estado := sccPendente;
      end;
  end;
end;

function CalcularTributosNFSeService.CriarSaidaBloqueada(
  const ATratamento: TratamentoCortePisCofins
): CalculoTributosNFSeOutput;
begin
  Result := CalculoTributosNFSeOutput.Create(
    CalculoTotaisNFSeResult.Create(0, 0, 0),
    nil, nil, nil, nil, nil,
    FValidacoes,
    ATratamento.Decisao,
    ATratamento.Estado,
    False,
    False,
    True
  );
end;

function CalcularTributosNFSeService.ValidarPisCofinsParaCalculadora(
  AValorPis, AValorCofins: Currency; AAnoFatoGerador: SmallInt
): Boolean;
begin
  Result := ((AValorPis = 0) and (AValorCofins = 0)) or (AAnoFatoGerador < ANO_LIMITE_PIS_COFINS_CALCULADORA);

  if not Result then
    FValidacoes.Add(
      'PIS/Cofins próprios não são aceitos pela calculadora fiscal para fato gerador a partir de %d ' +
      '(ano usado: %d). Atualize a calculadora fiscal.',
      [ANO_LIMITE_PIS_COFINS_CALCULADORA, AAnoFatoGerador]
    );
end;

function CreateCompraGovernamentalInput(
  ATpEnteGov: TipoEnteGovEnum;
  ATpOperGov: TipoOperEnteGovEnum
): CompraGovernamentalInput;
var
  TpEnteGov: TipoEnteGovernamental;
  TpOperGov: TipoOperacaoGovernamental;
begin
  // TipoEnteGovEnum e TipoEnteGovernamental tem os mesmos valores
  case ATpEnteGov of
    tgvNenhum          : TpEnteGov := tegUnassigned;
    tgvUniao           : TpEnteGov := tegUniao;
    tgvEstados         : TpEnteGov := tegEstado;
    tgvDistritoFederal : TpEnteGov := tegDistritoFederal;
    tgvMunicipios      : TpEnteGov := tegMunicipio;
    tgvConsorcioPublico: TpEnteGov := tegConsorcioPublico;
    tgvComiteGestorIbs : TpEnteGov := tegComiteGestorIbs;
    else
      raise Exception.Create('TipoEnteGovernamental do sistema incompativel com TipoEnteGovernamental do SERPRO');
  end;

  case ATpOperGov of
    NFSeTypesUnit.togNaoDefinido:
      TpOperGov := togUnassigned;

    NFSeTypesUnit.togFornecimento, NFSeTypesUnit.togFornecimentoRealizado, NFSeTypesUnit.togFornecimentoRecebimento:
      TpOperGov := togFornecimento;

    NFSeTypesUnit.togRecebimentoPag, NFSeTypesUnit.togRecebimentoPagPosterior:
      TpOperGov := togRecebimentoPagamento;
    else
      raise Exception.Create('TipoOperacaoGovernamental do sistema não mapeada com TipoOperacaoGovernamental do SERPRO');
  end;

  Result := CompraGovernamentalInput.Create(TpEnteGov, TpOperGov);
end;

function CalcularTributosNFSeService.CalcularIbsCbsIS(
  Input: NFSeModel; ValorLiquido, ValorIss, ValorPis, ValorCofins: Currency; AAnoFatoGerador: SmallInt
): TributoDFeContextEtd;
var
  I: Integer;
  grupoFiscalId: string;
  regraFiscalId: string;
  regraFiscal  : RegraFiscalIbsCbsEtd;
  regraManual  : RegraFiscalIbsCbsEtd;
  Resultado    : ResolverRegraFiscalIbsCbsResult;
  rfTribRegular: RegraFiscalIbsCbsEtd;
  itensInput   : ItensCalculoInput;
  calcInput    : ItemCalculoInput;
  impSelInput  : ImpostoSeletivoInput;
  tribRegInput : TributacaoRegularInput;
  rocResult    : ROCDomain;
  indDoacao    : Boolean;
  tipoRegra    : TipoRegraTributoDFeEnum;
  dataCalcRtc  : TDateTime;

  BaseCalcIS, BaseCalcIbsCbs: Currency;
begin
  if not Input.NFSe.LayoutNFSeComIbsCbs() then
  begin
    Result := nil;
    Exit;
  end
  else if (Input.Tributo <> nil) and (Input.Tributo.IbsCbs <> nil) then
  begin
    tipoRegra := Input.Tributo.IbsCbs.TipoRegra;
    regraFiscalId := Input.Tributo.IbsCbs.RegraFiscalId.Value;
  end
  else
  begin
    tipoRegra := tctAutomatica;
    regraFiscalId := '';
  end;

  if Input.NFSe.Servico = nil then
    grupoFiscalId := ''
  else
    grupoFiscalId := Input.NFSe.Servico.GrupoFiscalIbsCbsId.Value;

  if Input.NFSe.DhEmi.HasValue  then
    dataCalcRtc := DateOf(Input.NFSe.DhEmi.Value)
  else
    dataCalcRtc := DateOf(Input.NFSe.DCompet.Value);

  regraManual := nil;
  Resultado := nil;
  rocResult := nil;
  indDoacao := False;
  try
    if tipoRegra = tctManual then
    begin
      regraManual := FRegrasFiscaisIbsCbsRepo.GetById( regraFiscalId );
      if regraManual = nil then
        raise EValidacaoNegocio.Create('Regra fiscal do IBS e CBS selecionada manualmente não encontrada.');

      regraFiscal := regraManual;
    end
    else
    begin
      Resultado := FResolvedorRegras.Executar( ResolverRegraFiscalIbsCbsInput.Create(
        Input.NFSe.OpInternaId.Value,
        grupoFiscalId,
        Input.NFSe.CodEmpresa,
        dataCalcRtc,
        OperacaoFiscalCondicoes.TipoEmissaoDePropria(Input.NFSe.IsEmissaoPropria),
        OperacaoFiscalCondicoes.NaturezaDeSaida(Input.NFSe.IsEmissaoPropria),
        Input.NFSe.TpEnteGov
      ));

      if Resultado.Status <> rrDeterminado then
        raise EValidacaoNegocio.Create(Resultado.Mensagem);

      regraFiscal := Resultado.RegraFiscal;
    end;

  if AAnoFatoGerador < 2027 then
    BaseCalcIS := 0.0
  else
  BaseCalcIS := FCalculadorBC.CalculaIS( BaseCalculoISMercadoriasModel.Create(
    AAnoFatoGerador,
    ValorLiquido,
    0, 0, 0, 0, 0, 0, 0, 0,
    ValorIss,
    0, 0, 0, 0
  ));
  BaseCalcIbsCbs := FCalculadorBC.CalculaIbsCbs( BaseCalculoIbsCbsModel.Create(
    AAnoFatoGerador,
    ValorLiquido,
    0, 0, 0, 0, 0, 0, 0, 0, 0,
    ValorIss,
    ValorPis,
    ValorCofins,
    0, 0
  ));

  // 2: Criando inputs e Calculando Base de calculo ImpostoSeletivo, CBS e IBS
    // A NFS-e nao possui grupo de Imposto Seletivo previamente informado.
    impSelInput := ImpostoSeletivoInput.NullInstance();

    rfTribRegular := nil;
    try
      if not regraFiscal.RegraFiscalTribRegularId.IsNull then
        rfTribRegular := FRegrasFiscaisIbsCbsRepo.GetById( regraFiscal.RegraFiscalTribRegularId.Value );

      if rfTribRegular = nil then
        tribRegInput := TributacaoRegularInput.NullInstance()
      else
        tribRegInput := TributacaoRegularInput.Create( Copy(rfTribRegular.CClassTrib, 1, 3), rfTribRegular.CClassTrib );
    finally
      rfTribRegular.Free();
    end;

    calcInput := ItemCalculoInput.Create(
      1,
      Input.NFSe.CNBS.Value,
      regraFiscal.CClassTrib,
      Copy(regraFiscal.CClassTrib, 1, 3),
      impSelInput,
      tribRegInput,
      CurrencyNullable.Create(BaseCalcIbsCbs),
      CurrencyNullable.Create(1),
      ''
    );
    calcInput.AliquotasNominais := AliquotasNominaisService.Obter(dataCalcRtc);
    SetLength(itensInput, 1);
    itensInput[0] := calcInput;

    // 3: Chamada do calculo dos tributos
    rocResult := FCalculadorROCService.Executar(
      CalcularTributoInput.Create(
        dataCalcRtc,
        Input.NFSe.CLocPrestacao.Value,
        EstadosService.MunicipioIbgeToUF(Input.NFSe.CLocPrestacao.Value),
        itensInput,
        CreateCompraGovernamentalInput(Input.NFSe.TpEnteGov, Input.NFSe.TpOper)
      )
    );

    if not rocResult.Validacoes.IsValid() then
    begin
      for I := 0 to High(rocResult.Validacoes.Validacoes) do
        FValidacoes.AddDistinct( rocResult.Validacoes.Validacoes[I] );

      Result := TributosDFeSerivce.Create( TributoDFeContextInput.Create(
        Input.NFSe.Id, StringNullable.Create(regraFiscal.Id), tipoRegra, indDoacao, tdfoNFSe), nil
      );
    end
    else
    begin
      indDoacao := (Input.Tributo <> nil) and (Input.Tributo.IbsCbs <> nil) and Input.Tributo.IbsCbs.Inddoacao;

      Result := TributosDFeSerivce.Create( TributoDFeContextInput.Create(
        Input.NFSe.Id, StringNullable.Create(regraFiscal.Id), tipoRegra, indDoacao, tdfoNFSe), rocResult.Objetos[0]
      );
    end;

  finally
    Resultado.Free();
    regraManual.Free();
    rocResult.Free();
  end;
end;

function CalcularTributosNFSeService.CalcularSomenteIbsCbs(
  const Input: NFSeModel; const ATratamento: TratamentoCortePisCofins
): CalculoTributosNFSeOutput;
var
  nfse: NFSeEtd;
  tribDFeResult: TributoDFeContextEtd;
  valorLiq, valorPis, valorCofins: Currency;
  pisCofinsOutput: TributoNFSePisCofinsOutput;
  vIBS, vCbs, vIbsMono, vCbsmono, vImpSeletivo: Currency;
  TotaisNFSe: CalculoTotaisNFSeResult;
  CNull, vRetPis, vRetCofins, vRetCsll: CurrencyNullable;
  retenResult: CalculoRetenFederalResult;
  tipoRetPC: TipoRetencaoPisCofinsEnum;
begin
  nfse := Input.NFSe;
  valorLiq := nfse.VServ.Value - nfse.VDescIncond.Value;
  vRetPis := NFSE.VRetPis;
  vRetCofins := NFSE.VRetCofins;
  vRetCsll := NFSE.VRetCsll;
  CNull := CurrencyNullable.NullInstance();
  vImpSeletivo := 0;
  vIBS := 0;
  vCbs := 0;
  vIbsMono := 0;
  vCbsmono := 0;

  if ATratamento.ZerarPisCofinsProprio then
  begin
    valorPis := 0;
    valorCofins := 0;
  end
  else
  begin
    valorPis := nfse.PCVPis.Value;
    valorCofins := nfse.PCVCofins.Value;
  end;

  // Certifica decisao de extincao da retencao do PIS
  if ATratamento.ZerarPisCofinsRetido then
  begin
    vRetPis := CNull;
    vRetCofins := CNull;
  end;
  // Recria o resultado igual ou zerando PIS COFINS pela decisao da extincao
  retenResult := CalculoRetenFederalResult.Create(
    vRetPis.Value, vRetCofins.Value, NFSE.VRetIrrf.Value, NFSE.VRetCsll.Value, NFSE.VRetCP.Value
  );
  if ATratamento.ZerarPisCofinsRetido then
  begin
    retenResult := FAplicarRegrasTributos.AplicarRetencoesFederais(
      retenResult, False, [trfCSLL]
    );
    vRetCsll := CurrencyNullable.Create(retenResult.VRetCSLL, retenResult.VRetCSLL <= 0);
  end;
  // Recalcula Tipo de retencao para refletir o preenchimento dos campos
  TipoRetPC := FAplicarRegrasTributos.ObterTipoRetencaoPC( retenResult );

  if nfse.LayoutNFSeComIbsCbs() then
  begin
    if not ValidarPisCofinsParaCalculadora( valorPis, valorCofins, ATratamento.AnoFatoGerador ) then
    begin
      Result := CriarSaidaBloqueada( ATratamento );
      Exit;
    end;

    tribDFeResult := CalcularIbsCbsIS(
      Input,
      valorLiq,
      nfse.VIss.Value,
      valorPis,
      valorCofins,
      ATratamento.AnoFatoGerador
    );
    if tribDFeResult.ImpostoSeletivo <> nil then
      vImpSeletivo := tribDFeResult.ImpostoSeletivo.Vis.Value;

    if (tribDFeResult.IbsCbs <> nil) and (tribDFeResult.IbsCbs.GIbsCbs <> nil) then
    begin
      vIBS := tribDFeResult.IbsCbs.GIbsCbs.VIbs;
      vCbs := tribDFeResult.IbsCbs.GIbsCbs.VCbs;
    end;

    if (tribDFeResult.IbsCbs <> nil) and (tribDFeResult.IbsCbs.Monofasia <> nil) then
    begin
      vIbsMono := tribDFeResult.IbsCbs.Monofasia.Vtotibsmonoitem;
      vCbsmono := tribDFeResult.IbsCbs.Monofasia.Vtotcbsmonoitem;
    end;
  end
  else
    tribDFeResult := nil;

  //Totais
  TotaisNFSe := FCalculoTotais.Executar( CalculoTotaisNFSeInput.Create(
    nfse.VServ.Value,
    nfse.VDescIncond.Value,
    nfse.VRetIrrf.Value,
    vRetCsll.Value,
    nfse.VRetCP.Value,
    vRetPis.Value,
    vRetCofins.Value,
    NumberService.IfThenCurr(
      nfse.TpRetIssQn in [trRetidoPeloTomador, trRetidoPeloIntermediario],
      nfse.VIss.Value
    ),
    {IBS} vIBS,
    {Cbs} vCbs,
    {IbsMono} vIbsMono,
    {Cbsmono} vCbsmono,
    {ImpSeletivo} vImpSeletivo
  ));

  if ATratamento.ZerarPisCofinsProprio then
    pisCofinsOutput := GetTributoPisCofins( CalculoPisCofinsResult.Create('', 0, 0, 0, 0, 0), TipoRetPC )
  else
    pisCofinsOutput := TributoNFSePisCofinsOutput.Create(
      nfse.PCCst, nfse.PCVBcPisCofins, nfse.PCPAliqPis, nfse.PCPAliqCofins, nfse.PCVPis, nfse.PCVCofins, TipoRetPC
    );

  Result := CalculoTributosNFSeOutput.Create(
    TotaisNFSe,
    TributoNFSeIssQnOutput.Create(
      nfse.TribIssQn, nfse.TpRetIssQn, nfse.IssPAliq, nfse.IssVBC, nfse.IssVBC
    ),
    pisCofinsOutput,
    TributoNFSeRetenFederalOutput.Create(
      CNull, vRetPis, CNull, vRetCofins, CNull, NFSE.VRetIrrf, CNull, vRetCsll, CNull, NFSE.VRetCP
    ),
    TributoNFSeAproximadosOutput.Create(
      nfse.PTotTribFed.Value, nfse.PTotTribEst.Value, nfse.PTotTribMun.Value, nfse.PTotTribSN.Value
    ),
    tribDFeResult,
    FValidacoes,
    ATratamento.Decisao,
    ATratamento.Estado,
    ATratamento.ZerarPisCofinsProprio,
    ATratamento.ZerarPisCofinsRetido,
    False
  );
end;

function CalcularTributosNFSeService.CalcularTodos(
  const Input: NFSeModel; const ATratamento: TratamentoCortePisCofins
): CalculoTributosNFSeOutput;
var
  paramsFiscais: ParametrosFiscaisNFSeResult;
	valorLiq: Currency;
  aliqRetPis, aliqRetCofins: Currency;
  nfse: NFSeEtd;
  // totais
  TotaisNFSe: CalculoTotaisNFSeResult;
	// iss
	issqnResult: CalculoISSQNResult;
	issqnOutput: TributoNFSeIssQnOutput;
	// piscofins
	//iCstPC: Integer;
	pcResult: CalculoPisCofinsResult;
	tipoRetPC: TipoRetencaoPisCofinsEnum;
	// retencoes
	retenResult: CalculoRetenFederalResult;
  // val aprox tributos
  tribAproxResult: CalcularTributosAproximadosResult;
  // Ibs Cbs e ImpSel
  tribDFeResult: TributoDFeContextEtd;
  vIBS, vCbs, vIbsMono, vCbsmono, vImpSeletivo: Currency;
begin
  vIBS := 0;
  vCbs := 0;
  vIbsMono := 0;
  vCbsmono := 0;
  vImpSeletivo := 0;

  nfse := Input.NFSe;

	valorLiq := nfse.VServ.Value - nfse.VDescIncond.Value;

  paramsFiscais := FParametrosFiscaisNFSe.Executar( ParametrosFiscaisNFSeCommand.Create(
    nfse.CodEmpresa,
    nfse.CodServico.Value,
    nfse.CodCliente.Value,
    nfse.IntermediarioId.Value,
    nfse.IsEmissaoPropria
  ));

	// Chamada do calculo do ISSQN
	case paramsFiscais.TipoTribIss of
		tiOperacaoTributavel,
		tiExportacao:
			begin
				issqnResult := FCalcularISSQN.Executar( paramsFiscais.AliqIssTratada, (valorLiq) );
				ISSQNOutput := TributoNFSeIssQnOutput.Create(
          paramsFiscais.TipoTribIss,
          paramsFiscais.TipoRetIss,
					CurrencyNullable.Create( issqnResult.Aliquota ),
					CurrencyNullable.Create( issqnResult.BaseCalculo ),
					CurrencyNullable.Create( issqnResult.ValorISSQN )
				);
			end;

		else
			issqnOutput := TributoNFSeIssQnOutput.Create( paramsFiscais.TipoTribIss, trNaoRetido,
				CurrencyNullable.NullInstance(), CurrencyNullable.NullInstance(), CurrencyNullable.NullInstance()
			);
	end;

	try
		// Chamada do calculo do PISCOFINS
    if ATratamento.ZerarPisCofinsProprio then
      pcResult := CalculoPisCofinsResult.Create('', 0, 0, 0, 0, 0)
    else
    begin
      pcResult := FCalcularPisCofins.Executar( CalculoPisCofinsInput.Create(
        paramsFiscais.CSTPC,
        {ValorLiquidoCobrado} (valorLiq),
        {QtdeItem} 1,
        {ValorIpi} 0,
        {ValorIcms} 0,
        paramsFiscais.AliqPis,
        paramsFiscais.AliqCofins
      ));

      // Aplicando regras
      pcResult := FAplicarRegrasTributos.AplicarPisCofins( pcResult, paramsFiscais.IsSimplesNacional );
    end;

    aliqRetPis := paramsFiscais.AliqRetPis;
    aliqRetCofins := paramsFiscais.AliqRetCofins;
    if ATratamento.ZerarPisCofinsRetido then
    begin
      aliqRetPis := 0;
      aliqRetCofins := 0;
    end;

		// Chamada do calculos das RETENCOES
		retenResult := FCalcularRetebFed.Executar( CalculoRetenFederalInput.Create(
			{ValorLiquidoCobrado} (valorLiq),
			aliqRetPis,
      aliqRetCofins,
      paramsFiscais.AliqRetIrrf,
      paramsFiscais.AliqRetCsll,
      paramsFiscais.AliqRetCP
		));

    // Aplicando valores de retencoes somente se necessário, testes de SN e Valor minimo 10.00
    retenResult := FAplicarRegrasTributos.AplicarRetencoesFederais(
      retenResult, paramsFiscais.IsSimplesNacional, paramsFiscais.RetsFedCliente
    );

    TipoRetPC := FAplicarRegrasTributos.ObterTipoRetencaoPC( retenResult );

    // Chamada Valor Aproximado dos Tributos
    tribAproxResult := FCalcularTribAprox.Executar( CalcularTributosAproximadosInput.Create(
      StringService.Split([','], Format('%s,%s,%s', [
        paramsFiscais.NBS, StringService.OnlyNumber(paramsFiscais.LC116), Copy(nfse.CTribNac.Value, 1, 4)
      ])),
      EstadosService.MunicipioIbgeToUF(nfse.CLocPrestacao.Value), valorLiq
    ));

    // IBS CBS IS, Ajustando a base de calculo
    if nfse.LayoutNFSeComIbsCbs() then
    begin
      if not ValidarPisCofinsParaCalculadora( pcResult.ValorPis, pcResult.ValorCofins, ATratamento.AnoFatoGerador ) then
      begin
        FreeAndNil(issqnOutput);
        Result := CriarSaidaBloqueada( ATratamento );
        Exit;
      end;

      tribDFeResult := CalcularIbsCbsIS(
        Input,
        valorLiq,
        issqnOutput.ValorISSQN.Value,
        pcResult.ValorPis,
        pcResult.ValorCofins,
        ATratamento.AnoFatoGerador
      );
      if tribDFeResult <> nil then
      begin
        if tribDFeResult.ImpostoSeletivo <> nil then
          vImpSeletivo := tribDFeResult.ImpostoSeletivo.Vis.Value;

        if (tribDFeResult.IbsCbs <> nil) and (tribDFeResult.IbsCbs.GIbsCbs <> nil) then
        begin
          vIBS := tribDFeResult.IbsCbs.GIbsCbs.VIbs;
          vCbs := tribDFeResult.IbsCbs.GIbsCbs.VCbs;
        end;

        if (tribDFeResult.IbsCbs <> nil) and (tribDFeResult.IbsCbs.Monofasia <> nil) then
        begin
          vIbsMono := tribDFeResult.IbsCbs.Monofasia.Vtotibsmonoitem;
          vCbsmono := tribDFeResult.IbsCbs.Monofasia.Vtotcbsmonoitem;
        end;
      end;
    end
    else
      tribDFeResult := nil;

    //Totais
    TotaisNFSe := FCalculoTotais.Executar( CalculoTotaisNFSeInput.Create(
      nfse.VServ.Value,
      nfse.VDescIncond.Value,
      retenResult.VRetIRRF,
      retenResult.VRetCSLL,
      retenResult.VRetCP,
      retenResult.VRetPIS,
      retenResult.VRetCOFINS,
      NumberService.IfThenCurr(
        issqnOutput.TipoRetencao in [trRetidoPeloTomador, trRetidoPeloIntermediario],
        issqnOutput.ValorISSQN.Value
      ),
      {IBS} vIBS,
      {Cbs} vCbs,
      {IbsMono} vIbsMono,
      {Cbsmono} vCbsmono,
      {ImpSeletivo} vImpSeletivo
    ));

		Result := CalculoTributosNFSeOutput.Create(
      TotaisNFSe,
			issqnOutput,
			GetTributoPisCofins( pcResult, tipoRetPC ),
			TributoNFSeRetenFederalOutput.Create(
				CurrencyNullable.Create( paramsFiscais.AliqRetPis, retenResult.VRetPIS <= 0 ),
        CurrencyNullable.CreateOrNull( retenResult.VRetPIS ),
				CurrencyNullable.Create( paramsFiscais.AliqRetCofins, retenResult.VRetCOFINS <= 0 ),
        CurrencyNullable.CreateOrNull( retenResult.VRetCOFINS ),
				CurrencyNullable.Create( paramsFiscais.AliqRetIrrf, retenResult.VRetIRRF <= 0 ),
        CurrencyNullable.CreateOrNull( retenResult.VRetIRRF ),
				CurrencyNullable.Create( paramsFiscais.AliqRetCsll, retenResult.VRetCSLL <= 0 ),
        CurrencyNullable.CreateOrNull( retenResult.VRetCSLL ),
				CurrencyNullable.Create( paramsFiscais.AliqRetCP, retenResult.VRetCP <= 0 ),
        CurrencyNullable.CreateOrNull( retenResult.VRetCP )
			),
      TributoNFSeAproximadosOutput.Create(
        tribAproxResult.PAliqNacional,
        tribAproxResult.PAliqEstadual,
        tribAproxResult.PAliqMunicipal,
        paramsFiscais.AliqCheiaSN
      ),
      tribDFeResult,
      FValidacoes,
      ATratamento.Decisao,
      ATratamento.Estado,
      ATratamento.ZerarPisCofinsProprio,
      ATratamento.ZerarPisCofinsRetido,
      False
		);

	except on E: Exception do
		begin
			issqnOutput.Free();

			raise;
		end;
  end;
end;

function CalcularTributosNFSeService.GetTributoPisCofins(
  const Tributo: CalculoPisCofinsResult;
  ATipoRetencao: TipoRetencaoPisCofinsEnum
): TributoNFSePisCofinsOutput;
var
	iCstPC: Integer;
	cstPC: StringNullable;
  vBC, pPis, pCofins, vPis, vCofins: CurrencyNullable;
begin
	iCstPC := StrToIntDef( Trim(Tributo.CSTPisCofins), -1);

	if iCstPC = -1 then
		cstPC := Stringnullable.NullInstance()
	else
		cstPC := Stringnullable.Create(Trim(Tributo.CSTPisCofins));
  {
	case iCstPC of
		1,2,3,5:
			begin
  }
				vBC := CurrencyNullable.CreateOrNull(Tributo.VBcOuQtde);
				pPis := CurrencyNullable.CreateOrNull(Tributo.PPisOuReais);
				pCofins := CurrencyNullable.CreateOrNull(Tributo.PCofinsOuReais);
				vPis := CurrencyNullable.CreateOrNull(Tributo.ValorPis);
				vCofins := CurrencyNullable.CreateOrNull(Tributo.ValorCofins);
  {
			end;
		else
		begin
      vBC := CurrencyNullable.NullInstance();
      pPis := CurrencyNullable.NullInstance();
      pCofins := CurrencyNullable.NullInstance();
      vPis := CurrencyNullable.NullInstance();
      vCofins := CurrencyNullable.NullInstance();
    end;
  end;
  }

  Result := TributoNFSePisCofinsOutput.Create(
		cstPC, vBC, pPis, pCofins, vPis, vCofins, ATipoRetencao
  );
end;


end.
