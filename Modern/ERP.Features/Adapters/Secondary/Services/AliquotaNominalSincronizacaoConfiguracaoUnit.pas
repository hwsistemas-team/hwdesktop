unit AliquotaNominalSincronizacaoConfiguracaoUnit;

interface

uses
  ISincronizacaoConfiguracaoProviderUnit,
  SincronizacaoTypesUnit;

type
  TAliquotaNominalSincronizacaoConfiguracao = class(TInterfacedObject,
    ISincronizacaoConfiguracaoProvider)
  public
    function Obter: TConfiguracaoRotinaSincronizacao;
  end;

implementation

uses
  AliquotaNominalConstantsUnit;

function TAliquotaNominalSincronizacaoConfiguracao.Obter: TConfiguracaoRotinaSincronizacao;
begin
  Result.ChaveEstado := ALIQUOTA_NOMINAL_SINCRONIZACAO_KEY;
  Result.EmpresaId := ALIQUOTA_NOMINAL_EMPRESA_ID;
  Result.FrequenciaSucessoMinutos := ALIQUOTA_NOMINAL_FREQUENCIA_SUCESSO_MINUTOS;
  Result.FrequenciaFalhaMinutos := ALIQUOTA_NOMINAL_FREQUENCIA_FALHA_MINUTOS;
  Result.LeaseTTLMinutos := ALIQUOTA_NOMINAL_SYNC_LEASE_MINUTES;
  Result.TimeoutConexaoMs := ALIQUOTA_NOMINAL_HTTP_CONNECT_TIMEOUT_MS;
  Result.TimeoutRespostaMs := ALIQUOTA_NOMINAL_HTTP_RESPONSE_TIMEOUT_MS;
  Result.TamanhoPagina := ALIQUOTA_NOMINAL_TAMANHO_PAGINA;
end;

end.
