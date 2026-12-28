unit SolicitacaoCancelamentoConsignadoModel;

interface

type
  TVeiculoCancelamentoConsignadoModel = class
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

  TSolicitacaoCancelamentoConsignadoModel = class
  private
    FcpfOperadorResponsavel: string;
    Fveiculo: TVeiculoCancelamentoConsignadoModel;
  published
    property cpfOperadorResponsavel: string read FcpfOperadorResponsavel write FcpfOperadorResponsavel;
    property veiculo: TVeiculoCancelamentoConsignadoModel read Fveiculo write Fveiculo;
  end;

implementation

end.
