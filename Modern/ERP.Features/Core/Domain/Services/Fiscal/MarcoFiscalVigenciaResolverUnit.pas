unit MarcoFiscalVigenciaResolverUnit;

interface

uses
  TipoComunsUnit,
  IMarcoFiscalVigenciaResolverUnit,
  IMarcoFiscalRepositoryUnit,
  MarcoFiscalTypesUnit;

type
  MarcoFiscalVigenciaResolver = class(TInterfacedObject, IMarcoFiscalVigenciaResolver)
  private
    FRepository: IMarcoFiscalRepository;
  public
    constructor Create(ARepository: IMarcoFiscalRepository);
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
  ARepository: IMarcoFiscalRepository
);
begin
  inherited Create;
  FRepository := ARepository;
end;

function MarcoFiscalVigenciaResolver.Resolver(
  const AChave: ChaveMarcoFiscal;
  const AAmbiente: AmbienteExecucao
): TDate;
var
  Marco: MarcoFiscalEtd;
  Padrao: MarcoFiscalPadrao;
begin
  Marco := FRepository.ObterPorChave(AChave.Valor);
  try
    if Assigned(Marco) and Marco.ValidoParaGate then
    begin
      if AAmbiente.Tipo = aeProducao then
        Result := DateOf(Marco.VigenciaProducao)
      else
        Result := DateOf(Marco.VigenciaHomologacao);
      Exit;
    end;

    if MarcoFiscalPadraoRegistry.TentarObter(AChave, Padrao) then
    begin
      if AAmbiente.Tipo = aeProducao then
        Result := DateOf(Padrao.VigenciaProducao)
      else
        Result := DateOf(Padrao.VigenciaHomologacao);
      Exit;
    end;

    raise Exception.CreateFmt(
      'Marco fiscal "%s" não encontrado no banco nem no registro padrão.',
      [AChave.Valor]
    );
  finally
    Marco.Free;
  end;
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
