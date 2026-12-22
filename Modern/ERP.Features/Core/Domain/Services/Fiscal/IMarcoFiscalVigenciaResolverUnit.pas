unit IMarcoFiscalVigenciaResolverUnit;

interface

uses
  TipoComunsUnit,
  MarcoFiscalTypesUnit;

type
  IMarcoFiscalVigenciaResolver = interface
    ['{E2A9C4D1-7F3B-4A8E-9C6D-0B1E5A7F3C92}']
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

end.
