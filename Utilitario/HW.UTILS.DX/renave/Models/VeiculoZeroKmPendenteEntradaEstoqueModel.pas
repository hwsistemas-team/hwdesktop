unit VeiculoZeroKmPendenteEntradaEstoqueModel;

interface

uses
  System.Classes;

type

  TVeiculoZeroKmPendenteEntradaEstoqueModel = class(TPersistent)
  private
    Fchassi: string;
    FdataHoraCadastro: TDateTime;
    FveiculoAcabado: Boolean;
  published
    property chassi: string read Fchassi write Fchassi;
    property dataHoraCadastro: TDateTime read FdataHoraCadastro write FdataHoraCadastro;
    property veiculoAcabado: Boolean read FveiculoAcabado write FveiculoAcabado;
  end;

implementation

end.
