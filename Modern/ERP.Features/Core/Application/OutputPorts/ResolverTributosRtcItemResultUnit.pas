unit ResolverTributosRtcItemResultUnit;

interface

uses
  TipoComunsUnit,
  ValidacaoOutputUnit,
  TributoDFeContextEtdUnit,
  SituacaoSimplesDocumentoTypesUnit;

type
  ResultadoTributosRtcItem = (rtrValidacoes, rtrTributos, rtrSemRtc);

  ResolverTributosRtcItemResult = record
  private
    FSituacao: ResultadoTributosRtcItem;
    FValidacoes: ValidacaoOutput;
    FTributos: TributoDFeContextEtd;
    FSituacaoSimples: SituacaoSimplesDocumento;
  public
    class function Create(ASituacao: ResultadoTributosRtcItem;
      const AValidacoes: ValidacaoOutput; ATributos: TributoDFeContextEtd;
      ASituacaoSimples: SituacaoSimplesDocumento): ResolverTributosRtcItemResult; static;
    property Situacao: ResultadoTributosRtcItem read FSituacao;
    property Validacoes: ValidacaoOutput read FValidacoes;
    // A posse dos tributos passa ao chamador quando Situacao = rtrTributos.
    property Tributos: TributoDFeContextEtd read FTributos write FTributos;
    property SituacaoSimples: SituacaoSimplesDocumento read FSituacaoSimples;
  end;

implementation

class function ResolverTributosRtcItemResult.Create(
  ASituacao: ResultadoTributosRtcItem; const AValidacoes: ValidacaoOutput;
  ATributos: TributoDFeContextEtd;
  ASituacaoSimples: SituacaoSimplesDocumento): ResolverTributosRtcItemResult;
begin
  Result.FSituacao := ASituacao;
  Result.FValidacoes := AValidacoes;
  Result.FTributos := ATributos;
  Result.FSituacaoSimples := ASituacaoSimples;
end;

end.
