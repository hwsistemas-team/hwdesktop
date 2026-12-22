unit INcmAplicavelRepositoryUnit;

interface

uses     
  CacheableRepositoryUnit,
  NcmAplicavelEtdUnit,
  TipoComunsUnit;

type
  INcmAplicavelRepository = class(CacheableRepository)
  public
    function ObterPorNcmeClassificacaoId(NCM: string; ClassificacaoId: Integer; Data: TDate): NcmsAplicaveisEtd; virtual; abstract;
    function ExistePorClassificacaoId(ClassificacaoId: Integer; Data: TDate): Boolean; virtual; abstract;
    // Metodos Java equivalentes (temNcmAplicavel / temExcecaoNcmAplicavel /
    // temNcmAplicavelSemExcecao) nao abstratos (defaults seguros) para preservar
    // os test doubles existentes sem alteracao fora do escopo do incremento.
    function TemNcmAplicavel(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean; virtual;
    function TemExcecaoNcmAplicavel(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean; virtual;
    function TemNcmAplicavelSemExcecao(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean; virtual;
  end;

implementation

function INcmAplicavelRepository.TemNcmAplicavel(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean;
begin
  Result := False;
end;

function INcmAplicavelRepository.TemExcecaoNcmAplicavel(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean;
begin
  Result := False;
end;

function INcmAplicavelRepository.TemNcmAplicavelSemExcecao(const Ncm: string; ClassificacaoId: Integer; Data: TDate): Boolean;
begin
  Result := False;
end;

end.
