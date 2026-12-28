unit AliquotasNominaisServiceUnit;

interface

uses
  Classes, SysUtils, AliquotasNominaisInputUnit, TipoComunsUnit;

type
  // Servico temporario para retornar aliquotas nominais
  AliquotasNominaisService = class
  public
    class function Obter(AData: TDate): AliquotasNominaisInput;
  end;

implementation

uses
  DateUtils, CurrencyNullableUnit, AliquotasNominaisImpostoSeletivoUnit, InicioVigenciaRtcUnit;

const
  ALIQUOTA_CBS_TESTE = 10.40;
  ALIQUOTA_CBS_2027 = 10.40;
  ALIQUOTA_IBS_2027 = 0.05;

{ AliquotasNominaisService }

class function AliquotasNominaisService.Obter(AData: TDate): AliquotasNominaisInput;
var
  AliquotaCbs: Currency;
begin
  if YearOf(AData) <> 2027 then
  begin
    Result := AliquotasNominaisInput.NullInstance();
    Exit;
  end;

  // Até o início do IBS/CBS (Marco Fiscal) a CBS mantém a alíquota de teste de 2026; o IBS segue a NT 2025.002.
  if InicioVigenciaRtc.AntesDoInicioIbsCbs(AData) then
    AliquotaCbs := ALIQUOTA_CBS_TESTE
  else
    AliquotaCbs := ALIQUOTA_CBS_2027;

  Result := AliquotasNominaisInput.Create(
    {Cbs} CurrencyNullable.Create(AliquotaCbs),
    {IbsEstadual} CurrencyNullable.Create(ALIQUOTA_IBS_2027),
    {IbsMunicipal} CurrencyNullable.Create(ALIQUOTA_IBS_2027),
    {ImpostoSeletivo} AliquotasNominaisImpostoSeletivo.Create(CurrencyNullable.Create(0), CurrencyNullable.Create(0))
  );
end;

end.