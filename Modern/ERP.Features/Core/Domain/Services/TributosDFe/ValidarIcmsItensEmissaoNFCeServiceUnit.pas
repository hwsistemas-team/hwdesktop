unit ValidarIcmsItensEmissaoNFCeServiceUnit;

interface

uses
  SysUtils,
  ValidacaoOutputUnit;

type
  IcmsDocumentoNFCeItem = record
  private
    FNItem: Integer;
    FDescricao: string;
    FTipoItem: string;
    FCst: string;
    FCsosn: string;
  public
    class function Create(ANItem: Integer; const ADescricao, ATipoItem, ACst,
      ACsosn: string): IcmsDocumentoNFCeItem; static;
    function EhProduto: Boolean;
    property NItem: Integer read FNItem;
    property Descricao: string read FDescricao;
    property TipoItem: string read FTipoItem;
    property Cst: string read FCst;
    property Csosn: string read FCsosn;
  end;

  IcmsDocumentoNFCeItens = array of IcmsDocumentoNFCeItem;

  ValidarIcmsItensEmissaoNFCeInput = record
  private
    FCrt: Integer;
    FItens: IcmsDocumentoNFCeItens;
  public
    class function Create(ACrt: Integer;
      const AItens: IcmsDocumentoNFCeItens): ValidarIcmsItensEmissaoNFCeInput; static;
    property Crt: Integer read FCrt;
    property Itens: IcmsDocumentoNFCeItens read FItens;
  end;

  IValidarIcmsItensEmissaoNFCeService = interface
    ['{449BA159-7999-43FE-A76D-F9E12CD92FDD}']
    function Executar(
      const AInput: ValidarIcmsItensEmissaoNFCeInput): ValidacaoOutput;
  end;

  ValidarIcmsItensEmissaoNFCeService = class(TInterfacedObject,
    IValidarIcmsItensEmissaoNFCeService)
  public
    function Executar(
      const AInput: ValidarIcmsItensEmissaoNFCeInput): ValidacaoOutput;
  end;

implementation

{ IcmsDocumentoNFCeItem }

class function IcmsDocumentoNFCeItem.Create(ANItem: Integer;
  const ADescricao, ATipoItem, ACst, ACsosn: string): IcmsDocumentoNFCeItem;
begin
  Result.FNItem := ANItem;
  Result.FDescricao := ADescricao;
  Result.FTipoItem := ATipoItem;
  Result.FCst := ACst;
  Result.FCsosn := ACsosn;
end;

function IcmsDocumentoNFCeItem.EhProduto: Boolean;
begin
  Result := SameText(Trim(FTipoItem), 'P');
end;

{ ValidarIcmsItensEmissaoNFCeInput }

class function ValidarIcmsItensEmissaoNFCeInput.Create(ACrt: Integer;
  const AItens: IcmsDocumentoNFCeItens): ValidarIcmsItensEmissaoNFCeInput;
begin
  Result.FCrt := ACrt;
  Result.FItens := AItens;
end;

{ ValidarIcmsItensEmissaoNFCeService }

function ValidarIcmsItensEmissaoNFCeService.Executar(
  const AInput: ValidarIcmsItensEmissaoNFCeInput): ValidacaoOutput;
var
  I: Integer;
  Item: IcmsDocumentoNFCeItem;
begin
  Result := ValidacaoOutput.Create;

  if not (AInput.Crt in [2, 3]) then
    Exit;

  for I := Low(AInput.Itens) to High(AInput.Itens) do
  begin
    Item := AInput.Itens[I];
    if not Item.EhProduto then
      Continue;

    if (Trim(Item.Cst) = '') and (Trim(Item.Csosn) <> '') then
      Result.Add(Format(
        'Item %d - %s: CST do ICMS não informado e CSOSN %s preenchido. ' +
        'Para a NFC-e com CRT %d o ICMS do produto deve ser informado por CST.',
        [Item.NItem, Item.Descricao, Item.Csosn, AInput.Crt]))
    else if Trim(Item.Cst) = '' then
      Result.Add(Format(
        'Item %d - %s: CST do ICMS não informado. Para a NFC-e com CRT %d ' +
        'o ICMS do produto deve ser informado por CST.',
        [Item.NItem, Item.Descricao, AInput.Crt]))
    else if Trim(Item.Csosn) <> '' then
      Result.Add(Format(
        'Item %d - %s: CSOSN %s preenchido. Para a NFC-e com CRT %d o ICMS ' +
        'do produto deve ser informado por CST, não por CSOSN.',
        [Item.NItem, Item.Descricao, Item.Csosn, AInput.Crt]));
  end;
end;

end.
