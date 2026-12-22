unit InicioVigenciaRtcMarcoFiscalProviderUnit;

interface

uses
  TipoComunsUnit, InicioVigenciaRtcUnit;

type
  InicioVigenciaRtcMarcoFiscalProvider = class(TInterfacedObject, IInicioVigenciaRtcProvider)
  private
    function Resolver(const AChave: string): TDate;
  public
    function ObterIbsCbs: TDate;
    function ObterImpostoSeletivo: TDate;
  end;

implementation

uses
  MarcoFiscalConstantsUnit,
  IMarcoFiscalVigenciaResolverUnit,
  MarcoFiscalVigenciaResolverUnit,
  InicioVigenciaRtcResolverProviderUnit,
  ErpFeaturesRepoContainerUnit;

function InicioVigenciaRtcMarcoFiscalProvider.Resolver(const AChave: string): TDate;
var
  VigenciaResolver: IMarcoFiscalVigenciaResolver;
begin
  VigenciaResolver := MarcoFiscalVigenciaResolver.Create(
    ErpFeaturesRepoContainer.GetInstance().MarcoFiscalRepo,
    ErpFeaturesRepoContainer.GetInstance().MarcoFiscalCache
  );

  Result := ResolverInicioVigencia(VigenciaResolver, AChave);
end;

function InicioVigenciaRtcMarcoFiscalProvider.ObterIbsCbs: TDate;
begin
  Result := Resolver(CHAVE_RTC_IBSCBS_VIGENCIA);
end;

function InicioVigenciaRtcMarcoFiscalProvider.ObterImpostoSeletivo: TDate;
begin
  Result := Resolver(CHAVE_RTC_IS_VIGENCIA);
end;

end.
