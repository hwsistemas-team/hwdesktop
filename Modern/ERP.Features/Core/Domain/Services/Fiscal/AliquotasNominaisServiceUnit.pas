unit AliquotasNominaisServiceUnit;

interface

uses
  AliquotasNominaisInputUnit,
  IAliquotaNominalRepositoryUnit,
  ISituacaoTributariaRepositoryUnit;

type
  AliquotasNominaisConsultaInput = record
  private
    FDataHoraEmissao: TDateTime;
    FDhFatoGerador: TDateTime;
    FUF: string;
    FCodigoMunIbge: Integer;
    FCst: string;
    FDataAtualRevisao: TDateTime;
  public
    class function Create(
      ADataHoraEmissao: TDateTime;
      const AUF: string;
      ACodigoMunIbge: Integer;
      const ACst: string;
      ADhFatoGerador: TDateTime = 0;
      ADataAtualRevisao: TDateTime = 0
    ): AliquotasNominaisConsultaInput; static;

    function GetFatoGeradorAplicavel(): TDateTime;
    function GetDataAtualRevisao(): TDateTime;

    property DataHoraEmissao: TDateTime read FDataHoraEmissao;
    property DhFatoGerador: TDateTime read FDhFatoGerador;
    property UF: string read FUF;
    property CodigoMunIbge: Integer read FCodigoMunIbge;
    property Cst: string read FCst;
    property DataAtualRevisao: TDateTime read FDataAtualRevisao;
  end;

  IAliquotasNominaisService = interface
    ['{7F3A1E94-6C5B-4D82-A914-2B8D4E6C1F53}']
    function Obter(const AInput: AliquotasNominaisConsultaInput): AliquotasNominaisInput;
  end;

  AliquotasNominaisService = class(TInterfacedObject, IAliquotasNominaisService)
  private
    FRepository: IAliquotaNominalRepository;
    FSituacaoTributariaRepo: ISituacaoTributariaRepository;

    function ResolverAliquotaTributo(
      AVigentes: TObject;
      ATipoTributo: Integer;
      ADataOperacao, ADataAtualRevisao: TDateTime;
      ACodigoUf, ACodigoMun: Integer;
      const AUF: string
    ): Currency;
  public
    constructor Create(
      ARepository: IAliquotaNominalRepository;
      ASituacaoTributariaRepo: ISituacaoTributariaRepository
    );

    function Obter(const AInput: AliquotasNominaisConsultaInput): AliquotasNominaisInput;
  end;

implementation

uses
  SysUtils,
  DateUtils,
  CurrencyNullableUnit,
  AliquotasNominaisImpostoSeletivoUnit,
  AliquotaNominalConstantsUnit,
  AliquotaNominalTypesUnit,
  AliquotaNominalEtdUnit,
  SituacaoTributariaEtdUnit,
  TipoTributoEnumUnit,
  StatusRegistroEnumUnit,
  EstadosServiceUnit,
  EValidacaoNegocioUnit;

const
  ANO_INICIO_ALIQUOTA_NOMINAL_ERP = 2027;
  ANO_LIMITE_FALLBACK_CBS = 2027;
  ANO_LIMITE_FALLBACK_IBS = 2028;

function DataDentroDaVigencia(AItem: AliquotaNominalEtd; ADataOperacao: TDateTime): Boolean;
begin
  Result := (Trunc(AItem.InicioVigencia) <= ADataOperacao) and
    ((not AItem.FimVigencia.HasValue) or (Trunc(AItem.FimVigencia.Value) >= ADataOperacao));
end;

function CandidatoAtendeTributo(
  AItem: AliquotaNominalEtd;
  ATipoTributo: TipoTributoEnum;
  ADataOperacao: TDateTime;
  ACodigoUf, ACodigoMun: Integer
): Boolean;
begin
  Result := False;

  if (AItem = nil) or (AItem.Ativo <> saAtivo) or (AItem.TipoTributo <> ATipoTributo) then
    Exit;

  if not (AItem.Origem in [oanApi, oanUsuario]) then
    Exit;

  if not DataDentroDaVigencia(AItem, ADataOperacao) then
    Exit;

  case ATipoTributo of
    tbtCBS:
      Result := (AItem.TipoAliquota = tanReferencia) and
        AItem.CodigoUfIbge.IsNull and AItem.CodigoMunIbge.IsNull;

    tbtIBSUF:
      Result :=
        ((AItem.TipoAliquota = tanPadrao) and AItem.CodigoUfIbge.HasValue and
          (ACodigoUf > 0) and (AItem.CodigoUfIbge.Value = ACodigoUf)) or
        ((AItem.TipoAliquota = tanReferencia) and AItem.CodigoUfIbge.IsNull);

    tbtIBSMun:
      Result :=
        ((AItem.TipoAliquota = tanPadrao) and AItem.CodigoMunIbge.HasValue and
          (ACodigoMun > 0) and (AItem.CodigoMunIbge.Value = ACodigoMun)) or
        ((AItem.TipoAliquota = tanReferencia) and AItem.CodigoMunIbge.IsNull);
  end;
end;

function PrioridadeCandidato(AItem: AliquotaNominalEtd): Integer;
begin
  if (AItem.TipoAliquota = tanPadrao) and (AItem.Origem = oanUsuario) then
    Result := 1
  else if (AItem.TipoAliquota = tanPadrao) and (AItem.Origem = oanApi) then
    Result := 2
  else if (AItem.TipoAliquota = tanReferencia) and (AItem.Origem = oanUsuario) then
    Result := 3
  else if (AItem.TipoAliquota = tanReferencia) and (AItem.Origem = oanApi) then
    Result := 4
  else
    Result := 99;
end;

function CandidatoMelhor(ACandidato, AAtual: AliquotaNominalEtd): Boolean;
var
  ordemCandidato, ordemAtual: Integer;
  inicioCandidato, inicioAtual: TDateTime;
begin
  if AAtual = nil then
  begin
    Result := True;
    Exit;
  end;

  ordemCandidato := PrioridadeCandidato(ACandidato);
  ordemAtual := PrioridadeCandidato(AAtual);
  if ordemCandidato <> ordemAtual then
  begin
    Result := ordemCandidato < ordemAtual;
    Exit;
  end;

  inicioCandidato := Trunc(ACandidato.InicioVigencia);
  inicioAtual := Trunc(AAtual.InicioVigencia);
  if inicioCandidato <> inicioAtual then
  begin
    Result := inicioCandidato > inicioAtual;
    Exit;
  end;

  Result := CompareText(ACandidato.Id, AAtual.Id) > 0;
end;

function DescreverEnteRegistro(
  AItem: AliquotaNominalEtd;
  ACodigoUf, ACodigoMun: Integer;
  const AUF: string
): string;
begin
  if AItem.TipoAliquota = tanReferencia then
  begin
    Result := ' (Referência)';
    Exit;
  end;

  case AItem.TipoTributo of
    tbtIBSUF:
      if AUF <> '' then
        Result := ' da UF ' + AUF
      else if ACodigoUf > 0 then
        Result := ' (UF IBGE ' + IntToStr(ACodigoUf) + ')'
      else
        Result := '';

    tbtIBSMun:
      if ACodigoMun > 0 then
        Result := ' do município IBGE ' + IntToStr(ACodigoMun)
      else
        Result := '';
  else
    Result := '';
  end;
end;

function DescreverEnteAusente(
  ATipoTributo: TipoTributoEnum;
  ACodigoUf, ACodigoMun: Integer;
  const AUF: string
): string;
begin
  case ATipoTributo of
    tbtIBSUF:
      if AUF <> '' then
        Result := ' (UF ' + AUF + ')'
      else if ACodigoUf > 0 then
        Result := ' (UF IBGE ' + IntToStr(ACodigoUf) + ')'
      else
        Result := '';

    tbtIBSMun:
      if ACodigoMun > 0 then
      begin
        if AUF <> '' then
          Result := Format(' (município IBGE %d - %s)', [ACodigoMun, AUF])
        else
          Result := Format(' (município IBGE %d)', [ACodigoMun]);
      end
      else
        Result := '';
  else
    Result := '';
  end;
end;

{ AliquotasNominaisConsultaInput }

class function AliquotasNominaisConsultaInput.Create(
  ADataHoraEmissao: TDateTime;
  const AUF: string;
  ACodigoMunIbge: Integer;
  const ACst: string;
  ADhFatoGerador: TDateTime;
  ADataAtualRevisao: TDateTime
): AliquotasNominaisConsultaInput;
begin
  Result.FDataHoraEmissao := ADataHoraEmissao;
  Result.FDhFatoGerador := ADhFatoGerador;
  Result.FUF := AUF;
  Result.FCodigoMunIbge := ACodigoMunIbge;
  Result.FCst := ACst;
  Result.FDataAtualRevisao := ADataAtualRevisao;
end;

function AliquotasNominaisConsultaInput.GetFatoGeradorAplicavel(): TDateTime;
begin
  if FDhFatoGerador > 0 then
    Result := Trunc(FDhFatoGerador)
  else if FDataHoraEmissao > 0 then
    Result := Trunc(FDataHoraEmissao)
  else
    raise Exception.Create('Data fato gerador não informada');
end;

function AliquotasNominaisConsultaInput.GetDataAtualRevisao(): TDateTime;
begin
  if FDataAtualRevisao > 0 then
    Result := Trunc(FDataAtualRevisao)
  else
    Result := Date;
end;

{ AliquotasNominaisService }

constructor AliquotasNominaisService.Create(
  ARepository: IAliquotaNominalRepository;
  ASituacaoTributariaRepo: ISituacaoTributariaRepository
);
begin
  inherited Create;
  if ARepository = nil then
    raise Exception.Create('Repositório de alíquotas nominais não informado.');
  if ASituacaoTributariaRepo = nil then
    raise Exception.Create('Repositório de situações tributárias não informado.');

  FRepository := ARepository;
  FSituacaoTributariaRepo := ASituacaoTributariaRepo;
end;

function AliquotasNominaisService.ResolverAliquotaTributo(
  AVigentes: TObject;
  ATipoTributo: Integer;
  ADataOperacao, ADataAtualRevisao: TDateTime;
  ACodigoUf, ACodigoMun: Integer;
  const AUF: string
): Currency;
var
  lista: AliquotaNominalEtdList;
  tributo: TipoTributoEnum;
  indice: Integer;
  item, vencedor: AliquotaNominalEtd;
  limiteFallback: TDateTime;
begin
  lista := AliquotaNominalEtdList(AVigentes);
  tributo := TipoTributoEnum(ATipoTributo);
  vencedor := nil;

  for indice := 0 to lista.Count - 1 do
  begin
    item := lista[indice];
    if CandidatoAtendeTributo(item, tributo, ADataOperacao, ACodigoUf, ACodigoMun) and
       CandidatoMelhor(item, vencedor) then
      vencedor := item;
  end;

  if vencedor <> nil then
  begin
    if (vencedor.Origem = oanUsuario) and vencedor.PrecisaRevisao(ADataAtualRevisao) then
      raise EValidacaoNegocio.Create(Format(
        'A alíquota nominal de %s%s cadastrada pelo usuário está pendente de revisão. ' +
        'Acesse o cadastro de alíquotas nominais e revise o registro antes de continuar.',
        [DescricaoTipoTributoAliquotaNominal(tributo),
         DescreverEnteRegistro(vencedor, ACodigoUf, ACodigoMun, AUF)]));

    Result := vencedor.Aliquota;
    Exit;
  end;

  if tributo = tbtCBS then
  begin
    limiteFallback := EncodeDate(ANO_LIMITE_FALLBACK_CBS, 12, 31);
    if ADataOperacao <= limiteFallback then
    begin
      Result := ALIQUOTA_NOMINAL_CBS_FALLBACK_VALOR;
      Exit;
    end;
  end
  else if (tributo = tbtIBSUF) or (tributo = tbtIBSMun) then
  begin
    limiteFallback := EncodeDate(ANO_LIMITE_FALLBACK_IBS, 12, 31);
    if ADataOperacao <= limiteFallback then
    begin
      Result := ALIQUOTA_NOMINAL_IBS_FALLBACK_VALOR;
      Exit;
    end;
  end;

  raise EValidacaoNegocio.Create(Format(
    'Não há alíquota nominal vigente cadastrada para %s%s em %s. ' +
    'Cadastre a alíquota nominal antes de continuar.',
    [DescricaoTipoTributoAliquotaNominal(tributo),
     DescreverEnteAusente(tributo, ACodigoUf, ACodigoMun, AUF),
     FormatDateTime('dd/mm/yyyy', ADataOperacao)]));
end;

function AliquotasNominaisService.Obter(
  const AInput: AliquotasNominaisConsultaInput
): AliquotasNominaisInput;
var
  dataOperacao, dataAtualRevisao: TDateTime;
  cst, ufResolvida: string;
  situacao: SituacaoTributariaEtd;
  codigoUf: Integer;
  vigentes: AliquotaNominalEtdList;
  aliquotaCbs, aliquotaIbsUf, aliquotaIbsMun: Currency;
begin
  dataOperacao := AInput.GetFatoGeradorAplicavel();

  if YearOf(dataOperacao) < ANO_INICIO_ALIQUOTA_NOMINAL_ERP then
  begin
    Result := AliquotasNominaisInput.NullInstance();
    Exit;
  end;

  cst := Trim(AInput.Cst);
  if cst = '' then
  begin
    Result := AliquotasNominaisInput.NullInstance();
    Exit;
  end;

  situacao := FSituacaoTributariaRepo.ConsultarSituacaoTributariaPorCodigo(
    cst, tbtCBS, dataOperacao);
  if situacao.IsNull or (not situacao.InGrupoIbsCbs) then
  begin
    Result := AliquotasNominaisInput.NullInstance();
    Exit;
  end;

  ufResolvida := UpperCase(Trim(AInput.UF));
  codigoUf := EstadosService.UfToCodigoIBGE(ufResolvida);
  if (codigoUf <= 0) and (AInput.CodigoMunIbge >= 100000) then
  begin
    ufResolvida := EstadosService.MunicipioIbgeToUF(AInput.CodigoMunIbge);
    codigoUf := EstadosService.UfToCodigoIBGE(ufResolvida);
  end;
  if codigoUf < 0 then
    codigoUf := 0;

  dataAtualRevisao := AInput.GetDataAtualRevisao();
  vigentes := FRepository.ListarVigentesParaCalculo(
    dataOperacao, codigoUf, AInput.CodigoMunIbge);
  try
    aliquotaCbs := ResolverAliquotaTributo(
      vigentes, Ord(tbtCBS), dataOperacao, dataAtualRevisao,
      codigoUf, AInput.CodigoMunIbge, ufResolvida);
    aliquotaIbsUf := ResolverAliquotaTributo(
      vigentes, Ord(tbtIBSUF), dataOperacao, dataAtualRevisao,
      codigoUf, AInput.CodigoMunIbge, ufResolvida);
    aliquotaIbsMun := ResolverAliquotaTributo(
      vigentes, Ord(tbtIBSMun), dataOperacao, dataAtualRevisao,
      codigoUf, AInput.CodigoMunIbge, ufResolvida);
  finally
    vigentes.Free();
  end;

  Result := AliquotasNominaisInput.Create(
    CurrencyNullable.Create(aliquotaCbs),
    CurrencyNullable.Create(aliquotaIbsUf),
    CurrencyNullable.Create(aliquotaIbsMun),
    AliquotasNominaisImpostoSeletivo.Create(
      CurrencyNullable.Create(0),
      CurrencyNullable.Create(0)
    )
  );
end;

end.
