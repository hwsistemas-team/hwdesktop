unit INbsAplicavelRepositoryUnit;

interface

uses      
  CacheableRepositoryUnit,
  NbsAplicavelEtdUnit,
  NbsEtdUnit,
  TipoComunsUnit;

type
  INbsAplicavelRepository = class(CacheableRepository)
  public
    function ObterPorNbseClassificacaoId(NCM: string; ClassificacaoId: Integer; Data: TDate): NbssAplicaveisEtd; virtual; abstract;
    function ExistePorClassificacaoId(ClassificacaoId: Integer; Data: TDate): Boolean; virtual; abstract;
    // Metodos Java equivalentes (temNbsAplicavel / temExcecaoNbsAplicavel /
    // temNbsAplicavelSemExcecao) e C06-04 nao abstratos (defaults seguros) para
    // preservar os test doubles existentes sem alteracao fora do escopo do incremento.
    function TemNbsAplicavel(const Nbs: string; ClassificacaoId: Integer; Data: TDate): Boolean; virtual;
    function TemExcecaoNbsAplicavel(const Nbs: string; ClassificacaoId: Integer; Data: TDate): Boolean; virtual;
    function TemNbsAplicavelSemExcecao(const Nbs: string; ClassificacaoId: Integer; Data: TDate): Boolean; virtual;
    function ListarNbsAplicaveisPorClassificacao(ClassificacaoId: Integer; Data: TDate): NbssEtd; virtual;
    function ListarClassificacaoAplicavelPorNbs(const Nbs: string; Data: TDate): TArrayString; virtual;
    function ExisteVinculoParaClassificacao(ClassificacaoId: Integer): Boolean; virtual;
  end;

implementation

function INbsAplicavelRepository.TemNbsAplicavel(const Nbs: string; ClassificacaoId: Integer; Data: TDate): Boolean;
begin
  Result := False;
end;

function INbsAplicavelRepository.TemExcecaoNbsAplicavel(const Nbs: string; ClassificacaoId: Integer; Data: TDate): Boolean;
begin
  Result := False;
end;

function INbsAplicavelRepository.TemNbsAplicavelSemExcecao(const Nbs: string; ClassificacaoId: Integer; Data: TDate): Boolean;
begin
  Result := False;
end;

function INbsAplicavelRepository.ListarNbsAplicaveisPorClassificacao(ClassificacaoId: Integer; Data: TDate): NbssEtd;
begin
  Result := nil;
end;

function INbsAplicavelRepository.ListarClassificacaoAplicavelPorNbs(const Nbs: string; Data: TDate): TArrayString;
begin
  SetLength(Result, 0);
end;

function INbsAplicavelRepository.ExisteVinculoParaClassificacao(ClassificacaoId: Integer): Boolean;
begin
  Result := False;
end;

end.
