unit SolicitacaoSaidaEstoqueZeroModel;

interface

uses
  System.Classes,
  REST.Json.Types,
  AuxiliarCidadeModel,
  CompradorSaidaEstoqueModel;

type

  TSolicitacaoSaidaEstoqueZeroModel = class(TPersistent)
  private
    FchaveNotaFiscal: string;
    FcpfOperadorResponsavel: string;
    FdataVenda: TDateTime;
    FemailEstabelecimento: string;
    FidEstoque: Int64;
    FvalorVenda: Double;
    Fcomprador: TCompradorSaidaEstoqueModel;
    FhelperCidade: TAuxiliarCidadeModel;
  published
    property chaveNotaFiscal: string read FchaveNotaFiscal write FchaveNotaFiscal;
    property cpfOperadorResponsavel: string read FcpfOperadorResponsavel write FcpfOperadorResponsavel;
    property dataVenda: TDateTime read FdataVenda write FdataVenda;
    property emailEstabelecimento: string read FemailEstabelecimento write FemailEstabelecimento;
    property idEstoque: Int64 read FidEstoque write FidEstoque;
    property valorVenda: Double read FvalorVenda write FvalorVenda;

    property comprador: TCompradorSaidaEstoqueModel read Fcomprador write Fcomprador;
    property helperCidade: TAuxiliarCidadeModel read FhelperCidade write FhelperCidade;
  end;

implementation

end.
