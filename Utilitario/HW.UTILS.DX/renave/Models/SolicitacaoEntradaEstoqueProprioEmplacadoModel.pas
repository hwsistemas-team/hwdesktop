unit SolicitacaoEntradaEstoqueProprioEmplacadoModel;

interface

type
  TVeiculoEntradaEstoqueProprioEmplacadoModel = class
  private
    FcodigoSegurancaCrv: string;
    FdataHoraMedicaoHodometro: TDateTime;
    FnumeroCrv: string;
    Fplaca: string;
    FquilometragemHodometro: Int64;
    Frenavam: string;
    FtipoCrv: string;
  public
    property codigoSegurancaCrv: string read FcodigoSegurancaCrv write FcodigoSegurancaCrv;
    property dataHoraMedicaoHodometro: TDateTime read FdataHoraMedicaoHodometro write FdataHoraMedicaoHodometro;
    property numeroCrv: string read FnumeroCrv write FnumeroCrv;
    property placa: string read Fplaca write Fplaca;
    property quilometragemHodometro: Int64 read FquilometragemHodometro write FquilometragemHodometro;
    property renavam: string read Frenavam write Frenavam;
    property tipoCrv: string read FtipoCrv write FtipoCrv;
  end;

  TSolicitacaoEntradaEstoqueProprioEmplacadoModel = class
  private
    FcpfOperadorResponsavel: string;
    FdataEntradaEstoque: TDateTime;
    Fveiculo: TVeiculoEntradaEstoqueProprioEmplacadoModel;
  public
    property cpfOperadorResponsavel: string read FcpfOperadorResponsavel write FcpfOperadorResponsavel;
    property dataEntradaEstoque: TDateTime read FdataEntradaEstoque write FdataEntradaEstoque;
    property veiculo: TVeiculoEntradaEstoqueProprioEmplacadoModel read Fveiculo write Fveiculo;
  end;

implementation

end.
