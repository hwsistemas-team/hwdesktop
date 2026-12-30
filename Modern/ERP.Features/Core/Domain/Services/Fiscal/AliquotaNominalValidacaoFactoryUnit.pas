unit AliquotaNominalValidacaoFactoryUnit;

interface

uses
  IEntityValidatorUnit,
  AliquotaNominalEtdUnit;

type
  AliquotaNominalValidacaoFactory = class
  public
    class function Build(const AEntidade: AliquotaNominalEtd): IEntityValidator; static;
  end;

implementation

uses
  CurrencyNullableUnit,
  EntityValidatorFactoryUnit,
  TipoTributoEnumUnit,
  AliquotaNominalConstantsUnit,
  AliquotaNominalTypesUnit,
  AliquotaNominalMetadataUnit;

{ AliquotaNominalValidacaoFactory }

class function AliquotaNominalValidacaoFactory.Build(
  const AEntidade: AliquotaNominalEtd
): IEntityValidator;
begin
  Result := EntityValidatorFactory.Builder(TAliquotaNominalMetadata.GetMetadata());

  if AEntidade = nil then
  begin
    Result.Add('Id', 'Alíquota nominal não informada.');
    Exit;
  end;

  if AEntidade.Origem = oanApi then
    Result.Add(
      'Origem',
      'Alíquotas sincronizadas pela API não podem ser cadastradas ou alteradas manualmente.'
    )
  else if AEntidade.Origem <> oanUsuario then
    Result.Add('Origem', 'Origem da alíquota nominal inválida.');

  if not TipoTributoAliquotaNominalValido(AEntidade.TipoTributo) then
    Result.Add('TipoTributo', 'Informe um tributo válido (CBS, IBS Estadual ou IBS Municipal).');

  if not (AEntidade.TipoAliquota in [tanReferencia, tanPadrao]) then
    Result.Add('TipoAliquota', 'Informe o tipo de alíquota (Referência ou Padrão).')
  else if (AEntidade.TipoTributo = tbtCBS) and (AEntidade.TipoAliquota = tanPadrao) then
    Result.Add('TipoAliquota', 'A CBS permite apenas alíquota de referência.');

  if AEntidade.TipoAliquota = tanReferencia then
  begin
    if AEntidade.CodigoUfIbge.HasValue then
      Result.Add('CodigoUfIbge', 'Alíquota de referência não deve informar UF.');

    if AEntidade.CodigoMunIbge.HasValue then
      Result.Add('CodigoMunIbge', 'Alíquota de referência não deve informar município.');
  end
  else if AEntidade.TipoAliquota = tanPadrao then
  begin
    if AEntidade.TipoTributo = tbtIBSUF then
    begin
      if (not AEntidade.CodigoUfIbge.HasValue) or (AEntidade.CodigoUfIbge.Value <= 0) then
        Result.Add('CodigoUfIbge', 'Informe a UF para alíquota padrão de IBS Estadual.');

      if AEntidade.CodigoMunIbge.HasValue then
        Result.Add('CodigoMunIbge', 'Alíquota padrão de IBS Estadual não deve informar município.');
    end
    else if AEntidade.TipoTributo = tbtIBSMun then
    begin
      if (not AEntidade.CodigoUfIbge.HasValue) or (AEntidade.CodigoUfIbge.Value <= 0) then
        Result.Add('CodigoUfIbge', 'Informe a UF para alíquota padrão de IBS Municipal.');

      if (not AEntidade.CodigoMunIbge.HasValue) or (AEntidade.CodigoMunIbge.Value <= 0) then
        Result.Add('CodigoMunIbge', 'Informe o município para alíquota padrão de IBS Municipal.')
      else if AEntidade.CodigoUfIbge.HasValue and (AEntidade.CodigoUfIbge.Value > 0) and
              ((AEntidade.CodigoMunIbge.Value div 100000) <> AEntidade.CodigoUfIbge.Value) then
        Result.Add('CodigoMunIbge', 'O município informado não pertence à UF selecionada.');
    end;
  end;

  // CurrencyNullable.Create preserva zero como valor preenchido (CreateOrNull trataria zero como nulo).
  Result.Field('Aliquota', CurrencyNullable.Create(AEntidade.Aliquota))
    .HasMinValue(0)
    .HasMaxValue(100);

  if Trunc(AEntidade.InicioVigencia) <= 0 then
    Result.Add('InicioVigencia', 'Informe a data inicial de vigência.');

  if AEntidade.FimVigencia.HasValue then
  begin
    if Trunc(AEntidade.FimVigencia.Value) <= 0 then
      Result.Add('FimVigencia', 'Informe uma data final de vigência válida.')
    else if (Trunc(AEntidade.InicioVigencia) > 0) and
            (Trunc(AEntidade.FimVigencia.Value) < Trunc(AEntidade.InicioVigencia)) then
      Result.Add(
        'FimVigencia',
        'A data final de vigência deve ser igual ou posterior à data inicial.'
      );
  end;

  Result.Field('FonteOficial', AEntidade.FonteOficial)
    .IsRequired()
    .HasMaxSize(ALIQUOTA_NOMINAL_FONTE_MAX_LEN);
end;

end.
