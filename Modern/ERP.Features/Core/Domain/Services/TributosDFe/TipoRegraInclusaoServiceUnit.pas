unit TipoRegraInclusaoServiceUnit;

interface

uses
  TipoRegraTributoDFeEnumUnit;

type
  TipoRegraInclusaoService = class
  public
    // So vale quando o tributo existe; a existencia vem do regime e do marco fiscal (LevaRtc).
    class function Padrao(AEmissaoPropria, ADevolucao, AEmInclusao,
      ATemOperacaoInterna: Boolean): TipoRegraTributoDFeEnum; static;
  end;

implementation

{ TipoRegraInclusaoService }

class function TipoRegraInclusaoService.Padrao(AEmissaoPropria, ADevolucao,
  AEmInclusao, ATemOperacaoInterna: Boolean): TipoRegraTributoDFeEnum;
var
  Automatica: Boolean;
begin
  if AEmissaoPropria then
    Automatica := (not ADevolucao) or AEmInclusao
  else
    Automatica := AEmInclusao and ATemOperacaoInterna;

  if Automatica then
    Result := tctAutomatica
  else
    Result := tctNenhuma;
end;

end.
