unit SolicitacaoCancelamentoEntradaEmplacadoModel;

interface

uses
  System.Classes;

type
  TVeiculoCancelamentoEntradaEstoqueEmplacadoModel = class(TPersistent)
  private
    FcodigoSegurancaCrv: string;
    FnumeroCrv: string;
    Fplaca: string;
    Frenavam: string;
  public
    property codigoSegurancaCrv: string read FcodigoSegurancaCrv write FcodigoSegurancaCrv;
    property numeroCrv: string read FnumeroCrv write FnumeroCrv;
    property placa: string read Fplaca write Fplaca;
    property renavam: string read Frenavam write Frenavam;
  end;

  TSolicitacaoCancelamentoEntradaEstoqueEmplacadoModel = class(TPersistent)
  private
    FcpfOperadorResponsavel: string;
    FdataCancelamentoEstoque: TDateTime;
    Fveiculo: TVeiculoCancelamentoEntradaEstoqueEmplacadoModel;
  published
    property cpfOperadorResponsavel: string read FcpfOperadorResponsavel write FcpfOperadorResponsavel;
    property dataCancelamentoEstoque: TDateTime read FdataCancelamentoEstoque write FdataCancelamentoEstoque;
    property veiculo: TVeiculoCancelamentoEntradaEstoqueEmplacadoModel read Fveiculo write Fveiculo;
  end;

implementation

end.
