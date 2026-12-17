unit DecisaoCortePisCofinsTypesUnit;

interface

uses
  SysUtils,
  TipoComunsUnit,
  MarcoFiscalTypesUnit;

type
  TSituacaoCortePisCofins = (
    scpAplica,
    scpExtinto,
    scpIndicioArt408,
    scpDataAusente,
    scpMarcoIndisponivel
  );

  TSituacaoConferenciaCorte = (
    sccNenhuma,
    sccPendente,
    sccNormal2027,
    sccAnterior
  );

  DecisaoCortePisCofins = record
  private
    FSituacao: TSituacaoCortePisCofins;
    FDataFatoGerador: TDate;
    FOrigemData: string;
    FFonteMarco: TFonteMarcoFiscal;
    FDataMarco: DataVigencia;
    FFundamento: string;
  public
    class function Create(
      const ASituacao: TSituacaoCortePisCofins;
      const ADataFatoGerador: TDate;
      const AOrigemData: string;
      const AFonteMarco: TFonteMarcoFiscal;
      const ADataMarco: DataVigencia;
      const AFundamento: string
    ): DecisaoCortePisCofins; static;

    property Situacao: TSituacaoCortePisCofins read FSituacao;
    property DataFatoGerador: TDate read FDataFatoGerador;
    property OrigemData: string read FOrigemData;
    property FonteMarco: TFonteMarcoFiscal read FFonteMarco;
    property DataMarco: DataVigencia read FDataMarco;
    property Fundamento: string read FFundamento;
  end;

implementation

class function DecisaoCortePisCofins.Create(
  const ASituacao: TSituacaoCortePisCofins;
  const ADataFatoGerador: TDate;
  const AOrigemData: string;
  const AFonteMarco: TFonteMarcoFiscal;
  const ADataMarco: DataVigencia;
  const AFundamento: string
): DecisaoCortePisCofins;
begin
  Result.FSituacao := ASituacao;
  Result.FDataFatoGerador := ADataFatoGerador;
  Result.FOrigemData := AOrigemData;
  Result.FFonteMarco := AFonteMarco;
  Result.FDataMarco := ADataMarco;
  Result.FFundamento := AFundamento;
end;

end.
