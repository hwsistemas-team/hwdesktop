unit VeiculoModel;

interface

uses
  System.Classes;

type

  TRestricaoModel = class
  private
    FcodigoTipo: string;
    Ftipo: string;
  public
    property codigoTipo: string read FcodigoTipo write FcodigoTipo;
    property tipo: string read Ftipo write Ftipo;
  end;

  TVeiculoModel = class(TPersistent)
  private
    Fchassi: string;
    FdataPreCadastro: string;
    Fplaca: string;
    Frenavam: string;
    Frestricoes: TArray<TRestricaoModel>;
  public
    property chassi: string read Fchassi write Fchassi;
    property dataPreCadastro: string read FdataPreCadastro write FdataPreCadastro;
    property placa: string read Fplaca write Fplaca;
    property renavam: string read Frenavam write Frenavam;
    property restricoes: TArray<TRestricaoModel> read Frestricoes write Frestricoes;
  end;

implementation

end.
