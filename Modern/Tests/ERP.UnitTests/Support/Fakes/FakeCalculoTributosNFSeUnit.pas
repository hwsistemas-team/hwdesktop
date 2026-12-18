unit FakeCalculoTributosNFSeUnit;

interface

uses
  SysUtils,
  ICalcularTributosNFSeServiceUnit,
  INFSeCalculoAplicadorServiceUnit,
  CalculoTributosNFSeInputUnit,
  CalculoTributosNFSeOutputUnit,
  NFSeModelUnit;

const
  MSG_CALCULO_BLOQUEADO = 'Competencia da NFS-e nao informada para decidir o PIS/Cofins';
  MSG_ERRO_CALCULO = 'Falha simulada no calculo de tributos';

type
  // Calculo que bloqueia em todas as chamadas ou somente em uma chamada especifica (1 = primeira)
  // e pode lancar excecao em uma chamada especifica
  TFakeCalcularTributosNFSeService = class(TInterfacedObject, ICalcularTributosNFSeService)
  private
    FBloqueadoSempre: Boolean;
    FBloqueadoNaChamada: Integer;
    FExcecaoNaChamada: Integer;
    FChamadas: Integer;
  public
    constructor Create(
      ABloqueadoSempre: Boolean; ABloqueadoNaChamada: Integer = 0; AExcecaoNaChamada: Integer = 0
    );
    function Executar(const Input: CalculoTributosNFSeInput): CalculoTributosNFSeOutput;
    property Chamadas: Integer read FChamadas;
  end;

  TFakeCalculoAplicadorService = class(TInterfacedObject, INFSeCalculoAplicadorService)
  private
    FChamadas: Integer;
  public
    procedure AplicarCalculo(
      var Nota: NFSeModel; const Calculo: CalculoTributosNFSeOutput; ATributosRTC, ATributosLegados: Boolean
    );
    property Chamadas: Integer read FChamadas;
  end;

implementation

uses
  CalculoTotaisNFSeTypes,
  DecisaoCortePisCofinsTypesUnit,
  MarcoFiscalTypesUnit,
  ValidacaoOutputUnit;

{ TFakeCalcularTributosNFSeService }

constructor TFakeCalcularTributosNFSeService.Create(
  ABloqueadoSempre: Boolean; ABloqueadoNaChamada: Integer; AExcecaoNaChamada: Integer
);
begin
  inherited Create;
  FBloqueadoSempre := ABloqueadoSempre;
  FBloqueadoNaChamada := ABloqueadoNaChamada;
  FExcecaoNaChamada := AExcecaoNaChamada;
end;

function TFakeCalcularTributosNFSeService.Executar(const Input: CalculoTributosNFSeInput): CalculoTributosNFSeOutput;
var
  Validacoes: ValidacaoOutput;
  Bloqueado: Boolean;
begin
  Inc(FChamadas);
  if (FExcecaoNaChamada > 0) and (FChamadas = FExcecaoNaChamada) then
    raise Exception.Create(MSG_ERRO_CALCULO);

  Bloqueado := FBloqueadoSempre or (FChamadas = FBloqueadoNaChamada);

  Validacoes := ValidacaoOutput.Create();
  if Bloqueado then
    Validacoes.Add(MSG_CALCULO_BLOQUEADO);

  Result := CalculoTributosNFSeOutput.Create(
    CalculoTotaisNFSeResult.Create(0, 0, 0),
    nil, nil, nil, nil, nil,
    Validacoes,
    DecisaoCortePisCofins.Create(
      scpDataAusente, 0, '', fmfNenhuma, DataVigencia.NullInstance, 'teste'),
    sccNenhuma,
    False,
    False,
    Bloqueado);
end;

{ TFakeCalculoAplicadorService }

procedure TFakeCalculoAplicadorService.AplicarCalculo(
  var Nota: NFSeModel; const Calculo: CalculoTributosNFSeOutput; ATributosRTC, ATributosLegados: Boolean);
begin
  Inc(FChamadas);
end;

end.
