unit ValidarDevolucaoGruposRtcServiceUnit;

interface

uses
  SysUtils,
  TipoComunsUnit,
  ValidacaoOutputUnit,
  ISituacaoTributariaRepositoryUnit,
  TributoDFeIbsCbsEtdUnit,
  ExigenciaGruposRtcServiceUnit;

type
  DevolucaoRtcItem = record
  private
    FNumero: Integer;
    FDescricao: string;
    FIbsCbs: TributoDFeIbsCbsEtd;
  public
    class function Create(ANumero: Integer; const ADescricao: string;
      AIbsCbs: TributoDFeIbsCbsEtd): DevolucaoRtcItem; static;
    property Numero: Integer read FNumero;
    property Descricao: string read FDescricao;
    property IbsCbs: TributoDFeIbsCbsEtd read FIbsCbs;
  end;

  DevolucaoRtcItens = array of DevolucaoRtcItem;

  ValidarDevolucaoGruposRtcInput = record
  private
    FDevolucao: Boolean;
    FDataDocumento: TDate;
    FItens: DevolucaoRtcItens;
  public
    class function Create(ADevolucao: Boolean; ADataDocumento: TDate;
      const AItens: DevolucaoRtcItens): ValidarDevolucaoGruposRtcInput; static;
    property Devolucao: Boolean read FDevolucao;
    property DataDocumento: TDate read FDataDocumento;
    property Itens: DevolucaoRtcItens read FItens;
  end;

  IValidarDevolucaoGruposRtcService = interface
    ['{C7B4A1E2-3D5F-4B8C-9E6A-1F2D3C4B5A69}']
    function Executar(
      const AInput: ValidarDevolucaoGruposRtcInput): ValidacaoOutput;
  end;

  ValidarDevolucaoGruposRtcService = class(TInterfacedObject,
    IValidarDevolucaoGruposRtcService)
  private
    FSituacaoTributariaRepo: ISituacaoTributariaRepository;
  public
    constructor Create(ASituacaoTributariaRepo: ISituacaoTributariaRepository);
    destructor Destroy; override;
    function Executar(
      const AInput: ValidarDevolucaoGruposRtcInput): ValidacaoOutput;
  end;

implementation

uses
  TipoTributoEnumUnit,
  SituacaoTributariaEtdUnit;

{ DevolucaoRtcItem }

class function DevolucaoRtcItem.Create(ANumero: Integer;
  const ADescricao: string; AIbsCbs: TributoDFeIbsCbsEtd): DevolucaoRtcItem;
begin
  Result.FNumero := ANumero;
  Result.FDescricao := ADescricao;
  Result.FIbsCbs := AIbsCbs;
end;

{ ValidarDevolucaoGruposRtcInput }

class function ValidarDevolucaoGruposRtcInput.Create(ADevolucao: Boolean;
  ADataDocumento: TDate;
  const AItens: DevolucaoRtcItens): ValidarDevolucaoGruposRtcInput;
begin
  Result.FDevolucao := ADevolucao;
  Result.FDataDocumento := ADataDocumento;
  Result.FItens := AItens;
end;

{ ValidarDevolucaoGruposRtcService }

constructor ValidarDevolucaoGruposRtcService.Create(
  ASituacaoTributariaRepo: ISituacaoTributariaRepository);
begin
  inherited Create;
  FSituacaoTributariaRepo := ASituacaoTributariaRepo;
end;

destructor ValidarDevolucaoGruposRtcService.Destroy;
begin
  FSituacaoTributariaRepo := nil;
  inherited;
end;

function ValidarDevolucaoGruposRtcService.Executar(
  const AInput: ValidarDevolucaoGruposRtcInput): ValidacaoOutput;
var
  Grupos: array of ItemGruposRtc;
  Cst: SituacaoTributariaEtd;
  TemComGrupo, TemSemGrupo: Boolean;
  I: Integer;
begin
  Result := ValidacaoOutput.Create;

  if not AInput.Devolucao then
    Exit;

  SetLength(Grupos, Length(AInput.Itens));
  TemComGrupo := False;
  TemSemGrupo := False;

  for I := Low(AInput.Itens) to High(AInput.Itens) do
  begin
    if AInput.Itens[I].IbsCbs = nil then
      Grupos[I] := ExigenciaGruposRtcService.ItemDoContexto(nil, False, False, False)
    else
    begin
      Cst := FSituacaoTributariaRepo.ConsultarSituacaoTributariaPorCodigo(
        AInput.Itens[I].IbsCbs.Cst, tbtCBS, AInput.DataDocumento);
      Grupos[I] := ExigenciaGruposRtcService.ItemDoContexto(
        AInput.Itens[I].IbsCbs, not Cst.IsNull, Cst.InGrupoIbsCbs,
        Cst.InGrupoIbsCbsMono);
    end;

    if Grupos[I].CstExigeGIbsCbs then
      if Grupos[I].TemGIbsCbs then
        TemComGrupo := True
      else
        TemSemGrupo := True;
  end;

  if not (TemComGrupo and TemSemGrupo) then
    Exit;

  for I := Low(AInput.Itens) to High(AInput.Itens) do
    if Grupos[I].CstExigeGIbsCbs and (not Grupos[I].TemGIbsCbs) then
      Result.Add(ExigenciaGruposRtcService.IdentificacaoItem(
        AInput.Itens[I].Numero, AInput.Itens[I].Descricao) +
        ': devolução mistura itens com e sem o grupo gIBSCBS da nota de origem; ' +
        'emita devoluções separadas por nota de origem.');
end;

end.
