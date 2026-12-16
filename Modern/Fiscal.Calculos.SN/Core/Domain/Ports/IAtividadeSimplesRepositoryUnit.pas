unit IAtividadeSimplesRepositoryUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/atividadesimples/repository/AtividadeSimplesRepository.java
// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/repository/TipoReceitaBrutaSimplesRepository.java

interface

uses
  DateAndTimeNullableUnit,
  AtividadeSimplesCatalogoUnit,
  TipoReceitaBrutaSimplesUnit;

type
  // Java: AtividadeSimplesRepository.VinculoTpDocAtividade
  VinculoTpDocAtividade = record
  private
    FAtividadeId: Integer;
    FTpDoc: Integer;
  public
    class function Create(AAtividadeId, ATpDoc: Integer): VinculoTpDocAtividade; static;
    property AtividadeId: Integer read FAtividadeId;
    // Java: tpDoc (TPDF_TIPO)
    property TpDoc: Integer read FTpDoc;
  end;

  VinculoTpDocAtividadeArray = array of VinculoTpDocAtividade;

  IAtividadeSimplesRepository = interface
    ['{6F1C2A48-9B3D-4E57-A0C8-2D7E5B9F1A63}']
    // Java: AtividadeSimplesRepository.buscarVigentes
    function BuscarVigentes(AData: TDateTime): AtividadeSimplesCatalogoArray;
    // Java: AtividadeSimplesRepository.buscarVinculosTpDocVigentes
    function BuscarVinculosTpDocVigentes(
      AData: TDateTime): VinculoTpDocAtividadeArray;
    // Java: TipoReceitaBrutaSimplesRepository (linha padrao, vocabulario nulo)
    function BuscarTipoReceitaBrutaPadrao(ATpRBSN: Integer; AData: TDateTime;
      out ATipoReceita: TipoReceitaBrutaSimples): Boolean;
    // Java: AtividadeSimplesRepository.contarTiposDfePorTipo
    function ExisteTipoDfe(ATpDoc: Integer): Boolean;
  end;

implementation

class function VinculoTpDocAtividade.Create(AAtividadeId,
  ATpDoc: Integer): VinculoTpDocAtividade;
begin
  Result.FAtividadeId := AAtividadeId;
  Result.FTpDoc := ATpDoc;
end;

end.
