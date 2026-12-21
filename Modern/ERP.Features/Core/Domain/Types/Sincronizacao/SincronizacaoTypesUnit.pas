unit SincronizacaoTypesUnit;

interface

uses
  SysUtils;

type
  TModoSincronizacao = (msProgramado, msDireto);

  TTipoResultadoSincronizacao = (
    trsSincronizado,
    trsSemNovidades,
    trsForaDaCadencia,
    trsOutraInstancia,
    trsFalha
  );

  TResultadoSincronizacao = record
  private
    FSucesso: Boolean;
    FExecutou: Boolean;
    FTipo: TTipoResultadoSincronizacao;
    FMensagem: string;
    FRegistrosAplicados: Integer;
    FRelogioLogico: SmallInt;
    FUltimaSincronizacao: TDateTime;
  public
    class function Sincronizado(
      const ARegistrosAplicados: Integer;
      const ARelogioLogico: SmallInt;
      const AUltimaSincronizacao: TDateTime
    ): TResultadoSincronizacao; static;

    class function SemNovidades(
      const ARelogioLogico: SmallInt;
      const AUltimaSincronizacao: TDateTime
    ): TResultadoSincronizacao; static;

    class function NaoExecutado(
      const ATipo: TTipoResultadoSincronizacao;
      const AMensagem: string
    ): TResultadoSincronizacao; static;

    class function Falha(
      const AMensagem: string
    ): TResultadoSincronizacao; static;

    property Sucesso: Boolean read FSucesso;
    property Executou: Boolean read FExecutou;
    property Tipo: TTipoResultadoSincronizacao read FTipo;
    property Mensagem: string read FMensagem;
    property RegistrosAplicados: Integer read FRegistrosAplicados;
    property RelogioLogico: SmallInt read FRelogioLogico;
    property UltimaSincronizacao: TDateTime read FUltimaSincronizacao;
  end;

  SincronizacaoLease = record
  private
    FToken: string;
    FExpiraEm: TDateTime;
  public
    class function NullInstance: SincronizacaoLease; static;
    class function Create(const AToken: string;
      const AExpiraEm: TDateTime): SincronizacaoLease; static;

    function IsNull: Boolean;
    property Token: string read FToken;
    property ExpiraEm: TDateTime read FExpiraEm;
  end;

  TConfiguracaoRotinaSincronizacao = record
  public
    ChaveEstado: string;
    EmpresaId: Integer;
    FrequenciaSucessoMinutos: Integer;
    FrequenciaFalhaMinutos: Integer;
    LeaseTTLMinutos: Integer;
    TimeoutConexaoMs: Integer;
    TimeoutRespostaMs: Integer;
    TamanhoPagina: Integer;
  end;

  TSincronizacaoEstado = record
  private
    FCursor: SmallInt;
    FUltimaSincronizacao: TDateTime;
    FUltimaTentativa: TDateTime;
    FResultado: string;
  public
    class function Vazio: TSincronizacaoEstado; static;
    class function Create(const ACursor: SmallInt;
      const AUltimaSincronizacao, AUltimaTentativa: TDateTime;
      const AResultado: string): TSincronizacaoEstado; static;

    function ProximaExecucaoPrevista(
      const AConfig: TConfiguracaoRotinaSincronizacao): TDateTime;

    property Cursor: SmallInt read FCursor;
    property UltimaSincronizacao: TDateTime read FUltimaSincronizacao;
    property UltimaTentativa: TDateTime read FUltimaTentativa;
    property Resultado: string read FResultado;
  end;

  ESincronizacao = class(Exception);
  ESincronizacaoEstadoInvalido = class(ESincronizacao);
  ESincronizacaoLeasePerdido = class(ESincronizacao);

function ModoSincronizacaoFromString(const AValor: string;
  out AModo: TModoSincronizacao): Boolean;
function ModoSincronizacaoToString(const AModo: TModoSincronizacao): string;
function TipoResultadoSincronizacaoToString(
  const ATipo: TTipoResultadoSincronizacao): string;

implementation

uses
  DateUtils;

{ TResultadoSincronizacao }

class function TResultadoSincronizacao.Sincronizado(
  const ARegistrosAplicados: Integer;
  const ARelogioLogico: SmallInt;
  const AUltimaSincronizacao: TDateTime
): TResultadoSincronizacao;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.FSucesso := True;
  Result.FExecutou := True;
  Result.FTipo := trsSincronizado;
  Result.FRegistrosAplicados := ARegistrosAplicados;
  Result.FRelogioLogico := ARelogioLogico;
  Result.FUltimaSincronizacao := AUltimaSincronizacao;
end;

class function TResultadoSincronizacao.SemNovidades(
  const ARelogioLogico: SmallInt;
  const AUltimaSincronizacao: TDateTime
): TResultadoSincronizacao;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.FSucesso := True;
  Result.FExecutou := True;
  Result.FTipo := trsSemNovidades;
  Result.FRelogioLogico := ARelogioLogico;
  Result.FUltimaSincronizacao := AUltimaSincronizacao;
end;

class function TResultadoSincronizacao.NaoExecutado(
  const ATipo: TTipoResultadoSincronizacao;
  const AMensagem: string
): TResultadoSincronizacao;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.FSucesso := ATipo <> trsFalha;
  Result.FExecutou := False;
  Result.FTipo := ATipo;
  Result.FMensagem := AMensagem;
end;

class function TResultadoSincronizacao.Falha(
  const AMensagem: string
): TResultadoSincronizacao;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.FSucesso := False;
  Result.FExecutou := False;
  Result.FTipo := trsFalha;
  Result.FMensagem := AMensagem;
end;

{ SincronizacaoLease }

class function SincronizacaoLease.NullInstance: SincronizacaoLease;
begin
  Result.FToken := '';
  Result.FExpiraEm := 0;
end;

class function SincronizacaoLease.Create(const AToken: string;
  const AExpiraEm: TDateTime): SincronizacaoLease;
begin
  Result.FToken := AToken;
  Result.FExpiraEm := AExpiraEm;
end;

function SincronizacaoLease.IsNull: Boolean;
begin
  Result := FToken = '';
end;

{ TSincronizacaoEstado }

class function TSincronizacaoEstado.Vazio: TSincronizacaoEstado;
begin
  Result := TSincronizacaoEstado.Create(0, 0, 0, '');
end;

class function TSincronizacaoEstado.Create(const ACursor: SmallInt;
  const AUltimaSincronizacao, AUltimaTentativa: TDateTime;
  const AResultado: string): TSincronizacaoEstado;
begin
  Result.FCursor := ACursor;
  Result.FUltimaSincronizacao := AUltimaSincronizacao;
  Result.FUltimaTentativa := AUltimaTentativa;
  Result.FResultado := AResultado;
end;

function TSincronizacaoEstado.ProximaExecucaoPrevista(
  const AConfig: TConfiguracaoRotinaSincronizacao): TDateTime;
var
  UltimaTentativaFalhou: Boolean;
begin
  // Resultado so desempata quando os instantes da tentativa e do sucesso coincidem.
  UltimaTentativaFalhou := (FUltimaTentativa > FUltimaSincronizacao) or
    ((FUltimaSincronizacao > 0) and
     (FUltimaTentativa = FUltimaSincronizacao) and
     (FResultado = 'falha'));

  if UltimaTentativaFalhou then
    Result := IncMinute(FUltimaTentativa, AConfig.FrequenciaFalhaMinutos)
  else if FUltimaSincronizacao <= 0 then
    Result := 0
  else
    Result := IncMinute(FUltimaSincronizacao, AConfig.FrequenciaSucessoMinutos);
end;

function ModoSincronizacaoFromString(const AValor: string;
  out AModo: TModoSincronizacao): Boolean;
var
  Valor: string;
begin
  Valor := LowerCase(Trim(AValor));
  Result := True;

  if Valor = 'programado' then
    AModo := msProgramado
  else if Valor = 'direto' then
    AModo := msDireto
  else
    Result := False;
end;

function ModoSincronizacaoToString(const AModo: TModoSincronizacao): string;
begin
  case AModo of
    msProgramado: Result := 'programado';
    msDireto: Result := 'direto';
  end;
end;

function TipoResultadoSincronizacaoToString(
  const ATipo: TTipoResultadoSincronizacao): string;
begin
  case ATipo of
    trsSincronizado: Result := 'sincronizado';
    trsSemNovidades: Result := 'sem_novidades';
    trsForaDaCadencia: Result := 'fora_da_cadencia';
    trsOutraInstancia: Result := 'outra_instancia';
    trsFalha: Result := 'falha';
  end;
end;

end.
