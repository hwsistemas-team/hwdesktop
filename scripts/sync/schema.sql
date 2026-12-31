CREATE TABLE IF NOT EXISTS marco_fiscal (
  chave                TEXT PRIMARY KEY,
  vigencia_producao    TEXT NOT NULL,
  vigencia_homologacao TEXT NOT NULL,
  relogio_logico       SMALLINT NOT NULL,
  atualizado_em        TEXT,
  CHECK (relogio_logico BETWEEN 0 AND 32767)
);

CREATE INDEX IF NOT EXISTS idx_marco_fiscal_relogio_logico ON marco_fiscal (relogio_logico);

CREATE TABLE IF NOT EXISTS aliquota_nominal (
  id              TEXT    NOT NULL,
  tipo_tributo    INTEGER NOT NULL CHECK (tipo_tributo IN (2, 3, 4)),
  tipo_aliquota   INTEGER NOT NULL CHECK (tipo_aliquota IN (1, 2) AND (tipo_tributo <> 2 OR tipo_aliquota = 1)),
  codigo_uf_ibge  INTEGER DEFAULT NULL,
  codigo_mun_ibge INTEGER DEFAULT NULL,
  aliquota        REAL    NOT NULL CHECK (aliquota >= 0 AND aliquota <= 100),
  inicio_vigencia TEXT    NOT NULL,
  fim_vigencia    TEXT    DEFAULT NULL CHECK (fim_vigencia IS NULL OR fim_vigencia >= inicio_vigencia),
  fonte_oficial   TEXT    NOT NULL CHECK (length(trim(fonte_oficial)) > 0),
  ativo           INTEGER NOT NULL DEFAULT 1 CHECK (ativo IN (0, 1)),
  relogio_logico  INTEGER NOT NULL CHECK (relogio_logico BETWEEN 1 AND 32767),
  atualizado_em   TEXT    DEFAULT NULL,
  CONSTRAINT pk_aliquota_nominal PRIMARY KEY (id),
  CONSTRAINT ck_aliquota_nominal_ente CHECK (
    (tipo_aliquota = 1 AND codigo_uf_ibge IS NULL AND codigo_mun_ibge IS NULL) OR
    (tipo_aliquota = 2 AND tipo_tributo = 3 AND codigo_uf_ibge IS NOT NULL AND codigo_mun_ibge IS NULL) OR
    (tipo_aliquota = 2 AND tipo_tributo = 4 AND codigo_uf_ibge IS NOT NULL AND codigo_mun_ibge IS NOT NULL)
  )
);

CREATE INDEX IF NOT EXISTS idx_aliquota_nominal_relogio ON aliquota_nominal (relogio_logico);
CREATE INDEX IF NOT EXISTS idx_aliquota_nominal_busca ON aliquota_nominal (ativo, tipo_tributo, tipo_aliquota, inicio_vigencia);
