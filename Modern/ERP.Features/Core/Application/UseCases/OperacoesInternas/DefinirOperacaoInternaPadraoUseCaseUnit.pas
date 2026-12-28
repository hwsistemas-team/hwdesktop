unit DefinirOperacaoInternaPadraoUseCaseUnit;

interface

uses
  IConfiguracoesRepositoryUnit,
  IDataBaseConnectionUnit,
  ISessionContextUnit,
  TipoOperacaoInternaPadraoEnumUnit;

type
  IDefinirOperacaoInternaPadraoUseCase = interface
    ['{6D4E9A12-8C3B-4F1E-9B72-3A5C8E1D4F09}']
    procedure Executar(ATipo: TipoOperacaoInternaPadraoEnum; const AOperacaoInternaId: string);
  end;

  DefinirOperacaoInternaPadraoUseCase = class(TInterfacedObject, IDefinirOperacaoInternaPadraoUseCase)
  private
    FConnection: IDataBaseConnection;
    FConfiguracoesRepo: IConfiguracoesRepository;
    FSessionContext: ISessionContext;
  public
    constructor Create(
      AConnection: IDataBaseConnection;
      AConfiguracoesRepo: IConfiguracoesRepository;
      ASessionContext: ISessionContext
    );
    procedure Executar(ATipo: TipoOperacaoInternaPadraoEnum; const AOperacaoInternaId: string);
  end;

implementation

uses
  Classes,
  SysUtils,
  ConfiguracaoEtdUnit,
  DateAndTimeNullableUnit,
  DoubleNullableUnit,
  EValidacaoNegocioUnit,
  ITransactionUnit,
  StatusRegistroEnumUnit,
  StringNullableUnit;

constructor DefinirOperacaoInternaPadraoUseCase.Create(
  AConnection: IDataBaseConnection;
  AConfiguracoesRepo: IConfiguracoesRepository;
  ASessionContext: ISessionContext
);
begin
  inherited Create;
  if AConnection = nil then
    raise Exception.Create('Conexão com banco de dados não informada.');
  if AConfiguracoesRepo = nil then
    raise Exception.Create('Repositório de configurações não informado.');
  if ASessionContext = nil then
    raise Exception.Create('Contexto de sessão não informado.');

  FConnection := AConnection;
  FConfiguracoesRepo := AConfiguracoesRepo;
  FSessionContext := ASessionContext;
end;

procedure DefinirOperacaoInternaPadraoUseCase.Executar(
  ATipo: TipoOperacaoInternaPadraoEnum;
  const AOperacaoInternaId: string
);
var
  OperacaoId: string;
  EmpresaId: Integer;
  Chave: string;
  Transacao: ITransaction;
  Existente: ConfiguracaoEtd;
  Configuracao: ConfiguracaoEtd;
  ValorStrings: TStringList;
begin
  OperacaoId := Trim(AOperacaoInternaId);
  if OperacaoId = '' then
    raise EValidacaoNegocio.Create('Operação interna não informada.');

  EmpresaId := FSessionContext.EmpresaId;
  if EmpresaId <= 0 then
    raise EValidacaoNegocio.Create('Empresa da sessão não informada.');

  Chave := CHAVES_OP_INTERNA_PADRAO[ATipo];
  Transacao := FConnection.BeginTransaction();
  try
    try
      Existente := FConfiguracoesRepo.GetByKey(Chave, EmpresaId);
      try
        if Existente = nil then
        begin
          // O legado grava ATIVO = 0 em CONFIG_SISTEMA para essas chaves.
          Configuracao := ConfiguracaoEtd.Create(
            Chave,
            EmpresaId,
            '',
            ConfiguracaoEtdTipoEnumStr[tctBString],
            StringNullable.Create(OperacaoId),
            DoubleNullable.NullInstance(),
            nil,
            DateTimeNullable.NullInstance(),
            '',
            saLixeira
          );
          try
            FConfiguracoesRepo.Post(Configuracao);
          finally
            Configuracao.Free;
          end;
        end
        else
        begin
          ValorStrings := nil;
          if Assigned(Existente.ValorStrings) then
          begin
            ValorStrings := TStringList.Create;
            try
              ValorStrings.Assign(Existente.ValorStrings);
            except
              ValorStrings.Free;
              raise;
            end;
          end;

          Configuracao := ConfiguracaoEtd.Create(
            Chave,
            EmpresaId,
            Existente.Display,
            ConfiguracaoEtdTipoEnumStr[tctBString],
            StringNullable.Create(OperacaoId),
            Existente.ValorDouble,
            ValorStrings,
            Existente.ValorDateTime,
            Existente.Tags,
            saLixeira
          );
          try
            FConfiguracoesRepo.Put(Configuracao);
          finally
            Configuracao.Free;
          end;
        end;
      finally
        Existente.Free;
      end;

      Transacao.Commit();
    except
      Transacao.Rollback();
      raise;
    end;
  finally
    Transacao.FreeTransaction();
  end;
end;

end.
