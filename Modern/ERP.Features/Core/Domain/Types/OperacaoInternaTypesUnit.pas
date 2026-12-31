unit OperacaoInternaTypesUnit;

interface

uses
  IntegerNullableUnit;

const
  CODIGO_SENTIDO_OP_INTERNA_NAO_CLASSIFICADA_FILTRO = 0;
  CODIGO_SENTIDO_OP_INTERNA_ENTRADA = 1;
  CODIGO_SENTIDO_OP_INTERNA_SAIDA = 2;

  CODIGO_PERMISSAO_CREDITO_NAO_PERMITE = 0;
  CODIGO_PERMISSAO_CREDITO_PERMITE = 1;
  CODIGO_PERMISSAO_CREDITO_NECESSITA_AVALIACAO = 2;

type
  SentidoOperacaoInterna = (
    soiNaoInformado,
    soiNaoClassificada,
    soiEntrada,
    soiSaida
  );

  PermissaoCreditoOperacaoInterna = (
    pcoNaoPermite = 0,
    pcoPermite = 1,
    pcoNecessitaAvaliacao = 2
  );

const
  CREDITO_REGULAR_OP_INTERNA_PADRAO = pcoPermite;
  CREDITO_MONOFASICO_OP_INTERNA_PADRAO = pcoNaoPermite;

type
  PermissaoCreditoNullable = record
  private
    FHasValue: Boolean;
    FValue: PermissaoCreditoOperacaoInterna;
    function GetIsNull: Boolean;
  public
    class function NullInstance: PermissaoCreditoNullable; static;
    class function Create(AValue: PermissaoCreditoOperacaoInterna): PermissaoCreditoNullable; static;
    function ValueOrDefault(APadrao: PermissaoCreditoOperacaoInterna): PermissaoCreditoOperacaoInterna;
    function IsEqualTo(const AOther: PermissaoCreditoNullable): Boolean;

    property HasValue: Boolean read FHasValue;
    property IsNull: Boolean read GetIsNull;
    property Value: PermissaoCreditoOperacaoInterna read FValue;
  end;

  ConfiguracaoCustoOperacaoInterna = record
  private
    FCreditoRegular: PermissaoCreditoNullable;
    FCreditoMonofasico: PermissaoCreditoNullable;
  public
    class function Vazia: ConfiguracaoCustoOperacaoInterna; static;
    class function Create(
      const ACreditoRegular: PermissaoCreditoNullable;
      const ACreditoMonofasico: PermissaoCreditoNullable
    ): ConfiguracaoCustoOperacaoInterna; static;
    function CreditoRegularEfetivo: PermissaoCreditoOperacaoInterna;
    function CreditoMonofasicoEfetivo: PermissaoCreditoOperacaoInterna;
    function PossuiAlgumValor: Boolean;
    function IsEqualTo(const AOther: ConfiguracaoCustoOperacaoInterna): Boolean;

    property CreditoRegular: PermissaoCreditoNullable read FCreditoRegular write FCreditoRegular;
    property CreditoMonofasico: PermissaoCreditoNullable read FCreditoMonofasico write FCreditoMonofasico;
  end;

function SentidoOperacaoInternaValido(ASentido: SentidoOperacaoInterna): Boolean;
function SentidoOperacaoInternaClassificado(ASentido: SentidoOperacaoInterna): Boolean;
function SentidoOperacaoInternaPermiteConfiguracaoCredito(ASentido: SentidoOperacaoInterna): Boolean;
function SentidoOperacaoInternaParaCodigo(ASentido: SentidoOperacaoInterna): IntegerNullable;
function TrySentidoOperacaoInternaDeCodigo(
  const ACodigo: IntegerNullable;
  out ASentido: SentidoOperacaoInterna
): Boolean;
function SentidoOperacaoInternaDescricao(ASentido: SentidoOperacaoInterna): string;

function PermissaoCreditoOperacaoInternaValida(AValor: PermissaoCreditoOperacaoInterna): Boolean;
function PermissaoCreditoOperacaoInternaParaCodigo(AValor: PermissaoCreditoOperacaoInterna): Integer;
function TryPermissaoCreditoOperacaoInternaDeCodigo(
  ACodigo: Integer;
  out AValor: PermissaoCreditoOperacaoInterna
): Boolean;
function PermissaoCreditoNullableParaCodigo(const AValor: PermissaoCreditoNullable): IntegerNullable;
function TryPermissaoCreditoNullableDeCodigo(
  const ACodigo: IntegerNullable;
  out AValor: PermissaoCreditoNullable
): Boolean;
function PermissaoCreditoOperacaoInternaDescricao(AValor: PermissaoCreditoOperacaoInterna): string;

implementation

uses
  SysUtils;

const
  DESCRICOES_SENTIDO_OP_INTERNA: array[SentidoOperacaoInterna] of string = (
    '',
    'Não classificada',
    'Entrada',
    'Saída'
  );

{ PermissaoCreditoNullable }

class function PermissaoCreditoNullable.NullInstance: PermissaoCreditoNullable;
begin
  Result.FHasValue := False;
  Result.FValue := pcoNaoPermite;
end;

class function PermissaoCreditoNullable.Create(
  AValue: PermissaoCreditoOperacaoInterna
): PermissaoCreditoNullable;
begin
  Result.FHasValue := True;
  Result.FValue := AValue;
end;

function PermissaoCreditoNullable.GetIsNull: Boolean;
begin
  Result := not FHasValue;
end;

function PermissaoCreditoNullable.ValueOrDefault(
  APadrao: PermissaoCreditoOperacaoInterna
): PermissaoCreditoOperacaoInterna;
begin
  if FHasValue then
    Result := FValue
  else
    Result := APadrao;
end;

function PermissaoCreditoNullable.IsEqualTo(const AOther: PermissaoCreditoNullable): Boolean;
begin
  if (not FHasValue) or (not AOther.FHasValue) then
    Result := (not FHasValue) and (not AOther.FHasValue)
  else
    Result := FValue = AOther.FValue;
end;

{ ConfiguracaoCustoOperacaoInterna }

class function ConfiguracaoCustoOperacaoInterna.Vazia: ConfiguracaoCustoOperacaoInterna;
begin
  Result.FCreditoRegular := PermissaoCreditoNullable.NullInstance;
  Result.FCreditoMonofasico := PermissaoCreditoNullable.NullInstance;
end;

class function ConfiguracaoCustoOperacaoInterna.Create(
  const ACreditoRegular: PermissaoCreditoNullable;
  const ACreditoMonofasico: PermissaoCreditoNullable
): ConfiguracaoCustoOperacaoInterna;
begin
  Result.FCreditoRegular := ACreditoRegular;
  Result.FCreditoMonofasico := ACreditoMonofasico;
end;

function ConfiguracaoCustoOperacaoInterna.CreditoRegularEfetivo: PermissaoCreditoOperacaoInterna;
begin
  Result := FCreditoRegular.ValueOrDefault(CREDITO_REGULAR_OP_INTERNA_PADRAO);
end;

function ConfiguracaoCustoOperacaoInterna.CreditoMonofasicoEfetivo: PermissaoCreditoOperacaoInterna;
begin
  Result := FCreditoMonofasico.ValueOrDefault(CREDITO_MONOFASICO_OP_INTERNA_PADRAO);
end;

function ConfiguracaoCustoOperacaoInterna.PossuiAlgumValor: Boolean;
begin
  Result := FCreditoRegular.HasValue or FCreditoMonofasico.HasValue;
end;

function ConfiguracaoCustoOperacaoInterna.IsEqualTo(
  const AOther: ConfiguracaoCustoOperacaoInterna
): Boolean;
begin
  Result :=
    FCreditoRegular.IsEqualTo(AOther.FCreditoRegular) and
    FCreditoMonofasico.IsEqualTo(AOther.FCreditoMonofasico);
end;

function SentidoOperacaoInternaValido(ASentido: SentidoOperacaoInterna): Boolean;
begin
  case Ord(ASentido) of
    Ord(soiNaoClassificada),
    Ord(soiEntrada),
    Ord(soiSaida):
      Result := True;
  else
    Result := False;
  end;
end;

function SentidoOperacaoInternaClassificado(ASentido: SentidoOperacaoInterna): Boolean;
begin
  case Ord(ASentido) of
    Ord(soiEntrada),
    Ord(soiSaida):
      Result := True;
  else
    Result := False;
  end;
end;

function SentidoOperacaoInternaPermiteConfiguracaoCredito(
  ASentido: SentidoOperacaoInterna
): Boolean;
begin
  case Ord(ASentido) of
    Ord(soiNaoClassificada),
    Ord(soiEntrada):
      Result := True;
  else
    Result := False;
  end;
end;

function SentidoOperacaoInternaParaCodigo(ASentido: SentidoOperacaoInterna): IntegerNullable;
begin
  case Ord(ASentido) of
    Ord(soiNaoClassificada):
      Result := IntegerNullable.NullInstance;
    Ord(soiEntrada):
      Result := IntegerNullable.Create(CODIGO_SENTIDO_OP_INTERNA_ENTRADA);
    Ord(soiSaida):
      Result := IntegerNullable.Create(CODIGO_SENTIDO_OP_INTERNA_SAIDA);
  else
    raise Exception.CreateFmt('Sentido da operação interna inválido (%d).', [Ord(ASentido)]);
  end;
end;

function TrySentidoOperacaoInternaDeCodigo(
  const ACodigo: IntegerNullable;
  out ASentido: SentidoOperacaoInterna
): Boolean;
begin
  if ACodigo.IsNull then
  begin
    ASentido := soiNaoClassificada;
    Result := True;
    Exit;
  end;

  case ACodigo.Value of
    CODIGO_SENTIDO_OP_INTERNA_ENTRADA:
      begin
        ASentido := soiEntrada;
        Result := True;
      end;
    CODIGO_SENTIDO_OP_INTERNA_SAIDA:
      begin
        ASentido := soiSaida;
        Result := True;
      end;
  else
    ASentido := soiNaoInformado;
    Result := False;
  end;
end;

function SentidoOperacaoInternaDescricao(ASentido: SentidoOperacaoInterna): string;
begin
  case Ord(ASentido) of
    Ord(soiNaoInformado)..Ord(soiSaida):
      Result := DESCRICOES_SENTIDO_OP_INTERNA[ASentido];
  else
    raise Exception.CreateFmt('Sentido da operação interna inválido (%d).', [Ord(ASentido)]);
  end;
end;

function PermissaoCreditoOperacaoInternaValida(
  AValor: PermissaoCreditoOperacaoInterna
): Boolean;
begin
  case Ord(AValor) of
    CODIGO_PERMISSAO_CREDITO_NAO_PERMITE,
    CODIGO_PERMISSAO_CREDITO_PERMITE,
    CODIGO_PERMISSAO_CREDITO_NECESSITA_AVALIACAO:
      Result := True;
  else
    Result := False;
  end;
end;

function PermissaoCreditoOperacaoInternaParaCodigo(
  AValor: PermissaoCreditoOperacaoInterna
): Integer;
begin
  case Ord(AValor) of
    CODIGO_PERMISSAO_CREDITO_NAO_PERMITE:
      Result := CODIGO_PERMISSAO_CREDITO_NAO_PERMITE;
    CODIGO_PERMISSAO_CREDITO_PERMITE:
      Result := CODIGO_PERMISSAO_CREDITO_PERMITE;
    CODIGO_PERMISSAO_CREDITO_NECESSITA_AVALIACAO:
      Result := CODIGO_PERMISSAO_CREDITO_NECESSITA_AVALIACAO;
  else
    raise Exception.CreateFmt('Permissão de crédito inválida (%d).', [Ord(AValor)]);
  end;
end;

function TryPermissaoCreditoOperacaoInternaDeCodigo(
  ACodigo: Integer;
  out AValor: PermissaoCreditoOperacaoInterna
): Boolean;
begin
  case ACodigo of
    CODIGO_PERMISSAO_CREDITO_NAO_PERMITE:
      begin
        AValor := pcoNaoPermite;
        Result := True;
      end;
    CODIGO_PERMISSAO_CREDITO_PERMITE:
      begin
        AValor := pcoPermite;
        Result := True;
      end;
    CODIGO_PERMISSAO_CREDITO_NECESSITA_AVALIACAO:
      begin
        AValor := pcoNecessitaAvaliacao;
        Result := True;
      end;
  else
    AValor := pcoNaoPermite;
    Result := False;
  end;
end;

function PermissaoCreditoNullableParaCodigo(
  const AValor: PermissaoCreditoNullable
): IntegerNullable;
begin
  if AValor.IsNull then
    Result := IntegerNullable.NullInstance
  else
    Result := IntegerNullable.Create(PermissaoCreditoOperacaoInternaParaCodigo(AValor.Value));
end;

function TryPermissaoCreditoNullableDeCodigo(
  const ACodigo: IntegerNullable;
  out AValor: PermissaoCreditoNullable
): Boolean;
var
  Valor: PermissaoCreditoOperacaoInterna;
begin
  if ACodigo.IsNull then
  begin
    AValor := PermissaoCreditoNullable.NullInstance;
    Result := True;
    Exit;
  end;

  if TryPermissaoCreditoOperacaoInternaDeCodigo(ACodigo.Value, Valor) then
  begin
    AValor := PermissaoCreditoNullable.Create(Valor);
    Result := True;
  end
  else
  begin
    AValor := PermissaoCreditoNullable.NullInstance;
    Result := False;
  end;
end;

function PermissaoCreditoOperacaoInternaDescricao(
  AValor: PermissaoCreditoOperacaoInterna
): string;
begin
  case Ord(AValor) of
    CODIGO_PERMISSAO_CREDITO_NAO_PERMITE:
      Result := 'Não permite crédito';
    CODIGO_PERMISSAO_CREDITO_PERMITE:
      Result := 'Permite crédito';
    CODIGO_PERMISSAO_CREDITO_NECESSITA_AVALIACAO:
      Result := 'Necessita de avaliação';
  else
    raise Exception.CreateFmt('Permissão de crédito inválida (%d).', [Ord(AValor)]);
  end;
end;

end.