unit RegimeSimplesValidacaoFactoryUnit;

interface

uses
  IEntityValidatorUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit;

type
  RegimeSimplesValidacaoFactory = class
  public
    class function Build(const AVigencia: RegimeSimplesEtd; ACrt: Integer): IEntityValidator; static;

    // Descrevem a incoerência; o texto vazio indica combinação coerente.
    class function IncoerenciaRegimeComTp(ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
      ARegimeRegularOuSn: RegimeApuracaoSimples): string; static;
    class function IncoerenciaTpComCrt(ACrt: Integer;
      ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples): string; static;
  end;

implementation

uses
  SysUtils,
  EntityValidatorFactoryUnit,
  DateTimeServiceUnit,
  RegimeSimplesMetadataUnit;

const
  // O campo REGIME é da NFS-e e não está na NT 2026.005: valida apenas coerência interna da linha sem depender do CRT.
  // Sem tipo informado, o 2 é o excesso de sublimite (CRT 2): IBS regular e CBS no DAS.
  REGIMES_ACEITOS_POR_TP: array[TipoRegimeIbsCbsSimples] of set of RegimeApuracaoSimples = (
    [rasIbsCbsNoDAS, rasCbsNoDASIbsRegular],
    [rasCbsNoDASIbsRegular, rasAmbosRegulares],
    [rasIbsCbsNoDAS],
    [rasIbsCbsNoDAS],
    [rasCbsNoDASIbsRegular, rasAmbosRegulares]
  );

  // Regra da NT 2026.005, a única que consulta o CRT.
  TIPOS_ACEITOS_POR_CRT: array[1..3] of set of TipoRegimeIbsCbsSimples = (
    [trisNaoInformado, trisSnRegimeRegular],
    [trisNaoInformado, trisSnRegimeRegular],
    [trisPendenteCrt1, trisPendenteCrt2, trisPendenteRegimeRegular]
  );

  MSG_TIPO_REGIME_FORA_DO_DOMINIO = 'Informe um tipo de regime IBS/CBS (NF-e / NFC-e) válido (não informado ou de 1 a 4).';

function TextoTpRegimeIbsCbs(ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples): string;
begin
  if ATpRegimeIbsCbs = trisNaoInformado then
    Result := 'não informado'
  else
    Result := IntToStr(Ord(ATpRegimeIbsCbs));
end;

function TipoRegimeNoDominio(ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples): Boolean;
begin
  Result := ATpRegimeIbsCbs in [trisNaoInformado..trisPendenteRegimeRegular];
end;

function EhInicioSemestre(AData: TDateTime): Boolean;
var
  ano, mes, dia: Word;
begin
  DecodeDate(AData, ano, mes, dia);
  Result := (dia = 1) and ((mes = 1) or (mes = 7));
end;

function EhFimSemestre(AData: TDateTime): Boolean;
var
  ano, mes, dia: Word;
begin
  DecodeDate(AData, ano, mes, dia);
  Result := ((dia = 30) and (mes = 6)) or ((dia = 31) and (mes = 12));
end;

{ RegimeSimplesValidacaoFactory }

class function RegimeSimplesValidacaoFactory.IncoerenciaRegimeComTp(ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
  ARegimeRegularOuSn: RegimeApuracaoSimples): string;
var
  regime: RegimeApuracaoSimples;
  aceitos: string;
begin
  Result := '';

  if not TipoRegimeNoDominio(ATpRegimeIbsCbs) then
  begin
    Result := MSG_TIPO_REGIME_FORA_DO_DOMINIO;
    Exit;
  end;

  if ARegimeRegularOuSn in REGIMES_ACEITOS_POR_TP[ATpRegimeIbsCbs] then
    Exit;

  aceitos := '';

  for regime := rasIbsCbsNoDAS to rasAmbosRegulares do
    if regime in REGIMES_ACEITOS_POR_TP[ATpRegimeIbsCbs] then
    begin
      if aceitos <> '' then
        aceitos := aceitos + ' ou ';

      aceitos := aceitos + '"' + RegimeApuracaoSimplesDescricao(regime) + '"';
    end;

  Result := 'Com o tipo de regime IBS/CBS (NF-e / NFC-e) ' + TextoTpRegimeIbsCbs(ATpRegimeIbsCbs) +
    ', o regime IBS/CBS (NFS-e) deve ser ' + aceitos + '.';
end;

class function RegimeSimplesValidacaoFactory.IncoerenciaTpComCrt(ACrt: Integer;
  ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples): string;
begin
  Result := '';

  if not TipoRegimeNoDominio(ATpRegimeIbsCbs) then
  begin
    Result := MSG_TIPO_REGIME_FORA_DO_DOMINIO;
    Exit;
  end;

  if (ACrt < Low(TIPOS_ACEITOS_POR_CRT)) or (ACrt > High(TIPOS_ACEITOS_POR_CRT)) then
  begin
    Result := 'O CRT ' + IntToStr(ACrt) + ' não admite regime IBS/CBS do Simples Nacional cadastrado.';
    Exit;
  end;

  if ATpRegimeIbsCbs in TIPOS_ACEITOS_POR_CRT[ACrt] then
    Exit;

  if ACrt = 3 then
    Result := 'Para o CRT 3, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser 2, 3 ou 4.'
  else
    Result := 'Para o CRT ' + IntToStr(ACrt) + ', o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser não informado ou 1.';
end;

class function RegimeSimplesValidacaoFactory.Build(const AVigencia: RegimeSimplesEtd;
  ACrt: Integer): IEntityValidator;
var
  incoerencia: string;
begin
  Result := EntityValidatorFactory.Builder(TRegimeSimplesMetadata.GetMetadata());

  Result.FieldD('InicioVigencia', AVigencia.InicioVigencia).IsRequired();

  if (AVigencia.InicioVigencia > 0) and not EhInicioSemestre(AVigencia.InicioVigencia) then
    Result.Add('InicioVigencia', 'O início da vigência deve ser 01/01 ou 01/07.');

  if AVigencia.Regime = rasNaoDefinido then
    Result.Add('Regime', 'Informe o regime IBS/CBS (NFS-e) no Simples Nacional.');

  if not TipoRegimeNoDominio(AVigencia.TpRegimeIbsCbs) then
    Result.Add('TpRegimeIbsCbs', MSG_TIPO_REGIME_FORA_DO_DOMINIO)
  else if AVigencia.Regime <> rasNaoDefinido then
  begin
    incoerencia := IncoerenciaTpComCrt(ACrt, AVigencia.TpRegimeIbsCbs);

    if incoerencia = '' then
      incoerencia := IncoerenciaRegimeComTp(AVigencia.TpRegimeIbsCbs, AVigencia.Regime);

    if incoerencia <> '' then
      Result.Add('TpRegimeIbsCbs', incoerencia);
  end;

  if AVigencia.Id = '' then
  begin
    if AVigencia.FimVigencia.HasValue then
      Result.Add('FimVigencia', 'Não informe o fim da vigência: ele é definido quando uma nova vigência é registrada.');
  end
  else if AVigencia.FimVigencia.HasValue then
  begin
    if not EhFimSemestre(AVigencia.FimVigencia.Value) then
      Result.Add('FimVigencia', 'O fim da vigência deve ser 30/06 ou 31/12.');

    if (AVigencia.InicioVigencia > 0) and
       (Trunc(AVigencia.FimVigencia.Value) < Trunc(AVigencia.InicioVigencia)) then
      Result.Add('FimVigencia', 'O fim da vigência (' + DateService.ParseLocal(AVigencia.FimVigencia.Value) +
        ') não pode ser anterior ao início (' + DateService.ParseLocal(AVigencia.InicioVigencia) + ').');
  end;
end;

end.
