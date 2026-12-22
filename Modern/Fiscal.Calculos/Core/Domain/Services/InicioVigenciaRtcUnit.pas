unit InicioVigenciaRtcUnit;

// Adaptação do ERP sem correspondente Java: substitui o ano fixo 2027 da calculadora pelos Marcos Fiscais do
// IBS/CBS e do Imposto Seletivo.
// Decisão: DEC-13

interface

uses
  TipoComunsUnit;

type
  IInicioVigenciaRtcProvider = interface
    ['{23C90B2F-B5FA-4834-94EA-6590415DF235}']
    function ObterIbsCbs: TDate;
    function ObterImpostoSeletivo: TDate;
  end;

  InicioVigenciaRtc = class
  public
    class procedure Registrar(const AProvider: IInicioVigenciaRtcProvider); static;
    class function DataIbsCbs: TDate; static;
    class function DescricaoIbsCbs: string; static;
    class function AntesDoInicioIbsCbs(const ADataFatoGerador: TDateTime): Boolean; static;
    class function AntesDoInicioIbsCbsFatoGerador(const AAnoFatoGerador: Integer;
      const ADataFatoGerador: TDateTime): Boolean; static;
    class function DataImpostoSeletivo: TDate; static;
    class function AntesDoInicioImpostoSeletivo(const ADataFatoGerador: TDateTime): Boolean; static;
  end;

implementation

uses
  SysUtils,
  DateUtils;

const
  // Sem provedor registrado vale a data da calculadora Java, preservando a suíte oficial.
  ANO_INICIO_JAVA = 2027;

var
  GProvider: IInicioVigenciaRtcProvider;

class procedure InicioVigenciaRtc.Registrar(const AProvider: IInicioVigenciaRtcProvider);
begin
  GProvider := AProvider;
end;

class function InicioVigenciaRtc.DataIbsCbs: TDate;
begin
  if Assigned(GProvider) then
    Result := DateOf(GProvider.ObterIbsCbs())
  else
    Result := EncodeDate(ANO_INICIO_JAVA, 1, 1);
end;

class function InicioVigenciaRtc.DescricaoIbsCbs: string;
var
  Inicio: TDate;
begin
  Inicio := DataIbsCbs();
  if (MonthOf(Inicio) = 1) and (DayOf(Inicio) = 1) then
    Result := IntToStr(YearOf(Inicio))
  else
    Result := FormatDateTime('dd"/"mm"/"yyyy', Inicio);
end;

class function InicioVigenciaRtc.AntesDoInicioIbsCbs(const ADataFatoGerador: TDateTime): Boolean;
begin
  Result := DateOf(ADataFatoGerador) < DataIbsCbs();
end;

class function InicioVigenciaRtc.AntesDoInicioIbsCbsFatoGerador(const AAnoFatoGerador: Integer;
  const ADataFatoGerador: TDateTime): Boolean;
begin
  if ADataFatoGerador > 0 then
    Result := AntesDoInicioIbsCbs(ADataFatoGerador)
  else
    Result := AAnoFatoGerador < YearOf(DataIbsCbs());
end;

class function InicioVigenciaRtc.DataImpostoSeletivo: TDate;
begin
  if Assigned(GProvider) then
    Result := DateOf(GProvider.ObterImpostoSeletivo())
  else
    Result := EncodeDate(ANO_INICIO_JAVA, 1, 1);
end;

class function InicioVigenciaRtc.AntesDoInicioImpostoSeletivo(const ADataFatoGerador: TDateTime): Boolean;
begin
  Result := DateOf(ADataFatoGerador) < DataImpostoSeletivo();
end;

initialization

finalization
  GProvider := nil;

end.
