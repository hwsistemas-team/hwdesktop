unit TributacaoCompraGovernamentalModelUnit;

interface

uses
  TipoComunsUnit,
  TipoEnteGovernamentalEnumUnit,
  CurrencyNullableUnit;

type
  /// <summary>
  ///   Detalha a composicao do IBS e da CBS em compras governamentais, incluindo
  ///   aliquotas, valores por ente e regras de calculo dos valores efetivos.
  ///   Equivale a TributacaoCompraGovernamentalDomain.java.
  /// </summary>
  TributacaoCompraGovernamentalModel = record
  private
    FInstance: RecordInstance;
    FPAliqIBSUF: Currency;
    FVTribIBSUF: Currency;
    FPAliqIBSMun: Currency;
    FVTribIBSMun: Currency;
    FPAliqCBS: Currency;
    FVTribCBS: Currency;
  public
    class function NullInstance(): TributacaoCompraGovernamentalModel; static;

    class function Create(
      PAliqIBSUF: Currency;
      VTribIBSUF: Currency;
      PAliqIBSMun: Currency;
      VTribIBSMun: Currency;
      PAliqCBS: Currency;
      VTribCBS: Currency
    ): TributacaoCompraGovernamentalModel; static;

    function IsNull(): Boolean;

    /// <summary>Zera todos os valores do grupo (espelho de zerarValores).</summary>
    procedure ZerarValores();

    /// <summary>
    ///   Calcula o valor que efetivamente cada ente federativo recebera em compra
    ///   governamental. Antes do inicio da vigencia da RTC retorna a propria instancia (sem rateio);
    ///   a partir dele aplica o rateio conforme o ente. Espelho de getValoresEfetivos.
    /// </summary>
    function GetValoresEfetivos(
      TpEnteGov: TipoEnteGovernamental;
      PTransferenciaCBS: CurrencyNullable;
      DataFatoGerador: TDate;
      VBC: Currency
    ): TributacaoCompraGovernamentalModel;

    property PAliqIBSUF: Currency read FPAliqIBSUF;
    property VTribIBSUF: Currency read FVTribIBSUF;
    property PAliqIBSMun: Currency read FPAliqIBSMun;
    property VTribIBSMun: Currency read FVTribIBSMun;
    property PAliqCBS: Currency read FPAliqCBS;
    property VTribCBS: Currency read FVTribCBS;
  end;

implementation

uses
  SysUtils,
  DecimalCalculoUnit, ArredondamentoCalculoUnit, InicioVigenciaRtcUnit;

function ValorPelaAliquotaPublicada(VBC, Aliquota: Currency): Currency;
var
  baseCalculo, fracaoAliquota, valor: DecimalCalculo;
begin
  baseCalculo := DecimalCalculo.DeCurrency(VBC);
  fracaoAliquota := ArredondamentoCalculo.PercentualParaFracao(
    DecimalCalculo.DeCurrency(Aliquota)
  );
  valor := baseCalculo.Multiplicar(fracaoAliquota);
  valor := ArredondamentoCalculo.ValorFiscal(valor);
  Result := valor.ParaCurrency;
end;

{ TributacaoCompraGovernamentalModel }

class function TributacaoCompraGovernamentalModel.Create(
  PAliqIBSUF: Currency;
  VTribIBSUF: Currency;
  PAliqIBSMun: Currency;
  VTribIBSMun: Currency;
  PAliqCBS: Currency;
  VTribCBS: Currency
): TributacaoCompraGovernamentalModel;
begin
  Result.FInstance := riNotNull;
  Result.FPAliqIBSUF := PAliqIBSUF;
  Result.FVTribIBSUF := VTribIBSUF;
  Result.FPAliqIBSMun := PAliqIBSMun;
  Result.FVTribIBSMun := VTribIBSMun;
  Result.FPAliqCBS := PAliqCBS;
  Result.FVTribCBS := VTribCBS;
end;

function TributacaoCompraGovernamentalModel.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

class function TributacaoCompraGovernamentalModel.NullInstance: TributacaoCompraGovernamentalModel;
begin
  Result := TributacaoCompraGovernamentalModel.Create( 0, 0, 0, 0, 0, 0 );
  Result.FInstance := riNull;
end;

procedure TributacaoCompraGovernamentalModel.ZerarValores;
begin
  FPAliqIBSUF := 0;
  FVTribIBSUF := 0;
  FPAliqIBSMun := 0;
  FVTribIBSMun := 0;
  FPAliqCBS := 0;
  FVTribCBS := 0;
end;

function TributacaoCompraGovernamentalModel.GetValoresEfetivos(
  TpEnteGov: TipoEnteGovernamental;
  PTransferenciaCBS: CurrencyNullable;
  DataFatoGerador: TDate;
  VBC: Currency
): TributacaoCompraGovernamentalModel;
var
  somaAliquotas, fracaoTransferencia, pAliqCBS, pAliqCBSFinal, pAliqRecebedor: DecimalCalculo;
  aliquotaCBS, aliquotaIBSUF, aliquotaIBSMun: Currency;
  valorCBS, valorIBSUF, valorIBSMun: Currency;
begin
  if TpEnteGov = tegUnassigned then
  begin
    Result := TributacaoCompraGovernamentalModel.NullInstance();
    Exit;
  end;

  if DataFatoGerador <= 0 then
    raise Exception.Create('Data do fato gerador obrigatória');

  if PTransferenciaCBS.IsNull then
    raise Exception.Create('Percentual de transferência da CBS obrigatória');

  if InicioVigenciaRtc.AntesDoInicioIbsCbs(DataFatoGerador) then
  begin
    // antes do inicio da vigencia da RTC, cada um fica com os seus proprios valores
    Result := Self;
    Exit;
  end;

  somaAliquotas := DecimalCalculo.DeCurrency(FPAliqCBS);
  somaAliquotas := somaAliquotas.Somar(DecimalCalculo.DeCurrency(FPAliqIBSUF));
  somaAliquotas := somaAliquotas.Somar(DecimalCalculo.DeCurrency(FPAliqIBSMun));

  if TipoEnteGovernamentalIsUniao(TpEnteGov) then
  begin
    // se uniao compra, fica com tudo - estados e municipios ficam com zero
    aliquotaCBS := somaAliquotas.ParaCurrency;
    aliquotaIBSUF := 0;
    aliquotaIBSMun := 0;
  end
  else
  begin
    // Quem cede (CBS) tem a aliquota arredondada a 4 casas; quem recebe fecha pela
    // diferenca, para preservar a soma das aliquotas originais.
    fracaoTransferencia := ArredondamentoCalculo.PercentualParaFracao(
      DecimalCalculo.DeCurrency(PTransferenciaCBS.Value)
    );
    pAliqCBS := DecimalCalculo.DeCurrency(FPAliqCBS);
    pAliqCBSFinal := ArredondamentoCalculo.AliquotaPublicada(
      pAliqCBS.Subtrair(pAliqCBS.Multiplicar(fracaoTransferencia))
    );
    pAliqRecebedor := somaAliquotas.Subtrair(pAliqCBSFinal);

    aliquotaCBS := pAliqCBSFinal.ParaCurrency;
    aliquotaIBSUF := 0;
    aliquotaIBSMun := 0;
    if TipoEnteGovernamentalIsEstado(TpEnteGov) then
      aliquotaIBSUF := pAliqRecebedor.ParaCurrency
    else if TipoEnteGovernamentalIsMunicipio(TpEnteGov) then
      aliquotaIBSMun := pAliqRecebedor.ParaCurrency;
  end;

  valorCBS := ValorPelaAliquotaPublicada(VBC, aliquotaCBS);
  valorIBSUF := ValorPelaAliquotaPublicada(VBC, aliquotaIBSUF);
  valorIBSMun := ValorPelaAliquotaPublicada(VBC, aliquotaIBSMun);

  Result := TributacaoCompraGovernamentalModel.Create(
    aliquotaIBSUF,
    valorIBSUF,
    aliquotaIBSMun,
    valorIBSMun,
    aliquotaCBS,
    valorCBS
  );
end;

end.
