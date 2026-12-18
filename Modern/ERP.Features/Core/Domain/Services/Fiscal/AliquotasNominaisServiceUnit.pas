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
  DateUtils, CurrencyNullableUnit, AliquotasNominaisImpostoSeletivoUnit;

{ AliquotasNominaisService }

class function AliquotasNominaisService.Obter(AData: TDate): AliquotasNominaisInput;
begin
  if YearOf(AData) = 2027 then
    Result := AliquotasNominaisInput.Create(
      {Cbs} CurrencyNullable.Create(10.40),
      {IbsEstadual} CurrencyNullable.Create(0.05),
      {IbsMunicipal} CurrencyNullable.Create(0.05),
      {ImpostoSeletivo} AliquotasNominaisImpostoSeletivo.Create(CurrencyNullable.Create(0), CurrencyNullable.Create(0))
    )
  else
    Result := AliquotasNominaisInput.NullInstance();
end;

end.