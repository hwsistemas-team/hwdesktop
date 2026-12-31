// Delphi Rio
unit AliquotaNominalApiReaderUnit;

interface

uses
  System.SysUtils,
  IHttpJsonClientUnit,
  IAliquotaNominalApiReaderUnit,
  AliquotaNominalEtdUnit;

type
  AliquotaNominalApiReader = class(TInterfacedObject, IAliquotaNominalApiReader)
  private
    FHttp: IHttpJsonClient;
    FBaseUrl: string;
    FToken: string;
    FDatabase: string;

    function RemoverBarraFinal(const AUrl: string): string;
    procedure ValidarConfiguracao;
    procedure ValidarOrigem(const AUrl: string);
    function MontarUrlInicial(const ACursor: SmallInt): string;
    procedure LerPagina(const AUrl: string; const ADestino: AliquotaNominalEtdList;
      out ANextUrl: string);
  public
    constructor Create(const AHttp: IHttpJsonClient);

    procedure Configurar(const ABaseUrl, AToken, ADatabase: string);
    function ObterAliquotasNominais(
      const AUltimoRelogioLogico: SmallInt): AliquotaNominalEtdList;
  end;

implementation

uses
  System.DateUtils,
  System.JSON,
  System.Math,
  System.Net.URLClient,
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  DateTimeServiceUnit,
  StatusRegistroEnumUnit,
  TipoTributoEnumUnit,
  AliquotaNominalConstantsUnit,
  AliquotaNominalTypesUnit;

function PortaEfetiva(const AUri: TURI): Integer;
begin
  Result := AUri.Port;

  if Result > 0 then
    Exit;

  if SameText(AUri.Scheme, 'https') then
    Result := 443
  else if SameText(AUri.Scheme, 'http') then
    Result := 80;
end;

function OrigemDiferente(const AUrlBase, AUrl: string): Boolean;
var
  BaseUri, Uri: TURI;
begin
  try
    BaseUri := TURI.Create(AUrlBase);
    Uri := TURI.Create(AUrl);
  except
    on E: Exception do
      raise Exception.Create('URL inválida na API de alíquotas nominais: ' + E.Message);
  end;

  if (not SameText(BaseUri.Scheme, 'https')) or (BaseUri.Host = '') then
    raise Exception.Create('URL base da API de alíquotas nominais deve ser https.');

  Result := (not SameText(Uri.Scheme, 'https'))
    or (Uri.Host = '')
    or (not SameText(Uri.Host, BaseUri.Host))
    or (PortaEfetiva(Uri) <> PortaEfetiva(BaseUri));
end;

function LerTextoObrigatorio(const AObj: TJSONObject; const ACampo: string;
  const AIndice: Integer): string;
var
  Valor: TJSONValue;
begin
  Valor := AObj.GetValue(ACampo);

  if (Valor = nil) or (not (Valor is TJSONString)) then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "%s" ausente ou inválido.',
      [AIndice, ACampo]);

  Result := Trim(TJSONString(Valor).Value);

  if Result = '' then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "%s" vazio.',
      [AIndice, ACampo]);
end;

function LerInteiroObrigatorio(const AObj: TJSONObject; const ACampo: string;
  const AIndice: Integer): Integer;
var
  Valor: TJSONValue;
begin
  Valor := AObj.GetValue(ACampo);

  if (Valor = nil) or (not (Valor is TJSONNumber)) then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "%s" ausente ou não numérico.',
      [AIndice, ACampo]);

  if not TryStrToInt(Trim(TJSONNumber(Valor).ToJSON), Result) then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "%s" inteiro inválido: %s.',
      [AIndice, ACampo, TJSONNumber(Valor).ToJSON]);
end;

function LerInteiroNullable(const AObj: TJSONObject; const ACampo: string;
  const AIndice: Integer): IntegerNullable;
var
  Valor: TJSONValue;
  Numero: Integer;
begin
  Valor := AObj.GetValue(ACampo);

  if (Valor = nil) or (Valor is TJSONNull) then
    Exit(IntegerNullable.NullInstance());

  if not (Valor is TJSONNumber) then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "%s" não numérico.',
      [AIndice, ACampo]);

  if not TryStrToInt(Trim(TJSONNumber(Valor).ToJSON), Numero) then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "%s" inteiro inválido: %s.',
      [AIndice, ACampo, TJSONNumber(Valor).ToJSON]);

  Result := IntegerNullable.Create(Numero);
end;

function LerAliquota(const AObj: TJSONObject; const AIndice: Integer): Currency;
var
  Valor: TJSONValue;
  Texto: string;
  NumeroFloat: Double;
begin
  Valor := AObj.GetValue('aliquota');

  if (Valor = nil) or (not (Valor is TJSONNumber)) then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "aliquota" ausente ou não numérica.',
      [AIndice]);

  Texto := Trim(TJSONNumber(Valor).ToJSON);

  if not TryStrToCurr(Texto, Result, TFormatSettings.Invariant) then
  begin
    if (not TryStrToFloat(Texto, NumeroFloat, TFormatSettings.Invariant))
      or IsNan(NumeroFloat) or IsInfinite(NumeroFloat) then
      raise Exception.CreateFmt(
        'Linha %d da API de alíquotas nominais com "aliquota" inválida: %s.',
        [AIndice, Texto]);

    Result := SimpleRoundTo(NumeroFloat, -4);
  end;

  if (Result < 0) or (Result > 100) then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "aliquota" fora da faixa 0..100: %s.',
      [AIndice, Texto]);
end;

function LerTipoTributo(const AObj: TJSONObject;
  const AIndice: Integer): TipoTributoEnum;
var
  Codigo: Integer;
begin
  Codigo := LerInteiroObrigatorio(AObj, 'tipo_tributo', AIndice);

  if not TipoTributoAliquotaNominalCodigoValido(Codigo) then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "tipo_tributo" inválido: %d.',
      [AIndice, Codigo]);

  Result := TipoTributoAliquotaNominalDeCodigo(Codigo);
end;

function LerTipoAliquota(const AObj: TJSONObject;
  const AIndice: Integer): TipoAliquotaNominalEnum;
var
  Codigo: Integer;
begin
  Codigo := LerInteiroObrigatorio(AObj, 'tipo_aliquota', AIndice);

  if not TipoAliquotaNominalValido(Codigo) then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "tipo_aliquota" inválido: %d.',
      [AIndice, Codigo]);

  Result := TipoAliquotaNominalDeCodigo(Codigo);
end;

function LerStatusAtivo(const AObj: TJSONObject;
  const AIndice: Integer): StatusRegistroEnum;
var
  Codigo: Integer;
begin
  Codigo := LerInteiroObrigatorio(AObj, 'ativo', AIndice);

  if (Codigo <> 0) and (Codigo <> 1) then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "ativo" inválido: %d.',
      [AIndice, Codigo]);

  Result := StatusRegistroUtils.FromInt(Codigo);
end;

function LerRelogioLogico(const AObj: TJSONObject;
  const AIndice: Integer): IntegerNullable;
var
  Valor: Integer;
begin
  Valor := LerInteiroObrigatorio(AObj, 'relogio_logico', AIndice);

  if (Valor < ALIQUOTA_NOMINAL_RELOGIO_INICIAL) or (Valor > ALIQUOTA_NOMINAL_RELOGIO_MAX) then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "relogio_logico" fora da faixa %d..%d: %d.',
      [AIndice, ALIQUOTA_NOMINAL_RELOGIO_INICIAL, ALIQUOTA_NOMINAL_RELOGIO_MAX, Valor]);

  Result := IntegerNullable.Create(Valor);
end;

function LerDataObrigatoria(const AObj: TJSONObject; const ACampo: string;
  const AIndice: Integer): TDate;
var
  Texto: string;
begin
  Texto := LerTextoObrigatorio(AObj, ACampo, AIndice);

  if (not DateService.IsISODate(Texto)) or (not DateService.TryISOToDate(Texto, Result)) then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "%s" inválida: %s.',
      [AIndice, ACampo, Texto]);
end;

function LerDataNullable(const AObj: TJSONObject; const ACampo: string;
  const AIndice: Integer): DateTimeNullable;
var
  Valor: TJSONValue;
  Texto: string;
  DataIso: TDate;
begin
  Valor := AObj.GetValue(ACampo);

  if (Valor = nil) or (Valor is TJSONNull) then
    Exit(DateTimeNullable.NullInstance());

  if not (Valor is TJSONString) then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "%s" inválida.',
      [AIndice, ACampo]);

  Texto := Trim(TJSONString(Valor).Value);

  if Texto = '' then
    Exit(DateTimeNullable.NullInstance());

  if (not DateService.IsISODate(Texto)) or (not DateService.TryISOToDate(Texto, DataIso)) then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "%s" inválida: %s.',
      [AIndice, ACampo, Texto]);

  Result := DateTimeNullable.Create(DataIso);
end;

function LerAtualizadoEm(const AObj: TJSONObject;
  const AIndice: Integer): DateTimeNullable;
var
  Valor: TJSONValue;
  Texto: string;
  Data: TDateTime;
  DataIso: TDate;
  Valido: Boolean;
begin
  Valor := AObj.GetValue('atualizado_em');

  if (Valor = nil) or (Valor is TJSONNull) then
    Exit(DateTimeNullable.NullInstance());

  if not (Valor is TJSONString) then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "atualizado_em" inválido.',
      [AIndice]);

  Texto := Trim(TJSONString(Valor).Value);

  if Texto = '' then
    Exit(DateTimeNullable.NullInstance());

  if DateService.IsISODate(Texto) then
  begin
    Valido := DateService.TryISOToDate(Texto, DataIso);
    if Valido then
      Data := DataIso;
  end
  else if DateService.IsISODateTime(Texto) then
    Valido := DateService.TryISOToDateTime(Texto, Data)
  else if (Length(Texto) >= 19) and DateService.IsISODate(Copy(Texto, 1, 10))
    and (Texto[11] = 'T') and (Texto[14] = ':') and (Texto[17] = ':') then
    Valido := TryISO8601ToDate(Texto, Data, True)
  else
    Valido := False;

  if not Valido then
    raise Exception.CreateFmt(
      'Linha %d da API de alíquotas nominais com "atualizado_em" inválido: %s.',
      [AIndice, Texto]);

  Result := DateTimeNullable.Create(Data);
end;

procedure LerLinhas(const ARows: TJSONArray;
  const ADestino: AliquotaNominalEtdList);
var
  I: Integer;
  Item: TJSONValue;
  LinhaObj: TJSONObject;
begin
  for I := 0 to ARows.Count - 1 do
  begin
    Item := ARows.Items[I];

    if (Item = nil) or (not (Item is TJSONObject)) then
      raise Exception.CreateFmt(
        'Linha %d da API de alíquotas nominais não é um objeto JSON.', [I]);

    LinhaObj := TJSONObject(Item);

    ADestino.Add(AliquotaNominalEtd.Create(
      LerTextoObrigatorio(LinhaObj, 'id', I),
      oanApi,
      LerTipoTributo(LinhaObj, I),
      LerTipoAliquota(LinhaObj, I),
      LerInteiroNullable(LinhaObj, 'codigo_uf_ibge', I),
      LerInteiroNullable(LinhaObj, 'codigo_mun_ibge', I),
      LerAliquota(LinhaObj, I),
      LerDataObrigatoria(LinhaObj, 'inicio_vigencia', I),
      LerDataNullable(LinhaObj, 'fim_vigencia', I),
      LerTextoObrigatorio(LinhaObj, 'fonte_oficial', I),
      LerStatusAtivo(LinhaObj, I),
      False,
      DateTimeNullable.NullInstance(),
      LerRelogioLogico(LinhaObj, I),
      LerAtualizadoEm(LinhaObj, I)
    ));
  end;
end;

{ AliquotaNominalApiReader }

constructor AliquotaNominalApiReader.Create(const AHttp: IHttpJsonClient);
begin
  inherited Create;
  FHttp := AHttp;
end;

procedure AliquotaNominalApiReader.Configurar(
  const ABaseUrl, AToken, ADatabase: string);
begin
  FBaseUrl := RemoverBarraFinal(Trim(ABaseUrl));
  FToken := AToken;
  FDatabase := Trim(ADatabase);
end;

function AliquotaNominalApiReader.RemoverBarraFinal(const AUrl: string): string;
begin
  Result := AUrl;

  while (Result <> '') and (Result[Length(Result)] = '/') do
    Delete(Result, Length(Result), 1);
end;

procedure AliquotaNominalApiReader.ValidarConfiguracao;
begin
  if FBaseUrl = '' then
    raise Exception.Create('URL da API de alíquotas nominais não configurada.');
  if FDatabase = '' then
    raise Exception.Create('Banco da API de alíquotas nominais não configurado.');
  if Trim(FToken) = '' then
    raise Exception.Create('Token da API de alíquotas nominais não configurado.');
end;

procedure AliquotaNominalApiReader.ValidarOrigem(const AUrl: string);
begin
  if OrigemDiferente(FBaseUrl, AUrl) then
    raise Exception.Create(
      'URL da API de alíquotas nominais fora da origem configurada: ' + AUrl);
end;

function AliquotaNominalApiReader.MontarUrlInicial(
  const ACursor: SmallInt): string;
begin
  Result := Format(
    '%s/%s/%s.json?relogio_logico__gt=%d&_sort=relogio_logico&_size=%d&_shape=objects',
    [FBaseUrl, FDatabase, ALIQUOTA_NOMINAL_API_TABLE, Integer(ACursor),
     ALIQUOTA_NOMINAL_TAMANHO_PAGINA]
  );
end;

procedure AliquotaNominalApiReader.LerPagina(const AUrl: string;
  const ADestino: AliquotaNominalEtdList; out ANextUrl: string);
var
  Resposta: THttpJsonResult;
  Raiz, OkValor, TruncatedValor, RowsValor, NextValor: TJSONValue;
  Envelope: TJSONObject;
begin
  ANextUrl := '';
  Resposta := FHttp.Get(AUrl, FToken);

  if (not Resposta.Success) or (Resposta.StatusCode <> 200) then
    raise Exception.Create(Format(
      'Falha ao ler a API de alíquotas nominais (status=%d): %s',
      [Resposta.StatusCode, Resposta.ErrorMessage]
    ));

  // System.JSON evita a inicialização RTTI permanente do REST.Json.
  Raiz := TJSONObject.ParseJSONValue(Resposta.Content);
  try
    if (Raiz = nil) or (not (Raiz is TJSONObject)) then
      raise Exception.Create(
        'Resposta inválida da API de alíquotas nominais: JSON objeto esperado.');

    Envelope := TJSONObject(Raiz);

    OkValor := Envelope.GetValue('ok');
    if (OkValor = nil) or (not (OkValor is TJSONBool))
      or (not TJSONBool(OkValor).AsBoolean) then
      raise Exception.Create(
        'API de alíquotas nominais retornou "ok" falso; leitura abortada.');

    TruncatedValor := Envelope.GetValue('truncated');
    if (TruncatedValor <> nil) and (not (TruncatedValor is TJSONNull)) then
    begin
      if not (TruncatedValor is TJSONBool) then
        raise Exception.Create(
          'Envelope da API de alíquotas nominais com "truncated" inválido.');

      if TJSONBool(TruncatedValor).AsBoolean then
        raise Exception.Create(
          'API de alíquotas nominais retornou "truncated=true"; leitura abortada sem lista parcial.');
    end;

    RowsValor := Envelope.GetValue('rows');
    if (RowsValor = nil) or (not (RowsValor is TJSONArray)) then
      raise Exception.Create(
        'Envelope da API de alíquotas nominais sem "rows" em formato de array.');

    LerLinhas(TJSONArray(RowsValor), ADestino);

    NextValor := Envelope.GetValue('next_url');
    if (NextValor = nil) or (NextValor is TJSONNull) then
      ANextUrl := ''
    else if NextValor is TJSONString then
      ANextUrl := Trim(TJSONString(NextValor).Value)
    else
      raise Exception.Create(
        'Envelope da API de alíquotas nominais com "next_url" inválido.');
  finally
    Raiz.Free;
  end;
end;

function AliquotaNominalApiReader.ObterAliquotasNominais(
  const AUltimoRelogioLogico: SmallInt): AliquotaNominalEtdList;
var
  Url, NextUrl: string;
begin
  if (Integer(AUltimoRelogioLogico) < ALIQUOTA_NOMINAL_RELOGIO_MIN)
    or (Integer(AUltimoRelogioLogico) > ALIQUOTA_NOMINAL_RELOGIO_MAX) then
    raise ERangeError.CreateFmt(
      'Relógio lógico fora da faixa %d..%d: %d',
      [ALIQUOTA_NOMINAL_RELOGIO_MIN, ALIQUOTA_NOMINAL_RELOGIO_MAX,
       Integer(AUltimoRelogioLogico)]);

  ValidarConfiguracao;
  Result := AliquotaNominalEtdList.Create(True);
  try
    Url := MontarUrlInicial(AUltimoRelogioLogico);

    while True do
    begin
      ValidarOrigem(Url);
      LerPagina(Url, Result, NextUrl);

      if NextUrl = '' then
        Break;

      Url := NextUrl;
    end;
  except
    Result.Free;
    raise;
  end;
end;

end.
