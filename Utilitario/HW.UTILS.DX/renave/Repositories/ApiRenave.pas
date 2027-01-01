unit ApiRenave;

interface

uses
  System.Net.URLClient,
  BaseApiRenave,
  BaseSingleton,
  ClienteAutenticadoModel,
  VeiculoZeroKmPendenteEntradaEstoqueModel,
  VeiculoEstoqueModel,
  VeiculoEstoqueEmplModel,
  VeiculoModel,
  SolicitacaoEntradaEstoqueZeroModel,
  SolicitacaoCancelamentoEntradaZeroKmModel,
  SolicitacaoSaidaEstoqueZeroModel,
  SolicitacaoCancelamentoSaidaZeroKmModel,
  SolicitacaoDevolucaoMontadoraZeroKmModel,
  SolicitacaoRejeicaoZeroKmModel,
  SolicitacaoEntradaConsignadoModel,
  SolicitacaoCancelamentoConsignadoModel,
  SolicitacaoEntradaEstoqueTerceiroEmplacadoModel,
  SolicitacaoSaidaEstoqueEmplacadoModel,
  SolicitacaoEntradaEstoqueProprioEmplacadoModel,
  SolicitacaoCancelamentoEntradaEmplacadoModel,
  SolicitacaoCancelamentoSaidaEmplacadoModel,
  MunicipioRenaveModel,
  PdfAtpvModel,
  TermoEntradaModel,
  TermoSaidaModel,
  Vcl.Forms;

type

  TApiRenave = class(TBaseApiRenave)
  public
    function GetClienteAutenticado(): TClienteAutenticadoModel;

    //Veiculos
    function GetVeiculoZeroKmPendenteEntradaEstoque(chassi: string = ''): TArray<TVeiculoZeroKmPendenteEntradaEstoqueModel>;
    function GetVeiculoEstoque(chassi: string = ''; estadoEstoque: string = ''; placa: string = ''): TArray<TVeiculoEstoqueModel>;
    function GetVeiculo(chassi: string = ''; placa: string = ''; renavam: string = ''): TArray<TVeiculoModel>;
    function GetMunicipiosRenave(nome: string = ''; uf: string = ''): TArray<TMunicipioRenaveModel>;
    function GetPdfAtpv(chassi: string): TPdfAtpvModel;

    function PostEntradaEstoqueZeroKm(payload: TSolicitacaoEntradaEstoqueZeroModel): TVeiculoEstoqueModel;
    function PostCancelamentoEntradaEstoqueZeroKm(payload: TSolicitacaoCancelamentoEntradaZeroKmModel): TVeiculoEstoqueModel;

    function PostSaidaEstoqueZeroKm(payload: TSolicitacaoSaidaEstoqueZeroModel): TVeiculoEstoqueModel;
    function PostCancelamentoSaidaEstoqueZeroKm(payload: TSolicitacaoCancelamentoSaidaZeroKmModel): TVeiculoEstoqueModel;

    function PostDevolucaoMontadoraVeiculoZeroKm(payload: TSolicitacaoDevolucaoMontadoraZeroKmModel): TVeiculoEstoqueModel;

    function PostRejeicaoZeroKm(payload: TSolicitacaoRejeicaoZeroKmModel): Boolean;
    function PostCancelamentoRejeicaoZeroKm(payload: TSolicitacaoCancelamentoRejeicaoZeroKmModel): Boolean;

    function PostConsignadoSolicitarEntrada(payload: TSolicitacaoEntradaConsignadoModel): TVeiculoEstoqueEmplModel;
    function PostConsignadoSolicitarCancelamento(payload: TSolicitacaoCancelamentoConsignadoModel): Boolean;

    function PostEntradaEstoqueEmplacadoTerc(payload: TSolicitacaoEntradaEstoqueTerceiroEmplacadoModel): TVeiculoEstoqueModel;
    function PostSaidaEstoqueEmplacado(payload: TSolicitacaoSaidaEstoqueEmplacadoModel): TVeiculoEstoqueModel;

    function PostCancelamentoEntradaEstoqueEmplacado(payload: TSolicitacaoCancelamentoEntradaEstoqueEmplacadoModel): TVeiculoEstoqueModel;
    function PostCancelamentoSaidaEstoqueEmplacado(payload: TSolicitacaoCancelamentoSaidaEstoqueEmplacadoModel): TVeiculoEstoqueModel;

    function PostEntradaEstoqueEmplacadoProp(payload: TSolicitacaoEntradaEstoqueProprioEmplacadoModel): TVeiculoEstoqueModel;

    function GetTermoEntradaEstoque(idestoque: Int64): TTermoEntradaEstoque;
    function GetTermoSaidaEstoque(idestoque: Int64): TTermoSaidaEstoque;

    function logsRenave(Atext: string; Afilename: string; Asingleline: Boolean = False; AtimeStart: TDateTime = 0): Boolean;
  end;

  TApiRenaveSingleton = TSingleton<TApiRenave>;

implementation

uses
  hw_utils,
  HW.Json,
  System.SysUtils,
  System.StrUtils,
  hw_win_utils;

{ TApiRenave }

function TApiRenave.GetClienteAutenticado: TClienteAutenticadoModel;
begin
  try
    Result := nil;

    logsRenave(Self.ClassName + '.GetClienteAutenticado - begin', 'renave');

    with GetT<TClienteAutenticadoModel>(TReq.New('cliente-autenticado')) do
    begin
      logsRenave(Self.ClassName + '.GetClienteAutenticado - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToObject<TClienteAutenticadoModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end;
    end;
  finally
    logsRenave(Self.ClassName + '.GetClienteAutenticado - end', 'renave');
  end;
end;

function TApiRenave.GetMunicipiosRenave(nome,
  uf: string): TArray<TMunicipioRenaveModel>;
begin
  try
    Result := [];

    uf := IfThen(not uf.IsEmpty, 'uf=' + uf);
    nome := IfThen(not nome.IsEmpty, 'nome=' + nome);

    logsRenave(Self.ClassName + '.GetMunicipiosRenave - begin (' + IfThen(uf.Trim <> '', uf + ' ') + nome + ')', 'renave');

    with Get(TReq.New('municipios', [], [uf, nome])) do
    begin
      logsRenave(Self.ClassName + '.GetMunicipiosRenave - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToArrayObject<TMunicipioRenaveModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.GetMunicipiosRenave - end', 'renave');
  end;
end;

function TApiRenave.GetPdfAtpv(chassi: string): TPdfAtpvModel;
begin
  try
    Result := nil;
    chassi := IfThen(not chassi.IsEmpty, 'chassi=' + chassi);

    logsRenave(Self.ClassName + '.GetPdfAtpv - begin (' +chassi + ')', 'renave');

    with Get(TReq.New('pdf-atpv', [], [chassi])) do
    begin
      logsRenave(Self.ClassName + '.GetPdfAtpv - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToObject<TPdfAtpvModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.GetPdfAtpv - end', 'renave');
  end;
end;

function TApiRenave.GetTermoEntradaEstoque(idestoque: Int64): TTermoEntradaEstoque;
begin
  try
    Result := nil;

    logsRenave(Self.ClassName + '.GetTermoEntradaEstoque - begin (' + '' + ')', 'renave');

    with Get(TReq.New('estoque/' + idestoque.ToString + '/termo-entrada-estoque')) do
    begin
      logsRenave(Self.ClassName + '.GetTermoEntradaEstoque - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToObject<TTermoEntradaEstoque>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.GetTermoEntradaEstoque - end', 'renave');
  end;
end;

function TApiRenave.GetTermoSaidaEstoque(idestoque: Int64): TTermoSaidaEstoque;
begin
  try
    Result := nil;

    logsRenave(Self.ClassName + '.GetTermoSaidaEstoque - begin (' + '' + ')', 'renave');

    with Get(TReq.New('estoque/' + idestoque.ToString + '/termo-saida-estoque')) do
    begin
      logsRenave(Self.ClassName + '.GetTermoSaidaEstoque - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToObject<TTermoSaidaEstoque>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.GetTermoSaidaEstoque - end', 'renave');
  end;
end;

function TApiRenave.GetVeiculo(chassi, placa,
  renavam: string): TArray<TVeiculoModel>;
begin
  try
    Result := [];

    chassi := IfThen(not chassi.IsEmpty, 'chassi=' + chassi);
    placa  := IfThen(not placa.IsEmpty, 'placa=' + placa);
    renavam := IfThen(not renavam.IsEmpty, 'renava=' + renavam);

    logsRenave(Self.ClassName + '.GetVeiculo - begin (' + IfThen(chassi.Trim <> '', chassi + ' ') + IfThen(placa.Trim <> '', placa + ' ') + renavam + ')', 'renave');

    with Get(TReq.New('veiculos', chassi + '?' + placa + '?' + renavam)) do
    begin
      logsRenave(Self.ClassName + '.GetVeiculo - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToArrayObject<TVeiculoModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.GetVeiculo - end', 'renave');
  end;
end;

function TApiRenave.GetVeiculoEstoque(chassi, estadoEstoque,
  placa: string): TArray<TVeiculoEstoqueModel>;
begin
  try
    Result := [];

    estadoEstoque := IfThen(not estadoEstoque.IsEmpty, 'estadoEstoque=' + estadoEstoque);
    chassi := IfThen(not chassi.IsEmpty, 'chassi=' + chassi);
    placa := IfThen(not placa.IsEmpty, 'placa=' + placa);

    logsRenave(Self.ClassName + '.GetVeiculoEstoque - begin (' + IfThen(estadoEstoque.Trim <> '', estadoEstoque + ' ')  + IfThen(chassi.Trim <> '', chassi + ' ') + placa + ')', 'renave');

    with GetT<TVeiculoEstoqueModel>(TReq.New('estoques', [], [chassi, estadoEstoque, placa])) do
    begin
      logsRenave(Self.ClassName + '.GetVeiculoEstoque - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToArrayObject<TVeiculoEstoqueModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.GetVeiculoEstoque - end', 'renave');
  end;
end;

function TApiRenave.GetVeiculoZeroKmPendenteEntradaEstoque(
  chassi: string): TArray<TVeiculoZeroKmPendenteEntradaEstoqueModel>;
begin
  try
    Result := [];

    chassi := IfThen(not chassi.IsEmpty, 'chassi=' + chassi);

    logsRenave(Self.ClassName + '.GetVeiculoZeroKmPendenteEntradaEstoque - begin (' + chassi + ')', 'renave');

    with Get(TReq.New('veiculos-zero-km-pendentes-entrada-estoque', chassi)) do
    begin
      logsRenave(Self.ClassName + '.GetVeiculoZeroKmPendenteEntradaEstoque - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToArrayObject<TVeiculoZeroKmPendenteEntradaEstoqueModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end;
    end;
  finally
    logsRenave(Self.ClassName + '.GetVeiculoZeroKmPendenteEntradaEstoque - end', 'renave');
  end;
end;

function TApiRenave.logsRenave(Atext, Afilename: string; Asingleline: Boolean;
  AtimeStart: TDateTime): Boolean;
var
  Afile: TextFile;
  Adir, Alogname, Atimestr: string;
  logrenave: string;
begin
  try
    logrenave := IniConf.ReadStr('Sistema', 'LogrenaveAPI');
  except
    logrenave := 'S';
  end;

  if IndexText(logrenave, ['S', 'D']) < 0 then
    Exit;

  try
    Atimestr := '';
    if AtimeStart > 0 then
    begin
      if (Now - AtimeStart) >= 1  then
      begin
        Atimestr := IntToStr(Trunc(Now - AtimeStart));
        AtimeStart := (Now - AtimeStart) - Trunc(Now - AtimeStart);
        Atimestr := Atimestr + ' dia(s) ' + FormatDateTime('hh:mm:ss', AtimeStart);
      end
      else
        Atimestr := FormatDateTime('hh:mm:ss', Now);
    end;

    Alogname := ExtractFileName(Afilename);
    if logrenave = 'S' then //Simplificado, Unico arquivo, com o nome da classe
      if Pos('.', Afilename) > 0 then
        System.Delete(Afilename, Pos('.', Afilename), Length(Afilename));

    Adir := ExtractFilePath(Application.ExeName) + 'logrenave\' +
            FormatDateTime('YYYY-MM-DD', Date) + '\';

    ForceDirectories(ExtractFilePath(Adir));

    Afilename := Adir + '\' + Afilename + '.log';

    AssignFile(Afile, Afilename);
    if FileExists(Afilename) then
      Append(Afile)
    else
      Rewrite(Afile);
    if not Asingleline then
    begin
      if Atimestr <> '' then
        Writeln(Afile, Format('/*[%s] {%s} (%s)*/', [FormatDateTime('YYYY-MM-DD hh:mm:ss', Now), Alogname, Atimestr]))
      else
        Writeln(Afile, Format('/*[%s] {%s}*/', [FormatDateTime('YYYY-MM-DD hh:mm:ss', Now), Alogname]));
      Writeln(Afile, Atext);
    end
    else if Atimestr <> '' then
      Writeln(Afile, Format('/*[%s] {%s} (%s)*/ %s', [FormatDateTime('YYYY-MM-DD hh:mm:ss', Now), Alogname, Atimestr, Atext]))
    else
      Writeln(Afile, Format('/*[%s] {%s}*/ %s', [FormatDateTime('YYYY-MM-DD hh:mm:ss', Now), Alogname, Atext]));
    CloseFile(Afile);

  except on E: Exception do
    begin
      Result := False;
    end;
  end;
end;

function TApiRenave.PostCancelamentoEntradaEstoqueZeroKm(
  payload: TSolicitacaoCancelamentoEntradaZeroKmModel): TVeiculoEstoqueModel;
begin
  try
    Result := nil;

    logsRenave(Self.ClassName + '.PostCancelamentoEntradaEstoqueZeroKm - begin', 'renave');

    logsRenave(Self.ClassName + '.PostCancelamentoEntradaEstoqueZeroKm - Request (' + TJsonHw.ToJsonString(payload) + ')', 'renave');

    with Call(TReq.New('cancelamentos-entrada-estoque-zero-km', '', TJsonHw.ToJsonString(payload)), rmPost) do
    begin
      logsRenave(Self.ClassName + '.PostCancelamentoEntradaEstoqueZeroKm - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToObject<TVeiculoEstoqueModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.PostCancelamentoEntradaEstoqueZeroKm - end', 'renave');
  end;
end;

function TApiRenave.PostCancelamentoRejeicaoZeroKm(
  payload: TSolicitacaoCancelamentoRejeicaoZeroKmModel): Boolean;
begin
  try
    Result := False;

    logsRenave(Self.ClassName + '.PostCancelamentoRejeicaoZeroKm - begin', 'renave');

    logsRenave(Self.ClassName + '.PostCancelamentoRejeicaoZeroKm - Request (' + TJsonHw.ToJsonString(payload) + ')', 'renave');

    with Call(TReq.New('cancelamentos-rejeicoes-veiculo-zero-km', '', TJsonHw.ToJsonString(payload)), rmPost) do
    begin
      logsRenave(Self.ClassName + '.PostCancelamentoRejeicaoZeroKm - Response ' + IfThen(isSuccess, 'True', 'False'), 'renave');

      if isSuccess then
        Result := isSuccess
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.PostCancelamentoRejeicaoZeroKm - end', 'renave');
  end;
end;

function TApiRenave.PostCancelamentoSaidaEstoqueZeroKm(
  payload: TSolicitacaoCancelamentoSaidaZeroKmModel): TVeiculoEstoqueModel;
begin
  try
    Result := nil;

    logsRenave(Self.ClassName + '.PostCancelamentoSaidaEstoqueZeroKm - begin', 'renave');

    logsRenave(Self.ClassName + '.PostCancelamentoSaidaEstoqueZeroKm - Request (' + TJsonHw.ToJsonString(payload) + ')', 'renave');

    with Call(TReq.New('cancelamentos-saida-estoque-zero-km', '', TJsonHw.ToJsonString(payload)), rmPost) do
    begin
      logsRenave(Self.ClassName + '.PostCancelamentoSaidaEstoqueZeroKm - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToObject<TVeiculoEstoqueModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.PostCancelamentoSaidaEstoqueZeroKm - end', 'renave');
  end;
end;

function TApiRenave.PostConsignadoSolicitarCancelamento(
  payload: TSolicitacaoCancelamentoConsignadoModel): Boolean;
begin
  try
    Result := False;

    logsRenave(Self.ClassName + '.PostConsignadoSolicitarCancelamento - begin', 'renave');

    logsRenave(Self.ClassName + '.PostConsignadoSolicitarCancelamento - Request (' + TJsonHw.ToJsonString(payload) + ')', 'renave');

    with Call(TReq.New('consignados/cancelamento', '', TJsonHw.ToJsonString(payload)), rmPost) do
    begin
      logsRenave(Self.ClassName + '.PostConsignadoSolicitarCancelamento - Response ' + IfThen(isSuccess, 'True', 'False'), 'renave');

      if isSuccess then
        Result := isSuccess
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.PostConsignadoSolicitarCancelamento - end', 'renave');
  end;
end;

function TApiRenave.PostConsignadoSolicitarEntrada(
  payload: TSolicitacaoEntradaConsignadoModel): TVeiculoEstoqueEmplModel;
begin
  try
    Result := nil;

    logsRenave(Self.ClassName + '.PostConsignadoSolicitarEntrada - begin', 'renave');

    logsRenave(Self.ClassName + '.PostConsignadoSolicitarEntrada - Request (' + TJsonHw.ToJsonString(payload) + ')', 'renave');

    with Call(TReq.New('consignados/solicitacao-entrada', '', TJsonHw.ToJsonString(payload)), rmPost) do
    begin
      logsRenave(Self.ClassName + '.PostConsignadoSolicitarEntrada - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToObject<TVeiculoEstoqueEmplModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.PostConsignadoSolicitarEntrada - end', 'renave');
  end;
end;

function TApiRenave.PostDevolucaoMontadoraVeiculoZeroKm(
  payload: TSolicitacaoDevolucaoMontadoraZeroKmModel): TVeiculoEstoqueModel;
begin
  try
    Result := nil;

    logsRenave(Self.ClassName + '.PostDevolucaoMontadoraVeiculoZeroKm - begin', 'renave');

    logsRenave(Self.ClassName + '.PostDevolucaoMontadoraVeiculoZeroKm - Request (' + TJsonHw.ToJsonString(payload) + ')', 'renave');

    with Call(TReq.New('devolucoes-montadora-veiculo-zero-km', '', TJsonHw.ToJsonString(payload)), rmPost) do
    begin
      logsRenave(Self.ClassName + '.PostDevolucaoMontadoraVeiculoZeroKm - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToObject<TVeiculoEstoqueModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.PostDevolucaoMontadoraVeiculoZeroKm - end', 'renave');
  end;
end;

function TApiRenave.PostEntradaEstoqueZeroKm(
  payload: TSolicitacaoEntradaEstoqueZeroModel): TVeiculoEstoqueModel;
begin
  try
    Result := nil;

    logsRenave(Self.ClassName + '.PostEntradaEstoqueZeroKm - begin', 'renave');

    logsRenave(Self.ClassName + '.PostEntradaEstoqueZeroKm - Request (' + TJsonHw.ToJsonString(payload) + ')', 'renave');

    with Call(TReq.New('entradas-estoque-zero-km', '', TJsonHw.ToJsonString(payload)), rmPost) do
    begin
      logsRenave(Self.ClassName + '.PostEntradaEstoqueZeroKm - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToObject<TVeiculoEstoqueModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.PostEntradaEstoqueZeroKm - end', 'renave');
  end;
end;

function TApiRenave.PostRejeicaoZeroKm(
  payload: TSolicitacaoRejeicaoZeroKmModel): Boolean;
begin
  try
    Result := False;

    logsRenave(Self.ClassName + '.PostRejeicaoZeroKm - begin', 'renave');

    logsRenave(Self.ClassName + '.PostRejeicaoZeroKm - Request (' + TJsonHw.ToJsonString(payload) + ')', 'renave');

    with Call(TReq.New('rejeicoes-zero-km', '', TJsonHw.ToJsonString(payload)), rmPost) do
    begin
      logsRenave(Self.ClassName + '.PostRejeicaoZeroKm - Response ' + IfThen(isSuccess, 'True', 'False'), 'renave');

      if isSuccess then
        Result := isSuccess
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.PostRejeicaoZeroKm - end', 'renave');
  end;
end;

function TApiRenave.PostSaidaEstoqueZeroKm(
  payload: TSolicitacaoSaidaEstoqueZeroModel): TVeiculoEstoqueModel;
begin
  try
    Result := nil;

    logsRenave(Self.ClassName + '.PostSaidaEstoqueZeroKm - begin', 'renave');

    logsRenave(Self.ClassName + '.PostSaidaEstoqueZeroKm - Request (' + TJsonHw.ToJsonString(payload) + ')', 'renave');

    with Call(TReq.New('saidas-estoque-veiculo-zero-km', '', TJsonHw.ToJsonString(payload)), rmPost) do
    begin
      logsRenave(Self.ClassName + '.PostSaidaEstoqueZeroKm - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToObject<TVeiculoEstoqueModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.PostSaidaEstoqueZeroKm - end', 'renave');
  end;
end;

function TApiRenave.PostEntradaEstoqueEmplacadoTerc(
  payload: TSolicitacaoEntradaEstoqueTerceiroEmplacadoModel): TVeiculoEstoqueModel;
begin
  try
    Result := nil;

    logsRenave(Self.ClassName + '.PostEntradaEstoqueEmplacadoTerc - begin', 'renave');

    logsRenave(Self.ClassName + '.PostEntradaEstoqueEmplacadoTerc - Request (' + TJsonHw.ToJsonString(payload) + ')', 'renave');

    with Call(TReq.New('solicitacoes-entrada-estoque', '', TJsonHw.ToJsonString(payload)), rmPost) do
    begin
      logsRenave(Self.ClassName + '.PostEntradaEstoqueEmplacadoTerc - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToObject<TVeiculoEstoqueModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.PostEntradaEstoqueEmplacadoTerc - end', 'renave');
  end;
end;

function TApiRenave.PostSaidaEstoqueEmplacado(
  payload: TSolicitacaoSaidaEstoqueEmplacadoModel): TVeiculoEstoqueModel;
begin
  try
    Result := nil;

    logsRenave(Self.ClassName + '.PostSaidaEstoqueEmplacado - begin', 'renave');

    logsRenave(Self.ClassName + '.PostSaidaEstoqueEmplacado - Request (' + TJsonHw.ToJsonString(payload) + ')', 'renave');

    with Call(TReq.New('solicitacoes-saida-estoque', '', TJsonHw.ToJsonString(payload)), rmPost) do
    begin
      logsRenave(Self.ClassName + '.PostSaidaEstoqueEmplacado - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToObject<TVeiculoEstoqueModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.PostSaidaEstoqueEmplacado - end', 'renave');
  end;
end;

function TApiRenave.PostEntradaEstoqueEmplacadoProp(
  payload: TSolicitacaoEntradaEstoqueProprioEmplacadoModel): TVeiculoEstoqueModel;
begin
  try
    Result := nil;

    logsRenave(Self.ClassName + '.PostEntradaEstoqueEmplacadoProp - begin', 'renave');

    logsRenave(Self.ClassName + '.PostEntradaEstoqueEmplacadoProp - Request (' + TJsonHw.ToJsonString(payload) + ')', 'renave');

    with Call(TReq.New('solicitacoes-entrada-estoque-veiculo-proprio', '', TJsonHw.ToJsonString(payload)), rmPost) do
    begin
      logsRenave(Self.ClassName + '.PostEntradaEstoqueEmplacadoProp - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToObject<TVeiculoEstoqueModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.PostEntradaEstoqueEmplacadoProp - end', 'renave');
  end;
end;

function TApiRenave.PostCancelamentoEntradaEstoqueEmplacado(
  payload: TSolicitacaoCancelamentoEntradaEstoqueEmplacadoModel): TVeiculoEstoqueModel;
begin
  try
    Result := nil;

    logsRenave(Self.ClassName + '.PostCancelamentoEntradaEstoqueEmplacado - begin', 'renave');

    logsRenave(Self.ClassName + '.PostCancelamentoEntradaEstoqueEmplacado - Request (' + TJsonHw.ToJsonString(payload) + ')', 'renave');

    with Call(TReq.New('solicitacoes-cancelamento-estoque', '', TJsonHw.ToJsonString(payload)), rmPost) do
    begin
      logsRenave(Self.ClassName + '.PostCancelamentoEntradaEstoqueEmplacado - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToObject<TVeiculoEstoqueModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.PostCancelamentoEntradaEstoqueEmplacado - end', 'renave');
  end;
end;

function TApiRenave.PostCancelamentoSaidaEstoqueEmplacado(
  payload: TSolicitacaoCancelamentoSaidaEstoqueEmplacadoModel): TVeiculoEstoqueModel;
begin
  try
    Result := nil;

    logsRenave(Self.ClassName + '.PostCancelamentoSaidaEstoqueEmplacado - begin', 'renave');

    logsRenave(Self.ClassName + '.PostCancelamentoSaidaEstoqueEmplacado - Request (' + TJsonHw.ToJsonString(payload) + ')', 'renave');

    with Call(TReq.New('solicitacoes-cancelamento-saida-estoque', '', TJsonHw.ToJsonString(payload)), rmPost) do
    begin
      logsRenave(Self.ClassName + '.PostCancelamentoSaidaEstoqueEmplacado - Response ' + data, 'renave');

      if isSuccess then
        Result := TJsonHw.ToObject<TVeiculoEstoqueModel>(data)
      else if code = 401 then
      begin
        var responseErro401 := TJsonHw.ToObject<TResponse401>(data);
        if Assigned(responseErro401) and (not responseErro401.message.IsEmpty) then
          responseErro401.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
      else
      begin
        var responseErro := TJsonHw.ToObject<TResponseError>(data);

        if Assigned(responseErro) and ((not responseErro.mensagemParaUsuarioFinal.IsEmpty) or (not responseErro.detalhe.IsEmpty)) then
          responseErro.RaiseError;

        raise Exception.Create(ERRO_DEFAULT);
      end
    end;
  finally
    logsRenave(Self.ClassName + '.PostCancelamentoSaidaEstoqueEmplacado - end', 'renave');
  end;
end;


end.
