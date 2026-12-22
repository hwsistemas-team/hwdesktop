unit ValidarIbsSimplesRegimeEmissaoServiceUnit;

interface

uses
  SysUtils,
  DoubleNullableUnit,
  RegimeSimplesTypesUnit,
  ValidacaoOutputUnit;

type
  IbsSimplesDocumentoItem = record
  private
    FNItem: Integer;
    FDescricao: string;
    FPIbsSN: DoubleNullable;
    FVIbsSN: DoubleNullable;
  public
    class function Create(ANItem: Integer; const ADescricao: string;
      const APIbsSN, AVIbsSN: DoubleNullable): IbsSimplesDocumentoItem; static;
    function InformaIbs: Boolean;
    property NItem: Integer read FNItem;
    property Descricao: string read FDescricao;
    property PIbsSN: DoubleNullable read FPIbsSN;
    property VIbsSN: DoubleNullable read FVIbsSN;
  end;

  IbsSimplesDocumentoItens = array of IbsSimplesDocumentoItem;

  ValidarIbsSimplesRegimeEmissaoInput = record
  private
    FCrt: Integer;
    FTpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
    FItens: IbsSimplesDocumentoItens;
    FVIbsSN: DoubleNullable;
  public
    class function Create(ACrt: Integer;
      ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
      const AItens: IbsSimplesDocumentoItens;
      const AVIbsSN: DoubleNullable): ValidarIbsSimplesRegimeEmissaoInput; static;
    property Crt: Integer read FCrt;
    property TpRegimeIbsCbs: TipoRegimeIbsCbsSimples read FTpRegimeIbsCbs;
    property Itens: IbsSimplesDocumentoItens read FItens;
    property VIbsSN: DoubleNullable read FVIbsSN;
  end;

  IValidarIbsSimplesRegimeEmissaoService = interface
    ['{52E8D59F-F717-48F8-95A3-6D14249068B4}']
    function Executar(
      const AInput: ValidarIbsSimplesRegimeEmissaoInput): ValidacaoOutput;
  end;

  ValidarIbsSimplesRegimeEmissaoService = class(TInterfacedObject,
    IValidarIbsSimplesRegimeEmissaoService)
  private
    function RegimeSomenteCbs(
      const AInput: ValidarIbsSimplesRegimeEmissaoInput): Boolean;
    function DescricaoRegime(ACrt: Integer;
      ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples): string;
    function DescricaoItensComIbs(
      const AItens: IbsSimplesDocumentoItens): string;
  public
    function Executar(
      const AInput: ValidarIbsSimplesRegimeEmissaoInput): ValidacaoOutput;
  end;

implementation

{ IbsSimplesDocumentoItem }

class function IbsSimplesDocumentoItem.Create(ANItem: Integer;
  const ADescricao: string;
  const APIbsSN, AVIbsSN: DoubleNullable): IbsSimplesDocumentoItem;
begin
  Result.FNItem := ANItem;
  Result.FDescricao := ADescricao;
  Result.FPIbsSN := APIbsSN;
  Result.FVIbsSN := AVIbsSN;
end;

function IbsSimplesDocumentoItem.InformaIbs: Boolean;
begin
  Result := ((not FPIbsSN.IsNull) and (FPIbsSN.Value > 0)) or
    ((not FVIbsSN.IsNull) and (FVIbsSN.Value > 0));
end;

{ ValidarIbsSimplesRegimeEmissaoInput }

class function ValidarIbsSimplesRegimeEmissaoInput.Create(ACrt: Integer;
  ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
  const AItens: IbsSimplesDocumentoItens;
  const AVIbsSN: DoubleNullable): ValidarIbsSimplesRegimeEmissaoInput;
begin
  Result.FCrt := ACrt;
  Result.FTpRegimeIbsCbs := ATpRegimeIbsCbs;
  Result.FItens := AItens;
  Result.FVIbsSN := AVIbsSN;
end;

{ ValidarIbsSimplesRegimeEmissaoService }

function ValidarIbsSimplesRegimeEmissaoService.DescricaoRegime(ACrt: Integer;
  ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples): string;
begin
  if ATpRegimeIbsCbs = trisNaoInformado then
    Result := Format('CRT %d, sem tipo de regime IBS/CBS informado', [ACrt])
  else
    Result := Format('CRT %d, tipo de regime IBS/CBS %d',
      [ACrt, TipoRegimeIbsCbsSimplesCodigo(ATpRegimeIbsCbs)]);
end;

function ValidarIbsSimplesRegimeEmissaoService.DescricaoItensComIbs(
  const AItens: IbsSimplesDocumentoItens): string;
var
  I: Integer;
begin
  Result := '';
  for I := Low(AItens) to High(AItens) do
    if AItens[I].InformaIbs then
    begin
      if Result <> '' then
        Result := Result + '; ';
      Result := Result + Format('%d - %s',
        [AItens[I].NItem, AItens[I].Descricao]);
    end;
end;

function ValidarIbsSimplesRegimeEmissaoService.RegimeSomenteCbs(
  const AInput: ValidarIbsSimplesRegimeEmissaoInput): Boolean;
begin
  Result := ((AInput.Crt = 2) and (AInput.TpRegimeIbsCbs = trisNaoInformado)) or
    ((AInput.Crt = 3) and (AInput.TpRegimeIbsCbs = trisPendenteCrt2));
end;

function ValidarIbsSimplesRegimeEmissaoService.Executar(
  const AInput: ValidarIbsSimplesRegimeEmissaoInput): ValidacaoOutput;
var
  ItensComIbs: string;
begin
  Result := ValidacaoOutput.Create;

  if not RegimeSomenteCbs(AInput) then
    Exit;

  ItensComIbs := DescricaoItensComIbs(AInput.Itens);
  if ItensComIbs <> '' then
  begin
    Result.Add(Format(
      'O IBS do Simples Nacional informado nos itens não é compatível com o ' +
      'regime atual do emitente (%s, que comporta somente a CBS do Simples ' +
      'Nacional). Itens: %s.',
      [DescricaoRegime(AInput.Crt, AInput.TpRegimeIbsCbs), ItensComIbs]));
    Exit;
  end;

  if (not AInput.VIbsSN.IsNull) and (AInput.VIbsSN.Value > 0) then
    Result.Add(Format(
      'O IBS do Simples Nacional informado no total do documento não é ' +
      'compatível com o regime atual do emitente (%s, que comporta somente a ' +
      'CBS do Simples Nacional).',
      [DescricaoRegime(AInput.Crt, AInput.TpRegimeIbsCbs)]));
end;

end.
