unit FakeAliquotasNominaisServiceUnit;

interface

uses
  AliquotasNominaisInputUnit,
  AliquotasNominaisServiceUnit;

type
  TFakeAliquotasNominaisService = class(TInterfacedObject, IAliquotasNominaisService)
  private
    FResultado: AliquotasNominaisInput;
    FErroValidacao: string;
    FDelegado: IAliquotasNominaisService;
    FChamadas: Integer;
    FUltimoInput: AliquotasNominaisConsultaInput;
  public
    constructor Create;

    procedure ConfigurarResultado(const AResultado: AliquotasNominaisInput);
    procedure ConfigurarErroValidacao(const AMensagem: string);
    procedure ConfigurarDelegado(const ADelegado: IAliquotasNominaisService);

    function Obter(const AInput: AliquotasNominaisConsultaInput): AliquotasNominaisInput;

    property Chamadas: Integer read FChamadas;
    property UltimoInput: AliquotasNominaisConsultaInput read FUltimoInput;
  end;

implementation

uses
  EValidacaoNegocioUnit;

{ TFakeAliquotasNominaisService }

constructor TFakeAliquotasNominaisService.Create;
begin
  inherited Create;
  FResultado := AliquotasNominaisInput.NullInstance();
  FErroValidacao := '';
  FChamadas := 0;
end;

procedure TFakeAliquotasNominaisService.ConfigurarResultado(
  const AResultado: AliquotasNominaisInput);
begin
  FResultado := AResultado;
  FErroValidacao := '';
  FDelegado := nil;
end;

procedure TFakeAliquotasNominaisService.ConfigurarErroValidacao(const AMensagem: string);
begin
  FErroValidacao := AMensagem;
end;

procedure TFakeAliquotasNominaisService.ConfigurarDelegado(
  const ADelegado: IAliquotasNominaisService);
begin
  FDelegado := ADelegado;
end;

function TFakeAliquotasNominaisService.Obter(
  const AInput: AliquotasNominaisConsultaInput
): AliquotasNominaisInput;
begin
  Inc(FChamadas);
  FUltimoInput := AInput;

  if FErroValidacao <> '' then
    raise EValidacaoNegocio.Create(FErroValidacao);

  if Assigned(FDelegado) then
    Result := FDelegado.Obter(AInput)
  else
    Result := FResultado;
end;

end.
