unit RegimeSimplesValidacaoFactoryUnit;

interface

uses
  IEntityValidatorUnit,
  RegimeSimplesEtdUnit;

type
  RegimeSimplesValidacaoFactory = class
  public
    class function Build(const AVigencia: RegimeSimplesEtd): IEntityValidator; static;
  end;

implementation

uses
  EntityValidatorFactoryUnit,
  DateTimeServiceUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesMetadataUnit;

{ RegimeSimplesValidacaoFactory }

class function RegimeSimplesValidacaoFactory.Build(
  const AVigencia: RegimeSimplesEtd): IEntityValidator;
begin
  Result := EntityValidatorFactory.Builder(TRegimeSimplesMetadata.GetMetadata());

  Result.FieldD('InicioVigencia', AVigencia.InicioVigencia).IsRequired();

  if AVigencia.Regime = rasNaoDefinido then
    Result.Add('Regime', 'Informe o regime de apuração do IBS/CBS no Simples Nacional.');

  if not (AVigencia.TpRegimeIbsCbs in [trisNaoInformado..trisPendenteRegimeRegular]) then
    Result.Add('TpRegimeIbsCbs', 'Informe um tipo de regime do IBS/CBS válido (não informado ou de 1 a 4).')
  else if AVigencia.Regime <> rasNaoDefinido then
  begin
    case AVigencia.TpRegimeIbsCbs of
      trisSnRegimeRegular, trisPendenteRegimeRegular:
        if not (AVigencia.Regime in [rasAmbosRegulares, rasCbsNoDASIbsRegular]) then
          Result.Add('TpRegimeIbsCbs',
            'Os tipos de regime do IBS/CBS 1 e 4 exigem o Regime IBS/CBS com valor 2 ou 3.');
      trisPendenteCrt1:
        if AVigencia.Regime <> rasIbsCbsNoDAS then
          Result.Add('TpRegimeIbsCbs',
            'O tipo de regime do IBS/CBS 2 exige o regime de apuração "IBS/CBS no DAS".');
      trisPendenteCrt2:
        if AVigencia.Regime <> rasIbsCbsNoDAS then
          Result.Add('TpRegimeIbsCbs',
            'O tipo de regime do IBS/CBS 3 exige o regime de apuração "IBS/CBS no DAS".');
      trisNaoInformado:
        if AVigencia.Regime in [rasAmbosRegulares, rasCbsNoDASIbsRegular] then
          Result.Add('TpRegimeIbsCbs',
            'Sem tipo de regime do IBS/CBS informado, é exigido quando Regime IBS/CBS igual a 2 ou 3.');
    end;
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
