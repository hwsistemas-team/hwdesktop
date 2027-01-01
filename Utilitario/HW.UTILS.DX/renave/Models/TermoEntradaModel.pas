unit TermoEntradaModel;

interface

uses
  System.Classes,
  REST.Json.Types;

type
  TTermoEntradaEstoque = class(TPersistent)
  private
    FnumeroTermoEntradaEstoque: Int64;
    FpdfBase64: string;
  public
    property numeroTermoEntradaEstoque: Int64 read FnumeroTermoEntradaEstoque write FnumeroTermoEntradaEstoque;
    property pdfBase64: string read FpdfBase64 write FpdfBase64;
  end;

implementation

end.
