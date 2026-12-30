unit AliquotaNominalTypesUnit;

interface

uses
  DateAndTimeNullableUnit,
  TipoTributoEnumUnit;

type
  OrigemAliquotaNominalEnum = (oanNaoDefinida, oanApi, oanUsuario);
  TipoAliquotaNominalEnum = (tanNaoDefinido, tanReferencia, tanPadrao);

  TResultadoSalvarAliquotaNominalApi = record
  private
    FAplicado: Boolean;
    FExistiaAntes: Boolean;
    FInicioVigenciaAnterior: TDateTime;
    FFimVigenciaAnterior: DateTimeNullable;
    FMotivoIgnorado: string;
  public
    class function Aplicada(
      AExistiaAntes: Boolean;
      AInicioVigenciaAnterior: TDateTime;
      const AFimVigenciaAnterior: DateTimeNullable
    ): TResultadoSalvarAliquotaNominalApi; static;

    class function Ignorada(
      AExistiaAntes: Boolean;
      AInicioVigenciaAnterior: TDateTime;
      const AFimVigenciaAnterior: DateTimeNullable;
      const AMotivo: string
    ): TResultadoSalvarAliquotaNominalApi; static;

    property Aplicado: Boolean read FAplicado;
    property ExistiaAntes: Boolean read FExistiaAntes;
    property InicioVigenciaAnterior: TDateTime read FInicioVigenciaAnterior;
    property FimVigenciaAnterior: DateTimeNullable read FFimVigenciaAnterior;
    property MotivoIgnorado: string read FMotivoIgnorado;
  end;

const
  OrigemAliquotaNominalEnumDisplay: array[OrigemAliquotaNominalEnum] of string =
    ('Não definida', 'API', 'Usuário');

  TipoAliquotaNominalEnumDisplay: array[TipoAliquotaNominalEnum] of string =
    ('Não definido', 'Referência', 'Padrão');

function OrigemAliquotaNominalValida(ACodigo: Integer): Boolean;
function OrigemAliquotaNominalDeCodigo(ACodigo: Integer): OrigemAliquotaNominalEnum;
function DescricaoOrigemAliquotaNominal(AOrigem: OrigemAliquotaNominalEnum): string;

function TipoAliquotaNominalValido(ACodigo: Integer): Boolean;
function TipoAliquotaNominalDeCodigo(ACodigo: Integer): TipoAliquotaNominalEnum;
function DescricaoTipoAliquotaNominal(ATipo: TipoAliquotaNominalEnum): string;

function TipoTributoAliquotaNominalValido(ATipo: TipoTributoEnum): Boolean;
function TipoTributoAliquotaNominalCodigoValido(ACodigo: Integer): Boolean;
function TipoTributoAliquotaNominalDeCodigo(ACodigo: Integer): TipoTributoEnum;
function DescricaoTipoTributoAliquotaNominal(ATipo: TipoTributoEnum): string;

implementation

{ TResultadoSalvarAliquotaNominalApi }

class function TResultadoSalvarAliquotaNominalApi.Aplicada(
  AExistiaAntes: Boolean;
  AInicioVigenciaAnterior: TDateTime;
  const AFimVigenciaAnterior: DateTimeNullable
): TResultadoSalvarAliquotaNominalApi;
begin
  Result.FAplicado := True;
  Result.FExistiaAntes := AExistiaAntes;
  Result.FInicioVigenciaAnterior := AInicioVigenciaAnterior;
  Result.FFimVigenciaAnterior := AFimVigenciaAnterior;
  Result.FMotivoIgnorado := '';
end;

class function TResultadoSalvarAliquotaNominalApi.Ignorada(
  AExistiaAntes: Boolean;
  AInicioVigenciaAnterior: TDateTime;
  const AFimVigenciaAnterior: DateTimeNullable;
  const AMotivo: string
): TResultadoSalvarAliquotaNominalApi;
begin
  Result.FAplicado := False;
  Result.FExistiaAntes := AExistiaAntes;
  Result.FInicioVigenciaAnterior := AInicioVigenciaAnterior;
  Result.FFimVigenciaAnterior := AFimVigenciaAnterior;
  Result.FMotivoIgnorado := AMotivo;
end;

function OrigemAliquotaNominalValida(ACodigo: Integer): Boolean;
begin
  Result := (ACodigo = Ord(oanApi)) or (ACodigo = Ord(oanUsuario));
end;

function OrigemAliquotaNominalDeCodigo(ACodigo: Integer): OrigemAliquotaNominalEnum;
begin
  if OrigemAliquotaNominalValida(ACodigo) then
    Result := OrigemAliquotaNominalEnum(ACodigo)
  else
    Result := oanNaoDefinida;
end;

function DescricaoOrigemAliquotaNominal(AOrigem: OrigemAliquotaNominalEnum): string;
begin
  Result := OrigemAliquotaNominalEnumDisplay[AOrigem];
end;

function TipoAliquotaNominalValido(ACodigo: Integer): Boolean;
begin
  Result := (ACodigo = Ord(tanReferencia)) or (ACodigo = Ord(tanPadrao));
end;

function TipoAliquotaNominalDeCodigo(ACodigo: Integer): TipoAliquotaNominalEnum;
begin
  if TipoAliquotaNominalValido(ACodigo) then
    Result := TipoAliquotaNominalEnum(ACodigo)
  else
    Result := tanNaoDefinido;
end;

function DescricaoTipoAliquotaNominal(ATipo: TipoAliquotaNominalEnum): string;
begin
  Result := TipoAliquotaNominalEnumDisplay[ATipo];
end;

function TipoTributoAliquotaNominalValido(ATipo: TipoTributoEnum): Boolean;
begin
  Result := ATipo in [tbtCBS, tbtIBSUF, tbtIBSMun];
end;

function TipoTributoAliquotaNominalCodigoValido(ACodigo: Integer): Boolean;
begin
  Result := (ACodigo >= Ord(tbtCBS)) and (ACodigo <= Ord(tbtIBSMun));
end;

function TipoTributoAliquotaNominalDeCodigo(ACodigo: Integer): TipoTributoEnum;
begin
  if TipoTributoAliquotaNominalCodigoValido(ACodigo) then
    Result := TipoTributoEnum(ACodigo)
  else
    Result := tbtUnassigned;
end;

function DescricaoTipoTributoAliquotaNominal(ATipo: TipoTributoEnum): string;
begin
  Result := TipoTributoEnumDisplay[ATipo];
end;

end.
