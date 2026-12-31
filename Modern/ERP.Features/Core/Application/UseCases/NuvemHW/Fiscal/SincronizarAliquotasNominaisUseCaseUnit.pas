unit SincronizarAliquotasNominaisUseCaseUnit;

interface

uses
  IDataBaseConnectionUnit,
  IConfiguracoesRepositoryUnit,
  IErrorLoggerUnit,
  IAliquotaNominalApiReaderUnit,
  IAliquotaNominalRepositoryUnit,
  ISincronizacaoEstadoRepositoryUnit,
  ISincronizacaoUnit,
  ITokenDecryptorUnit,
  AliquotaNominalEtdUnit,
  SincronizacaoTypesUnit;

type
  SincronizarAliquotasNominaisUseCase = class(TInterfacedObject, ISincronizacao)
  private
    FConnection: IDataBaseConnection;
    FConfigRepo: IConfiguracoesRepository;
    FReader: IAliquotaNominalApiReader;
    FRepository: IAliquotaNominalRepository;
    FEstado: ISincronizacaoEstadoRepository;
    FTokenDecryptor: ITokenDecryptor;
    FLogger: IErrorLogger;

    function LerValorString(const AChave: string): string;
    procedure ValidarCursor(const ACursor: SmallInt);
    procedure ValidarLinhas(const ALinhas: AliquotaNominalEtdList;
      const ACursor: SmallInt);
    procedure VerificarSobreposicaoApiNosEscopos(
      const ALinhas: AliquotaNominalEtdList;
      const AIndicesAplicados: array of Integer;
      const ATotalIndices: Integer);
    function AplicarSemNovidades(const AContexto: IContextoSincronizacao;
      const ACursor: SmallInt): TResultadoSincronizacao;
    function Aplicar(const AContexto: IContextoSincronizacao;
      const ALinhas: AliquotaNominalEtdList;
      const ACursor: SmallInt): TResultadoSincronizacao;
  public
    constructor Create(
      AConnection: IDataBaseConnection;
      AConfigRepo: IConfiguracoesRepository;
      AReader: IAliquotaNominalApiReader;
      ARepository: IAliquotaNominalRepository;
      AEstado: ISincronizacaoEstadoRepository;
      ATokenDecryptor: ITokenDecryptor;
      ALogger: IErrorLogger);

    function Executar(const AContexto: IContextoSincronizacao):
      TResultadoSincronizacao;
  end;

implementation

uses
  SysUtils,
  Classes,
  ConfiguracaoEtdUnit,
  ConfiguracaoRtcUnit,
  DateAndTimeNullableUnit,
  IntegerNullableUnit,
  ITransactionUnit,
  StatusRegistroEnumUnit,
  StringServiceUnit,
  TipoTributoEnumUnit,
  AliquotaNominalConstantsUnit,
  AliquotaNominalTypesUnit,
  AliquotaNominalVigenciaServiceUnit;

function VigenciaAlterada(
  AInicioAnterior: TDateTime;
  const AFimAnterior: DateTimeNullable;
  AInicioNovo: TDateTime;
  const AFimNovo: DateTimeNullable): Boolean;
begin
  if Trunc(AInicioAnterior) <> Trunc(AInicioNovo) then
  begin
    Result := True;
    Exit;
  end;

  if AFimAnterior.HasValue <> AFimNovo.HasValue then
  begin
    Result := True;
    Exit;
  end;

  if AFimAnterior.HasValue then
    Result := Trunc(AFimAnterior.Value) <> Trunc(AFimNovo.Value)
  else
    Result := False;
end;

function ChaveEscopo(const ALinha: AliquotaNominalEtd): string;
var
  UfTexto, MunTexto: string;
begin
  if ALinha.CodigoUfIbge.HasValue then
    UfTexto := IntToStr(ALinha.CodigoUfIbge.Value)
  else
    UfTexto := '';

  if ALinha.CodigoMunIbge.HasValue then
    MunTexto := IntToStr(ALinha.CodigoMunIbge.Value)
  else
    MunTexto := '';

  Result := Format('%d|%d|%s|%s',
    [Ord(ALinha.TipoTributo), Ord(ALinha.TipoAliquota), UfTexto, MunTexto]);
end;

{ SincronizarAliquotasNominaisUseCase }

constructor SincronizarAliquotasNominaisUseCase.Create(
  AConnection: IDataBaseConnection;
  AConfigRepo: IConfiguracoesRepository;
  AReader: IAliquotaNominalApiReader;
  ARepository: IAliquotaNominalRepository;
  AEstado: ISincronizacaoEstadoRepository;
  ATokenDecryptor: ITokenDecryptor;
  ALogger: IErrorLogger);
begin
  inherited Create;
  FConnection := AConnection;
  FConfigRepo := AConfigRepo;
  FReader := AReader;
  FRepository := ARepository;
  FEstado := AEstado;
  FTokenDecryptor := ATokenDecryptor;
  FLogger := ALogger;
end;

function SincronizarAliquotasNominaisUseCase.LerValorString(
  const AChave: string): string;
var
  Config: ConfiguracaoEtd;
begin
  Result := '';

  Config := FConfigRepo.GetByKey(AChave, ALIQUOTA_NOMINAL_EMPRESA_ID);
  try
    if Assigned(Config) then
      Result := Trim(Config.ValorString.ToText(''));
  finally
    Config.Free;
  end;
end;

procedure SincronizarAliquotasNominaisUseCase.ValidarCursor(
  const ACursor: SmallInt);
begin
  if (Integer(ACursor) < ALIQUOTA_NOMINAL_RELOGIO_MIN)
    or (Integer(ACursor) > ALIQUOTA_NOMINAL_RELOGIO_MAX) then
    raise ESincronizacaoEstadoInvalido.Create(
      Format('Cursor da API de alíquotas nominais fora da faixa %d..%d: %d',
        [ALIQUOTA_NOMINAL_RELOGIO_MIN, ALIQUOTA_NOMINAL_RELOGIO_MAX, ACursor]));
end;

procedure SincronizarAliquotasNominaisUseCase.ValidarLinhas(
  const ALinhas: AliquotaNominalEtdList; const ACursor: SmallInt);
var
  Ids: TStringList;
  I: Integer;
  Linha: AliquotaNominalEtd;
  IdRegistro: string;
  Fonte: string;
begin
  ValidarCursor(ACursor);

  if not Assigned(ALinhas) then
    Exit;

  Ids := TStringList.Create;
  try
    Ids.CaseSensitive := False;

    for I := 0 to ALinhas.Count - 1 do
    begin
      if not (ALinhas.Items[I] is AliquotaNominalEtd) then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Linha %d da resposta de alíquotas nominais é inválida.', [I]));

      Linha := ALinhas.Items[I];
      IdRegistro := Trim(Linha.Id);

      if IdRegistro = '' then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Linha %d da resposta de alíquotas nominais sem identificador.', [I]));

      if Length(IdRegistro) > 36 then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Identificador de alíquota nominal excede 36 caracteres: %s.', [IdRegistro]));

      if Ids.IndexOf(IdRegistro) >= 0 then
        raise ESincronizacaoEstadoInvalido.Create(
          'Identificador de alíquota nominal duplicado na resposta: ' + IdRegistro + '.');

      if not Linha.RelLogico.HasValue then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Alíquota nominal %s sem relógio lógico.', [IdRegistro]));

      if (Linha.RelLogico.Value < ALIQUOTA_NOMINAL_RELOGIO_INICIAL)
        or (Linha.RelLogico.Value > ALIQUOTA_NOMINAL_RELOGIO_MAX) then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Alíquota nominal %s com relógio lógico fora da faixa %d..%d: %d',
            [IdRegistro, ALIQUOTA_NOMINAL_RELOGIO_INICIAL, ALIQUOTA_NOMINAL_RELOGIO_MAX,
             Linha.RelLogico.Value]));

      if Linha.RelLogico.Value <= ACursor then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Alíquota nominal %s com relógio lógico %d menor ou igual ao cursor %d.',
            [IdRegistro, Linha.RelLogico.Value, ACursor]));

      if not TipoTributoAliquotaNominalValido(Linha.TipoTributo) then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Alíquota nominal %s com tipo de tributo inválido.', [IdRegistro]));

      if not (Linha.TipoAliquota in [tanReferencia, tanPadrao]) then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Alíquota nominal %s com tipo de alíquota inválido.', [IdRegistro]));

      if (Linha.TipoTributo = tbtCBS) and (Linha.TipoAliquota = tanPadrao) then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Alíquota nominal %s de CBS não pode ser do tipo padrão.', [IdRegistro]));

      if Linha.TipoAliquota = tanReferencia then
      begin
        if Linha.CodigoUfIbge.HasValue or Linha.CodigoMunIbge.HasValue then
          raise ESincronizacaoEstadoInvalido.Create(
            Format('Alíquota nominal %s de referência não deve informar UF ou município.',
              [IdRegistro]));
      end
      else if Linha.TipoTributo = tbtIBSUF then
      begin
        if (not Linha.CodigoUfIbge.HasValue) or (Linha.CodigoUfIbge.Value <= 0)
          or Linha.CodigoMunIbge.HasValue then
          raise ESincronizacaoEstadoInvalido.Create(
            Format('Alíquota nominal %s padrão de IBS Estadual com UF/município inválido.',
              [IdRegistro]));
      end
      else if Linha.TipoTributo = tbtIBSMun then
      begin
        if (not Linha.CodigoUfIbge.HasValue) or (Linha.CodigoUfIbge.Value <= 0)
          or (not Linha.CodigoMunIbge.HasValue) or (Linha.CodigoMunIbge.Value <= 0)
          or ((Linha.CodigoMunIbge.Value div 100000) <> Linha.CodigoUfIbge.Value) then
          raise ESincronizacaoEstadoInvalido.Create(
            Format('Alíquota nominal %s padrão de IBS Municipal com UF/município inválido.',
              [IdRegistro]));
      end;

      if (Linha.Aliquota < 0) or (Linha.Aliquota > 100) then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Alíquota nominal %s fora da faixa 0..100.', [IdRegistro]));

      if Trunc(Linha.InicioVigencia) <= 0 then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Alíquota nominal %s sem data inicial de vigência.', [IdRegistro]));

      if Linha.FimVigencia.HasValue then
      begin
        if (Trunc(Linha.FimVigencia.Value) <= 0)
          or (Trunc(Linha.FimVigencia.Value) < Trunc(Linha.InicioVigencia)) then
          raise ESincronizacaoEstadoInvalido.Create(
            Format('Alíquota nominal %s com data final de vigência inválida.', [IdRegistro]));
      end;

      Fonte := Trim(Linha.FonteOficial);
      if (Fonte = '') or (Length(Fonte) > ALIQUOTA_NOMINAL_FONTE_MAX_LEN) then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Alíquota nominal %s com fonte oficial ausente ou acima do limite.',
            [IdRegistro]));

      if not (Linha.Ativo in [saLixeira, saAtivo]) then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Alíquota nominal %s com situação ativo inválida.', [IdRegistro]));

      Ids.Add(IdRegistro);
    end;
  finally
    Ids.Free;
  end;
end;

procedure SincronizarAliquotasNominaisUseCase.VerificarSobreposicaoApiNosEscopos(
  const ALinhas: AliquotaNominalEtdList;
  const AIndicesAplicados: array of Integer;
  const ATotalIndices: Integer);
var
  EscoposVerificados: TStringList;
  I, J: Integer;
  Linha: AliquotaNominalEtd;
  Chave: string;
  Existentes: AliquotaNominalEtdList;
  Item, Conflito: AliquotaNominalEtd;
begin
  EscoposVerificados := TStringList.Create;
  try
    for I := 0 to ATotalIndices - 1 do
    begin
      Linha := ALinhas.Items[AIndicesAplicados[I]];
      if Linha.Ativo <> saAtivo then
        Continue;

      Chave := ChaveEscopo(Linha);
      if EscoposVerificados.IndexOf(Chave) >= 0 then
        Continue;

      EscoposVerificados.Add(Chave);

      Existentes := FRepository.ListarAtivasPorEscopo(
        oanApi,
        Linha.TipoTributo,
        Linha.TipoAliquota,
        Linha.CodigoUfIbge,
        Linha.CodigoMunIbge
      );
      try
        for J := 0 to Existentes.Count - 1 do
        begin
          Item := Existentes[J];
          Conflito := AliquotaNominalVigenciaService.EncontrarConflito(
            Item, Existentes, Item.Id);

          if Conflito <> nil then
            raise ESincronizacaoEstadoInvalido.Create(
              Format('Sobreposição de vigência nos registros da API para %s (%s): %s e %s.',
                [DescricaoTipoTributoAliquotaNominal(Item.TipoTributo),
                 DescricaoTipoAliquotaNominal(Item.TipoAliquota),
                 Trim(Item.Id), Trim(Conflito.Id)]));
        end;
      finally
        Existentes.Free;
      end;
    end;
  finally
    EscoposVerificados.Free;
  end;
end;

function SincronizarAliquotasNominaisUseCase.AplicarSemNovidades(
  const AContexto: IContextoSincronizacao;
  const ACursor: SmallInt): TResultadoSincronizacao;
var
  Transaction: ITransaction;
begin
  Transaction := FConnection.BeginTransaction;
  try
    try
      if not FEstado.GravarSucesso(
        AContexto.ChaveEstado,
        AContexto.EmpresaId,
        AContexto.Lease,
        ACursor,
        AContexto.Agora,
        Now,
        TipoResultadoSincronizacaoToString(trsSemNovidades)
      ) then
        raise ESincronizacaoLeasePerdido.Create(
          'Lease da sincronização perdido antes da gravação.');

      Transaction.Commit;

      Result := TResultadoSincronizacao.SemNovidades(ACursor, AContexto.Agora);
    except
      Transaction.Rollback;
      raise;
    end;
  finally
    Transaction.FreeTransaction;
  end;
end;

function SincronizarAliquotasNominaisUseCase.Aplicar(
  const AContexto: IContextoSincronizacao;
  const ALinhas: AliquotaNominalEtdList;
  const ACursor: SmallInt): TResultadoSincronizacao;
var
  Transaction: ITransaction;
  I, Aplicados: Integer;
  CursorRecebido, NovoCursor: SmallInt;
  Linha: AliquotaNominalEtd;
  ResultadoSalvar: TResultadoSalvarAliquotaNominalApi;
  IndicesAplicados: array of Integer;
begin
  Transaction := FConnection.BeginTransaction;
  try
    try
      Aplicados := 0;
      CursorRecebido := ACursor;
      SetLength(IndicesAplicados, ALinhas.Count);

      for I := 0 to ALinhas.Count - 1 do
      begin
        Linha := ALinhas.Items[I];
        ResultadoSalvar := FRepository.SalvarDaApiSeMaisRecente(Linha);

        if ResultadoSalvar.Aplicado then
        begin
          IndicesAplicados[Aplicados] := I;
          Inc(Aplicados);

          FRepository.MarcarRevisaoUsuariosAfetados(
            Linha.TipoTributo,
            Linha.TipoAliquota,
            Linha.CodigoUfIbge,
            Linha.CodigoMunIbge,
            Linha.InicioVigencia,
            Linha.FimVigencia
          );

          if ResultadoSalvar.ExistiaAntes and VigenciaAlterada(
            ResultadoSalvar.InicioVigenciaAnterior,
            ResultadoSalvar.FimVigenciaAnterior,
            Linha.InicioVigencia,
            Linha.FimVigencia
          ) then
            FRepository.MarcarRevisaoUsuariosAfetados(
              Linha.TipoTributo,
              Linha.TipoAliquota,
              Linha.CodigoUfIbge,
              Linha.CodigoMunIbge,
              ResultadoSalvar.InicioVigenciaAnterior,
              ResultadoSalvar.FimVigenciaAnterior
            );
        end;

        if Linha.RelLogico.Value > CursorRecebido then
          CursorRecebido := SmallInt(Linha.RelLogico.Value);
      end;

      // Valida integridade de não-sobreposição após aplicar todo o lote na transação.
      if Aplicados > 0 then
        VerificarSobreposicaoApiNosEscopos(ALinhas, IndicesAplicados, Aplicados);

      NovoCursor := ACursor;
      if CursorRecebido > NovoCursor then
        NovoCursor := CursorRecebido;

      ValidarCursor(NovoCursor);

      if not FEstado.GravarSucesso(
        AContexto.ChaveEstado,
        AContexto.EmpresaId,
        AContexto.Lease,
        NovoCursor,
        AContexto.Agora,
        Now,
        TipoResultadoSincronizacaoToString(trsSincronizado)
      ) then
        raise ESincronizacaoLeasePerdido.Create(
          'Lease da sincronização perdido antes da gravação.');

      Transaction.Commit;

      Result := TResultadoSincronizacao.Sincronizado(
        Aplicados, NovoCursor, AContexto.Agora);
    except
      Transaction.Rollback;
      raise;
    end;
  finally
    Transaction.FreeTransaction;
  end;
end;

function SincronizarAliquotasNominaisUseCase.Executar(
  const AContexto: IContextoSincronizacao): TResultadoSincronizacao;
var
  Url, Token: string;
  Cursor: SmallInt;
  Linhas: AliquotaNominalEtdList;
  Estado: TSincronizacaoEstado;
begin
  Linhas := nil;

  try
    try
      if not Assigned(AContexto) then
        raise ESincronizacaoEstadoInvalido.Create(
          'Contexto de sincronização ausente.');

      Url := StringService.Default(
        LerValorString(RTC_API_URL_KEY), RTC_API_URL_DEFAULT);
      Token := LerValorString(RTC_API_TOKEN_KEY);

      if (Url = '') or (Token = '') then
        raise ESincronizacaoEstadoInvalido.Create(
          'Configuração da API de alíquotas nominais ausente (rtc_api_url/rtc_api_token).');

      Estado := FEstado.ObterEstado(AContexto.ChaveEstado, AContexto.EmpresaId);
      Cursor := Estado.Cursor;
      ValidarCursor(Cursor);

      FReader.Configurar(
        Url,
        FTokenDecryptor.Decrypt(Token),
        ALIQUOTA_NOMINAL_API_DATABASE
      );

      Linhas := FReader.ObterAliquotasNominais(Cursor);

      if not Assigned(Linhas) then
        Linhas := AliquotaNominalEtdList.Create(True);

      ValidarLinhas(Linhas, Cursor);

      if Linhas.Count = 0 then
        Result := AplicarSemNovidades(AContexto, Cursor)
      else
        Result := Aplicar(AContexto, Linhas, Cursor);
    except
      on E: Exception do
      begin
        if Assigned(FLogger) then
          FLogger.LogError(Format('aliquota nominal: falha na sincronizacao: %s',
            [E.Message]));

        Result := TResultadoSincronizacao.Falha(
          'Falha na sincronização: ' + E.Message);
      end;
    end;
  finally
    Linhas.Free;
  end;
end;

end.
