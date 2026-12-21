unit MarcoFiscalVigenciaResolverUnit;

interface

uses
  TipoComunsUnit,
  IMarcoFiscalVigenciaResolverUnit,
  IMarcoFiscalRepositoryUnit,
  IMarcoFiscalCacheUnit,
  MarcoFiscalTypesUnit;

type
  MarcoFiscalVigenciaResolver = class(TInterfacedObject, IMarcoFiscalVigenciaResolver)
  private
    FRepository: IMarcoFiscalRepository;
    FCache: IMarcoFiscalCache;

    function CarregarVigencias(const AChave: ChaveMarcoFiscal): TVigenciasMarcoFiscal;
  public
    constructor Create(ARepository: IMarcoFiscalRepository;
      ACache: IMarcoFiscalCache);
    function Resolver(
      const AChave: ChaveMarcoFiscal;
      const AAmbiente: AmbienteExecucao
    ): TDate;

    function EstaAtiva(
      const AChave: ChaveMarcoFiscal;
      const AAmbiente: AmbienteExecucao;
      const ADataExecucao: TDate
    ): Boolean;
  end;

implementation

uses
  SysUtils,
  DateUtils,
  MarcoFiscalEtdUnit,
  MarcoFiscalPadraoRegistryUnit;

constructor MarcoFiscalVigenciaResolver.Create(
  ARepository: IMarcoFiscalRepository;
  ACache: IMarcoFiscalCache
);
begin
  inherited Create;
  FRepository := ARepository;
  FCache := ACache;
end;

function MarcoFiscalVigenciaResolver.CarregarVigencias(
  const AChave: ChaveMarcoFiscal
): TVigenciasMarcoFiscal;
var
  Marco: MarcoFiscalEtd;
  Padrao: MarcoFiscalPadrao;
begin
  Marco := FRepository.ObterPorChave(AChave.Valor);
  try
    if Assigned(Marco) and Marco.ValidoParaGate then
    begin
      Result.Producao := Marco.VigenciaProducao;
      Result.Homologacao := Marco.VigenciaHomologacao;
      Exit;
    end;
  finally
    Marco.Free;
  end;

  if not MarcoFiscalPadraoRegistry.TentarObter(AChave, Padrao) then
    raise Exception.CreateFmt(
      'Marco fiscal "%s" não encontrado no banco nem no registro padrão.',
      [AChave.Valor]
    );

  Result.Producao := Padrao.VigenciaProducao;
  Result.Homologacao := Padrao.VigenciaHomologacao;
end;

function MarcoFiscalVigenciaResolver.Resolver(
  const AChave: ChaveMarcoFiscal;
  const AAmbiente: AmbienteExecucao
): TDate;
var
  Vigencias: TVigenciasMarcoFiscal;
begin
  if not FCache.TentarObter(AChave.Valor, Vigencias) then
  begin
    Vigencias := CarregarVigencias(AChave);
    FCache.Guardar(AChave.Valor, Vigencias);
  end;

  if AAmbiente.Tipo = aeProducao then
    Result := DateOf(Vigencias.Producao)
  else
    Result := DateOf(Vigencias.Homologacao);
end;

function MarcoFiscalVigenciaResolver.EstaAtiva(
  const AChave: ChaveMarcoFiscal;
  const AAmbiente: AmbienteExecucao;
  const ADataExecucao: TDate
): Boolean;
begin
  if ADataExecucao <= 0 then
    raise Exception.CreateFmt(
      'Data de execução inválida para avaliar o marco fiscal "%s".',
      [AChave.Valor]
    );

  Result := DateOf(ADataExecucao) >= Resolver(AChave, AAmbiente);
end;

end.
