unit PresencaGruposXmlNFeServiceUnit;

interface

uses
  TributoDFeIbsCbsEtdUnit;

type
  PresencaGruposDet = record
    TemGTribSN: Boolean;
    TemGIbsSN: Boolean;
    TemGCbsSN: Boolean;
    TemGIbsCbs: Boolean;
    TemGIbsCbsMono: Boolean;
  end;

  PresencaGruposDetArray = array of PresencaGruposDet;

  // Le no texto do XML quais grupos cada det traz, porque o ACBr nao distingue grupo zerado de ausente.
  PresencaGruposXmlNFeService = class
  public
    // Uma posicao por det, na ordem do texto. False = inconclusivo: manter os valores lidos pelo ACBr.
    class function PresencaPorDet(const AXml: string; AQuantidadeDet: Integer;
      out APresencas: PresencaGruposDetArray): Boolean; static;
    class procedure AplicarPresenca(AIbsCbs: TributoDFeIbsCbsEtd;
      const APresenca: PresencaGruposDet); static;
    class function TemTagExata(const AXml, ATag: string): Boolean; static;
  end;

implementation

uses
  SysUtils,
  StrUtils,
  DoubleNullableUnit,
  TributoDFeTribSNIbsCbsEtdUnit;

const
  NamespaceNFe = 'http://www.portalfiscal.inf.br/nfe';

type
  VinculoNamespace = record
    Prefixo: string;
    Uri: string;
  end;

  ElementoAberto = record
    Nome: string;
    VinculosAnteriores: Integer;
    EhInfNFe: Boolean;
    EhDet: Boolean;
  end;

  LeitorPresencaGrupos = class
  private
    FXml: string;
    FPosicao: Integer;
    FVinculos: array of VinculoNamespace;
    FTotalVinculos: Integer;
    FElementos: array of ElementoAberto;
    FTotalElementos: Integer;
    FPresencas: PresencaGruposDetArray;
    FTotalInfNFe: Integer;
    FDetAtual: Integer;

    function Caractere(APosicao: Integer): Char;
    function EhEspaco(APosicao: Integer): Boolean;
    procedure PularEspacos;
    function LerNome: string;
    function PularAte(const AMarca: string): Boolean;
    function PularDocType: Boolean;
    function LerFechamento: Boolean;
    function LerAbertura: Boolean;
    function LerAtributo: Boolean;
    function Vincular(const APrefixo, AUri: string): Boolean;
    function UriDoPrefixo(const APrefixo: string): string;
    function Registrar(const ANome: string; var AElemento: ElementoAberto): Boolean;
  public
    constructor Create(const AXml: string);
    function Ler: Boolean;
    property Presencas: PresencaGruposDetArray read FPresencas;
  end;

{ LeitorPresencaGrupos }

constructor LeitorPresencaGrupos.Create(const AXml: string);
begin
  inherited Create;
  FXml := AXml;
  FPosicao := 1;
  FDetAtual := -1;
end;

function LeitorPresencaGrupos.Caractere(APosicao: Integer): Char;
begin
  if APosicao <= Length(FXml) then
    Result := FXml[APosicao]
  else
    Result := #0;
end;

function LeitorPresencaGrupos.EhEspaco(APosicao: Integer): Boolean;
var
  C: Char;
begin
  C := Caractere(APosicao);
  Result := (C = ' ') or (C = #9) or (C = #10) or (C = #13);
end;

procedure LeitorPresencaGrupos.PularEspacos;
begin
  while EhEspaco(FPosicao) do
    Inc(FPosicao);
end;

function LeitorPresencaGrupos.LerNome: string;
var
  Inicio: Integer;
  C: Char;
begin
  Inicio := FPosicao;
  repeat
    C := Caractere(FPosicao);
    if (C = #0) or (C = '/') or (C = '>') or (C = '=') or (C = '<') or EhEspaco(FPosicao) then
      Break;
    Inc(FPosicao);
  until False;
  Result := Copy(FXml, Inicio, FPosicao - Inicio);
end;

function LeitorPresencaGrupos.PularAte(const AMarca: string): Boolean;
var
  Encontrado: Integer;
begin
  Encontrado := PosEx(AMarca, FXml, FPosicao);
  Result := Encontrado > 0;
  if Result then
    FPosicao := Encontrado + Length(AMarca);
end;

function LeitorPresencaGrupos.PularDocType: Boolean;
var
  Nivel: Integer;
  C: Char;
begin
  Nivel := 0;
  repeat
    C := Caractere(FPosicao);
    if C = #0 then
    begin
      Result := False;
      Exit;
    end;

    if C = '[' then
      Inc(Nivel)
    else if C = ']' then
      Dec(Nivel);

    Inc(FPosicao);
  until (C = '>') and (Nivel <= 0);
  Result := True;
end;

function LeitorPresencaGrupos.Ler: Boolean;
var
  Valido: Boolean;
begin
  repeat
    FPosicao := PosEx('<', FXml, FPosicao);
    if FPosicao = 0 then
      Break;

    if Copy(FXml, FPosicao, 4) = '<!--' then
    begin
      Inc(FPosicao, 4);
      Valido := PularAte('-->');
    end
    else if Copy(FXml, FPosicao, 2) = '<?' then
    begin
      Inc(FPosicao, 2);
      Valido := PularAte('?>');
    end
    else if Copy(FXml, FPosicao, 9) = '<!DOCTYPE' then
      Valido := PularDocType
    // CDATA e demais declaracoes ficam inconclusivos.
    else if Copy(FXml, FPosicao, 2) = '<!' then
      Valido := False
    else if Copy(FXml, FPosicao, 2) = '</' then
      Valido := LerFechamento
    else
      Valido := LerAbertura;

    if not Valido then
    begin
      Result := False;
      Exit;
    end;
  until False;

  Result := (FTotalElementos = 0) and (FTotalInfNFe = 1);
end;

function LeitorPresencaGrupos.LerFechamento: Boolean;
var
  Nome: string;
begin
  Result := False;
  Inc(FPosicao, 2);
  Nome := LerNome;
  PularEspacos;
  if (Caractere(FPosicao) <> '>') or (FTotalElementos = 0) then
    Exit;
  Inc(FPosicao);

  if FElementos[FTotalElementos - 1].Nome <> Nome then
    Exit;

  Dec(FTotalElementos);
  FTotalVinculos := FElementos[FTotalElementos].VinculosAnteriores;
  if FElementos[FTotalElementos].EhDet then
    FDetAtual := -1;
  Result := True;
end;

function LeitorPresencaGrupos.LerAbertura: Boolean;
var
  Elemento: ElementoAberto;
  Vazio: Boolean;
begin
  Result := False;
  Inc(FPosicao);
  Elemento.Nome := LerNome;
  Elemento.VinculosAnteriores := FTotalVinculos;
  Elemento.EhInfNFe := False;
  Elemento.EhDet := False;
  if Elemento.Nome = '' then
    Exit;

  repeat
    PularEspacos;
    if (Caractere(FPosicao) = '>') or (Caractere(FPosicao) = '/') then
      Break;
    if not LerAtributo then
      Exit;
  until False;

  Vazio := Caractere(FPosicao) = '/';
  if Vazio then
    Inc(FPosicao);
  if Caractere(FPosicao) <> '>' then
    Exit;
  Inc(FPosicao);

  if not Registrar(Elemento.Nome, Elemento) then
    Exit;

  if Vazio then
  begin
    FTotalVinculos := Elemento.VinculosAnteriores;
    if Elemento.EhDet then
      FDetAtual := -1;
  end
  else
  begin
    if FTotalElementos = Length(FElementos) then
      SetLength(FElementos, FTotalElementos + 16);
    FElementos[FTotalElementos] := Elemento;
    Inc(FTotalElementos);
  end;
  Result := True;
end;

function LeitorPresencaGrupos.LerAtributo: Boolean;
var
  Nome: string;
  Aspas: Char;
  Inicio: Integer;
begin
  Result := False;
  Nome := LerNome;
  PularEspacos;
  if (Nome = '') or (Caractere(FPosicao) <> '=') then
    Exit;
  Inc(FPosicao);
  PularEspacos;

  Aspas := Caractere(FPosicao);
  if (Aspas <> '"') and (Aspas <> '''') then
    Exit;
  Inc(FPosicao);
  Inicio := FPosicao;
  if not PularAte(Aspas) then
    Exit;

  if Nome = 'xmlns' then
    Result := Vincular('', Copy(FXml, Inicio, FPosicao - Inicio - 1))
  else if Copy(Nome, 1, 6) = 'xmlns:' then
    Result := Vincular(Copy(Nome, 7, MaxInt), Copy(FXml, Inicio, FPosicao - Inicio - 1))
  else
    Result := True;
end;

function LeitorPresencaGrupos.Vincular(const APrefixo, AUri: string): Boolean;
var
  Anterior: string;
begin
  // O namespace padrao muda dentro da assinatura; um prefixo mudar de URI nao e esperado.
  Anterior := UriDoPrefixo(APrefixo);
  Result := (APrefixo = '') or (Anterior = '') or (Anterior = AUri);
  if not Result then
    Exit;

  if FTotalVinculos = Length(FVinculos) then
    SetLength(FVinculos, FTotalVinculos + 8);
  FVinculos[FTotalVinculos].Prefixo := APrefixo;
  FVinculos[FTotalVinculos].Uri := AUri;
  Inc(FTotalVinculos);
end;

function LeitorPresencaGrupos.UriDoPrefixo(const APrefixo: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := FTotalVinculos - 1 downto 0 do
    if FVinculos[I].Prefixo = APrefixo then
    begin
      Result := FVinculos[I].Uri;
      Exit;
    end;
end;

function LeitorPresencaGrupos.Registrar(const ANome: string; var AElemento: ElementoAberto): Boolean;
var
  Separador: Integer;
  Prefixo, Local, Uri: string;
begin
  Separador := Pos(':', ANome);
  Prefixo := Copy(ANome, 1, Separador - 1);
  Local := Copy(ANome, Separador + 1, MaxInt);

  if (Local <> 'infNFe') and (Local <> 'det') and (Local <> 'gTribSN') and (Local <> 'gIBSSN')
    and (Local <> 'gCBSSN') and (Local <> 'gIBSCBS') and (Local <> 'gIBSCBSMono') then
  begin
    Result := True;
    Exit;
  end;

  Result := False;
  Uri := UriDoPrefixo(Prefixo);
  if (Uri <> NamespaceNFe) and ((Prefixo <> '') or (Uri <> '')) then
    Exit;

  if Local = 'infNFe' then
  begin
    Inc(FTotalInfNFe);
    AElemento.EhInfNFe := True;
  end
  else if Local = 'det' then
  begin
    if FDetAtual >= 0 then
      Exit;

    if (FTotalElementos > 0) and FElementos[FTotalElementos - 1].EhInfNFe then
    begin
      FDetAtual := Length(FPresencas);
      SetLength(FPresencas, FDetAtual + 1);
      AElemento.EhDet := True;
    end;
  end
  else if FDetAtual >= 0 then
  begin
    if Local = 'gTribSN' then
      FPresencas[FDetAtual].TemGTribSN := True
    else if Local = 'gIBSSN' then
      FPresencas[FDetAtual].TemGIbsSN := True
    else if Local = 'gCBSSN' then
      FPresencas[FDetAtual].TemGCbsSN := True
    else if Local = 'gIBSCBS' then
      FPresencas[FDetAtual].TemGIbsCbs := True
    else
      FPresencas[FDetAtual].TemGIbsCbsMono := True;
  end;
  Result := True;
end;

{ PresencaGruposXmlNFeService }

class function PresencaGruposXmlNFeService.PresencaPorDet(const AXml: string;
  AQuantidadeDet: Integer; out APresencas: PresencaGruposDetArray): Boolean;
var
  Leitor: LeitorPresencaGrupos;
begin
  APresencas := nil;
  Leitor := LeitorPresencaGrupos.Create(AXml);
  try
    Result := Leitor.Ler and (Length(Leitor.Presencas) = AQuantidadeDet);
    if Result then
      APresencas := Leitor.Presencas;
  finally
    Leitor.Free;
  end;
end;

class procedure PresencaGruposXmlNFeService.AplicarPresenca(AIbsCbs: TributoDFeIbsCbsEtd;
  const APresenca: PresencaGruposDet);
begin
  if AIbsCbs = nil then
    Exit;

  if APresenca.TemGCbsSN and (AIbsCbs.TribSN = nil) then
    AIbsCbs.TribSN := TributoDFeTribSNIbsCbsEtd.Create(AIbsCbs.Id,
      DoubleNullable.NullInstance, DoubleNullable.NullInstance, 0, 0);

  if (AIbsCbs.TribSN <> nil) and (APresenca.TemGIbsSN = AIbsCbs.TribSN.PIbsSN.IsNull) then
  begin
    AIbsCbs.TribSN.PIbsSN := DoubleNullable.Create(0, not APresenca.TemGIbsSN);
    AIbsCbs.TribSN.VIbsSN := DoubleNullable.Create(0, not APresenca.TemGIbsSN);
  end;

  if not APresenca.TemGTribSN then
    AIbsCbs.TribSN := nil;

  if not APresenca.TemGIbsCbs then
  begin
    AIbsCbs.GIbsCbs.Free;
    AIbsCbs.GIbsCbs := nil;
  end;

  if not APresenca.TemGIbsCbsMono then
  begin
    AIbsCbs.Monofasia.Free;
    AIbsCbs.Monofasia := nil;
  end;
end;

class function PresencaGruposXmlNFeService.TemTagExata(const AXml, ATag: string): Boolean;
begin
  Result := Pos(ATag, AXml) > 0;
end;

end.
