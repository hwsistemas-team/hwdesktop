unit RegimeSimplesMetadataUnit;

interface

uses
  EntityMetadataUnit;

type
  TRegimeSimplesMetadata = class
  public
    class function GetMetadata: EntityMetadata; static;
  end;

implementation

{ TRegimeSimplesMetadata }

class function TRegimeSimplesMetadata.GetMetadata: EntityMetadata;
begin
  Result := EntityMetadata.Create('Regime IBS/CBS do Simples', 'REGIME_IBS_CBS_SIMPLES');

  Result.RegisterField('Id', 'ID', 'ID');
  Result.RegisterField('CodEmpresa', 'COD_EMPRESA', 'Empresa');
  Result.RegisterField('InicioVigencia', 'DATA_INI_VIGENCIA', 'Início da vigência');
  Result.RegisterField('FimVigencia', 'DATA_FIM_VIGENCIA', 'Fim da vigência');
  Result.RegisterField('Regime', 'REGIME', 'Regime IBS/CBS (NFS-e)');
  Result.RegisterField('TpRegimeIbsCbs', 'TP_REGIME_IBSCBS', 'Tipo de regime IBS/CBS (NF-e / NFC-e)');
  Result.RegisterField('DataCadastro', 'DATA_CADASTRO', 'Data de cadastro');
  Result.RegisterField('DataAlteracao', 'DATA_ALTERACAO', 'Data de alteração');
end;

end.
