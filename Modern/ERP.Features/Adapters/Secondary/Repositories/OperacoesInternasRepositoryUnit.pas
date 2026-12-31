unit OperacoesInternasRepositoryUnit;

interface

uses
  IOperacoesInternasRepositoryUnit,
  BaseRepositoryUnit,
  OperacaoInternaEtdUnit;

type
  OperacoesInternasRepository = class(IOperacoesInternasRepository)
  public
    function Post(Input: OperacaoInternaEtd): OperacaoInternaEtd; override;
    function Put(Input: OperacaoInternaEtd): OperacaoInternaEtd; override;
    function GetById(const Id: string): OperacaoInternaEtd; override;
    function ListCurrentAndActives(const CurrentId: string): OperacoesInternasEtd; override;
    function PossuiUsoEmDocumentos(const Id: string): Boolean; override;
  end;

implementation

uses
  SysUtils,
  Classes,
  Contnrs,
  IntegerNullableUnit,
  OperacaoInternaTypesUnit,
  StatusRegistroEnumUnit,
  ParameterValueUnit, TipoComunsUnit, QueryResultUnit, ITransactionUnit,
  IDataBaseConnectionUnit, ArrayServiceUnit, StringServiceUnit;

function LerSentido(Q: QueryResult): SentidoOperacaoInterna;
var
  Codigo: IntegerNullable;
begin
  Codigo := Q.FieldAsIntNullable('SENTIDO');
  if not TrySentidoOperacaoInternaDeCodigo(Codigo, Result) then
    raise Exception.CreateFmt(
      'Código de sentido inválido (%s) na operação interna.',
      [Codigo.ToText()]
    );
end;

function LerConfiguracaoCusto(Q: QueryResult): ConfiguracaoCustoOperacaoInterna;
var
  CodigoRegular: IntegerNullable;
  CodigoMonofasico: IntegerNullable;
  CreditoRegular: PermissaoCreditoNullable;
  CreditoMonofasico: PermissaoCreditoNullable;
begin
  CodigoRegular := Q.FieldAsIntNullable('CREDITO_REGULAR');
  if not TryPermissaoCreditoNullableDeCodigo(CodigoRegular, CreditoRegular) then
    raise Exception.CreateFmt(
      'Código de crédito no regime regular inválido (%s) na operação interna.',
      [CodigoRegular.ToText()]
    );

  CodigoMonofasico := Q.FieldAsIntNullable('CREDITO_MONOFASICO');
  if not TryPermissaoCreditoNullableDeCodigo(CodigoMonofasico, CreditoMonofasico) then
    raise Exception.CreateFmt(
      'Código de crédito na monofasia inválido (%s) na operação interna.',
      [CodigoMonofasico.ToText()]
    );

  Result := ConfiguracaoCustoOperacaoInterna.Create(CreditoRegular, CreditoMonofasico);
end;

function CreateItemFromQuery(
  Q: QueryResult;
  const E: TArrayInteger;
  CarregarConfiguracoes: Boolean
): OperacaoInternaEtd;
var
  Sentido: SentidoOperacaoInterna;
  ConfiguracaoCusto: ConfiguracaoCustoOperacaoInterna;
begin
  Sentido := LerSentido(Q);
  if CarregarConfiguracoes then
    ConfiguracaoCusto := LerConfiguracaoCusto(Q)
  else
    ConfiguracaoCusto := ConfiguracaoCustoOperacaoInterna.Vazia;

  Result := OperacaoInternaEtd.Create(
    Q.FieldAsString('id'),
    Q.FieldAsInteger('seqid'),
    Q.FieldAsString('descricao'),
    Q.FieldAsDateTime('data_cadastro'),
    Q.FieldAsDateTime('data_alteracao'),
    StatusRegistroEnum(Q.FieldAsInteger('ativo')),
    E,
    Sentido,
    ConfiguracaoCusto,
    CarregarConfiguracoes
  );
end;

{ OperacoesInternasRepository }

function OperacoesInternasRepository.ListCurrentAndActives(
  const CurrentId: string
): OperacoesInternasEtd;
var
  EmpresasId, EVazio: TArrayInteger;
  registro: OperacaoInternaEtd;
  qryResult: QueryResult;
  count: Integer;

  procedure AddEmpresa(Q: QueryResult);
  begin
    if not Q.FieldIsNull('COD_EMPRESA') then
    begin
      if count >= Length(EmpresasId) then
        SetLength(EmpresasId, Length(EmpresasId) * 2);

      EmpresasId[count] := Q.FieldAsInteger('COD_EMPRESA');
      Inc(count);
    end;
  end;

begin
  Result := OperacoesInternasEtd.Create;
  SetLength(EVazio, 0);

  qryResult := FConnection.CreateQuery(
    'select o.id, o.seqid, o.descricao, o.data_cadastro, o.data_alteracao, o.ativo, ' +
    ' o.sentido, e.COD_EMPRESA ' +
    'from OP_INTERNAS o ' +
    'left join OP_INTERNAS_EMP e on e.OP_INTERNA_ID = o.ID ' +
    'where o.id = :CURRENT_ID or o.ATIVO = 1 ' +
    'order by o.descricao, o.id, e.cod_empresa ',
    ParametersBuilder.Create(1).ByName('CURRENT_ID', CurrentId).Build()
  );
  try
    if qryResult.IsEmpty then
      Exit;

    SetLength(EmpresasId, 10);
    count := 0;
    registro := CreateItemFromQuery(qryResult, EVazio, False);

    try
      while not qryResult.DataSet.Eof do
      begin
        if qryResult.FieldAreEquals('ID', registro.Id) then
          AddEmpresa(qryResult)
        else
        begin
          SetLength(EmpresasId, count);
          registro.EmpresasId := EmpresasId;
          Result.Add(registro);
          registro := nil;
          SetLength(EmpresasId, 10);
          count := 0;
          AddEmpresa(qryResult);
          registro := CreateItemFromQuery(qryResult, EVazio, False);
        end;

        qryResult.DataSet.Next();
      end;

      SetLength(EmpresasId, count);
      registro.EmpresasId := EmpresasId;
      Result.Add(registro);

    except
      on E: Exception do
      begin
        registro.Free();
        Result.Free();
        raise;
      end;
    end;

  finally
    qryResult.Free();
  end;
end;

function OperacoesInternasRepository.PossuiUsoEmDocumentos(const Id: string): Boolean;
var
  query: QueryResult;
begin
  query := FConnection.CreateQuery(
    'select 1 ' +
    'from RDB$DATABASE ' +
    'where exists (select 1 from NOTAFISCAL where OP_INTERNA_ID = :OP_INTERNA_ID) ' +
    '   or exists (select 1 from NOTAFISCAL_ITEM where OP_INTERNA_ID = :OP_INTERNA_ID) ' +
    '   or exists (select 1 from NFCE where OP_INTERNA_ID = :OP_INTERNA_ID) ' +
    '   or exists (select 1 from NFSE where OP_INTERNA_ID = :OP_INTERNA_ID)',
    ParametersBuilder.Create(1).ByName('OP_INTERNA_ID', Id).Build()
  );
  try
    Result := not query.IsEmpty;
  finally
    query.Free();
  end;
end;

function OperacoesInternasRepository.GetById(const Id: string): OperacaoInternaEtd;
var
  EmpresasId: TArrayInteger;
  query: QueryResult;
begin
  query := FConnection.CreateQuery(
    'select o.id, o.seqid, o.descricao, o.data_cadastro, o.data_alteracao, o.ativo, ' +
    ' o.sentido, c.credito_regular, c.credito_monofasico, e.COD_EMPRESA ' +
    'from OP_INTERNAS o ' +
    'left join OP_INTERNAS_CUSTO c on c.OP_INTERNA_ID = o.ID ' +
    'left join OP_INTERNAS_EMP e on e.OP_INTERNA_ID = o.ID ' +
    'where o.id = :ID',
    ParametersBuilder.Create(1).ByName('ID', Id).Build()
  );
  try
    EmpresasId := query.GetArrayIntFrom('COD_EMPRESA');

    if query.IsEmpty then
      Result := nil
    else
      Result := CreateItemFromQuery(query, EmpresasId, True);

  finally
    query.Free();
  end;
end;

function OperacoesInternasRepository.Post(Input: OperacaoInternaEtd): OperacaoInternaEtd;
var
  NovoId: string;
  Params: ParametersValues;
  transacao: ITransaction;
begin
  if Input = nil then
    raise Exception.Create('Operação interna não informada.');

  if not Input.ConfiguracoesCarregadas then
    raise Exception.Create('Operação interna carregada sem configurações não pode ser persistida.');

  NovoId := GenerateNewUUID();
  Params := ParametersBuilder.Create(3)
    .ByName('ID', NovoId)
    .ByName('DESCRICAO', Input.Descricao)
    .ByName('SENTIDO', SentidoOperacaoInternaParaCodigo(Input.Sentido))
    .Build();

  transacao := FConnection.BeginTransaction();
  try
    FConnection.ExecuteCommand(
      'INSERT INTO OP_INTERNAS ' +
      '(ID, SEQID, DESCRICAO, SENTIDO) ' +
      'VALUES ' +
      '(:ID, (coalesce((SELECT MAX(SEQID) FROM OP_INTERNAS), 0) + 1), :DESCRICAO, :SENTIDO)',
      Params
    );

    if Length(Input.EmpresasId) > 0 then
      FConnection.ExecuteCommand(
        Format(
          'INSERT INTO OP_INTERNAS_EMP ' +
          '  (OP_INTERNA_ID, COD_EMPRESA) ' +
          'SELECT CAST(:ID AS CHAR(36)), E.COD_EMPRESA FROM EMPRESA E ' +
          'WHERE E.COD_EMPRESA IN (%s) ',
          [StringService.Join(',', ArrayService.IntArrayToStringArray(Input.EmpresasId))]
        ),
        ParametersBuilder.Create(1).ByName('ID', NovoId).Build()
      );

    if (Input.Sentido <> soiSaida) and Input.ConfiguracaoCusto.PossuiAlgumValor then
      FConnection.ExecuteCommand(
        'INSERT INTO OP_INTERNAS_CUSTO ' +
        '  (OP_INTERNA_ID, CREDITO_REGULAR, CREDITO_MONOFASICO) ' +
        'VALUES ' +
        '  (:OP_INTERNA_ID, :CREDITO_REGULAR, :CREDITO_MONOFASICO)',
        ParametersBuilder.Create(3)
          .ByName('OP_INTERNA_ID', NovoId)
          .ByName('CREDITO_REGULAR', PermissaoCreditoNullableParaCodigo(Input.ConfiguracaoCusto.CreditoRegular))
          .ByName('CREDITO_MONOFASICO', PermissaoCreditoNullableParaCodigo(Input.ConfiguracaoCusto.CreditoMonofasico))
          .Build()
      );

    transacao.Commit();
    transacao.FreeTransaction();

  except
    on E: Exception do
    begin
      transacao.Rollback();
      transacao.FreeTransaction();
      raise;
    end;
  end;

  Result := GetById(NovoId);
end;

function OperacoesInternasRepository.Put(Input: OperacaoInternaEtd): OperacaoInternaEtd;
var
  Params: ParametersValues;
  transacao: ITransaction;
begin
  if Input = nil then
    raise Exception.Create('Operação interna não informada.');

  if not Input.ConfiguracoesCarregadas then
    raise Exception.Create('Operação interna carregada sem configurações não pode ser persistida.');

  Params := ParametersBuilder.Create(4)
    .ByName('DESCRICAO', Input.Descricao)
    .ByName('ATIVO', Ord(Input.Ativo))
    .ByName('SENTIDO', SentidoOperacaoInternaParaCodigo(Input.Sentido))
    .ByName('ID', Input.Id)
    .Build();

  transacao := FConnection.BeginTransaction();

  try
    FConnection.ExecuteCommand(
      'UPDATE OP_INTERNAS ' +
      'SET DESCRICAO = :DESCRICAO, ATIVO = :ATIVO, SENTIDO = :SENTIDO, DATA_ALTERACAO = CURRENT_TIMESTAMP ' +
      'WHERE ID = :ID',
      Params
    );

    if Length(Input.EmpresasId) = 0 then
      FConnection.ExecuteCommand(
        'DELETE FROM OP_INTERNAS_EMP ' +
        'WHERE OP_INTERNA_ID = :ID ',
        ParametersBuilder.Create(1).ByName('ID', Input.Id).Build()
      )
    else
    begin
      FConnection.ExecuteCommand(
        Format(
          'DELETE FROM OP_INTERNAS_EMP ' +
          'WHERE OP_INTERNA_ID = :ID ' +
          'AND COD_EMPRESA NOT IN (%s)',
          [StringService.Join(',', ArrayService.IntArrayToStringArray(Input.EmpresasId))]
        ),
        ParametersBuilder.Create(1).ByName('ID', Input.Id).Build()
      );

      FConnection.ExecuteCommand(
        Format(
          'INSERT INTO OP_INTERNAS_EMP ' +
          '  (OP_INTERNA_ID, COD_EMPRESA) ' +
          'SELECT CAST(:ID AS CHAR(36)), E.COD_EMPRESA FROM EMPRESA E ' +
          '  LEFT JOIN OP_INTERNAS_EMP O ON ' +
          '    O.COD_EMPRESA = E.COD_EMPRESA AND' +
          '    O.OP_INTERNA_ID = :ID ' +
          'WHERE E.COD_EMPRESA IN (%s) ' +
          'AND O.OP_INTERNA_ID IS NULL ',
          [StringService.Join(',', ArrayService.IntArrayToStringArray(Input.EmpresasId))]
        ),
        ParametersBuilder.Create(1).ByName('ID', Input.Id).Build()
      );
    end;

    if (Input.Sentido = soiSaida) or (not Input.ConfiguracaoCusto.PossuiAlgumValor) then
      FConnection.ExecuteCommand(
        'DELETE FROM OP_INTERNAS_CUSTO WHERE OP_INTERNA_ID = :ID',
        ParametersBuilder.Create(1).ByName('ID', Input.Id).Build()
      )
    else
      FConnection.ExecuteCommand(
        'UPDATE OR INSERT INTO OP_INTERNAS_CUSTO ' +
        '  (OP_INTERNA_ID, CREDITO_REGULAR, CREDITO_MONOFASICO, DATA_ALTERACAO) ' +
        'VALUES ' +
        '  (:ID, :CREDITO_REGULAR, :CREDITO_MONOFASICO, CURRENT_TIMESTAMP) ' +
        'MATCHING (OP_INTERNA_ID)',
        ParametersBuilder.Create(3)
          .ByName('ID', Input.Id)
          .ByName('CREDITO_REGULAR', PermissaoCreditoNullableParaCodigo(Input.ConfiguracaoCusto.CreditoRegular))
          .ByName('CREDITO_MONOFASICO', PermissaoCreditoNullableParaCodigo(Input.ConfiguracaoCusto.CreditoMonofasico))
          .Build()
      );

    transacao.Commit();
    transacao.FreeTransaction();

  except
    on E: Exception do
    begin
      transacao.Rollback();
      transacao.FreeTransaction();
      raise;
    end;
  end;

  Result := GetById(Input.Id);
end;

end.