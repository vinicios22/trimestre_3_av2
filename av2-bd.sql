11_script_vest_shop.sql
100%
-- ==========================================
-- 0. REMOÇÃO DE TABELAS EXISTENTES (CASO NECESSÁRIO)
-- ==========================================
DROP TABLE IF EXISTS log_auditoria_banimento CASCADE;
DROP TABLE IF EXISTS denuncia_produto CASCADE;
DROP TABLE IF EXISTS notificacao_sistema CASCADE;
DROP TABLE IF EXISTS interacao_recomendacao CASCADE;
DROP TABLE IF EXISTS item_pedido CASCADE;
DROP TABLE IF EXISTS pedido CASCADE;
DROP TABLE IF EXISTS perfil_preferencias_cliente CASCADE;
DROP TABLE IF EXISTS produto CASCADE;
DROP TABLE IF EXISTS cotacao_moeda CASCADE;
DROP TABLE IF EXISTS usuario CASCADE;

-- Remoção dos ENUMs caso já existam
DROP TYPE IF EXISTS status_notificacao_enum;
DROP TYPE IF EXISTS status_denuncia_enum;
DROP TYPE IF EXISTS status_pedido_enum;
DROP TYPE IF EXISTS status_produto_enum;
DROP TYPE IF EXISTS estilo_preferencia_enum;
DROP TYPE IF EXISTS tipo_perfil_user;

-- ==========================================
-- CRIAÇÃO DOS TIPOS ENUM
-- ==========================================
CREATE TYPE tipo_perfil_user AS ENUM ('COMPRADOR', 'ANUNCIANTE', 'GESTOR', 'ADMIN');
CREATE TYPE estilo_preferencia_enum AS ENUM ('CASUAL', 'SOCIAL', 'ESPORTIVO', 'STREETWEAR', 'VINTAGE', 'MINIMALISTA');
CREATE TYPE status_produto_enum AS ENUM ('ATIVO', 'PAUSADO', 'BLOQUEADO', 'ESGOTADO');
CREATE TYPE status_pedido_enum AS ENUM ('PENDENTE', 'PAGO', 'ENVIADO', 'ENTREGUE', 'CANCELADO');
CREATE TYPE status_denuncia_enum AS ENUM ('ABERTA', 'EM_ANALISE', 'PROCEDENTE', 'IMPROCEDENTE');
CREATE TYPE status_notificacao_enum AS ENUM ('PENDENTE', 'ENVIADA', 'FALHA', 'CANCELADA');

-- ==========================================
-- 1. TABELA: usuario
-- ==========================================
CREATE TABLE usuario (
    id_usuario SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    senha_hash VARCHAR(255) NOT NULL,
    data_nascimento DATE NOT NULL,
    eh_maior_idade BOOLEAN NOT NULL,
    tipo_perfil tipo_perfil_user NOT NULL,
    participa_programa_fidelidade BOOLEAN DEFAULT FALSE,
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_usuario_email UNIQUE (email)
);

-- ==========================================
-- 2. TABELA: cotacao_moeda
-- ==========================================
CREATE TABLE cotacao_moeda (
    id_cotacao_moeda SERIAL PRIMARY KEY,
    codigo_moeda VARCHAR(3) NOT NULL,
    nome_moeda VARCHAR(50) NOT NULL,
    taxa_conversao_brl DECIMAL(10,4) NOT NULL,
    data_ultima_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_cotacao_moeda_codigo UNIQUE (codigo_moeda)
);

-- ==========================================
-- 3. TABELA: produto
-- ==========================================
CREATE TABLE produto (
    id_produto SERIAL PRIMARY KEY,
    fk_usuario INT NOT NULL,
    nome VARCHAR(150) NOT NULL,
    marca VARCHAR(100) NOT NULL,
    descricao TEXT,
    tamanho VARCHAR(10) NOT NULL,
    genero_indicado VARCHAR(20),
    estilo estilo_preferencia_enum NOT NULL,
    preco_base_brl DECIMAL(10,2) NOT NULL,
    quantidade_estoque INT NOT NULL,
    status status_produto_enum NOT NULL,
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_produto_usuario FOREIGN KEY (fk_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
);

-- ==========================================
-- 4. TABELA: perfil_preferencias_cliente
-- ==========================================
CREATE TABLE perfil_preferencias_cliente (
    id_perfil_preferencias_cliente SERIAL PRIMARY KEY,
    fk_usuario INT NOT NULL,
    genero VARCHAR(20),
    faixa_etaria INT,
    tamanho_habitual VARCHAR(10),
    estilo_predominante estilo_preferencia_enum,
    orcamento_medio DECIMAL(10,2),
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_perfil_preferencias_cliente_usuario UNIQUE (fk_usuario),
    CONSTRAINT fk_perfil_preferencias_cliente_usuario FOREIGN KEY (fk_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
);

-- ==========================================
-- 5. TABELA: pedido
-- ==========================================
CREATE TABLE pedido (
    id_pedido SERIAL PRIMARY KEY,
    fk_usuario INT NOT NULL,
    codigo_moeda_utilizada VARCHAR(3) NOT NULL,
    valor_subtotal DECIMAL(10,2) NOT NULL,
    valor_frete DECIMAL(10,2) NOT NULL,
    isento_frete BOOLEAN DEFAULT FALSE,
    cep_destino VARCHAR(9) NOT NULL,
    regiao_metropolitana BOOLEAN DEFAULT FALSE,
    status status_pedido_enum NOT NULL,
    data_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_pedido_usuario FOREIGN KEY (fk_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
);

-- ==========================================
-- 6. TABELA: item_pedido
-- ==========================================
CREATE TABLE item_pedido (
    id_item_pedido SERIAL PRIMARY KEY,
    fk_pedido INT NOT NULL,
    fk_produto INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario_moeda_local DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_item_pedido_pedido FOREIGN KEY (fk_pedido) REFERENCES pedido(id_pedido) ON DELETE CASCADE,
    CONSTRAINT fk_item_pedido_produto FOREIGN KEY (fk_produto) REFERENCES produto(id_produto) ON DELETE CASCADE
);

-- ==========================================
-- 7. TABELA: interacao_recomendacao
-- ==========================================
CREATE TABLE interacao_recomendacao (
    id_interacao_recomendacao SERIAL PRIMARY KEY,
    fk_usuario INT NOT NULL,
    fk_produto INT NOT NULL,
    curtiu BOOLEAN DEFAULT FALSE,
    pesquisou BOOLEAN DEFAULT FALSE,
    visualizou BOOLEAN DEFAULT FALSE,
    data_interacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_interacao_recomendacao_usuario FOREIGN KEY (fk_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE,
    CONSTRAINT fk_interacao_recomendacao_produto FOREIGN KEY (fk_produto) REFERENCES produto(id_produto) ON DELETE CASCADE
);

-- ==========================================
-- 8. TABELA: notificacao_sistema
-- ==========================================
CREATE TABLE notificacao_sistema (
    id_notificacao_sistema SERIAL PRIMARY KEY,
    fk_usuario INT NOT NULL,
    tipo_notificacao VARCHAR(50) NOT NULL,
    titulo VARCHAR(150) NOT NULL,
    mensagem TEXT NOT NULL,
    canal VARCHAR(20) NOT NULL,
    status status_notificacao_enum NOT NULL,
    opt_out_respeitado BOOLEAN DEFAULT TRUE,
    data_envio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_notificacao_sistema_usuario FOREIGN KEY (fk_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
);

-- ==========================================
-- 9. TABELA: denuncia_produto
-- ==========================================
CREATE TABLE denuncia_produto (
    id_denuncia_produto SERIAL PRIMARY KEY,
    fk_produto INT NOT NULL,
    fk_usuario INT NOT NULL,
    motivo_denuncia TEXT NOT NULL,
    evidencia_url VARCHAR(255),
    status status_denuncia_enum NOT NULL,
    data_denuncia TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_denuncia_produto_produto FOREIGN KEY (fk_produto) REFERENCES produto(id_produto) ON DELETE CASCADE,
    CONSTRAINT fk_denuncia_produto_usuario FOREIGN KEY (fk_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
);

-- ==========================================
-- 10. TABELA: log_auditoria_banimento
-- ==========================================
CREATE TABLE log_auditoria_banimento (
    id_log_auditoria_banimento SERIAL PRIMARY KEY,
    fk_usuario_banido INT NOT NULL,
    fk_usuario_gestor INT NOT NULL,
    motivo_banimento TEXT NOT NULL,
    quantidade_evidencias_confirmadas INT NOT NULL,
    saldo_retido_ressarcimento DECIMAL(10,2),
    data_acao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_log_auditoria_banimento_banido FOREIGN KEY (fk_usuario_banido) REFERENCES usuario(id_usuario) ON DELETE CASCADE,
    CONSTRAINT fk_log_auditoria_banimento_gestor FOREIGN KEY (fk_usuario_gestor) REFERENCES usuario(id_usuario) ON DELETE CASCADE
);


-- ==========================================
-- SCRIPT DE INSERÇÃO DIDÁTICA (DADOS REALISTAS)
-- ==========================================

-- 1. USUARIO
INSERT INTO usuario (nome, email, senha_hash, data_nascimento, eh_maior_idade, tipo_perfil, participa_programa_fidelidade) VALUES
('Ana Souza', 'ana.admin@vestshop.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '1988-04-12', TRUE, 'ADMIN', FALSE),
('Carlos Silva', 'carlos.gestor@vestshop.com', '$2y$10$8kR5vN2m1L0p9Q3w5e6r7u8i9o0p1a2s3d4f5g6h7j8k9l0z1x2c3v', '1985-09-23', TRUE, 'GESTOR', FALSE),
('Beatriz Lima', 'beatriz.lima@email.com', '$2y$10$3vB2nM1k9L8j7H6g5f4d3s2a1p0o9i8u7y6t5r4e3w2q1z0x9c8v7b', '1995-07-15', TRUE, 'COMPRADOR', TRUE),
('Daniel Oliveira', 'daniel.oli@email.com', '$2y$10$5tG7bN4m2V1c0x9z8l7k6j5h4g3f2d1s0a9p8o7i6u5y4t3r2e1w0q', '1991-11-30', TRUE, 'COMPRADOR', TRUE),
('Elena Rocha', 'elena.store@vestshop.com', '$2y$10$1qA2z3W4s5X6c7D8f9V0gHjKlPoIuYtReWqAsDfGhJkLzXcVbNm', '1987-02-18', TRUE, 'ANUNCIANTE', FALSE),
('Felipe Santos', 'felipe.modas@vestshop.com', '$2y$10$9p0O9i8U7y6T5r4E3w2Q1a0S9d8F7g6H5j4K3l2Z1x0C9v8B7n6M5', '1990-06-05', TRUE, 'ANUNCIANTE', FALSE),
('Gabriela Costa', 'gabriela.costa@email.com', '$2y$10$4bN5m6L7k8J9h0G1f2D3s4A5p6O7i8U9y0T1r2E3w4Q5a6S7d8F9g', '1998-12-09', TRUE, 'COMPRADOR', FALSE),
('Hugo Almeida', 'hugo.almeida@email.com', '$2y$10$7z8x9c0v1b2n3m4L5k6J7h8G9f0D1s2A3p4O5i6U7y8T9r0E1w2Q3', '1994-03-27', TRUE, 'COMPRADOR', TRUE),
('Isabela Martins', 'isabela.outlets@vestshop.com', '$2y$10$2w3e4r5t6y7u8i9o0p1a2s3d4f5g6h7j8k9l0z1x2c3v4b5n6m7k8', '1983-08-14', TRUE, 'ANUNCIANTE', FALSE),
('João Pereira', 'joao.pereira@email.com', '$2y$10$6m5n4b3v2c1x0z9l8k7j6h5g4f3d2s1a0p9o8i7u6y5t4r3e2w1q0', '1996-10-02', TRUE, 'COMPRADOR', FALSE);

-- 2. COTACAO_MOEDA
INSERT INTO cotacao_moeda (codigo_moeda, nome_moeda, taxa_conversao_brl) VALUES
('BRL', 'Real Brasileiro', 1.0000),
('USD', 'Dólar Americano', 5.7500),
('EUR', 'Euro', 6.2000),
('GBP', 'Libra Esterlina', 7.3500),
('ARS', 'Peso Argentino', 0.0058),
('CLP', 'Peso Chileno', 0.0061),
('CAD', 'Dólar Canadense', 4.1500),
('AUD', 'Dólar Australiano', 3.8000),
('JPY', 'Iene Japonês', 0.0380),
('CHF', 'Franco Suíço', 6.5500);

-- 3. PRODUTO
INSERT INTO produto (fk_usuario, nome, marca, descricao, tamanho, genero_indicado, estilo, preco_base_brl, quantidade_estoque, status) VALUES
(5, 'Camiseta Oversized Algodão Pima', 'UrbanWear', 'Camiseta de corte amplo em algodão peruano de alta gramatura.', 'G', 'UNISSEX', 'STREETWEAR', 119.90, 45, 'ATIVO'),
(5, 'Calça Alfaiataria Slim Fit', 'Elegance Co.', 'Calça social estruturada com elastano para maior conforto.', '42', 'MASCULINO', 'SOCIAL', 249.90, 20, 'ATIVO'),
(6, 'Jaqueta Jeans Vintage Lavagem Clara', 'RetroStyle', 'Jaqueta jeans 100% algodão com acabamento estonado.', 'M', 'FEMININO', 'VINTAGE', 289.00, 15, 'ATIVO'),
(6, 'Tênis Running Performance Air', 'StridePro', 'Tênis leve com amortecimento responsivo para corridas urbanas.', '40', 'UNISSEX', 'ESPORTIVO', 459.90, 30, 'ATIVO'),
(5, 'Suéter Tricô Minimalista Gola Careca', 'BasicLine', 'Suéter leve de tricô fino ideal para meia-estação.', 'P', 'FEMININO', 'MINIMALISTA', 169.90, 25, 'ATIVO'),
(6, 'Moletom Canguru Heavyweight', 'UrbanWear', 'Moletom flanelado com capuz duplo e bolso frontal.', 'GG', 'MASCULINO', 'STREETWEAR', 219.90, 18, 'ATIVO'),
(9, 'Bolsa Réplica Luxo Não Autorizada', 'FalsaGrife', 'Item denunciado por violação de propriedade intelectual.', 'UNICO', 'FEMININO', 'SOCIAL', 350.00, 5, 'BLOQUEADO'),
(5, 'Camisa Linho Misto Manga Curta', 'CasualBreeze', 'Camisa leve e respirável para dias quentes.', 'M', 'MASCULINO', 'CASUAL', 159.90, 35, 'ATIVO'),
(6, 'Legging Compressão Alta Cintura', 'FitMotion', 'Calça legging com tecido tecnológico zero transparência.', 'M', 'FEMININO', 'ESPORTIVO', 139.90, 40, 'ATIVO'),
(5, 'Blazer Estruturado Linho Natural', 'Elegance Co.', 'Blazer versátil para composições formais ou casuais.', 'G', 'FEMININO', 'SOCIAL', 329.90, 0, 'ESGOTADO');

-- 4. PERFIL_PREFERENCIAS_CLIENTE
INSERT INTO perfil_preferencias_cliente (fk_usuario, genero, faixa_etaria, tamanho_habitual, estilo_predominante, orcamento_medio) VALUES
(3, 'FEMININO', 31, 'M', 'MINIMALISTA', 250.00),
(4, 'MASCULINO', 35, 'G', 'CASUAL', 300.00),
(7, 'FEMININO', 28, 'P', 'STREETWEAR', 200.00),
(8, 'MASCULINO', 32, 'GG', 'ESPORTIVO', 400.00),
(10, 'MASCULINO', 30, 'M', 'SOCIAL', 350.00);

-- 5. PEDIDO
INSERT INTO pedido (fk_usuario, codigo_moeda_utilizada, valor_subtotal, valor_frete, isento_frete, cep_destino, regiao_metropolitana, status) VALUES
(3, 'BRL', 289.80, 0.00, TRUE, '80010-000', TRUE, 'ENTREGUE'),
(4, 'BRL', 409.80, 15.00, FALSE, '01310-100', TRUE, 'ENVIADO'),
(7, 'USD', 41.72, 5.00, FALSE, '22041-001', TRUE, 'PAGO'),
(8, 'BRL', 679.80, 0.00, TRUE, '30130-001', TRUE, 'ENTREGUE'),
(10, 'EUR', 66.10, 8.50, FALSE, '90010-150', FALSE, 'PENDENTE'),
(3, 'BRL', 139.90, 12.00, FALSE, '80010-000', TRUE, 'ENTREGUE'),
(4, 'BRL', 159.90, 0.00, TRUE, '01310-100', TRUE, 'CANCELADO'),
(7, 'BRL', 289.00, 18.00, FALSE, '22041-001', TRUE, 'PAGO'),
(8, 'BRL', 219.90, 0.00, TRUE, '30130-001', TRUE, 'ENVIADO'),
(10, 'BRL', 249.90, 22.00, FALSE, '90010-150', FALSE, 'ENTREGUE');

-- 6. ITEM_PEDIDO
INSERT INTO item_pedido (fk_pedido, fk_produto, quantidade, preco_unitario_moeda_local) VALUES
(1, 1, 1, 119.90),
(1, 5, 1, 169.90),
(2, 2, 1, 249.90),
(2, 8, 1, 159.90),
(3, 1, 2, 20.86),
(4, 4, 1, 459.90),
(4, 6, 1, 219.90),
(5, 2, 1, 40.31),
(6, 9, 1, 139.90),
(8, 3, 1, 289.00);

-- 7. INTERACAO_RECOMENDACAO
INSERT INTO interacao_recomendacao (fk_usuario, fk_produto, curtiu, pesquisou, visualizou) VALUES
(3, 5, TRUE, TRUE, TRUE),
(3, 10, TRUE, FALSE, TRUE),
(4, 8, FALSE, TRUE, TRUE),
(4, 2, TRUE, TRUE, TRUE),
(7, 1, TRUE, TRUE, TRUE),
(7, 3, TRUE, FALSE, TRUE),
(8, 4, TRUE, TRUE, TRUE),
(8, 6, FALSE, TRUE, TRUE),
(10, 2, TRUE, TRUE, TRUE),
(10, 8, FALSE, FALSE, TRUE);

-- 8. NOTIFICACAO_SISTEMA
INSERT INTO notificacao_sistema (fk_usuario, tipo_notificacao, titulo, mensagem, canal, status, opt_out_respeitado) VALUES
(3, 'PEDIDO_ENTREGUE', 'Seu pedido chegou!', 'O pedido #1 foi entregue com sucesso no endereço cadastrado.', 'PUSH', 'ENVIADA', TRUE),
(4, 'PEDIDO_ENVIADO', 'Pedido a caminho', 'Seu pedido #2 já está em rota de transporte.', 'EMAIL', 'ENVIADA', TRUE),
(7, 'PAGAMENTO_APROVADO', 'Pagamento confirmado', 'Recebemos a confirmação do seu pagamento em USD.', 'PUSH', 'ENVIADA', TRUE),
(8, 'FIDELIDADE', 'Pontos acumulados!', 'Você ganhou 680 pontos no programa de fidelidade VestShop.', 'EMAIL', 'ENVIADA', TRUE),
(10, 'LEMBRETE_CARRINHO', 'Finalize sua compra', 'Seu pedido #5 aguarda confirmação de pagamento.', 'PUSH', 'PENDENTE', TRUE),
(5, 'ESTOQUE_BAIXO', 'Produto esgotado', 'O item Blazer Estruturado Linho Natural atingiu estoque zero.', 'EMAIL', 'ENVIADA', TRUE),
(9, 'CONTA_SUSPENSA', 'Notificação de Auditoria', 'Sua conta de anunciante foi bloqueada por violação de políticas.', 'EMAIL', 'ENVIADA', TRUE),
(3, 'PROMOCAO', 'Novidades Minimalistas', 'Confira as novas peças selecionadas para o seu estilo.', 'PUSH', 'CANCELADA', TRUE),
(6, 'VENDA_REALIZADA', 'Nova venda efetuada!', 'Você realizou uma nova venda do produto Jaqueta Jeans Vintage.', 'PUSH', 'ENVIADA', TRUE),
(4, 'PEDIDO_CANCELADO', 'Pedido cancelado', 'O pedido #7 foi cancelado conforme sua solicitação.', 'EMAIL', 'ENVIADA', TRUE);

-- 9. DENUNCIA_PRODUTO
INSERT INTO denuncia_produto (fk_produto, fk_usuario, motivo_denuncia, evidencia_url, status) VALUES
(7, 3, 'Produto falsificado utilizando logomarca registrada sem autorização.', 'https://cdn.vestshop.com/evidencias/den_001.png', 'PROCEDENTE'),
(7, 4, 'Anúncio enganoso vendendo réplica como produto original.', 'https://cdn.vestshop.com/evidencias/den_002.png', 'PROCEDENTE'),
(7, 8, 'Material de baixa qualidade divergente da descrição oficial da marca.', 'https://cdn.vestshop.com/evidencias/den_003.png', 'PROCEDENTE'),
(1, 10, 'Suspeita de divergência na tabela de medidas informada.', 'https://cdn.vestshop.com/evidencias/den_004.png', 'IMPROCEDENTE'),
(3, 7, 'Foto do anúncio com iluminação diferente da cor real.', NULL, 'IMPROCEDENTE'),
(6, 4, 'Dúvida sobre composição do tecido informada na etiqueta.', 'https://cdn.vestshop.com/evidencias/den_006.png', 'EM_ANALISE'),
(4, 3, 'Possível duplicidade de anúncio do mesmo vendedor.', NULL, 'ABERTA'),
(8, 10, 'Prazo de postagem informado na descrição diverge do frete.', NULL, 'IMPROCEDENTE'),
(9, 7, 'Imagem ilustrativa com marca d água de terceiros.', 'https://cdn.vestshop.com/evidencias/den_009.png', 'EM_ANALISE'),
(2, 8, 'Preço promocional exibido de forma confusa na descrição.', NULL, 'ABERTA');

-- 10. LOG_AUDITORIA_BANIMENTO
INSERT INTO log_auditoria_banimento (fk_usuario_banido, fk_usuario_gestor, motivo_banimento, quantidade_evidencias_confirmadas, saldo_retido_ressarcimento) VALUES
(9, 2, 'Comercialização reincidente de produtos falsificados comprovada por múltiplas denúncias.', 3, 1450.00);


-- ==========================================
-- 11. CONSULTAS DE VALIDAÇÃO (TESTE RÁPIDO)
-- ==========================================

-- 1. Testar tabela usuario
SELECT * FROM usuario;

-- 2. Testar tabela cotacao_moeda
SELECT * FROM cotacao_moeda;

-- 3. Testar tabela produto
SELECT * FROM produto;

-- 4. Testar tabela perfil_preferencias_cliente
SELECT * FROM perfil_preferencias_cliente;

-- 5. Testar tabela pedido
SELECT * FROM pedido;

-- 6. Testar tabela item_pedido
SELECT * FROM item_pedido;

-- 7. Testar tabela interacao_recomendacao
SELECT * FROM interacao_recomendacao;

-- 8. Testar tabela notificacao_sistema
SELECT * FROM notificacao_sistema;

-- 9. Testar tabela denuncia_produto
SELECT * FROM denuncia_produto;

-- 10. Testar tabela log_auditoria_banimento
SELECT * FROM log_auditoria_banimento;
Exibindo 11_script_vest_shop.sql…

-- 1 
SELECT 
    codigo_moeda, 
    nome_moeda, 
    taxa_conversao_brl
FROM cotacao_moeda
WHERE taxa_conversao_brl > 1.0000
ORDER BY taxa_conversao_brl DESC;

SELECT 
    p.nome AS nome_produto, 
    p.marca, 
    p.preco_base_brl, 
    u.nome AS nome_anunciante
FROM produto p
INNER JOIN usuario u ON p.fk_usuario = u.id_usuario
WHERE p.status = 'ATIVO' 
  AND p.preco_base_brl < 200.00
ORDER BY p.preco_base_brl ASC;

