unit Test_AliquotaNominalValidacao;

interface

uses
  DUnitX.TestFramework,
  ValidationEntityOutputUnit,
  AliquotaNominalTypesUnit,
  AliquotaNominalEtdUnit;

type
  [TestFixture]
  TTestAliquotaNominalValidacao = class
  private
    function CriarEntidadeValida: AliquotaNominalEtd;
    function Validar(const AEntidade: AliquotaNominalEtd): ValidationEntityOutput;
    function TemErroNoCampo(
      const AValidacao: ValidationEntityOutput;
      const ACampo: string
    ): Boolean;
  public
    [Test]
    procedure DeveRejeitarEntidadeNula;

    [Test]
    procedure DeveRejeitarOrigemApiENaoDefinida;

    [Test]
    procedure DeveRejeitarCbsComTipoPadrao;

    [Test]
    procedure DeveRejeitarReferenciaComUfOuMunicipio;

    [Test]
    procedure DeveValidarRegrasDeEnteParaIbsEstadualPadrao;

    [Test]
    procedure DeveValidarRegrasDeEnteParaIbsMunicipalPadrao;

    [Test]
    procedure DeveAceitarAliquotaZeroERejeitarForaDaFaixa;

    [Test]
    procedure DeveValidarDatasDeVigencia;

    [Test]
    procedure DeveValidarFonteOficialObrigatoriaELimiteDeTamanho;

    [Test]
    procedure DeveDetectarSobreposicaoDeIntervalosFechadosEAbertos;

    [Test]
    procedure DeveIgnorarProprioIdInativosEOutrosEscoposNaSobreposicao;

    [Test]
    procedure DeveAdicionarErroDescritivoNaValidacaoDeSobreposicao;

    [Test]
    procedure DeveCalcularPrecisaRevisaoPorTempoFlagEOrigem;
  end;

implementation

uses
  SysUtils,
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  StatusRegistroEnumUnit,
  TipoTributoEnumUnit,
  IEntityValidatorUnit,
  AliquotaNominalConstantsUnit,
  AliquotaNominalValidacaoFactoryUnit,
  AliquotaNominalVigenciaServiceUnit;

{ TTestAliquotaNominalValidacao }

function TTestAliquotaNominalValidacao.CriarEntidadeValida: AliquotaNominalEtd;
begin
  Result := AliquotaNominalEtd.Create(
    '',
    oanUsuario,
    tbtCBS,
    tanReferencia,
    IntegerNullable.NullInstance(),
    IntegerNullable.NullInstance(),
    10.40,
    EncodeDate(2027, 1, 1),
    DateTimeNullable.Create(EncodeDate(2027, 12, 31)),
    'Resolução SF nº 61/2026',
    saAtivo,
    False,
    DateTimeNullable.NullInstance(),
    IntegerNullable.NullInstance(),
    DateTimeNullable.NullInstance()
  );
end;

function TTestAliquotaNominalValidacao.Validar(
  const AEntidade: AliquotaNominalEtd
): ValidationEntityOutput;
var
  validator: IEntityValidator;
begin
  validator := AliquotaNominalValidacaoFactory.Build(AEntidade);
  Result := validator.Result();
end;

function TTestAliquotaNominalValidacao.TemErroNoCampo(
  const AValidacao: ValidationEntityOutput;
  const ACampo: string
): Boolean;
var
  indice: Integer;
begin
  Result := False;
  for indice := Low(AValidacao.Validations) to High(AValidacao.Validations) do
    if SameText(AValidacao.Validations[indice].FieldName, ACampo) then
    begin
      Result := True;
      Exit;
    end;
end;

procedure TTestAliquotaNominalValidacao.DeveRejeitarEntidadeNula;
var
  validacao: ValidationEntityOutput;
begin
  validacao := Validar(nil);
  Assert.IsFalse(validacao.IsValid());
  Assert.IsTrue(TemErroNoCampo(validacao, 'Id'));
end;

procedure TTestAliquotaNominalValidacao.DeveRejeitarOrigemApiENaoDefinida;
var
  entidade: AliquotaNominalEtd;
  validacao: ValidationEntityOutput;
begin
  entidade := CriarEntidadeValida;
  try
    entidade.Origem := oanApi;
    validacao := Validar(entidade);
    Assert.IsFalse(validacao.IsValid());
    Assert.IsTrue(TemErroNoCampo(validacao, 'Origem'));

    entidade.Origem := oanNaoDefinida;
    validacao := Validar(entidade);
    Assert.IsFalse(validacao.IsValid());
    Assert.IsTrue(TemErroNoCampo(validacao, 'Origem'));
  finally
    entidade.Free;
  end;
end;

procedure TTestAliquotaNominalValidacao.DeveRejeitarCbsComTipoPadrao;
var
  entidade: AliquotaNominalEtd;
  validacao: ValidationEntityOutput;
begin
  entidade := CriarEntidadeValida;
  try
    entidade.TipoTributo := tbtCBS;
    entidade.TipoAliquota := tanPadrao;
    validacao := Validar(entidade);

    Assert.IsFalse(validacao.IsValid());
    Assert.IsTrue(TemErroNoCampo(validacao, 'TipoAliquota'));
    Assert.AreEqual(
      'A CBS permite apenas alíquota de referência.',
      validacao.Validations[0].GetMessage()
    );
  finally
    entidade.Free;
  end;
end;

procedure TTestAliquotaNominalValidacao.DeveRejeitarReferenciaComUfOuMunicipio;
var
  entidade: AliquotaNominalEtd;
  validacao: ValidationEntityOutput;
begin
  entidade := CriarEntidadeValida;
  try
    entidade.TipoTributo := tbtIBSUF;
    entidade.TipoAliquota := tanReferencia;
    entidade.CodigoUfIbge := IntegerNullable.Create(35);
    entidade.CodigoMunIbge := IntegerNullable.Create(3550308);
    validacao := Validar(entidade);

    Assert.IsFalse(validacao.IsValid());
    Assert.IsTrue(TemErroNoCampo(validacao, 'CodigoUfIbge'));
    Assert.IsTrue(TemErroNoCampo(validacao, 'CodigoMunIbge'));
  finally
    entidade.Free;
  end;
end;

procedure TTestAliquotaNominalValidacao.DeveValidarRegrasDeEnteParaIbsEstadualPadrao;
var
  entidade: AliquotaNominalEtd;
  validacao: ValidationEntityOutput;
begin
  entidade := CriarEntidadeValida;
  try
    entidade.TipoTributo := tbtIBSUF;
    entidade.TipoAliquota := tanPadrao;
    entidade.CodigoUfIbge := IntegerNullable.NullInstance();
    entidade.CodigoMunIbge := IntegerNullable.Create(3550308);
    validacao := Validar(entidade);

    Assert.IsFalse(validacao.IsValid());
    Assert.IsTrue(TemErroNoCampo(validacao, 'CodigoUfIbge'));
    Assert.IsTrue(TemErroNoCampo(validacao, 'CodigoMunIbge'));

    entidade.CodigoUfIbge := IntegerNullable.Create(35);
    entidade.CodigoMunIbge := IntegerNullable.NullInstance();
    Assert.IsTrue(Validar(entidade).IsValid());
  finally
    entidade.Free;
  end;
end;

procedure TTestAliquotaNominalValidacao.DeveValidarRegrasDeEnteParaIbsMunicipalPadrao;
var
  entidade: AliquotaNominalEtd;
  validacao: ValidationEntityOutput;
begin
  entidade := CriarEntidadeValida;
  try
    entidade.TipoTributo := tbtIBSMun;
    entidade.TipoAliquota := tanPadrao;
    entidade.CodigoUfIbge := IntegerNullable.NullInstance();
    entidade.CodigoMunIbge := IntegerNullable.NullInstance();
    validacao := Validar(entidade);

    Assert.IsFalse(validacao.IsValid());
    Assert.IsTrue(TemErroNoCampo(validacao, 'CodigoUfIbge'));
    Assert.IsTrue(TemErroNoCampo(validacao, 'CodigoMunIbge'));

    entidade.CodigoUfIbge := IntegerNullable.Create(35);
    entidade.CodigoMunIbge := IntegerNullable.Create(3304557);
    validacao := Validar(entidade);

    Assert.IsFalse(validacao.IsValid());
    Assert.IsTrue(TemErroNoCampo(validacao, 'CodigoMunIbge'));

    entidade.CodigoMunIbge := IntegerNullable.Create(3550308);
    Assert.IsTrue(Validar(entidade).IsValid());
  finally
    entidade.Free;
  end;
end;

procedure TTestAliquotaNominalValidacao.DeveAceitarAliquotaZeroERejeitarForaDaFaixa;
var
  entidade: AliquotaNominalEtd;
  validacao: ValidationEntityOutput;
begin
  entidade := CriarEntidadeValida;
  try
    entidade.Aliquota := 0;
    Assert.IsTrue(Validar(entidade).IsValid(), 'Alíquota zero deve ser aceita');

    entidade.Aliquota := 100;
    Assert.IsTrue(Validar(entidade).IsValid(), 'Alíquota 100 deve ser aceita');

    entidade.Aliquota := -0.01;
    validacao := Validar(entidade);
    Assert.IsFalse(validacao.IsValid());
    Assert.IsTrue(TemErroNoCampo(validacao, 'Aliquota'));

    entidade.Aliquota := 100.01;
    validacao := Validar(entidade);
    Assert.IsFalse(validacao.IsValid());
    Assert.IsTrue(TemErroNoCampo(validacao, 'Aliquota'));
  finally
    entidade.Free;
  end;
end;

procedure TTestAliquotaNominalValidacao.DeveValidarDatasDeVigencia;
var
  entidade: AliquotaNominalEtd;
  validacao: ValidationEntityOutput;
begin
  entidade := CriarEntidadeValida;
  try
    entidade.InicioVigencia := EncodeDate(2027, 6, 1);
    entidade.FimVigencia := DateTimeNullable.Create(EncodeDate(2027, 5, 31));
    validacao := Validar(entidade);
    Assert.IsFalse(validacao.IsValid());
    Assert.IsTrue(TemErroNoCampo(validacao, 'FimVigencia'));

    entidade.FimVigencia := DateTimeNullable.Create(EncodeDate(2027, 6, 1));
    Assert.IsTrue(Validar(entidade).IsValid(), 'Fim igual ao início deve ser aceito');

    entidade.FimVigencia := DateTimeNullable.NullInstance();
    Assert.IsTrue(Validar(entidade).IsValid(), 'Fim nulo (em aberto) deve ser aceito');

    entidade.InicioVigencia := 0;
    validacao := Validar(entidade);
    Assert.IsFalse(validacao.IsValid());
    Assert.IsTrue(TemErroNoCampo(validacao, 'InicioVigencia'));
  finally
    entidade.Free;
  end;
end;

procedure TTestAliquotaNominalValidacao.DeveValidarFonteOficialObrigatoriaELimiteDeTamanho;
var
  entidade: AliquotaNominalEtd;
  validacao: ValidationEntityOutput;
begin
  entidade := CriarEntidadeValida;
  try
    entidade.FonteOficial := '   ';
    validacao := Validar(entidade);
    Assert.IsFalse(validacao.IsValid());
    Assert.IsTrue(TemErroNoCampo(validacao, 'FonteOficial'));

    entidade.FonteOficial := StringOfChar('A', ALIQUOTA_NOMINAL_FONTE_MAX_LEN + 1);
    validacao := Validar(entidade);
    Assert.IsFalse(validacao.IsValid());
    Assert.IsTrue(TemErroNoCampo(validacao, 'FonteOficial'));

    entidade.FonteOficial := StringOfChar('A', ALIQUOTA_NOMINAL_FONTE_MAX_LEN);
    Assert.IsTrue(Validar(entidade).IsValid());
  finally
    entidade.Free;
  end;
end;

procedure TTestAliquotaNominalValidacao.DeveDetectarSobreposicaoDeIntervalosFechadosEAbertos;
var
  aberta: DateTimeNullable;
begin
  aberta := DateTimeNullable.NullInstance();

  Assert.IsTrue(
    AliquotaNominalVigenciaService.IntervalosSobrepoem(
      EncodeDate(2027, 1, 1), DateTimeNullable.Create(EncodeDate(2027, 6, 30)),
      EncodeDate(2027, 6, 1), DateTimeNullable.Create(EncodeDate(2027, 12, 31))
    )
  );

  Assert.IsTrue(
    AliquotaNominalVigenciaService.IntervalosSobrepoem(
      EncodeDate(2027, 1, 1), DateTimeNullable.Create(EncodeDate(2027, 6, 30)),
      EncodeDate(2027, 6, 30), DateTimeNullable.Create(EncodeDate(2027, 12, 31))
    ),
    'Datas encostadas (Fim = Inicio) devem ser tratadas como sobreposição'
  );

  Assert.IsFalse(
    AliquotaNominalVigenciaService.IntervalosSobrepoem(
      EncodeDate(2027, 1, 1), DateTimeNullable.Create(EncodeDate(2027, 6, 30)),
      EncodeDate(2027, 7, 1), DateTimeNullable.Create(EncodeDate(2027, 12, 31))
    )
  );

  Assert.IsTrue(
    AliquotaNominalVigenciaService.IntervalosSobrepoem(
      EncodeDate(2027, 1, 1), aberta,
      EncodeDate(2028, 1, 1), DateTimeNullable.Create(EncodeDate(2028, 12, 31))
    )
  );

  Assert.IsTrue(
    AliquotaNominalVigenciaService.IntervalosSobrepoem(
      EncodeDate(2027, 1, 1), aberta,
      EncodeDate(2029, 1, 1), aberta
    )
  );
end;

procedure TTestAliquotaNominalValidacao.DeveIgnorarProprioIdInativosEOutrosEscoposNaSobreposicao;
var
  candidata: AliquotaNominalEtd;
  existentes: AliquotaNominalEtdList;
  outra: AliquotaNominalEtd;
begin
  candidata := CriarEntidadeValida;
  existentes := AliquotaNominalEtdList.Create(True);
  try
    candidata.Id := 'ID-PROPRIO';

    outra := CriarEntidadeValida;
    outra.Id := 'ID-PROPRIO';
    existentes.Add(outra);

    outra := CriarEntidadeValida;
    outra.Id := 'ID-INATIVO';
    outra.Ativo := saLixeira;
    existentes.Add(outra);

    outra := CriarEntidadeValida;
    outra.Id := 'ID-API';
    outra.Origem := oanApi;
    existentes.Add(outra);

    outra := CriarEntidadeValida;
    outra.Id := 'ID-OUTRO-TRIBUTO';
    outra.TipoTributo := tbtIBSUF;
    existentes.Add(outra);

    outra := CriarEntidadeValida;
    outra.Id := 'ID-OUTRA-UF';
    outra.TipoTributo := tbtIBSUF;
    outra.TipoAliquota := tanPadrao;
    outra.CodigoUfIbge := IntegerNullable.Create(33);
    existentes.Add(outra);

    Assert.IsNull(
      AliquotaNominalVigenciaService.EncontrarConflito(candidata, existentes, 'ID-PROPRIO')
    );
  finally
    existentes.Free;
    candidata.Free;
  end;
end;

procedure TTestAliquotaNominalValidacao.DeveAdicionarErroDescritivoNaValidacaoDeSobreposicao;
var
  candidata: AliquotaNominalEtd;
  existentes: AliquotaNominalEtdList;
  existente: AliquotaNominalEtd;
  validator: IEntityValidator;
  validacao: ValidationEntityOutput;
begin
  candidata := CriarEntidadeValida;
  existentes := AliquotaNominalEtdList.Create(True);
  try
    existente := CriarEntidadeValida;
    existente.Id := 'ID-ABERTA';
    existente.InicioVigencia := EncodeDate(2027, 1, 1);
    existente.FimVigencia := DateTimeNullable.NullInstance();
    existentes.Add(existente);

    validator := AliquotaNominalValidacaoFactory.Build(candidata);
    AliquotaNominalVigenciaService.ValidarSemSobreposicao(candidata, existentes, validator, '');
    validacao := validator.Result();

    Assert.IsFalse(validacao.IsValid());
    Assert.IsTrue(TemErroNoCampo(validacao, 'InicioVigencia'));
    Assert.IsTrue(Pos('01/01/2027', validacao.Validations[0].GetMessage()) > 0);
    Assert.IsTrue(Pos('em aberto', validacao.Validations[0].GetMessage()) > 0);
  finally
    existentes.Free;
    candidata.Free;
  end;
end;

procedure TTestAliquotaNominalValidacao.DeveCalcularPrecisaRevisaoPorTempoFlagEOrigem;
var
  entidade: AliquotaNominalEtd;
  dataRef: TDateTime;
begin
  dataRef := EncodeDate(2027, 7, 1);
  entidade := CriarEntidadeValida;
  try
    entidade.Origem := oanUsuario;
    entidade.RevisaoPendente := False;
    entidade.RevisadoEm := DateTimeNullable.Create(dataRef - 89);
    Assert.IsFalse(entidade.PrecisaRevisao(dataRef), '89 dias não deve exigir revisão');

    entidade.RevisadoEm := DateTimeNullable.Create(dataRef - 90);
    Assert.IsTrue(entidade.PrecisaRevisao(dataRef), '90 dias deve exigir revisão');

    entidade.RevisadoEm := DateTimeNullable.NullInstance();
    Assert.IsTrue(entidade.PrecisaRevisao(dataRef), 'RevisadoEm nulo deve exigir revisão');

    entidade.RevisadoEm := DateTimeNullable.Create(dataRef);
    entidade.RevisaoPendente := True;
    Assert.IsTrue(entidade.PrecisaRevisao(dataRef), 'Flag RevisaoPendente deve exigir revisão');

    entidade.Origem := oanApi;
    entidade.RevisaoPendente := True;
    entidade.RevisadoEm := DateTimeNullable.NullInstance();
    Assert.IsFalse(entidade.PrecisaRevisao(dataRef), 'Registro da API nunca exige revisão');
  finally
    entidade.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestAliquotaNominalValidacao);

end.
