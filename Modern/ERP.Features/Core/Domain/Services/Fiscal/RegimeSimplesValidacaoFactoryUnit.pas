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
    Result.Add('Regime', 'Informe o regime de apuração do IBS e da CBS no Simples Nacional.');

  if not (AVigencia.TpRegimeIbsCbs in [trisNaoInformado..trisPendenteRegimeRegular]) then
    Result.Add('TpRegimeIbsCbs', 'Informe um tipo de regime do IBS/CBS válido (não informado ou de 1 a 4).')
  else if AVigencia.Regime <> rasNaoDefinido then
  begin
    case AVigencia.TpRegimeIbsCbs of
      trisSnRegimeRegular, trisPendenteRegimeRegular:
        if AVigencia.Regime <> rasAmbosRegulares then
          Result.Add('TpRegimeIbsCbs',
            'Os tipos de regime do IBS/CBS 1 e 4 exigem o regime de apuração "IBS e CBS no regime regular".');
      trisPendenteCrt1:
        if AVigencia.Regime <> rasIbsCbsNoDAS then
          Result.Add('TpRegimeIbsCbs',
            'O tipo de regime do IBS/CBS 2 exige o regime de apuração "IBS e CBS no DAS".');
      trisPendenteCrt2:
        if AVigencia.Regime <> rasCbsNoDASIbsRegular then
          Result.Add('TpRegimeIbsCbs',
            'O tipo de regime do IBS/CBS 3 exige o regime de apuração "IBS regular e CBS no DAS".');
      trisNaoInformado:
        if AVigencia.Regime = rasAmbosRegulares then
          Result.Add('TpRegimeIbsCbs',
            'Sem tipo de regime do IBS/CBS informado, o regime de apuração deve ser "IBS e CBS no DAS" ou "IBS regular e CBS no DAS".');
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
