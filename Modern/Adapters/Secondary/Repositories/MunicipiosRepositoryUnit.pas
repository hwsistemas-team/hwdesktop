unit MunicipiosRepositoryUnit;

interface

uses
  CacheableRepositoryUnit,
  IMunicipiosRepositoryUnit,
  QueryResultUnit,
  EstadoEtdUnit,
  MunicipioEtdUnit;

type
  MunicipiosRepository = class(IMunicipiosRepository)
  private
    function CreateItemFromQuery(Q: QueryResult): MunicipioEtd;
  public
    function ObterMunicipio(Codigo: Integer): MunicipioEtd; override;
    function ListarTodos(): MunicipiosEtd; override;
    function ExisteUfIbgeAtiva(ACodigoUfIbge: Integer): Boolean; override;
    function ExisteMunicipioIbgeAtivo(ACodigoMunIbge, ACodigoUfIbge: Integer): Boolean; override;
    function ListarUfsAtivas(): EstadosEtd; override;
    function ListarMunicipiosAtivosPorUf(ACodigoUfIbge: Integer): MunicipiosEtd; override;
  end;

implementation

uses
  SysUtils,
  Contnrs,
  ParameterValueUnit,
  EstadosServiceUnit;

function ContemUf(const ALista: EstadosEtd; ACodigoUfIbge: Integer): Boolean;
var
  indice: Integer;
begin
  Result := False;
  for indice := Low(ALista) to High(ALista) do
    if ALista[indice].Codigo = ACodigoUfIbge then
    begin
      Result := True;
      Exit;
    end;
end;

{ MunicipiosRepository }

function MunicipiosRepository.CreateItemFromQuery(Q: QueryResult): MunicipioEtd;
var
  codigoMun: Integer;
  siglaUf: string;
begin
  codigoMun := Q.FieldAsInteger('codigo_mun_ibge');
  siglaUf := Q.FieldAsString('sigla_uf');
  if siglaUf = '' then
    siglaUf := EstadosService.MunicipioIbgeToUF(codigoMun);

  Result := MunicipioEtd.Create(
    codigoMun,
    Q.FieldAsString('nome_municipio'),
    EstadoEtd.Create(
      Q.FieldAsInteger('codigo_uf_ibge'),
      siglaUf,
      Q.FieldAsString('nome_uf')
    )
  );
end;

function MunicipiosRepository.ListarTodos: MunicipiosEtd;
var
  CacheKey: string;
  Q: QueryResult;
begin
  CacheKey := 'all';

  if FCacheObjs.TryGetValue(CacheKey, TObject(Result)) then
    Exit;

  Q := FConnection.CreateQuery(
    'select c.codigo_uf_ibge, c.nome_uf, c.codigo_mun_ibge, c.nome_municipio, e.sigla_uf from cidades_ibge c' +
    ' left join estados e on e.ibge_codigo_uf = c.codigo_uf_ibge' +
    ' order by c.nome_municipio, c.nome_uf'
  );
  try
    Result := MunicipiosEtd.Create();

    while not Q.Eof do
    begin
      Result.Add( CreateItemFromQuery( Q ));

      Q.Next();
    end;

    FCacheObjs.Add(CacheKey, Result);
  finally
    Q.Free();
  end;
end;

function MunicipiosRepository.ObterMunicipio(Codigo: Integer): MunicipioEtd;
var
  CacheKey: string;
  Q: QueryResult;
begin
  CacheKey := Format('cod_%d', [ Codigo ]);

  if FCacheObjs.TryGetValue(CacheKey, TObject(Result)) then
    Exit;

  Q := FConnection.CreateQuery(
    'select c.codigo_uf_ibge, c.nome_uf, c.codigo_mun_ibge, c.nome_municipio, e.sigla_uf from cidades_ibge c' +
    ' left join estados e on e.ibge_codigo_uf = c.codigo_uf_ibge' +
    ' where c.codigo_mun_ibge = %d', [ Codigo ]
  );
  try

    if Q.IsEmpty then
      Result := nil

    else
      Result := CreateItemFromQuery( Q );

    FCacheObjs.Add(CacheKey, Result);

  finally
    Q.Free();
  end;
end;

function MunicipiosRepository.ExisteUfIbgeAtiva(ACodigoUfIbge: Integer): Boolean;
var
  Q: QueryResult;
begin
  Result := False;
  if ACodigoUfIbge <= 0 then
    Exit;

  Q := FConnection.CreateQuery(
    'SELECT FIRST 1 1 FROM ESTADOS' +
    ' WHERE COALESCE(ATIVO, 1) = 1' +
    '   AND IBGE_CODIGO_UF = :CODIGO_UF_IBGE',
    ParametersBuilder.Create(1)
      .ByName('CODIGO_UF_IBGE', ACodigoUfIbge)
      .Build()
  );
  try
    Result := not Q.IsEmpty;
  finally
    Q.Free();
  end;
end;

function MunicipiosRepository.ExisteMunicipioIbgeAtivo(
  ACodigoMunIbge, ACodigoUfIbge: Integer
): Boolean;
var
  Q: QueryResult;
begin
  Result := False;
  if (ACodigoMunIbge <= 0) or (ACodigoUfIbge <= 0) then
    Exit;

  Q := FConnection.CreateQuery(
    'SELECT FIRST 1 1 FROM CIDADES_IBGE' +
    ' WHERE COALESCE(ATIVO, 1) = 1' +
    '   AND CODIGO_MUN_IBGE = :CODIGO_MUN_IBGE' +
    '   AND CODIGO_UF_IBGE = :CODIGO_UF_IBGE',
    ParametersBuilder.Create(2)
      .ByName('CODIGO_MUN_IBGE', ACodigoMunIbge)
      .ByName('CODIGO_UF_IBGE', ACodigoUfIbge)
      .Build()
  );
  try
    Result := not Q.IsEmpty;
  finally
    Q.Free();
  end;
end;

function MunicipiosRepository.ListarUfsAtivas(): EstadosEtd;
var
  Q: QueryResult;
  codigoUf: Integer;
  siglaUf: string;
  tamanho: Integer;
begin
  SetLength(Result, 0);

  Q := FConnection.CreateQuery(
    'SELECT IBGE_CODIGO_UF, SIGLA_UF, NOME_UF FROM ESTADOS' +
    ' WHERE COALESCE(ATIVO, 1) = 1' +
    '   AND IBGE_CODIGO_UF IS NOT NULL' +
    '   AND IBGE_CODIGO_UF > 0' +
    ' ORDER BY SIGLA_UF, NOME_UF, CODIGO_UF'
  );
  try
    while not Q.Eof do
    begin
      codigoUf := Q.FieldAsInteger('IBGE_CODIGO_UF');
      siglaUf := Trim(Q.FieldAsString('SIGLA_UF'));

      if (siglaUf <> '') and (not ContemUf(Result, codigoUf)) then
      begin
        tamanho := Length(Result);
        SetLength(Result, tamanho + 1);
        Result[tamanho] := EstadoEtd.Create(
          codigoUf,
          siglaUf,
          Q.FieldAsString('NOME_UF')
        );
      end;

      Q.Next();
    end;
  finally
    Q.Free();
  end;
end;

function MunicipiosRepository.ListarMunicipiosAtivosPorUf(
  ACodigoUfIbge: Integer
): MunicipiosEtd;
var
  Q: QueryResult;
begin
  Result := MunicipiosEtd.Create(True);
  if ACodigoUfIbge <= 0 then
    Exit;

  try
    // Subconsulta escalar evita duplicar municípios quando ESTADOS possui mais de uma linha por UF IBGE.
    Q := FConnection.CreateQuery(
      'SELECT C.CODIGO_UF_IBGE, C.NOME_UF, C.CODIGO_MUN_IBGE, C.NOME_MUNICIPIO,' +
      '       (SELECT FIRST 1 E.SIGLA_UF FROM ESTADOS E' +
      '         WHERE COALESCE(E.ATIVO, 1) = 1 AND E.IBGE_CODIGO_UF = C.CODIGO_UF_IBGE' +
      '         ORDER BY E.CODIGO_UF) AS SIGLA_UF' +
      ' FROM CIDADES_IBGE C' +
      ' WHERE COALESCE(C.ATIVO, 1) = 1' +
      '   AND C.CODIGO_UF_IBGE = :CODIGO_UF_IBGE' +
      ' ORDER BY C.NOME_MUNICIPIO, C.CODIGO_MUN_IBGE',
      ParametersBuilder.Create(1)
        .ByName('CODIGO_UF_IBGE', ACodigoUfIbge)
        .Build()
    );
    try
      while not Q.Eof do
      begin
        Result.Add(CreateItemFromQuery(Q));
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

end.
