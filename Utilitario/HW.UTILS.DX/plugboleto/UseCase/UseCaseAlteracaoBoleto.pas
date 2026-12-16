unit UseCaseAlteracaoBoleto;

interface

uses
  BaseUseCasePlugBoleto;

type

  TUseCaseAlteracaoBoleto = class(TUseCaseBasePlugBoleto)
  public
    function Run(ids: array of Integer; qtdediasaddvenc: Integer; datavenc: string; diretorio: string): Boolean;
    function retornaSeqRemessa(pNomeArquivo: string): Integer;
  end;

implementation

uses
  System.SysUtils,
  System.StrUtils,
  PlugBoletoRepo,
  ApiPlugBoleto,
  PlugBoletoModels,
  hw_utils,
  EncdDecd,
  config_sistema_class;

{ TUseCaseAlteracaoBoleto }

function TUseCaseAlteracaoBoleto.retornaSeqRemessa(
  pNomeArquivo: string): Integer;
begin
  var vNomeArquivo := pNomeArquivo.Trim();
  Result := 0;
  while (Pos('_', vNomeArquivo) > 0) do
  begin
    vNomeArquivo := Copy(vNomeArquivo, Pos('_', vNomeArquivo) + 1, Length(vNomeArquivo) - Pos('_', vNomeArquivo));
  end;

  if vNomeArquivo.Trim() <> '' then
    vNomeArquivo := Copy(vNomeArquivo, 1, Pos('.', vNomeArquivo) - 1);

  try
    Result := StrToInt(vNomeArquivo);
  except
    Result := 0;
  end;
end;

function TUseCaseAlteracaoBoleto.Run(ids: array of Integer;
  qtdediasaddvenc: Integer; datavenc, diretorio: string): Boolean;
var
  boletosDB: Conexao_OOP;
  GerarRemessaAlteracao: TGerarRemessaAlteracao;
  BoletosRemessaAlteracao: TArray<TBoletoRemessaAlteracao>;
  BoletoRemessaAlteracao: TBoletoRemessaAlteracao;
  vAtivarConfiguracoesRemessaGeral: string;
  vExtensaoArquivoRemessa: string;
  vNomeArquivoRemessa: string;
  I: Integer;
  AConf: TConfig_sistema_class;
  vOrigemArq: string;
  vDestinoArq: string;
  vMens: string;
  vDia, vMes, vAno: Word;
  DataHora: TDateTime;
  DataStr: string;
  Fmt: TFormatSettings;

  function apenasLetras(pTexto: string;
    CaseSensitive: Boolean = True): string;
  var
    I: Integer;
    TextoU, TextoL: string;
  begin
    Result := '';
    TextoU := UpperCase('ABCDEFGHIJKLMNOPQRSTUVXYWZ');
    TextoL := LowerCase('abcdefghijklmnopqrstuvxywz');

    for I := 1 to (Length(pTexto)) do
    begin
      if CaseSensitive then
      begin
        if (Pos(pTexto[I], TextoU) > 0) or (Pos(pTexto[I], TextoL) > 0) then
          Result := Result + pTexto[I];
      end
      else if Pos(UpperCase(pTexto[I]), TextoU) > 0 then
        Result := Result + pTexto[I];
    end;
  end;

begin
  Result := False;
  try
    diretorio := diretorio + 'REMESSA\';

    if Length(ids) = 0 then
      raise Exception.Create('Nenhum id de boleto informado para gerar remessa');

    InitUseCase();

    repo := TPlugBoletoRepoSingleton.GetInstance();
    api := TApiPlugBoletoSingleton.GetInstance();

    var conf := repo.GetConfigApi(CONF_API);

    if conf.empresaId <= 0 then
      raise Exception.Create('Configuração para boletos não encontrada no Cadastro de API');

    boletosDB := repo.GetBoletosRemessa(ids);
    if boletosDB.IsEmpty then
      raise Exception.Create('Nenhum boleto encontrado com os ids informados');

    var vCods := '';
    var vCodCobrebem := 0;
    var vBanco := '';

    if not boletosDB.IsEmpty then
    begin
      vCodCobrebem := boletosDB.fint('cod_cobrebem');
      vBanco       := boletosDB.fstr('banco');
    end;

    try
      Aconf               := TConfig_sistema_class.create;
      AConf.value1_b.Text := repo.retornaOutrosConf(vCodCobrebem);

      if Assigned(AConf) then
      begin
        vAtivarConfiguracoesRemessaGeral := AConf.ReadString('ConfRemessaGeral', 'Ativar Configuracoes (S ou N)', '');
        vExtensaoArquivoRemessa          := AConf.ReadString('ConfRemessaGeral', 'Extensao do arquivo de remessa', '');
        vNomeArquivoRemessa              := AConf.ReadString('ConfRemessaGeral', 'Nome do arquivo de remessa', '');

        if trim(vAtivarConfiguracoesRemessaGeral) <> 'S' then
        begin
          vExtensaoArquivoRemessa := 'REM';
          vNomeArquivoRemessa     := '';
        end;
      end
      else
      begin
        vAtivarConfiguracoesRemessaGeral := 'N';
        vExtensaoArquivoRemessa := 'REM';
        vNomeArquivoRemessa     := '';
      end;
    finally
      if Assigned(AConf) then
        FreeAndNil(AConf);
    end;

    boletosDB.First;
    while not boletosDB.Eof do
    begin
      if trim(boletosDB.fstr('nosso_numero_banco')) = '' then
        raise Exception
          .Create(Format('Boleto sem nosso número gerado' + sLineBreak + sLineBreak +
                         'Num Doc: %s'+ sLineBreak +
                         'Valor Doc: %f' + sLineBreak +
                         'Cliente: %s' + sLineBreak + sLineBreak +
                         'Não é possível gerar remessa de alteração',
                         [boletosDB.fstr('n_doc_bol'),
                          boletosDB.ffloat('vl_doc_bol'),
                          boletosDB.fstr('razao')]))
      else if vCodCobrebem <> boletosDB.fint('cod_cobrebem') then
        raise Exception
          .Create(Format('Boleto(s) informados de configurações diferentes' + sLineBreak + sLineBreak +
                         'Num Doc: %s'+ sLineBreak +
                         'Valor Doc: %f' + sLineBreak +
                         'Cliente: %s' + sLineBreak + sLineBreak +
                         'Nosso Número: %s' + sLineBreak + sLineBreak +
                         'Por favor selecionar boletos da mesma configuração antes de continuar',
                         [boletosDB.fstr('n_doc_bol'),
                          boletosDB.ffloat('vl_doc_bol'),
                          boletosDB.fstr('razao')]))
      else if boletosDB.fstr('remessa_enviada') = 'S' then
        raise Exception
          .Create(Format('Boleto com remessa enviada.' + sLineBreak + sLineBreak +
                         'Num Doc: %s'+ sLineBreak +
                         'Valor Doc: %f' + sLineBreak +
                         'Cliente: %s' + sLineBreak + sLineBreak +
                         'Nosso Número: %s' + sLineBreak + sLineBreak +
                         'Para cancelar boleto é necessário gerar remessa de baixa',
                         [boletosDB.fstr('n_doc_bol'),
                          boletosDB.ffloat('vl_doc_bol'),
                          boletosDB.fstr('razao')]))
      else if trim(boletosDB.fstr('data_remessa')) <> '' then
        raise Exception
          .Create(Format('Boleto com remessa enviada.' + sLineBreak + sLineBreak +
                         'Num Doc: %s'+ sLineBreak +
                         'Valor Doc: %f' + sLineBreak +
                         'Cliente: %s' + sLineBreak + sLineBreak +
                         'Nosso Número: %s' + sLineBreak + sLineBreak +
                         'Para cancelar boleto é necessário gerar remessa de baixa',
                         [boletosDB.fstr('n_doc_bol'),
                          boletosDB.ffloat('vl_doc_bol'),
                          boletosDB.fstr('razao')]))
      else if trim(boletosDB.fstr('via_ws')) <> 'S' then
        raise Exception
          .Create(Format('Boleto não foi gerado instantaneamente via web service' + sLineBreak + sLineBreak +
                         'Num Doc: %s'+ sLineBreak +
                         'Valor Doc: %f' + sLineBreak +
                         'Cliente: %s' + sLineBreak + sLineBreak +
                         'Nosso Número: %s' + sLineBreak + sLineBreak +
                         'Não é possível alterar, favor gerar remessa de alteração',
                         [boletosDB.fstr('n_doc_bol'),
                          boletosDB.ffloat('vl_doc_bol'),
                          boletosDB.fstr('razao')]))
      else if trim(boletosDB.fstr('api_situacao')) = 'LIQUIDADO' then
        raise Exception
          .Create(Format('Boleto já liquidado' + sLineBreak + sLineBreak +
                         'Num Doc: %s'+ sLineBreak +
                         'Valor Doc: %f' + sLineBreak +
                         'Cliente: %s' + sLineBreak + sLineBreak +
                         'Nosso Número: %s' + sLineBreak + sLineBreak +
                         'Por favor verificar antes de continuar',
                         [boletosDB.fstr('n_doc_bol'),
                          boletosDB.ffloat('vl_doc_bol'),
                          boletosDB.fstr('razao')]))
      else if trim(boletosDB.fstr('api_situacao')) = 'BAIXADO' then
        raise Exception
          .Create(Format('Boleto já baixado' + sLineBreak + sLineBreak +
                         'Num Doc: %s'+ sLineBreak +
                         'Valor Doc: %f' + sLineBreak +
                         'Cliente: %s' + sLineBreak + sLineBreak +
                         'Nosso Número: %s' + sLineBreak + sLineBreak +
                         'Por favor verificar antes de continuar',
                         [boletosDB.fstr('n_doc_bol'),
                          boletosDB.ffloat('vl_doc_bol'),
                          boletosDB.fstr('razao')]))
      else if trim(boletosDB.fstr('api_situacao')) <> 'REGISTRADO' then
        raise Exception
          .Create(Format('Boleto deve esta registrado para alterar dados' + sLineBreak + sLineBreak +
                         'Num Doc: %s'+ sLineBreak +
                         'Valor Doc: %f' + sLineBreak +
                         'Cliente: %s' + sLineBreak + sLineBreak +
                         'Nosso Número: %s' + sLineBreak + sLineBreak +
                         'Por favor verificar antes de continuar',
                         [boletosDB.fstr('n_doc_bol'),
                          boletosDB.ffloat('vl_doc_bol'),
                          boletosDB.fstr('razao')]));

      vCods := vCods + IfThen(trim(vCods) <> '', ',') + boletosDB.fstr('api_idintegracao');

      boletosDB.Next;
    end;

    if vCods = '' then
      raise Exception.Create('Nenhum boleto encontrado com os ids informados');

    var count := Length(ids);
    var boletos := api.GetBoleto(['limit=' + count.ToString, 'idintegracao=' + vCods]);

    if not Assigned(boletos) then
      raise Exception.Create('Consulta boletos sem resposta da API');

    if not boletos._status.Trim.Equals(STS_SUCESSO) then
      if not boletos._mensagem.IsEmpty then
        raise Exception.Create(boletos._mensagem)
      else
        raise Exception.Create('Nenhum boleto encontrado com os parametros informados');

    GerarRemessaAlteracao := TGerarRemessaAlteracao.Create;
    GerarRemessaAlteracao.Tipo := '0';

    SetLength(BoletosRemessaAlteracao, Length(boletos._dados));
    for I := 0 to Length(boletos._dados) - 1 do
    begin
      BoletoRemessaAlteracao := TBoletoRemessaAlteracao.Create;
      BoletoRemessaAlteracao.IdIntegracao := boletos._dados[I].idintegracao;

      if qtdediasaddvenc > 0 then
      begin
        Fmt := TFormatSettings.Create;
        Fmt.DateSeparator := '/';
        Fmt.TimeSeparator := ':';
        Fmt.ShortDateFormat := 'dd/mm/yyyy';
        Fmt.LongTimeFormat := 'hh:nn:ss';

        DataHora := StrToDateTime(boletos._dados[I].TituloDataVencimento, Fmt);
        DataHora := DataHora + qtdediasaddvenc;

        BoletoRemessaAlteracao.TituloDataVencimento := FormatDateTime('dd/mm/yyyy', DataHora);
      end
      else
        BoletoRemessaAlteracao.TituloDataVencimento := datavenc;

      BoletosRemessaAlteracao[I] := BoletoRemessaAlteracao;
    end;

    GerarRemessaAlteracao.Boletos := BoletosRemessaAlteracao;

    var _dados := api.PostRemessaAlteracao(GerarRemessaAlteracao);

    if not Assigned(_dados) then
      raise Exception.Create('Alteração sem resposta da API');

    if Assigned(_dados.erro) then
      if _dados.erro._status = 'erro' then
      begin
        if Assigned(_dados.erro._dados) then
        begin
          if Length(_dados.erro._dados) > 0 then
            ShowWarning(_dados.erro._dados[0]._campo + ' - ' + _dados.erro._dados[0]._erro);
        end;
        Exit;
      end;

    var _remessa := api.GetRemessaAlteracao(_dados.sucesso._dados.protocolo);

    if not Assigned(_remessa) then
      raise Exception.Create('Consultar alteração sem resposta da API');

    if _remessa._status = 'erro' then
      ShowWarning(_remessa._mensagem);

    if Assigned(_remessa._dados._sucesso) then
    begin
      if not repo.PostRemessaAlteracao(_remessa, GerarRemessaAlteracao, ids, vCodCobrebem, diretorio) then
        raise Exception.Create('Não foi possivel salvar alteração dos boletos retornados pela API. Consulte o log para mais detalhes');

      if _remessa._dados._sucesso[0].TransmissaoAutomatica then
        ShowAtencao('Alteração enviada ao banco')
      else
      begin
        vOrigemArq := diretorio + '\' + UpperCase(_remessa._dados._sucesso[0].Arquivo);

        var vSequenciaRem := retornaSeqRemessa(_remessa._dados._sucesso[0].Arquivo);

        var vTmp := vBanco + '_' + StrZero(vCodCobrebem, 3) + '_' + IntToStr(vSequenciaRem);

        if (trim(vAtivarConfiguracoesRemessaGeral) = 'S')
          and (UpperCase(trim(vExtensaoArquivoRemessa)) <> '')
          and (UpperCase(trim(vExtensaoArquivoRemessa)) <> 'REM') then
        begin
          vTmp := vTmp + '.' + apenasLetras(trim(vExtensaoArquivoRemessa));
        end
        else
        begin
          vTmp := vTmp + '.REM';
        end;

        if FileExists(vOrigemArq) then
        begin
          if (trim(vNomeArquivoRemessa) <> '')
            and (ContainsText(UpperCase(trim(vNomeArquivoRemessa)), 'MDD'))
            and (ContainsStr(UpperCase(trim(vNomeArquivoRemessa)), '.001')) then
          begin
            DecodeDate(Date, vAno, vMes, vDia);

            vTmp := UpperCase(trim(vNomeArquivoRemessa));

            if vMes <= 9 then
              vTmp := StringReplace(vTmp, 'M', IntToStr(vMes), [rfReplaceAll])
            else if vMes = 10 then
              vTmp := StringReplace(vTmp, 'M', 'O', [rfReplaceAll])
            else if vMes = 11 then
              vTmp := StringReplace(vTmp, 'M', 'N', [rfReplaceAll])
            else
              vTmp := StringReplace(vTmp, 'M', 'D', [rfReplaceAll]);

            vTmp := StringReplace(vTmp, 'DD.', StrZero(vDia, 2) + '.', [rfReplaceAll]);

            while FileExists(diretorio + '\' + vTmp) do
            begin
              var vTmp2 := Copy(vTmp, Pos('.', vTmp) + 1, 3);
              var vTmp3 := StrZero(StrToInt(Copy(vTmp, Pos('.', vTmp) + 1, 3)) + 1, 3);
              vTmp := StringReplace(vTmp, '.' + vTmp2, '.' + vTmp3, [rfReplaceAll]);
            end;
          end;

          vDestinoArq := diretorio + '\' + vTmp;

          RenameFile(vOrigemArq, vDestinoArq);

          if not FileExists(vDestinoArq) then
            raise Exception.Create('Não foi possivel renomear a remessa. De: ' + vOrigemArq + ' Para: ' + vDestinoArq);

          ShowAtencao('Arquivo de remessa criado. Na pasta: ' + sLineBreak +
            vDestinoArq);
        end;
      end;
    end;

    Result := True;
  except on E: Exception do
    begin
      Result := False;
      LastError := E.message;
      ShowAtencao('Erro ao alterar boleto' + sLineBreak + sLineBreak + E.Message);
    end;
  end;
end;

end.
