unit MarcoFiscalVigenciaResolverUnit;

interface

uses
  TipoComunsUnit,
  IMarcoFiscalVigenciaResolverUnit,
  IMarcoFiscalRepositoryUnit,
  IErrorLoggerUnit,
  MarcoFiscalTypesUnit;

type
  MarcoFiscalVigenciaResolver = class(TInterfacedObject, IMarcoFiscalVigenciaResolver)
  private
    FRepository: IMarcoFiscalRepository;
    FLogger: IErrorLogger;

    function CriarResultado(
      const AFonte: TFonteMarcoFiscal;
      const ADataMarco: TDate;
      const ADataExecucao: TDate;
      const ADiagnostico: string
    ): ResultadoVigenciaFiscal;
  public
    constructor Create(
      ARepository: IMarcoFiscalRepository;
      ALogger: IErrorLogger
    );
    function Resolver(
      const AChave: ChaveMarcoFiscal;
      const AAmbiente: AmbienteExecucao;
      const ADataExecucao: TDate
    ): ResultadoVigenciaFiscal;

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
  ALogger: IErrorLogger
);
begin
  inherited Create;
  FRepository := ARepository;
  FLogger := ALogger;
end;

function MarcoFiscalVigenciaResolver.CriarResultado(
  const AFonte: TFonteMarcoFiscal;
  const ADataMarco: TDate;
  const ADataExecucao: TDate;
  const ADiagnostico: string
): ResultadoVigenciaFiscal;
var
  Ativacao: TAtivacaoMarcoFiscal;
begin
  if DateOf(ADataExecucao) >= DateOf(ADataMarco) then
    Ativacao := amaAtiva
  else
    Ativacao := amaInativaAntesDoMarco;

  Result := ResultadoVigenciaFiscal.Create(
    AFonte, Ativacao, DataVigencia.Create(ADataMarco), ADiagnostico
  );
end;

function MarcoFiscalVigenciaResolver.Resolver(
  const AChave: ChaveMarcoFiscal;
  const AAmbiente: AmbienteExecucao;
  const ADataExecucao: TDate
): ResultadoVigenciaFiscal;
var
  DataMarco: TDate;
  Marco: MarcoFiscalEtd;
  Padrao: MarcoFiscalPadrao;
begin
  if ADataExecucao <= 0 then
    raise Exception.CreateFmt(
      'Data de execução inválida para avaliar o marco fiscal "%s".',
      [AChave.Valor]
    );

  Marco := FRepository.ObterPorChave(AChave.Valor);
  try
    if Assigned(Marco) and Marco.ValidoParaGate then
    begin
      if AAmbiente.Tipo = aeProducao then
        DataMarco := Marco.VigenciaProducao
      else
        DataMarco := Marco.VigenciaHomologacao;

      Result := CriarResultado(
        fmfLocal, DataMarco, ADataExecucao, 'Marco fiscal local.'
      );
      Exit;
    end;

    if MarcoFiscalPadraoRegistry.TentarObter(AChave, Padrao) then
    begin
      if AAmbiente.Tipo = aeProducao then
        DataMarco := Padrao.VigenciaProducao
      else
        DataMarco := Padrao.VigenciaHomologacao;

      Result := CriarResultado(
        fmfPadraoFonte, DataMarco, ADataExecucao, 'Padrao de fonte do marco fiscal.'
      );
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
var
  Resultado: ResultadoVigenciaFiscal;
begin
  Resultado := Resolver(AChave, AAmbiente, ADataExecucao);
  Result := Resultado.Ativa;
end;

end.
