unit EnderecoCompradorSaidaEstoqueModel;

interface

uses
  System.Classes,
  REST.Json.Types;

type

  TEnderecoCompradorSaidaEstoqueModel = class(TPersistent)
  private
    Fbairro: string;
    Fcep: string;
    FcodigoMunicipio: Integer;
    Fcomplemento: string;
    Flogradouro: string;
    Fnumero: string;
  published
    property bairro: string read Fbairro write Fbairro;
    property cep: string read Fcep write Fcep;
    property codigoMunicipio: Integer read FcodigoMunicipio write FcodigoMunicipio;
    property complemento: string read Fcomplemento write Fcomplemento;
    property logradouro: string read Flogradouro write Flogradouro;
    property numero: string read Fnumero write Fnumero;
  end;

implementation

end.
