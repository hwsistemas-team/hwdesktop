unit TributacaoSimplesMapperUnit;

interface

uses
  BcdNullableUnit,
  DecimalCalculoNullableUnit,
  AliquotasEfetivasInputUnit,
  AliquotasSimplesTypesUnit,
  LinhaAliquotasSimplesModelUnit,
  TributosSimplesDomainUnit,
  TributoDFeTribSNIbsCbsEtdUnit,
  TributoDFeGrupoIbsCbsEtdUnit;

type
  TributacaoSimplesMapper = class
  public
    class function ParaAliquotasEfetivasInput(
      const ALinha: LinhaAliquotasSimplesModel;
      AImpedimentoSublimite, AZerarIbsAusente: Boolean): AliquotasEfetivasInput; static;
    class function ParaTribSN(const ATrib: TributosSimplesDomain;
      AInformaIbs: Boolean): TributoDFeTribSNIbsCbsEtd; static;
    class procedure ZerarCbsRegular(const AGrupo: TributoDFeGrupoIbsCbsEtd); static;
  end;

implementation

uses
  SysUtils,
  FmtBcd,
  BooleanNullableUnit,
  CurrencyNullableUnit,
  DoubleNullableUnit,
  DecimalCalculoUnit;

function BcdParaDecimal(const AValor: BcdNullable): DecimalCalculoNullable;
var
  Texto: string;
  Formato: TFormatSettings;
begin
  if AValor.IsNull then
    Result := DecimalCalculoNullable.Nulo
  else
  begin
    GetLocaleFormatSettings(SysLocale.DefaultLCID, Formato);
    Texto := Trim(BcdToStr(AValor.Value));
    Texto := StringReplace(Texto, Formato.DecimalSeparator, '.', [rfReplaceAll]);
    Result := DecimalCalculoNullable.Create(DecimalCalculo.DeTexto(Texto));
  end;
end;

// Só a emulação da linha 6 zera o IBS ausente (ver TpRegimeMotorSimples). O regime
// de cálculo 3 do motor gera IBS e exige o pIBSSN (VSN-006); a linha de alíquotas do
// regimeRegularOuSN 2 pode vir sem IBS. O zero é descartado em ParaTribSN.
function BcdParaDecimalIbs(const AValor: BcdNullable;
  AZerarAusente: Boolean): DecimalCalculoNullable;
begin
  if AValor.IsNull and AZerarAusente then
    Result := DecimalCalculoNullable.Create(DecimalCalculo.Zero)
  else
    Result := BcdParaDecimal(AValor);
end;

function ParInput(const AValor: ParAliquotasSimples;
  AZerarIbsAusente: Boolean): AnexoParUnicoInput;
begin
  Result := AnexoParUnicoInput.Create(
    BcdParaDecimal(AValor.PCBS),
    BcdParaDecimalIbs(AValor.PIBS, AZerarIbsAusente));
end;

function ParSemRedistribuicao(const AValor: ParAliquotasSimples;
  AZerarIbsAusente: Boolean): ParAliquotasInput;
begin
  if AValor.TemValor then
    Result := ParAliquotasInput.Create(
      BcdParaDecimal(AValor.PCBS),
      BcdParaDecimalIbs(AValor.PIBS, AZerarIbsAusente))
  else
    Result := ParAliquotasInput.NullInstance;
end;

function AnexoComIss(const AValor, ASemRedistribuicao: ParAliquotasSimples;
  AZerarIbsAusente: Boolean): AnexoComIssInput;
begin
  Result := AnexoComIssInput.Create(
    BcdParaDecimal(AValor.PCBS),
    BcdParaDecimalIbs(AValor.PIBS, AZerarIbsAusente),
    ParSemRedistribuicao(ASemRedistribuicao, AZerarIbsAusente));
end;

function SomarValores(const A, B: CurrencyNullable): Double;
begin
  Result := 0;
  if A.HasValue then
    Result := Result + A.Value;
  if B.HasValue then
    Result := Result + B.Value;
end;

function TemAlgumValor(const A, B: CurrencyNullable): Boolean;
begin
  Result := A.HasValue or B.HasValue;
end;

{ TributacaoSimplesMapper }

class function TributacaoSimplesMapper.ParaAliquotasEfetivasInput(
  const ALinha: LinhaAliquotasSimplesModel;
  AImpedimentoSublimite, AZerarIbsAusente: Boolean): AliquotasEfetivasInput;
begin
  Result := AliquotasEfetivasInput.Create(
    ALinha.FatorR,
    BooleanNullable.Create(AImpedimentoSublimite),
    ParInput(ALinha.AnexoI, AZerarIbsAusente),
    ParInput(ALinha.AnexoII, AZerarIbsAusente),
    AnexoComIss(ALinha.AnexoIII, ALinha.AnexoIIISemRedistribuicao,
      AZerarIbsAusente),
    AnexoComIss(ALinha.AnexoIV, ALinha.AnexoIVSemRedistribuicao,
      AZerarIbsAusente),
    AnexoComIss(ALinha.AnexoV, ALinha.AnexoVSemRedistribuicao,
      AZerarIbsAusente));
end;

class function TributacaoSimplesMapper.ParaTribSN(
  const ATrib: TributosSimplesDomain;
  AInformaIbs: Boolean): TributoDFeTribSNIbsCbsEtd;
begin
  Result := TributoDFeTribSNIbsCbsEtd.Create;
  try
    if AInformaIbs then
    begin
      if not ATrib.PIBSSN.IsNull then
        Result.PIbsSN := DoubleNullable.Create(ATrib.PIBSSN.Value);
      if TemAlgumValor(ATrib.VIBSSN, ATrib.VIBSPendSusp) then
        Result.VIbsSN := DoubleNullable.Create(
          SomarValores(ATrib.VIBSSN, ATrib.VIBSPendSusp));
    end;

    if ATrib.PCBSSN.IsNull then
      Result.PCbsSN := 0
    else
      Result.PCbsSN := ATrib.PCBSSN.Value;
    Result.VCbsSN := SomarValores(ATrib.VCBSSN, ATrib.VCBSPendSusp);
  except
    Result.Free;
    raise;
  end;
end;

class procedure TributacaoSimplesMapper.ZerarCbsRegular(
  const AGrupo: TributoDFeGrupoIbsCbsEtd);
begin
  if AGrupo = nil then
    Exit;

  AGrupo.PCbs := 0;
  AGrupo.VCbs := 0;
  AGrupo.CbsPdif := DoubleNullable.Create(0);
  AGrupo.CbsVdif := DoubleNullable.Create(0);
  AGrupo.CbsVDevTrib := DoubleNullable.Create(0);
  AGrupo.CbsPredAliq := DoubleNullable.Create(0);
  AGrupo.CbsAliqEfet := DoubleNullable.Create(0);
end;

end.
