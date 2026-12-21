unit CustoEntradaRtcServiceUnit;

interface

uses
  CustoEntradaRtcTypesUnit,
  SituacaoSimplesDocumentoTypesUnit,
  TributoDFeContextEtdUnit;

type
  CustoEntradaRtcService = class
  public
    class function Calcular(const AEntrada: EntradaCustoRtc): ResultadoCustoRtc; static;
    class procedure PreencherTributos(const AContexto: TributoDFeContextEtd;
      var AEntrada: EntradaCustoRtc); static;
    class function PrecisaApuracao(const AEntrada: EntradaCustoRtc): Boolean; static;
    class function ApuracaoDaSituacao(
      ASituacao: SituacaoSimplesDocumento): ApuracaoAdquirente; static;
  end;

implementation

uses
  Math,
  DoubleNullableUnit,
  RegimeSimplesTypesUnit,
  TributoDFeIbsCbsEtdUnit,
  TributoDFeGrupoIbsCbsEtdUnit,
  TributoDFeMonofasiaIbsCbsEtdUnit,
  TributoDFeTribSNIbsCbsEtdUnit,
  TributoDFeImpostoSeletivoEtdUnit;

function DataAntesDoMarcoRtc(const AData: TDateTime): Boolean;
begin
  Result := (AData <= 0) or (Trunc(AData) < Trunc(InicioCustoRtcEntradas));
end;

function ValorNaoNegativo(const AValor: Double): Double;
begin
  Result := Max(0.0, AValor);
end;

function Arredondar4(const ANumerador, ADenominador: Double): Currency;
const
  TOLERANCIA_RELATIVA: Extended = 5E-15;
var
  Escalado, Piso: Extended;
begin
  Escalado := ANumerador * 10000;
  Escalado := Escalado / ADenominador;
  Piso := Int(Escalado);
  // A tolerancia relativa so corrige ruido de representacao abaixo de um ponto medio decimal.
  if (Escalado - Piso) + Escalado * TOLERANCIA_RELATIVA >= 0.5 then
    Piso := Piso + 1;
  Result := Trunc(Piso) / 10000;
end;

function AjusteImportacaoDaEntrada(
  const AEntrada: EntradaCustoRtc): Currency;
var
  Soma: Double;
begin
  if AEntrada.Quantidade <= 0 then
  begin
    Result := 0;
    Exit;
  end;

  Soma := ValorNaoNegativo(AEntrada.DespesasAduaneiras) +
    ValorNaoNegativo(AEntrada.Iof);
  Result := Arredondar4(Soma, AEntrada.Quantidade);
end;

function ValorDoubleNullable(const AValor: DoubleNullable): Double;
begin
  if AValor.IsNull then
    Result := 0
  else
    Result := AValor.Value;
end;

{ CustoEntradaRtcService }

class function CustoEntradaRtcService.Calcular(
  const AEntrada: EntradaCustoRtc): ResultadoCustoRtc;
var
  VIbs, VCbs, VIbsSn, VCbsSn, VIbsMono, VCbsMono, VIs: Double;
  AcrescimoIbs, AcrescimoCbs: Double;
  CreditoRegularIbs, CreditoRegularCbs: Double;
  CreditoMonoIbs, CreditoMonoCbs: Double;
  CreditoIbs, CreditoCbs: Double;
  AcrescimoRtc, CreditoRtc, AjusteImportacao: Currency;
begin
  AjusteImportacao := AjusteImportacaoDaEntrada(AEntrada);

  if DataAntesDoMarcoRtc(AEntrada.DataCompetencia) then
  begin
    Result := ResultadoCustoRtc.Create(0, 0, AjusteImportacao);
    Exit;
  end;

  if AEntrada.Quantidade <= 0 then
  begin
    Result := ResultadoCustoRtc.Create(0, 0, 0);
    Exit;
  end;

  VIbs := ValorNaoNegativo(AEntrada.VIbs);
  VCbs := ValorNaoNegativo(AEntrada.VCbs);
  VIbsSn := ValorNaoNegativo(AEntrada.VIbsSn);
  VCbsSn := ValorNaoNegativo(AEntrada.VCbsSn);
  VIbsMono := ValorNaoNegativo(AEntrada.VIbsMono);
  VCbsMono := ValorNaoNegativo(AEntrada.VCbsMono);
  VIs := ValorNaoNegativo(AEntrada.VIs);

  AcrescimoIbs := VIbs + VIbsMono;
  AcrescimoCbs := VCbs + VCbsMono;

  CreditoRegularIbs := 0;
  if (AEntrada.Apuracao.Ibs = matRegular) and
    AEntrada.CreditoRegularPermitido then
    CreditoRegularIbs := VIbs + VIbsSn;

  CreditoRegularCbs := 0;
  if (AEntrada.Apuracao.Cbs = matRegular) and
    AEntrada.CreditoRegularPermitido then
    CreditoRegularCbs := VCbs + VCbsSn;

  CreditoMonoIbs := 0;
  if (AEntrada.Apuracao.Ibs = matRegular) and
    AEntrada.CreditoMonofasicoPermitido then
    CreditoMonoIbs := VIbsMono;

  CreditoMonoCbs := 0;
  if (AEntrada.Apuracao.Cbs = matRegular) and
    AEntrada.CreditoMonofasicoPermitido then
    CreditoMonoCbs := VCbsMono;

  CreditoIbs := CreditoRegularIbs + CreditoMonoIbs;
  CreditoCbs := CreditoRegularCbs + CreditoMonoCbs;

  AcrescimoRtc := Arredondar4(AcrescimoIbs + AcrescimoCbs + VIs,
    AEntrada.Quantidade);
  CreditoRtc := Arredondar4(CreditoIbs + CreditoCbs, AEntrada.Quantidade);

  Result := ResultadoCustoRtc.Create(AcrescimoRtc, CreditoRtc,
    AjusteImportacao);
end;

class procedure CustoEntradaRtcService.PreencherTributos(
  const AContexto: TributoDFeContextEtd; var AEntrada: EntradaCustoRtc);
var
  IbsCbs: TributoDFeIbsCbsEtd;
  GrupoIbsCbs: TributoDFeGrupoIbsCbsEtd;
  Monofasia: TributoDFeMonofasiaIbsCbsEtd;
  TribSN: TributoDFeTribSNIbsCbsEtd;
  ImpostoSeletivo: TributoDFeImpostoSeletivoEtd;
  Valor: DoubleNullable;
begin
  AEntrada.VIbs := 0;
  AEntrada.VCbs := 0;
  AEntrada.VIbsSn := 0;
  AEntrada.VCbsSn := 0;
  AEntrada.VIbsMono := 0;
  AEntrada.VCbsMono := 0;
  AEntrada.VIs := 0;

  if AContexto = nil then
    Exit;

  ImpostoSeletivo := AContexto.ImpostoSeletivo;
  if ImpostoSeletivo <> nil then
  begin
    Valor := ImpostoSeletivo.Vis;
    AEntrada.VIs := ValorDoubleNullable(Valor);
  end;

  IbsCbs := AContexto.IbsCbs;
  if IbsCbs = nil then
    Exit;

  GrupoIbsCbs := IbsCbs.GIbsCbs;
  if GrupoIbsCbs <> nil then
  begin
    AEntrada.VIbs := GrupoIbsCbs.VIbs;
    AEntrada.VCbs := GrupoIbsCbs.VCbs;
  end;

  Monofasia := IbsCbs.Monofasia;
  if Monofasia <> nil then
  begin
    AEntrada.VIbsMono := Monofasia.Vtotibsmonoitem;
    AEntrada.VCbsMono := Monofasia.Vtotcbsmonoitem;
  end;

  TribSN := IbsCbs.TribSN;
  if TribSN <> nil then
  begin
    Valor := TribSN.VIbsSN;
    AEntrada.VIbsSn := ValorDoubleNullable(Valor);
    AEntrada.VCbsSn := TribSN.VCbsSN;
  end;
end;

class function CustoEntradaRtcService.PrecisaApuracao(
  const AEntrada: EntradaCustoRtc): Boolean;
begin
  Result := False;
  if DataAntesDoMarcoRtc(AEntrada.DataCompetencia) then
    Exit;

  if AEntrada.CreditoRegularPermitido and
    ((AEntrada.VIbs > 0) or (AEntrada.VCbs > 0) or
     (AEntrada.VIbsSn > 0) or (AEntrada.VCbsSn > 0)) then
    Result := True
  else if AEntrada.CreditoMonofasicoPermitido and
    ((AEntrada.VIbsMono > 0) or (AEntrada.VCbsMono > 0)) then
    Result := True;
end;

class function CustoEntradaRtcService.ApuracaoDaSituacao(
  ASituacao: SituacaoSimplesDocumento): ApuracaoAdquirente;
var
  Resultado: ResultadoSituacaoSimplesDocumento;
begin
  Resultado := ResultadoSituacaoSimplesDocumento.Create(ASituacao,
    trisNaoInformado);
  if (not Resultado.LevaRtc) or Resultado.DescartaGrupoIbsCbsRegular then
  begin
    Result.Ibs := matSemCredito;
    Result.Cbs := matSemCredito;
  end
  else
  begin
    Result.Ibs := matRegular;
    if Resultado.ZeraCbsRegular then
      Result.Cbs := matSemCredito
    else
      Result.Cbs := matRegular;
  end;
end;

end.
