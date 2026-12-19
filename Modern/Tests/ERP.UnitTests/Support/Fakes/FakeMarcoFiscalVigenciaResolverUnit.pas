unit FakeMarcoFiscalVigenciaResolverUnit;

interface

uses
  IMarcoFiscalVigenciaResolverUnit,
  MarcoFiscalTypesUnit;

type
  TFakeMarcoFiscalVigenciaResolver = class(TInterfacedObject,
    IMarcoFiscalVigenciaResolver)
  private
    FAtiva: Boolean;
    FDataMarco: TDate;
    FChamadas: Integer;
    FUltimaChave: string;
    FUltimoAmbiente: AmbienteExecucao;
    FUltimaData: TDate;

    function GetUltimaData: TDate;
  public
    constructor Create;

    procedure ConfigurarDataMarco(const ADataMarco: TDate);
    procedure ConfigurarAtivacao(const AAtiva: Boolean);

    function Resolver(
      const AChave: ChaveMarcoFiscal;
      const AAmbiente: AmbienteExecucao
    ): TDate;

    function EstaAtiva(
      const AChave: ChaveMarcoFiscal;
      const AAmbiente: AmbienteExecucao;
      const ADataExecucao: TDate
    ): Boolean;

    property Chamadas: Integer read FChamadas;
    property UltimaChave: string read FUltimaChave;
    property UltimoAmbiente: AmbienteExecucao read FUltimoAmbiente;
    property UltimaData: TDate read GetUltimaData;
  end;

implementation

uses
  SysUtils;

constructor TFakeMarcoFiscalVigenciaResolver.Create;
begin
  inherited Create;
  FAtiva := True;
  FDataMarco := EncodeDate(2026, 11, 28);
end;

function TFakeMarcoFiscalVigenciaResolver.GetUltimaData: TDate;
begin
  Result := FUltimaData;
end;

procedure TFakeMarcoFiscalVigenciaResolver.ConfigurarDataMarco(
  const ADataMarco: TDate);
begin
  FDataMarco := ADataMarco;
end;

procedure TFakeMarcoFiscalVigenciaResolver.ConfigurarAtivacao(
  const AAtiva: Boolean);
begin
  FAtiva := AAtiva;
end;

function TFakeMarcoFiscalVigenciaResolver.Resolver(
  const AChave: ChaveMarcoFiscal;
  const AAmbiente: AmbienteExecucao
): TDate;
begin
  Inc(FChamadas);
  FUltimaChave := AChave.Valor;
  FUltimoAmbiente := AAmbiente;
  Result := FDataMarco;
end;

function TFakeMarcoFiscalVigenciaResolver.EstaAtiva(
  const AChave: ChaveMarcoFiscal;
  const AAmbiente: AmbienteExecucao;
  const ADataExecucao: TDate
): Boolean;
begin
  Inc(FChamadas);
  FUltimaChave := AChave.Valor;
  FUltimoAmbiente := AAmbiente;
  FUltimaData := ADataExecucao;
  Result := FAtiva;
end;

end.
