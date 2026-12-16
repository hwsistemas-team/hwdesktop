unit plugboleto.export;

interface

implementation

uses
  UseCaseCedente,
  UseCaseConta,
  UseCaseConvenio,
  UseCaseImprimirBoleto,
  UseCaseConsultaBoletoIntegrado,
  UseCaseEmitirBoletos,
  UseCaseDescartarBoletos,
  UseCaseUploadArquivoRetorno,
  UseCaseDownloadBoletoViaUrl,
  UseCaseGerarRemessa,
  UseCaseGerarRemessaAlteracao,
  UseCaseGerarRemessaBaixa,
  UseCaseCancelarBoleto;

function plugboleto_cedente(paramsList: WideString): Boolean; stdcall;
begin
  var useCase := TUseCaseCedente.Create(paramsList);
  try
    Result := useCase.Run;
  finally
    useCase.Free;
  end;
end;

function plugboleto_conta(paramsList: WideString; idconvenio: Integer): Boolean; stdcall;
begin
  var useCase := TUseCaseConta.Create(paramsList);
  try
    Result := useCase.Run(idconvenio);
  finally
    useCase.Free;
  end;
end;

function plugboleto_convenio(paramsList: WideString; idconvenio: Integer): Boolean; stdcall;
begin
  var useCase := TUseCaseConvenio.Create(paramsList);
  try
    Result := useCase.Run(idconvenio);
  finally
    useCase.Free;
  end;
end;

function plugboleto_consultar(paramsList: WideString; ids: array of Integer): Boolean; stdcall;
begin
  var useCase :=  TUseCaseConsultaBoletoIntegrado.Create(paramsList, False);
  try
    Result := useCase.Run(ids);
  finally
    useCase.Free;
  end;
end;

function plugboleto_emitir(paramsList: WideString; ids: array of Integer): Boolean; stdcall;
begin
  var useCase := TUseCaseEmitirBoletos.Create(paramsList);
  try
    Result := useCase.Run(ids);
  finally
    useCase.Free;
  end;
end;

function plugboleto_remessa(paramsList: WideString; ids: array of Integer; diretorio: WideString): Boolean; stdcall;
begin
  var useCase := TUseCaseGerarRemessa.Create(paramsList);
  try
    Result := useCase.Run(ids, diretorio);
  finally
    useCase.Free;
  end;
end;

function plugboleto_descartar(paramsList: WideString; ids: array of Integer): Boolean; stdcall;
begin
  var useCase := TUseCaseDescartarBoletos.Create(paramsList);
  try
    Result := useCase.Run(ids);
  finally
    useCase.Free;
  end;
end;

function plugboleto_imprimir(paramsList: WideString; ids: array of Integer): Boolean; stdcall;
begin
  var useCase := TUseCaseImprimirBoleto.Create(paramsList);
  try
    Result := useCase.Run(ids);
  finally
    useCase.Free;
  end;
end;

function plugboleto_download_via_url(paramsList: WideString; api_urlboleto: string): WideString; stdcall;
begin
  var useCase := TUseCaseDownloadBoletoViaUrl.Create(paramsList);
  try
    Result := useCase.Run(api_urlboleto);
  finally
    useCase.Free;
  end;
end;

function plugboleto_uploadretorno(paramsList: WideString; diretorioarquivo: WideString; idconvenio: Integer): Boolean; stdcall;
begin
  var useCase := TUseCaseUploadArquivoRetorno.Create(paramsList);
  try
    Result := useCase.Run(idconvenio, diretorioarquivo);
  finally
    useCase.Free;
  end;
end;

function plugboleto_remessa_alteracao(paramsList: WideString; ids: array of Integer; qtdediasaddvenc: Integer; datavenc: WideString; diretorio: WideString): Boolean; stdcall;
begin
  var useCase := TUseCaseGerarRemessaAlteracao.Create(paramsList);
  try
    Result := useCase.Run(ids, qtdediasaddvenc, datavenc, diretorio);
  finally
    useCase.Free;
  end;
end;

function plugboleto_remessa_baixa(paramsList: WideString; ids: array of Integer; diretorio: WideString): Boolean; stdcall;
begin
  var useCase := TUseCaseGerarRemessaBaixa.Create(paramsList);
  try
    Result := useCase.Run(ids, diretorio);
  finally
    useCase.Free;
  end;
end;

function plugboleto_alteracao_boleto(paramsList: WideString; ids: array of Integer; qtdediasaddvenc: Integer; datavenc: WideString; diretorio: WideString): Boolean; stdcall;
begin
  var useCase := TUseCaseGerarRemessaAlteracao.Create(paramsList);
  try
    Result := useCase.Run(ids, qtdediasaddvenc, datavenc, diretorio);
  finally
    useCase.Free;
  end;
end;

function plugboleto_cancelar_boleto(paramsList: WideString; ids: array of Integer; diretorio: WideString): Boolean; stdcall;
begin
  var useCase := TUseCaseCancelarBoleto.Create(paramsList);
  try
    Result := useCase.Run(ids, diretorio);
  finally
    useCase.Free;
  end;
end;

exports
  plugboleto_cedente,
  plugboleto_conta,
  plugboleto_convenio,
  plugboleto_imprimir,
  plugboleto_download_via_url,
  plugboleto_consultar,
  plugboleto_emitir,
  plugboleto_remessa,
  plugboleto_descartar,
  plugboleto_uploadretorno,
  plugboleto_remessa_alteracao,
  plugboleto_remessa_baixa,
  plugboleto_alteracao_boleto,
  plugboleto_cancelar_boleto;

end.

// *************************** readme
// ** PDF GhostScript para conversao
// url: https://www.devmedia.com.br/manipulando-pdf-com-ghostscript/34424
