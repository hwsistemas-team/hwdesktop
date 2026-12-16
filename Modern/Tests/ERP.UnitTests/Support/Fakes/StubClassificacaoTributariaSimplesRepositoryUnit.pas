unit StubClassificacaoTributariaSimplesRepositoryUnit;

interface

uses
  SysUtils,
  DateAndTimeNullableUnit,
  ClassificacaoTributariaSimplesUnit,
  TipoDfeSimplesUnit,
  IClassificacaoTributariaSimplesRepositoryUnit;

type
  StubClassificacaoTributariaSimplesRepository = class(TInterfacedObject,
    IClassificacaoTributariaSimplesRepository)
  public
    function BuscarVigentes(const AClassTrib: string;
      AData: TDateTime): ClassificacaoTributariaSimplesArray;
    function ContarVinculosComTpDoc(AClassificacaoId, ATpDoc: Integer;
      AData: TDateTime): Integer;
    function ContarTratamentosNaoImplementados(const AClassTrib: string;
      AData: TDateTime): Integer;
    function BuscarTiposDfeVigentes(ATpDoc: Integer;
      AData: TDateTime): TipoDfeSimplesArray;
  end;

implementation

function InicioTipoDfe: TDateTime;
begin
  Result := EncodeDate(2026, 1, 1);
end;

function StubClassificacaoTributariaSimplesRepository.BuscarVigentes(
  const AClassTrib: string; AData: TDateTime): ClassificacaoTributariaSimplesArray;
var
  Id, TpRBSN: Integer;
begin
  SetLength(Result, 0);
  if AClassTrib = '000001' then
  begin
    Id := 1;
    TpRBSN := 1;
  end
  else if AClassTrib = '550001' then
  begin
    Id := 2;
    TpRBSN := 4;
  end
  else if AClassTrib = '410001' then
  begin
    Id := 3;
    TpRBSN := 0;
  end
  else if AClassTrib = '650001' then
  begin
    Id := 4;
    TpRBSN := 1;
  end
  else if AClassTrib = '260001' then
  begin
    Id := 5;
    TpRBSN := 6;
  end
  else if AClassTrib = '000002' then
  begin
    Id := 6;
    TpRBSN := 2;
  end
  else if AClassTrib = '000003' then
  begin
    Id := 7;
    TpRBSN := 3;
  end
  else if AClassTrib = '000005' then
  begin
    Id := 8;
    TpRBSN := 5;
  end
  else if AClassTrib = '000009' then
  begin
    Id := 9;
    TpRBSN := 9;
  end
  else
    Exit;

  SetLength(Result, 1);
  Result[0] := ClassificacaoTributariaSimples.Create(Id, AClassTrib, TpRBSN,
    InicioTipoDfe, DateNullable.NullInstance);
end;

function StubClassificacaoTributariaSimplesRepository.ContarVinculosComTpDoc(
  AClassificacaoId, ATpDoc: Integer; AData: TDateTime): Integer;
begin
  if (AClassificacaoId in [1, 2, 3, 5]) and ((ATpDoc = 55) or (ATpDoc = 65)) then
    Result := 1
  else
    Result := 0;
end;

function StubClassificacaoTributariaSimplesRepository.
  ContarTratamentosNaoImplementados(const AClassTrib: string;
  AData: TDateTime): Integer;
begin
  if AClassTrib = '620001' then
    Result := 1
  else
    Result := 0;
end;

function StubClassificacaoTributariaSimplesRepository.BuscarTiposDfeVigentes(
  ATpDoc: Integer; AData: TDateTime): TipoDfeSimplesArray;
begin
  SetLength(Result, 0);
  if Trunc(AData) < InicioTipoDfe then
    Exit;

  if ATpDoc = 55 then
  begin
    SetLength(Result, 1);
    Result[0] := TipoDfeSimples.Create(2, 55, 'NF-e', True, InicioTipoDfe,
      DateNullable.NullInstance);
  end
  else if ATpDoc = 65 then
  begin
    SetLength(Result, 1);
    Result[0] := TipoDfeSimples.Create(3, 65, 'NFC-e', True, InicioTipoDfe,
      DateNullable.NullInstance);
  end;
end;

end.
