unit OperacoesInternasView;

interface

uses
  ConsultaBaseView, OperacaoInternaEtdUnit, TipoOperacaoInternaPadraoEnumUnit;

const
  ROTULOS_OP_INTERNA_PADRAO: array[TipoOperacaoInternaPadraoEnum] of string = (
    'NFC-e',
    'Nota de ajuste de ICMS ST (restituição/complemento)',
    'Nota de ajuste de estoque',
    'NFC-e complementar'
  );

type
  IOperacoesInternasView = interface(IConsultaBaseView)
    ['{7B4E2A91-3C8D-4F15-9A6E-2D0C8F4B1E73}']
    function AbrirEdicao(const AOperacao: OperacaoInternaEtd): Boolean;
    function AbrirInclusao: Boolean;
    procedure AtualizarIndicadoresPadrao;
    procedure AbrirVinculoTiposVendas(const AOperacaoInternaId: string);
  end;

function FormatarUsosOperacaoInternaPadrao(AUsos: TipoOperacaoInternaPadraoSet): string;

implementation

function FormatarUsosOperacaoInternaPadrao(AUsos: TipoOperacaoInternaPadraoSet): string;
var
  Tipo: TipoOperacaoInternaPadraoEnum;
begin
  Result := '';
  for Tipo := Low(TipoOperacaoInternaPadraoEnum) to High(TipoOperacaoInternaPadraoEnum) do
  begin
    if not (Tipo in AUsos) then
      Continue;

    if Result <> '' then
      Result := Result + ', ';
    Result := Result + ROTULOS_OP_INTERNA_PADRAO[Tipo];
  end;
end;

end.
