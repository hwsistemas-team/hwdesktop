unit StubAtividadeSimplesServiceUnit;

interface

uses
  SysUtils,
  IntegerNullableUnit,
  StringNullableUnit,
  AtividadeSimplesDomainUnit,
  AtividadeSimplesServiceUnit;

type
  StubAtividadeSimplesService = class(TInterfacedObject,
    IAtividadeSimplesService)
  private
    FCodigoExistente: string;
    FDataMinima: TDate;
    FBuscarChamado: Boolean;
    FUltimoCodigo: string;
    FUltimaData: TDate;
  public
    function Listar(AData: TDateTime; const ATpDoc: IntegerNullable;
      const ACClassTrib: StringNullable): AtividadeSimplesDomainArray;
    function BuscarPorCodigo(const ACodigo: string; AData: TDateTime;
      const ATpDoc: IntegerNullable; const ACClassTrib: StringNullable;
      out AAtividade: AtividadeSimplesDomain): Boolean;

    property CodigoExistente: string read FCodigoExistente write FCodigoExistente;
    property DataMinima: TDate read FDataMinima write FDataMinima;
    property BuscarChamado: Boolean read FBuscarChamado;
    property UltimoCodigo: string read FUltimoCodigo;
    property UltimaData: TDate read FUltimaData;
  end;

implementation

function StubAtividadeSimplesService.Listar(AData: TDateTime;
  const ATpDoc: IntegerNullable;
  const ACClassTrib: StringNullable): AtividadeSimplesDomainArray;
begin
  SetLength(Result, 0);
end;

function StubAtividadeSimplesService.BuscarPorCodigo(const ACodigo: string;
  AData: TDateTime; const ATpDoc: IntegerNullable;
  const ACClassTrib: StringNullable;
  out AAtividade: AtividadeSimplesDomain): Boolean;
begin
  FBuscarChamado := True;
  FUltimoCodigo := ACodigo;
  FUltimaData := AData;

  Result := (FCodigoExistente <> '') and (ACodigo = FCodigoExistente) and
    (Trunc(AData) >= Trunc(FDataMinima));
  if Result then
    AAtividade := Default(AtividadeSimplesDomain);
end;

end.
