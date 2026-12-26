unit MarcoFiscalPadraoRegistryUnit;

interface

uses
  TipoComunsUnit,
  MarcoFiscalTypesUnit;

type
  MarcoFiscalPadrao = record
    Chave: string;
    VigenciaProducao: TDate;
    VigenciaHomologacao: TDate;
  end;

  MarcoFiscalPadraoRegistry = class
  public
    class function TentarObter(
      const AChave: ChaveMarcoFiscal;
      var APadrao: MarcoFiscalPadrao
    ): Boolean; static;
  end;

implementation

uses
  SysUtils,
  MarcoFiscalConstantsUnit;

class function MarcoFiscalPadraoRegistry.TentarObter(
  const AChave: ChaveMarcoFiscal;
  var APadrao: MarcoFiscalPadrao
): Boolean;
begin
  APadrao.Chave := '';
  APadrao.VigenciaProducao := 0;
  APadrao.VigenciaHomologacao := 0;
  Result := False;

  if AChave.IsEmpty then
    Exit;

  if AChave.Valor = CHAVE_NFSE_NT009_CINDOP then
  begin
    APadrao.Chave := CHAVE_NFSE_NT009_CINDOP;
    APadrao.VigenciaProducao := EncodeDate(2026, 12, 7);
    APadrao.VigenciaHomologacao := EncodeDate(2026, 11, 28);
  end
  else if AChave.Valor = CHAVE_NFE_NT2026005_SN then
  begin
    APadrao.Chave := CHAVE_NFE_NT2026005_SN;
    APadrao.VigenciaProducao := EncodeDate(2027, 1, 1);
    APadrao.VigenciaHomologacao := EncodeDate(2026, 12, 1);
  end
  else if AChave.Valor = CHAVE_PISCOFINS_EXTINCAO_CORTE then
  begin
    APadrao.Chave := CHAVE_PISCOFINS_EXTINCAO_CORTE;
    APadrao.VigenciaProducao := EncodeDate(2027, 3, 1);
    APadrao.VigenciaHomologacao := EncodeDate(2027, 3, 1);
  end
  else if AChave.Valor = CHAVE_RTC_IBSCBS_VIGENCIA then
  begin
    APadrao.Chave := CHAVE_RTC_IBSCBS_VIGENCIA;
    APadrao.VigenciaProducao := EncodeDate(2027, 3, 1);
    APadrao.VigenciaHomologacao := EncodeDate(2027, 3, 1);
  end
  else if AChave.Valor = CHAVE_RTC_IS_VIGENCIA then
  begin
    APadrao.Chave := CHAVE_RTC_IS_VIGENCIA;
    APadrao.VigenciaProducao := EncodeDate(2027, 3, 1);
    APadrao.VigenciaHomologacao := EncodeDate(2027, 3, 1);
  end;

  Result := (APadrao.Chave <> '') and (APadrao.VigenciaProducao > 0)
    and (APadrao.VigenciaHomologacao > 0);
end;

end.
