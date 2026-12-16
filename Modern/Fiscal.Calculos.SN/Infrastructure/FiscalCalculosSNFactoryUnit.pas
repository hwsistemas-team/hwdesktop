unit FiscalCalculosSNFactoryUnit;

interface

uses
  IDatabaseConnectionUnit,
  IParametrizacaoSimplesNacionalRepositoryUnit,
  SimplesNacionalNaoAssistidoServiceUnit,
  AtividadeSimplesServiceUnit;

type
  FiscalCalculosSNFactory = class(TObject)
  private
    FDatabaseConnection: IDatabaseConnection;
    FParametrizacao: IParametrizacaoSimplesNacionalRepository;
  public
    constructor Create(const ADatabaseConnection: IDatabaseConnection;
      const AParametrizacao: IParametrizacaoSimplesNacionalRepository);
    function CriarSimplesNacionalNaoAssistidoService:
      ISimplesNacionalNaoAssistidoService;
    function CriarAtividadeSimplesService: IAtividadeSimplesService;
  end;

implementation

uses
  IClassificacaoTributariaSimplesRepositoryUnit,
  ClassificacaoTributariaSimplesRepositoryUnit,
  IAtividadeSimplesRepositoryUnit,
  AtividadeSimplesRepositoryUnit;

constructor FiscalCalculosSNFactory.Create(
  const ADatabaseConnection: IDatabaseConnection;
  const AParametrizacao: IParametrizacaoSimplesNacionalRepository);
begin
  inherited Create;
  FDatabaseConnection := ADatabaseConnection;
  FParametrizacao := AParametrizacao;
end;

function FiscalCalculosSNFactory.CriarSimplesNacionalNaoAssistidoService:
  ISimplesNacionalNaoAssistidoService;
var
  Classificacao: IClassificacaoTributariaSimplesRepository;
begin
  Classificacao := ClassificacaoTributariaSimplesRepository.Create(
    FDatabaseConnection);
  Result := SimplesNacionalNaoAssistidoService.Create(FParametrizacao,
    Classificacao);
end;

function FiscalCalculosSNFactory.CriarAtividadeSimplesService:
  IAtividadeSimplesService;
var
  Atividade: IAtividadeSimplesRepository;
  Classificacao: IClassificacaoTributariaSimplesRepository;
begin
  Atividade := AtividadeSimplesRepository.Create(FDatabaseConnection);
  Classificacao := ClassificacaoTributariaSimplesRepository.Create(
    FDatabaseConnection);
  Result := AtividadeSimplesService.Create(Atividade, Classificacao);
end;

end.
