ALTER TABLE BOLETAS ADD ENV_MENS_BOL CHAR(1);
ALTER TABLE BOLETAS ADD DATA_MENS_BOL TIMESTAMP;
ALTER TABLE BOLETAS ADD COD_US_MENS_BOL INTEGER;

|BLOCO|
create or alter procedure RETORNA_DATA_ENV_BOL (
    PN_SEQ_BOL integer,
    PCOD_EMPRESA integer)
returns (
    DATA_ENV_WHATSAPP timestamp,
    DATA_ENV_EMAIL timestamp,
    DATA_ENV_MENS timestamp)
as
begin
  /* Procedure Text */
  data_env_email    = null;
  data_env_whatsapp = null;
  data_env_mens     = null;

  select first 1 data_env from(
        select first 1 env_doc.data_env from env_doc
        where env_doc.num_doc = 'BOL_' || :pn_seq_bol
        and env_doc.cod_empresa = :pcod_empresa
        and env_doc.tipo_env = 'W'
        union
        select first 1 bol.data_whatsapp_bol from boletas bol
        where bol.n_seq_bol = :pn_seq_bol
        and bol.cod_empresa = :pcod_empresa
        order by 1 desc)
          into :data_env_whatsapp;

  select first 1 data_env from(
        select first 1 env_doc.data_env from env_doc
        where env_doc.num_doc = 'BOL_' || :pn_seq_bol
        and env_doc.cod_empresa = :pcod_empresa
        and env_doc.tipo_env = 'E'
        union
        select first 1 bol.data_email_bol from boletas bol
        where bol.n_seq_bol = :pn_seq_bol
        and bol.cod_empresa = :pcod_empresa
        order by 1 desc)
          into :data_env_email;

  select first 1 data_env from(
        select first 1 env_doc.data_env from env_doc
        where env_doc.num_doc = 'BOL_' || :pn_seq_bol
        and env_doc.cod_empresa = :pcod_empresa
        and env_doc.tipo_env = 'M'
        union
        select first 1 bol.data_email_bol from boletas bol
        where bol.n_seq_bol = :pn_seq_bol
        and bol.cod_empresa = :pcod_empresa
        order by 1 desc)
          into :data_env_mens;

  suspend;
end;
|/BLOCO|

ALTER TABLE CLIENTES ADD SINC_CONTATO CHAR(1);

ALTER TABLE COLABORADOR ADD SINC_CONTATO CHAR(1);

|BLOCO|
create or alter procedure SP_CONTATOS_CLIENTES (
    PCOD_CLIENTE integer,
    PCOD_EMPRESA integer,
    PORIGEM varchar(10))
returns (
    COD_CLIENTE integer,
    COD_EMPRESA integer,
    FONE varchar(14),
    CONTATO varchar(32),
    ID_TIPO integer,
    TIPO varchar(32),
    ID_CONTATO integer,
    ENV char(1))
as
declare variable VSQL varchar(10000);
declare variable VTEMP varchar(200);
begin
  /* Procedure Text */
  if (trim(coalesce(porigem, '')) <> 'CONTRATO') then
    vtemp = ' and ce.origem_env <> ''CONTRATO'' ';
  else
    vtemp = ' and ce.origem_env = ''CONTRATO'' ';

  vsql =
      '   select cl.cod_cliente, cl.cod_empresa,
          (select result from sonumeros(trim(cl.fone_celular))),
          trim(cl.contato),
          0, ''CELULAR'', 0, ''N'' from clientes cl
          where coalesce(cl.fone_celular, '''') <> ''''
          and cl.cod_cliente = ' || :pcod_cliente || '
          and cl.cod_empresa = ' || :pcod_empresa || '
          and (select count(*) from clientes_contato cc
               where cc.cod_cliente = cl.cod_cliente
               and cc.cod_empresa = cl.cod_empresa
               and trim(coalesce(cc.telefone, '''')) = (select result from sonumeros(trim(coalesce(cl.fone_celular, ''''))))) = 0
          union all
          select cl.cod_cliente, cl.cod_empresa,
          (select result from sonumeros(trim(cl.fone_cliente))),
          trim(cl.contato),
          0, ''FONE'', 0, ''N'' from clientes cl
          where coalesce(cl.fone_cliente, '''') <> ''''
          and cl.cod_cliente = ' || :pcod_cliente || '
          and cl.cod_empresa = ' || :pcod_empresa || '
          and (trim(coalesce(cl.fone_cliente, '''')) <> trim(coalesce(cl.fone_celular, '''')))
          and (select count(*) from clientes_contato cc
               where cc.cod_cliente = cl.cod_cliente
               and cc.cod_empresa = cl.cod_empresa
               and trim(coalesce(cc.telefone, '''')) = (select result from sonumeros(trim(coalesce(cl.fone_cliente, ''''))))) = 0
          union all
          select cl.cod_cliente, cl.cod_empresa,
          (select result from sonumeros(trim(cl.tel_res_cf))),
          trim(cl.contato),
          0, ''FONE RESIDENCIAL'', 0, ''N'' from clientes cl
          where coalesce(cl.tel_res_cf, '''') <> ''''
          and cl.cod_cliente = ' || :pcod_cliente || '
          and cl.cod_empresa = ' || :pcod_empresa || '
          and (trim(coalesce(cl.tel_res_cf, '''')) <> trim(coalesce(cl.fone_celular, '''')))
          and (trim(coalesce(cl.tel_res_cf, '''')) <> trim(coalesce(cl.fone_cliente, '''')))
          and (select count(*) from clientes_contato cc
               where cc.cod_cliente = cl.cod_cliente
               and cc.cod_empresa = cl.cod_empresa
               and trim(coalesce(cc.telefone, '''')) = (select result from sonumeros(trim(coalesce(cl.tel_res_cf, ''''))))) = 0
          union all
          select cl.cod_cliente, cl.cod_empresa,
          (select result from sonumeros(trim(cl.fax))),
          trim(cl.contato),
          0, ''FAX'', 0, ''N'' from clientes cl
          where coalesce(cl.fax, '''') <> ''''
          and cl.cod_cliente = ' || :pcod_cliente || '
          and cl.cod_empresa = ' || :pcod_empresa || '
          and (trim(coalesce(cl.fax, '''')) <> trim(coalesce(cl.fone_celular, '''')))
          and (trim(coalesce(cl.fax, '''')) <> trim(coalesce(cl.fone_cliente, '''')))
          and (trim(coalesce(cl.fax, '''')) <> trim(coalesce(cl.tel_res_cf, '''')))
          and (select count(*) from clientes_contato cc
               where cc.cod_cliente = cl.cod_cliente
               and cc.cod_empresa = cl.cod_empresa
               and trim(coalesce(cc.telefone, '''')) = (select result from sonumeros(trim(coalesce(cl.fax, ''''))))) = 0
          union all
          select cc.cod_cliente, cc.cod_empresa,
          (select result from sonumeros(trim(cc.telefone))),
          trim(cc.contato),
          cc.tipo_id, tp.tipo, cc.id,
          case when ((select count(*) from clientes_contato_env ce
                      where ce.cod_cliente = cc.cod_cliente
                      and ce.cod_empresa = cc.cod_empresa ' || :vtemp || '
                      and ce.id_contato = cc.id) > 0) then ''S'' else ''N'' end from clientes_contato cc
          inner join tipo_contato tp on tp.id = cc.tipo_id and tp.cod_empresa = cc.cod_empresa
          where coalesce(cc.telefone, '''') <> ''''
          and cc.cod_cliente = ' || :pcod_cliente || '
          and cc.cod_empresa = ' || :pcod_empresa;

  for execute statement
    vsql
      into :cod_cliente, :cod_empresa, :fone, :contato, :id_tipo, :tipo, :id_contato, :env do
  begin
    suspend;
  end
end;
|/BLOCO|

|BLOCO|
CREATE TABLE CONSULTAS_SQL (
    ID   VARCHAR(36) NOT NULL,
    SQL  BLOB SUB_TYPE 1 SEGMENT SIZE 4096 NOT NULL
);
|/BLOCO|

CMD:COMMIT|ALTER TABLE CONSULTAS_SQL ADD CONSTRAINT PK_CONSULTAS_SQL PRIMARY KEY (ID);

|BLOCO|
CREATE TABLE MSG_TIPO_TEMPLATE (
    ID           INTEGER NOT NULL,
    CATEGORIA    VARCHAR(50),
    VALOR_APROX  T_N_GERAL
);
|/BLOCO|

CMD:COMMIT|ALTER TABLE MSG_TIPO_TEMPLATE ADD CONSTRAINT PK_MSG_TIPO_TEMPLATE PRIMARY KEY (ID);

|BLOCO|
CREATE TABLE MSG_TEMPLATE (
    ID           			INTEGER NOT NULL,
    COD_EMPRESA  			INTEGER NOT NULL,
    ID_MSG_TIPO_TEMPLATE    INTEGER NOT NULL,
    TEMPLATE     			VARCHAR(50),
    STATUS       			VARCHAR(20),
    TEXTO        			BLOB SUB_TYPE 1 SEGMENT SIZE 80
);
|/BLOCO|

CMD:COMMIT|ALTER TABLE MSG_TEMPLATE ADD CONSTRAINT PK_MSG_TEMPLATE PRIMARY KEY (ID, COD_EMPRESA);

CMD:COMMIT|ALTER TABLE MSG_TEMPLATE ADD CONSTRAINT FK_MSG_TEMPLATE_TIPO_TEMPLATE FOREIGN KEY (ID_MSG_TIPO_TEMPLATE) REFERENCES MSG_TIPO_TEMPLATE(ID) ON DELETE CASCADE ON UPDATE CASCADE;

CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('CLI298', :COD_EMPRESA, 'BT REDEFINIR SENHA USUARIO', 10, 'FRMCADCLIENTE', 1, 'S', 'S', CURRENT_DATE);

CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('COL038', :COD_EMPRESA, 'BT ADICIONAR TIPO CONTATO VENDEDOR', 2, 'FRMCADCOLABORADOR', 1, 'N', 'S', CURRENT_DATE);
CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('COL039', :COD_EMPRESA, 'BT ALTERAR TIPO CONTATO VENDEDOR', 2, 'FRMCADCOLABORADOR', 1, 'N', 'S', CURRENT_DATE);
CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('COL040', :COD_EMPRESA, 'BT EXCLUIR TIPO CONTATO VENDEDOR', 3, 'FRMCADCOLABORADOR', 1, 'S', 'S', CURRENT_DATE);
CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('COL041', :COD_EMPRESA, 'BT ADICIONAR CONTATO POR APLICATIVO CLIENTE', 2, 'FRMCADCOLABORADOR', 1, 'N', 'S', CURRENT_DATE);
CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('COL042', :COD_EMPRESA, 'BT ALTERAR CONTATO POR APLICATIVO CLIENTE', 2, 'FRMCADCOLABORADOR', 1, 'N', 'S', CURRENT_DATE);
CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('COL043', :COD_EMPRESA, 'BT EXCLUIR CONTATO POR APLICATIVO CLIENTE', 3, 'FRMCADCOLABORADOR', 1, 'N', 'S', CURRENT_DATE);
CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('COL044', :COD_EMPRESA, 'BT SALVAR CONTATO POR APLICATIVO CLIENTE', 2, 'FRMCADCOLABORADOR', 1, 'N', 'S', CURRENT_DATE);

ALTER TABLE EMPRESA ADD SINC_HWCLOUD CHAR(1) DEFAULT 'N';
ALTER TABLE CLIENTES ADD SINC_HWCLOUD CHAR(1) DEFAULT 'N';
ALTER TABLE CLIENTES ADD SINC_SENHA_HWCLOUD CHAR(1) DEFAULT 'N';
ALTER TABLE COLABORADOR ADD SINC_HWCLOUD CHAR(1) DEFAULT 'N';
ALTER TABLE MSG_CONTATO ADD SINC_HWCLOUD CHAR(1) DEFAULT 'N';

|BLOCO|
CREATE OR ALTER PROCEDURE DEC_TO_HEX (
    DECIMAL_VAL BIGINT
)
RETURNS (
    HEX_VAL VARCHAR(16)
)
AS
DECLARE VARIABLE REMINDER INT;
DECLARE VARIABLE DIGITS CHAR(16);
BEGIN
    -- Mapeamento dos digitos hexadecimais (0-9, A-F)
    DIGITS = '0123456789ABCDEF';
    HEX_VAL = '';

    -- Caso especial para o numero zero
    IF (DECIMAL_VAL = 0) THEN
    BEGIN
        HEX_VAL = '0';
        SUSPEND;
        EXIT;
    END

    -- Loop de divisao sucessiva por 16
    WHILE (DECIMAL_VAL > 0) DO
    BEGIN
        REMINDER = MOD(DECIMAL_VAL, 16);
        HEX_VAL = SUBSTRING(DIGITS FROM REMINDER + 1 FOR 1) || HEX_VAL;
        DECIMAL_VAL = DECIMAL_VAL / 16;
    END

    SUSPEND;
END;
|/BLOCO|

ALTER TABLE PROMOCAO ADD PADRAO CHAR(1);

|BLOCO|CMD:INATIVO|
create or alter procedure ATUALIZAR_LISTA_PROMOCAO (
    COD_EMPRESA integer)
returns (
    RESULT varchar(10))
as
declare variable VDATA_INI timestamp;
declare variable VDATA_FIM timestamp;
declare variable VHORA_INI varchar(8);
declare variable VHORA_FIM varchar(8);
declare variable VORDEM integer;
declare variable VTIPO char(1);
declare variable VCODIGO integer;
declare variable VCOD_TPPRECO integer;
declare variable VDESCRICAO varchar(128);
declare variable VPROMOCAO integer;
declare variable VLOCALIDADE integer;
declare variable VSETOR integer;
declare variable VCIDADE integer;
declare variable VAVULSO integer;
declare variable VQUANTIDADE integer;
declare variable VINCORDEM integer;
begin
  /* Procedure Text */
  result = 'ERRO';

  for select promocao.cod_promocao, promocao.cod_tppreco,
      cast('2000-01-01 00:00:01' as timestamp) data_ini,
      cast('2099-12-31 23:59:59' as timestamp) data_fim,
      '00:00:01' hora_ini,
      '23:59:59' hora_fim from promocao
      where promocao.cod_promocao > 0 
	  and promocao.cod_empresa = :cod_empresa
      and promocao.data_ini is null
      and promocao.data_fim is null
      into :vpromocao, :vcod_tppreco, :vdata_ini, :vdata_fim, :vhora_ini, :vhora_fim do
  begin
    update promocao set
        promocao.data_ini = :vdata_ini,
        promocao.data_fim = :vdata_fim,
        promocao.hora_ini = :vhora_ini,
        promocao.hora_fim = :vhora_fim
    where promocao.cod_promocao = :vpromocao
    and promocao.cod_tppreco = :vcod_tppreco
    and promocao.cod_empresa = :cod_empresa;
  end

  for select promocao.cod_promocao, promocao.cod_tppreco,
      ((select result from strzero(extract(hour from promocao.data_ini), 2)) || ':' ||
       (select result from strzero(extract(minute from promocao.data_ini), 2)) || ':' ||
       (select result from strzero(extract(second from promocao.data_ini), 2))
      ) hora_ini,
      ((select result from strzero(extract(hour from promocao.data_fim), 2)) || ':' ||
       (select result from strzero(extract(minute from promocao.data_fim), 2)) || ':' ||
       (select result from strzero(extract(second from promocao.data_fim), 2))
      ) hora_fim from promocao
      where promocao.cod_empresa = :cod_empresa
	  and promocao.cod_promocao > 0
      and promocao.data_ini is not null
      and promocao.data_fim is not null
      and coalesce(promocao.hora_ini, '') = ''
      and coalesce(promocao.hora_fim, '') = ''
        into :vpromocao, :vcod_tppreco, :vhora_ini, :vhora_fim do
  begin
    update promocao set
        promocao.hora_ini = :vhora_ini,
        promocao.hora_fim = :vhora_fim
    where promocao.cod_promocao = :vpromocao
    and promocao.cod_tppreco = :vcod_tppreco
    and promocao.cod_empresa = :cod_empresa;
  end

  select count(*) from tipo_preco where cod_tppreco = 1 and cod_empresa = :cod_empresa into :vpromocao;
  if (coalesce(vpromocao, 0) <= 0) then
  begin
    insert into tipo_preco (cod_tppreco, cod_empresa, tipo, descr_tipo, recalc_preco, usar_debcred)
    values (1, :cod_empresa, 'P', 'PROMOCAO', NULL, NULL);
  end

  select count(*) from tipo_preco where cod_tppreco = 2 and cod_empresa = :cod_empresa into :vlocalidade;
  if (coalesce(vlocalidade, 0) <= 0) then
  begin
    insert into tipo_preco (cod_tppreco, cod_empresa, tipo, descr_tipo, recalc_preco, usar_debcred)
    values (2, :cod_empresa, 'T', 'LOCALIDADE', 'S', 'S');
  end

  select count(*) from tipo_preco where cod_tppreco = 3 and cod_empresa = :cod_empresa into :vsetor;
  if (coalesce(vsetor, 0) <= 0) then
  begin
    insert into tipo_preco (cod_tppreco, cod_empresa, tipo, descr_tipo, recalc_preco, usar_debcred)
    values (3, :cod_empresa, 'T', 'SETOR', 'S', 'S');
  end

  select count(*) from tipo_preco where cod_tppreco = 4 and cod_empresa = :cod_empresa into :vcidade;
  if (coalesce(vcidade, 0) <= 0) then
  begin
    insert into tipo_preco (cod_tppreco, cod_empresa, tipo, descr_tipo, recalc_preco, usar_debcred)
    values (4, :cod_empresa, 'T', 'CIDADE', 'S', 'S');
  end

  select count(*) from tipo_preco where cod_tppreco = 5 and cod_empresa = :cod_empresa into :vavulso;
  if (coalesce(vavulso, 0) <= 0) then
  begin
    insert into tipo_preco (cod_tppreco, cod_empresa, tipo, descr_tipo, recalc_preco, usar_debcred)
    values (5, :cod_empresa, 'T', 'AVULSO', NULL, NULL);
  end

  select count(*) from tipo_preco where cod_tppreco = 6 and cod_empresa = :cod_empresa into :vquantidade;
  if (coalesce(vquantidade, 0) <= 0) then
  begin
    insert into tipo_preco (cod_tppreco, cod_empresa, tipo, descr_tipo, recalc_preco, usar_debcred)
    values (6, :cod_empresa, 'Q', 'QUANTIDADE', 'N', 'S');
  end
  
  select count(*) from promocao where cod_promocao = 0 and cod_tppreco = 2 and cod_empresa = :cod_empresa into :vpromocao;
  
  if (coalesce(vpromocao, 0) <= 0) then
  begin
    insert into promocao (cod_promocao, cod_tppreco, cod_empresa, descr_promocao, ordem, ativo, recalc_preco, usar_debcred)
    values (0, 2, :cod_empresa, 'TABELA DE PRECO', 1, 1, 'N', 'S');
  end
  
  select count(*) from promocao where cod_promocao = 0 and cod_tppreco = 3 and cod_empresa = :cod_empresa into :vpromocao;
  
  if (coalesce(vpromocao, 0) <= 0) then
  begin
    insert into promocao (cod_promocao, cod_tppreco, cod_empresa, descr_promocao, ordem, ativo, recalc_preco, usar_debcred)
    values (0, 3, :cod_empresa, 'TABELA DE PRECO', 1, 1, 'N', 'S');
  end
  
  select count(*) from promocao where cod_promocao = 0 and cod_tppreco = 4 and cod_empresa = :cod_empresa into :vpromocao;
  
  if (coalesce(vpromocao, 0) <= 0) then
  begin
    insert into promocao (cod_promocao, cod_tppreco, cod_empresa, descr_promocao, ordem, ativo, recalc_preco, usar_debcred)
    values (0, 4, :cod_empresa, 'TABELA DE PRECO', 1, 1, 'N', 'S');
  end
  
  select count(*) from promocao where cod_promocao = 0 and cod_tppreco = 6 and cod_empresa = :cod_empresa into :vpromocao;
  
  if (coalesce(vpromocao, 0) <= 0) then
  begin
    insert into promocao (cod_promocao, cod_tppreco, cod_empresa, descr_promocao, ordem, ativo, recalc_preco, usar_debcred)
    values (0, 6, :cod_empresa, 'TABELA DE PRECO', 1, 1, 'N', 'S');
  end
  
  update promocao set ordem = 999 where ativo <> 1;
  
  select max(promocao.cod_promocao) from promocao where promocao.cod_empresa = :cod_empresa into :vpromocao;
  
  select valor from codigo where tabela = 'PROMOCAO' and cod_empresa = :cod_empresa into :vcodigo;
  
  if (coalesce(vpromocao, 0) > coalesce(vcodigo, 0)) then
    update codigo set valor = coalesce(:vpromocao, 0) where tabela = 'PROMOCAO' and cod_empresa = :cod_empresa;

  select count(*) from promocao where cod_promocao > 0 and cod_tppreco = 2 and cod_empresa = :cod_empresa and padrao = 'S' into :vlocalidade;
  if (coalesce(vlocalidade, 0) <= 0) then
  begin
    insert into promocao (cod_promocao, cod_tppreco, cod_empresa, descr_promocao, data_ini, data_fim, hora_ini, hora_fim, ordem, ativo, recalc_preco, usar_debcred, padrao)
    values ((select cod from incrementa_codigo (:cod_empresa, 'PROMOCAO')),
             2,
             :cod_empresa,
             'LOCALIDADE',
             '2000-01-01 00:00:01',
             '2099-12-31 23:59:59',
             '00:00:01',
             '23:59:59',
             0,
             88,
             coalesce((select coalesce(tipo_preco.recalc_preco, 'N') from tipo_preco
                       where tipo_preco.cod_tppreco = 2
                       and tipo_preco.cod_empresa = :cod_empresa), 'N'),
             'S',
			 'S');
  end

  select count(*) from promocao where cod_promocao > 0 and cod_tppreco = 3 and cod_empresa = :cod_empresa and padrao = 'S' into :vsetor;
  if (coalesce(vsetor, 0) <= 0) then
  begin
    insert into promocao (cod_promocao, cod_tppreco, cod_empresa, descr_promocao, data_ini, data_fim, hora_ini, hora_fim, ordem, ativo, recalc_preco, usar_debcred, padrao)
    values ((select cod from incrementa_codigo (:cod_empresa, 'PROMOCAO')),
             3,
             :cod_empresa,
             'SETOR',
             '2000-01-01 00:00:01',
             '2099-12-31 23:59:59',
             '00:00:01',
             '23:59:59',
             0,
             88,
             coalesce((select coalesce(tipo_preco.recalc_preco, 'N') from tipo_preco
                      where tipo_preco.cod_tppreco = 3
                      and tipo_preco.cod_empresa = :cod_empresa), 'N'),
             'S',
			 'S');
  end

  select count(*) from promocao where cod_promocao > 0 and cod_tppreco = 4 and cod_empresa = :cod_empresa and padrao = 'S' into :vcidade;
  if (coalesce(vcidade, 0) <= 0) then
  begin
    insert into promocao (cod_promocao, cod_tppreco, cod_empresa, descr_promocao, data_ini, data_fim, hora_ini, hora_fim, ordem, ativo, recalc_preco, usar_debcred, padrao)
    values ((select cod from incrementa_codigo (:cod_empresa, 'PROMOCAO')),
             4,
             :cod_empresa,
             'CIDADE',
             '2000-01-01 00:00:01',
             '2099-12-31 23:59:59',
             '00:00:01',
             '23:59:59',
             0,
             88,
             coalesce((select coalesce(tipo_preco.recalc_preco, 'N') from tipo_preco
                      where tipo_preco.cod_tppreco = 4
                      and tipo_preco.cod_empresa = :cod_empresa), 'N'),
             'S',
			 'S');
  end

  select count(*) from promocao where cod_promocao > 0 and cod_tppreco = 6 and cod_empresa = :cod_empresa and padrao = 'S' into :vquantidade;
  if (coalesce(vquantidade, 0) <= 0) then
  begin
    insert into promocao (cod_promocao, cod_tppreco, cod_empresa, descr_promocao, data_ini, data_fim, hora_ini, hora_fim, ordem, ativo, recalc_preco, usar_debcred, padrao)
    values ((select cod from incrementa_codigo (:cod_empresa, 'PROMOCAO')),
             6,
             :cod_empresa,
             'QUANTIDADE',
             '2000-01-01 00:00:01',
             '2099-12-31 23:59:59',
             '00:00:01',
             '23:59:59',
             0,
             88,
             coalesce((select coalesce(tipo_preco.recalc_preco, 'N') from tipo_preco
                      where tipo_preco.cod_tppreco = 6
                      and tipo_preco.cod_empresa = :cod_empresa), 'N'),
             'S',
			 'S');
  end
  
  vincordem = 0;
  for select (1000 + promocao.ordem) ordem, tipo_preco.tipo, promocao.cod_promocao, promocao.cod_tppreco, promocao.descr_promocao from promocao
      inner join tipo_preco on tipo_preco.cod_tppreco = promocao.cod_tppreco and tipo_preco.cod_empresa =  promocao.cod_empresa
      where promocao.cod_empresa = :cod_empresa and promocao.ativo in (1, 88) and tipo_preco.tipo = 'P' and promocao.cod_promocao > 0 
      union all
      select first 1 (2000 + promocao.ordem) ordem, tipo_preco.tipo, promocao.cod_promocao, promocao.cod_tppreco, promocao.descr_promocao from promocao
      inner join tipo_preco on tipo_preco.cod_tppreco = promocao.cod_tppreco and tipo_preco.cod_empresa =  promocao.cod_empresa
      where promocao.cod_empresa = :cod_empresa and promocao.ativo in (1, 88) and tipo_preco.tipo = 'T' and promocao.cod_promocao > 0 and promocao.descr_promocao = 'LOCALIDADE'
      union all
      select first 1 (3000 + promocao.ordem) ordem, tipo_preco.tipo, promocao.cod_promocao, promocao.cod_tppreco, promocao.descr_promocao from promocao
      inner join tipo_preco on tipo_preco.cod_tppreco = promocao.cod_tppreco and tipo_preco.cod_empresa =  promocao.cod_empresa
      where promocao.cod_empresa = :cod_empresa and promocao.ativo in (1, 88) and tipo_preco.tipo = 'T' and promocao.cod_promocao > 0 and promocao.descr_promocao = 'SETOR'
      union all
      select first 1 (4000 + promocao.ordem) ordem, tipo_preco.tipo, promocao.cod_promocao, promocao.cod_tppreco, promocao.descr_promocao from promocao
      inner join tipo_preco on tipo_preco.cod_tppreco = promocao.cod_tppreco and tipo_preco.cod_empresa =  promocao.cod_empresa
      where promocao.cod_empresa = :cod_empresa and promocao.ativo in (1, 88) and tipo_preco.tipo = 'T' and promocao.cod_promocao > 0 and promocao.descr_promocao = 'CIDADE'
      union all
      select (5000 + promocao.ordem) ordem, tipo_preco.tipo, promocao.cod_promocao, promocao.cod_tppreco, promocao.descr_promocao from promocao
      inner join tipo_preco on tipo_preco.cod_tppreco = promocao.cod_tppreco and tipo_preco.cod_empresa =  promocao.cod_empresa
      where promocao.cod_empresa = :cod_empresa and promocao.ativo in (1, 88) and tipo_preco.tipo = 'T' and promocao.cod_promocao > 0 and promocao.descr_promocao not in ('LOCALIDADE', 'SETOR', 'CIDADE')
      union all
      select first 1 (6000 + promocao.ordem) ordem, tipo_preco.tipo, promocao.cod_promocao, promocao.cod_tppreco, promocao.descr_promocao from promocao
      inner join tipo_preco on tipo_preco.cod_tppreco = promocao.cod_tppreco and tipo_preco.cod_empresa =  promocao.cod_empresa
      where promocao.cod_empresa = :cod_empresa and promocao.ativo in (1, 88) and tipo_preco.tipo = 'Q' and promocao.cod_promocao > 0 and promocao.descr_promocao = 'QUANTIDADE'
      order by 4, 1
        into :vordem, :vtipo, :vcodigo, :vcod_tppreco, :vdescricao do
  begin
     vincordem = vincordem + 1;
     update promocao set promocao.ordem = coalesce(:vincordem, 0)
     where promocao.cod_promocao = :vcodigo
     and promocao.cod_tppreco = :vcod_tppreco
     and promocao.cod_empresa = :cod_empresa;
  end

  result = 'OK';
  suspend;
end;
|/BLOCO|

CMD:INATIVO|execute procedure atualizar_lista_promocao (:COD_EMPRESA);

ALTER TABLE PROMOCAO_PRODUTO ADD QTDE T_D_QUANT;

ALTER TABLE FERIADO ADD TIPO_FERIADO VARCHAR(10);

|BLOCO|
CREATE TABLE JORNADA_TRABALHO (
	CODIGO		     		INTEGER NOT NULL,	
	COD_EMPRESA  			INTEGER NOT NULL,
	DESCRICAO      			VARCHAR(60),
    HORARIO_INI_PADRAO		VARCHAR(5),
	HORARIO_FIM_PADRAO		VARCHAR(5),
	DIAS_FOLGA_SEMANAIS     VARCHAR(20)
);
|/BLOCO|

CMD:COMMIT|ALTER TABLE JORNADA_TRABALHO ADD CONSTRAINT PK_JORNADA_TRABALHO PRIMARY KEY (CODIGO, COD_EMPRESA);

CMD:COMMIT|ALTER TABLE COLABORADOR ADD COD_JORNADA_TRABALHO INTEGER;

CMD:COMMIT|ALTER TABLE COLABORADOR ADD CONSTRAINT FK_COLABORADOR_JORNADA_TRABALHO FOREIGN KEY (COD_JORNADA_TRABALHO, COD_EMPRESA) REFERENCES JORNADA_TRABALHO (CODIGO, COD_EMPRESA);

|BLOCO|
CREATE TABLE CALEND_COLAB_EXC (
	CODIGO		     		INTEGER NOT NULL,	
	COD_EMPRESA  			INTEGER NOT NULL,
	COD_COLABORADOR      	INTEGER NOT NULL,
    DATA					TIMESTAMP NOT NULL,
	TRABALHAR        		CHAR(1) NOT NULL,
	MOTIVO					VARCHAR(60),
	HORA_INI     			VARCHAR(8),
	HORA_FIM				VARCHAR(8)
);
|/BLOCO|

CMD:COMMIT|ALTER TABLE CALEND_COLAB_EXC ADD CONSTRAINT PK_CALEND_COLAB_EXC PRIMARY KEY (CODIGO, COD_EMPRESA);

CMD:COMMIT|ALTER TABLE CALEND_COLAB_EXC ADD CONSTRAINT FK_CALEND_COLAB_EXC_COL FOREIGN KEY (COD_COLABORADOR, COD_EMPRESA) REFERENCES COLABORADOR(COD_VENDEDOR, COD_EMPRESA) ON DELETE CASCADE ON UPDATE CASCADE;

|BLOCO|
CREATE TABLE CALEND_ESCALA_SEMANAL (
	CODIGO		     		INTEGER NOT NULL,	
	COD_EMPRESA  			INTEGER NOT NULL,
	DESCRICAO				VARCHAR(60)
);
|/BLOCO|

CMD:COMMIT|ALTER TABLE CALEND_ESCALA_SEMANAL ADD CONSTRAINT PK_CALEND_ESCALA_SEMANAL PRIMARY KEY (CODIGO, COD_EMPRESA);

|BLOCO|
CREATE TABLE CALEND_ESCALA_SEMANAL_ITENS (
	CODIGO 					INTEGER NOT NULL,
	COD_EMPRESA  			INTEGER NOT NULL,
	DIA_SEMANA				INTEGER NOT NULL,
	HORA_INI     			VARCHAR(8),
	HORA_FIM				VARCHAR(8)
);
|/BLOCO|

CMD:COMMIT|ALTER TABLE CALEND_ESCALA_SEMANAL_ITENS ADD CONSTRAINT PK_CALEND_ESCALA_SEMANAL_ITENS PRIMARY KEY (CODIGO, COD_EMPRESA, DIA_SEMANA);

CMD:COMMIT|ALTER TABLE COLABORADOR ADD COD_ESCALA_SEMANAL INTEGER;

CMD:COMMIT|ALTER TABLE COLABORADOR ADD CONSTRAINT FK_COLABORADOR_CALEND_ESC_SEMA FOREIGN KEY (COD_ESCALA_SEMANAL, COD_EMPRESA) REFERENCES CALEND_ESCALA_SEMANAL (CODIGO, COD_EMPRESA);

update RDB$FIELDS set RDB$FIELD_LENGTH = 60, RDB$CHARACTER_LENGTH = 60 where RDB$FIELD_NAME = (select b.rdb$field_name from rdb$relation_fields a inner join rdb$fields b on a.rdb$field_source = b.rdb$field_name where a.rdb$relation_name = 'FERIADO' and a.rdb$field_name = 'DESCR_FERIADO');

update RDB$FIELDS set RDB$FIELD_LENGTH = 18, RDB$CHARACTER_LENGTH = 18 where RDB$FIELD_NAME = (select b.rdb$field_name from rdb$relation_fields a inner join rdb$fields b on a.rdb$field_source = b.rdb$field_name where a.rdb$relation_name = 'CONFIG_API' and a.rdb$field_name = 'AMBIENTE_API');

ALTER TABLE CONFIG_API ADD TIPO_OS VARCHAR(40);

ALTER TABLE CONFIG_API ADD CAMINHO_LOGO_EMP VARCHAR(256);
ALTER TABLE CONFIG_API ADD CAMINHO_FAVICON_EMP VARCHAR(256);

ALTER TABLE CONFIG_API ADD CAMINHO_LOGO_EMP_BASE64 BLOB SUB_TYPE 1 SEGMENT SIZE 80;
ALTER TABLE CONFIG_API ADD CAMINHO_FAVICON_EMP_BASE64 BLOB SUB_TYPE 1 SEGMENT SIZE 80; 

ALTER TABLE CONFIG_API ADD COR_PRIMARY VARCHAR(7);
ALTER TABLE CONFIG_API ADD COR_PRIMARY_CONTAINER VARCHAR(7);
ALTER TABLE CONFIG_API ADD COR_PRIMARY_FIXED VARCHAR(7);
ALTER TABLE CONFIG_API ADD COR_ON_PRIMARY VARCHAR(7);
ALTER TABLE CONFIG_API ADD COR_SECONDARY VARCHAR(7);
ALTER TABLE CONFIG_API ADD COR_SECONDARY_CONTAINER VARCHAR(7);
ALTER TABLE CONFIG_API ADD COR_TERTIARY VARCHAR(7);
ALTER TABLE CONFIG_API ADD COR_ERROR VARCHAR(7);
ALTER TABLE CONFIG_API ADD COR_BACKGROUND VARCHAR(7);
ALTER TABLE CONFIG_API ADD COR_SURFACE_LOWEST VARCHAR(7);
ALTER TABLE CONFIG_API ADD COR_SURFACE_LOW VARCHAR(7);

ALTER TABLE PROMOCAO ADD GUIDT CHAR(36);
ALTER TABLE LOCALIDADE ADD GUIDT CHAR(36);
ALTER TABLE SETOR ADD GUIDT CHAR(36);

CREATE UNIQUE INDEX PROMOCAO_GUID ON PROMOCAO (GUIDT);
CREATE UNIQUE INDEX LOCALIDADE_GUID ON LOCALIDADE (GUIDT);
CREATE UNIQUE INDEX SETOR_GUID ON SETOR (GUIDT);

|BLOCO|
CREATE OR ALTER TRIGGER PROMOCAO_BI_GUID FOR PROMOCAO
ACTIVE BEFORE INSERT POSITION 0
as
begin
  if (coalesce(new.GUIDT, '') = '') then
    new.GUIDT = (select GUID from SPDB_GUID);
end;
|/BLOCO|

|BLOCO|
CREATE OR ALTER TRIGGER LOCALIDADE_BI_GUID FOR LOCALIDADE
ACTIVE BEFORE INSERT POSITION 0
as
begin
  if (coalesce(new.GUIDT, '') = '') then
    new.GUIDT = (select GUID from SPDB_GUID);
end;
|/BLOCO|

|BLOCO|
CREATE OR ALTER TRIGGER SETOR_BI_GUID FOR SETOR
ACTIVE BEFORE INSERT POSITION 0
as
begin
  if (coalesce(new.GUIDT, '') = '') then
    new.GUIDT = (select GUID from SPDB_GUID);
end;
|/BLOCO|

CMD:INATIVO|UPDATE PROMOCAO SET PROMOCAO.GUIDT = (select GUID from SPDB_GUID) WHERE PROMOCAO.GUIDT IS NULL;

CMD:INATIVO|UPDATE LOCALIDADE SET LOCALIDADE.GUIDT = (select GUID from SPDB_GUID) WHERE LOCALIDADE.GUIDT IS NULL;

CMD:INATIVO|UPDATE SETOR SET SETOR.GUIDT = (select GUID from SPDB_GUID) WHERE SETOR.GUIDT IS NULL;

ALTER TABLE BANCOS_HOMOLOGADOS ADD QRCODE_PIX CHAR(1);
ALTER TABLE BANCOS_HOMOLOGADOS ADD VER_CERT_DIG CHAR(1);

UPDATE BANCOS_HOMOLOGADOS SET QRCODE_PIX = 'S' WHERE CODBANCO = '001' AND QRCODE_PIX IS NULL;
UPDATE BANCOS_HOMOLOGADOS SET QRCODE_PIX = 'S' WHERE CODBANCO = '033' AND QRCODE_PIX IS NULL;
UPDATE BANCOS_HOMOLOGADOS SET QRCODE_PIX = 'S' WHERE CODBANCO = '104' AND QRCODE_PIX IS NULL;
UPDATE BANCOS_HOMOLOGADOS SET QRCODE_PIX = 'S' WHERE CODBANCO = '341' AND QRCODE_PIX IS NULL;
UPDATE BANCOS_HOMOLOGADOS SET QRCODE_PIX = 'S' WHERE CODBANCO = '748' AND QRCODE_PIX IS NULL;
UPDATE BANCOS_HOMOLOGADOS SET QRCODE_PIX = 'S' WHERE CODBANCO = '756' AND QRCODE_PIX IS NULL;

UPDATE BANCOS_HOMOLOGADOS SET VER_CERT_DIG = 'S' WHERE CODBANCO = '033' AND VER_CERT_DIG IS NULL;
UPDATE BANCOS_HOMOLOGADOS SET VER_CERT_DIG = 'S' WHERE CODBANCO = '104' AND VER_CERT_DIG IS NULL;
UPDATE BANCOS_HOMOLOGADOS SET VER_CERT_DIG = 'S' WHERE CODBANCO = '341' AND VER_CERT_DIG IS NULL;
UPDATE BANCOS_HOMOLOGADOS SET VER_CERT_DIG = 'S' WHERE CODBANCO = '748' AND VER_CERT_DIG IS NULL;
UPDATE BANCOS_HOMOLOGADOS SET VER_CERT_DIG = 'S' WHERE CODBANCO = '756' AND VER_CERT_DIG IS NULL;

INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, SENHA_GERENTE, FORM, ATIVO, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('VND300', :COD_EMPRESA, 'GERAR ZIP NFS OS', 1, 'N', '.', 1, 'S', CURRENT_DATE);
INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, SENHA_GERENTE, FORM, ATIVO, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('VND301', :COD_EMPRESA, 'GERAR ZIP NF OS', 1, 'N', '.', 1, 'S', CURRENT_DATE);
INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, SENHA_GERENTE, FORM, ATIVO, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('VND302', :COD_EMPRESA, 'GERAR ZIP RECIBO LOCACAO OS', 1, 'N', '.', 1, 'S', CURRENT_DATE);
INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, SENHA_GERENTE, FORM, ATIVO, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('BOL042', :COD_EMPRESA, 'GERAR ZIP BOLETO', 1, 'N', '.', 1, 'S', CURRENT_DATE);

|BLOCO|
CREATE OR ALTER TRIGGER TI_PROMOCAO_PRODUTO FOR PROMOCAO
ACTIVE AFTER UPDATE POSITION 0
AS
begin
   /* Trigger text */
  if (substring(user from 1 for 4) = 'REPL') then
    exit;

   if ((old.data_ini <> new.data_ini) or (old.data_fim <> new.data_fim) or (old.hora_ini <> new.hora_ini) or (old.hora_fim <> new.hora_fim))then
   begin
    update promocao_produto set data_ini = new.data_ini, data_fim = new.data_fim, hora_ini = new.hora_ini, hora_fim = new.hora_fim
    where cod_promocao = old.cod_promocao and cod_tppreco = old.cod_tppreco and cod_empresa = old.cod_empresa;
   end
end;
|/BLOCO|

CMD:REPL|UPDATE PROMOCAO SET PROMOCAO.GUIDT = (select GUID from SPDB_GUID) WHERE PROMOCAO.GUIDT IS NULL;

CMD:REPL|UPDATE LOCALIDADE SET LOCALIDADE.GUIDT = (select GUID from SPDB_GUID) WHERE LOCALIDADE.GUIDT IS NULL;

CMD:REPL|UPDATE SETOR SET SETOR.GUIDT = (select GUID from SPDB_GUID) WHERE SETOR.GUIDT IS NULL;

CMD:INATIVO|execute procedure atualizar_lista_promocao (:COD_EMPRESA);

|BLOCO|
create or alter procedure ATUALIZAR_LISTA_PROMOCAO (
    COD_EMPRESA integer)
returns (
    RESULT varchar(10))
as
declare variable VDATA_INI timestamp;
declare variable VDATA_FIM timestamp;
declare variable VHORA_INI varchar(8);
declare variable VHORA_FIM varchar(8);
declare variable VORDEM integer;
declare variable VTIPO char(1);
declare variable VCODIGO integer;
declare variable VCOD_TPPRECO integer;
declare variable VDESCRICAO varchar(128);
declare variable VPROMOCAO integer;
declare variable VLOCALIDADE integer;
declare variable VSETOR integer;
declare variable VCIDADE integer;
declare variable VAVULSO integer;
declare variable VQUANTIDADE integer;
declare variable VINCORDEM integer;
begin
  /* Procedure Text */
  result = 'ERRO';

  for select promocao.cod_promocao, promocao.cod_tppreco,
      cast('2000-01-01 00:00:01' as timestamp) data_ini,
      cast('2099-12-31 23:59:59' as timestamp) data_fim,
      '00:00:01' hora_ini,
      '23:59:59' hora_fim from promocao
      where promocao.cod_promocao > 0 
	  and promocao.cod_empresa = :cod_empresa
      and promocao.data_ini is null
      and promocao.data_fim is null
      into :vpromocao, :vcod_tppreco, :vdata_ini, :vdata_fim, :vhora_ini, :vhora_fim do
  begin
    update promocao set
        promocao.data_ini = :vdata_ini,
        promocao.data_fim = :vdata_fim,
        promocao.hora_ini = :vhora_ini,
        promocao.hora_fim = :vhora_fim
    where promocao.cod_promocao = :vpromocao
    and promocao.cod_tppreco = :vcod_tppreco
    and promocao.cod_empresa = :cod_empresa;
  end

  for select promocao.cod_promocao, promocao.cod_tppreco,
      ((select result from strzero(extract(hour from promocao.data_ini), 2)) || ':' ||
       (select result from strzero(extract(minute from promocao.data_ini), 2)) || ':' ||
       (select result from strzero(extract(second from promocao.data_ini), 2))
      ) hora_ini,
      ((select result from strzero(extract(hour from promocao.data_fim), 2)) || ':' ||
       (select result from strzero(extract(minute from promocao.data_fim), 2)) || ':' ||
       (select result from strzero(extract(second from promocao.data_fim), 2))
      ) hora_fim from promocao
      where promocao.cod_empresa = :cod_empresa
	  and promocao.cod_promocao > 0
      and promocao.data_ini is not null
      and promocao.data_fim is not null
      and coalesce(promocao.hora_ini, '') = ''
      and coalesce(promocao.hora_fim, '') = ''
        into :vpromocao, :vcod_tppreco, :vhora_ini, :vhora_fim do
  begin
    update promocao set
        promocao.hora_ini = :vhora_ini,
        promocao.hora_fim = :vhora_fim
    where promocao.cod_promocao = :vpromocao
    and promocao.cod_tppreco = :vcod_tppreco
    and promocao.cod_empresa = :cod_empresa;
  end

  select count(*) from tipo_preco where cod_tppreco = 1 and cod_empresa = :cod_empresa into :vpromocao;
  if (coalesce(vpromocao, 0) <= 0) then
  begin
    insert into tipo_preco (cod_tppreco, cod_empresa, tipo, descr_tipo, recalc_preco, usar_debcred)
    values (1, :cod_empresa, 'P', 'PROMOCAO', NULL, NULL);
  end

  select count(*) from tipo_preco where cod_tppreco = 2 and cod_empresa = :cod_empresa into :vlocalidade;
  if (coalesce(vlocalidade, 0) <= 0) then
  begin
    insert into tipo_preco (cod_tppreco, cod_empresa, tipo, descr_tipo, recalc_preco, usar_debcred)
    values (2, :cod_empresa, 'T', 'LOCALIDADE', 'S', 'S');
  end

  select count(*) from tipo_preco where cod_tppreco = 3 and cod_empresa = :cod_empresa into :vsetor;
  if (coalesce(vsetor, 0) <= 0) then
  begin
    insert into tipo_preco (cod_tppreco, cod_empresa, tipo, descr_tipo, recalc_preco, usar_debcred)
    values (3, :cod_empresa, 'T', 'SETOR', 'S', 'S');
  end

  select count(*) from tipo_preco where cod_tppreco = 4 and cod_empresa = :cod_empresa into :vcidade;
  if (coalesce(vcidade, 0) <= 0) then
  begin
    insert into tipo_preco (cod_tppreco, cod_empresa, tipo, descr_tipo, recalc_preco, usar_debcred)
    values (4, :cod_empresa, 'T', 'CIDADE', 'S', 'S');
  end

  select count(*) from tipo_preco where cod_tppreco = 5 and cod_empresa = :cod_empresa into :vavulso;
  if (coalesce(vavulso, 0) <= 0) then
  begin
    insert into tipo_preco (cod_tppreco, cod_empresa, tipo, descr_tipo, recalc_preco, usar_debcred)
    values (5, :cod_empresa, 'T', 'AVULSO', NULL, NULL);
  end

  select count(*) from tipo_preco where cod_tppreco = 6 and cod_empresa = :cod_empresa into :vquantidade;
  if (coalesce(vquantidade, 0) <= 0) then
  begin
    insert into tipo_preco (cod_tppreco, cod_empresa, tipo, descr_tipo, recalc_preco, usar_debcred)
    values (6, :cod_empresa, 'Q', 'QUANTIDADE', 'N', 'S');
  end
  
  select count(*) from promocao where cod_promocao = 0 and cod_tppreco = 2 and cod_empresa = :cod_empresa into :vpromocao;
  
  if (coalesce(vpromocao, 0) <= 0) then
  begin
    insert into promocao (cod_promocao, cod_tppreco, cod_empresa, descr_promocao, ordem, ativo, recalc_preco, usar_debcred)
    values (0, 2, :cod_empresa, 'TABELA DE PRECO', 1, 1, 'N', 'S');
  end
  
  select count(*) from promocao where cod_promocao = 0 and cod_tppreco = 3 and cod_empresa = :cod_empresa into :vpromocao;
  
  if (coalesce(vpromocao, 0) <= 0) then
  begin
    insert into promocao (cod_promocao, cod_tppreco, cod_empresa, descr_promocao, ordem, ativo, recalc_preco, usar_debcred)
    values (0, 3, :cod_empresa, 'TABELA DE PRECO', 1, 1, 'N', 'S');
  end
  
  select count(*) from promocao where cod_promocao = 0 and cod_tppreco = 4 and cod_empresa = :cod_empresa into :vpromocao;
  
  if (coalesce(vpromocao, 0) <= 0) then
  begin
    insert into promocao (cod_promocao, cod_tppreco, cod_empresa, descr_promocao, ordem, ativo, recalc_preco, usar_debcred)
    values (0, 4, :cod_empresa, 'TABELA DE PRECO', 1, 1, 'N', 'S');
  end
  
  select count(*) from promocao where cod_promocao = 0 and cod_tppreco = 6 and cod_empresa = :cod_empresa into :vpromocao;
  
  if (coalesce(vpromocao, 0) <= 0) then
  begin
    insert into promocao (cod_promocao, cod_tppreco, cod_empresa, descr_promocao, ordem, ativo, recalc_preco, usar_debcred)
    values (0, 6, :cod_empresa, 'TABELA DE PRECO', 1, 1, 'N', 'S');
  end
  
  update promocao set ordem = 999 where ativo <> 1;
  
  select max(promocao.cod_promocao) from promocao where promocao.cod_empresa = :cod_empresa into :vpromocao;
  
  select valor from codigo where tabela = 'PROMOCAO' and cod_empresa = :cod_empresa into :vcodigo;
  
  if (coalesce(vpromocao, 0) > coalesce(vcodigo, 0)) then
    update codigo set valor = coalesce(:vpromocao, 0) where tabela = 'PROMOCAO' and cod_empresa = :cod_empresa;

  select count(*) from promocao where cod_promocao > 0 and cod_tppreco = 2 and cod_empresa = :cod_empresa and padrao = 'S' into :vlocalidade;
  if (coalesce(vlocalidade, 0) <= 0) then
  begin
    insert into promocao (cod_promocao, cod_tppreco, cod_empresa, descr_promocao, data_ini, data_fim, hora_ini, hora_fim, ordem, ativo, recalc_preco, usar_debcred, padrao)
    values ((select cod from incrementa_codigo (:cod_empresa, 'PROMOCAO')),
             2,
             :cod_empresa,
             'LOCALIDADE',
             '2000-01-01 00:00:01',
             '2099-12-31 23:59:59',
             '00:00:01',
             '23:59:59',
             0,
             88,
             coalesce((select coalesce(tipo_preco.recalc_preco, 'N') from tipo_preco
                       where tipo_preco.cod_tppreco = 2
                       and tipo_preco.cod_empresa = :cod_empresa), 'N'),
             'S',
			 'S');
  end

  select count(*) from promocao where cod_promocao > 0 and cod_tppreco = 3 and cod_empresa = :cod_empresa and padrao = 'S' into :vsetor;
  if (coalesce(vsetor, 0) <= 0) then
  begin
    insert into promocao (cod_promocao, cod_tppreco, cod_empresa, descr_promocao, data_ini, data_fim, hora_ini, hora_fim, ordem, ativo, recalc_preco, usar_debcred, padrao)
    values ((select cod from incrementa_codigo (:cod_empresa, 'PROMOCAO')),
             3,
             :cod_empresa,
             'SETOR',
             '2000-01-01 00:00:01',
             '2099-12-31 23:59:59',
             '00:00:01',
             '23:59:59',
             0,
             88,
             coalesce((select coalesce(tipo_preco.recalc_preco, 'N') from tipo_preco
                      where tipo_preco.cod_tppreco = 3
                      and tipo_preco.cod_empresa = :cod_empresa), 'N'),
             'S',
			 'S');
  end

  select count(*) from promocao where cod_promocao > 0 and cod_tppreco = 4 and cod_empresa = :cod_empresa and padrao = 'S' into :vcidade;
  if (coalesce(vcidade, 0) <= 0) then
  begin
    insert into promocao (cod_promocao, cod_tppreco, cod_empresa, descr_promocao, data_ini, data_fim, hora_ini, hora_fim, ordem, ativo, recalc_preco, usar_debcred, padrao)
    values ((select cod from incrementa_codigo (:cod_empresa, 'PROMOCAO')),
             4,
             :cod_empresa,
             'CIDADE',
             '2000-01-01 00:00:01',
             '2099-12-31 23:59:59',
             '00:00:01',
             '23:59:59',
             0,
             88,
             coalesce((select coalesce(tipo_preco.recalc_preco, 'N') from tipo_preco
                      where tipo_preco.cod_tppreco = 4
                      and tipo_preco.cod_empresa = :cod_empresa), 'N'),
             'S',
			 'S');
  end

  select count(*) from promocao where cod_promocao > 0 and cod_tppreco = 6 and cod_empresa = :cod_empresa and padrao = 'S' into :vquantidade;
  if (coalesce(vquantidade, 0) <= 0) then
  begin
    insert into promocao (cod_promocao, cod_tppreco, cod_empresa, descr_promocao, data_ini, data_fim, hora_ini, hora_fim, ordem, ativo, recalc_preco, usar_debcred, padrao)
    values ((select cod from incrementa_codigo (:cod_empresa, 'PROMOCAO')),
             6,
             :cod_empresa,
             'QUANTIDADE',
             '2000-01-01 00:00:01',
             '2099-12-31 23:59:59',
             '00:00:01',
             '23:59:59',
             0,
             88,
             coalesce((select coalesce(tipo_preco.recalc_preco, 'N') from tipo_preco
                      where tipo_preco.cod_tppreco = 6
                      and tipo_preco.cod_empresa = :cod_empresa), 'N'),
             'S',
			 'S');
  end
  
  vincordem = 0;
  for select (1000 + promocao.ordem) ordem, tipo_preco.tipo, promocao.cod_promocao, promocao.cod_tppreco, promocao.descr_promocao from promocao
      inner join tipo_preco on tipo_preco.cod_tppreco = promocao.cod_tppreco and tipo_preco.cod_empresa =  promocao.cod_empresa
      where promocao.cod_empresa = :cod_empresa and promocao.ativo in (1, 88) and tipo_preco.tipo = 'P' and promocao.cod_promocao > 0 
      union all
      select first 1 (2000 + promocao.ordem) ordem, tipo_preco.tipo, promocao.cod_promocao, promocao.cod_tppreco, promocao.descr_promocao from promocao
      inner join tipo_preco on tipo_preco.cod_tppreco = promocao.cod_tppreco and tipo_preco.cod_empresa =  promocao.cod_empresa
      where promocao.cod_empresa = :cod_empresa and promocao.ativo in (1, 88) and tipo_preco.tipo = 'T' and promocao.cod_promocao > 0 and promocao.descr_promocao = 'LOCALIDADE'
      union all
      select first 1 (3000 + promocao.ordem) ordem, tipo_preco.tipo, promocao.cod_promocao, promocao.cod_tppreco, promocao.descr_promocao from promocao
      inner join tipo_preco on tipo_preco.cod_tppreco = promocao.cod_tppreco and tipo_preco.cod_empresa =  promocao.cod_empresa
      where promocao.cod_empresa = :cod_empresa and promocao.ativo in (1, 88) and tipo_preco.tipo = 'T' and promocao.cod_promocao > 0 and promocao.descr_promocao = 'SETOR'
      union all
      select first 1 (4000 + promocao.ordem) ordem, tipo_preco.tipo, promocao.cod_promocao, promocao.cod_tppreco, promocao.descr_promocao from promocao
      inner join tipo_preco on tipo_preco.cod_tppreco = promocao.cod_tppreco and tipo_preco.cod_empresa =  promocao.cod_empresa
      where promocao.cod_empresa = :cod_empresa and promocao.ativo in (1, 88) and tipo_preco.tipo = 'T' and promocao.cod_promocao > 0 and promocao.descr_promocao = 'CIDADE'
      union all
      select (5000 + promocao.ordem) ordem, tipo_preco.tipo, promocao.cod_promocao, promocao.cod_tppreco, promocao.descr_promocao from promocao
      inner join tipo_preco on tipo_preco.cod_tppreco = promocao.cod_tppreco and tipo_preco.cod_empresa =  promocao.cod_empresa
      where promocao.cod_empresa = :cod_empresa and promocao.ativo in (1, 88) and tipo_preco.tipo = 'T' and promocao.cod_promocao > 0 and promocao.descr_promocao not in ('LOCALIDADE', 'SETOR', 'CIDADE')
      union all
      select first 1 (6000 + promocao.ordem) ordem, tipo_preco.tipo, promocao.cod_promocao, promocao.cod_tppreco, promocao.descr_promocao from promocao
      inner join tipo_preco on tipo_preco.cod_tppreco = promocao.cod_tppreco and tipo_preco.cod_empresa =  promocao.cod_empresa
      where promocao.cod_empresa = :cod_empresa and promocao.ativo in (1, 88) and tipo_preco.tipo = 'Q' and promocao.cod_promocao > 0 and promocao.descr_promocao = 'QUANTIDADE'
      order by 4, 1
        into :vordem, :vtipo, :vcodigo, :vcod_tppreco, :vdescricao do
  begin
     vincordem = vincordem + 1;
     update promocao set promocao.ordem = coalesce(:vincordem, 0)
     where promocao.cod_promocao = :vcodigo
     and promocao.cod_tppreco = :vcod_tppreco
     and promocao.cod_empresa = :cod_empresa;
  end

  result = 'OK';
  suspend;
end;
|/BLOCO|

CMD:REPL|execute procedure atualizar_lista_promocao (:COD_EMPRESA);

CMD:INATIVO|ALTER TABLE KITS_PROD ADD GUIDT CHAR(36);

CMD:INATIVO|CREATE UNIQUE INDEX KITS_PROD_GUID ON KITS_PROD (GUIDT);

|BLOCO|CMD:INATIVO|
CREATE OR ALTER TRIGGER KITS_PROD_BI_GUID FOR KITS_PROD
ACTIVE BEFORE INSERT POSITION 0
as
begin
  if (coalesce(new.GUIDT, '') = '') then
    new.GUIDT = (select GUID from SPDB_GUID);
end;
|/BLOCO|

CMD:INATIVO|UPDATE KITS_PROD SET KITS_PROD.GUIDT = (select GUID from SPDB_GUID) WHERE KITS_PROD.GUIDT IS NULL;

ALTER TABLE CONFIG_API ADD DRIVE_TYPE VARCHAR(50);
ALTER TABLE CONFIG_API ADD DRIVE_CHECK_MODIF CHAR(1);
ALTER TABLE CONFIG_API ADD UTIL_AGENTIC_RAG CHAR(1);
ALTER TABLE CONFIG_API ADD PASTA_PADRAO_DRIVE VARCHAR(50);
ALTER TABLE CONFIG_API ADD DRIVE_CREDENTIALS BLOB SUB_TYPE 1 SEGMENT SIZE 80;
                           
|BLOCO|
CREATE TABLE PROMOCAO_ORDEM_HC (
    COD_PROMOCAO  INTEGER NOT NULL,
    COD_EMPRESA   INTEGER NOT NULL,
    ORDEM         INTEGER,
    ATUAL         CHAR(1)
);
|/BLOCO|

ALTER TABLE PROMOCAO_ORDEM_HC ADD CONSTRAINT PK_PROMOCAO_ORDEM_HC PRIMARY KEY (COD_PROMOCAO, COD_EMPRESA);

|BLOCO|
CREATE OR ALTER TRIGGER TR_PROMOCAO_ORDEM_CA FOR PROMOCAO_ORDEM_CA
ACTIVE BEFORE INSERT OR UPDATE POSITION 0
AS
 DECLARE VARIABLE VCODIGO INTEGER;
begin
  IF (SUBSTRING(USER FROM 1 FOR 4) = 'REPL') THEN
    exit;

  if (new.ordem is not null) then
    exit;

  select COD from INCREMENTA_CODIGO(new.cod_empresa, 'PROMOCAO_ORDEM_CA') into :vcodigo;
  new.ordem = :vcodigo;
end;
|/BLOCO|

|BLOCO|
CREATE OR ALTER TRIGGER TR_PROMOCAO_ORDEM_HC FOR PROMOCAO_ORDEM_HC
ACTIVE BEFORE INSERT OR UPDATE POSITION 0
AS
 DECLARE VARIABLE VCODIGO INTEGER;
begin
  IF (SUBSTRING(USER FROM 1 FOR 4) = 'REPL') THEN
    exit;

  if (new.ordem is not null) then
    exit;

  select COD from INCREMENTA_CODIGO(new.cod_empresa, 'PROMOCAO_ORDEM_HC') into :vcodigo;
  new.ordem = :vcodigo;
end;
|/BLOCO|

|BLOCO|
CREATE TABLE COLLECTIONS_RAG_HC (
    COD_EMPRESA       INTEGER NOT NULL,
	COLLECTION_RAG    VARCHAR(50) NOT NULL
);
|/BLOCO|

ALTER TABLE COLLECTIONS_RAG_HC ADD CONSTRAINT PK_COLLECTIONS_RAG_HC PRIMARY KEY (COD_EMPRESA, COLLECTION_RAG);

ALTER TABLE PROMOCAO_ORDEM_HC ADD TAB_CE CHAR(1);
ALTER TABLE PROMOCAO_ORDEM_HC ADD TAB_CI CHAR(1);

ALTER TABLE PRODUTOS ADD SINC_HW_CLOUD CHAR(1);
ALTER TABLE KITS_PROD ADD SINC_HW_CLOUD CHAR(1);
ALTER TABLE TIPO_SERVICO ADD SINC_HW_CLOUD CHAR(1);

INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('BAS560', :COD_EMPRESA, 'ALTERAR DADOS TIPO DE SERVICO EM LOTE', 5, 'FRMCADTIPOSERV', 1, 'N', 'S', CURRENT_DATE);
INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('BAS561', :COD_EMPRESA, 'SALVAR DADOS TIPO DE SERVICO EM LOTE', 5, 'FRMCADTIPOSERV', 1, 'S', 'S', CURRENT_DATE);
INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('BAS562', :COD_EMPRESA, 'SINCRONIZAR TIPO DE SERVICO EM LOTE', 5, 'FRMCADTIPOSERV', 1, 'S', 'S', CURRENT_DATE);

INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('PRO460', :COD_EMPRESA, 'ALTERAR DADOS KITS DE PRODUTOS EM LOTE', 5, 'FRMCADKITS', 1, 'N', 'S', CURRENT_DATE);
INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('PRO461', :COD_EMPRESA, 'SALVAR DADOS KITS DE PRODUTOS EM LOTE', 5, 'FRMCADKITS', 1, 'S', 'S', CURRENT_DATE);
INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('PRO462', :COD_EMPRESA, 'SINCRONIZAR KITS DE PRODUTOS EM LOTE', 5, 'FRMCADKITS', 1, 'S', 'S', CURRENT_DATE);

ALTER TABLE KITS_PROD ADD DATA_CAD_KIT TIMESTAMP;
ALTER TABLE KITS_PROD ADD DATA_MOD_KIT TIMESTAMP;

INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('PRO463', :COD_EMPRESA, 'SINCRONIZAR GRADE EM LOTE', 5, 'FRMCADGRADE', 1, 'S', 'S', CURRENT_DATE);

ALTER TABLE GRADE ADD DATA_CAD_GR TIMESTAMP;
ALTER TABLE GRADE ADD DATA_MOD_GR TIMESTAMP;

|BLOCO|
create or alter procedure RETORNA_VL_CHQ_VENC (
    PCOD_CLIENTE integer,
    PCOD_EMPRESA integer,
    PCPF_CNPJ varchar(18))
returns (
    VALOR_CHQ double precision)
as
declare variable VSQL varchar(1000);
declare variable VFINANCEIRO_UNIFICADO char(1);
declare variable VVALOR_CHQ double precision;
begin
  /* Procedure Text */

  valor_chq = 0;

  select empresa.financeiro_unificado from empresa where empresa.cod_empresa = :pcod_empresa into :vfinanceiro_unificado;

  vsql =
    ' select sum(coalesce(formpagamento.valordoc, 0)) soma from formpagamento
      inner join empresa on empresa.cod_empresa = formpagamento.cod_empresa
      inner join clientes on
        clientes.cod_cliente = formpagamento.cod_cliente
        and clientes.cod_empresa = formpagamento.cod_empresa
      inner join controles on
        controles.codigo_ctrl = formpagamento.cod_controle
        and controles.codigo_emp = formpagamento.cod_empresa
        and trim(coalesce(controles.exibir_doc, ''A'')) in ('''', ''A'', ''L'') ';

  if ((coalesce(vfinanceiro_unificado, 'N') = 'S') and (coalesce(pcpf_cnpj, '') <> '')) then
    vsql = vsql ||
      ' where clientes.cpfcgc = ''' || :pcpf_cnpj || ''' ';
  else
    vsql = vsql ||
      ' where formpagamento.cod_cliente = ' || :pcod_cliente;

  vsql = vsql ||
    ' and formpagamento.data_venc + empresa.dias_car_juros < current_date ';

  vsql = vsql ||
    ' and formpagamento.tipdoc = ''S1'' and formpagamento.tpdocs <> ''PRE'' and formpagamento.prcss is null ';

  if ((coalesce(vfinanceiro_unificado, 'N') = 'S') and (coalesce(pcpf_cnpj, '') <> '')) then
    vsql = vsql ||
      ' and empresa.codigo_unificadora = ' || :pcod_empresa;
  else
    vsql = vsql ||
      ' and formpagamento.cod_empresa = ' || :pcod_empresa;

  vsql = vsql ||
    ' and formpagamento.data_mov >= (current_date - 365) ';

  execute statement
    vsql into :vvalor_chq;

  valor_chq = coalesce(valor_chq, 0) + coalesce(vvalor_chq, 0);

  vsql =
    ' select sum(coalesce(controle_cheque.valor_ch, 0)) soma from controle_cheque
      inner join empresa on empresa.cod_empresa = controle_cheque .codigo_emp
      inner join controles on
        controles.codigo_ctrl = controle_cheque.codigo_ctrl
        and controles.codigo_emp = controle_cheque.codigo_emp
        and trim(coalesce(controles.exibir_doc, ''A'')) in ('''', ''A'', ''L'')
      inner join clientes on
        clientes.cod_cliente = controle_cheque.cod_cliente
        and clientes.cod_empresa = controle_cheque.cod_emp_mult ';

  vsql = vsql ||
    ' where (controle_cheque.status_ch is null or controle_cheque.status_ch = '''') ';

  if ((coalesce(vfinanceiro_unificado, 'N') = 'S') and (coalesce(pcpf_cnpj, '') <> '')) then
    vsql = vsql ||
      ' and clientes.cpfcgc = ''' || :pcpf_cnpj || ''' ';
  else
    vsql = vsql ||
      ' and controle_cheque.cod_cliente = ' || :pcod_cliente;

  vsql = vsql ||
    ' and controle_cheque.data_venc + empresa.dias_car_juros < current_date ';

  if ((coalesce(vfinanceiro_unificado, 'N') = 'S') and (coalesce(pcpf_cnpj, '') <> '')) then
    vsql = vsql ||
      ' and empresa.codigo_unificadora = ' || :pcod_empresa;
  else
    vsql = vsql ||
      ' and controle_cheque.codigo_emp = ' || :pcod_empresa;

  execute statement
    vsql into :vvalor_chq;

  valor_chq = coalesce(valor_chq, 0) + coalesce(vvalor_chq, 0);

  suspend;
end;
|/BLOCO|

|BLOCO|
CREATE OR ALTER VIEW FICHAVENDAPROD4(
    TP,
    NOME_CLIENTE,
    NDOC,
    VALOR,
    DATA,
    DATA_FECH,
    DESCR_PROD,
    NUM_FAB_PROD,
    QTDE,
    QTDE_CONV,
    VL_UNIT,
    VL_UNIT_LIQ,
    VL_UNIT_CONV,
    VL_UNIT_CONV_LIQ,
    VL_TOT,
	VL_TOT_LIQ,
    RATEIO_ACRESC,
    RATEIO_DESC,
    COD_CLIENTE,
    COD_EMPRESA,
    GRUPO_PROD,
    COD_PROD,
    COD_GRADE,
    TIPOVENDA,
    TIPOOS,
    DESCRICAOGRADE,
    N_ITEM,
    STATUS_PED,
    STATUS,
    TABPRATICADA,
    UNIDADE,
    UNIDADE_CONV,
    OPERACAO_CONV,
    FATOR_CONV)
AS
select pv.Tipo,cl.nome_cliente, pv.nped,
coalesce(pv.valor_total, 0) valor_total,
pv.data_ped, pv.data_fech, pvp.descr_prod_ped,
pvp.num_fab_prod,
coalesce(pvp.quant_ped_item, 0) quant_ped_item,

case when (trim(coalesce(pvp.unidade_conv, '')) = '') then
       pvp.quant_ped_item
     when (trim(coalesce(pvp.unidade_conv, '')) = trim(coalesce(pvp.unidade, ''))) then
       pvp.quant_ped_item
     when ((pvp.operacao_conv = 'M') and (pvp.fator_conv > 0)) then
       (pvp.quant_ped_item * pvp.fator_conv)
     when ((pvp.operacao_conv = 'D') and (pvp.fator_conv > 0)) then
       (pvp.quant_ped_item / pvp.fator_conv)
     else
       pvp.quant_ped_item
end quant_ped_item_conv,

coalesce(pvp.vlun_ped_item, 0) vlun_ped_item,
case when (pvp.quant_ped_item > 0) then
       ((pvp.vltot_ped_item - pvp.rateio_desc + pvp.rateio_acresc) / pvp.quant_ped_item)
     else
        0
end vlun_ped_item_liq,

case when (trim(coalesce(pvp.unidade_conv, '')) = '') then
       pvp.vlun_ped_item
     when (trim(coalesce(pvp.unidade_conv, '')) = trim(coalesce(pvp.unidade, ''))) then
       pvp.vlun_ped_item
     when ((pvp.operacao_conv = 'M') and (pvp.fator_conv > 0)) then
       (pvp.vlun_ped_item / pvp.fator_conv)
     when ((pvp.operacao_conv = 'D') and (pvp.fator_conv > 0)) then
       (pvp.vlun_ped_item * pvp.fator_conv)
     else
       pvp.vlun_ped_item
end vlun_ped_item_conv,
case when (case when (trim(coalesce(pvp.unidade_conv, '')) = '') then
                  pvp.quant_ped_item
                when (trim(coalesce(pvp.unidade_conv, '')) = trim(coalesce(pvp.unidade, ''))) then
                  pvp.quant_ped_item
                when ((pvp.operacao_conv = 'M') and (pvp.fator_conv > 0)) then
                  (pvp.quant_ped_item * pvp.fator_conv)
                when ((pvp.operacao_conv = 'D') and (pvp.fator_conv > 0)) then
                  (pvp.quant_ped_item / pvp.fator_conv)
                else
                  pvp.quant_ped_item
           end > 0) then
             ((pvp.vltot_ped_item - pvp.rateio_desc + pvp.rateio_acresc) /
               case when (trim(coalesce(pvp.unidade_conv, '')) = '') then
                      pvp.quant_ped_item
                    when (trim(coalesce(pvp.unidade_conv, '')) = trim(coalesce(pvp.unidade, ''))) then
                      pvp.quant_ped_item
                    when ((pvp.operacao_conv = 'M') and (pvp.fator_conv > 0)) then
                      (pvp.quant_ped_item * pvp.fator_conv)
                    when ((pvp.operacao_conv = 'D') and (pvp.fator_conv > 0)) then
                      (pvp.quant_ped_item / pvp.fator_conv)
                    else
                      pvp.quant_ped_item
               end)
     else
       0
end vlun_ped_item_conv_liq,

coalesce(pvp.vltot_ped_item, 0) vltot_ped_item,

(coalesce(pvp.vltot_ped_item, 0) - coalesce(pvp.rateio_desc, 0) + coalesce(pvp.rateio_acresc, 0)) vltot_ped_item_liq,

pvp.rateio_acresc, pvp.rateio_desc,
pv.cod_cliente, pv.cod_empresa, pvp.grupo_prod, pvp.cod_prod, pvp.cod_grade,
pv.tipv, pv.tipo_os, gr.descricao, pvp.nitem, pv.status_ped, pvp.status,
pvp.tabpraticada, pvp.unidade, pvp.unidade_conv, pvp.operacao_conv, pvp.fator_conv
from pedvenda pv
inner join pedvenda_prod pvp on pvp.nped = pv.nped and pvp.cod_empresa = pv.cod_empresa and pvp.tipo = pv.tipo
and (pvp.status is null or pvp.status = '')
left join grade gr on pvp.cod_grade = gr.cod_grade and gr.cod_empresa = pvp.cod_empresa
inner join clientes cl on cl.cod_cliente = pv.cod_cliente and cl.cod_empresa = pv.cod_empresa
inner join produtos p on p.cod_prod = pvp.cod_prod and p.grupo_prod = pvp.grupo_prod and p.cod_empresa = pvp.cod_empresa
where pv.ativo = 1;
|/BLOCO|

ALTER TABLE CONFIG_API ADD USAR_API_PEDIDO CHAR(1);

ALTER TABLE PROMOCAO_PRODUTO ADD SINC_HW_CLOUD CHAR(1);
ALTER TABLE PRECO_PRODUTOS_QTDE ADD SINC_HW_CLOUD CHAR(1);

|BLOCO|
create or alter procedure GETESTOQUEKIT (
    PCODIGO_KIT integer,
    PCOD_EMPRESA integer)
returns (
    ESTOQUE T_D_QUANT)
as
declare variable VEXEC integer;
declare variable VGRUPO_PROD integer;
declare variable VCOD_PROD char(6);
declare variable VQTDE T_D_QUANT;
declare variable VEST_F T_D_QUANT;
begin
  /* Procedure Text */
  estoque = 0;
  vexec = 0;
  for select kits_prod_kits.grupo_prod,
      kits_prod_kits.cod_prod,
      sum(coalesce(kits_prod_kits.quant_prod_kit, 0)) quant_prod_kit from kits_prod_kits
      where kits_prod_kits.codigo_kit = :pcodigo_kit
      and kits_prod_kits.cod_empresa = :pcod_empresa
      group by 1, 2
        into :vgrupo_prod, :vcod_prod, :vqtde do
  begin
    select estoque from getestoquedisponivel (:vgrupo_prod, :vcod_prod, 0, :pcod_empresa, 0, '', 0, 0) into :vest_f;

    if (coalesce(vexec, 0) <= 0) then
    begin
      estoque = coalesce(vest_f, 0)/ coalesce(vqtde, 0);
      vexec = 1;
    end

    if (coalesce(estoque, 0) > coalesce(vest_f, 0) / coalesce(vqtde, 0)) then
      estoque = coalesce(vest_f, 0) / coalesce(vqtde, 0);
  end
  suspend;
end;
|/BLOCO|

DROP TRIGGER KITS_PROD_BI_GUID;

DROP INDEX KITS_PROD_GUID;

ALTER TABLE KITS_PROD DROP GUIDT;

CMD:COMMIT|CREATE EXCEPTION EXC_MSG_CONTATO_COL 'Aplicativo e identificacao ja existe para outro colaborador';

CMD:COMMIT|CREATE EXCEPTION EXC_MSG_CONTATO_CLI 'Aplicativo e identificacao ja existe para outro cliente';

|BLOCO|
CREATE OR ALTER TRIGGER TR_MSG_CONTATO_CONF FOR MSG_CONTATO
ACTIVE BEFORE INSERT OR UPDATE POSITION 0
AS
 declare variable vexiste integer; 
begin
  /* Trigger text */
  if (substring(user from 1 for 4) = 'REPL') then
    exit;

  if (coalesce(new.cod_vendedor, 0) > 0) then
  begin
    select msg_contato.id from msg_contato
    where msg_contato.cod_vendedor = new.cod_vendedor
    and msg_contato.cod_empresa = new.cod_empresa
    and msg_contato.id_msg_aplicativo = new.id_msg_aplicativo
    and msg_contato.identificador = new.identificador
    and msg_contato.ativo = new.ativo
    and msg_contato.id <> new.id
      into :vexiste;
  end      
  else 
  begin
    select msg_contato.id from msg_contato
    where msg_contato.cod_cliente = new.cod_cliente
    and msg_contato.cod_empresa = new.cod_empresa
    and msg_contato.id_msg_aplicativo = new.id_msg_aplicativo
    and msg_contato.identificador = new.identificador
    and msg_contato.ativo = new.ativo
    and msg_contato.id <> new.id
      into :vexiste;
  end      

  if (vexiste > 0) then
    exception EXC_MSG_CONTATO;

  if ((coalesce(new.cod_vendedor, 0) > 0) and (coalesce(new.ativo, 0) = 1)) then
  begin
    select msg_contato.id from msg_contato
    where msg_contato.cod_empresa = new.cod_empresa
    and msg_contato.id_msg_aplicativo = new.id_msg_aplicativo
    and msg_contato.identificador = new.identificador
    and msg_contato.ativo = new.ativo
    and msg_contato.id <> new.id
    and msg_contato.cod_vendedor > 0
      into :vexiste;

    if (vexiste > 0) then
      exception EXC_MSG_CONTATO_COL;
  end
  else if ((coalesce(new.cod_cliente, 0) > 0) and (coalesce(new.ativo, 0) = 1)) then
  begin
    select msg_contato.id from msg_contato
    where msg_contato.cod_empresa = new.cod_empresa
    and msg_contato.id_msg_aplicativo = new.id_msg_aplicativo
    and msg_contato.identificador = new.identificador
    and msg_contato.ativo = new.ativo
    and msg_contato.id <> new.id
    and msg_contato.cod_cliente > 0
      into :vexiste;

    if (vexiste > 0) then
      exception EXC_MSG_CONTATO_CLI;
  end
end;
|/BLOCO|

DROP TRIGGER MSG_CONTATO_BI_SEQID;

|BLOCO|
CREATE TABLE MSG_TIPO_TAREFA (
	ID 					INTEGER NOT NULL,
	TIPO				VARCHAR(60)
);
|/BLOCO|

CMD:COMMIT|ALTER TABLE MSG_TIPO_TAREFA ADD CONSTRAINT PK_MSG_TIPO_TAREFA PRIMARY KEY (ID);

CREATE INDEX IDX_MSG_TIPO_TAREFA_UNQ ON MSG_TIPO_TAREFA (TIPO);

CMD:INATIVO|INSERT INTO MSG_TIPO_TAREFA (ID, TIPO) VALUES (1, 'Boleto');
CMD:INATIVO|INSERT INTO MSG_TIPO_TAREFA (ID, TIPO) VALUES (2, 'doc_fiscal');

|BLOCO|
CREATE TABLE MSG_TIPO_TAREFA_ORIGEM (
	ID_MSG_TIPO_TAREFA 	INTEGER NOT NULL,
	ID_MSG_ORIGEM		INTEGER NOT NULL
);
|/BLOCO|

CMD:COMMIT|ALTER TABLE MSG_TIPO_TAREFA_ORIGEM ADD CONSTRAINT PK_MSG_TIPO_TAREFA_ORIGEM PRIMARY KEY (ID_MSG_TIPO_TAREFA, ID_MSG_ORIGEM);

CMD:COMMIT|ALTER TABLE MSG_TIPO_TAREFA_ORIGEM ADD CONSTRAINT FK_MSG_TIPO_TAR_TAREFA FOREIGN KEY (ID_MSG_TIPO_TAREFA) REFERENCES MSG_TIPO_TAREFA (ID) ON DELETE CASCADE ON UPDATE CASCADE;
CMD:COMMIT|ALTER TABLE MSG_TIPO_TAREFA_ORIGEM ADD CONSTRAINT FK_MSG_TIPO_TAR_ORIGEM FOREIGN KEY (ID_MSG_ORIGEM) REFERENCES MSG_ORIGEM (ID) ON DELETE CASCADE ON UPDATE CASCADE;

CMD:INATIVO|INSERT INTO MSG_TIPO_TAREFA_ORIGEM (ID_MSG_TIPO_TAREFA, ID_MSG_ORIGEM) VALUES (1, 4);
CMD:INATIVO|INSERT INTO MSG_TIPO_TAREFA_ORIGEM (ID_MSG_TIPO_TAREFA, ID_MSG_ORIGEM) VALUES (2, 1); 
CMD:INATIVO|INSERT INTO MSG_TIPO_TAREFA_ORIGEM (ID_MSG_TIPO_TAREFA, ID_MSG_ORIGEM) VALUES (2, 2); 
CMD:INATIVO|INSERT INTO MSG_TIPO_TAREFA_ORIGEM (ID_MSG_TIPO_TAREFA, ID_MSG_ORIGEM) VALUES (2, 3); 

CMD:COMMIT|ALTER TABLE MENSAGEM_MOB ADD TIPO_TAREFA VARCHAR(60);

CMD:COMMIT|ALTER TABLE MENSAGEM_MOB ADD DATA_TAREFA TIMESTAMP;

INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('MOB021', :COD_EMPRESA, 'BT ATRIBUIR PROFISSIONAL RESPONSAVEL TAREFA', 10, 'FRMCADMENSMOBILE', 1, 'N', 'S', CURRENT_DATE);

|BLOCO|
CREATE TABLE MODCARTAS_TAGS_ADC (
    COD_CARTA    INTEGER NOT NULL,
    COD_EMPRESA  INTEGER NOT NULL,
    TAG          VARCHAR(50) NOT NULL,
    TEXTO        BLOB SUB_TYPE 1 SEGMENT SIZE 80
);
|/BLOCO|

CMD:COMMIT|ALTER TABLE MODCARTAS_TAGS_ADC ADD CONSTRAINT PK_MODCARTAS_TAGS_ADC PRIMARY KEY (COD_CARTA, COD_EMPRESA, TAG);

CMD:COMMIT|ALTER TABLE MODCARTAS_TAGS_ADC ADD CONSTRAINT FK_MODCARTAS_TAGS_ADC_MODCARTAS FOREIGN KEY (COD_CARTA,COD_EMPRESA) REFERENCES MODCARTAS(COD_CARTA, COD_EMPRESA) ON DELETE CASCADE ON UPDATE CASCADE;

|BLOCO|
CREATE OR ALTER TRIGGER TR_MSG_ORIGEM_MODCARTAS_CONF FOR MSG_ORIGEM_MODCARTAS
ACTIVE BEFORE INSERT OR UPDATE POSITION 0
AS
  declare variable vexiste integer;
  declare variable vdoc char(1);
  declare variable vid_msg_aplicativo integer;
  declare variable vtemp varchar(100);
begin
  /* Trigger text */

  if (substring(user from 1 for 4) = 'REPL') then
    exit;

  select coalesce(modcartas.doc, '') doc, modcartas.id_msg_aplicativo from modcartas
  where modcartas.cod_carta = new.cod_carta
  and modcartas.cod_empresa = new.cod_empresa
    into :vdoc, :vid_msg_aplicativo;

  vtemp = '''' || vdoc || '''';
  if ((trim(vdoc) <> 'Q') and (trim(vdoc) <> 'B')) then
    vtemp = vtemp || ',''Q''';

  select msg_origem_modcartas.id_msg_origem from msg_origem_modcartas
  inner join modcartas on
    modcartas.cod_carta = msg_origem_modcartas.cod_carta
    and modcartas.cod_empresa = msg_origem_modcartas.cod_empresa
  inner join msg_aplicativo on
    msg_aplicativo.id = modcartas.id_msg_aplicativo
  inner join msg_origem on
    msg_origem.id = msg_origem_modcartas.id_msg_origem
  where msg_origem_modcartas.id_msg_origem = new.id_msg_origem
  and msg_origem_modcartas.cod_carta <> new.cod_carta
  and msg_origem_modcartas.cod_empresa = new.cod_empresa
  and modcartas.id_msg_aplicativo = :vid_msg_aplicativo
  and modcartas.doc in (:vtemp)
    into :vexiste;

  if (vexiste > 0) then
    exception EXC_MODCARTAS_MSG_ORIG;
end;
|/BLOCO|

|BLOCO|
create or alter procedure SPRI_TABLES_NOTREP
returns (
    TABELA varchar(31),
    ORIGEM smallint)
as
begin
  for select TABELA, 1
      from RI_TAB_NOTREP
    union distinct
    select T.TABELA, 0
      from SPDB_TABLES T
        inner join SPDB_EMP_KEY(T.TABELA) EK on 1 = 1
      where EK.CAMPO_EMP <> '' and
            T.TABELA in ( 'AGENDA',
                          'AGENDAMENTO',
                          'AGENDA_ITENS',
                          'ANOTACOES',
                          'APURACAO_BALANCO',
                          'APURACAO_DEPTO',
                          'ARQ_FABRICA',
                          'ATESTADO_ECF',
                          'AT_TERMINAIS',
                          'BAIXA_CREDITOS',
                          'BALANCO_PRODUTOS',
                          'BOLETAS',
                          'BOX',
                          'CADASTROS_EMP',
                          'CARGA',
                          'CARGA_ITEM',
                          'CARGA_ITEM_HISTORICO',
                          'CHASSI_A_PAGAR',
                          'CLIENTES_CONTATO',
                          'CLIENTES_END_DOC_ADD',
                          'CLIENTES_TRIB_AD',
                          'COBREBEM',
                          'CODIGO',
                          'CODIGO_FORNECEDOR',
                          'COD_GRADE_BALANCO',
                          'COD_GRADE_PROD_COMPRA',
                          'COD_GRADE_PROD_VENDA',
                          'COMISSAO_CONSORCIO',
                          'COM_FAT',
                          'CONFERENCIA_CEGA',
                          'CONFERENCIA_CEGA_ITENS',
                          'CONFIG_API',
                          'CONFIG_EMAILMARK',
                          'CONSULTA_CREDCL',
                          'CONTAS_A_PAGAR',
                          'CONTA_CORRENTE_PROG_FIDELIDADE',
                          'CONTROLE_ALMOXARIFADO',
                          'CONTROLE_CHEQUE',
                          'CONTROLE_CREDITOS',
                          'COTACAO',
                          'COTACAO_ITENS',
                          'COTACAO_P',
                          'CREDITOS_LANC',
                          'CUPOM',
                          'CUPOM2',
                          'CUPOM_EMIT',
                          'CUSTOS',
                          'DADOS_JSON',
                          'DEL_CA',
                          'DEL_EC',
                          'DEL_MOBILE',  
                          'DEL_TABELA',
                          'DEPRECIACAO',
                          'DESPESAS',
                          'DESPESAS_LANC',
                          'DESPESAS_LANC_ITENS',
                          'DESPESAS_US',
                          'DESPESAS_VEIC',
                          'DEVOLUCAO',
                          'DOC_ELETRONICO',
                          'DOC_NAOFISCAL_TERMINAL',
                          'ECF',
                          'EFD_ICMSST_CR_APURACAO',
                          'EMAIL_MARKETING',
                          'EMPDESVOLV',
                          'EMPRESA',
                          'EMPRESA_FISICA',
                          'EMPRESA_PROG_FID',
                          'EMPRESA_SUBSTITUTO',
                          'ENT_MOTO',
                          'ENT_MOTO_ITENS',
                          'EQUIPAMENTO',
                          'ESTOQUES_SIS',
                          'ESTOQUE_AJUSTE',
                          'ESTOQUE_AJUSTE_ITENS',
                          'ESTOQUE_DIARIO',
                          'ESTOQUE_INI',
                          'ESTOQUE_INI_GRADE',
                          'EST_MOTO',
                          'EVIDENCIAS_PAF',
                          'FECD_CXL',
                          'FECHM',
                          'FECH_DIA',
                          'FILA_RESERVA_VEIC',
                          'FINALIZADORES',
                          'FINCUPOM',
                          'FISCAL_VERSOES',
                          'FLW_ATENDIMENTO',
                          'FLW_PESQUISA',
                          'FLW_RESPOSTA',
                          'FLW_RESPOSTACOMPLEMENTO',
                          'FORMPAGAMENTO',
                          'FORMPAGAMENTO_EC',
                          'FREQTEMP',
                          'GERADOR_OSBOL',
                          'HISTC_CLIENTE',
                          'HISTC_VEICULO',
                          'HIST_ESTMOTO',
                          'HIST_ESTOQUE_DIARIO',
                          'HIST_ESTOQUE_DIARIO_PROD',
                          'HIST_REC',
                          'IMP_BAR_PROD',
                          'INV_BALANCO',
                          'INV_TIPO74',
                          'INV_TIPO74_POSSE',
                          'INV_TIPO74_SPED_SINT',
                          'ITEMPROD_ORC',
                          'ITEMPROD_ORC_TERC',
                          'ITEMSERV_ORC',
                          'ITEMSR_NFVENDA',
                          'ITEM_NFVENDA',
                          'ITEM_NF_ENTRADA',
                          'ITEM_OUTRAS_NF',
                          'ITEM_PEDIDO',
                          'ITEM_PEDIDO_NF_REC',
                          'ITENS_CARTA',
                          'ITENS_CARTA_CRED',
                          'LANCAMENTOS',
                          'LANCAMENTO_PAG',
                          'LANCCHEQUE',
                          'LANCCXL',
                          'LANC_DEBCRED',
                          'LEMBRETE_AGENDA',
                          'LISTA_COTACAO',
                          'LISTA_COTACAO_ITENS',
                          'LOG_ESTOQUE',
                          'LOTE_CXL',
                          'LOTE_LANC',
                          'LOTE_QUIT',
                          'MANUTENCAO',
                          'MAPA_RESUMO_ALIQ',
                          'MDFE',
                          'MDFE_CARREGA',
                          'MDFE_CONDUTOR',
                          'MDFE_DESCARGA',
                          'MDFE_DESCARGA_NFE',
                          'MDFE_DESCARGA_NFE_UN_TR',
                          'MDFE_DESCARGA_NFE_UN_TR_CARGA',
                          'MECANICO_OS',
                          'MENSAGEM_MOB',
                          'MOT_VEN',
                          'MOVIMENTO_CIAP',
                          'MOVIMENTO_PDV_FINAN',
                          'MTUSADAS',
                          'NFCE',
                          'NFCE_CONFIG',
                          'NFCE_DEST',
                          'NFCE_INFADIC',
                          'NFCE_ITEM',
                          'NFCE_MOVIMENTO',
                          'NFCE_MOVIMENTO_LANC',
                          'NFCE_PAGAMENTO',
                          'NFC_CENTRAL_ACOES',
                          'NFC_EMISSOR',
                          'NFSE_CANCELADAS',
                          'NF_DESTINADAS',
                          'NF_ENTRADA',
                          'NF_SERIE_D',
                          'NF_SERIE_D_ITENS',
                          'NF_TRANSITO',
                          'NF_VENDA',
                          'NOTAFISCAL',
                          'NOTAFISCAL_CARTA_CORRECAO',
                          'NOTAFISCAL_COLETA_ENTREGA',
                          'NOTAFISCAL_DUP',
                          'NOTAFISCAL_INUT',
                          'NOTAFISCAL_ITEM',
                          'NOTAFISCAL_ITEM_ADI',
                          'NOTAFISCAL_ITEM_DETEXPORT',
                          'NOTAFISCAL_ITEM_DI',
                          'NOTAFISCAL_ITEM_ECF',
                          'NOTAFISCAL_ITEM_EXPORTIND',
                          'NOTAFISCAL_ITEM_VEICULO',
                          'NOTAFISCAL_ITEM_VFE',
                          'NOTAFISCAL_OBSCONT',
                          'NOTAFISCAL_PAG',
                          'NOTAFISCAL_SPED_C110',
                          'NOTAFISCAL_SPED_C111',
                          'NOTAFISCAL_SPED_C112',
                          'NOTAFISCAL_SPED_C113',
                          'NOTAFISCAL_SPED_C114',
                          'NOTAFISCAL_SPED_C115',
                          'NOTAFISCAL_SPED_C120',
                          'NOTAFISCAL_SPED_C195_C197',
                          'NOTAS_EMITIDAS',
                          'NOTIFICACAO_CREDITOS',
                          'OBSERVACAO',
                          'OCORRENCIAS_OS',
                          'OCORRENCIA_SUG',
                          'OPPRODUTOS',
                          'ORCAMENTOS',
                          'ORC_SERV_TERCEIRO',
                          'ORDEM_SERV',
                          'OS_ITEM_PROD',
                          'OS_ITEM_SERV',
                          'OS_PROD_TERC',
                          'OUTRAS_NF',
                          'PAF_DOC_BASE_ATEST',
                          'PARAMETROS_DADOSADICIONAIS',
                          'PEDIDO',
                          'PEDVENDA',
                          'PEDVENDA_D',
                          'PEDVENDA_INV_POSSE',
                          'PEDVENDA_PROD',
                          'PEDVENDA_PROD_COND_DEV',
                          'PEDVENDA_PROD_CONF',
                          'PEDVENDA_PROD_D',
                          'PEDVENDA_PROD_TERC',
                          'PEDVENDA_REF_NF',
                          'PEDVENDA_SERV',
                          'PEDVENDA_SERV_TERC',
                          'PEDVENDA_VOLUMES',
                          'PENDENCIAS',
                          'PENDENCIAS_CARTAO',
                          'PENDENCIAS_VEIC',
                          'PEND_CCV',
                          'PLANO_PAG',
                          'PPS_PRODUTOS',
                          'PRESTACOES_FISCAL',
                          'PRODUCAO',
                          'PRODUCAO_ITEM',
                          'PRODUCAO_ITEM_INDICE',
                          'PRODUTOS_ALTERACOES',
                          'PRODUTOS_FORN_NFE',
                          'PRODUTOS_TMP',
                          'P_CONTAS_BALANCO',
                          'P_CONTAS_M',
                          'RECIBOS',
                          'REC_CXL',
                          'REGRAS_VENDAS',
                          'REGRAVND_CONDPAG',
                          'REL_VNDH',
                          'REQVENDA',
                          'REQVENDAD',
                          'REQVENDA_ITENS',
                          'REQVENDA_ITENSD',
                          'RESERVAG',
                          'RESERVAGUS',
                          'RESERVA_ALMOXARIFADO',
                          'RESERVA_ALMOXARIFADO_ITENS',
                          'RESUMOD',
                          'SALDO_DEBCRED',
                          'SAL_CNT',
                          'SAL_CTRL',
                          'SANGSUP',
                          'SERVICO_TRANSPORTE',
                          'SERVTP_ORC',
                          'SERV_TERCEIRO',
                          'SOLICITACOES_ACESSO',
                          'SPED_AQUISICAO_BENS',
                          'SPED_CONT_CRED_FISC',
                          'SPED_CONT_CRED_FISC_UTIL',
                          'SPED_DEPREC_AMORT_BENS',
                          'SPED_ESTOQUE_ABERTURA',
                          'SPED_F_ICMINTER_AJ',
                          'SPED_F_ICMINTER_AJ_INF_AD',
                          'SPED_F_ICMINTER_AJ_INF_DOC',
                          'SPED_F_ICMINTER_OB_DIFAL',
                          'SPED_ITEM',
                          'SPED_OUTRAS_RECEITAS_CREDITOS',
                          'SQLCONSULTASDIV',
                          'SUGESTAOCOMPRA',
                          'SUGESTAOCOMPRAIT',
                          'SUGESTAOSERVICO',
                          'SUG_OS',
                          'TEMP_SUG_SERV',
                          'TEMP_SUG_SERV_CL',
                          'TERMINALF',
                          'TERMINAL_CARTAO',
                          'TERMINAL_IMPRESSORAS',
                          'TIPO88_ICMSST_PERIODO',
                          'TMO_SERV_OS',
                          'TOTALIZADOR_NAOF',
                          'TRANSACAO_CARTAO',
                          'TRANSF_DEP',
                          'TRANSF_DEP_EST',
                          'TRANSITO_MOTOS',
                          'USER_CONSULTASDIV',
                          'VALE_CUPONS',
                          'VALORES_CIAP',
                          'VENDA_PERDIDA',
                          'WSREPLICACAO_CONSULTAS',
                          'WSR_CADASTROSBASICOS',
                          'WSR_CAMPOS',
                          'WSR_CONSULTAS',
                          'WSR_DEPENDENCIAS',
                          'WSR_EMPRESAS',
                          'WSR_GENERATOR_CODIGO',
                          'WSR_REPL',
                          'WSR_SCHEMAS',
                          'WSR_SCRIPTS',
                          'WSR_TABELAS',
                          'WSR_TAB_CHAVESALTERADAS')
        into :TABELA, :ORIGEM
  do
    suspend;
end;
|/BLOCO| 

|BLOCO|
create or alter procedure GETESTOQUEKIT (
    PCODIGO_KIT integer,
    PCOD_EMPRESA integer,
    PESTOQUE_DISP integer)
returns (
    ESTOQUE T_D_QUANT,
    EST_F T_D_QUANT)
as
declare variable VEXEC integer;
declare variable VGRUPO_PROD integer;
declare variable VCOD_PROD char(6);
declare variable VQTDE T_D_QUANT;
declare variable VEST_F T_D_QUANT;
declare variable VEST_D T_D_QUANT;
begin
  /* Procedure Text */
  est_f = 0;
  estoque = 0;
  vexec = 0;
  for select kits_prod_kits.grupo_prod,
      kits_prod_kits.cod_prod,
      produtos.est_f, 
      sum(coalesce(kits_prod_kits.quant_prod_kit, 0)) quant_prod_kit from kits_prod_kits
      inner join produtos on produtos.grupo_prod = kits_prod_kits.grupo_prod and produtos.cod_prod = kits_prod_kits.cod_prod and produtos.cod_empresa = kits_prod_kits.cod_empresa
      where kits_prod_kits.codigo_kit = :pcodigo_kit
      and kits_prod_kits.cod_empresa = :pcod_empresa
      group by 1, 2, 3
        into :vgrupo_prod, :vcod_prod, :vest_f, :vqtde do
  begin
    if (pestoque_disp = 1) then
      select estoque from getestoquedisponivel (:vgrupo_prod, :vcod_prod, 0, :pcod_empresa, 0, '', 0, 0) into :vest_d;

    if (coalesce(vexec, 0) <= 0) then
    begin
      est_f = coalesce(vest_f, 0)  / coalesce(vqtde, 0);

      if (pestoque_disp = 1) then
        estoque = coalesce(vest_d, 0) / coalesce(vqtde, 0);

      vexec = 1;
    end

    if (coalesce(est_f, 0) > coalesce(vest_f, 0) / coalesce(vqtde, 0)) then
      est_f = coalesce(vest_f, 0) / coalesce(vqtde, 0);

    if (pestoque_disp = 1) then
      if (coalesce(estoque, 0) > coalesce(vest_d, 0) / coalesce(vqtde, 0)) then
        estoque = coalesce(vest_d, 0) / coalesce(vqtde, 0);
  end
  suspend;
end;
|/BLOCO|

CMD:REPL|update msg_plataforma set id = 0 where plataforma = '' and identificador_bot = '' and id = 1;

ALTER TABLE COBREBEM ADD AC_TIT_APOS_VENC CHAR(1);

ALTER TABLE COBREBEM ADD DIAS_AC_TIT_APOS_VENC INTEGER;

INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('MOB022', :COD_EMPRESA, 'BT FINALIZAR TAREFA', 10, 'FRMCADMENSMOBILE', 1, 'N', 'S', CURRENT_DATE);

CREATE INDEX IDX_MENSAGEM_MOB_UUID ON MENSAGEM_MOB (UUID,COD_EMPRESA);

ALTER TABLE MSG_TIPO_TAREFA ADD DESCRICAO_REDUZIDA VARCHAR(60);

ALTER TABLE MSG_TIPO_TAREFA ADD DESCRICAO_COMPLETA BLOB SUB_TYPE 1 SEGMENT SIZE 80;

ALTER TABLE MSG_TIPO_TAREFA ADD SLA_SEG_TAREFA INTEGER;

DELETE FROM MSG_TIPO_TAREFA;

DELETE FROM MSG_TIPO_TAREFA_ORIGEM;

ALTER TABLE MENSAGEM_MOB ADD DATA_AGENDAMENTO TIMESTAMP;

ALTER TABLE MENSAGEM_MOB ADD DATA_ULT_STATUS TIMESTAMP;

ALTER TABLE MENSAGEM_MOB ADD ID_MSG_TIPO_TAREFA INTEGER;

ALTER TABLE MSG_TIPO_TAREFA ADD TEMPO_ADIAMENTO INTEGER;

ALTER TABLE MSG_TIPO_TAREFA ADD QTDE_MAX_ADIAMENTO INTEGER;

ALTER TABLE MSG_TIPO_TAREFA ADD EXEC_AUTO CHAR(1);

CREATE SEQUENCE INC_TIPO_TAREFA;

|BLOCO|
CREATE OR ALTER TRIGGER GEN_MSG_TIPO_TAREFA FOR MSG_TIPO_TAREFA
ACTIVE BEFORE INSERT POSITION 0
AS
BEGIN
   IF (NEW.ID IS NULL) THEN
     NEW.ID = GEN_ID(INC_TIPO_TAREFA,1);
END
|/BLOCO|

update RDB$FIELDS set RDB$FIELD_LENGTH = 100, RDB$CHARACTER_LENGTH = 100 where RDB$FIELD_NAME = (select rdb$field_source from rdb$relation_fields where rdb$relation_name = 'MSG_TIPO_TAREFA' and rdb$field_name = 'DESCRICAO_REDUZIDA');

CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('CFG082', :COD_EMPRESA, 'ABRIR TELA DE ORIGEM POR TIPO DE TAREFA', 10, 'FRMTIPOTAREFAORIGEM', 1, 'N', 'S', CURRENT_DATE);
CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('CFG083', :COD_EMPRESA, 'BT PESQUISAR ORIGEM POR TIPO DE TAREFA', 10, 'FRMTIPOTAREFAORIGEM', 1, 'N', 'S', CURRENT_DATE);
CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('CFG084', :COD_EMPRESA, 'BT NOVA ORIGEM POR TIPO DE TAREFA', 10, 'FRMTIPOTAREFAORIGEM', 1, 'N', 'S', CURRENT_DATE);
CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('CFG085', :COD_EMPRESA, 'BT ALTERAR ORIGEM POR TIPO DE TAREFA', 10, 'FRMTIPOTAREFAORIGEM', 1, 'N', 'S', CURRENT_DATE);
CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('CFG086', :COD_EMPRESA, 'BT REMOVER ORIGEM POR TIPO DE TAREFA', 10, 'FRMTIPOTAREFAORIGEM', 1, 'N', 'S', CURRENT_DATE);
CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('CFG087', :COD_EMPRESA, 'BT SALVAR ORIGEM POR TIPO DE TAREFA', 10, 'FRMTIPOTAREFAORIGEM', 1, 'N', 'S', CURRENT_DATE);

ALTER TABLE COLABORADOR ADD EXEC_TAREFA CHAR(1);

INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('COL063', :COD_EMPRESA, 'ALTERAR DADOS COLABORADOR EM LOTE', 5, 'FRMCADCOLABORADOR', 1, 'N', 'S', CURRENT_DATE);
INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('COL064', :COD_EMPRESA, 'SALVAR DADOS COLABORADOR EM LOTE', 5, 'FRMCADCOLABORADOR', 1, 'S', 'S', CURRENT_DATE);
INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('COL065', :COD_EMPRESA, 'SINCRONIZAR COLABORADOR EM LOTE', 5, 'FRMCADCOLABORADOR', 1, 'S', 'S', CURRENT_DATE);

CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('CFG088', :COD_EMPRESA, 'ABRIR TELA TIPO DE TAREFA', 10, 'FRMTIPOTAREFA', 1, 'N', 'S', CURRENT_DATE);
CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('CFG089', :COD_EMPRESA, 'BT PESQUISAR TIPO DE TAREFA', 10, 'FRMTIPOTAREFA', 1, 'N', 'S', CURRENT_DATE);
CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('CFG090', :COD_EMPRESA, 'BT NOVA TIPO DE TAREFA', 10, 'FRMTIPOTAREFA', 1, 'N', 'S', CURRENT_DATE);
CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('CFG091', :COD_EMPRESA, 'BT ALTERAR TIPO DE TAREFA', 10, 'FRMTIPOTAREFA', 1, 'N', 'S', CURRENT_DATE);
CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('CFG092', :COD_EMPRESA, 'BT REMOVER TIPO DE TAREFA', 10, 'FRMTIPOTAREFA', 1, 'N', 'S', CURRENT_DATE);
CMD:REPL|INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('CFG093', :COD_EMPRESA, 'BT SALVAR TIPO DE TAREFA', 10, 'FRMTIPOTAREFA', 1, 'N', 'S', CURRENT_DATE);

ALTER TABLE MSG_TIPO_TAREFA ADD PERC_TOLERANCIA T_VL_TODOS;
ALTER TABLE MSG_TIPO_TAREFA ADD NOD_RESPOSTA VARCHAR(60);

|BLOCO|
CREATE TABLE MSG_TIPO_TAREFA_PESSOAS (
    ID                  INTEGER NOT NULL, 
	COD_EMPRESA			INTEGER NOT NULL,	
	COD_VENDEDOR		INTEGER,
	ID_MSG_TIPO_TAREFA  INTEGER NOT NULL,
	ID_MSG_PLATAFORMA   INTEGER NOT NULL,
	ID_MSG_CONTATO		INTEGER NOT NULL	
);
|/BLOCO|

CMD:COMMIT|ALTER TABLE MSG_TIPO_TAREFA_PESSOAS ADD CONSTRAINT PK_MSG_TIPO_TAREFA_PESSOAS PRIMARY KEY (ID, COD_EMPRESA);

CMD:COMMIT|ALTER TABLE MSG_TIPO_TAREFA_PESSOAS ADD CONSTRAINT FK_MSG_TP_TAR_PESS_VEND FOREIGN KEY (COD_VENDEDOR, COD_EMPRESA) REFERENCES COLABORADOR (COD_VENDEDOR, COD_EMPRESA) ON DELETE CASCADE ON UPDATE CASCADE;

CMD:COMMIT|ALTER TABLE MSG_TIPO_TAREFA_PESSOAS ADD CONSTRAINT FK_MSG_TP_TAR_PESS_TAR FOREIGN KEY (ID_MSG_TIPO_TAREFA) REFERENCES MSG_TIPO_TAREFA (ID) ON DELETE CASCADE ON UPDATE CASCADE;

CMD:COMMIT|ALTER TABLE MSG_TIPO_TAREFA_PESSOAS ADD CONSTRAINT FK_MSG_TP_TAR_PESS_PLATAF FOREIGN KEY (ID_MSG_PLATAFORMA,COD_EMPRESA) REFERENCES MSG_PLATAFORMA (ID, COD_EMPRESA) ON DELETE CASCADE ON UPDATE CASCADE;

CMD:COMMIT|ALTER TABLE MSG_TIPO_TAREFA_PESSOAS ADD CONSTRAINT FK_MSG_TP_TAR_PESS_CONT FOREIGN KEY (ID_MSG_CONTATO, COD_EMPRESA) REFERENCES MSG_CONTATO (ID, COD_EMPRESA) ON DELETE CASCADE ON UPDATE CASCADE;

CMD:COMMIT|CREATE INDEX IDX_MSG_TP_TA_PESS_CONT ON MSG_TIPO_TAREFA_PESSOAS (COD_VENDEDOR, ID_MSG_TIPO_TAREFA, ID_MSG_PLATAFORMA, ID_MSG_CONTATO, COD_EMPRESA);

CMD:COMMIT|ALTER TABLE MSG_TIPO_TAREFA_PESSOAS ADD TIPO_TAREFA VARCHAR(60);

CMD:COMMIT|ALTER TABLE MSG_TIPO_TAREFA_PESSOAS ADD PLATAFORMA VARCHAR(50);

CMD:COMMIT|ALTER TABLE MSG_TIPO_TAREFA_PESSOAS ADD IDENTIFICADOR VARCHAR(60);

update RDB$RELATION_FIELDS set RDB$NULL_FLAG = 0 where (RDB$FIELD_NAME = 'ID_MSG_APLICATIVO') and (RDB$RELATION_NAME = 'MENSAGEM_MOB');

update RDB$RELATION_FIELDS set RDB$NULL_FLAG = 0 where (RDB$FIELD_NAME = 'ID_MSG_PLATAFORMA') and (RDB$RELATION_NAME = 'MENSAGEM_MOB');

update RDB$RELATION_FIELDS set RDB$NULL_FLAG = 0 where (RDB$FIELD_NAME = 'COD_CARTA') and (RDB$RELATION_NAME = 'MENSAGEM_MOB');

ALTER TABLE MENSAGEM_MOB ADD COD_US_DEST INTEGER;

ALTER TABLE MENSAGEM_MOB ADD TIPO_US_DEST CHAR(2);

ALTER TABLE MENSAGEM_MOB ADD IDENTIFICADOR VARCHAR(60);

INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('CLI299', :COD_EMPRESA, 'ALTERAR DADOS CLIENTE EM LOTE', 5, 'FRMCADCLIENTE', 1, 'N', 'S', CURRENT_DATE);
INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('CLI300', :COD_EMPRESA, 'SALVAR DADOS CLIENTE EM LOTE', 5, 'FRMCADCLIENTE', 1, 'S', 'S', CURRENT_DATE);
INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('CLI301', :COD_EMPRESA, 'SINCRONIZAR CLIENTE EM LOTE', 5, 'FRMCADCLIENTE', 1, 'S', 'S', CURRENT_DATE);

ALTER TABLE ARQ_BOLETO ADD TIPO_REM INTEGER;

|BLOCO|
CREATE TABLE ARQ_BOLETO_BOL (
	SEQID				INTEGER NOT NULL,
	COD_EMPRESA			INTEGER NOT NULL,
	TIPO    			VARCHAR(10) NOT NULL,
	N_SEQ_BOL			INTEGER NOT NULL
);
|/BLOCO|

CMD:COMMIT|ALTER TABLE ARQ_BOLETO_BOL ADD CONSTRAINT PK_ARQ_BOLETO_BOL PRIMARY KEY (SEQID, COD_EMPRESA, TIPO, N_SEQ_BOL);

CMD:COMMIT|ALTER TABLE ARQ_BOLETO_BOL ADD CONSTRAINT FK_ARQ_BOLETO_BOL_BOL FOREIGN KEY (N_SEQ_BOL, COD_EMPRESA) REFERENCES BOLETAS (N_SEQ_BOL, COD_EMPRESA) ON DELETE CASCADE ON UPDATE CASCADE;

UPDATE ARQ_BOLETO SET TIPO_REM = 0 WHERE TIPO_REM IS NULL;

ALTER TABLE ARQ_BOLETO ADD SEQUENCIA_REMESSA INTEGER;

ALTER TABLE BOLETAS ADD DATA_VEN_BOL_NEW TIMESTAMP;

update nat_op set alt_est = 'S', tipv_veiculo = 'V' where codigo_nop = 1118;
update nat_op set alt_est = 'S', tipv_veiculo = 'V' where codigo_nop = 2118;

update nat_op set alt_est = 'N', tipv_veiculo = 'U' where codigo_nop = 1923;
update nat_op set alt_est = 'N', tipv_veiculo = 'U' where codigo_nop = 2923;
update nat_op set alt_est = 'N', tipv_veiculo = 'U' where codigo_nop = 5923;
update nat_op set alt_est = 'N', tipv_veiculo = 'U' where codigo_nop = 6923;

CREATE INDEX IDX_CONCILIACAO_FINANCEIRO_DT ON CONCILIACAO_FINANCEIRO (DATE_,COD_EMPRESA);
CREATE INDEX IX_CONCILIACAO_EVENTOS_DT ON CONCILIACAO_EVENTOS (DATE_,COD_EMPRESA);

update RDB$FIELDS set RDB$FIELD_LENGTH = 20, RDB$CHARACTER_LENGTH = 20 where RDB$FIELD_NAME = (select rdb$field_source from rdb$relation_fields where rdb$relation_name = 'CONCILIACAO_FINANCEIRO' and rdb$field_name = 'API_SITUACAO');

ALTER TABLE CONFIG_API ADD ATRIB_USER_TAREFA_AUT CHAR(1);

ALTER TABLE MSG_CONTATO ADD REC_NOTIF_TAREFA CHAR(1);
ALTER TABLE MSG_CONTATO ADD QTDE_MAX_NOTIF INTEGER;
ALTER TABLE MSG_CONTATO ADD INTERV_TEMPO_REC_NOTIF INTEGER; 

|BLOCO|
CREATE OR ALTER TRIGGER ATINSERT_PEDVENDA FOR PEDVENDA_PROD
ACTIVE BEFORE INSERT POSITION 0
as
  declare variable COD_EMPRESA integer;
  declare variable NEC_AC integer;
  declare variable NEC_ACPROD char(1);
  declare variable DIAS_ACPROD integer;
  declare variable ID_MOB integer;
  declare variable ID_ECOMMERCE bigint;
  declare variable NFAB varchar(20);
begin

  if (substring(user from 1 for 4) = 'REPL') then
    exit;

  if (new.DATA_INCLUSAO is null) then
    select CURRENT_D
    from SP_CURRENT_TS(new.COD_EMPRESA)
      into new.DATA_INCLUSAO;

  select PEDVENDA.COD_CLIENTE, PEDVENDA.IDMOBILE, PEDVENDA.ID_COMMERCE
  from PEDVENDA
  where PEDVENDA.NPED = new.NPED and
        PEDVENDA.TIPO = new.TIPO and
        PEDVENDA.COD_EMPRESA = new.COD_EMPRESA
    into :NEC_AC, :ID_MOB, :ID_ECOMMERCE;
  if (NEC_AC <> 0) then
  /* se cliente no ped */
  begin
    NEC_ACPROD = '';
    DIAS_ACPROD = 0;
    select NEC_ACOMP, DIAS_ACOMP, COD_EMPRESA
    from PRODUTOS
    where PRODUTOS.GRUPO_PROD = new.GRUPO_PROD and
          PRODUTOS.COD_EMPRESA = new.COD_EMPRESA and
          PRODUTOS.COD_PROD = new.COD_PROD
      into :NEC_ACPROD, :DIAS_ACPROD, :COD_EMPRESA;
    if (NEC_ACPROD <> '') then
    begin
      /* altera acompanhamento do cliente */
      update CLIENTES
      set NEC_ACOMP = :NEC_ACPROD,
          DIAS_ACOMP = :DIAS_ACPROD
      where CLIENTES.COD_CLIENTE = :NEC_AC and
            COD_EMPRESA = :COD_EMPRESA;
    end
  end

  if ((new.COD_GRADE > 0) and
      ((coalesce(ID_MOB, 0) > 0) or (coalesce(ID_ECOMMERCE, 0) > 0))) then
  begin
    select first 1 C.COD_BARRA
    from COD_BARRA C
    where C.GRUPO_PROD = new.GRUPO_PROD and
          C.COD_PROD = new.COD_PROD and
          C.COD_EMPRESA = new.COD_EMPRESA and
          C.COD_GRADE = new.COD_GRADE
      into :NFAB;

    if (trim(coalesce(NFAB, '')) <> '') then
      new.NUM_FAB_PROD = trim(NFAB);
  end
end;
|/BLOCO|

INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, FORM, ATIVO, SENHA_GERENTE, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('BOL043', :COD_EMPRESA, 'BT ALTERAR BOLETO', 5, 'FRMCADBOLETOS', 1, 'N', 'S', CURRENT_DATE);

update RDB$FIELDS set RDB$FIELD_TYPE = 16, RDB$FIELD_LENGTH = 8, RDB$CHARACTER_LENGTH = NULL where RDB$FIELD_NAME = (select rdb$field_source from rdb$relation_fields where rdb$relation_name = 'FORMPAGAMENTO' and rdb$field_name = 'INTERM_NUMVEND');

INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, SENHA_GERENTE, FORM, ATIVO, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('RNV012', :COD_EMPRESA, 'RENAVE ENTRADA CONSIGNADO VEICULO EMPLACADO', 6, 'N', '.', 1, 'S', CURRENT_DATE);
INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, SENHA_GERENTE, FORM, ATIVO, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('RNV013', :COD_EMPRESA, 'RENAVE CANCELAMENTO CONSIGNADO VEICULO EMPLACADO', 6, 'S', '.', 1, 'S', CURRENT_DATE);

INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, SENHA_GERENTE, FORM, ATIVO, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('RNV014', :COD_EMPRESA, 'RENAVE ENTRADA VEICULO EMPLACADO', 6, 'N', '.', 1, 'S', CURRENT_DATE);
INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, SENHA_GERENTE, FORM, ATIVO, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('RNV015', :COD_EMPRESA, 'RENAVE CANCELAR ENTRADA VEICULO EMPLACADO', 6, 'S', '.', 1, 'S', CURRENT_DATE);

INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, SENHA_GERENTE, FORM, ATIVO, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('RNV016', :COD_EMPRESA, 'RENAVE SAIDA VEICULO EMPLACADO', 6, 'N', '.', 1, 'S', CURRENT_DATE);
INSERT INTO TABELA_PROCESSOS (COD_PROCESSO, COD_EMPRESA, NOME_PROCESSO, NIVEL_PROCESSO, SENHA_GERENTE, FORM, ATIVO, GRAVAR_AUDITORIA, DATA_MOD_CAD) VALUES ('RNV017', :COD_EMPRESA, 'RENAVE CANCELAR SAIDA VEICULO EMPLACADO', 6, 'N', '.', 1, 'S', CURRENT_DATE);

|BLOCO|
create or alter procedure DEVOLUCAO_SUBGRUPO (
    PNPED integer,
    PTIPO_VENDA char(3),
    PCOD_EMPRESA integer,
    PSUB_G_PROD integer)
returns (
    TIPO char(3),
    NPED integer,
    TIPO_VENDA char(3),
    COD_EMPRESA integer,
    DATA timestamp,
    VALOR_DEV double precision,
    QUANT_DEV double precision,
    SUB_GRUPO_PROD integer)
as
begin
  /* Procedure Text */
  select 'DEV' as tipo,
  coalesce(dev.cod_venda, 0) nped, coalesce(dev.tipo_venda, '') tipo_venda, dev.cod_empresa, dev.data,
  pr.sub_g_prod,
  sum(case when(coalesce(dev.valor_tot, 0) > 0) then coalesce(dev.valor_tot, 0) else coalesce((dev.valor * dev.quant), 0) end) valor_dev,
  count(distinct(dev.sequencia)) quant_dev
  from devolucao dev
  inner join produtos pr on pr.grupo_prod = dev.grupo_prod and pr.cod_prod = dev.cod_prod and pr.cod_empresa = dev.cod_empresa
  where coalesce(dev.cod_venda, 0) = :pnped
  and dev.tipo_venda = :ptipo_venda
  and dev.cod_empresa = :pcod_empresa
  and pr.sub_g_prod = :psub_g_prod
  group by 1, 2, 3, 4, 5, 6
  into :tipo, :nped, :tipo_venda, :cod_empresa, :data, :sub_grupo_prod, :valor_dev, :quant_dev;
  suspend;
end;
|/BLOCO|

|BLOCO|
create or alter procedure DEVOLUCAO_MARCA (
    PNPED integer,
    PTIPO_VENDA char(3),
    PCOD_EMPRESA integer,
    PCOD_MARCA integer)
returns (
    TIPO char(3),
    NPED integer,
    TIPO_VENDA char(3),
    COD_EMPRESA integer,
    DATA timestamp,
    VALOR_DEV double precision,
    QUANT_DEV double precision,
    COD_MARCA integer)
as
begin
  /* Procedure Text */
  select 'DEV' as tipo,
  coalesce(dev.cod_venda, 0) nped, coalesce(dev.tipo_venda, '') tipo_venda, dev.cod_empresa, dev.data,
  pr.cod_marca,
  sum(case when(coalesce(dev.valor_tot, 0) > 0) then coalesce(dev.valor_tot, 0) else coalesce((dev.valor * dev.quant), 0) end) valor_dev,
  count(distinct(dev.sequencia)) quant_dev  from devolucao dev
  inner join produtos pr on pr.grupo_prod = dev.grupo_prod and pr.cod_prod = dev.cod_prod and pr.cod_empresa = dev.cod_empresa
  where coalesce(dev.cod_venda, 0) = :pnped
  and dev.tipo_venda = :ptipo_venda
  and dev.cod_empresa = :pcod_empresa
  and pr.cod_marca = :pcod_marca
  group by 1, 2, 3, 4, 5, 6
  into :tipo, :nped, :tipo_venda, :cod_empresa, :data, :cod_marca, :valor_dev, :quant_dev;
  suspend;
end;
|/BLOCO|

update RDB$FIELDS set RDB$FIELD_LENGTH = 14, RDB$CHARACTER_LENGTH = 14 where RDB$FIELD_NAME = (select b.rdb$field_name from rdb$relation_fields a inner join rdb$fields b on a.rdb$field_source = b.rdb$field_name where a.rdb$relation_name = 'RNV_ESTOQUE_ENTRADA' and a.rdb$field_name = 'VEND_NUMERODOCUMENTO');