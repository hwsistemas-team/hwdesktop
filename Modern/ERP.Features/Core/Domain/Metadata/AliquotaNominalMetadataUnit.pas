unit AliquotaNominalMetadataUnit;

interface

uses
  EntityMetadataUnit;

type
  TAliquotaNominalMetadata = class
  public
    class function GetMetadata: EntityMetadata; static;
  end;

implementation

{ TAliquotaNominalMetadata }

class function TAliquotaNominalMetadata.GetMetadata: EntityMetadata;
begin
  Result := EntityMetadata.Create('Alíquota Nominal', 'ALIQUOTA_NOMINAL');

  // Atributos vinculados
  Result.RegisterField('Id', 'ID', 'ID');
  Result.RegisterField('Origem', 'ORIGEM', 'Origem');
  Result.RegisterField('TipoTributo', 'TIPO_TRIBUTO', 'Tributo');
  Result.RegisterField('TipoAliquota', 'TIPO_ALIQUOTA', 'Tipo de alíquota');
  Result.RegisterField('CodigoUfIbge', 'CODIGO_UF_IBGE', 'Código UF (IBGE)');
  Result.RegisterField('CodigoMunIbge', 'CODIGO_MUN_IBGE', 'Código Município (IBGE)');
  Result.RegisterField('Aliquota', 'ALIQUOTA', 'Alíquota (%)');
  Result.RegisterField('InicioVigencia', 'INICIO_VIGENCIA', 'Início da vigência');
  Result.RegisterField('FimVigencia', 'FIM_VIGENCIA', 'Fim da vigência');
  Result.RegisterField('FonteOficial', 'FONTE_OFICIAL', 'Fonte oficial');
  Result.RegisterField('Ativo', 'ATIVO', 'Ativo');
  Result.RegisterField('RevisaoPendente', 'REVISAO_PENDENTE', 'Revisão pendente');
  Result.RegisterField('RevisadoEm', 'REVISADO_EM', 'Revisado em');
  Result.RegisterField('RelLogico', 'REL_LOGICO', 'Relógio lógico');
  Result.RegisterField('AtualizadoEm', 'ATUALIZADO_EM', 'Atualizado em');

  // Atributos sem vinculo com a tabela

  // Campos da tabela sem vinculo com a classe
end;

end.
