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

    // Descrevem a incoerência com a tabela da NT 2026.005; o texto vazio indica combinação coerente.
    class function IncoerenciaSemCrt(ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
      ARegimeRegularOuSn: RegimeApuracaoSimples): string; static;
    class function IncoerenciaComCrt(ACrt: Integer; ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
      ARegimeRegularOuSn: RegimeApuracaoSimples): string; static;
  end;

implementation

uses
  SysUtils,
  EntityValidatorFactoryUnit,
  DateTimeServiceUnit,
  RegimeSimplesMetadataUnit;

const
  // Tabela da NT 2026.005: o regimeRegularOuSN de cada CRT (linha) com cada tpRegimeIBSCBS (coluna).
  // rasNaoDefinido marca a combinação que a NT não prevê.
  REGIME_REGULAR_OU_SN: array[1..3, TipoRegimeIbsCbsSimples] of RegimeApuracaoSimples = (
    // não informado        1                  2               3                      4
    (rasIbsCbsNoDAS,        rasAmbosRegulares, rasNaoDefinido, rasNaoDefinido,        rasNaoDefinido),
    (rasCbsNoDASIbsRegular, rasAmbosRegulares, rasNaoDefinido, rasNaoDefinido,        rasNaoDefinido),
    (rasNaoDefinido,        rasNaoDefinido,    rasIbsCbsNoDAS, rasCbsNoDASIbsRegular, rasAmbosRegulares)
  );

  MSG_TIPO_REGIME_FORA_DO_DOMINIO = 'Informe um tipo de regime do IBS/CBS válido (não informado ou de 1 a 4).';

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

{ RegimeSimplesValidacaoFactory }

class function RegimeSimplesValidacaoFactory.IncoerenciaSemCrt(ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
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

  aceitos := '';

  for regime := rasIbsCbsNoDAS to rasAmbosRegulares do
    if (REGIME_REGULAR_OU_SN[1, ATpRegimeIbsCbs] = regime) or
       (REGIME_REGULAR_OU_SN[2, ATpRegimeIbsCbs] = regime) or
       (REGIME_REGULAR_OU_SN[3, ATpRegimeIbsCbs] = regime) then
    begin
      if regime = ARegimeRegularOuSn then
        Exit;

      if aceitos <> '' then
        aceitos := aceitos + ' ou ';

      aceitos := aceitos + '"' + RegimeApuracaoSimplesDescricao(regime) + '"';
    end;

  Result := 'Com tpRegimeIBSCBS ' + TextoTpRegimeIbsCbs(ATpRegimeIbsCbs) +
    ', o regimeRegularOuSN deve ser ' + aceitos + '.';
end;

class function RegimeSimplesValidacaoFactory.IncoerenciaComCrt(ACrt: Integer;
  ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples; ARegimeRegularOuSn: RegimeApuracaoSimples): string;
var
  previsto: RegimeApuracaoSimples;
begin
  Result := '';

  if not TipoRegimeNoDominio(ATpRegimeIbsCbs) then
  begin
    Result := MSG_TIPO_REGIME_FORA_DO_DOMINIO;
    Exit;
  end;

  if (ACrt < Low(REGIME_REGULAR_OU_SN)) or (ACrt > High(REGIME_REGULAR_OU_SN)) then
  begin
    Result := 'O CRT ' + IntToStr(ACrt) + ' não admite regime IBS/CBS do Simples Nacional cadastrado.';
    Exit;
  end;

  previsto := REGIME_REGULAR_OU_SN[ACrt, ATpRegimeIbsCbs];

  if previsto = rasNaoDefinido then
  begin
    if ACrt = 3 then
      Result := 'Para o CRT 3, o tpRegimeIBSCBS deve ser 2, 3 ou 4.'
    else
      Result := 'Para o CRT ' + IntToStr(ACrt) + ', o tpRegimeIBSCBS deve ser não informado ou 1.';
  end
  else if ARegimeRegularOuSn <> previsto then
    Result := 'Para o CRT ' + IntToStr(ACrt) + ' com tpRegimeIBSCBS ' + TextoTpRegimeIbsCbs(ATpRegimeIbsCbs) +
      ', o regimeRegularOuSN deve ser "' + RegimeApuracaoSimplesDescricao(previsto) + '".';
end;

class function RegimeSimplesValidacaoFactory.Build(const AVigencia: RegimeSimplesEtd;
  ACrt: Integer): IEntityValidator;
var
  incoerencia: string;
begin
  Result := EntityValidatorFactory.Builder(TRegimeSimplesMetadata.GetMetadata());

  Result.FieldD('InicioVigencia', AVigencia.InicioVigencia).IsRequired();

  if AVigencia.Regime = rasNaoDefinido then
    Result.Add('Regime', 'Informe o regime de apuração do IBS/CBS no Simples Nacional.');

  if not TipoRegimeNoDominio(AVigencia.TpRegimeIbsCbs) then
    Result.Add('TpRegimeIbsCbs', MSG_TIPO_REGIME_FORA_DO_DOMINIO)
  else if AVigencia.Regime <> rasNaoDefinido then
  begin
    incoerencia := IncoerenciaComCrt(ACrt, AVigencia.TpRegimeIbsCbs, AVigencia.Regime);

    if incoerencia <> '' then
      Result.Add('TpRegimeIbsCbs', incoerencia);
  end;

  if AVigencia.Id = '' then
  begin
    if AVigencia.FimVigencia.HasValue then
      Result.Add('FimVigencia', 'Não informe o fim da vigência: ele é definido quando uma nova vigência é registrada.');
  end
  else if (AVigencia.InicioVigencia > 0) and AVigencia.FimVigencia.HasValue then
  begin
    if Trunc(AVigencia.FimVigencia.Value) < Trunc(AVigencia.InicioVigencia) then
      Result.Add('FimVigencia', 'O fim da vigência (' + DateService.ParseLocal(AVigencia.FimVigencia.Value) +
        ') não pode ser anterior ao início (' + DateService.ParseLocal(AVigencia.InicioVigencia) + ').');
  end;
end;

end.
