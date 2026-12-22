unit FakeDecisaoCortePisCofinsServiceUnit;

interface

uses
  SysUtils,
  DecisaoCortePisCofinsTypesUnit,
  IDecisaoCortePisCofinsServiceUnit;

type
  TFakeDecisaoCortePisCofinsService = class(TInterfacedObject, IDecisaoCortePisCofinsService)
  private
    FResultado: TSituacaoCortePisCofins;
    FChamadas: Integer;
    FUltimaDataFatoGerador: TDate;
    FUltimaDataIndicio: TDate;
    FPrimeiraDataFatoGerador: TDate;
    FPrimeiraDataIndicio: TDate;
    FUsarSituacaoRetencao: Boolean;
    FSituacaoRetencao: TSituacaoCortePisCofins;
    FDelegado: IDecisaoCortePisCofinsService;
  public
    constructor Create;

    procedure ConfigurarSituacao(const ASituacao: TSituacaoCortePisCofins);
    procedure ConfigurarSituacaoRetencao(const ASituacao: TSituacaoCortePisCofins);
    procedure ConfigurarDelegado(const ADelegado: IDecisaoCortePisCofinsService);

    function Decidir(
      const ADataFatoGerador: TDate;
      const ADataIndicio: TDate = 0
    ): TSituacaoCortePisCofins;

    property Chamadas: Integer read FChamadas;
    property UltimaDataFatoGerador: TDate read FUltimaDataFatoGerador;
    property UltimaDataIndicio: TDate read FUltimaDataIndicio;
    property PrimeiraDataFatoGerador: TDate read FPrimeiraDataFatoGerador;
    property PrimeiraDataIndicio: TDate read FPrimeiraDataIndicio;
  end;

implementation

constructor TFakeDecisaoCortePisCofinsService.Create;
begin
  inherited Create;
  ConfigurarSituacao(scpAplica);
end;

procedure TFakeDecisaoCortePisCofinsService.ConfigurarSituacao(
  const ASituacao: TSituacaoCortePisCofins);
begin
  FResultado := ASituacao;
end;

procedure TFakeDecisaoCortePisCofinsService.ConfigurarSituacaoRetencao(
  const ASituacao: TSituacaoCortePisCofins);
begin
  FUsarSituacaoRetencao := True;
  FSituacaoRetencao := ASituacao;
end;

procedure TFakeDecisaoCortePisCofinsService.ConfigurarDelegado(
  const ADelegado: IDecisaoCortePisCofinsService);
begin
  FDelegado := ADelegado;
end;

function TFakeDecisaoCortePisCofinsService.Decidir(
  const ADataFatoGerador: TDate;
  const ADataIndicio: TDate
): TSituacaoCortePisCofins;
begin
  Inc(FChamadas);
  if FChamadas = 1 then
  begin
    FPrimeiraDataFatoGerador := ADataFatoGerador;
    FPrimeiraDataIndicio := ADataIndicio;
  end;
  FUltimaDataFatoGerador := ADataFatoGerador;
  FUltimaDataIndicio := ADataIndicio;

  if FUsarSituacaoRetencao and Odd(FChamadas) then
  begin
    Result := FSituacaoRetencao;
    Exit;
  end;

  if FDelegado <> nil then
  begin
    Result := FDelegado.Decidir(ADataFatoGerador, ADataIndicio);
    Exit;
  end;

  Result := FResultado;
end;

end.
