unit RegimeSimplesServiceUnit;

interface

uses
  TipoComunsUnit,
  DateAndTimeNullableUnit,
  ValidationEntityOutputUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit;

type
  PlanoGravacaoRegime = record
    Validation: ValidationEntityOutput;
    Impacto: ImpactoSalvarRegime;
    Aviso: string;
    EncerrarVigenciaId: string;
    NovoFim: TDate;
  end;

  RegimeSimplesService = class
  public
    class function ClassificarEstado(const AVigencia: RegimeSimplesEtd; AHoje: TDate): EstadoVigenciaSimples; static;
    class function PodeExcluir(const AVigencia: RegimeSimplesEtd; AHoje: TDate): Boolean; static;
    class function DescreverPeriodo(AInicio: TDate; const AFim: DateNullable): string; static;
    class function TextoEmpresa(AEmpresaId: Integer; const ANome: string): string; static;
    class function Planejar(const ARascunho: RegimeSimplesEtd; AExistentes: RegimeSimplesEtdList;
      AHoje: TDate; const AEmpresaTexto: string; ACrt: Integer): PlanoGravacaoRegime; static;
    class function Resolver(AEmpresaId: Integer; const AEmpresaTexto: string;
      AVigencias: RegimeSimplesEtdList; ADataFiscal: TDate): ResultadoRegimeSimples; static;
  end;

implementation

uses
  SysUtils,
  IEntityValidatorUnit,
  DateTimeServiceUnit,
  RegimeSimplesValidacaoFactoryUnit;

type
  TIntervalo = record
    Inicio: Integer;
    Fim: Integer;
  end;

function DataTexto(AData: TDate): string;
begin
  Result := DateService.ParseLocal(AData);
end;

function IntervaloDe(const AVigencia: RegimeSimplesEtd): TIntervalo;
begin
  Result.Inicio := Trunc(AVigencia.InicioVigencia);

  if AVigencia.FimVigencia.HasValue then
    Result.Fim := Trunc(AVigencia.FimVigencia.Value)
  else
    Result.Fim := MaxInt;
end;

function Sobrepoem(const A, B: TIntervalo): Boolean;
begin
  Result := (A.Inicio <= B.Fim) and (B.Inicio <= A.Fim);
end;

function PrefixoEmpresa(const AEmpresaTexto: string): string;
begin
  Result := 'Empresa ' + AEmpresaTexto + ': ';
end;

function DescreverVigencia(const AVigencia: RegimeSimplesEtd): string;
begin
  Result := RegimeSimplesService.DescreverPeriodo(AVigencia.InicioVigencia, AVigencia.FimVigencia);

  if AVigencia.Regime <> rasNaoDefinido then
    Result := Result + ' (' + RegimeApuracaoSimplesDescricao(AVigencia.Regime) + ')';
end;

function EncontrarConflito(const ANova: TIntervalo; AExistentes: RegimeSimplesEtdList;
  const AIgnorarId, AEncerrarId: string; AEncerrarFim: Integer): RegimeSimplesEtd;
var
  indice: Integer;
  existente: RegimeSimplesEtd;
  intervalo: TIntervalo;
begin
  Result := nil;

  for indice := 0 to AExistentes.Count - 1 do
  begin
    existente := RegimeSimplesEtd(AExistentes[indice]);

    if (AIgnorarId <> '') and (existente.Id = AIgnorarId) then
      Continue;

    intervalo := IntervaloDe(existente);

    if (AEncerrarId <> '') and (existente.Id = AEncerrarId) then
      intervalo.Fim := AEncerrarFim;

    if Sobrepoem(ANova, intervalo) then
    begin
      Result := existente;
      Exit;
    end;
  end;
end;

function LocalizarPorId(AExistentes: RegimeSimplesEtdList; const AId: string): RegimeSimplesEtd;
var
  indice: Integer;
begin
  for indice := 0 to AExistentes.Count - 1 do
    if RegimeSimplesEtd(AExistentes[indice]).Id = AId then
    begin
      Result := RegimeSimplesEtd(AExistentes[indice]);
      Exit;
    end;

  Result := nil;
end;

function MudancaDeRegimeForaDeJaneiroOuJulho(const ARascunho: RegimeSimplesEtd;
  AExistentes: RegimeSimplesEtdList; const AIgnorarId: string): Boolean;
var
  indice: Integer;
  existente: RegimeSimplesEtd;
  predecessor: RegimeSimplesEtd;
  ano, mes, dia: Word;
begin
  predecessor := nil;

  for indice := 0 to AExistentes.Count - 1 do
  begin
    existente := RegimeSimplesEtd(AExistentes[indice]);

    if (AIgnorarId <> '') and (existente.Id = AIgnorarId) then
      Continue;

    if Trunc(existente.InicioVigencia) >= Trunc(ARascunho.InicioVigencia) then
      Continue;

    if (predecessor = nil) or
       (Trunc(existente.InicioVigencia) > Trunc(predecessor.InicioVigencia)) then
      predecessor := existente;
  end;

  Result := False;

  if (predecessor = nil) or (predecessor.Regime = ARascunho.Regime) then
    Exit;

  DecodeDate(ARascunho.InicioVigencia, ano, mes, dia);
  Result := (dia <> 1) or ((mes <> 1) and (mes <> 7));
end;

procedure PlanejarRegistro(const AValidator: IEntityValidator; const ARascunho: RegimeSimplesEtd;
  AExistentes: RegimeSimplesEtdList; AHoje: TDate; const AEmpresaTexto: string;
  var APlano: PlanoGravacaoRegime);
var
  indice: Integer;
  existente: RegimeSimplesEtd;
  aberta: RegimeSimplesEtd;
  abertas: Integer;
  hoje: Integer;
  novoFim: Integer;
  encerrarId: string;
  conflito: RegimeSimplesEtd;
begin
  aberta := nil;
  abertas := 0;

  for indice := 0 to AExistentes.Count - 1 do
  begin
    existente := RegimeSimplesEtd(AExistentes[indice]);

    if not existente.FimVigencia.HasValue then
    begin
      aberta := existente;
      Inc(abertas);
    end;
  end;

  if abertas > 1 then
  begin
    AValidator.Add('InicioVigencia', PrefixoEmpresa(AEmpresaTexto) +
      'há mais de uma vigência aberta (sem data de fim). Corrija as vigências cadastradas antes de registrar uma nova.');
    Exit;
  end;

  hoje := Trunc(AHoje);
  novoFim := 0;
  encerrarId := '';

  if aberta <> nil then
  begin
    if Trunc(ARascunho.InicioVigencia) <= Trunc(aberta.InicioVigencia) then
    begin
      AValidator.Add('InicioVigencia', PrefixoEmpresa(AEmpresaTexto) + 'já existe uma vigência aberta ' +
        DescreverVigencia(aberta) + '. O início da nova vigência deve ser posterior ao início dela.');
      Exit;
    end;

    novoFim := Trunc(ARascunho.InicioVigencia) - 1;

    if Trunc(aberta.InicioVigencia) <= hoje then
    begin
      APlano.Impacto := isrEncerraVigenciaIniciada;
      APlano.Aviso := PrefixoEmpresa(AEmpresaTexto) + 'a vigência atual ' + DescreverVigencia(aberta) +
        ' está em uso e será encerrada em ' + DataTexto(novoFim) + ', véspera do início da nova vigência.';
    end;

    encerrarId := aberta.Id;
    APlano.EncerrarVigenciaId := encerrarId;
    APlano.NovoFim := novoFim;
  end;

  conflito := EncontrarConflito(IntervaloDe(ARascunho), AExistentes, '', encerrarId, novoFim);

  if conflito <> nil then
  begin
    AValidator.Add('InicioVigencia', PrefixoEmpresa(AEmpresaTexto) + 'a vigência informada ' +
      DescreverVigencia(ARascunho) + ' se sobrepõe a outra já cadastrada ' + DescreverVigencia(conflito) +
      '. Ajuste as datas para que as vigências não se sobreponham.');
    Exit;
  end;

  if MudancaDeRegimeForaDeJaneiroOuJulho(ARascunho, AExistentes, '') then
    AValidator.Add('InicioVigencia', PrefixoEmpresa(AEmpresaTexto) +
      'a mudança de regime (opção ou renúncia) só tem efeito em 01/01 ou 01/07. Informe uma dessas datas.');
end;

procedure PlanejarAlteracao(const AValidator: IEntityValidator; const ARascunho: RegimeSimplesEtd;
  AExistentes: RegimeSimplesEtdList; AHoje: TDate; const AEmpresaTexto: string;
  var APlano: PlanoGravacaoRegime);
var
  atual: RegimeSimplesEtd;
  conflito: RegimeSimplesEtd;
  estado: EstadoVigenciaSimples;
begin
  atual := LocalizarPorId(AExistentes, ARascunho.Id);

  if atual = nil then
  begin
    AValidator.Add('Id', PrefixoEmpresa(AEmpresaTexto) +
      'a vigência não foi encontrada. Atualize a consulta e tente novamente.');
    Exit;
  end;

  estado := RegimeSimplesService.ClassificarEstado(atual, AHoje);

  if estado <> evsFutura then
  begin
    AValidator.Add('InicioVigencia', PrefixoEmpresa(AEmpresaTexto) + 'a vigência ' + DescreverVigencia(atual) +
      ' já foi iniciada e não pode mais ser alterada. Registre uma nova vigência.');
    Exit;
  end;

  conflito := EncontrarConflito(IntervaloDe(ARascunho), AExistentes, atual.Id, '', 0);

  if conflito <> nil then
  begin
    AValidator.Add('InicioVigencia', PrefixoEmpresa(AEmpresaTexto) + 'a vigência informada ' +
      DescreverVigencia(ARascunho) + ' se sobrepõe a outra já cadastrada ' + DescreverVigencia(conflito) +
      '. Ajuste as datas para que as vigências não se sobreponham.');
    Exit;
  end;

  if MudancaDeRegimeForaDeJaneiroOuJulho(ARascunho, AExistentes, atual.Id) then
    AValidator.Add('InicioVigencia', PrefixoEmpresa(AEmpresaTexto) +
      'a mudança de regime (opção ou renúncia) só tem efeito em 01/01 ou 01/07. Informe uma dessas datas.');
end;

{ RegimeSimplesService }

class function RegimeSimplesService.ClassificarEstado(const AVigencia: RegimeSimplesEtd;
  AHoje: TDate): EstadoVigenciaSimples;
begin
  if Trunc(AVigencia.InicioVigencia) > Trunc(AHoje) then
    Result := evsFutura
  else if AVigencia.FimVigencia.HasValue then
    Result := evsIniciadaComFim
  else
    Result := evsIniciadaAberta;
end;

class function RegimeSimplesService.PodeExcluir(const AVigencia: RegimeSimplesEtd; AHoje: TDate): Boolean;
begin
  Result := ClassificarEstado(AVigencia, AHoje) = evsFutura;
end;

class function RegimeSimplesService.DescreverPeriodo(AInicio: TDate; const AFim: DateNullable): string;
begin
  if AFim.HasValue then
    Result := 'de ' + DataTexto(AInicio) + ' até ' + DataTexto(AFim.Value)
  else
    Result := 'a partir de ' + DataTexto(AInicio);
end;

class function RegimeSimplesService.TextoEmpresa(AEmpresaId: Integer; const ANome: string): string;
begin
  Result := Trim(ANome);

  if Result = '' then
    Result := 'código ' + IntToStr(AEmpresaId);
end;

class function RegimeSimplesService.Planejar(const ARascunho: RegimeSimplesEtd;
  AExistentes: RegimeSimplesEtdList; AHoje: TDate; const AEmpresaTexto: string;
  ACrt: Integer): PlanoGravacaoRegime;
var
  validator: IEntityValidator;
  atual: RegimeSimplesEtd;
begin
  Result.Impacto := isrNenhum;
  Result.Aviso := '';
  Result.EncerrarVigenciaId := '';
  Result.NovoFim := 0;

  if ARascunho.Id <> '' then
  begin
    atual := LocalizarPorId(AExistentes, ARascunho.Id);

    if atual <> nil then
      ARascunho.FimVigencia := atual.FimVigencia;
  end;

  validator := RegimeSimplesValidacaoFactory.Build(ARascunho, ACrt);

  if validator.IsValid() then
  begin
    if ARascunho.Id = '' then
      PlanejarRegistro(validator, ARascunho, AExistentes, AHoje, AEmpresaTexto, Result)
    else
      PlanejarAlteracao(validator, ARascunho, AExistentes, AHoje, AEmpresaTexto, Result);
  end;

  Result.Validation := validator.Result();

  if not Result.Validation.IsValid() then
  begin
    Result.Impacto := isrNenhum;
    Result.Aviso := '';
    Result.EncerrarVigenciaId := '';
    Result.NovoFim := 0;
  end;
end;

class function RegimeSimplesService.Resolver(AEmpresaId: Integer; const AEmpresaTexto: string;
  AVigencias: RegimeSimplesEtdList; ADataFiscal: TDate): ResultadoRegimeSimples;
var
  indice: Integer;
  vigencia: RegimeSimplesEtd;
  encontrada: RegimeSimplesEtd;
  intervalo: TIntervalo;
  dia: Integer;
  alcancam: Integer;
  periodos: string;
  incoerencia: string;
begin
  dia := Trunc(ADataFiscal);
  encontrada := nil;
  alcancam := 0;
  periodos := '';

  for indice := 0 to AVigencias.Count - 1 do
  begin
    vigencia := RegimeSimplesEtd(AVigencias[indice]);
    intervalo := IntervaloDe(vigencia);

    if (intervalo.Inicio <= dia) and ((dia <= intervalo.Fim) or (intervalo.Fim < intervalo.Inicio)) then
    begin
      Inc(alcancam);
      encontrada := vigencia;

      if periodos <> '' then
        periodos := periodos + '; ';

      periodos := periodos + DescreverVigencia(vigencia);
    end;
  end;

  if alcancam = 0 then
    Result := ResultadoRegimeSimples.CriarDesligado(AEmpresaId, ADataFiscal, PrefixoEmpresa(AEmpresaTexto) +
      'não há regime IBS/CBS do Simples Nacional vigente em ' + DataTexto(ADataFiscal) + '.')
  else if alcancam > 1 then
    Result := ResultadoRegimeSimples.CriarErro(AEmpresaId, ADataFiscal, PrefixoEmpresa(AEmpresaTexto) +
      'há mais de um regime IBS/CBS do Simples Nacional vigente em ' + DataTexto(ADataFiscal) + ' (' +
      periodos + '). Corrija as vigências no cadastro de regimes.')
  else if encontrada.Regime = rasNaoDefinido then
    Result := ResultadoRegimeSimples.CriarErro(AEmpresaId, ADataFiscal, PrefixoEmpresa(AEmpresaTexto) +
      'a vigência ' + DescreverVigencia(encontrada) + ' tem regime inválido. Corrija o cadastro de regimes.')
  else if IntervaloDe(encontrada).Fim < IntervaloDe(encontrada).Inicio then
    Result := ResultadoRegimeSimples.CriarErro(AEmpresaId, ADataFiscal, PrefixoEmpresa(AEmpresaTexto) +
      'a vigência ' + DescreverVigencia(encontrada) + ' tem fim anterior ao início. Corrija o cadastro de regimes.')
  else
  begin
    incoerencia := RegimeSimplesValidacaoFactory.IncoerenciaSemCrt(encontrada.TpRegimeIbsCbs, encontrada.Regime);

    if incoerencia <> '' then
      Result := ResultadoRegimeSimples.CriarErro(AEmpresaId, ADataFiscal, PrefixoEmpresa(AEmpresaTexto) +
        'a vigência ' + DescreverVigencia(encontrada) + ' está incoerente. ' + incoerencia +
        ' Corrija o cadastro de regimes.')
    else
      Result := ResultadoRegimeSimples.CriarHabilitado(AEmpresaId, ADataFiscal, encontrada.Regime,
        encontrada.InicioVigencia, encontrada.FimVigencia, encontrada.TpRegimeIbsCbs);
  end;
end;

end.
