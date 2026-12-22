unit ExigenciaGruposRtcServiceUnit;

interface

uses
  SysUtils,
  StringNullableUnit,
  ValidacaoOutputUnit,
  SituacaoSimplesDocumentoTypesUnit,
  TributoDFeIbsCbsEtdUnit;

type
  ItemGruposRtc = record
    Cst: string;
    CstEncontrado: Boolean;
    CstExigeGIbsCbs: Boolean;
    CstExigeGIbsCbsMono: Boolean;
    TemGIbsCbs: Boolean;
    PCbsRegular: Double;
    TemGIbsCbsMono: Boolean;
    TemGTribSN: Boolean;
    TemGIbsSN: Boolean;
    CAtivSN: StringNullable;
  end;

  // Confere os grupos de um item calculado: o gIBSCBS traz o gCBS e o gTribSN traz o gCBSSN.
  // Reutilizavel; hoje o unico chamador e o calculo da NF-e de emissao propria. Para a entrada de
  // terceiro, chamar no ResolverTributosRtcItemUseCase depois da preservacao em Nenhuma e depois
  // do formato da linha, deixando bloquear ou avisar a cargo do controle de permissoes.
  ExigenciaGruposRtcService = class
  public
    class function IdentificacaoItem(ANumero: Integer;
      const ADescricao: string): string; static;
    class function ItemDoContexto(AIbsCbs: TributoDFeIbsCbsEtd;
      ACstEncontrado, AExigeGIbsCbs, AExigeGIbsCbsMono: Boolean): ItemGruposRtc; static;
    class function Validar(ASituacao: SituacaoSimplesDocumento;
      const AItem: ItemGruposRtc; ANumero: Integer;
      const ADescricao: string): ValidacaoOutput; static;
  end;

implementation

uses
  RegimeSimplesTypesUnit;

function AtividadeSimplesValida(const ACodigo: string): Boolean;
begin
  Result := (ACodigo = '01') or (ACodigo = '02') or (ACodigo = '03') or
    (ACodigo = '04') or (ACodigo = '90');
end;

{ ExigenciaGruposRtcService }

class function ExigenciaGruposRtcService.IdentificacaoItem(ANumero: Integer;
  const ADescricao: string): string;
begin
  Result := 'Item';
  if ANumero > 0 then
    Result := Format('Item %d', [ANumero]);
  if Trim(ADescricao) <> '' then
    Result := Result + ' - ' + Trim(ADescricao);
end;

class function ExigenciaGruposRtcService.ItemDoContexto(
  AIbsCbs: TributoDFeIbsCbsEtd; ACstEncontrado, AExigeGIbsCbs,
  AExigeGIbsCbsMono: Boolean): ItemGruposRtc;
begin
  Result.Cst := '';
  Result.CstEncontrado := ACstEncontrado;
  Result.CstExigeGIbsCbs := AExigeGIbsCbs;
  Result.CstExigeGIbsCbsMono := AExigeGIbsCbsMono;
  Result.TemGIbsCbs := False;
  Result.PCbsRegular := 0;
  Result.TemGIbsCbsMono := False;
  Result.TemGTribSN := False;
  Result.TemGIbsSN := False;
  Result.CAtivSN := StringNullable.NullInstance;

  if AIbsCbs = nil then
    Exit;

  Result.Cst := AIbsCbs.Cst;
  Result.TemGIbsCbs := AIbsCbs.GIbsCbs <> nil;
  if Result.TemGIbsCbs then
    Result.PCbsRegular := AIbsCbs.GIbsCbs.PCbs;
  Result.TemGIbsCbsMono := AIbsCbs.Monofasia <> nil;
  Result.TemGTribSN := AIbsCbs.TribSN <> nil;
  if Result.TemGTribSN then
    Result.TemGIbsSN := not AIbsCbs.TribSN.PIbsSN.IsNull;
  Result.CAtivSN := AIbsCbs.CAtivSN;
end;

class function ExigenciaGruposRtcService.Validar(
  ASituacao: SituacaoSimplesDocumento; const AItem: ItemGruposRtc;
  ANumero: Integer; const ADescricao: string): ValidacaoOutput;
var
  Situacao: ResultadoSituacaoSimplesDocumento;
  Prefixo, CodigoAtividade: string;
begin
  Result := ValidacaoOutput.Create;
  Prefixo := ExigenciaGruposRtcService.IdentificacaoItem(ANumero, ADescricao) + ': ';

  if not AItem.CstEncontrado then
  begin
    Result.Add(Prefixo + Format('CST %s do IBS/CBS não encontrado.', [AItem.Cst]));
    Exit;
  end;

  Situacao := ResultadoSituacaoSimplesDocumento.Create(ASituacao,
    trisNaoInformado);

  if AItem.CstExigeGIbsCbs and (not AItem.TemGIbsCbs) and
    (not Situacao.DescartaGrupoIbsCbsRegular) then
    Result.Add(Prefixo + Format('falta o grupo gIBSCBS exigido pelo CST %s.',
      [AItem.Cst]));

  if AItem.CstExigeGIbsCbsMono then
  begin
    if not AItem.TemGIbsCbsMono then
      Result.Add(Prefixo + Format(
        'falta o grupo "IBS CBS Monofasia" exigido pelo CST %s.', [AItem.Cst]));
    if AItem.TemGTribSN then
      Result.Add(Prefixo + Format(
        'o grupo "IBS CBS Simples" não deve ser informado para o CST %s.', [AItem.Cst]));
  end
  else if Situacao.UsaMotorSimples then
  begin
    if not AItem.TemGTribSN then
      Result.Add(Prefixo + 'falta o grupo "IBS CBS Simples".')
    else if Situacao.InformaIbsNoGrupoSimples and (not AItem.TemGIbsSN) then
      Result.Add(Prefixo + 'falta o grupo "IBS Simples".');
  end;

  if Situacao.ZeraCbsRegular and AItem.TemGIbsCbs and (AItem.PCbsRegular <> 0) then
    Result.Add(Prefixo + 'a CBS regular deve ter alíquota zerada.');

  if Situacao.ExigeAtividadeSimples then
  begin
    CodigoAtividade := Trim(AItem.CAtivSN.ToText(''));
    if CodigoAtividade = '' then
      Result.Add(Prefixo +
        'falta a atividade do Simples Nacional (cAtivSN).')
    else if not AtividadeSimplesValida(CodigoAtividade) then
      Result.Add(Prefixo + Format(
        'atividade do Simples Nacional (cAtivSN) %s inválida.',
        [CodigoAtividade]));
  end;
end;

end.
