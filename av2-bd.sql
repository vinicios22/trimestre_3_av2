CREATE TABLE cotacao_moeda (
    id_cotacao_moeda SERIAL PRIMARY KEY,
    codigo_moeda VARCHAR(3) NOT NULL,
    nome_moeda VARCHAR(50) NOT NULL,
    taxa_conversao_brl DECIMAL(10,4) NOT NULL,
    data_ultima_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_cotacao_moeda_codigo UNIQUE (codigo_moeda)
);
