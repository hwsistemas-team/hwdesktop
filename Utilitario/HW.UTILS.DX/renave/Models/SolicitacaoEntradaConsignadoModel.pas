unit SolicitacaoEntradaConsignadoModel;

interface

type
  TVeiculoEntradaConsignadoModel = class
  private
    Fchassi: string;
    FcodigoSegurancaCrv: string;
    FdocumentoProprietarioAtual: string;
    FnumeroCrv: string;
    Fplaca: string;
    Frenavam: string;
    FtipoCrv: string;
    FtipoDocumentoProprietarioAtual: string;
  published
    property chassi: string read Fchassi write Fchassi;
    property codigoSegurancaCrv: string read FcodigoSegurancaCrv write FcodigoSegurancaCrv;
    property documentoProprietarioAtual: string read FdocumentoProprietarioAtual write FdocumentoProprietarioAtual;
    property numeroCrv: string read FnumeroCrv write FnumeroCrv;
    property placa: string read Fplaca write Fplaca;
    property renavam: string read Frenavam write Frenavam;
    property tipoCrv: string read FtipoCrv write FtipoCrv;
    property tipoDocumentoProprietarioAtual: string read FtipoDocumentoProprietarioAtual write FtipoDocumentoProprietarioAtual;
  end;

  TSolicitacaoEntradaConsignadoModel = class
  private
    FcpfOperadorResponsavel: string;
    Fveiculo: TVeiculoEntradaConsignadoModel;
  published
    property cpfOperadorResponsavel: string read FcpfOperadorResponsavel write FcpfOperadorResponsavel;
    property veiculo: TVeiculoEntradaConsignadoModel read Fveiculo write Fveiculo;
  end;

implementation

end.
