unit FakeDecisaoCortePisCofinsServiceUnit;

interface

uses
  SysUtils,
  MarcoFiscalTypesUnit,
  DecisaoCortePisCofinsTypesUnit,
  IDecisaoCortePisCofinsServiceUnit;

type
  TFakeDecisaoCortePisCofinsService = class(TInterfacedObject, IDecisaoCortePisCofinsService)
  private
    FResultado: DecisaoCortePisCofins;
    FChamadas: Integer;
    FUltimaDataFatoGerador: TDate;
    FUltimaOrigemData: string;
    FUltimaDataIndicio: TDate;
    FPrimeiraDataFatoGerador: TDate;
    FPrimeiraOrigemData: string;
    FPrimeiraDataIndicio: TDate;
    FOrigensConfiguradas: array of string;
    FResultadosPorOrigem: array of DecisaoCortePisCofins;
    FDelegado: IDecisaoCortePisCofinsService;
  public
    constructor Create;

    procedure ConfigurarResultado(const AResultado: DecisaoCortePisCofins);
    procedure ConfigurarSituacao(
      const ASituacao: TSituacaoCortePisCofins;
      const AFonte: TFonteMarcoFiscal = fmfPadraoFonte;
      const ADataMarco: TDate = 0
    );
    procedure ConfigurarResultadoPorOrigem(
      const AOrigemData: string; const AResultado: DecisaoCortePisCofins
    );
    procedure ConfigurarSituacaoPorOrigem(
      const AOrigemData: string;
      const ASituacao: TSituacaoCortePisCofins;
      const AFonte: TFonteMarcoFiscal = fmfPadraoFonte;
      const ADataMarco: TDate = 0
    );
    procedure ConfigurarDelegado(const ADelegado: IDecisaoCortePisCofinsService);

    function Decidir(
      const ADataFatoGerador: TDate;
      const AOrigemData: string;
      const ADataIndicio: TDate
    ): DecisaoCortePisCofins;

    property Chamadas: Integer read FChamadas;
    property UltimaDataFatoGerador: TDate read FUltimaDataFatoGerador;
    property UltimaOrigemData: string read FUltimaOrigemData;
    property UltimaDataIndicio: TDate read FUltimaDataIndicio;
    property PrimeiraDataFatoGerador: TDate read FPrimeiraDataFatoGerador;
    property PrimeiraOrigemData: string read FPrimeiraOrigemData;
    property PrimeiraDataIndicio: TDate read FPrimeiraDataIndicio;
  end;

implementation

function CriarResultado(
  const ASituacao: TSituacaoCortePisCofins;
  const AFonte: TFonteMarcoFiscal;
  const ADataMarco: TDate
): DecisaoCortePisCofins;
var
  DataMarco: DataVigencia;
begin
  if ADataMarco > 0 then
    DataMarco := DataVigencia.Create(ADataMarco)
  else
    DataMarco := DataVigencia.NullInstance;

  Result := DecisaoCortePisCofins.Create(
    ASituacao, 0, '', AFonte, DataMarco, 'fake'
  );
end;

constructor TFakeDecisaoCortePisCofinsService.Create;
begin
  inherited Create;
  ConfigurarSituacao(scpAplica);
end;

procedure TFakeDecisaoCortePisCofinsService.ConfigurarResultado(
  const AResultado: DecisaoCortePisCofins);
begin
  FResultado := AResultado;
end;

procedure TFakeDecisaoCortePisCofinsService.ConfigurarSituacao(
  const ASituacao: TSituacaoCortePisCofins;
  const AFonte: TFonteMarcoFiscal;
  const ADataMarco: TDate
);
begin
  ConfigurarResultado(CriarResultado(ASituacao, AFonte, ADataMarco));
end;

procedure TFakeDecisaoCortePisCofinsService.ConfigurarResultadoPorOrigem(
  const AOrigemData: string; const AResultado: DecisaoCortePisCofins);
var
  I, N: Integer;
begin
  for I := 0 to High(FOrigensConfiguradas) do
    if FOrigensConfiguradas[I] = AOrigemData then
    begin
      FResultadosPorOrigem[I] := AResultado;
      Exit;
    end;

  N := Length(FOrigensConfiguradas);
  SetLength(FOrigensConfiguradas, N + 1);
  SetLength(FResultadosPorOrigem, N + 1);
  FOrigensConfiguradas[N] := AOrigemData;
  FResultadosPorOrigem[N] := AResultado;
end;

procedure TFakeDecisaoCortePisCofinsService.ConfigurarSituacaoPorOrigem(
  const AOrigemData: string;
  const ASituacao: TSituacaoCortePisCofins;
  const AFonte: TFonteMarcoFiscal;
  const ADataMarco: TDate
);
begin
  ConfigurarResultadoPorOrigem(AOrigemData, CriarResultado(ASituacao, AFonte, ADataMarco));
end;

procedure TFakeDecisaoCortePisCofinsService.ConfigurarDelegado(
  const ADelegado: IDecisaoCortePisCofinsService);
begin
  FDelegado := ADelegado;
end;

function TFakeDecisaoCortePisCofinsService.Decidir(
  const ADataFatoGerador: TDate;
  const AOrigemData: string;
  const ADataIndicio: TDate
): DecisaoCortePisCofins;
var
  I: Integer;
begin
  Inc(FChamadas);
  if FChamadas = 1 then
  begin
    FPrimeiraDataFatoGerador := ADataFatoGerador;
    FPrimeiraOrigemData := AOrigemData;
    FPrimeiraDataIndicio := ADataIndicio;
  end;
  FUltimaDataFatoGerador := ADataFatoGerador;
  FUltimaOrigemData := AOrigemData;
  FUltimaDataIndicio := ADataIndicio;

  for I := 0 to High(FOrigensConfiguradas) do
    if FOrigensConfiguradas[I] = AOrigemData then
    begin
      Result := FResultadosPorOrigem[I];
      Exit;
    end;

  if FDelegado <> nil then
  begin
    Result := FDelegado.Decidir(ADataFatoGerador, AOrigemData, ADataIndicio);
    Exit;
  end;

  Result := FResultado;
end;

end.
