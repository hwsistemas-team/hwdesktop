unit MarcoFiscalTypesUnit;

interface

uses
  SysUtils,
  TipoComunsUnit,
  MarcoFiscalConstantsUnit;

type
  TAmbienteExecucao = (aeProducao, aeHomologacao);

  AmbienteExecucao = record
  private
    FTipo: TAmbienteExecucao;
  public
    class function Producao: AmbienteExecucao; static;
    class function Homologacao: AmbienteExecucao; static;
    class function DeProducao(AEmProducao: Boolean): AmbienteExecucao; static;

    property Tipo: TAmbienteExecucao read FTipo;
  end;

  ChaveMarcoFiscal = record
  private
    FValor: string;
  public
    class function Create(const AValor: string): ChaveMarcoFiscal; static;
    function IsEmpty: Boolean;
    property Valor: string read FValor;
  end;

  RelogioLogico = record
  private
    FValor: SmallInt;
  public
    class function Create(const AValor: Integer): RelogioLogico; static;
    property Valor: SmallInt read FValor;
  end;

  TResultadoSalvarMarcoFiscal = record
  private
    FAplicado: Boolean;
    FRelogioEfetivo: SmallInt;
    FRelogioAnterior: SmallInt;
    FVigenciaProducaoAnterior: TDate;
    FVigenciaHomologacaoAnterior: TDate;
    FMotivoIgnorado: string;
  public
    class function Aplicada(
      const ARelogioEfetivo: SmallInt;
      const ARelogioAnterior: SmallInt;
      const AVigenciaProducaoAnterior: TDate;
      const AVigenciaHomologacaoAnterior: TDate
    ): TResultadoSalvarMarcoFiscal; static;

    class function Ignorada(
      const ARelogioEfetivo: SmallInt;
      const ARelogioAnterior: SmallInt;
      const AVigenciaProducaoAnterior: TDate;
      const AVigenciaHomologacaoAnterior: TDate;
      const AMotivo: string
    ): TResultadoSalvarMarcoFiscal; static;

    property Aplicado: Boolean read FAplicado;
    property RelogioEfetivo: SmallInt read FRelogioEfetivo;
    property RelogioAnterior: SmallInt read FRelogioAnterior;
    property VigenciaProducaoAnterior: TDate read FVigenciaProducaoAnterior;
    property VigenciaHomologacaoAnterior: TDate read FVigenciaHomologacaoAnterior;
    property MotivoIgnorado: string read FMotivoIgnorado;
  end;

implementation

{ AmbienteExecucao }

class function AmbienteExecucao.Producao: AmbienteExecucao;
begin
  Result.FTipo := aeProducao;
end;

class function AmbienteExecucao.Homologacao: AmbienteExecucao;
begin
  Result.FTipo := aeHomologacao;
end;

class function AmbienteExecucao.DeProducao(AEmProducao: Boolean): AmbienteExecucao;
begin
  if AEmProducao then
    Result := AmbienteExecucao.Producao
  else
    Result := AmbienteExecucao.Homologacao;
end;

{ ChaveMarcoFiscal }

class function ChaveMarcoFiscal.Create(const AValor: string): ChaveMarcoFiscal;
begin
  Result.FValor := Trim(AValor);
end;

function ChaveMarcoFiscal.IsEmpty: Boolean;
begin
  Result := FValor = '';
end;

{ RelogioLogico }

class function RelogioLogico.Create(const AValor: Integer): RelogioLogico;
begin
  if (AValor < MARCO_FISCAL_RELOGIO_MIN) or (AValor > MARCO_FISCAL_RELOGIO_MAX) then
    raise ERangeError.CreateFmt(
      'Relogio logico fora da faixa %d..%d: %d',
      [MARCO_FISCAL_RELOGIO_MIN, MARCO_FISCAL_RELOGIO_MAX, AValor]
    );

  Result.FValor := SmallInt(AValor);
end;

{ TResultadoSalvarMarcoFiscal }

class function TResultadoSalvarMarcoFiscal.Aplicada(
  const ARelogioEfetivo: SmallInt;
  const ARelogioAnterior: SmallInt;
  const AVigenciaProducaoAnterior: TDate;
  const AVigenciaHomologacaoAnterior: TDate
): TResultadoSalvarMarcoFiscal;
begin
  Result.FAplicado := True;
  Result.FRelogioEfetivo := ARelogioEfetivo;
  Result.FRelogioAnterior := ARelogioAnterior;
  Result.FVigenciaProducaoAnterior := AVigenciaProducaoAnterior;
  Result.FVigenciaHomologacaoAnterior := AVigenciaHomologacaoAnterior;
  Result.FMotivoIgnorado := '';
end;

class function TResultadoSalvarMarcoFiscal.Ignorada(
  const ARelogioEfetivo: SmallInt;
  const ARelogioAnterior: SmallInt;
  const AVigenciaProducaoAnterior: TDate;
  const AVigenciaHomologacaoAnterior: TDate;
  const AMotivo: string
): TResultadoSalvarMarcoFiscal;
begin
  Result.FAplicado := False;
  Result.FRelogioEfetivo := ARelogioEfetivo;
  Result.FRelogioAnterior := ARelogioAnterior;
  Result.FVigenciaProducaoAnterior := AVigenciaProducaoAnterior;
  Result.FVigenciaHomologacaoAnterior := AVigenciaHomologacaoAnterior;
  Result.FMotivoIgnorado := AMotivo;
end;

end.
