CREATE DATABASE doces;
USE doces;

CREATE TABLE produtos(
    id INTEGER AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50),
    valor DECIMAL(10,2),
    qtd_unidades INTEGER,
    estoque INTEGER
);

CREATE TABLE clientes(
    cpf BIGINT PRIMARY KEY,
    nome VARCHAR(150),
    email VARCHAR(150),
    telefone VARCHAR(13),
    endereco VARCHAR(250)
);

CREATE TABLE vendas(
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    id_cliente BIGINT,
    horario DATETIME DEFAULT CURRENT_TIMESTAMP,
    total DECIMAL(10,2),
    FOREIGN KEY (id_cliente) REFERENCES clientes(cpf)
);

CREATE TABLE itens_vendas(
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    id_produto INTEGER,
    id_venda INTEGER,
    quantidade INTEGER,
    FOREIGN KEY (id_produto) REFERENCES produtos(id),
    FOREIGN KEY (id_venda) REFERENCES vendas(id)
);

INSERT INTO produtos (nome, estoque, qtd_unidades, valor) VALUES
('Bala Fini Beijos', 10, 100, 18.90),
('Bala Fini Minhocas', 8, 100, 18.90),
('Bala de Gelatina Dentadura', 6, 50, 15.00),
('Pirulito Pop', 12, 50, 12.50),
('Paçoca Rolha', 15, 100, 22.00),
('Chocolate Bis', 10, 20, 32.00),
('Bombom Sonho de Valsa', 8, 50, 45.00),
('Bombom Ouro Branco', 8, 50, 45.00),
('Bala 7 Belo', 10, 100, 14.00),
('Bala Mentos', 6, 40, 28.00),
('Chiclete Trident', 10, 21, 25.00),
('Bala Halls', 8, 20, 24.00),
('Bala Tic Tac', 6, 24, 35.00),
('Chocolate Kit Kat', 8, 24, 48.00),
('Chocolate Snickers', 6, 24, 52.00),
('Chocolate M&M', 5, 24, 58.00),
('Jujuba', 10, 100, 16.00),
('Marshmallow', 8, 50, 20.00),
('Doce de Leite', 6, 12, 36.00),
('Goma de Mascar', 10, 30, 22.00);