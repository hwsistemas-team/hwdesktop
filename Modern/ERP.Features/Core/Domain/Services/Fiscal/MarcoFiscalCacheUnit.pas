unit MarcoFiscalCacheUnit;

interface

uses
  Classes,
  IMarcoFiscalCacheUnit,
  ISincronizacaoEstadoRepositoryUnit,
  ISincronizacaoConfiguracaoProviderUnit;

type
  TMarcoFiscalCache = class(TInterfacedObject, IMarcoFiscalCache)
  private
    FEstado: ISincronizacaoEstadoRepository;
    FConfiguracao: ISincronizacaoConfiguracaoProvider;
    FEntradas: TStringList;
    FEstadoLido: Boolean;
    FCursor: SmallInt;
    FUltimaSincronizacao: TDateTime;
    FValidadoEm: TDateTime;
    FValidoAte: TDateTime;

    procedure Limpar;
    function JanelaValida: Boolean;
  protected
    function Agora: TDateTime; virtual;
  public
    constructor Create(AEstado: ISincronizacaoEstadoRepository;
      AConfiguracao: ISincronizacaoConfiguracaoProvider);
    destructor Destroy; override;

    function TentarObter(const AChave: string;
      out AVigencias: TVigenciasMarcoFiscal): Boolean;
    procedure Guardar(const AChave: string;
      const AVigencias: TVigenciasMarcoFiscal);
  end;

implementation

uses
  SysUtils,
  SincronizacaoTypesUnit,
  MarcoFiscalConstantsUnit;

type
  TEntradaMarcoFiscal = class
  public
    Vigencias: TVigenciasMarcoFiscal;
  end;

{ TMarcoFiscalCache }

constructor TMarcoFiscalCache.Create(AEstado: ISincronizacaoEstadoRepository;
  AConfiguracao: ISincronizacaoConfiguracaoProvider);
begin
  inherited Create;
  FEstado := AEstado;
  FConfiguracao := AConfiguracao;
  FEntradas := TStringList.Create;
  FEntradas.CaseSensitive := True;
  FEntradas.Sorted := True;
end;

destructor TMarcoFiscalCache.Destroy;
begin
  if Assigned(FEntradas) then
    Limpar;
  FEntradas.Free;
  inherited;
end;

function TMarcoFiscalCache.Agora: TDateTime;
begin
  Result := Now;
end;

procedure TMarcoFiscalCache.Limpar;
var
  I: Integer;
begin
  for I := 0 to FEntradas.Count - 1 do
    FEntradas.Objects[I].Free;
  FEntradas.Clear;
end;

function TMarcoFiscalCache.JanelaValida: Boolean;
var
  AgoraLocal: TDateTime;
  Config: TConfiguracaoRotinaSincronizacao;
  Estado: TSincronizacaoEstado;
  Minutos, JanelaMinima, JanelaMaxima: Double;
begin
  AgoraLocal := Agora;

  if FEstadoLido and (AgoraLocal >= FValidadoEm) and (AgoraLocal < FValidoAte) then
  begin
    Result := True;
    Exit;
  end;

  try
    Config := FConfiguracao.Obter;
    Estado := FEstado.ObterEstado(Config.ChaveEstado, Config.EmpresaId);
  except
    // Sem o estado da sincronização não há como saber se o cache vale; o resolver lê direto do banco.
    Limpar;
    FEstadoLido := False;
    Result := False;
    Exit;
  end;

  if (not FEstadoLido) or (Estado.Cursor <> FCursor)
    or (Estado.UltimaSincronizacao <> FUltimaSincronizacao) then
    Limpar;

  FEstadoLido := True;
  FCursor := Estado.Cursor;
  FUltimaSincronizacao := Estado.UltimaSincronizacao;

  JanelaMinima := MARCO_FISCAL_CACHE_JANELA_MIN_MINUTOS;
  JanelaMaxima := Config.FrequenciaSucessoMinutos / 2;
  Minutos := (Estado.ProximaExecucaoPrevista(Config) - AgoraLocal) * MinsPerDay;

  if Minutos > JanelaMaxima then
    Minutos := JanelaMaxima;
  if Minutos < JanelaMinima then
    Minutos := JanelaMinima;

  FValidadoEm := AgoraLocal;
  FValidoAte := AgoraLocal + Minutos / MinsPerDay;
  Result := True;
end;

function TMarcoFiscalCache.TentarObter(const AChave: string;
  out AVigencias: TVigenciasMarcoFiscal): Boolean;
var
  Indice: Integer;
begin
  AVigencias.Producao := 0;
  AVigencias.Homologacao := 0;

  Result := JanelaValida;
  if not Result then
    Exit;

  Indice := FEntradas.IndexOf(AChave);
  Result := Indice >= 0;
  if Result then
    AVigencias := TEntradaMarcoFiscal(FEntradas.Objects[Indice]).Vigencias;
end;

procedure TMarcoFiscalCache.Guardar(const AChave: string;
  const AVigencias: TVigenciasMarcoFiscal);
var
  Indice: Integer;
begin
  if not FEstadoLido then
    Exit;

  Indice := FEntradas.IndexOf(AChave);
  if Indice < 0 then
    Indice := FEntradas.AddObject(AChave, TEntradaMarcoFiscal.Create);

  TEntradaMarcoFiscal(FEntradas.Objects[Indice]).Vigencias := AVigencias;
end;

end.
