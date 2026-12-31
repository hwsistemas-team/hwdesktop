unit AliquotaNominalRepositoryUnit;

interface

uses
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  TipoTributoEnumUnit,
  AliquotaNominalTypesUnit,
  AliquotaNominalEtdUnit,
  IAliquotaNominalRepositoryUnit;

type
  AliquotaNominalRepository = class(IAliquotaNominalRepository)
  public
    function ObterPorId(const AId: string): AliquotaNominalEtd; override;
    function ListarAtivasPorEscopo(
      AOrigem: OrigemAliquotaNominalEnum;
      ATipoTributo: TipoTributoEnum;
      ATipoAliquota: TipoAliquotaNominalEnum;
      const ACodigoUfIbge, ACodigoMunIbge: IntegerNullable
    ): AliquotaNominalEtdList; override;
    function ListarVigentesParaCalculo(
      AData: TDateTime;
      ACodigoUfIbge, ACodigoMunIbge: Integer
    ): AliquotaNominalEtdList; override;
    function Inserir(const AEntidade: AliquotaNominalEtd): string; override;
    procedure Atualizar(const AEntidade: AliquotaNominalEtd); override;
    procedure Excluir(const AId: string); override;
    procedure AtualizarRevisao(
      const AId: string;
      ARevisaoPendente: Boolean;
      ARevisadoEm: TDateTime
    ); override;
    function SalvarDaApiSeMaisRecente(
      const AEntidade: AliquotaNominalEtd
    ): TResultadoSalvarAliquotaNominalApi; override;
    procedure MarcarRevisaoUsuariosAfetados(
      ATipoTributo: TipoTributoEnum;
      ATipoAliquota: TipoAliquotaNominalEnum;
      const ACodigoUfIbge, ACodigoMunIbge: IntegerNullable;
      AInicioVigencia: TDateTime;
      const AFimVigencia: DateTimeNullable
    ); override;
  end;

implementation

uses
  SysUtils,
  ParameterValueUnit,
  QueryResultUnit,
  StatusRegistroEnumUnit,
  EValidacaoNegocioUnit,
  SincronizacaoTypesUnit,
  AliquotaNominalConstantsUnit;

const
  SQL_COLUNAS =
    'ID, ORIGEM, TIPO_TRIBUTO, TIPO_ALIQUOTA, CODIGO_UF_IBGE, CODIGO_MUN_IBGE, ' +
    'ALIQUOTA, INICIO_VIGENCIA, FIM_VIGENCIA, FONTE_OFICIAL, ATIVO, ' +
    'REVISAO_PENDENTE, REVISADO_EM, REL_LOGICO, ATUALIZADO_EM';

  SQL_SELECT = 'SELECT ' + SQL_COLUNAS + ' FROM ' + ALIQUOTA_NOMINAL_TABELA;

function TruncarDataNullable(const AData: DateTimeNullable): DateTimeNullable;
begin
  if AData.HasValue then
    Result := DateTimeNullable.Create(Trunc(AData.Value))
  else
    Result := DateTimeNullable.NullInstance();
end;

function StatusParaSmallInt(AStatus: StatusRegistroEnum): Integer;
begin
  if AStatus = saAtivo then
    Result := 1
  else
    Result := 0;
end;

function BoolParaSmallInt(AValor: Boolean): Integer;
begin
  if AValor then
    Result := 1
  else
    Result := 0;
end;

function CriarDaConsulta(Q: QueryResult): AliquotaNominalEtd;
begin
  Result := AliquotaNominalEtd.Create(
    Q.FieldAsString('ID'),
    OrigemAliquotaNominalDeCodigo(Q.FieldAsInteger('ORIGEM')),
    TipoTributoAliquotaNominalDeCodigo(Q.FieldAsInteger('TIPO_TRIBUTO')),
    TipoAliquotaNominalDeCodigo(Q.FieldAsInteger('TIPO_ALIQUOTA')),
    Q.FieldAsIntNullable('CODIGO_UF_IBGE'),
    Q.FieldAsIntNullable('CODIGO_MUN_IBGE'),
    Q.FieldAsCurrency('ALIQUOTA'),
    Trunc(Q.FieldAsDateTime('INICIO_VIGENCIA')),
    TruncarDataNullable(Q.FieldAsDateTimeNullable('FIM_VIGENCIA')),
    Q.FieldAsString('FONTE_OFICIAL'),
    StatusRegistroUtils.FromInt(Q.FieldAsInteger('ATIVO')),
    Q.FieldAsInteger('REVISAO_PENDENTE') = 1,
    Q.FieldAsDateTimeNullable('REVISADO_EM'),
    Q.FieldAsIntNullable('REL_LOGICO'),
    Q.FieldAsDateTimeNullable('ATUALIZADO_EM')
  );
end;

{ AliquotaNominalRepository }

function AliquotaNominalRepository.ObterPorId(const AId: string): AliquotaNominalEtd;
var
  Q: QueryResult;
begin
  Result := nil;

  Q := FConnection.CreateQuery(
    SQL_SELECT + ' WHERE ID = :ID',
    ParametersBuilder.Create(1)
      .ByName('ID', Trim(AId))
      .Build()
  );
  try
    if Q.IsEmpty then
      Exit;

    Result := CriarDaConsulta(Q);
  finally
    Q.Free();
  end;
end;

function AliquotaNominalRepository.ListarAtivasPorEscopo(
  AOrigem: OrigemAliquotaNominalEnum;
  ATipoTributo: TipoTributoEnum;
  ATipoAliquota: TipoAliquotaNominalEnum;
  const ACodigoUfIbge, ACodigoMunIbge: IntegerNullable
): AliquotaNominalEtdList;
var
  sql: string;
  builder: IParametersBuilder;
  Q: QueryResult;
begin
  Result := AliquotaNominalEtdList.Create();
  try
    sql := SQL_SELECT +
      ' WHERE ATIVO = 1' +
      '   AND ORIGEM = :ORIGEM' +
      '   AND TIPO_TRIBUTO = :TIPO_TRIBUTO' +
      '   AND TIPO_ALIQUOTA = :TIPO_ALIQUOTA';

    builder := ParametersBuilder.Create(5)
      .ByName('ORIGEM', Ord(AOrigem))
      .ByName('TIPO_TRIBUTO', Ord(ATipoTributo))
      .ByName('TIPO_ALIQUOTA', Ord(ATipoAliquota));

    if ACodigoUfIbge.HasValue then
    begin
      sql := sql + ' AND CODIGO_UF_IBGE = :CODIGO_UF_IBGE';
      builder.ByName('CODIGO_UF_IBGE', ACodigoUfIbge.Value);
    end
    else
      sql := sql + ' AND CODIGO_UF_IBGE IS NULL';

    if ACodigoMunIbge.HasValue then
    begin
      sql := sql + ' AND CODIGO_MUN_IBGE = :CODIGO_MUN_IBGE';
      builder.ByName('CODIGO_MUN_IBGE', ACodigoMunIbge.Value);
    end
    else
      sql := sql + ' AND CODIGO_MUN_IBGE IS NULL';

    sql := sql + ' ORDER BY INICIO_VIGENCIA, ID';

    Q := FConnection.CreateQuery(sql, builder.Build());
    try
      while not Q.Eof do
      begin
        Result.Add(CriarDaConsulta(Q));
        Q.Next();
      end;
    finally
      Q.Free();
    end;
  except
    Result.Free();
    raise;
  end;
end;

function AliquotaNominalRepository.ListarVigentesParaCalculo(
  AData: TDateTime;
  ACodigoUfIbge, ACodigoMunIbge: Integer
): AliquotaNominalEtdList;
var
  dataFiltro: TDateTime;
  sql: string;
  Q: QueryResult;
begin
  dataFiltro := Trunc(AData);

  // Parâmetros de data distintos evitam limitação de associação por nome no IBX.
  sql := SQL_SELECT +
    ' WHERE ATIVO = 1' +
    '   AND INICIO_VIGENCIA <= :DATA_INICIO' +
    '   AND (FIM_VIGENCIA IS NULL OR FIM_VIGENCIA >= :DATA_FIM)' +
    '   AND (' +
    '     (TIPO_TRIBUTO = 2 AND TIPO_ALIQUOTA = 1)' +
    '     OR (TIPO_TRIBUTO = 3 AND ((TIPO_ALIQUOTA = 2 AND CODIGO_UF_IBGE = :CODIGO_UF_IBGE)' +
    '       OR (TIPO_ALIQUOTA = 1 AND CODIGO_UF_IBGE IS NULL)))' +
    '     OR (TIPO_TRIBUTO = 4 AND ((TIPO_ALIQUOTA = 2 AND CODIGO_MUN_IBGE = :CODIGO_MUN_IBGE)' +
    '       OR (TIPO_ALIQUOTA = 1 AND CODIGO_MUN_IBGE IS NULL)))' +
    '   )' +
    ' ORDER BY TIPO_TRIBUTO, TIPO_ALIQUOTA DESC, ORIGEM DESC, INICIO_VIGENCIA DESC, ID';

  Result := AliquotaNominalEtdList.Create();
  try
    Q := FConnection.CreateQuery(
      sql,
      ParametersBuilder.Create(4)
        .ByName('DATA_INICIO', dataFiltro)
        .ByName('DATA_FIM', dataFiltro)
        .ByName('CODIGO_UF_IBGE', ACodigoUfIbge)
        .ByName('CODIGO_MUN_IBGE', ACodigoMunIbge)
        .Build()
    );
    try
      while not Q.Eof do
      begin
        Result.Add(CriarDaConsulta(Q));
        Q.Next();
      end;
    finally
      Q.Free();
    end;
  except
    Result.Free();
    raise;
  end;
end;

function AliquotaNominalRepository.Inserir(const AEntidade: AliquotaNominalEtd): string;
var
  novoId: string;
  inicioData: TDateTime;
  fimData: DateTimeNullable;
begin
  novoId := Trim(AEntidade.Id);
  if novoId = '' then
    novoId := GenerateNewUUID();

  AEntidade.Id := novoId;
  inicioData := Trunc(AEntidade.InicioVigencia);
  fimData := TruncarDataNullable(AEntidade.FimVigencia);

  FConnection.ExecuteCommand(
    'INSERT INTO ' + ALIQUOTA_NOMINAL_TABELA + ' (' + SQL_COLUNAS + ') ' +
    'VALUES (:ID, :ORIGEM, :TIPO_TRIBUTO, :TIPO_ALIQUOTA, :CODIGO_UF_IBGE, :CODIGO_MUN_IBGE, ' +
    ':ALIQUOTA, :INICIO_VIGENCIA, :FIM_VIGENCIA, :FONTE_OFICIAL, :ATIVO, ' +
    ':REVISAO_PENDENTE, :REVISADO_EM, :REL_LOGICO, :ATUALIZADO_EM)',
    ParametersBuilder.Create(15)
      .ByName('ID', novoId)
      .ByName('ORIGEM', Ord(AEntidade.Origem))
      .ByName('TIPO_TRIBUTO', Ord(AEntidade.TipoTributo))
      .ByName('TIPO_ALIQUOTA', Ord(AEntidade.TipoAliquota))
      .ByName('CODIGO_UF_IBGE', AEntidade.CodigoUfIbge)
      .ByName('CODIGO_MUN_IBGE', AEntidade.CodigoMunIbge)
      .ByNameC('ALIQUOTA', AEntidade.Aliquota)
      .ByName('INICIO_VIGENCIA', inicioData)
      .ByName('FIM_VIGENCIA', fimData)
      .ByName('FONTE_OFICIAL', AEntidade.FonteOficial)
      .ByName('ATIVO', StatusParaSmallInt(AEntidade.Ativo))
      .ByName('REVISAO_PENDENTE', BoolParaSmallInt(AEntidade.RevisaoPendente))
      .ByName('REVISADO_EM', AEntidade.RevisadoEm)
      .ByName('REL_LOGICO', AEntidade.RelLogico)
      .ByName('ATUALIZADO_EM', AEntidade.AtualizadoEm)
      .Build()
  );

  Result := novoId;
end;

procedure AliquotaNominalRepository.Atualizar(const AEntidade: AliquotaNominalEtd);
var
  inicioData: TDateTime;
  fimData: DateTimeNullable;
begin
  inicioData := Trunc(AEntidade.InicioVigencia);
  fimData := TruncarDataNullable(AEntidade.FimVigencia);

  FConnection.ExecuteCommand(
    'UPDATE ' + ALIQUOTA_NOMINAL_TABELA +
    ' SET TIPO_TRIBUTO = :TIPO_TRIBUTO,' +
    '     TIPO_ALIQUOTA = :TIPO_ALIQUOTA,' +
    '     CODIGO_UF_IBGE = :CODIGO_UF_IBGE,' +
    '     CODIGO_MUN_IBGE = :CODIGO_MUN_IBGE,' +
    '     ALIQUOTA = :ALIQUOTA,' +
    '     INICIO_VIGENCIA = :INICIO_VIGENCIA,' +
    '     FIM_VIGENCIA = :FIM_VIGENCIA,' +
    '     FONTE_OFICIAL = :FONTE_OFICIAL,' +
    '     ATIVO = :ATIVO,' +
    '     REVISAO_PENDENTE = :REVISAO_PENDENTE,' +
    '     REVISADO_EM = :REVISADO_EM,' +
    '     ATUALIZADO_EM = :ATUALIZADO_EM' +
    ' WHERE ID = :ID',
    ParametersBuilder.Create(13)
      .ByName('TIPO_TRIBUTO', Ord(AEntidade.TipoTributo))
      .ByName('TIPO_ALIQUOTA', Ord(AEntidade.TipoAliquota))
      .ByName('CODIGO_UF_IBGE', AEntidade.CodigoUfIbge)
      .ByName('CODIGO_MUN_IBGE', AEntidade.CodigoMunIbge)
      .ByNameC('ALIQUOTA', AEntidade.Aliquota)
      .ByName('INICIO_VIGENCIA', inicioData)
      .ByName('FIM_VIGENCIA', fimData)
      .ByName('FONTE_OFICIAL', AEntidade.FonteOficial)
      .ByName('ATIVO', StatusParaSmallInt(AEntidade.Ativo))
      .ByName('REVISAO_PENDENTE', BoolParaSmallInt(AEntidade.RevisaoPendente))
      .ByName('REVISADO_EM', AEntidade.RevisadoEm)
      .ByName('ATUALIZADO_EM', AEntidade.AtualizadoEm)
      .ByName('ID', Trim(AEntidade.Id))
      .Build()
  );
end;

procedure AliquotaNominalRepository.Excluir(const AId: string);
begin
  FConnection.ExecuteCommand(
    'DELETE FROM ' + ALIQUOTA_NOMINAL_TABELA + ' WHERE ID = :ID',
    ParametersBuilder.Create(1)
      .ByName('ID', Trim(AId))
      .Build()
  );
end;

procedure AliquotaNominalRepository.AtualizarRevisao(
  const AId: string;
  ARevisaoPendente: Boolean;
  ARevisadoEm: TDateTime
);
begin
  FConnection.ExecuteCommand(
    'UPDATE ' + ALIQUOTA_NOMINAL_TABELA +
    ' SET REVISAO_PENDENTE = :REV_PEND,' +
    '     REVISADO_EM = :REVISADO_EM,' +
    '     ATUALIZADO_EM = :ATUALIZADO_EM' +
    ' WHERE ID = :ID',
    ParametersBuilder.Create(4)
      .ByName('REV_PEND', BoolParaSmallInt(ARevisaoPendente))
      .ByName('REVISADO_EM', ARevisadoEm)
      .ByName('ATUALIZADO_EM', ARevisadoEm)
      .ByName('ID', Trim(AId))
      .Build()
  );
end;

function AliquotaNominalRepository.SalvarDaApiSeMaisRecente(
  const AEntidade: AliquotaNominalEtd
): TResultadoSalvarAliquotaNominalApi;
var
  idRegistro: string;
  relogioRecebido: Integer;
  inicioNovo: TDateTime;
  fimNovo: DateTimeNullable;
  inicioAnterior: TDateTime;
  fimAnterior: DateTimeNullable;
  local: AliquotaNominalEtd;
  linhaDaInsercao: Boolean;

  procedure InserirSeAusente;
  begin
    FConnection.ExecuteCommand(
      'INSERT INTO ' + ALIQUOTA_NOMINAL_TABELA + ' (' + SQL_COLUNAS + ') ' +
      'SELECT :ID, :ORIGEM, :TIPO_TRIBUTO, :TIPO_ALIQUOTA, :CODIGO_UF_IBGE, :CODIGO_MUN_IBGE, ' +
      ':ALIQUOTA, :INICIO_VIGENCIA, :FIM_VIGENCIA, :FONTE_OFICIAL, :ATIVO, ' +
      ':REVISAO_PENDENTE, :REVISADO_EM, :REL_LOGICO, :ATUALIZADO_EM ' +
      'FROM RDB$DATABASE ' +
      'WHERE NOT EXISTS (SELECT 1 FROM ' + ALIQUOTA_NOMINAL_TABELA + ' A WHERE A.ID = :ID_EXISTE)',
      ParametersBuilder.Create(16)
        .ByName('ID', idRegistro)
        .ByName('ORIGEM', Ord(oanApi))
        .ByName('TIPO_TRIBUTO', Ord(AEntidade.TipoTributo))
        .ByName('TIPO_ALIQUOTA', Ord(AEntidade.TipoAliquota))
        .ByName('CODIGO_UF_IBGE', AEntidade.CodigoUfIbge)
        .ByName('CODIGO_MUN_IBGE', AEntidade.CodigoMunIbge)
        .ByNameC('ALIQUOTA', AEntidade.Aliquota)
        .ByName('INICIO_VIGENCIA', inicioNovo)
        .ByName('FIM_VIGENCIA', fimNovo)
        .ByName('FONTE_OFICIAL', AEntidade.FonteOficial)
        .ByName('ATIVO', StatusParaSmallInt(AEntidade.Ativo))
        .ByName('REVISAO_PENDENTE', 0)
        .ByName('REVISADO_EM', DateTimeNullable.NullInstance())
        .ByName('REL_LOGICO', relogioRecebido)
        .ByName('ATUALIZADO_EM', AEntidade.AtualizadoEm)
        .ByName('ID_EXISTE', idRegistro)
        .Build()
    );
  end;

  procedure AtualizarSeMaisRecente;
  begin
    FConnection.ExecuteCommand(
      'UPDATE ' + ALIQUOTA_NOMINAL_TABELA +
      ' SET TIPO_TRIBUTO = :TIPO_TRIBUTO,' +
      '     TIPO_ALIQUOTA = :TIPO_ALIQUOTA,' +
      '     CODIGO_UF_IBGE = :CODIGO_UF_IBGE,' +
      '     CODIGO_MUN_IBGE = :CODIGO_MUN_IBGE,' +
      '     ALIQUOTA = :ALIQUOTA,' +
      '     INICIO_VIGENCIA = :INICIO_VIGENCIA,' +
      '     FIM_VIGENCIA = :FIM_VIGENCIA,' +
      '     FONTE_OFICIAL = :FONTE_OFICIAL,' +
      '     ATIVO = :ATIVO,' +
      '     REL_LOGICO = :REL_LOGICO_NOVO,' +
      '     ATUALIZADO_EM = :ATUALIZADO_EM' +
      ' WHERE ID = :ID' +
      '   AND ORIGEM = 1' +
      '   AND (REL_LOGICO IS NULL OR REL_LOGICO < :REL_LOGICO_CONDICAO)',
      ParametersBuilder.Create(13)
        .ByName('TIPO_TRIBUTO', Ord(AEntidade.TipoTributo))
        .ByName('TIPO_ALIQUOTA', Ord(AEntidade.TipoAliquota))
        .ByName('CODIGO_UF_IBGE', AEntidade.CodigoUfIbge)
        .ByName('CODIGO_MUN_IBGE', AEntidade.CodigoMunIbge)
        .ByNameC('ALIQUOTA', AEntidade.Aliquota)
        .ByName('INICIO_VIGENCIA', inicioNovo)
        .ByName('FIM_VIGENCIA', fimNovo)
        .ByName('FONTE_OFICIAL', AEntidade.FonteOficial)
        .ByName('ATIVO', StatusParaSmallInt(AEntidade.Ativo))
        .ByName('REL_LOGICO_NOVO', relogioRecebido)
        .ByName('ATUALIZADO_EM', AEntidade.AtualizadoEm)
        .ByName('ID', idRegistro)
        .ByName('REL_LOGICO_CONDICAO', relogioRecebido)
        .Build()
    );
  end;

  function LinhaCorrespondeAoRecebido(const ARegistro: AliquotaNominalEtd): Boolean;
  begin
    Result := (ARegistro <> nil) and
      (ARegistro.Origem = oanApi) and
      ARegistro.RelLogico.HasValue and
      (ARegistro.RelLogico.Value = relogioRecebido) and
      (ARegistro.TipoTributo = AEntidade.TipoTributo) and
      (ARegistro.TipoAliquota = AEntidade.TipoAliquota) and
      ARegistro.CodigoUfIbge.IsEqualTo(AEntidade.CodigoUfIbge) and
      ARegistro.CodigoMunIbge.IsEqualTo(AEntidade.CodigoMunIbge) and
      (ARegistro.Aliquota = AEntidade.Aliquota) and
      (Trunc(ARegistro.InicioVigencia) = Trunc(inicioNovo)) and
      ARegistro.FimVigencia.IsEqualTo(fimNovo) and
      (ARegistro.Ativo = AEntidade.Ativo);
  end;

begin
  if (AEntidade = nil) or (Trim(AEntidade.Id) = '') then
    raise ESincronizacaoEstadoInvalido.Create('Alíquota nominal da API sem identificador.');

  idRegistro := Trim(AEntidade.Id);

  if (not AEntidade.RelLogico.HasValue) or
     (AEntidade.RelLogico.Value < ALIQUOTA_NOMINAL_RELOGIO_MIN) or
     (AEntidade.RelLogico.Value > ALIQUOTA_NOMINAL_RELOGIO_MAX) then
    raise ESincronizacaoEstadoInvalido.Create(
      Format('Alíquota nominal %s com relógio lógico inválido.', [idRegistro])
    );

  relogioRecebido := AEntidade.RelLogico.Value;
  inicioNovo := Trunc(AEntidade.InicioVigencia);
  fimNovo := TruncarDataNullable(AEntidade.FimVigencia);
  linhaDaInsercao := False;
  local := ObterPorId(idRegistro);
  try
    if local = nil then
    begin
      InserirSeAusente;
      local := ObterPorId(idRegistro);
      linhaDaInsercao := LinhaCorrespondeAoRecebido(local);
    end;

    if local = nil then
      raise ESincronizacaoEstadoInvalido.Create(
        'Não foi possível confirmar a gravação da alíquota nominal ' + idRegistro + '.');

    if local.Origem <> oanApi then
      raise EValidacaoNegocio.Create(
        'Conflito de identificador com alíquota nominal cadastrada pelo usuário: ' + idRegistro);

    if linhaDaInsercao then
    begin
      Result := TResultadoSalvarAliquotaNominalApi.Aplicada(
        False, 0, DateTimeNullable.NullInstance());
      Exit;
    end;

    if local.RelLogico.HasValue and (local.RelLogico.Value >= relogioRecebido) then
    begin
      Result := TResultadoSalvarAliquotaNominalApi.Ignorada(
        True, local.InicioVigencia, local.FimVigencia, 'relogio_menor_ou_igual');
      Exit;
    end;

    inicioAnterior := local.InicioVigencia;
    fimAnterior := local.FimVigencia;

    AtualizarSeMaisRecente;
    FreeAndNil(local);
    local := ObterPorId(idRegistro);

    if (local = nil) or (not local.RelLogico.HasValue) or
       (local.RelLogico.Value <> relogioRecebido) then
      raise ESincronizacaoEstadoInvalido.Create(
        'Não foi possível confirmar a atualização da alíquota nominal ' + idRegistro + '.');

    Result := TResultadoSalvarAliquotaNominalApi.Aplicada(True, inicioAnterior, fimAnterior);
  finally
    FreeAndNil(local);
  end;
end;

procedure AliquotaNominalRepository.MarcarRevisaoUsuariosAfetados(
  ATipoTributo: TipoTributoEnum;
  ATipoAliquota: TipoAliquotaNominalEnum;
  const ACodigoUfIbge, ACodigoMunIbge: IntegerNullable;
  AInicioVigencia: TDateTime;
  const AFimVigencia: DateTimeNullable
);
var
  whereSql: string;
  builder: IParametersBuilder;
  inicioData: TDateTime;
  fimData: TDateTime;
begin
  inicioData := Trunc(AInicioVigencia);

  whereSql :=
    ' WHERE ORIGEM = 2' +
    '   AND ATIVO = 1' +
    '   AND REVISAO_PENDENTE = 0' +
    '   AND TIPO_TRIBUTO = :TIPO_TRIBUTO' +
    '   AND TIPO_ALIQUOTA = :TIPO_ALIQUOTA';

  builder := ParametersBuilder.Create(6)
    .ByName('TIPO_TRIBUTO', Ord(ATipoTributo))
    .ByName('TIPO_ALIQUOTA', Ord(ATipoAliquota));

  if ACodigoUfIbge.HasValue then
  begin
    whereSql := whereSql + ' AND CODIGO_UF_IBGE = :CODIGO_UF_IBGE';
    builder.ByName('CODIGO_UF_IBGE', ACodigoUfIbge.Value);
  end
  else
    whereSql := whereSql + ' AND CODIGO_UF_IBGE IS NULL';

  if ACodigoMunIbge.HasValue then
  begin
    whereSql := whereSql + ' AND CODIGO_MUN_IBGE = :CODIGO_MUN_IBGE';
    builder.ByName('CODIGO_MUN_IBGE', ACodigoMunIbge.Value);
  end
  else
    whereSql := whereSql + ' AND CODIGO_MUN_IBGE IS NULL';

  if AFimVigencia.HasValue then
  begin
    fimData := Trunc(AFimVigencia.Value);
    whereSql := whereSql + ' AND INICIO_VIGENCIA <= :FIM_VIGENCIA';
    builder.ByName('FIM_VIGENCIA', fimData);
  end;

  whereSql := whereSql + ' AND (FIM_VIGENCIA IS NULL OR FIM_VIGENCIA >= :INICIO_VIGENCIA)';
  builder.ByName('INICIO_VIGENCIA', inicioData);

  FConnection.ExecuteCommand(
    'UPDATE ' + ALIQUOTA_NOMINAL_TABELA +
    ' SET REVISAO_PENDENTE = 1, ATUALIZADO_EM = CURRENT_TIMESTAMP' +
    whereSql,
    builder.Build()
  );
end;

end.
