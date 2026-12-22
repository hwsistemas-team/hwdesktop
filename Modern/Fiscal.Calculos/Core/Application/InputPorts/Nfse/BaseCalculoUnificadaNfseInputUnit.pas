unit BaseCalculoUnificadaNfseInputUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/model/input/basecalculo/BaseCalculoUnificadaNfseInput.java
// Mapeamento: monetarios opcionais em CurrencyNullable; regAp ausente em raicsnNaoDefinido.

interface

uses
  CurrencyNullableUnit,
  TipoComunsUnit,
  DocumentoAjusteNfseInputUnit,
  LocacaoNfseInputUnit,
  OpcaoSimplesNacionalEnumUnit,
  RegimeApuracaoIbsCbsSNEnumUnit,
  SituacaoOperacaoNfseEnumUnit;

type
  BaseCalculoUnificadaNfseInput = record
  private
    FAnoFatoGerador: Integer;
    FDataFatoGerador: TDate;
    FOpSimpNac: OpcaoSimplesNacional;
    FSituacao: SituacaoOperacaoNfse;
    FVServ: CurrencyNullable;
    FVDescIncond: CurrencyNullable;
    FVISSQN: CurrencyNullable;
    FVPIS: CurrencyNullable;
    FVCOFINS: CurrencyNullable;
    FRegApIBSCBSSN: RegimeApuracaoIbsCbsSN;
    FDocumentos: DocumentoAjusteNfseInputList;
    FLocacao: LocacaoNfseInput;
  public
    class function Create(): BaseCalculoUnificadaNfseInput; static;

    property AnoFatoGerador: Integer
      read FAnoFatoGerador write FAnoFatoGerador;
    property DataFatoGerador: TDate
      read FDataFatoGerador write FDataFatoGerador;
    property OpSimpNac: OpcaoSimplesNacional
      read FOpSimpNac write FOpSimpNac;
    property Situacao: SituacaoOperacaoNfse
      read FSituacao write FSituacao;
    property VServ: CurrencyNullable read FVServ write FVServ;
    property VDescIncond: CurrencyNullable read FVDescIncond write FVDescIncond;
    property VISSQN: CurrencyNullable read FVISSQN write FVISSQN;
    property VPIS: CurrencyNullable read FVPIS write FVPIS;
    property VCOFINS: CurrencyNullable read FVCOFINS write FVCOFINS;
    property RegApIBSCBSSN: RegimeApuracaoIbsCbsSN
      read FRegApIBSCBSSN write FRegApIBSCBSSN;
    property Documentos: DocumentoAjusteNfseInputList
      read FDocumentos write FDocumentos;
    property Locacao: LocacaoNfseInput read FLocacao write FLocacao;
  end;

implementation

class function BaseCalculoUnificadaNfseInput.Create: BaseCalculoUnificadaNfseInput;
begin
  Result.FAnoFatoGerador := 0;
  Result.FDataFatoGerador := 0;
  Result.FOpSimpNac := osnNaoDefinido;
  Result.FSituacao := sonNaoDefinido;
  Result.FVServ := CurrencyNullable.NullInstance();
  Result.FVDescIncond := CurrencyNullable.NullInstance();
  Result.FVISSQN := CurrencyNullable.NullInstance();
  Result.FVPIS := CurrencyNullable.NullInstance();
  Result.FVCOFINS := CurrencyNullable.NullInstance();
  Result.FRegApIBSCBSSN := raicsnNaoDefinido;
  Result.FDocumentos := nil;
  Result.FLocacao := LocacaoNfseInput.NullInstance();
end;

end.
