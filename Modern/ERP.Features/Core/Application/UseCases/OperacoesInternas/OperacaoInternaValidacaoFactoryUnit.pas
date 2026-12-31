unit OperacaoInternaValidacaoFactoryUnit;

interface

uses
  IEntityValidatorUnit,
  OperacaoInternaEtdUnit;

type
  TOperacaoInternaValidacaoFactory = class
  public
    class function Build(const AEntity: OperacaoInternaEtd): IEntityValidator;
  end;

implementation

uses
  EntityValidatorFactoryUnit,
  OperacaoInternaMetadataUnit,
  OperacaoInternaTypesUnit;

{ TOperacaoInternaValidacaoFactory }

class function TOperacaoInternaValidacaoFactory.Build(
  const AEntity: OperacaoInternaEtd
): IEntityValidator;
begin
  Result := EntityValidatorFactory.Builder(TOperacaoInternaMetadata.GetMetadata());

  if AEntity = nil then
  begin
    Result.Add('Descricao', 'Operação interna não informada.');
    Exit;
  end;

  Result.Field('Descricao', AEntity.Descricao).IsRequired().HasSize(2, 128);

  if AEntity.Sentido = soiNaoInformado then
    Result.Add('Sentido', 'Informe o sentido da operação interna.')
  else if not SentidoOperacaoInternaValido(AEntity.Sentido) then
    Result.Add('Sentido', 'Sentido da operação interna inválido.');

  if SentidoOperacaoInternaPermiteConfiguracaoCredito(AEntity.Sentido) then
  begin
    if AEntity.ConfiguracaoCusto.CreditoRegular.HasValue and
       (not PermissaoCreditoOperacaoInternaValida(AEntity.ConfiguracaoCusto.CreditoRegular.Value)) then
      Result.Add('CreditoRegular', 'Configuração de crédito no regime regular inválida.');

    if AEntity.ConfiguracaoCusto.CreditoMonofasico.HasValue and
       (not PermissaoCreditoOperacaoInternaValida(AEntity.ConfiguracaoCusto.CreditoMonofasico.Value)) then
      Result.Add('CreditoMonofasico', 'Configuração de crédito na monofasia inválida.');
  end;
end;

end.