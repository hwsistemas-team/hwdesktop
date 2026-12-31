CREATE TABLE aliquota_nominal (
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

CREATE INDEX idx_aliquota_nominal_relogio ON aliquota_nominal (relogio_logico);
CREATE INDEX idx_aliquota_nominal_busca ON aliquota_nominal (ativo, tipo_tributo, tipo_aliquota, inicio_vigencia);

INSERT INTO aliquota_nominal (id, tipo_tributo, tipo_aliquota, codigo_uf_ibge, codigo_mun_ibge, aliquota, inicio_vigencia, fim_vigencia, fonte_oficial, ativo, relogio_logico, atualizado_em) VALUES ('01940000-0000-7000-8000-000000000201', 2, 1, NULL, NULL, 10.40, '2027-01-01', '2027-12-31', 'A Resolução do Senado Federal nº 61/2026, art. 1º fixou a referência em 10,50%. O art. 347 da LC nº 214/2025 reduz 0,10 ponto percentual.', 1, 1, '2026-12-29 00:00:00');
INSERT INTO aliquota_nominal (id, tipo_tributo, tipo_aliquota, codigo_uf_ibge, codigo_mun_ibge, aliquota, inicio_vigencia, fim_vigencia, fonte_oficial, ativo, relogio_logico, atualizado_em) VALUES ('01940000-0000-7000-8000-000000000301', 3, 1, NULL, NULL, 0.05, '2027-01-01', '2028-12-31', 'Art. 127 do ADCT, incluído pela EC nº 132/2023, e art. 344 da LC nº 214/2025.', 1, 1, '2026-12-29 00:00:00');
INSERT INTO aliquota_nominal (id, tipo_tributo, tipo_aliquota, codigo_uf_ibge, codigo_mun_ibge, aliquota, inicio_vigencia, fim_vigencia, fonte_oficial, ativo, relogio_logico, atualizado_em) VALUES ('01940000-0000-7000-8000-000000000401', 4, 1, NULL, NULL, 0.05, '2027-01-01', '2028-12-31', 'Art. 127 do ADCT, incluído pela EC nº 132/2023, e art. 344 da LC nº 214/2025.', 1, 1, '2026-12-29 00:00:00');
