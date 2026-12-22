unit RegimesSimplesRepositoryUnit;

interface

uses
  TipoComunsUnit,
  IRegimesSimplesRepositoryUnit,
  DateAndTimeNullableUnit,
  RegimeSimplesEtdUnit,
  RegimeSimplesTypesUnit;

type
  RegimesSimplesRepository = class(IRegimesSimplesRepository)
  private
    function Listar(AEmpresaId: Integer; const ABloqueio: string): RegimeSimplesEtdList;
  public
    function ObterPorId(const AId: string; AEmpresaId: Integer): RegimeSimplesEtd; override;
    function ListarPorEmpresa(AEmpresaId: Integer): RegimeSimplesEtdList; override;
    function ListarPorEmpresaParaGravacao(AEmpresaId: Integer): RegimeSimplesEtdList; override;
    function Inserir(const AVigencia: RegimeSimplesEtd): RegimeSimplesEtd; override;
    function Atualizar(const AVigencia: RegimeSimplesEtd): RegimeSimplesEtd; override;
    function DefinirFim(const AId: string; AEmpresaId: Integer; AFim: TDate): Boolean; override;
    function LimparFim(const AId: string; AEmpresaId: Integer): Boolean; override;
    function Excluir(const AId: string; AEmpresaId: Integer; AHoje, AInicioVigencia: TDate;
      const AFimVigencia: DateNullable; ARegime: RegimeApuracaoSimples): Boolean; override;
  end;

implementation

uses
  SysUtils,
  IDataBaseConnectionUnit,
  ParameterValueUnit,
  QueryResultUnit,
  ScalarResultUnit,
  IntegerNullableUnit;

const
  COLUNAS_REGIME =
    'ID, COD_EMPRESA, DATA_INI_VIGENCIA, DATA_FIM_VIGENCIA, REGIME, TP_REGIME_IBSCBS, ' +
    'DATA_CADASTRO, DATA_ALTERACAO';

function CriarDaConsulta(Q: QueryResult): RegimeSimplesEtd;
begin
  Result := RegimeSimplesEtd.Create(
    Q.FieldAsString('ID'),
    Q.FieldAsInteger('COD_EMPRESA'),
    Q.FieldAsDate('DATA_INI_VIGENCIA'),
    Q.FieldAsDateNullable('DATA_FIM_VIGENCIA'),
    RegimeApuracaoSimplesDeCodigo(Q.FieldAsInteger('REGIME')),
    Q.FieldAsDateTime('DATA_CADASTRO'),
    Q.FieldAsDateTime('DATA_ALTERACAO')
  );
  Result.TpRegimeIbsCbs := TipoRegimeIbsCbsSimplesDeCodigo(Q.FieldAsInteger('TP_REGIME_IBSCBS'));
end;

{ RegimesSimplesRepository }

function RegimesSimplesRepository.ObterPorId(const AId: string;
  AEmpresaId: Integer): RegimeSimplesEtd;
var
  Q: QueryResult;
begin
  Result := nil;

  Q := FConnection.CreateQuery(
    'SELECT ' + COLUNAS_REGIME +
    ' FROM REGIME_IBS_CBS_SIMPLES ' +
    ' WHERE ID = :ID ' +
    '   AND COD_EMPRESA = :COD_EMPRESA',
    ParametersBuilder.Create(2)
      .ByName('ID', AId)
      .ByName('COD_EMPRESA', AEmpresaId)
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

function RegimesSimplesRepository.Listar(AEmpresaId: Integer;
  const ABloqueio: string): RegimeSimplesEtdList;
var
  Q: QueryResult;
begin
  Result := RegimeSimplesEtdList.Create();
  try
    Q := FConnection.CreateQuery(
      'SELECT ' + COLUNAS_REGIME +
      ' FROM REGIME_IBS_CBS_SIMPLES ' +
      ' WHERE COD_EMPRESA = :COD_EMPRESA ' +
      ' ORDER BY DATA_INI_VIGENCIA' + ABloqueio,
      ParametersBuilder.Create(1)
        .ByName('COD_EMPRESA', AEmpresaId)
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
    Result.Free;
    raise;
  end;
end;

function RegimesSimplesRepository.ListarPorEmpresa(
  AEmpresaId: Integer): RegimeSimplesEtdList;
begin
  Result := Listar(AEmpresaId, '');
end;

function RegimesSimplesRepository.ListarPorEmpresaParaGravacao(
  AEmpresaId: Integer): RegimeSimplesEtdList;
begin
  Result := Listar(AEmpresaId, ' WITH LOCK');
end;

function RegimesSimplesRepository.Inserir(
  const AVigencia: RegimeSimplesEtd): RegimeSimplesEtd;
var
  NovoId: string;
begin
  NovoId := GenerateNewUUID();

  FConnection.ExecuteCommand(
    'INSERT INTO REGIME_IBS_CBS_SIMPLES ' +
    ' (ID, COD_EMPRESA, DATA_INI_VIGENCIA, DATA_FIM_VIGENCIA, REGIME, TP_REGIME_IBSCBS) ' +
    ' VALUES ' +
    ' (:ID, :COD_EMPRESA, :DATA_INI_VIGENCIA, :DATA_FIM_VIGENCIA, :REGIME, :TP_REGIME_IBSCBS)',
    ParametersBuilder.Create(6)
      .ByName('ID', NovoId)
      .ByName('COD_EMPRESA', AVigencia.CodEmpresa)
      .ByName('DATA_INI_VIGENCIA', DateNullable.Create(Trunc(AVigencia.InicioVigencia)))
      .ByName('DATA_FIM_VIGENCIA', AVigencia.FimVigencia)
      .ByName('REGIME', RegimeApuracaoSimplesCodigo(AVigencia.Regime))
      .ByName('TP_REGIME_IBSCBS', IntegerNullable.CreateOrNull(Ord(AVigencia.TpRegimeIbsCbs)))
      .Build()
  );

  Result := ObterPorId(NovoId, AVigencia.CodEmpresa);

  if Result = nil then
    raise Exception.Create('Vigência do regime do Simples Nacional não encontrada após a inclusão.');
end;

function RegimesSimplesRepository.Atualizar(
  const AVigencia: RegimeSimplesEtd): RegimeSimplesEtd;
begin
  FConnection.ExecuteCommand(
    'UPDATE REGIME_IBS_CBS_SIMPLES ' +
    ' SET DATA_INI_VIGENCIA = :DATA_INI_VIGENCIA, ' +
    '     DATA_FIM_VIGENCIA = :DATA_FIM_VIGENCIA, ' +
    '     REGIME = :REGIME, ' +
    '     TP_REGIME_IBSCBS = :TP_REGIME_IBSCBS, ' +
    '     DATA_ALTERACAO = CURRENT_TIMESTAMP ' +
    ' WHERE ID = :ID ' +
    '   AND COD_EMPRESA = :COD_EMPRESA',
    ParametersBuilder.Create(6)
      .ByName('DATA_INI_VIGENCIA', DateNullable.Create(Trunc(AVigencia.InicioVigencia)))
      .ByName('DATA_FIM_VIGENCIA', AVigencia.FimVigencia)
      .ByName('REGIME', RegimeApuracaoSimplesCodigo(AVigencia.Regime))
      .ByName('TP_REGIME_IBSCBS', IntegerNullable.CreateOrNull(Ord(AVigencia.TpRegimeIbsCbs)))
      .ByName('ID', AVigencia.Id)
      .ByName('COD_EMPRESA', AVigencia.CodEmpresa)
      .Build()
  );

  Result := ObterPorId(AVigencia.Id, AVigencia.CodEmpresa);

  if Result = nil then
    raise Exception.Create('Vigência do regime do Simples Nacional não encontrada após a alteração.');
end;

function RegimesSimplesRepository.DefinirFim(const AId: string;
  AEmpresaId: Integer; AFim: TDate): Boolean;
var
  LScalar: ScalarResult;
begin
  // O RETURNING do Firebird 2.5 devolve uma linha com ID vazio quando nenhuma linha é afetada.
  LScalar := FConnection.ExecuteScalar(
    'UPDATE REGIME_IBS_CBS_SIMPLES ' +
    ' SET DATA_FIM_VIGENCIA = :DATA_FIM_VIGENCIA, ' +
    '     DATA_ALTERACAO = CURRENT_TIMESTAMP ' +
    ' WHERE ID = :ID ' +
    '   AND COD_EMPRESA = :COD_EMPRESA ' +
    '   AND DATA_FIM_VIGENCIA IS NULL ' +
    ' RETURNING ID',
    ParametersBuilder.Create(3)
      .ByName('DATA_FIM_VIGENCIA', DateNullable.Create(Trunc(AFim)))
      .ByName('ID', AId)
      .ByName('COD_EMPRESA', AEmpresaId)
      .Build()
  );
  Result := LScalar.AsString <> '';
end;

function RegimesSimplesRepository.LimparFim(const AId: string;
  AEmpresaId: Integer): Boolean;
var
  LScalar: ScalarResult;
begin
  // O RETURNING do Firebird 2.5 devolve uma linha com ID vazio quando nenhuma linha é afetada.
  LScalar := FConnection.ExecuteScalar(
    'UPDATE REGIME_IBS_CBS_SIMPLES ' +
    ' SET DATA_FIM_VIGENCIA = NULL, ' +
    '     DATA_ALTERACAO = CURRENT_TIMESTAMP ' +
    ' WHERE ID = :ID ' +
    '   AND COD_EMPRESA = :COD_EMPRESA ' +
    ' RETURNING ID',
    ParametersBuilder.Create(2)
      .ByName('ID', AId)
      .ByName('COD_EMPRESA', AEmpresaId)
      .Build()
  );
  Result := LScalar.AsString <> '';
end;

function RegimesSimplesRepository.Excluir(const AId: string; AEmpresaId: Integer;
  AHoje, AInicioVigencia: TDate; const AFimVigencia: DateNullable;
  ARegime: RegimeApuracaoSimples): Boolean;
var
  LScalar: ScalarResult;
  fim: DateNullable;
begin
  if AFimVigencia.HasValue then
    fim := DateNullable.Create(Trunc(AFimVigencia.Value))
  else
    fim := DateNullable.NullInstance();

  // O predicado confere a versão autorizada; são dois parâmetros de fim porque o IBX associa por nome.
  // O dublê dos testes espelha o predicado, exceto CURRENT_DATE.
  LScalar := FConnection.ExecuteScalar(
    'DELETE FROM REGIME_IBS_CBS_SIMPLES ' +
    ' WHERE ID = :ID ' +
    '   AND COD_EMPRESA = :COD_EMPRESA ' +
    '   AND DATA_INI_VIGENCIA = :DATA_INI_VIGENCIA ' +
    '   AND ((DATA_FIM_VIGENCIA IS NULL AND CAST(:FIM_NULO AS DATE) IS NULL) ' +
    '        OR DATA_FIM_VIGENCIA = :FIM) ' +
    '   AND REGIME = :REGIME ' +
    '   AND DATA_INI_VIGENCIA > :HOJE ' +
    '   AND DATA_INI_VIGENCIA > CURRENT_DATE ' +
    ' RETURNING ID',
    ParametersBuilder.Create(7)
      .ByName('ID', AId)
      .ByName('COD_EMPRESA', AEmpresaId)
      .ByName('DATA_INI_VIGENCIA', DateNullable.Create(Trunc(AInicioVigencia)))
      .ByName('FIM_NULO', fim)
      .ByName('FIM', fim)
      .ByName('REGIME', RegimeApuracaoSimplesCodigo(ARegime))
      .ByName('HOJE', DateNullable.Create(Trunc(AHoje)))
      .Build()
  );
  Result := LScalar.AsString <> '';
end;

end.
