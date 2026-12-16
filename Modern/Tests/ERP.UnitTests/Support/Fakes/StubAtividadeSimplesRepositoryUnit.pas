unit StubAtividadeSimplesRepositoryUnit;

interface

uses
  SysUtils,
  DateAndTimeNullableUnit,
  AtividadeSimplesCatalogoUnit,
  TipoReceitaBrutaSimplesUnit,
  IAtividadeSimplesRepositoryUnit;

type
  StubAtividadeSimplesRepository = class(TInterfacedObject,
    IAtividadeSimplesRepository)
  private
    FAtividades: AtividadeSimplesCatalogoArray;
    FVinculos: VinculoTpDocAtividadeArray;
    FTiposReceita: TipoReceitaBrutaSimplesArray;
    FTiposDfe: array of Integer;
  public
    function BuscarVigentes(AData: TDateTime): AtividadeSimplesCatalogoArray;
    function BuscarVinculosTpDocVigentes(
      AData: TDateTime): VinculoTpDocAtividadeArray;
    function BuscarTipoReceitaBrutaPadrao(ATpRBSN: Integer; AData: TDateTime;
      out ATipoReceita: TipoReceitaBrutaSimples): Boolean;
    function ExisteTipoDfe(ATpDoc: Integer): Boolean;

    procedure AdicionarAtividade(const AAtividade: AtividadeSimplesCatalogo);
    procedure AdicionarVinculo(AAtividadeId, ATpDoc: Integer);
    procedure AdicionarTipoReceita(
      const ATipoReceita: TipoReceitaBrutaSimples);
    procedure AdicionarTipoDfe(ATpDoc: Integer);
  end;

implementation

function StubAtividadeSimplesRepository.BuscarVigentes(
  AData: TDateTime): AtividadeSimplesCatalogoArray;
var
  I, Total: Integer;
begin
  SetLength(Result, 0);
  Total := 0;
  for I := 0 to High(FAtividades) do
    if (Trunc(FAtividades[I].InicioVigencia) <= Trunc(AData)) and
      (FAtividades[I].FimVigencia.IsNull or
        (Trunc(AData) <= Trunc(FAtividades[I].FimVigencia.Value))) then
    begin
      SetLength(Result, Total + 1);
      Result[Total] := FAtividades[I];
      Inc(Total);
    end;
end;

function StubAtividadeSimplesRepository.BuscarVinculosTpDocVigentes(
  AData: TDateTime): VinculoTpDocAtividadeArray;
begin
  Result := Copy(FVinculos, 0, Length(FVinculos));
end;

function StubAtividadeSimplesRepository.BuscarTipoReceitaBrutaPadrao(
  ATpRBSN: Integer; AData: TDateTime;
  out ATipoReceita: TipoReceitaBrutaSimples): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to High(FTiposReceita) do
    if (FTiposReceita[I].Codigo = ATpRBSN) and
      (Trunc(FTiposReceita[I].InicioVigencia) <= Trunc(AData)) and
      (FTiposReceita[I].FimVigencia.IsNull or
        (Trunc(AData) <= Trunc(FTiposReceita[I].FimVigencia.Value))) then
    begin
      ATipoReceita := FTiposReceita[I];
      Exit(True);
    end;
end;

function StubAtividadeSimplesRepository.ExisteTipoDfe(
  ATpDoc: Integer): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to High(FTiposDfe) do
    if FTiposDfe[I] = ATpDoc then
      Exit(True);
end;

procedure StubAtividadeSimplesRepository.AdicionarAtividade(
  const AAtividade: AtividadeSimplesCatalogo);
begin
  SetLength(FAtividades, Length(FAtividades) + 1);
  FAtividades[High(FAtividades)] := AAtividade;
end;

procedure StubAtividadeSimplesRepository.AdicionarVinculo(
  AAtividadeId, ATpDoc: Integer);
begin
  SetLength(FVinculos, Length(FVinculos) + 1);
  FVinculos[High(FVinculos)] := VinculoTpDocAtividade.Create(AAtividadeId,
    ATpDoc);
end;

procedure StubAtividadeSimplesRepository.AdicionarTipoReceita(
  const ATipoReceita: TipoReceitaBrutaSimples);
begin
  SetLength(FTiposReceita, Length(FTiposReceita) + 1);
  FTiposReceita[High(FTiposReceita)] := ATipoReceita;
end;

procedure StubAtividadeSimplesRepository.AdicionarTipoDfe(ATpDoc: Integer);
begin
  SetLength(FTiposDfe, Length(FTiposDfe) + 1);
  FTiposDfe[High(FTiposDfe)] := ATpDoc;
end;

end.
