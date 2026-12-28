unit NextCallMarcoFiscal;

interface

uses
  System.SysUtils,
  HwNextCallFormat,
  NextCallContract,
  IExecutorSincronizacaoUnit,
  SincronizacaoTypesUnit;

type
  TNextCallMarcoFiscal = class(TNextCallBase)
  private
    FExecutor: IExecutorSincronizacao;
  protected
    function OperationId: string; override;
    function AcceptsVersion(const AVersion: Integer): Boolean; override;
    procedure Run(const AParams: INextCallParams;
      const AReply: INextCallResponse;
      const ACallback: INextCallCallback); override;
  public
    constructor Create(const AExecutor: IExecutorSincronizacao);
  end;

implementation

const
  MENSAGEM_MODO_INVALIDO =
    'Parametro "modo" ausente ou invalido; use "programado" ou "direto".';

constructor TNextCallMarcoFiscal.Create(
  const AExecutor: IExecutorSincronizacao);
begin
  inherited Create;
  FExecutor := AExecutor;
end;

function TNextCallMarcoFiscal.OperationId: string;
begin
  Result := 'marco.fiscal.sincronizar';
end;

function TNextCallMarcoFiscal.AcceptsVersion(const AVersion: Integer): Boolean;
begin
  Result := AVersion = 1;
end;

procedure TNextCallMarcoFiscal.Run(const AParams: INextCallParams;
  const AReply: INextCallResponse; const ACallback: INextCallCallback);
var
  Modo: TModoSincronizacao;
  ModoValido: Boolean;
  Resultado: TResultadoSincronizacao;
begin
  ModoValido := False;
  if AParams <> nil then
  begin
    if AParams.HasKey('modo') then
      ModoValido := ModoSincronizacaoFromString(AParams.AsString('modo'), Modo);
  end;

  if not ModoValido then
  begin
    AReply.Fail(MENSAGEM_MODO_INVALIDO);
    Exit;
  end;

  try
    Resultado := FExecutor.Executar(Modo);
  except
    on E: Exception do
      Resultado := TResultadoSincronizacao.Falha(E.Message);
  end;

  if Resultado.Sucesso then
    AReply.SetSuccess(True)
  else
    AReply.Fail(Resultado.Mensagem);

  AReply.AddAsText('resultado',
    TipoResultadoSincronizacaoToString(Resultado.Tipo));
  AReply.AddAsText('mensagem', Resultado.Mensagem);
  AReply.AddAsInteger('executou', Ord(Resultado.Executou));
  AReply.AddAsInteger('registros_aplicados', Resultado.RegistrosAplicados);
  AReply.AddAsInteger('relogio_logico', Resultado.RelogioLogico);
  AReply.AddAsDateTime('ultima_sincronizacao', Resultado.UltimaSincronizacao);
end;

end.
