unit TermoSaidaModel;

interface

uses
  System.Classes,
  REST.Json.Types;

type
  TTermoSaidaEstoque = class(TPersistent)
  private
    FnumeroTermoSaidaEstoque: Int64;
    FpdfBase64: string;
  public
    property numeroTermoSaidaEstoque: Int64 read FnumeroTermoSaidaEstoque write FnumeroTermoSaidaEstoque;
    property pdfBase64: string read FpdfBase64 write FpdfBase64;
  end;

implementation

end.
