CREATE TABLE NFSE (
    ID               CHAR(36) NOT NULL,
    COD_EMPRESA      INTEGER NOT NULL,
    SEQID            INTEGER NOT NULL,
    COD_CLIENTE      INTEGER,
    INTERMEDIARIO_ID INTEGER,
    DEST_IBSCBS_ID   INTEGER,
    OP_INTERNA_ID    CHAR(36),
    COD_SERVICO      INTEGER,
    LAYOUT_NFSE      SMALLINT NOT NULL CHECK (LAYOUT_NFSE IN (0,1,2)),
    SITUACAO         SMALLINT NOT NULL,           
    NATUREZA_EMISSAO SMALLINT NOT NULL CHECK (NATUREZA_EMISSAO IN (0,1,2)),
    VERAPLIC         VARCHAR(20),
    TPAMB            SMALLINT CHECK ((TPAMB IS NULL) OR (TPAMB IN (1,2))),
    DHEMI            TIMESTAMP,
    SERIE            VARCHAR(5),
    NDPS             INTEGER,
    DCOMPET          TIMESTAMP,
    CLOCPRESTACAO    INTEGER,
    FINNFSE          INTEGER DEFAULT 0 NOT NULL CHECK (FINNFSE = 0),
    CINDOP           VARCHAR(6),
    TPOPER           SMALLINT CHECK (TPOPER IN (1, 2, 3, 4, 5)),
    TPENTEGOV        SMALLINT CHECK ((TPENTEGOV IS NULL) OR (TPENTEGOV IN (1, 2, 3, 4))),
    INDDEST          SMALLINT NOT NULL CHECK (INDDEST IN (0, 1)),
    CCNAE            CHAR(7),
    CLC116           CHAR(5),
    CTRIBNAC         VARCHAR(6),
    CTRIBMUN         VARCHAR(3),
    XDESCSERV        VARCHAR(2000),
    CNBS             VARCHAR(9),
    VSERV            NUMERIC_13_2,
    VDESCINCOND      NUMERIC_13_2,
    TRIBISSQN        SMALLINT CHECK ((TRIBISSQN IS NULL) OR (TRIBISSQN IN (1,2,3,4))),
    TPRETISSQN       SMALLINT CHECK ((TPRETISSQN IS NULL) OR (TPRETISSQN IN (1,2,3))),
    ISS_PALIQ        NUMERIC_3_4,
    ISS_VBC          NUMERIC_13_2,
    VISS             NUMERIC_13_2,
    PC_CST           VARCHAR(2),
    PC_VBCPISCOFINS  NUMERIC_13_2,
    PC_PALIQPIS      NUMERIC_3_4,
    PC_PALIQCOFINS   NUMERIC_3_4,
    PC_VPIS          NUMERIC_13_2,
    PC_VCOFINS       NUMERIC_13_2,
    TPRETPISCOFINS   SMALLINT,
    VRETIRRF         NUMERIC_13_2,
    VRETCSLL         NUMERIC_13_2,
    VRETCP           NUMERIC_13_2,
    VRETPIS          NUMERIC_13_2,
    VRETCOFINS       NUMERIC_13_2,
    PTOTTRIBFED      NUMERIC_3_4,
    PTOTTRIBEST      NUMERIC_3_4,
    PTOTTRIBMUN      NUMERIC_3_4,
    INDTOTTRIB       SMALLINT NOT NULL CHECK (INDTOTTRIB IN (0,1)),
    PTOTTRIBSN       NUMERIC_3_4,    
    NLOTE            VARCHAR(16),
    NPROTOCOLO       VARCHAR(60),
    CHAVE_NFSE       VARCHAR(50),
    DHPROC           TIMESTAMP,
    CSTAT            VARCHAR(4),
    NNFSE            BIGINT,
    NDFSE            BIGINT,
    VLIQ             NUMERIC_13_2,
    VTOTNF           NUMERIC_13_2,
    PREDUTOR         NUMERIC_3_4,
    VTOTALRET        NUMERIC_13_2,
    CVERIFICACAO     VARCHAR(16),
    CANC_ORIGEM      SMALLINT,
    DHCANC           TIMESTAMP,
    DATA_CADASTRO    TIMESTAMP NOT NULL,
    DATA_ALTERACAO   TIMESTAMP NOT NULL,
    CONSTRAINT PK_NFSE PRIMARY KEY (ID),
    CONSTRAINT FK_NFSE_EMP FOREIGN KEY (COD_EMPRESA) REFERENCES EMPRESA (COD_EMPRESA) ON UPDATE CASCADE,
    CONSTRAINT FK_NFSE_CLIENTE FOREIGN KEY (COD_CLIENTE, COD_EMPRESA) REFERENCES CLIENTES (COD_CLIENTE, COD_EMPRESA) ON UPDATE CASCADE,
    CONSTRAINT FK_NFSE_INTERMEDIARIO FOREIGN KEY (INTERMEDIARIO_ID, COD_EMPRESA) REFERENCES CLIENTES (COD_CLIENTE, COD_EMPRESA) ON UPDATE CASCADE,
    CONSTRAINT FK_NFSE_DEST_IBSCBS FOREIGN KEY (DEST_IBSCBS_ID, COD_EMPRESA) REFERENCES CLIENTES (COD_CLIENTE, COD_EMPRESA) ON UPDATE CASCADE,
    CONSTRAINT FK_NFSE_OP_INTERNA FOREIGN KEY (OP_INTERNA_ID) REFERENCES OP_INTERNAS (ID) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT FK_NFSE_TIPOSERVICO FOREIGN KEY (COD_SERVICO) REFERENCES TIPO_SERVICO (COD_SERVICO) ON UPDATE CASCADE
);

CREATE UNIQUE INDEX IDX_NFSE_SEQ ON NFSE (SEQID, COD_EMPRESA);

CREATE INDEX IDX_NFSE_CHACESSO ON NFSE (CHAVE_NFSE);
CREATE INDEX IDX_NFSE_DCOMPET ON NFSE (DCOMPET);
CREATE INDEX IDX_NFSE_DHEMI ON NFSE (DHEMI);

CREATE TABLE NFSE_PART (
    ID          CHAR(36) NOT NULL,
    TIPO_PART   SMALLINT NOT NULL CHECK (TIPO_PART IN (1, 2, 3, 4)),
    CPFCNPJ     VARCHAR(14),
    NIF         VARCHAR(40),
    CNAONIF     SMALLINT CHECK ((CNAONIF IS NULL) OR (CNAONIF IN (0, 1, 2))),
    IM          VARCHAR(15),
    XNOME       VARCHAR(150),
    FONE        VARCHAR(20),
    EMAIL       VARCHAR(80),
    CMUN        INTEGER,
    CEP         VARCHAR(8),
    XLGR        VARCHAR(255),
    NRO         VARCHAR(60),
    XCPL        VARCHAR(156),
    XBAIRRO     VARCHAR(60),
    CONSTRAINT PK_NFSE_PART PRIMARY KEY (ID),
    CONSTRAINT FK_NFSE_PART FOREIGN KEY (ID) REFERENCES NFSE (ID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE NFSE_DOC (
    ID          CHAR(36) NOT NULL,
    TIPO_DOC    SMALLINT NOT NULL,
    DATA_EVENTO TIMESTAMP NOT NULL,
    DOC         BLOB SUB_TYPE 1 SEGMENT SIZE 4096,
    CONSTRAINT PK_NFSE_DOC PRIMARY KEY (ID, TIPO_DOC),
    CONSTRAINT FK_NFSE_DOC FOREIGN KEY (ID) REFERENCES NFSE (ID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE NFSE_NFSEREF (
    ID    CHAR(36) NOT NULL,
    CHAVE VARCHAR(50) NOT NULL,                                                                      
    CONSTRAINT PK_NFSE_NFSEREF PRIMARY KEY (ID, CHAVE),
    CONSTRAINT FK_NFSE_NFSEREF FOREIGN KEY (ID) REFERENCES NFSE (ID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE INDEX IDX_NFSE_NFSEREF ON NFSE_NFSEREF (CHAVE);

CREATE TABLE NFSE_HISTORICO (
    NFSE_ID     CHAR(36) NOT NULL,
    SEQID       INTEGER NOT NULL,
    DATA_EVENTO TIMESTAMP NOT NULL,
    SITUACAO    SMALLINT NOT NULL,
    TIPO_EVENTO SMALLINT NOT NULL,
    DESCRICAO   VARCHAR(500),
    CONSTRAINT PK_NFSE_HISTORICO PRIMARY KEY (NFSE_ID, SEQID),
    CONSTRAINT FK_NFSE_HISTORICO FOREIGN KEY (NFSE_ID) REFERENCES NFSE (ID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE NFSE_EVENTOS (
    ID            CHAR(36) NOT NULL,
    NFSE_ID       CHAR(36) NOT NULL,
    TIPO_EVENTO   SMALLINT NOT NULL,
    DATA_EVENTO   TIMESTAMP NOT NULL,
    SITUACAO      SMALLINT NOT NULL,
    VERAPLIC      VARCHAR(20),
    CMOTIVO       VARCHAR(60),
    XMOTIVO       VARCHAR(255),
    DH_PROC       TIMESTAMP,
    NSEQEVENTO    SMALLINT,
    CONSTRAINT PK_NFSE_EVENTOS PRIMARY KEY (ID),
    CONSTRAINT FK_NFSE_EVENTOS FOREIGN KEY (NFSE_ID) REFERENCES NFSE (ID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE NFSE_SUBST (
    ID            CHAR(36) NOT NULL,
    SUBST_ID      CHAR(36),
    CHAVE         VARCHAR(50),
    CMOTIVO       VARCHAR(16),
    XMOTIVO       VARCHAR(255),
    SERIE         VARCHAR(5),
    NDPS          INTEGER,
    NNFSE         BIGINT,
    NLOTE         VARCHAR(16),
    CVERIFICACAO  VARCHAR(16),
    CONSTRAINT PK_NFSE_SUBST PRIMARY KEY (ID),
    CONSTRAINT FK_NFSE_SUBST FOREIGN KEY (ID) REFERENCES NFSE (ID) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_NFSE_SUBST_SUBST FOREIGN KEY (SUBST_ID) REFERENCES NFSE (ID) ON UPDATE CASCADE
);

CREATE TABLE NFSE_OS (
    ID           INTEGER NOT NULL,
    NFSE_ID      CHAR(36) NOT NULL,
    NPED         INTEGER NOT NULL,
    TIPO         CHAR(3) NOT NULL,
    COD_EMPRESA  INTEGER NOT NULL,     
    VSERV        NUMERIC_13_2 NOT NULL,
    VDESCINCOND  NUMERIC_13_2 NOT NULL,     
    VRETIRRF     NUMERIC_13_2 NOT NULL,
    VRETCSLL     NUMERIC_13_2 NOT NULL,
    VRETCP       NUMERIC_13_2 NOT NULL,
    VRETPIS      NUMERIC_13_2 NOT NULL,
    VRETCOFINS   NUMERIC_13_2 NOT NULL,
    VRETISS      NUMERIC_13_2 NOT NULL,
    CONSTRAINT PK_NFSE_OS PRIMARY KEY (ID),
    CONSTRAINT FK_NFSE_OS FOREIGN KEY (NFSE_ID) REFERENCES NFSE (ID) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_NFSE_PEDVENDA FOREIGN KEY (NPED, TIPO, COD_EMPRESA) REFERENCES PEDVENDA (NPED, TIPO, COD_EMPRESA) ON UPDATE CASCADE
);

ALTER TABLE PEDVENDA_SERV ADD NFSE_ID CHAR(36);
ALTER TABLE PEDVENDA_SERV ADD CONSTRAINT FK_PEDVENDA_SERV_NFSE FOREIGN KEY (NFSE_ID) REFERENCES NFSE (ID) ON UPDATE CASCADE;
ALTER TABLE TIPOSERVICONFSE ADD ALIQ_CP_RET NUMERIC_3_4;
ALTER TABLE TIPO_SERVICO ADD CINDOP CHAR(6);
ALTER TABLE TIPO_SERVICO ADD GRUPO_FISCAL_IBSCBS CHAR(36);
ALTER TABLE TIPO_SERVICO ADD CONSTRAINT FK_TIPO_SERVICO_GRPFSCL_IBSCBS FOREIGN KEY (GRUPO_FISCAL_IBSCBS) REFERENCES GRUPOS_FISCAIS (ID) ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE CLIENTES ADD RET_FED_NFS_SET SMALLINT;

CREATE TABLE IBPT_V2 (
  ID              INTEGER NOT NULL,
  CODIGO          VARCHAR(16) NOT NULL,
  UF              CHAR(2) NOT NULL,
  EX              INTEGER NOT NULL,                                                   
  TIPO            VARCHAR(50) NOT NULL,
  DESCRICAO       VARCHAR(150) NOT NULL,
  NACIONAL        NUMERIC_11_2 NOT NULL,
  ESTADUAL        NUMERIC_11_2 NOT NULL,
  IMPORTADO       NUMERIC_11_2 NOT NULL,
  MUNICIPAL       NUMERIC_11_2 NOT NULL,
  VIGENCIAINICIO  TIMESTAMP NOT NULL,
  VIGENCIAFIM     TIMESTAMP,
  CHAVE           VARCHAR(50),
  VERSAO          VARCHAR(50),
  CONSTRAINT PK_IBPT_V2 PRIMARY KEY (ID)
);

CREATE INDEX IDX_IBPT_V2 ON IBPT_V2 (CODIGO, UF, TIPO);
CREATE INDEX IDX_IBPT_V2_DATA ON IBPT_V2 (CODIGO, UF, TIPO, VIGENCIAINICIO, VIGENCIAFIM);
CREATE INDEX IDX_IBPT_CHV_VER ON IBPT_V2 (CHAVE, VERSAO, TIPO);
CREATE SEQUENCE SEQ_IBPT_V2;

CREATE TABLE NFS_FISCAL_CORREL (
  ID           INTEGER NOT NULL,
  CLC116       CHAR(5) NOT NULL,
  CNBS         CHAR(9) NOT NULL,
  CINDOP       CHAR(6) NOT NULL,
  CCLASSTRIB   CHAR(6) NOT NULL,
  CONSTRAINT PK_NFS_FISCAL_CORREL PRIMARY KEY (ID)
);

CREATE INDEX IDX_NFS_FISCAL_CORREL_CLC116 ON NFS_FISCAL_CORREL (CLC116);

CREATE TABLE NFS_FISCAL_CINDOP (
  CINDOP      CHAR(6) NOT NULL,
  DESCRICAO   VARCHAR(120) NOT NULL,
  CONSTRAINT PK_NFS_FISCAL_CINDOP PRIMARY KEY (CINDOP)
);

CREATE TABLE NFS_FISCAL_CTRIBNAC (
  CTRIBNAC    CHAR(6) NOT NULL,
  DESCRICAO   VARCHAR(500) NOT NULL,
  CONSTRAINT PK_NFS_FISCAL_CTRIBNAC PRIMARY KEY (CTRIBNAC)
);

--|BLOCO|
CREATE OR ALTER VIEW VW_RPS_NFSE_LEGADO(
    NOME_CLIENTE,
    NPED,
    TIPO,
    ALIQ_ISS,
    NFS_SERVICO,
    CNAE_SERV,
    VL_LIQ,
    VALORNF,
    CIDADE,
    COD_RPS,
    N_NF,
    COD_EMPRESA,
    DATA_FECH,
    STATUS_NFSE,
    ISS_RETIDO,
    CTISS,
    CTRIBNAC,
    CTRIBMUN,
    CNBS,
    NFSE_NACIONAL,
    MODELO_NFSE,
    EMISSAO_RPS,
    COD_CLIENTE,
    CODIGO_VERWSNFSE,
    NFS_SERVICO_TS,
    IRRF_SERVICO,
    ISSRET_SERVICO,
    PISRF_SERVICO,
    COFINSRF_SERVICO,
    CSSLRF_SERVICO,
    BRUTO)
AS
--Autorizadas versao nao nacional
select clientes.nome_cliente, pedvenda.nped, pedvenda.tipo, pedvenda_serv.aliq_iss,
       pedvenda_serv.nfs_servico, pedvenda_serv.cnae_serv,
       sum(pedvenda_serv.valor_tot_serv + coalesce(pedvenda_serv.rateio_acresc, 0) - pedvenda_serv.rateio_desc) vl_liq,
       sum(pedvenda_serv.valor_nfse) as valornf, clientes.cidade, pedvenda_serv.cod_rps, pedvenda_serv.n_nf, pedvenda_serv.cod_empresa,
       pedvenda.data_fech, pedvenda_serv.status_nfse, pedvenda_serv.iss_retido, pedvenda_serv.ctiss,
       pedvenda_serv.ctribnac, pedvenda_serv.ctribmun, pedvenda_serv.cnbs, 0 nfse_nacional, pedvenda_serv.modelo_nfse,
       pedvenda_serv.emissao_rps, pedvenda.cod_cliente, pedvenda_serv.codigo_verwsnfse, tipo_servico.nfs_servico nfs_servico_ts,
       sum(pedvenda_serv.irrf_servico) as irrf_servico,
       sum(pedvenda_serv.issret_servico) as issret_servico,
       sum(pedvenda_serv.pisrf_servico) as pisrf_servico,
       sum(pedvenda_serv.cofinsrf_servico) as cofinsrf_servico,
       sum(pedvenda_serv.csslrf_servico) as csslrf_servico,
       sum(pedvenda_serv.valor_b_nfse) as bruto
from pedvenda_serv
  inner join tipo_servico on tipo_servico.cod_servico = pedvenda_serv.cod_servico
  inner join pedvenda on pedvenda_serv.nped = pedvenda.nped and
        pedvenda_serv.tipo = pedvenda.tipo and
        pedvenda_serv.cod_empresa = pedvenda.cod_empresa
  inner join clientes on pedvenda.cod_cliente = clientes.cod_cliente and
        pedvenda.cod_empresa = clientes.cod_empresa
  inner join empresa on empresa.cod_empresa = pedvenda_serv.cod_empresa
where pedvenda.tipo = 'OS' and pedvenda.status_ped = 'FECHADA'
  and pedvenda_serv.valor_tot_serv <> 0 and coalesce(pedvenda_serv.status, '') <> 'CANCELADO' and pedvenda.ativo = 1
  and pedvenda_serv.n_nf is not null and pedvenda_serv.n_nf > 0
  and coalesce(pedvenda_serv.nfse_nacional, 0) <> 1
  and pedvenda_serv.nfse_id is null
group by nome_cliente, nped, tipo, aliq_iss, nfs_servico, cnae_serv, cidade, cod_rps, n_nf, cod_empresa, data_fech, status_nfse, iss_retido, ctiss,
  ctribnac, ctribmun, cnbs, nfse_nacional, modelo_nfse, emissao_rps, cod_cliente, codigo_verwsnfse, nfs_servico_ts
union   
--Nao autorizadas padrao nacional desativado
select clientes.nome_cliente, pedvenda.nped, pedvenda.tipo, iif(cs.value1_f = 1, empresa.aliq_simples_iss, tipo_servico.aliq_iss) aliq_iss,
       tipo_servico.nfs_servico, tipo_servico.cnae_serv,
       sum(pedvenda_serv.valor_tot_serv + coalesce(pedvenda_serv.rateio_acresc, 0) - pedvenda_serv.rateio_desc) vl_liq,
       sum(pedvenda_serv.valor_nfse) as valornf, clientes.cidade, pedvenda_serv.cod_rps, pedvenda_serv.n_nf, pedvenda_serv.cod_empresa,
       pedvenda.data_fech, pedvenda_serv.status_nfse,
       case
         when coalesce(clientes.iss_retido, 0) <> 0 then clientes.iss_retido
         else tipo_servico.iss_retido
       end as iss_retido,
       tipo_servico.ctiss,
       tipo_servico.ctribnac, tipo_servico.ctribmun, tipo_servico.cnbs, 0 nfse_nacional, pedvenda_serv.modelo_nfse,
       pedvenda_serv.emissao_rps, pedvenda.cod_cliente, pedvenda_serv.codigo_verwsnfse, tipo_servico.nfs_servico nfs_servico_ts,
       sum(pedvenda_serv.irrf_servico) as irrf_servico,
       sum(pedvenda_serv.issret_servico) as issret_servico,
       sum(pedvenda_serv.pisrf_servico) as pisrf_servico,
       sum(pedvenda_serv.cofinsrf_servico) as cofinsrf_servico,
       sum(pedvenda_serv.csslrf_servico) as csslrf_servico,
       sum(pedvenda_serv.valor_b_nfse) as bruto
from pedvenda_serv
  inner join tipo_servico on tipo_servico.cod_servico = pedvenda_serv.cod_servico
  inner join pedvenda on pedvenda_serv.nped = pedvenda.nped and
        pedvenda_serv.tipo = pedvenda.tipo and
        pedvenda_serv.cod_empresa = pedvenda.cod_empresa
  inner join clientes on pedvenda.cod_cliente = clientes.cod_cliente and
        pedvenda.cod_empresa = clientes.cod_empresa
  inner join empresa on empresa.cod_empresa = pedvenda_serv.cod_empresa
  left join config_sistema cs on cs.chave = 'nfse_simples_nacional_aliq' and
        cs.cod_empresa = empresa.cod_empresa
  left join config_sistema cn on cn.chave = 'nfse_config' and
        cn.cod_empresa = empresa.cod_empresa
where pedvenda.tipo = 'OS' and pedvenda.status_ped = 'FECHADA'
  and pedvenda_serv.valor_tot_serv <> 0 and coalesce(pedvenda_serv.status, '') <> 'CANCELADO' and pedvenda.ativo = 1
  and coalesce(pedvenda_serv.n_nf, 0) = 0
  and coalesce(pedvenda_serv.nfse_nacional, 0) <> 1
  and coalesce(cn.value1_f, 0) = 0
  and pedvenda_serv.nfse_id is null
group by nome_cliente, nped, tipo, aliq_iss, nfs_servico, cnae_serv, cidade, cod_rps, n_nf, cod_empresa, data_fech, status_nfse, iss_retido, ctiss,
  ctribnac, ctribmun, cnbs, nfse_nacional, modelo_nfse, emissao_rps, cod_cliente, codigo_verwsnfse, nfs_servico_ts
union
--Padrao nacional autorizadas
select clientes.nome_cliente, pedvenda.nped, pedvenda.tipo, pedvenda_serv.aliq_iss,
       null nfs_servico, null cnae_serv,
       sum(pedvenda_serv.valor_tot_serv + coalesce(pedvenda_serv.rateio_acresc, 0) - pedvenda_serv.rateio_desc) vl_liq,
       sum(pedvenda_serv.valor_nfse) as valornf, clientes.cidade, pedvenda_serv.cod_rps, pedvenda_serv.n_nf, pedvenda_serv.cod_empresa,
       pedvenda.data_fech, pedvenda_serv.status_nfse, pedvenda_serv.iss_retido, null ctiss,
       pedvenda_serv.ctribnac, pedvenda_serv.ctribmun, pedvenda_serv.cnbs, pedvenda_serv.nfse_nacional, pedvenda_serv.modelo_nfse,
       pedvenda_serv.emissao_rps, pedvenda.cod_cliente, pedvenda_serv.codigo_verwsnfse, tipo_servico.nfs_servico nfs_servico_ts,
       sum(pedvenda_serv.irrf_servico) as irrf_servico,
       sum(pedvenda_serv.issret_servico) as issret_servico,
       sum(pedvenda_serv.pisrf_servico) as pisrf_servico,
       sum(pedvenda_serv.cofinsrf_servico) as cofinsrf_servico,
       sum(pedvenda_serv.csslrf_servico) as csslrf_servico,
       sum(pedvenda_serv.valor_b_nfse) as bruto
from pedvenda_serv
  inner join tipo_servico on tipo_servico.cod_servico = pedvenda_serv.cod_servico
  inner join pedvenda on pedvenda_serv.nped = pedvenda.nped and
        pedvenda_serv.tipo = pedvenda.tipo and
        pedvenda_serv.cod_empresa = pedvenda.cod_empresa
  inner join clientes on pedvenda.cod_cliente = clientes.cod_cliente and
        pedvenda.cod_empresa = clientes.cod_empresa
  inner join empresa on empresa.cod_empresa = pedvenda_serv.cod_empresa
where pedvenda.tipo = 'OS' and pedvenda.status_ped = 'FECHADA'
  and pedvenda_serv.valor_tot_serv <> 0 and coalesce(pedvenda_serv.status, '') <> 'CANCELADO' and pedvenda.ativo = 1
  and pedvenda_serv.n_nf is not null and pedvenda_serv.n_nf > 0
  and pedvenda_serv.nfse_nacional = 1
  and pedvenda_serv.nfse_id is null
group by nome_cliente, nped, tipo, aliq_iss, nfs_servico, cnae_serv, cidade, cod_rps, n_nf, cod_empresa, data_fech, status_nfse, iss_retido, ctiss,
  ctribnac, ctribmun, cnbs, nfse_nacional, modelo_nfse, emissao_rps, cod_cliente, codigo_verwsnfse, nfs_servico_ts
union   
--Nao autorizadas PADRAO NACIONAL ATIVADO
select clientes.nome_cliente, pedvenda.nped, pedvenda.tipo, iif(cs.value1_f = 1, empresa.aliq_simples_iss, tipo_servico.aliq_iss) aliq_iss,
       null nfs_servico, null cnae_serv,
       sum(pedvenda_serv.valor_tot_serv + coalesce(pedvenda_serv.rateio_acresc, 0) - pedvenda_serv.rateio_desc) vl_liq,
       sum(pedvenda_serv.valor_nfse) as valornf, clientes.cidade, pedvenda_serv.cod_rps, pedvenda_serv.n_nf, pedvenda_serv.cod_empresa,
       pedvenda.data_fech, pedvenda_serv.status_nfse,
       case
         when coalesce(clientes.iss_retido, 0) <> 0 then clientes.iss_retido
         else tipo_servico.iss_retido
       end as iss_retido,
       null ctiss,
       tipo_servico.ctribnac, tipo_servico.ctribmun, tipo_servico.cnbs, 1 nfse_nacional, pedvenda_serv.modelo_nfse,
       pedvenda_serv.emissao_rps, pedvenda.cod_cliente, pedvenda_serv.codigo_verwsnfse, tipo_servico.nfs_servico nfs_servico_ts,
       sum(pedvenda_serv.irrf_servico) as irrf_servico,
       sum(pedvenda_serv.issret_servico) as issret_servico,
       sum(pedvenda_serv.pisrf_servico) as pisrf_servico,
       sum(pedvenda_serv.cofinsrf_servico) as cofinsrf_servico,
       sum(pedvenda_serv.csslrf_servico) as csslrf_servico,
       sum(pedvenda_serv.valor_b_nfse) as bruto
from pedvenda_serv
  inner join tipo_servico on tipo_servico.cod_servico = pedvenda_serv.cod_servico
  inner join pedvenda on pedvenda_serv.nped = pedvenda.nped and
        pedvenda_serv.tipo = pedvenda.tipo and
        pedvenda_serv.cod_empresa = pedvenda.cod_empresa
  inner join clientes on pedvenda.cod_cliente = clientes.cod_cliente and
        pedvenda.cod_empresa = clientes.cod_empresa
  inner join empresa on empresa.cod_empresa = pedvenda_serv.cod_empresa
  left join config_sistema cs on cs.chave = 'nfse_simples_nacional_aliq' and
        cs.cod_empresa = empresa.cod_empresa
  left join config_sistema cn on cn.chave = 'nfse_config' and
        cn.cod_empresa = empresa.cod_empresa and cn.value1_f = 1
where pedvenda.tipo = 'OS' and pedvenda.status_ped = 'FECHADA'
  and pedvenda_serv.valor_tot_serv <> 0 and coalesce(pedvenda_serv.status, '') <> 'CANCELADO' and pedvenda.ativo = 1
  and coalesce(pedvenda_serv.n_nf, 0) = 0
  and coalesce(pedvenda_serv.nfse_nacional, coalesce(cn.value1_f, 0)) = 1
  and pedvenda_serv.nfse_id is null
group by nome_cliente, nped, tipo, aliq_iss, nfs_servico, cnae_serv, cidade, cod_rps, n_nf, cod_empresa, data_fech, status_nfse, iss_retido, ctiss,
  ctribnac, ctribmun, cnbs, nfse_nacional, modelo_nfse, emissao_rps, cod_cliente, codigo_verwsnfse, nfs_servico_ts
;
--|/BLOCO|

ALTER TABLE RTC_CLASSIFICACAO_TRIBUTARIA ADD CLTR_DATA_ATUALIZACAO TIMESTAMP;

update RDB$RELATION_FIELDS set RDB$NULL_FLAG = 1  where (RDB$FIELD_NAME = 'CLTR_IND_GCREDPRESOPER') and (RDB$RELATION_NAME = 'RTC_CLASSIFICACAO_TRIBUTARIA');
update RDB$RELATION_FIELDS set RDB$NULL_FLAG = 1  where (RDB$FIELD_NAME = 'CLTR_IND_GMONOPADRAO') and (RDB$RELATION_NAME = 'RTC_CLASSIFICACAO_TRIBUTARIA');
update RDB$RELATION_FIELDS set RDB$NULL_FLAG = 1  where (RDB$FIELD_NAME = 'CLTR_IND_GMONORETEN') and (RDB$RELATION_NAME = 'RTC_CLASSIFICACAO_TRIBUTARIA');
update RDB$RELATION_FIELDS set RDB$NULL_FLAG = 1  where (RDB$FIELD_NAME = 'CLTR_IND_GMONORET') and (RDB$RELATION_NAME = 'RTC_CLASSIFICACAO_TRIBUTARIA');
update RDB$RELATION_FIELDS set RDB$NULL_FLAG = 1  where (RDB$FIELD_NAME = 'CLTR_IND_GMONODIF') and (RDB$RELATION_NAME = 'RTC_CLASSIFICACAO_TRIBUTARIA');
update RDB$RELATION_FIELDS set RDB$NULL_FLAG = 1  where (RDB$FIELD_NAME = 'CLTR_IND_GESTORNOCRED') and (RDB$RELATION_NAME = 'RTC_CLASSIFICACAO_TRIBUTARIA');
update RDB$RELATION_FIELDS set RDB$NULL_FLAG = 1 where (RDB$FIELD_NAME = 'SITR_IND_GIBSCBS') and (RDB$RELATION_NAME = 'RTC_SITUACAO_TRIBUTARIA');
update RDB$RELATION_FIELDS set RDB$NULL_FLAG = 1 where (RDB$FIELD_NAME = 'SITR_IND_GIBSCBSMONO') and (RDB$RELATION_NAME = 'RTC_SITUACAO_TRIBUTARIA');
update RDB$RELATION_FIELDS set RDB$NULL_FLAG = 1 where (RDB$FIELD_NAME = 'SITR_IND_GRED') and (RDB$RELATION_NAME = 'RTC_SITUACAO_TRIBUTARIA');
update RDB$RELATION_FIELDS set RDB$NULL_FLAG = 1 where (RDB$FIELD_NAME = 'SITR_IND_GDIF') and (RDB$RELATION_NAME = 'RTC_SITUACAO_TRIBUTARIA');
update RDB$RELATION_FIELDS set RDB$NULL_FLAG = 1 where (RDB$FIELD_NAME = 'SITR_IND_GTRANSFCRED') and (RDB$RELATION_NAME = 'RTC_SITUACAO_TRIBUTARIA');
update RDB$RELATION_FIELDS set RDB$NULL_FLAG = 1 where (RDB$FIELD_NAME = 'SITR_IND_GCREDPRESIBSZFM') and (RDB$RELATION_NAME = 'RTC_SITUACAO_TRIBUTARIA');
update RDB$RELATION_FIELDS set RDB$NULL_FLAG = 1 where (RDB$FIELD_NAME = 'SITR_IND_GAJUSTECOMPET') and (RDB$RELATION_NAME = 'RTC_SITUACAO_TRIBUTARIA');

CREATE TABLE REGRAS_REDBENEF_PC (
  ID                 CHAR(36) NOT NULL,
  SEQID              INTEGER NOT NULL,
  DESCRICAO          VARCHAR(64) NOT NULL,
  CST                CHAR(2) NOT NULL,
  PRED               NUMERIC_3_4 NOT NULL, 
  IND_AJ             SMALLINT NOT NULL,
  COD_AJ             SMALLINT NOT NULL,
  DESCR_AJ           VARCHAR(128) NOT NULL,
  INF_COMPL_AJ       VARCHAR(128) NOT NULL,
  COD_CTA            VARCHAR(60) NOT NULL,
  DATA_INI_VIGENCIA  TIMESTAMP NOT NULL,
  DATA_FIM_VIGENCIA  TIMESTAMP DEFAULT NULL,
  ATIVO              SMALLINT DEFAULT 0 NOT NULL,
  CONSTRAINT PK_REGRAS_REDBENEF_PC PRIMARY KEY (ID)
);

CREATE TABLE REGRAS_REDBENEF_PC_EMP (
  REGRA_ID      CHAR(36) NOT NULL,
  COD_EMPRESA   INTEGER NOT NULL,
  CONSTRAINT PK_REGRAS_REDBENEF_PC_EMP PRIMARY KEY (REGRA_ID, COD_EMPRESA),
  CONSTRAINT FK_REGRAS_REDBENEF_PC_EMP FOREIGN KEY (REGRA_ID) REFERENCES REGRAS_REDBENEF_PC(ID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE REGRAS_REDBENEF_PC_NAT_REC (
    REGRA_ID  CHAR(36) NOT NULL,
    NAT_REC   VARCHAR(3) NOT NULL,
    CONSTRAINT PK_REGRAS_REDBENEF_PC_NAT_REC PRIMARY KEY (REGRA_ID, NAT_REC),
    CONSTRAINT FK_REGRAS_REDBENEF_PC_NAT_REC FOREIGN KEY (REGRA_ID) REFERENCES REGRAS_REDBENEF_PC (ID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE REGRAS_REDBENEF_PC_NCM_EXC (
  REGRA_ID  CHAR(36) NOT NULL,
  NCM       VARCHAR(8) NOT NULL,
  CONSTRAINT PK_REGRAS_REDBENEF_PC_NCM_EXC PRIMARY KEY (REGRA_ID, NCM),
  CONSTRAINT FK_REGRAS_REDBENEF_PC_NCM_EXC FOREIGN KEY (REGRA_ID) REFERENCES REGRAS_REDBENEF_PC(ID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE AJ_REDBENEF (
  ID           CHAR(36) NOT NULL,
  CHAVE_DFE    VARCHAR(50) NOT NULL,
  COD_EMPRESA  INTEGER NOT NULL,
  REGRA_ID     CHAR(36) NOT NULL,
  IND_AJ       SMALLINT NOT NULL,
  COD_AJ       SMALLINT NOT NULL,
  DATA_REF     TIMESTAMP NOT NULL,
  CST          CHAR(2) NOT NULL,
  VBC          NUMERIC_11_2 NOT NULL,
  PPIS_AJ      NUMERIC_11_4 NOT NULL,
  VPIS_AJ      NUMERIC_11_2 NOT NULL,
  PCOFINS_AJ   NUMERIC_11_4 NOT NULL,
  VCOFINS_AJ   NUMERIC_11_2 NOT NULL,
  AUTOMATICO   SMALLINT NOT NULL,
  CONSTRAINT PK_AJ_REDBENEF PRIMARY KEY (ID),
  CONSTRAINT FK_AJ_REDBENEF FOREIGN KEY (REGRA_ID) REFERENCES REGRAS_REDBENEF_PC(ID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE INDEX IDX_AJ_REDBENEF_CHV ON AJ_REDBENEF (CHAVE_DFE);
CREATE INDEX IDX_AJ_REDBENEF_DATA ON AJ_REDBENEF (DATA_REF);

ALTER TABLE NOTAFISCAL ADD REDBENEFPC_CALC SMALLINT DEFAULT 0;
ALTER TABLE NFCE ADD REDBENEFPC_CALC SMALLINT DEFAULT 0;
CREATE INDEX IDX_NFCE_CHAVE_NFCE ON NFCE (CHAVE_NFCE);

--|BLOCO|
insert into sped_informacao_complementar
  (cod_inf, cod_empresa, txt, txt_compl, tipo, ativo, ativo_em_nfe, ativo_em_nfce)
select
  (select cod from incrementa_codigo(:cod_empresa, 'SPED_INFORMACAO_COMPLEMENTAR')),
  :cod_empresa,
  'Operação sujeita à redução linear de benefícios da LC 224/2025',
  'Operação sujeita à redução linear de benefícios da LC 224/2025',
  'RED_BENEF_PISCOFIN',
  1,
  'S',
  'S'
from rdb$database 
  left join sped_informacao_complementar s on s.cod_empresa = :cod_empresa and s.tipo = 'RED_BENEF_PISCOFIN'
where s.cod_inf is null
--|/BLOCO|

ALTER TABLE NOTAFISCAL ADD TPIMP SMALLINT;

CREATE TABLE DFE_ALERTAS (
    ID         CHAR(36) NOT NULL,
    CHAVE_DFE  VARCHAR(44) NOT NULL,
    CMSG       SMALLINT,
    XMSG       VARCHAR(255) NOT NULL,
    CONSTRAINT PK_DFE_ALERTAS PRIMARY KEY (ID)
);

CREATE INDEX IDX_DFE_ALERTAS ON DFE_ALERTAS (CHAVE_DFE);

CREATE TABLE NOTAFISCAL_PEND_SEFAZ (
    COD_NF            INTEGER NOT NULL,
    COD_EMPRESA       INTEGER NOT NULL,
    DHEMI             TIMESTAMP NOT NULL,
    STATUS_RESOLUCAO  SMALLINT NOT NULL,
    COD_NF_PEND       INTEGER NOT NULL,
    CONSTRAINT PK_NOTAFISCAL_PEND_SEFAZ PRIMARY KEY (COD_NF, COD_EMPRESA),
    CONSTRAINT FK_NOTAFISCAL_PEND_SEFAZ_CONT FOREIGN KEY (COD_NF, COD_EMPRESA) REFERENCES NOTAFISCAL (COD_NF, COD_EMPRESA) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_NOTAFISCAL_PEND_SEFAZ_PEND FOREIGN KEY (COD_NF_PEND, COD_EMPRESA) REFERENCES NOTAFISCAL (COD_NF, COD_EMPRESA) ON UPDATE CASCADE
);

ALTER TABLE NOTAFISCAL ADD CINDOP VARCHAR(6);

CREATE TABLE RTC_INDICADOR_OPERACAO_IBS_CBS (
    IOIC_ID INTEGER NOT NULL,
    IOIC_CD CHAR(6) NOT NULL,
    IOIC_LOCAL_INCIDENCIA VARCHAR(64) NOT NULL,
    IOIC_INICIO_VIGENCIA TIMESTAMP NOT NULL,
    IOIC_FIM_VIGENCIA TIMESTAMP CHECK (IOIC_FIM_VIGENCIA IS NULL OR IOIC_FIM_VIGENCIA >= IOIC_INICIO_VIGENCIA),
    IOIC_TIPO_OPERACAO VARCHAR(256),
    IOIC_CD_LOCAL_FORNECIMENTO_DFE INTEGER CHECK (IOIC_CD_LOCAL_FORNECIMENTO_DFE BETWEEN 1 AND 28),
    CONSTRAINT PK_RTC_IND_OP_IBS_CBS PRIMARY KEY (IOIC_ID)
);

CREATE INDEX IDX_RTC_IDNOP_CIBS_LCL_INCDNC ON RTC_INDICADOR_OPERACAO_IBS_CBS(IOIC_LOCAL_INCIDENCIA);
CREATE INDEX IDX_RTC_IDNOP_CIBS_IOIC_CD ON RTC_INDICADOR_OPERACAO_IBS_CBS(IOIC_CD);
CREATE INDEX IDX_RTC_IDNOP_CIBS_INI_VIGENCIA ON RTC_INDICADOR_OPERACAO_IBS_CBS(IOIC_INICIO_VIGENCIA);
CREATE INDEX IDX_RTC_IDNOP_CIBS_FIM_VIGENCIA ON RTC_INDICADOR_OPERACAO_IBS_CBS(IOIC_FIM_VIGENCIA);

CREATE TABLE RTC_LISTA_SERVICOS_LC_116 (
  LSLC_CD VARCHAR(5) NOT NULL,
  LSLC_DESCRICAO VARCHAR(512) NOT NULL,
  LSLC_INICIO_VIGENCIA TIMESTAMP NOT NULL,
  LSLC_FIM_VIGENCIA TIMESTAMP CHECK (LSLC_FIM_VIGENCIA IS NULL OR LSLC_FIM_VIGENCIA >= LSLC_INICIO_VIGENCIA),
  CONSTRAINT PK_RTC_LISTA_SERVICOS_LC_116 PRIMARY KEY(LSLC_CD)
);

CREATE INDEX IDX_LST_SRV_LC116_descricao ON RTC_LISTA_SERVICOS_LC_116(LSLC_DESCRICAO);
CREATE INDEX IDX_LST_SRV_LC116_ini_vigencia ON RTC_LISTA_SERVICOS_LC_116(LSLC_INICIO_VIGENCIA);
CREATE INDEX IDX_LST_SRV_LC116_fim_vigencia ON RTC_LISTA_SERVICOS_LC_116(LSLC_FIM_VIGENCIA);

CREATE TABLE RTC_CLASSIF_NBS_INDOP_LC (
    CNIL_ID INTEGER NOT NULL,
    CNIL_LSLC_CD VARCHAR(5) NOT NULL,
    CNIL_NBS_CD CHAR(9) NOT NULL,
    CNIL_IOIC_ID INTEGER NOT NULL,
    CNIL_CLTR_ID INTEGER NOT NULL,
    CNIL_INICIO_VIGENCIA TIMESTAMP NOT NULL,
    CNIL_FIM_VIGENCIA TIMESTAMP CHECK (CNIL_FIM_VIGENCIA IS NULL OR CNIL_FIM_VIGENCIA >= CNIL_INICIO_VIGENCIA),
    CNIL_IN_PS_ONEROSA INTEGER DEFAULT 1 NOT NULL,
    CNIL_IN_ADQ_EXTERIOR INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT PK_RTC_CLASSIF_NBS_INDOP_LC PRIMARY KEY(CNIL_ID),
    CONSTRAINT FK_RTC_CLSNBSINDPLC_LC116 FOREIGN KEY(CNIL_LSLC_CD) REFERENCES RTC_LISTA_SERVICOS_LC_116(LSLC_CD) ON UPDATE CASCADE,
    CONSTRAINT FK_RTC_CLSNBSINDPLC_NBS FOREIGN KEY(CNIL_NBS_CD) REFERENCES NBS(COD_NBS) ON UPDATE CASCADE,
    CONSTRAINT FK_RTC_CLSNBSINDPLC_INDOP FOREIGN KEY(CNIL_IOIC_ID) REFERENCES RTC_INDICADOR_OPERACAO_IBS_CBS(IOIC_ID) ON UPDATE CASCADE,
    CONSTRAINT FK_RTC_CLSNBSINDPLC_CTRIB FOREIGN KEY(CNIL_CLTR_ID) REFERENCES RTC_CLASSIFICACAO_TRIBUTARIA(CLTR_ID) ON UPDATE CASCADE
);

CREATE INDEX RTC_CLSNBSINDPLC_LSLC_CD ON RTC_CLASSIF_NBS_INDOP_LC(CNIL_LSLC_CD);
CREATE INDEX RTC_CLSNBSINDPLC_NBS_CD ON RTC_CLASSIF_NBS_INDOP_LC(CNIL_NBS_CD);
CREATE INDEX RTC_CLSNBSINDPLC_IOIC_ID ON RTC_CLASSIF_NBS_INDOP_LC(CNIL_IOIC_ID);
CREATE INDEX RTC_CLSNBSINDPLC_CLTR_ID ON RTC_CLASSIF_NBS_INDOP_LC(CNIL_CLTR_ID);
CREATE INDEX RTC_CLSNBSINDPLC_INI_VIG ON RTC_CLASSIF_NBS_INDOP_LC(CNIL_INICIO_VIGENCIA);
CREATE INDEX RTC_CLSNBSINDPLC_FIM_VIG ON RTC_CLASSIF_NBS_INDOP_LC(CNIL_FIM_VIGENCIA);

CREATE TABLE RTC_REDUTOR (
    RDTO_ID INTEGER NOT NULL,
    RDTO_CLTR_ID INTEGER NOT NULL,
    RDTO_TBTO_ID INTEGER NOT NULL,
    RDTO_VALOR NUMERIC(7,4) NOT NULL,
    RDTO_INICIO_VIGENCIA TIMESTAMP NOT NULL,
    RDTO_FIM_VIGENCIA TIMESTAMP CHECK (RDTO_FIM_VIGENCIA IS NULL OR RDTO_FIM_VIGENCIA >= RDTO_INICIO_VIGENCIA),
    CONSTRAINT PK_RTC_REDUTOR PRIMARY KEY (RDTO_ID),
    CONSTRAINT FK_RTC_REDUTOR_CTRIB FOREIGN KEY(RDTO_CLTR_ID) REFERENCES RTC_CLASSIFICACAO_TRIBUTARIA(CLTR_ID) ON UPDATE CASCADE
);

CREATE TABLE RTC_REDUTOR_COMPRA_GOV (
  RCGO_ID INTEGER NOT NULL,
  RCGO_VALOR NUMERIC(7,4) NOT NULL,
  RCGO_INICIO_VIGENCIA TIMESTAMP NOT NULL,
  RCGO_FIM_VIGENCIA TIMESTAMP CHECK (RCGO_FIM_VIGENCIA IS NULL OR RCGO_FIM_VIGENCIA >= RCGO_INICIO_VIGENCIA),
  CONSTRAINT PK_RTC_REDUTOR_CMPR_GOV PRIMARY KEY (RCGO_ID)
);

CREATE INDEX IDX_RTC_RDTR_CMPR_GOV_INI_VIG ON RTC_REDUTOR_COMPRA_GOV(RCGO_INICIO_VIGENCIA);
CREATE INDEX IDX_RTC_RDTR_CMPR_GOV_FIM_VIG ON RTC_REDUTOR_COMPRA_GOV(RCGO_FIM_VIGENCIA);

CREATE TABLE RTC_TRANSFERENCIA_CBS_ENTE_GOV (
  TCEG_ID INTEGER NOT NULL,
  TCEG_VALOR NUMERIC(7,4) NOT NULL,
  TCEG_INICIO_VIGENCIA TIMESTAMP NOT NULL,
  TCEG_FIM_VIGENCIA TIMESTAMP CHECK (TCEG_FIM_VIGENCIA IS NULL OR TCEG_FIM_VIGENCIA >= TCEG_INICIO_VIGENCIA),
  CONSTRAINT PK_RTC_TRANSF_CBS_ENTE_GOV PRIMARY KEY (TCEG_ID)
);

CREATE INDEX IDX_TRANSF_CBS_ENTE_GOV_IN_VIG ON RTC_TRANSFERENCIA_CBS_ENTE_GOV(TCEG_INICIO_VIGENCIA);
CREATE INDEX IDX_TRANSF_CBS_ENTE_GOV_FIM_VIG ON RTC_TRANSFERENCIA_CBS_ENTE_GOV(TCEG_FIM_VIGENCIA);

--|BLOCO|
INSERT INTO CONFIG_SISTEMA
  (CHAVE, COD_EMPRESA, VALUE1_VC, ATIVO)
VALUES
  (
    'rtc_api_token', 0,
    '8nYcex/t59xhwYbiFQotsM7Yy4PIFUHVSIQTqhzPE00b2Hd+W1oUN8xKRFYANb2ssM5o2w1ILJeywcN1j0x918wYkoF8Cs5TvGRzG+JpSzbV8TBTEMb4F0OMy2mQKNBms1YgAUpSvps3CrOOlihuAdFTNprSKwb72Y7PZdgSm2zxdP1zIyMrfm/7dHQAdoAgLz7k9JGGtK1xegJO7csYm6lIsFqj9hAk5AA=',
    0
  );
--|/BLOCO|

ALTER TABLE RTC_INDICADOR_OPERACAO_IBS_CBS ADD IOIC_CD_LOCAL_INCIDENCIA INTEGER;

--|BLOCO|
ALTER TABLE RTC_CLASSIF_NBS_INDOP_LC DROP CONSTRAINT FK_RTC_CLSNBSINDPLC_LC116;
ALTER TABLE RTC_LISTA_SERVICOS_LC_116 DROP CONSTRAINT PK_RTC_LISTA_SERVICOS_LC_116;
ALTER TABLE RTC_LISTA_SERVICOS_LC_116 ALTER COLUMN LSLC_CD TYPE VARCHAR(8);
ALTER TABLE RTC_CLASSIF_NBS_INDOP_LC ALTER COLUMN CNIL_LSLC_CD TYPE VARCHAR(8);
ALTER TABLE RTC_LISTA_SERVICOS_LC_116 ADD CONSTRAINT PK_RTC_LISTA_SERVICOS_LC_116 PRIMARY KEY (LSLC_CD);
ALTER TABLE RTC_CLASSIF_NBS_INDOP_LC ADD CONSTRAINT FK_RTC_CLSNBSINDPLC_LC116 FOREIGN KEY (CNIL_LSLC_CD) REFERENCES RTC_LISTA_SERVICOS_LC_116 (LSLC_CD) ON UPDATE CASCADE;
--|/BLOCO|

CREATE TABLE OP_FISCAIS_IBSCBS_COND (
    OP_FISCAIS_ID CHAR(36) NOT NULL,
    ATRIBUTO SMALLINT NOT NULL,
    VALOR SMALLINT NOT NULL,
    DATA_CADASTRO TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT PK_OP_FISCAIS_IBSCBS_COND
      PRIMARY KEY (OP_FISCAIS_ID, ATRIBUTO, VALOR),
    CONSTRAINT FK_OP_FISCAIS_IBSCBS_COND
      FOREIGN KEY (OP_FISCAIS_ID) REFERENCES OP_FISCAIS_IBSCBS (ID)
      ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT CK_OPF_IBSCBS_COND_ATRIB
      CHECK (ATRIBUTO IN (1, 2, 3)),
    CONSTRAINT CK_OPF_IBSCBS_COND_VALOR
      CHECK ((ATRIBUTO IN (1, 2) AND VALOR IN (1, 2))
             OR (ATRIBUTO = 3 AND VALOR BETWEEN 0 AND 6))
);

--|BLOCO|CMD:INATIVO|
EXECUTE BLOCK AS
--|/BLOCO|

--|BLOCO|
execute block as
begin
  if (exists (
    SELECT first 1 TRIM(rc.RDB$CONSTRAINT_NAME), t.RDB$TRIGGER_SOURCE
    FROM RDB$RELATION_CONSTRAINTS rc
    INNER JOIN RDB$CHECK_CONSTRAINTS cc
      ON cc.RDB$CONSTRAINT_NAME = rc.RDB$CONSTRAINT_NAME
    INNER JOIN RDB$TRIGGERS t
      ON t.RDB$TRIGGER_NAME = cc.RDB$TRIGGER_NAME
    WHERE TRIM(rc.RDB$RELATION_NAME) = 'NFSE'
      AND rc.RDB$CONSTRAINT_TYPE = 'CHECK'
      AND t.RDB$TRIGGER_SOURCE in ('CHECK ((TPENTEGOV IS NULL) OR (TPENTEGOV IN (1, 2, 3, 4)))',
        'CHECK((TPENTEGOV IS NULL) OR (TPENTEGOV IN (1, 2, 3, 4)))')))
  then
  begin
    EXECUTE STATEMENT 'ALTER TABLE NFSE DROP CONSTRAINT ' ||
      (SELECT first 1 TRIM(rc.RDB$CONSTRAINT_NAME)
      FROM RDB$RELATION_CONSTRAINTS rc
      INNER JOIN RDB$CHECK_CONSTRAINTS cc
        ON cc.RDB$CONSTRAINT_NAME = rc.RDB$CONSTRAINT_NAME
      INNER JOIN RDB$TRIGGERS t
        ON t.RDB$TRIGGER_NAME = cc.RDB$TRIGGER_NAME
      WHERE TRIM(rc.RDB$RELATION_NAME) = 'NFSE'
        AND rc.RDB$CONSTRAINT_TYPE = 'CHECK'
        AND t.RDB$TRIGGER_SOURCE in ('CHECK ((TPENTEGOV IS NULL) OR (TPENTEGOV IN (1, 2, 3, 4)))',
          'CHECK((TPENTEGOV IS NULL) OR (TPENTEGOV IN (1, 2, 3, 4)))'));

    EXECUTE STATEMENT 'ALTER TABLE NFSE ADD CONSTRAINT CK_NFSE_TPENTEGOV CHECK ((TPENTEGOV IS NULL) OR (TPENTEGOV IN (1,2,3,4,5,6)))';
  end
end
--|/BLOCO|

CREATE TABLE EVENTOS_DFE (
    ID                 CHAR(36) NOT NULL,
    SEQID              INTEGER NOT NULL,
    FAMILIA_DOCUMENTO  SMALLINT NOT NULL,
    TIPO_EVENTO        INTEGER NOT NULL,
    CHAVE_DOCUMENTO    VARCHAR(50) NOT NULL,
    COD_EMPRESA        INTEGER NOT NULL,
    DATA_CADASTRO      TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    DATA_ALTERACAO     TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ATIVO              SMALLINT DEFAULT 1,
    NSEQ_EVENTO        INTEGER DEFAULT 0 NOT NULL,
    STATUS             VARCHAR(15) DEFAULT 'PENDENTE' NOT NULL,
    AMBIENTE           SMALLINT,
    CNPJ               VARCHAR(14),
    CORGAO             SMALLINT,
    TP_AUTOR           SMALLINT,
    C_ORGAO_AUTOR      SMALLINT,
    XMOTIVO            VARCHAR(255),
    NPROT              VARCHAR(20),
    DH_REG_EVENTO      TIMESTAMP,
    CONSTRAINT CHK_EVENTOS_DFE_FAMILIA CHECK (FAMILIA_DOCUMENTO > 0),
    CONSTRAINT CHK_EVENTOS_DFE_TIPO CHECK (TIPO_EVENTO > 0),
    CONSTRAINT CHK_EVENTOS_DFE_NSEQ CHECK (NSEQ_EVENTO >= 0),
    CONSTRAINT CHK_EVENTOS_DFE_STATUS CHECK (STATUS IN ('PENDENTE', 'ENVIANDO', 'AUTORIZADO', 'REJEITADO')),
    CONSTRAINT CHK_EVENTOS_DFE_AMBIENTE CHECK (AMBIENTE IS NULL OR AMBIENTE IN (1, 2)),
    CONSTRAINT UNQ_EVENTOS_DFE_SEQ UNIQUE (COD_EMPRESA, SEQID),
    CONSTRAINT PK_EVENTOS_DFE PRIMARY KEY (ID)
);

CREATE TABLE EVENTOS_DFE_112150 (
    EVENTO_DFE_ID          CHAR(36) NOT NULL,
    DATA_PREVISAO_ENTREGA  DATE NOT NULL,
    CONSTRAINT PK_EVENTOS_DFE_112150 PRIMARY KEY (EVENTO_DFE_ID),
    CONSTRAINT FK_EVENTOS_DFE_112150 FOREIGN KEY (EVENTO_DFE_ID) REFERENCES EVENTOS_DFE (ID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE EVENTOS_DFE_211130_ITEM (
    ID             CHAR(36) NOT NULL,
    EVENTO_DFE_ID  CHAR(36) NOT NULL,
    NITEM          INTEGER NOT NULL,
    VIBS           NUMERIC(15,2) NOT NULL,
    VCBS           NUMERIC(15,2) NOT NULL,
    QIMOBILIZADO   NUMERIC(15,4) NOT NULL,
    UIMOBILIZADO   VARCHAR(6) NOT NULL,
    CONSTRAINT CHK_EVENTOS_DFE_ITEM_NITEM CHECK (NITEM BETWEEN 1 AND 990),
    CONSTRAINT CHK_EVENTOS_DFE_ITEM_VIBS CHECK (VIBS >= 0),
    CONSTRAINT CHK_EVENTOS_DFE_ITEM_VCBS CHECK (VCBS >= 0),
    CONSTRAINT CHK_EVENTOS_DFE_ITEM_QTD CHECK (QIMOBILIZADO >= 0),
    CONSTRAINT CHK_EVENTOS_DFE_ITEM_UNID CHECK (CHAR_LENGTH(UIMOBILIZADO) >= 1),
    CONSTRAINT UNQ_EVENTOS_DFE_ITEM_NITEM UNIQUE (EVENTO_DFE_ID, NITEM),
    CONSTRAINT PK_EVENTOS_DFE_211130_ITEM PRIMARY KEY (ID),
    CONSTRAINT FK_EVENTOS_DFE_211130_ITEM FOREIGN KEY (EVENTO_DFE_ID) REFERENCES EVENTOS_DFE (ID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE EVENTOS_DFE_TRANSMISSAO (
    ID                CHAR(36) NOT NULL,
    EVENTO_DFE_ID     CHAR(36) NOT NULL,
    ID_LOTE           BIGINT NOT NULL,
    DH_EVENTO         TIMESTAMP NOT NULL,
    DATA_INICIO       TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    DATA_FIM          TIMESTAMP,
    CONCLUIDA         SMALLINT DEFAULT 0 NOT NULL,
    CSTAT_LOTE        INTEGER,
    CSTAT_EVENTO      INTEGER,
    ORIGEM_RESULTADO  SMALLINT,
    XML_ENVIO         BLOB SUB_TYPE 1 SEGMENT SIZE 80,
    XML_RETORNO       BLOB SUB_TYPE 1 SEGMENT SIZE 80,
    XML_PROC_EVENTO   BLOB SUB_TYPE 1 SEGMENT SIZE 80,
    CONSTRAINT CHK_EVT_DFE_TRANS_CONCLUIDA CHECK (CONCLUIDA IN (0, 1)),
    CONSTRAINT CHK_EVT_DFE_TRANS_ORIGEM CHECK (ORIGEM_RESULTADO IS NULL OR ORIGEM_RESULTADO IN (0, 1, 2)),
    CONSTRAINT CHK_EVT_DFE_TRANS_LOTE CHECK (ID_LOTE > 0),
    CONSTRAINT PK_EVENTOS_DFE_TRANSMISSAO PRIMARY KEY (ID),
    CONSTRAINT FK_EVENTOS_DFE_TRANSMISSAO FOREIGN KEY (EVENTO_DFE_ID) REFERENCES EVENTOS_DFE (ID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE INDEX IDX_EVENTOS_DFE_TRANS_EVENTO ON EVENTOS_DFE_TRANSMISSAO (EVENTO_DFE_ID, CONCLUIDA);
CREATE INDEX IDX_EVENTOS_DFE_TRANS_LOTE ON EVENTOS_DFE_TRANSMISSAO (ID_LOTE);

ALTER TABLE RTC_TIPO_DFE ADD TPDF_B_PERMITE_NCM_ZERO SMALLINT DEFAULT 0 NOT NULL;
ALTER TABLE RTC_TIPO_DFE ADD TPDF_B_POSSUI_TRATAMENTO_CALC SMALLINT DEFAULT 1 NOT NULL;
UPDATE RDB$RELATION_FIELDS SET RDB$NULL_FLAG = 1 WHERE (RDB$FIELD_NAME = 'TPDF_TIPO') AND (RDB$RELATION_NAME = 'RTC_TIPO_DFE');
UPDATE RDB$RELATION_FIELDS SET RDB$NULL_FLAG = NULL WHERE RDB$FIELD_NAME = 'AARE_VALOR' AND RDB$RELATION_NAME = 'RTC_ALIQUOTA_AD_REM';
UPDATE RDB$RELATION_FIELDS SET RDB$NULL_FLAG = NULL WHERE RDB$FIELD_NAME = 'AADV_VALOR' AND RDB$RELATION_NAME = 'RTC_ALIQUOTA_AD_VALOREM';

--|BLOCO|
execute block as
begin
  if (exists (
    SELECT first 1 TRIM(rc.RDB$CONSTRAINT_NAME), t.RDB$TRIGGER_SOURCE
    FROM RDB$RELATION_CONSTRAINTS rc
    INNER JOIN RDB$CHECK_CONSTRAINTS cc
      ON cc.RDB$CONSTRAINT_NAME = rc.RDB$CONSTRAINT_NAME
    INNER JOIN RDB$TRIGGERS t
      ON t.RDB$TRIGGER_NAME = cc.RDB$TRIGGER_NAME
    WHERE TRIM(rc.RDB$RELATION_NAME) = 'RTC_INDICADOR_OPERACAO_IBS_CBS'
      AND rc.RDB$CONSTRAINT_TYPE = 'CHECK'
      AND t.RDB$TRIGGER_SOURCE in ('CHECK (IOIC_CD_LOCAL_FORNECIMENTO_DFE BETWEEN 1 AND 28)',
                                   'CHECK(IOIC_CD_LOCAL_FORNECIMENTO_DFE BETWEEN 1 AND 28)')))
  then
  begin
    EXECUTE STATEMENT 'ALTER TABLE RTC_INDICADOR_OPERACAO_IBS_CBS DROP CONSTRAINT ' ||
      (SELECT first 1 TRIM(rc.RDB$CONSTRAINT_NAME)
      FROM RDB$RELATION_CONSTRAINTS rc
      INNER JOIN RDB$CHECK_CONSTRAINTS cc
        ON cc.RDB$CONSTRAINT_NAME = rc.RDB$CONSTRAINT_NAME
      INNER JOIN RDB$TRIGGERS t
        ON t.RDB$TRIGGER_NAME = cc.RDB$TRIGGER_NAME
      WHERE TRIM(rc.RDB$RELATION_NAME) = 'RTC_INDICADOR_OPERACAO_IBS_CBS'
        AND rc.RDB$CONSTRAINT_TYPE = 'CHECK'
        AND t.RDB$TRIGGER_SOURCE in ('CHECK (IOIC_CD_LOCAL_FORNECIMENTO_DFE BETWEEN 1 AND 28)',
                                     'CHECK(IOIC_CD_LOCAL_FORNECIMENTO_DFE BETWEEN 1 AND 28)'));

    EXECUTE STATEMENT
      'ALTER TABLE RTC_INDICADOR_OPERACAO_IBS_CBS ADD CONSTRAINT CK_RTC_INDOP_CIBS_LOCAL_FORN CHECK (IOIC_CD_LOCAL_FORNECIMENTO_DFE BETWEEN 1 AND 29)';
  end
end
--|/BLOCO|

ALTER TABLE RTC_CLASSIFICACAO_TRIBUTARIA ADD CLTR_TPRBSN INTEGER DEFAULT 0 NOT NULL;
ALTER TABLE RTC_CLASSIFICACAO_TRIBUTARIA ADD CONSTRAINT CK_RTC_CLTR_TPRBSN CHECK (CLTR_TPRBSN IN (0,1,2,3,4,5,9));

CREATE TABLE REGRAS_FISCAIS_IS (ID CHAR(36) NOT NULL,
    DESCRICAO VARCHAR(128) NOT NULL,
    CCLASSTRIB CHAR(6) NOT NULL,
    DATA_INI_VIGENCIA TIMESTAMP NOT NULL,
    DATA_FIM_VIGENCIA TIMESTAMP DEFAULT NULL,
    DATA_CADASTRO TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    DATA_ALTERACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ATIVO SMALLINT DEFAULT 1,
    CONSTRAINT PK_REGRAS_FISCAIS_IS PRIMARY KEY (ID),
    CONSTRAINT CK_REGRAS_FISCAIS_IS_VIGENCIA
    CHECK (DATA_FIM_VIGENCIA IS NULL OR DATA_FIM_VIGENCIA >= DATA_INI_VIGENCIA)
);

CREATE TABLE REGRAS_FISCAIS_IS_EMP (REGRA_FISCAL_ID CHAR(36) NOT NULL,
    COD_EMPRESA INTEGER NOT NULL,
    DATA_CADASTRO TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT PK_REGRAS_FISCAIS_IS_EMP PRIMARY KEY (REGRA_FISCAL_ID, COD_EMPRESA),
    CONSTRAINT FK_REGRAS_FISCAIS_IS_EMP
    FOREIGN KEY (REGRA_FISCAL_ID) REFERENCES REGRAS_FISCAIS_IS (ID) ON UPDATE CASCADE
);

CREATE TABLE OP_FISCAIS_IS (ID CHAR(36) NOT NULL,
    OP_INTERNA_ID CHAR(36) NOT NULL,
    REGRA_FISCAL_ID CHAR(36) NOT NULL,
    GRUPO_FISCAL_ID CHAR(36),
    DATA_INI_VIGENCIA TIMESTAMP NOT NULL,
    DATA_FIM_VIGENCIA TIMESTAMP DEFAULT NULL,
    DATA_CADASTRO TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    DATA_ALTERACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ATIVO SMALLINT DEFAULT 1,
    CONSTRAINT PK_OP_FISCAIS_IS PRIMARY KEY (ID),
    CONSTRAINT FK_OP_FISCAIS_IS_GRUPOFISC
    FOREIGN KEY (GRUPO_FISCAL_ID) REFERENCES GRUPOS_FISCAIS (ID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT FK_OP_FISCAIS_IS_OPINTERNA
    FOREIGN KEY (OP_INTERNA_ID) REFERENCES OP_INTERNAS (ID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT FK_OP_FISCAIS_IS_REGRA
    FOREIGN KEY (REGRA_FISCAL_ID) REFERENCES REGRAS_FISCAIS_IS (ID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT CK_OP_FISCAIS_IS_VIGENCIA
    CHECK (DATA_FIM_VIGENCIA IS NULL OR DATA_FIM_VIGENCIA >= DATA_INI_VIGENCIA)
);

CREATE TABLE OP_FISCAIS_IS_COND (OP_FISCAIS_ID CHAR(36) NOT NULL,
    ATRIBUTO SMALLINT NOT NULL,
    VALOR SMALLINT NOT NULL,
    DATA_CADASTRO TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT PK_OP_FISCAIS_IS_COND PRIMARY KEY (OP_FISCAIS_ID, ATRIBUTO, VALOR),
    CONSTRAINT FK_OP_FISCAIS_IS_COND
    FOREIGN KEY (OP_FISCAIS_ID) REFERENCES OP_FISCAIS_IS (ID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT CK_OP_FISCAIS_IS_COND_ATRIB
    CHECK (ATRIBUTO IN (1, 2, 3)),
    CONSTRAINT CK_OP_FISCAIS_IS_COND_VALOR
    CHECK ((ATRIBUTO IN (1, 2) AND VALOR IN (1, 2))
    OR (ATRIBUTO = 3 AND VALOR BETWEEN 0 AND 6))
);

CREATE TABLE OP_FISCAIS_IS_EMP (OP_FISCAIS_ID CHAR(36) NOT NULL,
    COD_EMPRESA INTEGER NOT NULL,
    DATA_CADASTRO TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT PK_OP_FISCAIS_IS_EMP PRIMARY KEY (OP_FISCAIS_ID, COD_EMPRESA),
    CONSTRAINT FK_OP_FISCAIS_IS_EMP
    FOREIGN KEY (OP_FISCAIS_ID) REFERENCES OP_FISCAIS_IS (ID) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE INDEX IDX_RGR_FSCL_IS_CCLASSTRIB ON REGRAS_FISCAIS_IS (CCLASSTRIB);
CREATE INDEX IDX_RGR_FSCL_IS_INI_VIG ON REGRAS_FISCAIS_IS (DATA_INI_VIGENCIA);
CREATE INDEX IDX_RGR_FSCL_IS_FIM_VIG ON REGRAS_FISCAIS_IS (DATA_FIM_VIGENCIA);
CREATE INDEX IDX_OP_FISCAIS_IS_INI_VIG ON OP_FISCAIS_IS (DATA_INI_VIGENCIA);
CREATE INDEX IDX_OP_FISCAIS_IS_FIM_VIG ON OP_FISCAIS_IS (DATA_FIM_VIGENCIA);
ALTER TABLE NFSE ADD XINFCOMP VARCHAR(2000);

CREATE TABLE MARCO_FISCAL (
  CHAVE               VARCHAR(100) NOT NULL,
  VIGENCIA_PRODUCAO   TIMESTAMP NOT NULL,
  VIGENCIA_HOMOLOGACAO TIMESTAMP NOT NULL,
  REL_LOGICO          SMALLINT NOT NULL,
  ATUALIZADO_EM       TIMESTAMP,
  CONSTRAINT PK_MARCO_FISCAL PRIMARY KEY (CHAVE),
  CONSTRAINT CK_MARCO_FISCAL_REL_LOGICO CHECK (REL_LOGICO >= 0)
);

CREATE INDEX IDX_MARCO_FISCAL_REL_LOGICO ON MARCO_FISCAL (REL_LOGICO);

CREATE TABLE SINCRONIZACAO_ROTINA (
  CHAVE                VARCHAR(64) NOT NULL,
  COD_EMPRESA          INTEGER NOT NULL,
  CURSOR_API           SMALLINT DEFAULT 0 NOT NULL,
  TOKEN                VARCHAR(36),
  LEASE_EXPIRA_EM      TIMESTAMP,
  ULTIMA_SINCRONIZACAO TIMESTAMP,
  ULTIMA_TENTATIVA     TIMESTAMP,
  RESULTADO            VARCHAR(255),
  ATUALIZADO_EM        TIMESTAMP NOT NULL,
  CONSTRAINT PK_SINCRONIZACAO_ROTINA PRIMARY KEY (CHAVE, COD_EMPRESA),
  CONSTRAINT CK_SINCRONIZACAO_ROTINA_CURSOR CHECK (CURSOR_API BETWEEN 0 AND 32767)
);

CREATE TABLE REGIME_IBS_CBS_SIMPLES (
  ID CHAR(36) NOT NULL,
  COD_EMPRESA INTEGER NOT NULL,
  DATA_INI_VIGENCIA DATE NOT NULL,
  DATA_FIM_VIGENCIA DATE,
  REGIME SMALLINT NOT NULL,
  DATA_CADASTRO TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
  DATA_ALTERACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT PK_REGIME_IBS_CBS_SIMPLES PRIMARY KEY (ID),
  CONSTRAINT UNQ_REGIME_SIMPLES_EMP_INI UNIQUE (COD_EMPRESA, DATA_INI_VIGENCIA),
  CONSTRAINT CK_REGIME_SIMPLES_REGIME CHECK (REGIME IN (1, 2, 3)),
  CONSTRAINT CK_REGIME_SIMPLES_FIM CHECK (DATA_FIM_VIGENCIA IS NULL OR DATA_FIM_VIGENCIA >= DATA_INI_VIGENCIA)
);

CREATE UNIQUE INDEX IDX_REGIME_SIMPLES_ABERTA ON REGIME_IBS_CBS_SIMPLES COMPUTED BY (CASE WHEN DATA_FIM_VIGENCIA IS NULL THEN COD_EMPRESA END);

CREATE TABLE ALIQ_EFETIVAS_SIMPLES (
  ID CHAR(36) NOT NULL,
  COD_EMPRESA INTEGER NOT NULL,
  PERIODO CHAR(6) NOT NULL,
  FATOR_R SMALLINT,
  ANEXO_I_PCBS NUMERIC(11,8),     ANEXO_I_PIBS NUMERIC(11,8),
  ANEXO_II_PCBS NUMERIC(11,8),    ANEXO_II_PIBS NUMERIC(11,8),
  ANEXO_III_PCBS NUMERIC(11,8),   ANEXO_III_PIBS NUMERIC(11,8),
  ANEXO_III_SR_PCBS NUMERIC(11,8), ANEXO_III_SR_PIBS NUMERIC(11,8),
  ANEXO_IV_PCBS NUMERIC(11,8),    ANEXO_IV_PIBS NUMERIC(11,8),
  ANEXO_IV_SR_PCBS NUMERIC(11,8), ANEXO_IV_SR_PIBS NUMERIC(11,8),
  ANEXO_V_PCBS NUMERIC(11,8),     ANEXO_V_PIBS NUMERIC(11,8),
  ANEXO_V_SR_PCBS NUMERIC(11,8),  ANEXO_V_SR_PIBS NUMERIC(11,8),
  DATA_CADASTRO TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
  DATA_ALTERACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT PK_ALIQ_EFETIVAS_SIMPLES PRIMARY KEY (ID),
  CONSTRAINT UNQ_ALIQ_EFET_SIMPLES_EMP_PER UNIQUE (COD_EMPRESA, PERIODO),
  CONSTRAINT CK_ALIQ_EFET_SIMPLES_FATOR CHECK (FATOR_R IS NULL OR FATOR_R IN (0, 1)),
  CONSTRAINT CK_ALIQ_EFET_SIMPLES_FAIXA CHECK (
    (ANEXO_I_PCBS IS NULL OR (ANEXO_I_PCBS >= 0 AND ANEXO_I_PCBS < 1000)) AND
    (ANEXO_I_PIBS IS NULL OR (ANEXO_I_PIBS >= 0 AND ANEXO_I_PIBS < 1000)) AND
    (ANEXO_II_PCBS IS NULL OR (ANEXO_II_PCBS >= 0 AND ANEXO_II_PCBS < 1000)) AND
    (ANEXO_II_PIBS IS NULL OR (ANEXO_II_PIBS >= 0 AND ANEXO_II_PIBS < 1000)) AND
    (ANEXO_III_PCBS IS NULL OR (ANEXO_III_PCBS >= 0 AND ANEXO_III_PCBS < 1000)) AND
    (ANEXO_III_PIBS IS NULL OR (ANEXO_III_PIBS >= 0 AND ANEXO_III_PIBS < 1000)) AND
    (ANEXO_III_SR_PCBS IS NULL OR (ANEXO_III_SR_PCBS >= 0 AND ANEXO_III_SR_PCBS < 1000)) AND
    (ANEXO_III_SR_PIBS IS NULL OR (ANEXO_III_SR_PIBS >= 0 AND ANEXO_III_SR_PIBS < 1000)) AND
    (ANEXO_IV_PCBS IS NULL OR (ANEXO_IV_PCBS >= 0 AND ANEXO_IV_PCBS < 1000)) AND
    (ANEXO_IV_PIBS IS NULL OR (ANEXO_IV_PIBS >= 0 AND ANEXO_IV_PIBS < 1000)) AND
    (ANEXO_IV_SR_PCBS IS NULL OR (ANEXO_IV_SR_PCBS >= 0 AND ANEXO_IV_SR_PCBS < 1000)) AND
    (ANEXO_IV_SR_PIBS IS NULL OR (ANEXO_IV_SR_PIBS >= 0 AND ANEXO_IV_SR_PIBS < 1000)) AND
    (ANEXO_V_PCBS IS NULL OR (ANEXO_V_PCBS >= 0 AND ANEXO_V_PCBS < 1000)) AND
    (ANEXO_V_PIBS IS NULL OR (ANEXO_V_PIBS >= 0 AND ANEXO_V_PIBS < 1000)) AND
    (ANEXO_V_SR_PCBS IS NULL OR (ANEXO_V_SR_PCBS >= 0 AND ANEXO_V_SR_PCBS < 1000)) AND
    (ANEXO_V_SR_PIBS IS NULL OR (ANEXO_V_SR_PIBS >= 0 AND ANEXO_V_SR_PIBS < 1000)))
);

CREATE TABLE RTC_REGIME_APURACAO_SN (
    RASN_ID INTEGER NOT NULL,
    RASN_CD VARCHAR(32) NOT NULL,
    RASN_DESCRICAO VARCHAR(500) NOT NULL,
    RASN_IN_CALCULA_TRIBUTOS SMALLINT NOT NULL,
    RASN_IN_GERA_IBS SMALLINT DEFAULT NULL,
    RASN_DESTINO_DEVIDO VARCHAR(32) DEFAULT NULL,
    RASN_DESTINO_PENDENTE_SUSPENSO VARCHAR(32) DEFAULT NULL,
    RASN_INICIO_VIGENCIA TIMESTAMP NOT NULL,
    RASN_FIM_VIGENCIA TIMESTAMP DEFAULT NULL,
    CONSTRAINT PK_RTC_REGIME_APURACAO_SN PRIMARY KEY (RASN_ID),
    CONSTRAINT CK_RTC_RASN_CD CHECK (RASN_CD IN ('SN_PLENO', 'SN_SUBLIMITE', 'PENDENTE', 'PENDENTE_SUBLIMITE', 'SOMENTE_RECEITA')),
    CONSTRAINT CK_RTC_RASN_CALCULA_TRIBUTOS CHECK (RASN_IN_CALCULA_TRIBUTOS IN (0, 1)),
    CONSTRAINT CK_RTC_RASN_GERA_IBS CHECK (RASN_IN_GERA_IBS IS NULL OR RASN_IN_GERA_IBS IN (0, 1)),
    CONSTRAINT CK_RTC_RASN_DESTINO_DEVIDO CHECK (RASN_DESTINO_DEVIDO IS NULL OR RASN_DESTINO_DEVIDO IN ('DEVIDO', 'PENDENTE_SUSPENSO')),
    CONSTRAINT CK_RTC_RASN_DESTINO_PEND_SUSP CHECK (RASN_DESTINO_PENDENTE_SUSPENSO IS NULL OR RASN_DESTINO_PENDENTE_SUSPENSO IN ('PENDENTE_SUSPENSO', 'ZERO')),
    CONSTRAINT CK_RTC_RASN_CALCULA_COMPLETO CHECK (RASN_IN_CALCULA_TRIBUTOS = 0 OR (RASN_IN_GERA_IBS IS NOT NULL AND RASN_DESTINO_DEVIDO IS NOT NULL AND RASN_DESTINO_PENDENTE_SUSPENSO IS NOT NULL)),
    CONSTRAINT CK_RTC_RASN_VIG CHECK (RASN_FIM_VIGENCIA IS NULL OR RASN_FIM_VIGENCIA >= RASN_INICIO_VIGENCIA)
);

CREATE TABLE RTC_ATIVIDADE_SIMPLES_NACIONAL (
    ATSN_ID INTEGER NOT NULL,
    ATSN_ORDEM INTEGER NOT NULL,
    ATSN_DESCRICAO VARCHAR(1000) NOT NULL,
    ATSN_ANEXO_SEM_FATOR_R VARCHAR(16),
    ATSN_ANEXO_COM_FATOR_R VARCHAR(16),
    ATSN_ROTULO VARCHAR(500) NOT NULL,
    ATSN_ROTULO_CURTO VARCHAR(200) NOT NULL,
    ATSN_CATIVSN VARCHAR(16),
    ATSN_IN_NAO_TRIBUTAVEL SMALLINT DEFAULT 0 NOT NULL,
    ATSN_INICIO_VIGENCIA TIMESTAMP NOT NULL,
    ATSN_FIM_VIGENCIA TIMESTAMP DEFAULT NULL,
    ATSN_IN_ISS_NO_SIMPLES SMALLINT DEFAULT 0 NOT NULL,
    ATSN_IN_ADMITE_BENEF_MUNICIPAL SMALLINT DEFAULT 0 NOT NULL,
    CONSTRAINT PK_RTC_ATIVIDADE_SN PRIMARY KEY (ATSN_ID),
    CONSTRAINT CK_RTC_ATSN_NAO_TRIBUTAVEL CHECK (ATSN_IN_NAO_TRIBUTAVEL IN (0, 1)),
    CONSTRAINT CK_RTC_ATSN_ISS_NO_SIMPLES CHECK (ATSN_IN_ISS_NO_SIMPLES IN (0, 1)),
    CONSTRAINT CK_RTC_ATSN_ADMITE_BENEF_MUNIC CHECK (ATSN_IN_ADMITE_BENEF_MUNICIPAL IN (0, 1)),
    CONSTRAINT CK_RTC_ATSN_VIG CHECK (ATSN_FIM_VIGENCIA IS NULL OR ATSN_FIM_VIGENCIA >= ATSN_INICIO_VIGENCIA)
);

CREATE TABLE RTC_TIPO_RECEITA_BRUTA_SN (
    TRBS_ID INTEGER NOT NULL,
    TRBS_CD INTEGER NOT NULL,
    TRBS_DESCRICAO VARCHAR(500) NOT NULL,
    TRBS_IN_COMPOE_RECEITA SMALLINT NOT NULL,
    TRBS_IN_IS_COMPOE_RECEITA SMALLINT DEFAULT 0 NOT NULL,
    TRBS_FATOR_RECEITA NUMERIC(7,4) NOT NULL,
    TRBS_IN_PENDENTE_SUSPENSO SMALLINT NOT NULL,
    TRBS_IN_EXIGE_ALIQUOTA SMALLINT NOT NULL,
    TRBS_IN_VEDADO_NAO_TRIBUTAVEL SMALLINT NOT NULL,
    TRBS_INICIO_VIGENCIA TIMESTAMP NOT NULL,
    TRBS_FIM_VIGENCIA TIMESTAMP DEFAULT NULL,
    TRBS_VOCABULARIO_REGIME VARCHAR(16) DEFAULT NULL,
    CONSTRAINT PK_RTC_TIPO_RECEITA_BRUTA_SN PRIMARY KEY (TRBS_ID),
    CONSTRAINT CK_RTC_TRBS_CD CHECK (TRBS_CD IN (0, 1, 2, 3, 4, 5, 9)),
    CONSTRAINT CK_RTC_TRBS_COMPOE_RECEITA CHECK (TRBS_IN_COMPOE_RECEITA IN (0, 1)),
    CONSTRAINT CK_RTC_TRBS_IS_COMPOE_RECEITA CHECK (TRBS_IN_IS_COMPOE_RECEITA IN (0, 1)),
    CONSTRAINT CK_RTC_TRBS_PENDENTE_SUSPENSO CHECK (TRBS_IN_PENDENTE_SUSPENSO IN (0, 1)),
    CONSTRAINT CK_RTC_TRBS_EXIGE_ALIQUOTA CHECK (TRBS_IN_EXIGE_ALIQUOTA IN (0, 1)),
    CONSTRAINT CK_RTC_TRBS_VEDADO_NAO_TRIB CHECK (TRBS_IN_VEDADO_NAO_TRIBUTAVEL IN (0, 1)),
    CONSTRAINT CK_RTC_TRBS_FATOR_RECEITA CHECK (TRBS_FATOR_RECEITA >= 0 AND TRBS_FATOR_RECEITA <= 1),
    CONSTRAINT CK_RTC_TRBS_VOCABULARIO_REGIME CHECK (TRBS_VOCABULARIO_REGIME IS NULL OR TRBS_VOCABULARIO_REGIME IN ('CRT', 'NFSE')),
    CONSTRAINT CK_RTC_TRBS_VIG CHECK (TRBS_FIM_VIGENCIA IS NULL OR TRBS_FIM_VIGENCIA >= TRBS_INICIO_VIGENCIA)
);

CREATE TABLE RTC_ENQUADRAMENTO_REGIME_SN (
    ERSN_ID INTEGER NOT NULL,
    ERSN_VOCABULARIO_REGIME VARCHAR(16) NOT NULL,
    ERSN_CRT INTEGER DEFAULT NULL,
    ERSN_TPREGIMEIBSCBS INTEGER DEFAULT NULL,
    ERSN_OPSIMPNAC INTEGER DEFAULT NULL,
    ERSN_REGAPIBSCBSSN INTEGER DEFAULT NULL,
    ERSN_RASN_ID INTEGER NOT NULL,
    ERSN_INICIO_VIGENCIA TIMESTAMP NOT NULL,
    ERSN_FIM_VIGENCIA TIMESTAMP DEFAULT NULL,
    CONSTRAINT PK_RTC_ENQUADRAMENTO_REGIME_SN PRIMARY KEY (ERSN_ID),
    CONSTRAINT FK_RTC_ERSN_RASN FOREIGN KEY (ERSN_RASN_ID) REFERENCES RTC_REGIME_APURACAO_SN (RASN_ID),
    CONSTRAINT CK_RTC_ERSN_VOCABULARIO_REGIME CHECK (ERSN_VOCABULARIO_REGIME IN ('CRT', 'NFSE')),
    CONSTRAINT CK_RTC_ERSN_CRT CHECK (ERSN_CRT IS NULL OR ERSN_CRT IN (1, 2, 3, 4)),
    CONSTRAINT CK_RTC_ERSN_TPREGIMEIBSCBS CHECK (ERSN_TPREGIMEIBSCBS IS NULL OR ERSN_TPREGIMEIBSCBS IN (1, 2)),
    CONSTRAINT CK_RTC_ERSN_OPSIMPNAC CHECK (ERSN_OPSIMPNAC IS NULL OR ERSN_OPSIMPNAC IN (1, 2, 3, 4)),
    CONSTRAINT CK_RTC_ERSN_REGAPIBSCBSSN CHECK (ERSN_REGAPIBSCBSSN IS NULL OR ERSN_REGAPIBSCBSSN IN (1, 2, 3)),
    CONSTRAINT CK_RTC_ERSN_CAMPOS_VOCABULARIO CHECK ((ERSN_VOCABULARIO_REGIME = 'CRT' AND ERSN_CRT IS NOT NULL AND ERSN_OPSIMPNAC IS NULL AND ERSN_REGAPIBSCBSSN IS NULL) OR (ERSN_VOCABULARIO_REGIME = 'NFSE' AND ERSN_CRT IS NULL AND ERSN_TPREGIMEIBSCBS IS NULL AND ERSN_OPSIMPNAC IS NOT NULL AND ERSN_REGAPIBSCBSSN IS NOT NULL)),
    CONSTRAINT CK_RTC_ERSN_VIG CHECK (ERSN_FIM_VIGENCIA IS NULL OR ERSN_FIM_VIGENCIA >= ERSN_INICIO_VIGENCIA)
);

CREATE TABLE RTC_TIPO_DFE_CALCULO_SN (
    TDCS_ID INTEGER NOT NULL,
    TDCS_TPDF_ID INTEGER NOT NULL,
    TDCS_INICIO_VIGENCIA TIMESTAMP NOT NULL,
    TDCS_FIM_VIGENCIA TIMESTAMP DEFAULT NULL,
    TDCS_VOCABULARIO_REGIME VARCHAR(16) DEFAULT 'CRT' NOT NULL,
    TDCS_CASAS_ALIQUOTA_CALCULO INTEGER DEFAULT NULL,
    TDCS_MAXIMO_ITENS INTEGER DEFAULT NULL,
    TDCS_IN_ADMITE_IS SMALLINT DEFAULT 1 NOT NULL,
    CONSTRAINT PK_RTC_TIPO_DFE_CALCULO_SN PRIMARY KEY (TDCS_ID),
    CONSTRAINT FK_RTC_TDCS_TPDF FOREIGN KEY (TDCS_TPDF_ID) REFERENCES RTC_TIPO_DFE (TPDF_ID),
    CONSTRAINT CK_RTC_TDCS_VOCABULARIO_REGIME CHECK (TDCS_VOCABULARIO_REGIME IN ('CRT', 'NFSE')),
    CONSTRAINT CK_RTC_TDCS_CASAS_ALIQ_CALCULO CHECK (TDCS_CASAS_ALIQUOTA_CALCULO IS NULL OR (TDCS_CASAS_ALIQUOTA_CALCULO >= 0 AND TDCS_CASAS_ALIQUOTA_CALCULO <= 34)),
    CONSTRAINT CK_RTC_TDCS_MAXIMO_ITENS CHECK (TDCS_MAXIMO_ITENS IS NULL OR TDCS_MAXIMO_ITENS >= 1),
    CONSTRAINT CK_RTC_TDCS_ADMITE_IS CHECK (TDCS_IN_ADMITE_IS IN (0, 1)),
    CONSTRAINT CK_RTC_TDCS_VIG CHECK (TDCS_FIM_VIGENCIA IS NULL OR TDCS_FIM_VIGENCIA >= TDCS_INICIO_VIGENCIA)
);

CREATE TABLE RTC_TIPO_DFE_ATIVIDADE_SN (
    TDAS_ID INTEGER NOT NULL,
    TDAS_ATSN_ID INTEGER NOT NULL,
    TDAS_TPDF_ID INTEGER NOT NULL,
    TDAS_INICIO_VIGENCIA TIMESTAMP NOT NULL,
    TDAS_FIM_VIGENCIA TIMESTAMP DEFAULT NULL,
    CONSTRAINT PK_RTC_TIPO_DFE_ATIVIDADE_SN PRIMARY KEY (TDAS_ID),
    CONSTRAINT FK_RTC_TDAS_ATSN FOREIGN KEY (TDAS_ATSN_ID) REFERENCES RTC_ATIVIDADE_SIMPLES_NACIONAL (ATSN_ID),
    CONSTRAINT FK_RTC_TDAS_TPDF FOREIGN KEY (TDAS_TPDF_ID) REFERENCES RTC_TIPO_DFE (TPDF_ID),
    CONSTRAINT CK_RTC_TDAS_VIG CHECK (TDAS_FIM_VIGENCIA IS NULL OR TDAS_FIM_VIGENCIA >= TDAS_INICIO_VIGENCIA)
);

CREATE TABLE RTC_TRANSICAO_ALIQ_CMPR_GOV_SN (
    TACG_ID INTEGER NOT NULL,
    TACG_FATOR NUMERIC(7,4) NOT NULL,
    TACG_INICIO_VIGENCIA TIMESTAMP NOT NULL,
    TACG_FIM_VIGENCIA TIMESTAMP DEFAULT NULL,
    CONSTRAINT PK_RTC_TRANS_ALIQ_CMPR_GOV_SN PRIMARY KEY (TACG_ID),
    CONSTRAINT CK_RTC_TACG_FATOR CHECK (TACG_FATOR >= 0 AND TACG_FATOR <= 1),
    CONSTRAINT CK_RTC_TACG_VIG CHECK (TACG_FIM_VIGENCIA IS NULL OR TACG_FIM_VIGENCIA >= TACG_INICIO_VIGENCIA)
);

CREATE TABLE RTC_SITUACAO_ISS_PAR_ALIQ_SN (
    SIPA_ID INTEGER NOT NULL,
    SIPA_CAMPO VARCHAR(32) NOT NULL,
    SIPA_VALOR INTEGER NOT NULL,
    SIPA_REGRA VARCHAR(32) NOT NULL,
    SIPA_TIPO_ALIQUOTA VARCHAR(32) NOT NULL,
    SIPA_ORDEM INTEGER NOT NULL,
    SIPA_INICIO_VIGENCIA TIMESTAMP NOT NULL,
    SIPA_FIM_VIGENCIA TIMESTAMP DEFAULT NULL,
    CONSTRAINT PK_RTC_SITUACAO_ISS_PAR_ALIQ_SN PRIMARY KEY (SIPA_ID),
    CONSTRAINT CK_RTC_SIPA_CAMPO CHECK (SIPA_CAMPO IN ('CRT', 'regApIBSCBSSN', 'regApTribSN', 'tribISSQN', 'tpBM', 'tpRetISSQN')),
    CONSTRAINT CK_RTC_SIPA_REGRA CHECK (SIPA_REGRA IN ('ISS_FORA_DO_SIMPLES', 'ISS_NAO_INCIDE', 'ISENCAO_MUNICIPAL', 'ISS_RETIDO')),
    CONSTRAINT CK_RTC_SIPA_TIPO_ALIQUOTA CHECK (SIPA_TIPO_ALIQUOTA IN ('SEM_REDISTRIBUICAO', 'COM_REDISTRIBUICAO')),
    CONSTRAINT CK_RTC_SIPA_ORDEM CHECK (SIPA_ORDEM >= 1),
    CONSTRAINT CK_RTC_SIPA_VIG CHECK (SIPA_FIM_VIGENCIA IS NULL OR SIPA_FIM_VIGENCIA >= SIPA_INICIO_VIGENCIA)
);

ALTER TABLE NFSE ADD PC_CORTE_SIT SMALLINT;
ALTER TABLE NOTAFISCAL ADD PC_CORTE_SIT SMALLINT;
ALTER TABLE REGIME_IBS_CBS_SIMPLES ADD TP_REGIME_IBSCBS SMALLINT;
ALTER TABLE REGIME_IBS_CBS_SIMPLES ADD CONSTRAINT CK_REGIME_SIMPLES_TPREGIME CHECK (TP_REGIME_IBSCBS IS NULL OR TP_REGIME_IBSCBS BETWEEN 1 AND 4);
ALTER TABLE OP_FISCAIS_IBSCBS ADD CATIVSN VARCHAR(2);
ALTER TABLE NOTAFISCAL ADD TPREGIMEIBSCBS SMALLINT;
ALTER TABLE NOTAFISCAL ADD VIBSSN NUMERIC_13_2;
ALTER TABLE NOTAFISCAL ADD VCBSSN NUMERIC_13_2;
ALTER TABLE NFCE ADD CRT CHAR(1);
ALTER TABLE NFCE ADD TPREGIMEIBSCBS SMALLINT;
ALTER TABLE NFCE ADD VIBSSN NUMERIC_13_2;
ALTER TABLE NFCE ADD VCBSSN NUMERIC_13_2;
ALTER TABLE TIPMODELO ADD GRUPO_FISCAL_IBSCBS CHAR(36);
ALTER TABLE TIPMODELO ADD CONSTRAINT FK_TIPMODELO_GRPFSCL_IBSCBS FOREIGN KEY (GRUPO_FISCAL_IBSCBS) REFERENCES GRUPOS_FISCAIS (ID) ON UPDATE CASCADE ON DELETE SET NULL;
ALTER TABLE DFE_TRIB_IBSCBS ADD CATIVSN VARCHAR(2);
CREATE TABLE DFE_TRIB_GTRIBSN (
  ID     CHAR(36) NOT NULL,
  PIBSSN NUMERIC_3_4,
  VIBSSN NUMERIC_13_2,
  PCBSSN NUMERIC_3_4 NOT NULL,
  VCBSSN NUMERIC_13_2 NOT NULL,
  CONSTRAINT PK_DFE_TRIB_GTRIBSN PRIMARY KEY (ID),
  CONSTRAINT FK_DFE_TRIB_GTRIBSN FOREIGN KEY (ID) REFERENCES DFE_TRIB_IBSCBS (ID) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT CK_DFE_TRIB_GTRIBSN_IBS CHECK ((PIBSSN IS NULL AND VIBSSN IS NULL) OR (PIBSSN IS NOT NULL AND VIBSSN IS NOT NULL))
);

ALTER TABLE PEDVENDA ADD NF_AC_IBS T_N_GERAL;
ALTER TABLE PEDVENDA ADD NF_AC_CBS T_N_GERAL;
ALTER TABLE PEDVENDA ADD NF_AC_IS T_N_GERAL;

ALTER TABLE OP_INTERNAS ADD SENTIDO SMALLINT;
ALTER TABLE OP_INTERNAS ADD CONSTRAINT CK_OP_INTERNAS_SENTIDO CHECK ((SENTIDO IS NULL) OR (SENTIDO IN (1, 2)));

CREATE TABLE OP_INTERNAS_CUSTO (
  OP_INTERNA_ID CHAR(36) NOT NULL,
  CREDITO_REGULAR SMALLINT,
  CREDITO_MONOFASICO SMALLINT,
  DATA_CADASTRO TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
  DATA_ALTERACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
  CONSTRAINT PK_OP_INTERNAS_CUSTO PRIMARY KEY (OP_INTERNA_ID),
  CONSTRAINT FK_OP_INTERNAS_CUSTO_OP FOREIGN KEY (OP_INTERNA_ID) REFERENCES OP_INTERNAS (ID) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT CK_OP_INT_CUSTO_CRED_REG CHECK ((CREDITO_REGULAR IS NULL) OR (CREDITO_REGULAR IN (0, 1, 2))),
  CONSTRAINT CK_OP_INT_CUSTO_CRED_MONO CHECK ((CREDITO_MONOFASICO IS NULL) OR (CREDITO_MONOFASICO IN (0, 1, 2)))
);

CREATE TABLE ALIQUOTA_NOMINAL (
  ID               CHAR(36)      NOT NULL,
  ORIGEM           SMALLINT      NOT NULL,
  TIPO_TRIBUTO     SMALLINT      NOT NULL,
  TIPO_ALIQUOTA    SMALLINT      NOT NULL,
  CODIGO_UF_IBGE   INTEGER,
  CODIGO_MUN_IBGE  INTEGER,
  ALIQUOTA         NUMERIC(7, 4) NOT NULL,
  INICIO_VIGENCIA  TIMESTAMP     NOT NULL,
  FIM_VIGENCIA     TIMESTAMP     DEFAULT NULL,
  FONTE_OFICIAL    VARCHAR(1000) NOT NULL,
  ATIVO            SMALLINT      DEFAULT 1 NOT NULL,
  REVISAO_PENDENTE SMALLINT      DEFAULT 0 NOT NULL,
  REVISADO_EM      TIMESTAMP,
  REL_LOGICO       SMALLINT,
  ATUALIZADO_EM    TIMESTAMP,
  CONSTRAINT PK_ALIQUOTA_NOMINAL PRIMARY KEY (ID),
  CONSTRAINT CK_ALIQ_NOM_ORIGEM CHECK (ORIGEM IN (1, 2)),
  CONSTRAINT CK_ALIQ_NOM_TRIBUTO CHECK (TIPO_TRIBUTO IN (2, 3, 4)),
  CONSTRAINT CK_ALIQ_NOM_TIPO CHECK (TIPO_ALIQUOTA IN (1, 2) AND (TIPO_TRIBUTO <> 2 OR TIPO_ALIQUOTA = 1)),
  CONSTRAINT CK_ALIQ_NOM_ENTE CHECK ((TIPO_ALIQUOTA = 1 AND CODIGO_UF_IBGE IS NULL AND CODIGO_MUN_IBGE IS NULL) OR (TIPO_ALIQUOTA = 2 AND TIPO_TRIBUTO = 3 AND CODIGO_UF_IBGE IS NOT NULL AND CODIGO_MUN_IBGE IS NULL) OR (TIPO_ALIQUOTA = 2 AND TIPO_TRIBUTO = 4 AND CODIGO_UF_IBGE IS NOT NULL AND CODIGO_MUN_IBGE IS NOT NULL)),
  CONSTRAINT CK_ALIQ_NOM_VALOR CHECK (ALIQUOTA >= 0 AND ALIQUOTA <= 100),
  CONSTRAINT CK_ALIQ_NOM_VIGENCIA CHECK (FIM_VIGENCIA IS NULL OR FIM_VIGENCIA >= INICIO_VIGENCIA),
  CONSTRAINT CK_ALIQ_NOM_ATIVO CHECK (ATIVO IN (0, 1)),
  CONSTRAINT CK_ALIQ_NOM_REV_PEND CHECK (REVISAO_PENDENTE IN (0, 1)),
  CONSTRAINT CK_ALIQ_NOM_REL_LOG CHECK (REL_LOGICO IS NULL OR REL_LOGICO >= 0)
);

CREATE INDEX IDX_ALIQ_NOM_BUSCA ON ALIQUOTA_NOMINAL (ATIVO, TIPO_TRIBUTO, TIPO_ALIQUOTA, INICIO_VIGENCIA);
CREATE INDEX IDX_ALIQ_NOM_UF ON ALIQUOTA_NOMINAL (CODIGO_UF_IBGE);
CREATE INDEX IDX_ALIQ_NOM_MUN ON ALIQUOTA_NOMINAL (CODIGO_MUN_IBGE);
CREATE INDEX IDX_ALIQ_NOM_REL_LOG ON ALIQUOTA_NOMINAL (REL_LOGICO);

INSERT INTO ALIQUOTA_NOMINAL (ID, ORIGEM, TIPO_TRIBUTO, TIPO_ALIQUOTA, CODIGO_UF_IBGE, CODIGO_MUN_IBGE, ALIQUOTA, INICIO_VIGENCIA, FIM_VIGENCIA, FONTE_OFICIAL, ATIVO, REVISAO_PENDENTE, REVISADO_EM, REL_LOGICO, ATUALIZADO_EM) VALUES ('01940000-0000-7000-8000-000000000201', 1, 2, 1, NULL, NULL, 10.40, '2027-01-01', '2027-12-31', 'A Resolução do Senado Federal nº 61/2026, art. 1º fixou a referência em 10,50%. O art. 347 da LC nº 214/2025 reduz 0,10 ponto percentual.', 1, 0, NULL, 1, '2026-12-29 00:00:00');
INSERT INTO ALIQUOTA_NOMINAL (ID, ORIGEM, TIPO_TRIBUTO, TIPO_ALIQUOTA, CODIGO_UF_IBGE, CODIGO_MUN_IBGE, ALIQUOTA, INICIO_VIGENCIA, FIM_VIGENCIA, FONTE_OFICIAL, ATIVO, REVISAO_PENDENTE, REVISADO_EM, REL_LOGICO, ATUALIZADO_EM) VALUES ('01940000-0000-7000-8000-000000000301', 1, 3, 1, NULL, NULL, 0.05, '2027-01-01', '2028-12-31', 'Art. 127 do ADCT, incluído pela EC nº 132/2023, e art. 344 da LC nº 214/2025.', 1, 0, NULL, 1, '2026-12-29 00:00:00');
INSERT INTO ALIQUOTA_NOMINAL (ID, ORIGEM, TIPO_TRIBUTO, TIPO_ALIQUOTA, CODIGO_UF_IBGE, CODIGO_MUN_IBGE, ALIQUOTA, INICIO_VIGENCIA, FIM_VIGENCIA, FONTE_OFICIAL, ATIVO, REVISAO_PENDENTE, REVISADO_EM, REL_LOGICO, ATUALIZADO_EM) VALUES ('01940000-0000-7000-8000-000000000401', 1, 4, 1, NULL, NULL, 0.05, '2027-01-01', '2028-12-31', 'Art. 127 do ADCT, incluído pela EC nº 132/2023, e art. 344 da LC nº 214/2025.', 1, 0, NULL, 1, '2026-12-29 00:00:00');
