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
  public
    constructor Create;

    procedure ConfigurarResultado(const AResultado: DecisaoCortePisCofins);
    procedure ConfigurarSituacao(
      const ASituacao: TSituacaoCortePisCofins;
      const AFonte: TFonteMarcoFiscal = fmfPadraoFonte;
      const ADataMarco: TDate = 0
    );

    function Decidir(
      const ADataFatoGerador: TDate;
      const AOrigemData: string;
      const ADataIndicio: TDate
    ): DecisaoCortePisCofins;

    property Chamadas: Integer read FChamadas;
    property UltimaDataFatoGerador: TDate read FUltimaDataFatoGerador;
    property UltimaOrigemData: string read FUltimaOrigemData;
    property UltimaDataIndicio: TDate read FUltimaDataIndicio;
  end;

implementation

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
var
  DataMarco: DataVigencia;
begin
  if ADataMarco > 0 then
    DataMarco := DataVigencia.Create(ADataMarco)
  else
    DataMarco := DataVigencia.NullInstance;

  ConfigurarResultado(DecisaoCortePisCofins.Create(
    ASituacao, 0, '', AFonte, DataMarco, 'fake'
  ));
end;

function TFakeDecisaoCortePisCofinsService.Decidir(
  const ADataFatoGerador: TDate;
  const AOrigemData: string;
  const ADataIndicio: TDate
): DecisaoCortePisCofins;
begin
  Inc(FChamadas);
  FUltimaDataFatoGerador := ADataFatoGerador;
  FUltimaOrigemData := AOrigemData;
  FUltimaDataIndicio := ADataIndicio;
  Result := FResultado;
end;

end.
