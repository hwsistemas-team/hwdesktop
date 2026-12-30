unit FakeAliquotaNominalApiReaderUnit;

interface

uses
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  StatusRegistroEnumUnit,
  TipoTributoEnumUnit,
  AliquotaNominalTypesUnit,
  AliquotaNominalEtdUnit,
  IAliquotaNominalApiReaderUnit;

type
  TFakeAliquotaNominalApiReader = class(TInterfacedObject, IAliquotaNominalApiReader)
  private
    FLinhas: AliquotaNominalEtdList;
    FBaseUrl: string;
    FToken: string;
    FDatabase: string;
    FConfigurado: Boolean;
    FCursorRecebido: SmallInt;
    FChamadas: Integer;
    FFalharLeitura: Boolean;
    FMensagemFalha: string;
  public
    constructor Create;
    destructor Destroy; override;

    procedure LimparLinhas;
    procedure AdicionarEntidade(const AEntidade: AliquotaNominalEtd);
    procedure AdicionarReferencia(
      const AId: string;
      ATipoTributo: TipoTributoEnum;
      AAliquota: Currency;
      AInicioVigencia: TDate;
      const AFimVigencia: DateTimeNullable;
      ARelogioLogico: Integer;
      const AFonteOficial: string = 'LC 214/2025';
      AAtivo: StatusRegistroEnum = saAtivo
    );
    procedure AdicionarPadrao(
      const AId: string;
      ATipoTributo: TipoTributoEnum;
      const ACodigoUfIbge, ACodigoMunIbge: IntegerNullable;
      AAliquota: Currency;
      AInicioVigencia: TDate;
      const AFimVigencia: DateTimeNullable;
      ARelogioLogico: Integer;
      const AFonteOficial: string = 'Lei Estadual/Municipal';
      AAtivo: StatusRegistroEnum = saAtivo
    );

    procedure Configurar(const ABaseUrl, AToken, ADatabase: string);
    function ObterAliquotasNominais(
      const AUltimoRelogioLogico: SmallInt): AliquotaNominalEtdList;

    property Configurado: Boolean read FConfigurado;
    property BaseUrl: string read FBaseUrl;
    property Token: string read FToken;
    property Database: string read FDatabase;
    property CursorRecebido: SmallInt read FCursorRecebido;
    property Chamadas: Integer read FChamadas;
    property FalharLeitura: Boolean read FFalharLeitura write FFalharLeitura;
    property MensagemFalha: string read FMensagemFalha write FMensagemFalha;
  end;

implementation

uses
  SysUtils;

constructor TFakeAliquotaNominalApiReader.Create;
begin
  inherited Create;
  FLinhas := AliquotaNominalEtdList.Create(True);
end;

destructor TFakeAliquotaNominalApiReader.Destroy;
begin
  FLinhas.Free;
  inherited;
end;

procedure TFakeAliquotaNominalApiReader.LimparLinhas;
begin
  FLinhas.Clear;
end;

procedure TFakeAliquotaNominalApiReader.AdicionarEntidade(
  const AEntidade: AliquotaNominalEtd);
begin
  FLinhas.Add(AliquotaNominalEtd(AEntidade.Clone()));
end;

procedure TFakeAliquotaNominalApiReader.AdicionarReferencia(
  const AId: string;
  ATipoTributo: TipoTributoEnum;
  AAliquota: Currency;
  AInicioVigencia: TDate;
  const AFimVigencia: DateTimeNullable;
  ARelogioLogico: Integer;
  const AFonteOficial: string;
  AAtivo: StatusRegistroEnum);
begin
  FLinhas.Add(AliquotaNominalEtd.Create(
    AId,
    oanApi,
    ATipoTributo,
    tanReferencia,
    IntegerNullable.NullInstance(),
    IntegerNullable.NullInstance(),
    AAliquota,
    AInicioVigencia,
    AFimVigencia,
    AFonteOficial,
    AAtivo,
    False,
    DateTimeNullable.NullInstance(),
    IntegerNullable.Create(ARelogioLogico),
    DateTimeNullable.NullInstance()
  ));
end;

procedure TFakeAliquotaNominalApiReader.AdicionarPadrao(
  const AId: string;
  ATipoTributo: TipoTributoEnum;
  const ACodigoUfIbge, ACodigoMunIbge: IntegerNullable;
  AAliquota: Currency;
  AInicioVigencia: TDate;
  const AFimVigencia: DateTimeNullable;
  ARelogioLogico: Integer;
  const AFonteOficial: string;
  AAtivo: StatusRegistroEnum);
begin
  FLinhas.Add(AliquotaNominalEtd.Create(
    AId,
    oanApi,
    ATipoTributo,
    tanPadrao,
    ACodigoUfIbge,
    ACodigoMunIbge,
    AAliquota,
    AInicioVigencia,
    AFimVigencia,
    AFonteOficial,
    AAtivo,
    False,
    DateTimeNullable.NullInstance(),
    IntegerNullable.Create(ARelogioLogico),
    DateTimeNullable.NullInstance()
  ));
end;

procedure TFakeAliquotaNominalApiReader.Configurar(
  const ABaseUrl, AToken, ADatabase: string);
begin
  FBaseUrl := ABaseUrl;
  FToken := AToken;
  FDatabase := ADatabase;
  FConfigurado := True;
end;

function TFakeAliquotaNominalApiReader.ObterAliquotasNominais(
  const AUltimoRelogioLogico: SmallInt): AliquotaNominalEtdList;
var
  I: Integer;
begin
  Inc(FChamadas);
  FCursorRecebido := AUltimoRelogioLogico;

  if FFalharLeitura then
    raise Exception.Create(FMensagemFalha);

  Result := AliquotaNominalEtdList.Create(True);
  for I := 0 to FLinhas.Count - 1 do
    Result.Add(AliquotaNominalEtd(FLinhas[I].Clone()));
end;

end.
