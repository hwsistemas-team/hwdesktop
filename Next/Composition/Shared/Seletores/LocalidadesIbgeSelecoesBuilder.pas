unit LocalidadesIbgeSelecoesBuilder;

interface

uses
  System.SysUtils, System.Classes, System.Contnrs, SelecaoEntidadeOption, IMunicipiosRepositoryUnit;

// Carregadores dos seletores de UF e município. O identificador de cada opção é o código IBGE.
// O repositório pertence à composição e não é liberado pelos carregadores.
function CriarCarregadorUfs(const AMunicipios: IMunicipiosRepository): TCarregarSelecaoEntidade;
function CriarCarregadorMunicipios(const AMunicipios: IMunicipiosRepository;
  const AObterCodigoUf: TFunc<Integer>): TCarregarSelecaoEntidade;

implementation

uses
  EstadoEtdUnit, MunicipioEtdUnit;

function MontarOpcoesUfs(AMunicipios: IMunicipiosRepository;
  out AOpcoes: TSelecaoEntidadeOptions): Boolean;
var
  Ufs: EstadosEtd;
  I: Integer;
begin
  Result := False;
  SetLength(AOpcoes, 0);

  if AMunicipios = nil then
    Exit;

  try
    Ufs := AMunicipios.ListarUfsAtivas;
    SetLength(AOpcoes, Length(Ufs));
    for I := 0 to High(Ufs) do
    begin
      AOpcoes[I].Id := IntToStr(Ufs[I].Codigo);
      AOpcoes[I].Texto := Trim(Ufs[I].Sigla) + ' - ' + Trim(Ufs[I].Nome);
    end;
    Result := True;
  except
    SetLength(AOpcoes, 0);
  end;
end;

function MontarOpcoesMunicipios(AMunicipios: IMunicipiosRepository; ACodigoUf: Integer;
  out AOpcoes: TSelecaoEntidadeOptions): Boolean;
var
  Lista: MunicipiosEtd;
  Municipio: MunicipioEtd;
  I: Integer;
begin
  Result := False;
  SetLength(AOpcoes, 0);

  if AMunicipios = nil then
    Exit;

  // Sem UF escolhida não há o que consultar.
  if ACodigoUf <= 0 then
  begin
    Result := True;
    Exit;
  end;

  Lista := nil;
  try
    try
      Lista := AMunicipios.ListarMunicipiosAtivosPorUf(ACodigoUf);
      if Lista = nil then
        Exit;

      SetLength(AOpcoes, Lista.Count);
      for I := 0 to Lista.Count - 1 do
      begin
        Municipio := MunicipioEtd(Lista.Items[I]);
        AOpcoes[I].Id := IntToStr(Municipio.Codigo);
        AOpcoes[I].Texto := Trim(Municipio.Nome) + ' (' + IntToStr(Municipio.Codigo) + ')';
      end;
      Result := True;
    except
      SetLength(AOpcoes, 0);
    end;
  finally
    Lista.Free;
  end;
end;

function CriarCarregadorUfs(const AMunicipios: IMunicipiosRepository): TCarregarSelecaoEntidade;
var
  Municipios: IMunicipiosRepository;
begin
  Municipios := AMunicipios;
  Result :=
    function(const AIdAtual: string; out AOpcoes: TSelecaoEntidadeOptions): Boolean
    begin
      Result := MontarOpcoesUfs(Municipios, AOpcoes);
    end;
end;

function CriarCarregadorMunicipios(const AMunicipios: IMunicipiosRepository;
  const AObterCodigoUf: TFunc<Integer>): TCarregarSelecaoEntidade;
var
  Municipios: IMunicipiosRepository;
  ObterCodigoUf: TFunc<Integer>;
begin
  Municipios := AMunicipios;
  ObterCodigoUf := AObterCodigoUf;
  Result :=
    function(const AIdAtual: string; out AOpcoes: TSelecaoEntidadeOptions): Boolean
    begin
      if not Assigned(ObterCodigoUf) then
      begin
        SetLength(AOpcoes, 0);
        Result := False;
        Exit;
      end;

      Result := MontarOpcoesMunicipios(Municipios, ObterCodigoUf(), AOpcoes);
    end;
end;

end.
