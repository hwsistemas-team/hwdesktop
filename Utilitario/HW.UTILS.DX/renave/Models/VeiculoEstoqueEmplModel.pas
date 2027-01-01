unit VeiculoEstoqueEmplModel;

interface

uses
  System.Classes,
  Hw.Convert;

type
  TEntradaEstoqueEmplModel = class;
  TRestricaoInformativaEmplVeiculo = class;
  TConsignanteEmplModel = class;

  TVeiculoEstoqueEmplModel = class
  private
    Fchassi: string;
    FcodigoSegurancaCrv: string;
    FentradaEstoque: TEntradaEstoqueEmplModel;
    Festado: string;
    FidEstoque: Integer;
    FnumeroCrv: string;
    Fplaca: string;
    Frenavam: string;
    FrestricoesInformativasVeiculo: TArray<TRestricaoInformativaEmplVeiculo>;
    FtipoCrv: string;
  public
    property chassi: string read Fchassi write Fchassi;
    property codigoSegurancaCrv: string read FcodigoSegurancaCrv write FcodigoSegurancaCrv;
    property entradaEstoque: TEntradaEstoqueEmplModel read FentradaEstoque write FentradaEstoque;
    property estado: string read Festado write Festado;
    property idEstoque: Integer read FidEstoque write FidEstoque;
    property numeroCrv: string read FnumeroCrv write FnumeroCrv;
    property placa: string read Fplaca write Fplaca;
    property renavam: string read Frenavam write Frenavam;
    property restricoesInformativasVeiculo: TArray<TRestricaoInformativaEmplVeiculo> read FrestricoesInformativasVeiculo write FrestricoesInformativasVeiculo;
    property tipoCrv: string read FtipoCrv write FtipoCrv;
  end;

  TConsignanteEmplModel = class
  private
    FnumeroDocumento: string;
    FtipoDocumento: string;
  public
    [DBField('VEND_NUMERODOCUMENTO')]
    property numeroDocumento: string read FnumeroDocumento write FnumeroDocumento;
    [DBField('VEND_TIPODOCUMENTO')]
    property tipoDocumento: string read FtipoDocumento write FtipoDocumento;
  end;

  TEntradaEstoqueEmplModel = class(TPersistent)
  private
    Fconsignante: TConsignanteEmplModel;
    FcpfOperadorResponsavel: string;
    FdataHora: TDateTime;
    FdataHoraRegistro: TDateTime;
  published
    property consignante: TConsignanteEmplModel read Fconsignante write Fconsignante;
    property cpfOperadorResponsavel: string read FcpfOperadorResponsavel write FcpfOperadorResponsavel;
    property dataHora: TDateTime read FdataHora write FdataHora;
    property dataHoraRegistro: TDateTime read FdataHoraRegistro write FdataHoraRegistro;
  end;

  TRestricaoInformativaEmplVeiculo = class
  private
    FcodigoTipoRestricao: string;
    FtipoRestricao: string;
  public
    property codigoTipoRestricao: string read FcodigoTipoRestricao write FcodigoTipoRestricao;
    property tipoRestricao: string read FtipoRestricao write FtipoRestricao;
  end;
implementation

end.
