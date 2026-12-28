unit CompradorSaidaEstoqueModel;

interface

uses
  System.Classes,
  REST.Json.Types,
  EnderecoCompradorSaidaEstoqueModel;

type

  TCompradorSaidaEstoqueModel = class(TPersistent)
  private
    Femail: string;
    Fnome: string;
    FnumeroDocumento: string;
    FtipoDocumento: string;
    Fendereco: TEnderecoCompradorSaidaEstoqueModel;
  published
    property email: string read Femail write Femail;
    property nome: string read Fnome write Fnome;
    property numeroDocumento: string read FnumeroDocumento write FnumeroDocumento;
    property tipoDocumento: string read FtipoDocumento write FtipoDocumento;

    property endereco: TEnderecoCompradorSaidaEstoqueModel read Fendereco write Fendereco;
  end;

implementation

end.
