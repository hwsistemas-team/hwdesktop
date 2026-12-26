unit RegimeSimplesTypesUnit;

interface

uses
  TipoComunsUnit,
  DateAndTimeNullableUnit;

type
  RegimeApuracaoSimples = (
    rasNaoDefinido = 0,
    rasIbsCbsNoDAS = 1,
    rasCbsNoDASIbsRegular = 2,
    rasAmbosRegulares = 3
  );

  TipoRegimeIbsCbsSimples = (
    trisNaoInformado = 0,
    trisSnRegimeRegular = 1,
    trisPendenteCrt1 = 2,
    trisPendenteCrt2 = 3,
    trisPendenteRegimeRegular = 4
  );

  EstadoVigenciaSimples = (evsFutura, evsIniciadaAberta, evsIniciadaComFim);

  ImpactoSalvarRegime = (isrNenhum, isrEncerraVigenciaIniciada, isrEncerraVigenciaManual, isrRemoveFimVigencia);

  SituacaoRegimeSimples = (srsDesligado, srsHabilitado, srsErro);

  ResultadoRegimeSimples = record
  private
    FSituacao: SituacaoRegimeSimples;
    FEmpresaId: Integer;
    FDataFiscal: TDate;
    FRegime: RegimeApuracaoSimples;
    FTpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
    FInicioVigencia: TDate;
    FFimVigencia: DateNullable;
    FMensagem: string;
    function GetHabilitado: Boolean;
  public
    class function CriarHabilitado(AEmpresaId: Integer; ADataFiscal: TDate;
      ARegime: RegimeApuracaoSimples; AInicioVigencia: TDate;
      const AFimVigencia: DateNullable;
      ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples): ResultadoRegimeSimples; static;
    class function CriarDesligado(AEmpresaId: Integer; ADataFiscal: TDate;
      const AMensagem: string): ResultadoRegimeSimples; static;
    class function CriarErro(AEmpresaId: Integer; ADataFiscal: TDate;
      const AMensagem: string): ResultadoRegimeSimples; static;

    property Situacao: SituacaoRegimeSimples read FSituacao;
    property EmpresaId: Integer read FEmpresaId;
    property DataFiscal: TDate read FDataFiscal;
    property Regime: RegimeApuracaoSimples read FRegime;
    property TpRegimeIbsCbs: TipoRegimeIbsCbsSimples read FTpRegimeIbsCbs;
    property InicioVigencia: TDate read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
    property Mensagem: string read FMensagem;
    property Habilitado: Boolean read GetHabilitado;
  end;

function RegimeApuracaoSimplesDeCodigo(ACodigo: Integer): RegimeApuracaoSimples;
function RegimeApuracaoSimplesCodigo(ARegime: RegimeApuracaoSimples): Integer;
function RegimeApuracaoSimplesDescricao(ARegime: RegimeApuracaoSimples): string;
function TipoRegimeIbsCbsSimplesDeCodigo(ACodigo: Integer): TipoRegimeIbsCbsSimples;
function TipoRegimeIbsCbsSimplesCodigo(ATipo: TipoRegimeIbsCbsSimples): Integer;
function TipoRegimeIbsCbsSimplesDescricao(ATipo: TipoRegimeIbsCbsSimples): string;
// Converte o campo REGIME do cadastro da empresa, que não tem valor para o CRT 4 (MEI).
function CrtDoRegimeDaEmpresa(const ARegimeEmpresa: string): Integer;

implementation

uses
  SysUtils;

function RegimeApuracaoSimplesDeCodigo(ACodigo: Integer): RegimeApuracaoSimples;
begin
  case ACodigo of
    1: Result := rasIbsCbsNoDAS;
    2: Result := rasCbsNoDASIbsRegular;
    3: Result := rasAmbosRegulares;
  else
    Result := rasNaoDefinido;
  end;
end;

function RegimeApuracaoSimplesCodigo(ARegime: RegimeApuracaoSimples): Integer;
begin
  Result := Ord(ARegime);
end;

function RegimeApuracaoSimplesDescricao(ARegime: RegimeApuracaoSimples): string;
begin
  case ARegime of
    rasIbsCbsNoDAS: Result := '1 - IBS/CBS no DAS';
    rasCbsNoDASIbsRegular: Result := '2 - IBS regular e CBS no DAS';
    rasAmbosRegulares: Result := '3 - IBS/CBS no regime regular';
  else
    Result := '';
  end;
end;

function TipoRegimeIbsCbsSimplesDeCodigo(ACodigo: Integer): TipoRegimeIbsCbsSimples;
begin
  case ACodigo of
    1: Result := trisSnRegimeRegular;
    2: Result := trisPendenteCrt1;
    3: Result := trisPendenteCrt2;
    4: Result := trisPendenteRegimeRegular;
  else
    Result := trisNaoInformado;
  end;
end;

function TipoRegimeIbsCbsSimplesCodigo(ATipo: TipoRegimeIbsCbsSimples): Integer;
begin
  Result := Ord(ATipo);
end;

function TipoRegimeIbsCbsSimplesDescricao(ATipo: TipoRegimeIbsCbsSimples): string;
begin
  case ATipo of
    trisSnRegimeRegular:
      Result := '1 - Regime Simples (CRT=1 ou 2), IBS/CBS no regime regular';
    trisPendenteCrt1:
      Result := '2 - Regime Normal (CRT=3), sem regime regular IBS/CBS, opção pendente CRT=1';
    trisPendenteCrt2:
      Result := '3 - Regime Normal (CRT=3), sem regime regular IBS/CBS, opção pendente CRT=2';
    trisPendenteRegimeRegular:
      Result := '4 - Regime Normal (CRT=3), IBS/CBS no regime regular, opção pendente CRT=1 ou 2';
  else
    Result := '';
  end;
end;

function CrtDoRegimeDaEmpresa(const ARegimeEmpresa: string): Integer;
var
  regimeEmpresa: string;
begin
  regimeEmpresa := UpperCase(Trim(ARegimeEmpresa));

  if regimeEmpresa = 'SIMPLES' then
    Result := 1
  else if Pos('SIMPLES / EXCESSO', regimeEmpresa) > 0 then
    Result := 2
  else
    Result := 3;
end;

{ ResultadoRegimeSimples }

class function ResultadoRegimeSimples.CriarHabilitado(AEmpresaId: Integer;
  ADataFiscal: TDate; ARegime: RegimeApuracaoSimples; AInicioVigencia: TDate;
  const AFimVigencia: DateNullable;
  ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples): ResultadoRegimeSimples;
begin
  Result.FSituacao := srsHabilitado;
  Result.FEmpresaId := AEmpresaId;
  Result.FDataFiscal := ADataFiscal;
  Result.FRegime := ARegime;
  Result.FTpRegimeIbsCbs := ATpRegimeIbsCbs;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
  Result.FMensagem := '';
end;

class function ResultadoRegimeSimples.CriarDesligado(AEmpresaId: Integer;
  ADataFiscal: TDate; const AMensagem: string): ResultadoRegimeSimples;
begin
  Result.FSituacao := srsDesligado;
  Result.FEmpresaId := AEmpresaId;
  Result.FDataFiscal := ADataFiscal;
  Result.FRegime := rasNaoDefinido;
  Result.FTpRegimeIbsCbs := trisNaoInformado;
  Result.FInicioVigencia := 0;
  Result.FFimVigencia := DateNullable.NullInstance();
  Result.FMensagem := AMensagem;
end;

class function ResultadoRegimeSimples.CriarErro(AEmpresaId: Integer;
  ADataFiscal: TDate; const AMensagem: string): ResultadoRegimeSimples;
begin
  Result.FSituacao := srsErro;
  Result.FEmpresaId := AEmpresaId;
  Result.FDataFiscal := ADataFiscal;
  Result.FRegime := rasNaoDefinido;
  Result.FTpRegimeIbsCbs := trisNaoInformado;
  Result.FInicioVigencia := 0;
  Result.FFimVigencia := DateNullable.NullInstance();
  Result.FMensagem := AMensagem;
end;

function ResultadoRegimeSimples.GetHabilitado: Boolean;
begin
  Result := FSituacao = srsHabilitado;
end;

end.
