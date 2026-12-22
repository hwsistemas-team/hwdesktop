unit InicioVigenciaRtcResolverProviderUnit;

interface

uses
  TipoComunsUnit,
  InicioVigenciaRtcUnit,
  IMarcoFiscalVigenciaResolverUnit;

type
  // Entrega à calculadora os inícios do IBS/CBS e do IS lidos do Marco Fiscal por um resolver injetado.
  InicioVigenciaRtcResolverProvider = class(TInterfacedObject, IInicioVigenciaRtcProvider)
  private
    FResolver: IMarcoFiscalVigenciaResolver;
  public
    constructor Create(AResolver: IMarcoFiscalVigenciaResolver);
    function ObterIbsCbs: TDate;
    function ObterImpostoSeletivo: TDate;
  end;

function ResolverInicioVigencia(const AResolver: IMarcoFiscalVigenciaResolver; const AChave: string): TDate;

implementation

uses
  MarcoFiscalTypesUnit,
  MarcoFiscalConstantsUnit;

function ResolverInicioVigencia(const AResolver: IMarcoFiscalVigenciaResolver; const AChave: string): TDate;
begin
  Result := AResolver.Resolver(ChaveMarcoFiscal.Create(AChave), AmbienteExecucao.Producao);
end;

{ InicioVigenciaRtcResolverProvider }

constructor InicioVigenciaRtcResolverProvider.Create(AResolver: IMarcoFiscalVigenciaResolver);
begin
  inherited Create;
  FResolver := AResolver;
end;

function InicioVigenciaRtcResolverProvider.ObterIbsCbs: TDate;
begin
  Result := ResolverInicioVigencia(FResolver, CHAVE_RTC_IBSCBS_VIGENCIA);
end;

function InicioVigenciaRtcResolverProvider.ObterImpostoSeletivo: TDate;
begin
  Result := ResolverInicioVigencia(FResolver, CHAVE_RTC_IS_VIGENCIA);
end;

end.
