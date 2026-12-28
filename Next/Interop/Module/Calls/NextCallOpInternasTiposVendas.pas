unit NextCallOpInternasTiposVendas;

interface

uses
  HwNextCallFormat,
  NextCallContract,
  OpInternasTiposVendasView;

const
  NEXT_CALL_OP_INTERNAS_VINCULAR_TIPO_VENDA = 'operacoes.internas.vincular_tipo_venda';

type
  TNextCallOpInternasTiposVendas = class(TNextCallBase)
  private
    FLauncher: IOpInternasTiposVendasLauncher;
  protected
    function OperationId: string; override;
    function AcceptsVersion(const AVersion: Integer): Boolean; override;
    procedure Run(const AParams: INextCallParams;
      const AReply: INextCallResponse;
      const ACallback: INextCallCallback); override;
  public
    constructor Create(const ALauncher: IOpInternasTiposVendasLauncher);
  end;

implementation

uses
  System.SysUtils;

constructor TNextCallOpInternasTiposVendas.Create(const ALauncher: IOpInternasTiposVendasLauncher);
begin
  inherited Create;
  if ALauncher = nil then
    raise Exception.Create('O lançador de vínculos de operações internas não foi informado.');

  FLauncher := ALauncher;
end;

function TNextCallOpInternasTiposVendas.OperationId: string;
begin
  Result := NEXT_CALL_OP_INTERNAS_VINCULAR_TIPO_VENDA;
end;

function TNextCallOpInternasTiposVendas.AcceptsVersion(const AVersion: Integer): Boolean;
begin
  Result := AVersion = 1;
end;

procedure TNextCallOpInternasTiposVendas.Run(const AParams: INextCallParams;
  const AReply: INextCallResponse; const ACallback: INextCallCallback);
var
  CodTipoInt64: Int64;
  TipoVenda: string;
begin
  if (AParams = nil) or (not AParams.HasKey('cod_tipo')) or (not AParams.HasKey('tipo')) then
  begin
    AReply.Fail('Parâmetros "cod_tipo" e "tipo" são obrigatórios.');
    Exit;
  end;

  try
    CodTipoInt64 := AParams.AsInteger('cod_tipo');
    TipoVenda := Trim(string(AParams.AsString('tipo')));
    if (CodTipoInt64 <= 0) or (CodTipoInt64 > High(Integer)) or (TipoVenda = '') then
    begin
      AReply.Fail('Parâmetros "cod_tipo" ou "tipo" inválidos.');
      Exit;
    end;

    FLauncher.AbrirPorTipoVenda(Integer(CodTipoInt64), TipoVenda);
    AReply.SetSuccess(True);
  except
    on E: Exception do
      AReply.Fail(E.Message);
  end;
end;

end.
