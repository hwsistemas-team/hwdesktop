unit FakeMunicipiosRepositoryUnit;

interface

uses
  EstadoEtdUnit,
  MunicipioEtdUnit,
  IMunicipiosRepositoryUnit;

type
  TMunicipioFakeItem = record
    CodigoMunIbge: Integer;
    CodigoUfIbge: Integer;
    NomeMunicipio: string;
  end;

  TFakeMunicipiosRepository = class(IMunicipiosRepository)
  private
    FUfs: EstadosEtd;
    FMunicipios: array of TMunicipioFakeItem;
    function ObterEstadoPorCodigo(ACodigoUfIbge: Integer): EstadoEtd;
  public
    constructor Create;

    procedure AdicionarUf(ACodigoUfIbge: Integer; const ASiglaUf, ANomeUf: string);
    procedure AdicionarMunicipio(
      ACodigoMunIbge, ACodigoUfIbge: Integer;
      const ANomeMunicipio: string
    );

    function ObterMunicipio(Codigo: Integer): MunicipioEtd; override;
    function ListarTodos(): MunicipiosEtd; override;
    function ExisteUfIbgeAtiva(ACodigoUfIbge: Integer): Boolean; override;
    function ExisteMunicipioIbgeAtivo(ACodigoMunIbge, ACodigoUfIbge: Integer): Boolean; override;
    function ListarUfsAtivas(): EstadosEtd; override;
    function ListarMunicipiosAtivosPorUf(ACodigoUfIbge: Integer): MunicipiosEtd; override;
  end;

implementation

uses
  SysUtils;

{ TFakeMunicipiosRepository }

constructor TFakeMunicipiosRepository.Create;
begin
  inherited Create(nil);
  SetLength(FUfs, 0);
  SetLength(FMunicipios, 0);
end;

function TFakeMunicipiosRepository.ObterEstadoPorCodigo(ACodigoUfIbge: Integer): EstadoEtd;
var
  indice: Integer;
begin
  for indice := Low(FUfs) to High(FUfs) do
    if FUfs[indice].Codigo = ACodigoUfIbge then
    begin
      Result := FUfs[indice];
      Exit;
    end;

  Result := EstadoEtd.Create(ACodigoUfIbge, '', '');
end;

procedure TFakeMunicipiosRepository.AdicionarUf(
  ACodigoUfIbge: Integer;
  const ASiglaUf, ANomeUf: string
);
var
  tamanho: Integer;
begin
  tamanho := Length(FUfs);
  SetLength(FUfs, tamanho + 1);
  FUfs[tamanho] := EstadoEtd.Create(ACodigoUfIbge, ASiglaUf, ANomeUf);
end;

procedure TFakeMunicipiosRepository.AdicionarMunicipio(
  ACodigoMunIbge, ACodigoUfIbge: Integer;
  const ANomeMunicipio: string
);
var
  tamanho: Integer;
begin
  tamanho := Length(FMunicipios);
  SetLength(FMunicipios, tamanho + 1);
  FMunicipios[tamanho].CodigoMunIbge := ACodigoMunIbge;
  FMunicipios[tamanho].CodigoUfIbge := ACodigoUfIbge;
  FMunicipios[tamanho].NomeMunicipio := ANomeMunicipio;
end;

function TFakeMunicipiosRepository.ObterMunicipio(Codigo: Integer): MunicipioEtd;
begin
  raise Exception.Create(
    'TFakeMunicipiosRepository.ObterMunicipio não configurado para este teste.');
end;

function TFakeMunicipiosRepository.ListarTodos(): MunicipiosEtd;
begin
  raise Exception.Create(
    'TFakeMunicipiosRepository.ListarTodos não configurado para este teste.');
end;

function TFakeMunicipiosRepository.ExisteUfIbgeAtiva(ACodigoUfIbge: Integer): Boolean;
var
  indice: Integer;
begin
  Result := False;
  for indice := Low(FUfs) to High(FUfs) do
    if FUfs[indice].Codigo = ACodigoUfIbge then
    begin
      Result := True;
      Exit;
    end;
end;

function TFakeMunicipiosRepository.ExisteMunicipioIbgeAtivo(
  ACodigoMunIbge, ACodigoUfIbge: Integer
): Boolean;
var
  indice: Integer;
begin
  Result := False;
  for indice := Low(FMunicipios) to High(FMunicipios) do
    if (FMunicipios[indice].CodigoMunIbge = ACodigoMunIbge) and
       (FMunicipios[indice].CodigoUfIbge = ACodigoUfIbge) then
    begin
      Result := True;
      Exit;
    end;
end;

function TFakeMunicipiosRepository.ListarUfsAtivas(): EstadosEtd;
var
  indice: Integer;
begin
  SetLength(Result, Length(FUfs));
  for indice := Low(FUfs) to High(FUfs) do
    Result[indice] := FUfs[indice].Clone();
end;

function TFakeMunicipiosRepository.ListarMunicipiosAtivosPorUf(
  ACodigoUfIbge: Integer
): MunicipiosEtd;
var
  indice: Integer;
begin
  Result := MunicipiosEtd.Create(True);
  for indice := Low(FMunicipios) to High(FMunicipios) do
    if FMunicipios[indice].CodigoUfIbge = ACodigoUfIbge then
      Result.Add(
        MunicipioEtd.Create(
          FMunicipios[indice].CodigoMunIbge,
          FMunicipios[indice].NomeMunicipio,
          ObterEstadoPorCodigo(FMunicipios[indice].CodigoUfIbge)
        )
      );
end;

end.
