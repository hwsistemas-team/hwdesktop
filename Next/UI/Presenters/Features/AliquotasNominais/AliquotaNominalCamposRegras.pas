unit AliquotaNominalCamposRegras;

interface

uses
  AliquotaNominalEtdUnit, AliquotaNominalTypesUnit, TipoTributoEnumUnit, ValidationEntityOutputUnit;

type
  // Disponibilidade dos campos que dependem do tributo e do tipo de alíquota.
  TEstadoCamposAliquotaNominal = record
    // A CBS possui somente alíquota de referência.
    TipoAliquotaFixo: Boolean;
    TipoAliquota: TipoAliquotaNominalEnum;
    UfHabilitada: Boolean;
    MunicipioHabilitado: Boolean;
    class function De(ATributo: TipoTributoEnum;
      ATipo: TipoAliquotaNominalEnum): TEstadoCamposAliquotaNominal; static;
  end;

  // Conteúdo digitado no editor. A regra de negócio permanece no domínio; aqui só se converte o texto.
  TCamposAliquotaNominal = record
    TipoTributo: TipoTributoEnum;
    TipoAliquota: TipoAliquotaNominalEnum;
    CodigoUf: string;
    CodigoMunicipio: string;
    Aliquota: string;
    InicioVigencia: string;
    FimVigencia: string;
    FonteOficial: string;
    // False quando algum texto não pode ser convertido; o rascunho não é alterado nesse caso.
    function AplicarEm(const ARascunho: AliquotaNominalEtd;
      out AValidacao: ValidationEntityOutput): Boolean;
  end;

function TryLerDataAliquotaNominal(const ATexto: string; out AData: TDate): Boolean;
// Campo com máscara sem nenhum dígito.
function DataAliquotaNominalEmBranco(const ATexto: string): Boolean;
// Aceita vírgula ou ponto como separador decimal, com até quatro casas.
function TryLerAliquotaNominal(const ATexto: string; out AValor: Currency): Boolean;
function FormatarAliquotaNominal(AValor: Currency): string;

implementation

uses
  System.SysUtils, DateTimeServiceUnit, IntegerNullableUnit, DateAndTimeNullableUnit,
  AliquotaNominalMetadataUnit;

const
  CasasDecimaisAliquota = 4;

function FormatoAliquota: TFormatSettings;
begin
  Result := TFormatSettings.Create;
  Result.DecimalSeparator := ',';
  Result.ThousandSeparator := '.';
end;

class function TEstadoCamposAliquotaNominal.De(ATributo: TipoTributoEnum;
  ATipo: TipoAliquotaNominalEnum): TEstadoCamposAliquotaNominal;
begin
  Result.TipoAliquotaFixo := ATributo = tbtCBS;
  if Result.TipoAliquotaFixo then
    Result.TipoAliquota := tanReferencia
  else
    Result.TipoAliquota := ATipo;

  Result.UfHabilitada := (Result.TipoAliquota = tanPadrao) and (ATributo in [tbtIBSUF, tbtIBSMun]);
  Result.MunicipioHabilitado := (Result.TipoAliquota = tanPadrao) and (ATributo = tbtIBSMun);
end;

function TryLerDataAliquotaNominal(const ATexto: string; out AData: TDate): Boolean;
var
  Texto: string;
  Indice: Integer;
begin
  AData := 0;
  Result := False;
  Texto := Trim(ATexto);

  if (Length(Texto) <> 10) or (Texto[3] <> '/') or (Texto[6] <> '/') then
    Exit;

  for Indice := 1 to 10 do
    if (Indice <> 3) and (Indice <> 6) and not CharInSet(Texto[Indice], ['0'..'9']) then
      Exit;

  AData := DateService.FromLocalToDateDef(Texto, 0);
  Result := AData > 0;
end;

function DataAliquotaNominalEmBranco(const ATexto: string): Boolean;
var
  Indice: Integer;
begin
  for Indice := 1 to Length(ATexto) do
    if not CharInSet(ATexto[Indice], [' ', '/', '_']) then
      Exit(False);
  Result := True;
end;

function TryLerAliquotaNominal(const ATexto: string; out AValor: Currency): Boolean;
var
  Texto: string;
  Indice: Integer;
  PosicaoSeparador: Integer;
  Digitos: Integer;
begin
  AValor := 0;
  Result := False;
  Texto := StringReplace(Trim(ATexto), '.', ',', [rfReplaceAll]);

  PosicaoSeparador := 0;
  Digitos := 0;
  for Indice := 1 to Length(Texto) do
    if CharInSet(Texto[Indice], ['0'..'9']) then
      Inc(Digitos)
    else if (Texto[Indice] = ',') and (PosicaoSeparador = 0) then
      PosicaoSeparador := Indice
    else if not ((Texto[Indice] = '-') and (Indice = 1)) then
      Exit;

  if Digitos = 0 then
    Exit;

  // Casas além de quatro seriam arredondadas sem o usuário perceber.
  if (PosicaoSeparador > 0) and (Length(Texto) - PosicaoSeparador > CasasDecimaisAliquota) then
    Exit;

  Result := TryStrToCurr(Texto, AValor, FormatoAliquota);
end;

function FormatarAliquotaNominal(AValor: Currency): string;
begin
  Result := FormatCurr('0.0000', AValor, FormatoAliquota);
end;

function CodigoIbge(const ATexto: string): IntegerNullable;
var
  Codigo: Integer;
begin
  Codigo := StrToIntDef(Trim(ATexto), 0);
  if Codigo > 0 then
    Result := IntegerNullable.Create(Codigo)
  else
    Result := IntegerNullable.NullInstance;
end;

function TCamposAliquotaNominal.AplicarEm(const ARascunho: AliquotaNominalEtd;
  out AValidacao: ValidationEntityOutput): Boolean;
var
  Estado: TEstadoCamposAliquotaNominal;
  Valor: Currency;
  Inicio: TDate;
  Fim: TDate;
  FimVigenciaLida: DateTimeNullable;
begin
  AValidacao := ValidationEntityOutput.Create(TAliquotaNominalMetadata.GetMetadata);

  if Trim(Aliquota) = '' then
    AValidacao.Add('Aliquota', 'Informe a alíquota.')
  else if not TryLerAliquotaNominal(Aliquota, Valor) then
    AValidacao.Add('Aliquota', 'Informe uma alíquota numérica com até quatro casas decimais.');

  FimVigenciaLida := DateTimeNullable.NullInstance;
  if not DataAliquotaNominalEmBranco(FimVigencia) then
  begin
    if TryLerDataAliquotaNominal(FimVigencia, Fim) then
      FimVigenciaLida := DateTimeNullable.Create(Fim)
    else
      AValidacao.Add('FimVigencia', 'Informe uma data válida para o fim da vigência.');
  end;

  Result := AValidacao.IsValid and (ARascunho <> nil);
  if not Result then
    Exit;

  // Início ausente ou inválido vira zero e o domínio reporta o campo.
  if not TryLerDataAliquotaNominal(InicioVigencia, Inicio) then
    Inicio := 0;

  Estado := TEstadoCamposAliquotaNominal.De(TipoTributo, TipoAliquota);

  ARascunho.TipoTributo := TipoTributo;
  ARascunho.TipoAliquota := Estado.TipoAliquota;
  if Estado.UfHabilitada then
    ARascunho.CodigoUfIbge := CodigoIbge(CodigoUf)
  else
    ARascunho.CodigoUfIbge := IntegerNullable.NullInstance;
  if Estado.MunicipioHabilitado then
    ARascunho.CodigoMunIbge := CodigoIbge(CodigoMunicipio)
  else
    ARascunho.CodigoMunIbge := IntegerNullable.NullInstance;
  ARascunho.Aliquota := Valor;
  ARascunho.InicioVigencia := Inicio;
  ARascunho.FimVigencia := FimVigenciaLida;
  ARascunho.FonteOficial := Trim(FonteOficial);
end;

end.
