unit SolicitacaoEntradaEstoqueTerceiroEmplacadoModel;

interface

type
  TVeiculoEntradaEstoqueTerceiroEmplacadoModel = class
  private
    FcodigoSegurancaCrv: string;
    FdataHoraMedicaoHodometro: TDateTime;
    FdocumentoProprietarioAtual: string;
    FnumeroCrv: string;
    Fplaca: string;
    FquilometragemHodometro: Int64;
    Frenavam: string;
    FtipoCrv: string;
    FtipoDocumentoProprietarioAtual: string;
  public
    property codigoSegurancaCrv: string read FcodigoSegurancaCrv write FcodigoSegurancaCrv;
    property dataHoraMedicaoHodometro: TDateTime read FdataHoraMedicaoHodometro write FdataHoraMedicaoHodometro;
    property documentoProprietarioAtual: string read FdocumentoProprietarioAtual write FdocumentoProprietarioAtual;
    property numeroCrv: string read FnumeroCrv write FnumeroCrv;
    property placa: string read Fplaca write Fplaca;
    property quilometragemHodometro: Int64 read FquilometragemHodometro write FquilometragemHodometro;
    property renavam: string read Frenavam write Frenavam;
    property tipoCrv: string read FtipoCrv write FtipoCrv;
    property tipoDocumentoProprietarioAtual: string read FtipoDocumentoProprietarioAtual write FtipoDocumentoProprietarioAtual;
  end;

  TSolicitacaoEntradaEstoqueTerceiroEmplacadoModel = class
  private
    FcpfOperadorResponsavel: string;
    FdataCompra: TDateTime;
    FemailEstabelecimento: string;
    FemailVendedor: string;
    FvalorCompra: Double;
    Fveiculo: TVeiculoEntradaEstoqueTerceiroEmplacadoModel;
  public
    property cpfOperadorResponsavel: string read FcpfOperadorResponsavel write FcpfOperadorResponsavel;
    property dataCompra: TDateTime read FdataCompra write FdataCompra;
    property emailEstabelecimento: string read FemailEstabelecimento write FemailEstabelecimento;
    property emailVendedor: string read FemailVendedor write FemailVendedor;
    property valorCompra: Double read FvalorCompra write FvalorCompra;
    property veiculo: TVeiculoEntradaEstoqueTerceiroEmplacadoModel read Fveiculo write Fveiculo;
  end;

implementation

end.
