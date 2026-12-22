unit ExecutorSincronizacaoUnit;

interface

uses
  IDataBaseConnectionUnit,
  IErrorLoggerUnit,
  IExecutorSincronizacaoUnit,
  ISincronizacaoConfiguracaoProviderUnit,
  ISincronizacaoEstadoRepositoryUnit,
  ISincronizacaoLockServiceUnit,
  ISincronizacaoUnit,
  SincronizacaoTypesUnit;

type
  TContextoSincronizacao = class(TInterfacedObject, IContextoSincronizacao)
  private
    FModo: TModoSincronizacao;
    FAgora: TDateTime;
    FChaveEstado: string;
    FEmpresaId: Integer;
    FLease: SincronizacaoLease;

    function GetModo: TModoSincronizacao;
    function GetAgora: TDateTime;
    function GetChaveEstado: string;
    function GetEmpresaId: Integer;
    function GetLease: SincronizacaoLease;
  public
    constructor Create(const AModo: TModoSincronizacao;
      const AAgora: TDateTime; const AChaveEstado: string;
      const AEmpresaId: Integer; const ALease: SincronizacaoLease);
  end;

  TExecutorSincronizacao = class(TInterfacedObject, IExecutorSincronizacao)
  private
    FConexao: IDataBaseConnection;
    FConfiguracao: ISincronizacaoConfiguracaoProvider;
    FEstado: ISincronizacaoEstadoRepository;
    FLockService: ISincronizacaoLockService;
    FConsumidor: ISincronizacao;
    FLogger: IErrorLogger;

    function PrecisaExecutar(
      const AConfig: TConfiguracaoRotinaSincronizacao;
      const AAgora: TDateTime): Boolean;
    procedure RegistrarFalha(
      var AFalhaRegistrada: Boolean;
      const AConfig: TConfiguracaoRotinaSincronizacao;
      const ALease: SincronizacaoLease;
      const ATentativa: TDateTime;
      const AResultado: TResultadoSincronizacao);
  public
    constructor Create(
      AConexao: IDataBaseConnection;
      AConfiguracao: ISincronizacaoConfiguracaoProvider;
      AEstado: ISincronizacaoEstadoRepository;
      ALockService: ISincronizacaoLockService;
      AConsumidor: ISincronizacao;
      ALogger: IErrorLogger);

    function Executar(const AModo: TModoSincronizacao):
      TResultadoSincronizacao;
  end;

implementation

uses
  SysUtils,
  ITransactionUnit;

{ TContextoSincronizacao }

constructor TContextoSincronizacao.Create(const AModo: TModoSincronizacao;
  const AAgora: TDateTime; const AChaveEstado: string;
  const AEmpresaId: Integer; const ALease: SincronizacaoLease);
begin
  inherited Create;
  FModo := AModo;
  FAgora := AAgora;
  FChaveEstado := AChaveEstado;
  FEmpresaId := AEmpresaId;
  FLease := ALease;
end;

function TContextoSincronizacao.GetModo: TModoSincronizacao;
begin
  Result := FModo;
end;

function TContextoSincronizacao.GetAgora: TDateTime;
begin
  Result := FAgora;
end;

function TContextoSincronizacao.GetChaveEstado: string;
begin
  Result := FChaveEstado;
end;

function TContextoSincronizacao.GetEmpresaId: Integer;
begin
  Result := FEmpresaId;
end;

function TContextoSincronizacao.GetLease: SincronizacaoLease;
begin
  Result := FLease;
end;

{ TExecutorSincronizacao }

constructor TExecutorSincronizacao.Create(
  AConexao: IDataBaseConnection;
  AConfiguracao: ISincronizacaoConfiguracaoProvider;
  AEstado: ISincronizacaoEstadoRepository;
  ALockService: ISincronizacaoLockService;
  AConsumidor: ISincronizacao;
  ALogger: IErrorLogger);
begin
  inherited Create;
  FConexao := AConexao;
  FConfiguracao := AConfiguracao;
  FEstado := AEstado;
  FLockService := ALockService;
  FConsumidor := AConsumidor;
  FLogger := ALogger;
end;

function TExecutorSincronizacao.PrecisaExecutar(
  const AConfig: TConfiguracaoRotinaSincronizacao;
  const AAgora: TDateTime): Boolean;
var
  Estado: TSincronizacaoEstado;
begin
  try
    Estado := FEstado.ObterEstado(AConfig.ChaveEstado, AConfig.EmpresaId);
  except
    on E: Exception do
    begin
      FLogger.LogError(Format(
        'marco fiscal: falha ao ler o estado da sincronizacao: %s', [E.Message]));
      Result := True;
      Exit;
    end;
  end;

  Result := AAgora >= Estado.ProximaExecucaoPrevista(AConfig);
end;

procedure TExecutorSincronizacao.RegistrarFalha(
  var AFalhaRegistrada: Boolean;
  const AConfig: TConfiguracaoRotinaSincronizacao;
  const ALease: SincronizacaoLease;
  const ATentativa: TDateTime;
  const AResultado: TResultadoSincronizacao);
var
  Transacao: ITransaction;
  AgoraConfirmacao: TDateTime;
  Gravou: Boolean;
begin
  if AFalhaRegistrada then
    Exit;

  if (AResultado.Tipo <> trsFalha) or ALease.IsNull then
    Exit;

  AFalhaRegistrada := True;
  AgoraConfirmacao := Now;

  try
    Transacao := FConexao.BeginTransaction;
    try
      try
        Gravou := FEstado.GravarFalhaSeDono(AConfig.ChaveEstado,
          AConfig.EmpresaId, ALease, ATentativa, AgoraConfirmacao,
          TipoResultadoSincronizacaoToString(AResultado.Tipo));

        if Gravou then
          Transacao.Commit
        else
          Transacao.Rollback;
      except
        Transacao.Rollback;
        raise;
      end;
    finally
      Transacao.FreeTransaction;
    end;
  except
    on E: Exception do
      FLogger.LogError(Format(
        'marco fiscal: falha ao registrar a tentativa: %s', [E.Message]));
  end;
end;

function TExecutorSincronizacao.Executar(
  const AModo: TModoSincronizacao): TResultadoSincronizacao;
var
  Config: TConfiguracaoRotinaSincronizacao;
  Agora: TDateTime;
  Lease: SincronizacaoLease;
  Resultado: TResultadoSincronizacao;
  FalhaRegistrada: Boolean;
  Contexto: IContextoSincronizacao;
  Transacao: ITransaction;
  Adquiriu: Boolean;
begin
  FalhaRegistrada := False;
  Agora := 0;
  Lease := SincronizacaoLease.NullInstance;
  Contexto := nil;

  try
    try
      Config := FConfiguracao.Obter;
      Agora := Now;

      if (AModo = msProgramado) and (not PrecisaExecutar(Config, Agora)) then
      begin
        Result := TResultadoSincronizacao.NaoExecutado(
          trsForaDaCadencia, 'Fora da cadencia.');
        Exit;
      end;

      Transacao := FConexao.BeginTransaction;
      try
        try
          Adquiriu := FLockService.TryAcquire(Config.ChaveEstado,
            Config.EmpresaId, Agora, Config.LeaseTTLMinutos, Lease);

          if Adquiriu then
            Transacao.Commit
          else
            Transacao.Rollback;
        except
          Transacao.Rollback;
          raise;
        end;
      finally
        Transacao.FreeTransaction;
      end;

      if not Adquiriu then
      begin
        Result := TResultadoSincronizacao.NaoExecutado(
          trsOutraInstancia, 'Outra instancia esta sincronizando.');
        Exit;
      end;

      if (AModo = msProgramado) and (not PrecisaExecutar(Config, Agora)) then
      begin
        Result := TResultadoSincronizacao.NaoExecutado(
          trsForaDaCadencia, 'Ja sincronizado por outra instancia.');
        Exit;
      end;

      Contexto := TContextoSincronizacao.Create(
        AModo, Agora, Config.ChaveEstado, Config.EmpresaId, Lease);

      Resultado := FConsumidor.Executar(Contexto);

      if Resultado.Tipo = trsFalha then
        RegistrarFalha(FalhaRegistrada, Config, Lease, Agora, Resultado);

      Result := Resultado;
    except
      on E: Exception do
      begin
        Resultado := TResultadoSincronizacao.Falha(
          'Falha na sincronizacao: ' + E.Message);
        FLogger.LogError(Format('marco fiscal: falha na sincronizacao: %s',
          [E.Message]));
        RegistrarFalha(FalhaRegistrada, Config, Lease, Agora, Resultado);
        Result := Resultado;
      end;
    end;
  finally
    Contexto := nil;

    if not Lease.IsNull then
    begin
      try
        Transacao := FConexao.BeginTransaction;
        try
          try
            FLockService.Release(Config.ChaveEstado, Config.EmpresaId,
              Lease, Now);
            Transacao.Commit;
          except
            Transacao.Rollback;
            raise;
          end;
        finally
          Transacao.FreeTransaction;
        end;
      except
        on E: Exception do
          FLogger.LogError(Format('marco fiscal: falha ao liberar o lease: %s',
            [E.Message]));
      end;
    end;
  end;
end;

end.
