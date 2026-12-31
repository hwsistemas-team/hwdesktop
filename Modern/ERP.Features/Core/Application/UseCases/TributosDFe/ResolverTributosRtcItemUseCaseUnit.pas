unit ResolverTributosRtcItemUseCaseUnit;

interface

uses
  ResolverTributosRtcItemInputUnit,
  ResolverTributosRtcItemResultUnit,
  ResolverRegimeDocumentoUseCaseUnit,
  ResolverRegraFiscalIbsCbsUseCaseUnit,
  ObterRegraFiscalIbsCbsPorIdUseCaseUnit,
  CalcularBCIbsCbsUseCaseUnit,
  CalculaTributoUseCaseUnit,
  ObterLinhaAliquotasSimplesUseCaseUnit,
  ValidacaoOutputUnit,
  TributoDFeIbsCbsEtdUnit,
  SituacaoSimplesDocumentoTypesUnit,
  SimplesNacionalNaoAssistidoServiceUnit,
  AtividadeSimplesServiceUnit,
  ISituacaoTributariaRepositoryUnit,
  AliquotasNominaisServiceUnit;

type
  IResolverTributosRtcItemUseCase = interface
    ['{B4E6D0A2-6C31-4F87-9D52-3A8E1C5F7B20}']
    function Executar(
      const AInput: ResolverTributosRtcItemInput): ResolverTributosRtcItemResult;
  end;

  ResolverTributosRtcItemUseCase = class(TInterfacedObject,
    IResolverTributosRtcItemUseCase)
  private
    FResolverRegimeDocumento: IResolverRegimeDocumentoUseCase;
    FResolverRegraFiscal: IResolverRegraFiscalIbsCbsUseCase;
    FObterRegraFiscal: ObterRegraFiscalIbsCbsPorIdUseCase;
    FCalcularBC: ICalcularBCIbsCbsUseCase;
    FCalculaTributo: ICalculaTributoUseCase;
    FObterLinhaAliquotas: IObterLinhaAliquotasSimplesUseCase;
    FSimplesNacional: ISimplesNacionalNaoAssistidoService;
    FAtividadeSimples: IAtividadeSimplesService;
    FSituacaoTributariaRepo: ISituacaoTributariaRepository;
    FAliquotasNominaisService: IAliquotasNominaisService;
    procedure ValidarGruposExigidos(const AInput: ResolverTributosRtcItemInput;
      ASituacao: SituacaoSimplesDocumento; AIbsCbs: TributoDFeIbsCbsEtd;
      var AValidacoes: ValidacaoOutput);
  public
    constructor Create(
      AResolverRegimeDocumento: IResolverRegimeDocumentoUseCase;
      AResolverRegraFiscal: IResolverRegraFiscalIbsCbsUseCase;
      AObterRegraFiscal: ObterRegraFiscalIbsCbsPorIdUseCase;
      ACalcularBC: ICalcularBCIbsCbsUseCase;
      ACalculaTributo: ICalculaTributoUseCase;
      AObterLinhaAliquotas: IObterLinhaAliquotasSimplesUseCase;
      ASimplesNacional: ISimplesNacionalNaoAssistidoService;
      AAtividadeSimples: IAtividadeSimplesService;
      ASituacaoTributariaRepo: ISituacaoTributariaRepository;
      AAliquotasNominaisService: IAliquotasNominaisService);
    destructor Destroy; override;
    function Executar(
      const AInput: ResolverTributosRtcItemInput): ResolverTributosRtcItemResult;
  end;

implementation

uses
  SysUtils,
  TipoComunsUnit,
  StringNullableUnit,
  IntegerNullableUnit,
  CurrencyNullableUnit,
  BooleanNullableUnit,
  DateAndTimeNullableUnit,
  ValidacaoItemOutputUnit,
  CalcularBaseCalculoModelUnit,
  CompraGovernamentalInputUnit,
  ItemCalculoInputUnit,
  CalcularTributoInputUnit,
  ImpostoSeletivoInputUnit,
  TributacaoRegularInputUnit,
  ROCDomainUnit,
  TributosDFeSerivceUnit,
  TributosDFeServiceTypes,
  TributoDFeContextEtdUnit,
  TributoDFeGrupoIbsCbsEtdUnit,
  TributoDFeOrigemEnumUnit,
  TipoRegraTributoDFeEnumUnit,
  TipoRegraInclusaoServiceUnit,
  RegraFiscalIbsCbsEtdUnit,
  ResolverRegraFiscalIbsCbsTypesUnit,
  LinhaAliquotasSimplesModelUnit,
  TributacaoSimplesMapperUnit,
  AtividadeSimplesDomainUnit,
  CatalogoAtividadeSimplesInvalidoUnit,
  OperacaoFiscalCondicaoEtdUnit,
  OperacaoSimplesNaoAssistidaInputUnit,
  ObservabilidadeSimplesDomainUnit,
  ObjetoSimplesDomainUnit,
  TributosSimplesDomainUnit,
  EstadoItemSimplesEnumUnit,
  MotivoEstadoSimplesDomainUnit,
  ErroDetalheUnit,
  CodigoValidacaoSimplesUnit,
  DateTimeServiceUnit,
  DFeTypesUnit,
  TipoEnteGovernamentalEnumUnit,
  AliquotasSimplesTypesUnit,
  SituacaoTributariaEtdUnit,
  TipoTributoEnumUnit,
  EValidacaoNegocioUnit,
  ExigenciaGruposRtcServiceUnit;

function DescricaoErroMotor(const AErro: ErroDetalhe): string;
begin
  if AErro.Detalhe <> '' then
    Result := Format('[RTC-SN] %s: %s',
      [CODIGO_VALIDACAO_SIMPLES[AErro.Codigo], AErro.Detalhe])
  else
    Result := Format('[RTC-SN] %s: %s',
      [CODIGO_VALIDACAO_SIMPLES[AErro.Codigo], AErro.Titulo]);
end;

procedure AdicionarErrosMotor(const AErros: ErroDetalheArray;
  var AValidacoes: ValidacaoOutput);
var
  I: Integer;
begin
  for I := Low(AErros) to High(AErros) do
    AValidacoes.Add(DescricaoErroMotor(AErros[I]));
end;

function AvaliarMotorSimples(const AObservabilidade: ObservabilidadeSimplesDomain;
  var AValidacoes: ValidacaoOutput): Boolean;
var
  Item: ObjetoSimplesDomain;
begin
  Result := False;

  if AObservabilidade.Rejeitada then
  begin
    AdicionarErrosMotor(AObservabilidade.Erros, AValidacoes);
    Exit;
  end;

  if Length(AObservabilidade.Objetos) <> 1 then
  begin
    AValidacoes.Add('[RTC-SN] O motor do Simples Nacional não retornou um item.');
    Exit;
  end;

  Item := AObservabilidade.Objetos[0];
  case Item.Estado of
    eisCalculado:
      Result := True;

    eisInconsistenciaEntrada, eisNaoImplementado:
      begin
        AdicionarErrosMotor(Item.Erros, AValidacoes);
        if Length(Item.Erros) = 0 then
          if Item.Motivo.IsNull then
            AValidacoes.Add('[RTC-SN] O item não foi calculado pelo Simples Nacional.')
          else
            AValidacoes.Add('[RTC-SN] ' + Item.Motivo.Descricao);
      end;

    eisNaoCalculado:
      begin
        if Item.Motivo.IsNull then
          AValidacoes.Add('[RTC-SN] O item não foi calculado pelo Simples Nacional.')
        else
          AValidacoes.Add('[RTC-SN] ' + Item.Motivo.Descricao);
      end;
  end;

  if Result and Item.TribCalc.IsNull then
  begin
    AValidacoes.Add('[RTC-SN] O motor do Simples Nacional não retornou os tributos do item.');
    Result := False;
  end;
end;

function TpEnteGovSimples(
  const ADocumento: ResolverTributosRtcDocumentoInput): IntegerNullable;
begin
  // Na NF-e o ente vem do cliente; a NFC-e mantem a entrada sem ente. O motor
  // regular segue com a compraGov do documento para preservar o CRT 3.
  if (not ADocumento.CompraGov.IsNull) and
    (ADocumento.CompraGov.TpEnteGov <> tegUnassigned) then
    Result := IntegerNullable.Create(Ord(ADocumento.CompraGov.TpEnteGov))
  else if (ADocumento.Modelo = 55) and
    (ADocumento.TipoOrgaoPublico <> tgvNenhum) then
    Result := IntegerNullable.Create(Ord(ADocumento.TipoOrgaoPublico))
  else
    Result := IntegerNullable.NullInstance;
end;

// Linha 5 da NT 2026.005 (tpRegimeIBSCBS 2): valor real. Linha 6 (CRT 3 com
// tpRegimeIBSCBS 3): emulação. O motor oficial recusa o tipo 3 (VSN-017) e não
// tem enquadramento para ele; para entregar o gTribSN que a NT pede (só gCBSSN),
// envia-se o tipo 2 (regime de cálculo 3, pendente, que gera IBS) e o IBS é
// descartado em ParaTribSN.
// Ao atualizar o Fiscal.Calculos.SN: se a sentinela
// Linha6DeveRecusarCrt3ComTp3PeloMotorDoSimples falhar, o motor mudou o tratamento
// do tipo 3; investigar. Se o motor atualizado calcular a linha 6 com o tipo real,
// enviar o tipo real e remover esta emulação, AZerarIbsAusente e os testes que as
// fixam (a sentinela inclusive); o teste da expectativa da NT continua valendo.
function TpRegimeMotorSimples(
  ASituacao: SituacaoSimplesDocumento): IntegerNullable;
begin
  if ASituacao in [ssdPendenteCrt1, ssdPendenteCrt2] then
    Result := IntegerNullable.Create(2)
  else
    Result := IntegerNullable.NullInstance;
end;

function TemRegistroPreservado(ATributo: TributoDFeContextEtd): Boolean;
begin
  Result := (ATributo <> nil) and
    ((ATributo.IbsCbs <> nil) or (ATributo.ImpostoSeletivo <> nil));
end;

procedure DescartarGrupoRegular(AIbsCbs: TributoDFeIbsCbsEtd);
var
  Grupo: TributoDFeGrupoIbsCbsEtd;
begin
  Grupo := AIbsCbs.GIbsCbs;
  AIbsCbs.GIbsCbs := nil;
  Grupo.Free;
end;

// No item de terceiro a linha do cabecalho so define o formato; gTribSN e cAtivSN sao os informados.
procedure AplicarFormatoTerceiro(AIbsCbs: TributoDFeIbsCbsEtd;
  ASituacao: SituacaoSimplesDocumento;
  const AItem: ResolverTributosRtcItemDadosInput);
var
  Preservado: TributoDFeIbsCbsEtd;
  CAtivSN: StringNullable;
begin
  if ASituacao = ssdSnPleno then
    DescartarGrupoRegular(AIbsCbs)
  else if ASituacao = ssdSnSublimite then
    TributacaoSimplesMapper.ZerarCbsRegular(AIbsCbs.GIbsCbs);

  Preservado := nil;
  if AItem.TributoPreservado <> nil then
    Preservado := AItem.TributoPreservado.IbsCbs;

  CAtivSN := AItem.CAtivSN;
  if Preservado <> nil then
  begin
    AIbsCbs.TribSN := Preservado.TribSN.Clone;
    if not Preservado.CAtivSN.IsNullOrWhiteSpace then
      CAtivSN := Preservado.CAtivSN;
  end;
  AIbsCbs.CAtivSN := CAtivSN;
end;

{ ResolverTributosRtcItemUseCase }

constructor ResolverTributosRtcItemUseCase.Create(
  AResolverRegimeDocumento: IResolverRegimeDocumentoUseCase;
  AResolverRegraFiscal: IResolverRegraFiscalIbsCbsUseCase;
  AObterRegraFiscal: ObterRegraFiscalIbsCbsPorIdUseCase;
  ACalcularBC: ICalcularBCIbsCbsUseCase;
  ACalculaTributo: ICalculaTributoUseCase;
  AObterLinhaAliquotas: IObterLinhaAliquotasSimplesUseCase;
  ASimplesNacional: ISimplesNacionalNaoAssistidoService;
  AAtividadeSimples: IAtividadeSimplesService;
  ASituacaoTributariaRepo: ISituacaoTributariaRepository;
  AAliquotasNominaisService: IAliquotasNominaisService);
begin
  FResolverRegimeDocumento := AResolverRegimeDocumento;
  FResolverRegraFiscal := AResolverRegraFiscal;
  FObterRegraFiscal := AObterRegraFiscal;
  FCalcularBC := ACalcularBC;
  FCalculaTributo := ACalculaTributo;
  FObterLinhaAliquotas := AObterLinhaAliquotas;
  FSimplesNacional := ASimplesNacional;
  FAtividadeSimples := AAtividadeSimples;
  FSituacaoTributariaRepo := ASituacaoTributariaRepo;
  FAliquotasNominaisService := AAliquotasNominaisService;
end;

destructor ResolverTributosRtcItemUseCase.Destroy;
begin
  FResolverRegimeDocumento := nil;
  FResolverRegraFiscal.Free;
  FObterRegraFiscal.Free;
  FResolverRegraFiscal := nil;
  FObterRegraFiscal := nil;
  FCalculaTributo.Free;
  FCalcularBC := nil;
  FObterLinhaAliquotas := nil;
  FSimplesNacional := nil;
  FAtividadeSimples := nil;
  FSituacaoTributariaRepo := nil;
  FAliquotasNominaisService := nil;
  inherited;
end;

procedure ResolverTributosRtcItemUseCase.ValidarGruposExigidos(
  const AInput: ResolverTributosRtcItemInput;
  ASituacao: SituacaoSimplesDocumento; AIbsCbs: TributoDFeIbsCbsEtd;
  var AValidacoes: ValidacaoOutput);
var
  Cst: SituacaoTributariaEtd;
begin
  Cst := FSituacaoTributariaRepo.ConsultarSituacaoTributariaPorCodigo(
    AIbsCbs.Cst, tbtCBS, AInput.Documento.DataDocumento);
  if Cst.IsNull then
  begin
    AValidacoes.Add(Format(
      'Item %d: CST %s do IBS/CBS não encontrado na tabela vigente em %s.',
      [AInput.Item.Numero, AIbsCbs.Cst,
      DateService.ParseLocal(AInput.Documento.DataDocumento)]));
    Exit;
  end;

  // A entrada do calculo nao traz a descricao do item; a mensagem usa o numero.
  AValidacoes.Add(ExigenciaGruposRtcService.Validar(ASituacao,
    ExigenciaGruposRtcService.ItemDoContexto(AIbsCbs, True, Cst.InGrupoIbsCbs,
      Cst.InGrupoIbsCbsMono),
    AInput.Item.Numero, ''));
end;

function ResolverTributosRtcItemUseCase.Executar(
  const AInput: ResolverTributosRtcItemInput): ResolverTributosRtcItemResult;
var
  RegimeDoc: ResultadoRegimeDocumento;
  TipoRegra: TipoRegraTributoDFeEnum;
  ResultadoRegra: ResolverRegraFiscalIbsCbsResult;
  Regra, RegraTribRegular: RegraFiscalIbsCbsEtd;
  RegraDoResultado: Boolean;
  CAtivSN: StringNullable;
  CodigoAtividade: string;
  Contexto: TributoDFeContextEtd;
  Roc: ROCDomain;
  CalcInput: ItemCalculoInput;
  ItensInput: ItensCalculoInput;
  ImpSelInput: ImpostoSeletivoInput;
  TribRegInput: TributacaoRegularInput;
  BaseCalculo: Currency;
  DataReferenciaSN: TDate;
  RegimeSimplesAplicavel, EmissaoPropria, NFe, TemRegistro: Boolean;
  Linha: LinhaAliquotasSimplesModel;
  Operacao: OperacaoSimplesNaoAssistidaInput;
  ItensSimples: ItemSimplesUnificadoInputArray;
  ItemSimples: ItemSimplesUnificadoInput;
  Observabilidade: ObservabilidadeSimplesDomain;
  Atividade: AtividadeSimplesDomain;
  EncontrouAtividade: Boolean;
  Validacoes: ValidacaoOutput;
  ExecutaMotorSimples, ImpedimentoSublimite: Boolean;
  OperacaoDescricao: string;
  OperacaoInicioVigencia: TDate;
begin
  Result := ResolverTributosRtcItemResult.Create(rtrSemRtc,
    ValidacaoOutput.Create, nil, ssdSemRtc);

  EmissaoPropria := AInput.Documento.TipoEmissaoOcorrencia.IsConhecido and
    (AInput.Documento.TipoEmissaoOcorrencia.Valor = tecPropria);
  NFe := AInput.Documento.Modelo = 55;
  TemRegistro := TemRegistroPreservado(AInput.Item.TributoPreservado);
  TipoRegra := AInput.Item.TipoRegra;

  // O registro em Nenhuma de terceiro e o copiado na devolucao propria valem em
  // qualquer finalidade, CRT e data. O item so com IS tambem sai aqui, sem calcular
  // o IBS/CBS; rever quando o Imposto Seletivo for implementado.
  if TemRegistro and (TipoRegra = tctNenhuma) and ((not EmissaoPropria) or
    (NFe and (AInput.Documento.TipoEmissaoDocumento = terDevolucao))) then
  begin
    Result := ResolverTributosRtcItemResult.Create(rtrTributos,
      ValidacaoOutput.Create, AInput.Item.TributoPreservado.Clone, ssdSemRtc);
    Exit;
  end;

  if AInput.Documento.TipoEmissaoDocumento = terComplemento then
    Exit;

  // Emissao propria segue o fluxo normal dos motores tambem na entrada. O regime e
  // o marco fiscal determinam se o tributo existe; o tipo de regra fiscal do item
  // (DFE_TRIB_IBSCBS.TIPO_REGRA_FISCAL) determina so como ele e calculado.
  RegimeSimplesAplicavel := EmissaoPropria;

  RegimeDoc := FResolverRegimeDocumento.Executar(
    AInput.Documento.EmpresaId, AInput.Documento.Crt,
    AInput.Documento.DataDocumento, AInput.Documento.Ambiente,
    RegimeSimplesAplicavel, AInput.Documento.TpRegimeIbsCbs, False);

  if not RegimeDoc.Validacoes.IsValid then
  begin
    Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
      RegimeDoc.Validacoes, nil, RegimeDoc.Situacao);
    Exit;
  end;

  if not RegimeDoc.LevaRtc then
  begin
    Result := ResolverTributosRtcItemResult.Create(rtrSemRtc,
      ValidacaoOutput.Create, nil, RegimeDoc.Situacao);
    Exit;
  end;

  if not AInput.Item.TipoRegraInformado then
    TipoRegra := TipoRegraInclusaoService.Padrao(EmissaoPropria,
      AInput.Documento.TipoEmissaoDocumento = terDevolucao,
      AInput.Item.EmInclusao, Trim(AInput.OperacaoInternaId) <> '');

  if TipoRegra = tctNenhuma then
  begin
    if (NFe or (not EmissaoPropria)) and (not TemRegistro) then
    begin
      Result := ResolverTributosRtcItemResult.Create(rtrSemRtc,
        ValidacaoOutput.Create, nil, RegimeDoc.Situacao);
      Exit;
    end;

    // Na NF-e própria o conteúdo digitado em Nenhuma também passa pelo validador.
    if NFe and EmissaoPropria and
      (AInput.Documento.TipoEmissaoDocumento <> terDevolucao) and
      (AInput.Item.TributoPreservado <> nil) and
      (AInput.Item.TributoPreservado.IbsCbs <> nil) then
    begin
      Validacoes := ValidacaoOutput.Create;
      ValidarGruposExigidos(AInput, RegimeDoc.Situacao,
        AInput.Item.TributoPreservado.IbsCbs, Validacoes);
      if not Validacoes.IsValid then
      begin
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;
    end;

    Result := ResolverTributosRtcItemResult.Create(rtrTributos,
      ValidacaoOutput.Create, AInput.Item.TributoPreservado.Clone,
      RegimeDoc.Situacao);
    Exit;
  end;

  Validacoes := ValidacaoOutput.Create;

  if (not EmissaoPropria) and (TipoRegra = tctAutomatica) and
    (Trim(AInput.OperacaoInternaId) = '') then
  begin
    Validacoes.Add('Regra fiscal do IBS e CBS não encontrada.');
    Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
      Validacoes, nil, RegimeDoc.Situacao);
    Exit;
  end;

  ResultadoRegra := nil;
  Regra := nil;
  RegraDoResultado := False;
  Contexto := nil;
  Roc := nil;
  Linha := nil;
  OperacaoDescricao := '';
  OperacaoInicioVigencia := 0;

  try
    // 1: Encontrando a regra fiscal
    if TipoRegra = tctAutomatica then
    begin
      ResultadoRegra := FResolverRegraFiscal.Executar(
        ResolverRegraFiscalIbsCbsInput.Create(
          AInput.OperacaoInternaId, AInput.Item.GrupoFiscalId,
          AInput.Documento.EmpresaId, AInput.Documento.DataDocumento,
          AInput.Documento.TipoEmissaoOcorrencia,
          AInput.Documento.NaturezaEmissao,
          AInput.Documento.TipoOrgaoPublico));

      // Status do resultado automatico: somente rrDeterminado fornece regra.
      // Os demais status apresentam a causa especifica e nao inventam regra/codigo.
      if ResultadoRegra = nil then
      begin
        Validacoes.Add('Regra fiscal do IBS e CBS não encontrada.');
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;

      if ResultadoRegra.Status <> rrDeterminado then
      begin
        Validacoes.Add(ResultadoRegra.Mensagem);
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;

      Regra := ResultadoRegra.RegraFiscal;
      RegraDoResultado := True;
      CAtivSN := ResultadoRegra.CAtivSN;
      OperacaoDescricao := ResultadoRegra.OperacaoFiscalDescricao;
      OperacaoInicioVigencia := ResultadoRegra.OperacaoFiscalInicioVigencia;
    end
    else if TipoRegra = tctManual then
    begin
      if AInput.Item.RegraFiscalId.IsNullOrWhiteSpace then
      begin
        Validacoes.Add('Regra fiscal do IBS e CBS não encontrada.');
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;

      Regra := FObterRegraFiscal.Executar(AInput.Item.RegraFiscalId.Value);
      if Regra = nil then
      begin
        Validacoes.Add('Regra fiscal do IBS e CBS não encontrada.');
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;

      CAtivSN := AInput.Item.CAtivSN;
      // So a NFC-e ainda busca a atividade pela operacao interna na regra manual.
      if EmissaoPropria and (not NFe) and CAtivSN.IsNullOrWhiteSpace then
      begin
        ResultadoRegra := FResolverRegraFiscal.Executar(
          ResolverRegraFiscalIbsCbsInput.Create(
            AInput.OperacaoInternaId, AInput.Item.GrupoFiscalId,
            AInput.Documento.EmpresaId, AInput.Documento.DataDocumento,
            AInput.Documento.TipoEmissaoOcorrencia,
            AInput.Documento.NaturezaEmissao,
            AInput.Documento.TipoOrgaoPublico));
        if (ResultadoRegra <> nil) and
          (ResultadoRegra.Status = rrDeterminado) then
        begin
          CAtivSN := ResultadoRegra.CAtivSN;
          OperacaoDescricao := ResultadoRegra.OperacaoFiscalDescricao;
          OperacaoInicioVigencia := ResultadoRegra.OperacaoFiscalInicioVigencia;
        end;
        FreeAndNil(ResultadoRegra);
      end;
    end
    else
    begin
      Validacoes.Add('Tipo de regra fiscal do IBS e CBS inválido.');
      Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
        Validacoes, nil, RegimeDoc.Situacao);
      Exit;
    end;

    if Regra = nil then
    begin
      Validacoes.Add('Regra fiscal do IBS e CBS não encontrada.');
      Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
        Validacoes, nil, RegimeDoc.Situacao);
      Exit;
    end;

    // 2: Criando inputs e Calculando Base de calculo ImpostoSeletivo, CBS e IBS
    // Falta implentar como configura o Imposto Seletivo, é pra 2027 ainda
    ImpSelInput := ImpostoSeletivoInput.NullInstance();
    // {ImpostoInformado} 0: é necessario verificar se esse valor Digitado ou é calculado ou ret

    RegraTribRegular := nil;
    if not Regra.RegraFiscalTribRegularId.IsNull then
      RegraTribRegular := FObterRegraFiscal.Executar(
        Regra.RegraFiscalTribRegularId.Value);

    if RegraTribRegular = nil then
      TribRegInput := TributacaoRegularInput.NullInstance()
    else
    begin
      try
        TribRegInput := TributacaoRegularInput.Create(
          Copy(RegraTribRegular.CClassTrib, 1, 3),
          RegraTribRegular.CClassTrib);
      finally
        RegraTribRegular.Free;
      end;
    end;

    BaseCalculo := FCalcularBC.Executar(AInput.Item.BaseCalculo);

    CalcInput := ItemCalculoInput.Create(
      AInput.Item.Numero,
      AInput.Item.NcmOuNbs,
      Regra.CClassTrib,
      Copy(Regra.CClassTrib, 1, 3),
      ImpSelInput,
      TribRegInput,
      CurrencyNullable.Create(BaseCalculo),
      AInput.Item.Quantidade,
      AInput.Item.Unidade);
    try
      CalcInput.AliquotasNominais := FAliquotasNominaisService.Obter(
        AliquotasNominaisConsultaInput.Create(
          AInput.Documento.DataDocumento,
          AInput.Documento.UF,
          AInput.Documento.CMunFGIbs,
          Copy(Regra.CClassTrib, 1, 3)));
    except
      on E: EValidacaoNegocio do
      begin
        Validacoes.Add(E.Message);
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;
    end;
    SetLength(ItensInput, 1);
    ItensInput[0] := CalcInput;

    // 3: Chamada do calculo dos tributos
    Roc := FCalculaTributo.Executar(
      CalcularTributoInput.Create(
        AInput.Documento.DataDocumento,
        AInput.Documento.CMunFGIbs,
        AInput.Documento.UF,
        ItensInput,
        AInput.Documento.CompraGov));

    if (Roc = nil) or (not Roc.Validacoes.IsValid) then
    begin
      if Roc <> nil then
        Validacoes.Add(Roc.Validacoes);
      Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
        Validacoes, nil, RegimeDoc.Situacao);
      Exit;
    end;

    if Length(Roc.Objetos) <> 1 then
    begin
      Validacoes.Add('O cálculo dos tributos não retornou um item.');
      Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
        Validacoes, nil, RegimeDoc.Situacao);
      Exit;
    end;

    Contexto := TributosDFeSerivce.Create(
      TributoDFeContextInput.Create(
        AInput.Item.ContextoId,
        StringNullable.Create(Regra.Id),
        TipoRegra,
        AInput.Item.IndDoacao,
        AInput.Documento.Origem),
      Roc.Objetos[0]);

    DataReferenciaSN := AInput.Documento.DataDocumento;

    if not EmissaoPropria then
    begin
      if Contexto.IbsCbs <> nil then
        AplicarFormatoTerceiro(Contexto.IbsCbs, RegimeDoc.Situacao, AInput.Item);
      Result := ResolverTributosRtcItemResult.Create(rtrTributos, Validacoes,
        Contexto, RegimeDoc.Situacao);
      Contexto := nil;
      Exit;
    end;

    if RegimeDoc.ExigeAtividadeSimples then
    begin
      if CAtivSN.IsNullOrWhiteSpace then
      begin
        if NFe and (TipoRegra = tctManual) then
          Validacoes.Add('Informe a atividade do Simples Nacional (cAtivSN) ' +
            'do item.')
        else if OperacaoDescricao <> '' then
          Validacoes.Add(Format(
            'Atividade do Simples Nacional (cAtivSN) não informada na operação ' +
            'fiscal %s (vigência %s).',
            [OperacaoDescricao,
             DateService.ParseLocal(OperacaoInicioVigencia)]))
        else
          Validacoes.Add('Atividade do Simples Nacional (cAtivSN) não informada ' +
            'na operação fiscal que resolveu a regra fiscal do item.');
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;

      CodigoAtividade := Trim(CAtivSN.Value);
      EncontrouAtividade := False;
      try
        EncontrouAtividade := FAtividadeSimples.BuscarPorCodigo(
          CodigoAtividade, DataReferenciaSN,
          IntegerNullable.Create(AInput.Documento.Modelo),
          StringNullable.Create(Regra.CClassTrib), Atividade);
      except
        on E: ECatalogoAtividadeSimplesInvalido do
        begin
          Validacoes.Add(E.Message);
          Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
            Validacoes, nil, RegimeDoc.Situacao);
          Exit;
        end;
      end;

      if not EncontrouAtividade then
      begin
        Validacoes.Add(Format(
          'Atividade do Simples Nacional %s não está vigente em %s.',
          [CodigoAtividade, DateService.ParseLocal(DataReferenciaSN)]));
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;

      if (not Atividade.AdmissivelNoDocumento.IsNull) and
        (not Atividade.AdmissivelNoDocumento.Value) then
      begin
        Validacoes.Add(Format(
          'Atividade do Simples Nacional %s não é admissível no documento %d.',
          [CodigoAtividade, AInput.Documento.Modelo]));
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;

      if (not Atividade.CompativelComClassTrib.IsNull) and
        (not Atividade.CompativelComClassTrib.Value) then
      begin
        Validacoes.Add(Format(
          'Atividade do Simples Nacional %s não é compatível com a ' +
          'classificação tributária %s.',
          [CodigoAtividade, Regra.CClassTrib]));
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;

      if Contexto.IbsCbs <> nil then
        Contexto.IbsCbs.CAtivSN := StringNullable.Create(CodigoAtividade);
    end;

    ExecutaMotorSimples := RegimeDoc.UsaMotorSimples and
      (Contexto.IbsCbs <> nil) and (Contexto.IbsCbs.Cst <> '620');

    if RegimeDoc.UsaMotorSimples and (Contexto.IbsCbs = nil) then
    begin
      Validacoes.Add('O item não possui o grupo IBS/CBS para receber o gTribSN.');
      Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
        Validacoes, nil, RegimeDoc.Situacao);
      Exit;
    end;

    if ExecutaMotorSimples then
    begin
      Linha := FObterLinhaAliquotas.Executar(
        AInput.Documento.EmpresaId, DataReferenciaSN);
      try
        if Linha.Situacao = slaAusente then
        begin
          Validacoes.Add(Format(
            'Alíquotas efetivas do Simples Nacional não cadastradas para ' +
            'o período %s.', [PeriodoSimplesExibicao(Linha.Periodo)]));
          Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
            Validacoes, nil, RegimeDoc.Situacao);
          Exit;
        end;

        SetLength(ItensSimples, 1);
        ItemSimples := ItemSimplesUnificadoInput.Create(
          IntegerNullable.Create(AInput.Item.Numero),
          StringNullable.Create(CodigoAtividade),
          StringNullable.Create(Regra.CClassTrib),
          CurrencyNullable.Create(BaseCalculo),
          // A NF-e e a NFC-e admitem IS; o imposto seletivo está fora do
          // recorte do cálculo tributário desta demanda.
          CurrencyNullable.Create(0));
        ItensSimples[0] := ItemSimples;

        ImpedimentoSublimite := RegimeDoc.Situacao in [ssdSnSublimite, ssdPendenteCrt2];

        // CRT real; tpRegimeIBSCBS emulado na linha 6, com o IBS ausente zerado (ver
        // TpRegimeMotorSimples). Com o regime de cálculo 3 o motor pode emitir aviso de
        // divergência do ImpedimentoSublimite; este item só lê erros.
        Operacao := OperacaoSimplesNaoAssistidaInput.Create(
          DateNullable.Create(DataReferenciaSN),
          IntegerNullable.Create(AInput.Documento.Modelo),
          IntegerNullable.Create(AInput.Documento.Crt),
          TpRegimeMotorSimples(RegimeDoc.Situacao),
          TpEnteGovSimples(AInput.Documento),
          TributacaoSimplesMapper.ParaAliquotasEfetivasInput(Linha,
            ImpedimentoSublimite, RegimeDoc.Situacao = ssdPendenteCrt2),
          ItensSimples);

        Observabilidade := FSimplesNacional.ProcessarOperacao(Operacao);
        if not AvaliarMotorSimples(Observabilidade, Validacoes) then
        begin
          Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
            Validacoes, nil, RegimeDoc.Situacao);
          Exit;
        end;

        if RegimeDoc.Situacao = ssdSnSublimite then
          TributacaoSimplesMapper.ZerarCbsRegular(Contexto.IbsCbs.GIbsCbs);

        if RegimeDoc.Situacao = ssdSnPleno then
          DescartarGrupoRegular(Contexto.IbsCbs);

        Contexto.IbsCbs.TribSN := TributacaoSimplesMapper.ParaTribSN(
          Observabilidade.Objetos[0].TribCalc,
          RegimeDoc.InformaIbsNoGrupoSimples);
      finally
        FreeAndNil(Linha);
      end;
    end;

    if NFe and (AInput.Documento.TipoEmissaoDocumento <> terDevolucao) and
      (Contexto.IbsCbs <> nil) then
    begin
      ValidarGruposExigidos(AInput, RegimeDoc.Situacao, Contexto.IbsCbs,
        Validacoes);
      if not Validacoes.IsValid then
      begin
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;
    end;

    Result := ResolverTributosRtcItemResult.Create(rtrTributos, Validacoes,
      Contexto, RegimeDoc.Situacao);
    Contexto := nil;
  finally
    FreeAndNil(Contexto);
    FreeAndNil(Roc);
    if RegraDoResultado then
      FreeAndNil(ResultadoRegra)
    else
    begin
      FreeAndNil(Regra);
      FreeAndNil(ResultadoRegra);
    end;
  end;
end;

end.
