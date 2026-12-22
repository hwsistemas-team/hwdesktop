unit AjustarRetencaoPisCofinsNFSeServiceUnit;

interface

uses
  IAjustarRetencaoPisCofinsNFSeServiceUnit,
  IDecisaoCortePisCofinsServiceUnit,
  IAplicarRegrasTributosNFSeServiceUnit,
  NFSeEtdUnit;

type
  AjustarRetencaoPisCofinsNFSeService = class(TInterfacedObject, IAjustarRetencaoPisCofinsNFSeService)
  private
    FDecisaoCorte: IDecisaoCortePisCofinsService;
    FAplicarRegras: IAplicarRegrasTributosNFSeService;
  public
    constructor Create(
      ADecisaoCorte: IDecisaoCortePisCofinsService;
      AAplicarRegras: IAplicarRegrasTributosNFSeService
    );
    function Executar(const ANFSe: NFSeEtd): Boolean;
  end;

implementation

uses
  SysUtils, TipoComunsUnit,
  DecisaoCortePisCofinsTypesUnit,
  CalculoRetenFederalResultUnit,
  TipoRetencaoFederalPJEnumUnit,
  CurrencyNullableUnit;

constructor AjustarRetencaoPisCofinsNFSeService.Create(
  ADecisaoCorte: IDecisaoCortePisCofinsService;
  AAplicarRegras: IAplicarRegrasTributosNFSeService
);
begin
  FDecisaoCorte := ADecisaoCorte;
  FAplicarRegras := AAplicarRegras;
end;

function AjustarRetencaoPisCofinsNFSeService.Executar(const ANFSe: NFSeEtd): Boolean;
var
  RemovidoPisCofins, RemovidoCsll, Removido: Currency;
  RetencoesFederais: CalculoRetenFederalResult;
  NovoTotalRet: Currency;
  dataEmissao: TDate;
begin
  Result := False;

  if (ANFSe = nil) or (not ANFSe.EstaEmDigitacao) or (not ANFSe.IsEmissaoSistema) then
    Exit;

  if (ANFSe.DhEmi.HasValue) and (ANFSe.DhEmi.Value > 0) then
    dataEmissao := ANFSe.DhEmi.Value
  else
    dataEmissao := Date;

  if FDecisaoCorte.Decidir(dataEmissao) <> scpExtinto then
    Exit;

  if not ((ANFSe.VRetPis.Value > 0) or (ANFSe.VRetCofins.Value > 0)
    or ANFSe.IsPisRetido or ANFSe.IsCofinsRetido) then
    Exit;

  RemovidoPisCofins := 0;
  if ANFSe.VRetPis.Value > 0 then
    RemovidoPisCofins := RemovidoPisCofins + ANFSe.VRetPis.Value;
  if ANFSe.VRetCofins.Value > 0 then
    RemovidoPisCofins := RemovidoPisCofins + ANFSe.VRetCofins.Value;
  ANFSe.VRetPis := CurrencyNullable.NullInstance;
  ANFSe.VRetCofins := CurrencyNullable.NullInstance;

  RemovidoCsll := 0;
  if ANFSe.VRetCsll.Value > 0 then
  begin
    RetencoesFederais := FAplicarRegras.AplicarRetencoesFederais(
      CalculoRetenFederalResult.Create(0, 0, 0, ANFSe.VRetCsll.Value, 0),
      False,
      [trfCSLL]
    );
    if RetencoesFederais.VRetCSLL <= 0 then
    begin
      RemovidoCsll := ANFSe.VRetCsll.Value;
      ANFSe.VRetCsll := CurrencyNullable.NullInstance;
    end;
  end;

  ANFSe.CalcularTpRetPisCofins();

  Removido := RemovidoPisCofins + RemovidoCsll;
  if Removido > 0 then
  begin
    if ANFSe.VLiq.HasValue then
      ANFSe.VLiq := CurrencyNullable.CreateOrNull(ANFSe.VLiq.Value + Removido);
    if ANFSe.VTotNf.HasValue then
      ANFSe.VTotNf := CurrencyNullable.CreateOrNull(ANFSe.VTotNf.Value + Removido);
    if ANFSe.VTotalRet.HasValue then
    begin
      NovoTotalRet := ANFSe.VTotalRet.Value - Removido;
      if NovoTotalRet < 0 then
        NovoTotalRet := 0;
      ANFSe.VTotalRet := CurrencyNullable.CreateOrNull(NovoTotalRet);
    end;
  end;

  Result := True;
end;

end.
