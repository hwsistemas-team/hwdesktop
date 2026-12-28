// Delphi 2006
unit HwNextFiscalSincDadosUnit;

interface

type
  THwNextFiscalSincDados = class
  public
    class procedure ComandarAtualizacaoDadosFiscais;
    class procedure ResolverAtualizacaoDadosFiscais;
    class procedure ChecarAtualizacaoDadosFiscaisDiaria;
  end;

implementation

uses
  {$IFDEF VER180}
  Windows, SysUtils, Forms,
  {$ELSE}
  Winapi.Windows, System.SysUtils, Vcl.Forms,
  {$ENDIF}
  HwNextCallFormat, HwNextCallClient, hw_win_utils;

const
  OP_COMANDAR_ATUALIZACAO = 'fiscal.dados.comandar_atualizacao';
  OP_RESOLVER_ATUALIZACAO = 'fiscal.dados.resolver_atualizacao';
  REG_SECAO_ATUALIZACAO   = 'AtualizacaoDadosFiscais';
  REG_CHAVE_DATA          = 'Data';

procedure ExecutarOperacao(const AOperationId: string);
var
  Response: INextCallResponse;
  ErrorMessage: string;
begin
  Response := ExecuteNextCall(AOperationId, 1).Execute;
  if not Response.Success then
  begin
    ErrorMessage := Trim(string(Response.Error));
    if ErrorMessage = '' then
      ErrorMessage := 'Falha ao executar a sincronização de dados fiscais.';
    raise Exception.Create(ErrorMessage);
  end;
end;

class procedure THwNextFiscalSincDados.ComandarAtualizacaoDadosFiscais;
begin
  try
    ExecutarOperacao(OP_COMANDAR_ATUALIZACAO);
  except
    on E: Exception do
      Application.MessageBox(
        PChar('Erro na atualização dos dados fiscais: ' + E.Message),
        'Erro',
        MB_OK or MB_ICONERROR
      );
  end;
end;

class procedure THwNextFiscalSincDados.ResolverAtualizacaoDadosFiscais;
begin
  ExecutarOperacao(OP_RESOLVER_ATUALIZACAO);
end;

class procedure THwNextFiscalSincDados.ChecarAtualizacaoDadosFiscaisDiaria;
var
  UltimaData: TDateTime;
begin
  UltimaData := StrToDateTimeDef(
    RegistroWin.Read(REG_SECAO_ATUALIZACAO, REG_CHAVE_DATA, ''),
    Date - 1
  );
  if Trunc(UltimaData) < Trunc(Date) then
  begin
    try
      try
        ResolverAtualizacaoDadosFiscais;
      except
        on E: Exception do
          Application.MessageBox(
            PChar('Erro na verificação da atualização dos dados fiscais: ' + E.Message),
            'Erro',
            MB_OK or MB_ICONERROR
          );
      end;
    finally
      RegistroWin.Write(REG_SECAO_ATUALIZACAO, REG_CHAVE_DATA, DateToStr(Date));
    end;
  end;
end;

end.