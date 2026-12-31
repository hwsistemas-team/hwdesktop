unit SolicitacaoSaidaEstoqueEmplacadoModel;

interface

uses
  System.Classes,
  REST.Json.Types,
  AuxiliarCidadeModel,
  CompradorSaidaEstoqueModel;

type
  TVeiculoSaidaEstoqueEmplacadoModel = class(TPersistent)
  private
    FcodigoSegurancaCrv: string;
    FnumeroCrv: string;
    Fplaca: string;
    Frenavam: string;
  published
    property codigoSegurancaCrv: string read FcodigoSegurancaCrv write FcodigoSegurancaCrv;
    property numeroCrv: string read FnumeroCrv write FnumeroCrv;
    property placa: string read Fplaca write Fplaca;
    property renavam: string read Frenavam write Frenavam;
  end;

  TSolicitacaoSaidaEstoqueEmplacadoModel = class(TPersistent)
  private
    FcpfOperadorResponsavel: string;
    FdataVenda: TDateTime;
    FemailEstabelecimento: string;
    FvalorVenda: Double;
    Fcomprador: TCompradorSaidaEstoqueModel;
    Fveiculo: TVeiculoSaidaEstoqueEmplacadoModel;
    FhelperCidade: TAuxiliarCidadeModel;
  published
    property cpfOperadorResponsavel: string read FcpfOperadorResponsavel write FcpfOperadorResponsavel;
    property dataVenda: TDateTime read FdataVenda write FdataVenda;
    property emailEstabelecimento: string read FemailEstabelecimento write FemailEstabelecimento;
    property valorVenda: Double read FvalorVenda write FvalorVenda;

    property comprador: TCompradorSaidaEstoqueModel read Fcomprador write Fcomprador;
    property veiculo: TVeiculoSaidaEstoqueEmplacadoModel read Fveiculo write Fveiculo;
    property helperCidade: TAuxiliarCidadeModel read FhelperCidade write FhelperCidade;
  end;

implementation

end.
