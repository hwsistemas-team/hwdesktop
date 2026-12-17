unit TipoRetencaoFederalPJEnumUnit;

interface

type
  TipoRetencaoFederalPJEnum = (trfIRRF, trfPIS, trfCOFINS, trfCSLL, trfCP);
  TipoCombinacaoRetencaoFederalPJEnum = (trfSemRetencao, trfComIR, trfComPisCofinsCSLL, trfComIrPisCofinsCSLL);
  TipoRetencaoFederalPJEnumSet = set of TipoRetencaoFederalPJEnum;

function RetencoesToCardinal(Retencoes: TipoRetencaoFederalPJEnumSet): Cardinal;
function CardinalToRetencoes(Value: Cardinal): TipoRetencaoFederalPJEnumSet;

const
  TipoRetencaoFederalPJEnumStr: array[TipoRetencaoFederalPJEnum] of string = ('IRRF', 'PIS', 'COFINS', 'CSLL', 'CP');

implementation

function RetencoesToCardinal(Retencoes: TipoRetencaoFederalPJEnumSet): Cardinal;
var
  R: TipoRetencaoFederalPJEnum;
begin
  Result := 0;
  for R := Low(TipoRetencaoFederalPJEnum) to High(TipoRetencaoFederalPJEnum) do
    if R in Retencoes then
      Result := Result or (Cardinal(1) shl Ord(R));
end;

function CardinalToRetencoes(Value: Cardinal): TipoRetencaoFederalPJEnumSet;
var
  R: TipoRetencaoFederalPJEnum;
begin
  Result := [];
  for R := Low(TipoRetencaoFederalPJEnum) to High(TipoRetencaoFederalPJEnum) do
    if (Value and (Cardinal(1) shl Ord(R))) <> 0 then
      Include(Result, R);
end;

end.
