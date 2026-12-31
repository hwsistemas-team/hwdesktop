unit AliquotaNominalVigenciaServiceUnit;

interface

uses
  DateAndTimeNullableUnit,
  IEntityValidatorUnit,
  AliquotaNominalEtdUnit;

type
  AliquotaNominalVigenciaService = class
  public
    class function IntervalosSobrepoem(
      AInicio1: TDateTime;
      const AFim1: DateTimeNullable;
      AInicio2: TDateTime;
      const AFim2: DateTimeNullable
    ): Boolean; static;

    class function MesmoEscopo(const A, B: AliquotaNominalEtd): Boolean; static;

    class function DescreverPeriodo(
      AInicio: TDateTime;
      const AFim: DateTimeNullable
    ): string; static;

    class function EncontrarConflito(
      const ACandidata: AliquotaNominalEtd;
      const AExistentes: AliquotaNominalEtdList;
      const AIgnorarId: string = ''
    ): AliquotaNominalEtd; static;

    class procedure ValidarSemSobreposicao(
      const ACandidata: AliquotaNominalEtd;
      const AExistentes: AliquotaNominalEtdList;
      const AValidator: IEntityValidator;
      const AIgnorarId: string = ''
    ); static;
  end;

implementation

uses
  SysUtils,
  StatusRegistroEnumUnit,
  DateTimeServiceUnit;

{ AliquotaNominalVigenciaService }

class function AliquotaNominalVigenciaService.IntervalosSobrepoem(
  AInicio1: TDateTime;
  const AFim1: DateTimeNullable;
  AInicio2: TDateTime;
  const AFim2: DateTimeNullable
): Boolean;
var
  inicio1, fim1: Integer;
  inicio2, fim2: Integer;
begin
  inicio1 := Trunc(AInicio1);
  if AFim1.HasValue then
    fim1 := Trunc(AFim1.Value)
  else
    fim1 := MaxInt;

  inicio2 := Trunc(AInicio2);
  if AFim2.HasValue then
    fim2 := Trunc(AFim2.Value)
  else
    fim2 := MaxInt;

  Result := (inicio1 <= fim2) and (inicio2 <= fim1);
end;

class function AliquotaNominalVigenciaService.MesmoEscopo(
  const A, B: AliquotaNominalEtd
): Boolean;
begin
  if (A = nil) or (B = nil) then
  begin
    Result := False;
    Exit;
  end;

  Result :=
    (A.Origem = B.Origem) and
    (A.TipoTributo = B.TipoTributo) and
    (A.TipoAliquota = B.TipoAliquota) and
    A.CodigoUfIbge.IsEqualTo(B.CodigoUfIbge) and
    A.CodigoMunIbge.IsEqualTo(B.CodigoMunIbge);
end;

class function AliquotaNominalVigenciaService.DescreverPeriodo(
  AInicio: TDateTime;
  const AFim: DateTimeNullable
): string;
begin
  if AFim.HasValue then
    Result := 'de ' + DateService.ParseLocal(Trunc(AInicio)) +
      ' a ' + DateService.ParseLocal(Trunc(AFim.Value))
  else
    Result := 'de ' + DateService.ParseLocal(Trunc(AInicio)) + ' (em aberto)';
end;

class function AliquotaNominalVigenciaService.EncontrarConflito(
  const ACandidata: AliquotaNominalEtd;
  const AExistentes: AliquotaNominalEtdList;
  const AIgnorarId: string
): AliquotaNominalEtd;
var
  indice: Integer;
  existente: AliquotaNominalEtd;
  idIgnorar: string;
begin
  Result := nil;

  if (ACandidata = nil) or (AExistentes = nil) then
    Exit;

  idIgnorar := Trim(AIgnorarId);

  for indice := 0 to AExistentes.Count - 1 do
  begin
    existente := AExistentes[indice];

    if (existente = nil) or (existente.Ativo <> saAtivo) then
      Continue;

    if (idIgnorar <> '') and (Trim(existente.Id) = idIgnorar) then
      Continue;

    if MesmoEscopo(ACandidata, existente) and
       IntervalosSobrepoem(
         ACandidata.InicioVigencia,
         ACandidata.FimVigencia,
         existente.InicioVigencia,
         existente.FimVigencia
       ) then
    begin
      Result := existente;
      Exit;
    end;
  end;
end;

class procedure AliquotaNominalVigenciaService.ValidarSemSobreposicao(
  const ACandidata: AliquotaNominalEtd;
  const AExistentes: AliquotaNominalEtdList;
  const AValidator: IEntityValidator;
  const AIgnorarId: string
);
var
  conflito: AliquotaNominalEtd;
begin
  if AValidator = nil then
    Exit;

  conflito := EncontrarConflito(ACandidata, AExistentes, AIgnorarId);

  if conflito <> nil then
    AValidator.Add(
      'InicioVigencia',
      'Já existe alíquota cadastrada para este escopo com vigência conflitante ' +
      DescreverPeriodo(conflito.InicioVigencia, conflito.FimVigencia) + '.'
    );
end;

end.
