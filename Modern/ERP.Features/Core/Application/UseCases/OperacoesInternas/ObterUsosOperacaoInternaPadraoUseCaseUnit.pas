unit ObterUsosOperacaoInternaPadraoUseCaseUnit;

interface

uses
  IConfiguracoesRepositoryUnit,
  ISessionContextUnit,
  TipoOperacaoInternaPadraoEnumUnit;

type
  IObterUsosOperacaoInternaPadraoUseCase = interface
    ['{E3A7F204-5D19-4B86-A6C1-9F2E4D8B7C31}']
    function Executar(const AOperacaoInternaId: string): TipoOperacaoInternaPadraoSet;
  end;

  ObterUsosOperacaoInternaPadraoUseCase = class(TInterfacedObject, IObterUsosOperacaoInternaPadraoUseCase)
  private
    FConfiguracoesRepo: IConfiguracoesRepository;
    FSessionContext: ISessionContext;
  public
    constructor Create(AConfiguracoesRepo: IConfiguracoesRepository; ASessionContext: ISessionContext);
    function Executar(const AOperacaoInternaId: string): TipoOperacaoInternaPadraoSet;
  end;

implementation

uses
  SysUtils,
  ConfiguracaoEtdUnit,
  TipoComunsUnit;

constructor ObterUsosOperacaoInternaPadraoUseCase.Create(
  AConfiguracoesRepo: IConfiguracoesRepository;
  ASessionContext: ISessionContext
);
begin
  inherited Create;
  if AConfiguracoesRepo = nil then
    raise Exception.Create('Repositório de configurações não informado.');
  if ASessionContext = nil then
    raise Exception.Create('Contexto de sessão não informado.');

  FConfiguracoesRepo := AConfiguracoesRepo;
  FSessionContext := ASessionContext;
end;

function ObterUsosOperacaoInternaPadraoUseCase.Executar(
  const AOperacaoInternaId: string
): TipoOperacaoInternaPadraoSet;
var
  OperacaoId: string;
  EmpresaId: Integer;
  Chaves: TArrayString;
  Tipo: TipoOperacaoInternaPadraoEnum;
  Configuracoes: ConfiguracaoEtdList;
  Config: ConfiguracaoEtd;
begin
  Result := [];
  OperacaoId := Trim(AOperacaoInternaId);
  EmpresaId := FSessionContext.EmpresaId;
  if (OperacaoId = '') or (EmpresaId <= 0) then
    Exit;

  SetLength(Chaves, Ord(High(TipoOperacaoInternaPadraoEnum)) + 1);
  for Tipo := Low(TipoOperacaoInternaPadraoEnum) to High(TipoOperacaoInternaPadraoEnum) do
    Chaves[Ord(Tipo)] := CHAVES_OP_INTERNA_PADRAO[Tipo];

  Configuracoes := FConfiguracoesRepo.GetByKey(Chaves, EmpresaId);
  if Configuracoes = nil then
    Exit;
  try
    for Tipo := Low(TipoOperacaoInternaPadraoEnum) to High(TipoOperacaoInternaPadraoEnum) do
    begin
      if Configuracoes.TryGet(CHAVES_OP_INTERNA_PADRAO[Tipo], Config) and
        (not Config.ValorString.IsNull) and
        SameText(Trim(Config.ValorString.Value), OperacaoId) then
        Include(Result, Tipo);
    end;
  finally
    Configuracoes.Free;
  end;
end;

end.
