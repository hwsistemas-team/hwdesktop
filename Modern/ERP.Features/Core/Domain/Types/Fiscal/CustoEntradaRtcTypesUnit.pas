unit CustoEntradaRtcTypesUnit;

interface

uses
  SysUtils,
  TipoComunsUnit;

type
  ModoApuracaoTributo = (matRegular, matSemCredito);

  ApuracaoAdquirente = record
    Ibs: ModoApuracaoTributo;
    Cbs: ModoApuracaoTributo;
  end;

  EntradaCustoRtc = record
    DataCompetencia: TDateTime;
    Quantidade: Double;
    Apuracao: ApuracaoAdquirente;
    CreditoRegularPermitido: Boolean;
    CreditoMonofasicoPermitido: Boolean;
    VIbs: Double;
    VCbs: Double;
    VIbsSn: Double;
    VCbsSn: Double;
    VIbsMono: Double;
    VCbsMono: Double;
    VIs: Double;
    DespesasAduaneiras: Double;
    Iof: Double;
    class function Nova: EntradaCustoRtc; static;
  end;

  ResultadoCustoRtc = record
  private
    FAcrescimoRtc: Currency;
    FCreditoRtc: Currency;
    FAjusteImportacao: Currency;
  public
    class function Create(const AAcrescimoRtc, ACreditoRtc,
      AAjusteImportacao: Currency): ResultadoCustoRtc; static;
    property AcrescimoRtc: Currency read FAcrescimoRtc;
    property CreditoRtc: Currency read FCreditoRtc;
    property AjusteImportacao: Currency read FAjusteImportacao;
  end;

function InicioCustoRtcEntradas: TDate;

implementation

uses
  InicioVigenciaRtcUnit;

function InicioCustoRtcEntradas: TDate;
begin
  Result := InicioVigenciaRtc.DataIbsCbs;
end;

class function EntradaCustoRtc.Nova: EntradaCustoRtc;
begin
  Result.DataCompetencia := 0;
  Result.Quantidade := 0;
  Result.Apuracao.Ibs := matRegular;
  Result.Apuracao.Cbs := matRegular;
  Result.CreditoRegularPermitido := True;
  Result.CreditoMonofasicoPermitido := False;
  Result.VIbs := 0;
  Result.VCbs := 0;
  Result.VIbsSn := 0;
  Result.VCbsSn := 0;
  Result.VIbsMono := 0;
  Result.VCbsMono := 0;
  Result.VIs := 0;
  Result.DespesasAduaneiras := 0;
  Result.Iof := 0;
end;

class function ResultadoCustoRtc.Create(const AAcrescimoRtc, ACreditoRtc,
  AAjusteImportacao: Currency): ResultadoCustoRtc;
begin
  Result.FAcrescimoRtc := AAcrescimoRtc;
  Result.FCreditoRtc := ACreditoRtc;
  Result.FAjusteImportacao := AAjusteImportacao;
end;

end.
