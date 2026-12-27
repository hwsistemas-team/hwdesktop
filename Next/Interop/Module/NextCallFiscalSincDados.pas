unit NextCallFiscalSincDados;

interface

uses
  HwNextCallFormat,
  NextCallContract,
  SincronizacaoDadosFiscaisContracts;

const
  NEXT_CALL_FISCAL_SINC_COMANDAR = 'fiscal.dados.comandar_atualizacao';
  NEXT_CALL_FISCAL_SINC_RESOLVER = 'fiscal.dados.resolver_atualizacao';

type
  TNextCallFiscalSincDadosBase = class(TNextCallBase)
  private
    FRunner: ISincronizacaoDadosFiscaisRunner;
  protected
    function AcceptsVersion(const AVersion: Integer): Boolean; override;
    function SilenciarSemAtualizacao: Boolean; virtual; abstract;
    procedure Run(const AParams: INextCallParams;
      const AReply: INextCallResponse;
      const ACallback: INextCallCallback); override;
  public
    constructor Create(const ARunner: ISincronizacaoDadosFiscaisRunner);
  end;

  TNextCallFiscalSincDadosComandarAtualizacao = class(TNextCallFiscalSincDadosBase)
  protected
    function OperationId: string; override;
    function SilenciarSemAtualizacao: Boolean; override;
  end;

  TNextCallFiscalSincDadosResolverAtualizacao = class(TNextCallFiscalSincDadosBase)
  protected
    function OperationId: string; override;
    function SilenciarSemAtualizacao: Boolean; override;
  end;

implementation

uses
  System.SysUtils;

constructor TNextCallFiscalSincDadosBase.Create(
  const ARunner: ISincronizacaoDadosFiscaisRunner);
begin
  inherited Create;
  FRunner := ARunner;
end;

function TNextCallFiscalSincDadosBase.AcceptsVersion(
  const AVersion: Integer): Boolean;
begin
  Result := AVersion = 1;
end;

procedure TNextCallFiscalSincDadosBase.Run(const AParams: INextCallParams;
  const AReply: INextCallResponse; const ACallback: INextCallCallback);
begin
  try
    FRunner.Executar(SilenciarSemAtualizacao);
    AReply.SetSuccess(True);
  except
    on E: Exception do
      AReply.Fail(E.Message);
  end;
end;

function TNextCallFiscalSincDadosComandarAtualizacao.OperationId: string;
begin
  Result := NEXT_CALL_FISCAL_SINC_COMANDAR;
end;

function TNextCallFiscalSincDadosComandarAtualizacao.SilenciarSemAtualizacao: Boolean;
begin
  Result := False;
end;

function TNextCallFiscalSincDadosResolverAtualizacao.OperationId: string;
begin
  Result := NEXT_CALL_FISCAL_SINC_RESOLVER;
end;

function TNextCallFiscalSincDadosResolverAtualizacao.SilenciarSemAtualizacao: Boolean;
begin
  Result := True;
end;

end.