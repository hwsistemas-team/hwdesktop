unit TipoRegraInclusaoServiceUnit;

interface

uses
  TipoRegraTributoDFeEnumUnit;

type
  TipoRegraInclusaoService = class
  public
    // Tipo de calculo do item que ainda nao tem registro de IBS/CBS.
    class function Padrao(AEmissaoPropria, ADevolucao, AEmInclusao,
      ATemOperacaoInterna, AVeiculo, ADespesa: Boolean): TipoRegraTributoDFeEnum; static;
  end;

implementation

{ TipoRegraInclusaoService }

class function TipoRegraInclusaoService.Padrao(AEmissaoPropria, ADevolucao,
  AEmInclusao, ATemOperacaoInterna, AVeiculo, ADespesa: Boolean): TipoRegraTributoDFeEnum;
var
  Automatica: Boolean;
begin
  if AEmissaoPropria then
    Automatica := (not ADevolucao) or AEmInclusao
  else
    // Veiculo e despesa de terceiro dependem do recalculo em Automatica para gravar o IBS/CBS.
    // Eu comentei Veiculos e Despesa, parece haver uma confusao do uso desse Tipo
    Automatica := {AVeiculo or ADespesa or} (AEmInclusao and ATemOperacaoInterna);

  if Automatica then
    Result := tctAutomatica
  else
    Result := tctNenhuma;
end;

end.
