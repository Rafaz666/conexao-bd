-- Orçamento Participativo (PostgreSQL 16)
-- Script 2 de 2: povoamento. Dados fictícios, situados em 28/11/2026.
-- Rode depois do 01_criacao.sql.

INSERT INTO usuario (cpf, nome, email, senha_hash, situacao, tentativas_falhas, bloqueado_ate) VALUES
('00000000001','Ana Souza','ana@exemplo.com','hash_ficticio_01','ativa',0,NULL),
('00000000002','Bruno Lima','bruno@exemplo.com','hash_ficticio_02','ativa',0,NULL),
('00000000003','Carla Mendes','carla@exemplo.com','hash_ficticio_03','ativa',1,NULL),
('00000000004','Diego Alves','diego@exemplo.com','hash_ficticio_04','ativa',0,NULL),
('00000000005','Elisa Rocha','elisa@exemplo.com','hash_ficticio_05','ativa',0,NULL),
('00000000006','Fábio Nunes','fabio@exemplo.com','hash_ficticio_06','desativada',0,NULL),
('00000000007','Gabriela Dias','gabriela@exemplo.com','hash_ficticio_07','ativa',0,NULL),
('00000000008','Hugo Martins','hugo@exemplo.com','hash_ficticio_08','ativa',0,NULL),
('00000000009','Iara Costa','iara@exemplo.com','hash_ficticio_09','ativa',0,NULL),
('00000000010','João Pereira','joao@exemplo.com','hash_ficticio_10','ativa',0,NULL);

INSERT INTO regiao (id_regiao, nome) VALUES
(1,'Centro'), (2,'Campo Novo'), (3,'Planalto Universitário');

INSERT INTO cidadao (cpf, id_regiao) VALUES
('00000000001',1), ('00000000002',1), ('00000000003',2),
('00000000004',2), ('00000000005',3), ('00000000006',3);

INSERT INTO moderador (cpf) VALUES ('00000000007'), ('00000000008');

INSERT INTO administrador (cpf) VALUES ('00000000009'), ('00000000010');

INSERT INTO categoria (id_categoria, nome, descricao, situacao) VALUES
(1,'Saúde','Postos e serviços de saúde','ativa'),
(2,'Educação','Escolas, creches e bibliotecas','ativa'),
(3,'Infraestrutura','Ruas, iluminação e saneamento','ativa'),
(4,'Lazer','Praças e áreas esportivas','ativa');

INSERT INTO ciclo (id_ciclo, nome, qtd_votos, ini_envio, fim_envio, ini_votacao, fim_votacao, ini_analise, fim_analise) VALUES
(1,'Ciclo 2025',2,'2025-03-01','2025-03-31','2025-04-01','2025-04-30','2025-05-01','2025-05-31'),
(2,'Ciclo 2026',3,'2026-09-01','2026-09-30','2026-10-01','2026-10-31','2026-11-01','2026-12-15');

INSERT INTO dispoe_de (id_regiao, id_ciclo, valor_verba) VALUES
(1,1,200000.00), (2,1,150000.00), (3,1,100000.00),
(1,2,250000.00), (2,2,180000.00), (3,2,120000.00);

INSERT INTO proposta (id_proposta, titulo, descricao, data_envio, status, custo_estimado, cpf, id_categoria, id_regiao, id_ciclo) VALUES
(1,'Reforma da praça central','Novos bancos, piso e iluminação','2025-03-05 09:00','concluída',80000.00,'00000000001',4,1,1),
(2,'Ampliação do posto de saúde','Mais duas salas de atendimento','2025-03-08 14:30','em execução',110000.00,'00000000002',1,1,1),
(3,'Pavimentação de ruas','Calçamento de três ruas do bairro','2025-03-10 10:15','em licitação',120000.00,'00000000003',3,2,1),
(4,'Construção de ginásio','Ginásio coberto para a comunidade','2025-03-12 16:00','rejeitada',140000.00,'00000000004',4,2,1),
(5,'Biblioteca comunitária','Sala de leitura com acervo e computadores','2026-09-03 08:45','aprovada',60000.00,'00000000005',2,3,2),
(6,'Iluminação em LED','Troca das lâmpadas das vias principais','2026-09-07 11:20','em análise',90000.00,'00000000001',3,1,2),
(7,'Reforma da creche','Telhado, banheiros e parquinho','2026-09-10 15:10','em análise',95000.00,'00000000003',2,2,2),
(8,'Obra em terreno particular','Muro para um imóvel privado','2026-09-15 19:00','removida',30000.00,'00000000004',3,2,2);

INSERT INTO foto (num_foto, id_proposta, arquivo, nome_arquivo, data_envio) VALUES
(1,1,'/fotos/propostas/1/1.jpg','praca_antes.jpg','2025-03-05 09:02'),
(2,1,'/fotos/propostas/1/2.jpg','praca_bancos.jpg','2025-03-05 09:03'),
(1,3,'/fotos/propostas/3/1.jpg','rua_sem_calcamento.jpg','2025-03-10 10:18'),
(1,7,'/fotos/propostas/7/1.jpg','creche_telhado.jpg','2026-09-10 15:12');

INSERT INTO moderacao (id_moderacao, resultado, data, justificativa, observacoes, cpf, id_proposta) VALUES
(1,'aprovada','2025-03-06 10:00',NULL,NULL,'00000000007',1),
(2,'aprovada','2025-03-09 10:00',NULL,NULL,'00000000007',2),
(3,'aprovada','2025-03-11 09:30',NULL,NULL,'00000000008',3),
(4,'aprovada','2025-03-13 09:30',NULL,NULL,'00000000008',4),
(5,'aprovada','2026-09-04 10:00',NULL,NULL,'00000000007',5),
(6,'aprovada','2026-09-08 10:00',NULL,NULL,'00000000007',6),
(7,'aprovada','2026-09-11 14:00',NULL,'Fotos conferem com a descrição','00000000008',7),
(8,'rejeitada','2026-09-16 08:00','Fora do escopo comunitário',NULL,'00000000008',8);

INSERT INTO vota (cpf, id_proposta, data_hora) VALUES
('00000000001',1,'2025-04-02 08:10'),
('00000000001',2,'2025-04-02 08:11'),
('00000000002',1,'2025-04-05 19:40'),
('00000000003',3,'2025-04-07 12:00'),
('00000000003',4,'2025-04-07 12:01'),
('00000000004',3,'2025-04-09 17:25'),
('00000000005',5,'2026-10-03 09:00'),
('00000000006',5,'2026-10-04 10:30'),
('00000000001',6,'2026-10-06 18:15'),
('00000000002',6,'2026-10-08 20:00'),
('00000000003',7,'2026-10-10 07:50'),
('00000000004',7,'2026-10-12 13:05');

INSERT INTO analise_de_viabilidade (id_proposta, parecer, custo_analisado, justificativa, data, cpf) VALUES
(1,'viável',80000.00,NULL,'2025-05-05','00000000009'),
(2,'viável',110000.00,NULL,'2025-05-06','00000000009'),
(3,'viável',120000.00,NULL,'2025-05-08','00000000010'),
(4,'inviável',NULL,'Custo real acima da verba da região','2025-05-09','00000000010'),
(5,'viável',60000.00,NULL,'2026-11-10','00000000009');

INSERT INTO atualizacao_de_execucao (num_atualizacao, id_proposta, data, status_execucao, descricao, observacoes, cpf) VALUES
(1,1,'2025-06-02','em licitação','Edital publicado',NULL,'00000000009'),
(2,1,'2025-08-04','em execução','Início das obras',NULL,'00000000009'),
(3,1,'2025-12-15','concluída','Praça entregue',NULL,'00000000009'),
(1,2,'2025-06-10','em licitação','Edital publicado',NULL,'00000000010'),
(2,2,'2026-02-02','em execução','Fundação das novas salas','Prazo revisado','00000000010'),
(1,3,'2025-06-16','em licitação','Aguardando propostas das empresas',NULL,'00000000010');

INSERT INTO foto_da_atualizacao (num_foto, arquivo, nome_arquivo, data_envio, num_atualizacao, id_proposta) VALUES
(1,'/fotos/execucao/1/2/1.jpg','inicio_obra.jpg','2025-08-04 11:00',2,1),
(1,'/fotos/execucao/1/3/1.jpg','praca_pronta.jpg','2025-12-15 16:00',3,1),
(1,'/fotos/execucao/2/2/1.jpg','fundacao.jpg','2026-02-02 09:30',2,2);

INSERT INTO notificacao (id_notificacao, mensagem, data, lida, cpf, id_proposta) VALUES
(1,'Sua proposta foi concluída','2025-12-15 16:05',TRUE,'00000000001',1),
(2,'Uma proposta em que você votou foi concluída','2025-12-15 16:05',FALSE,'00000000002',1),
(3,'Sua proposta está em execução','2026-02-02 09:35',TRUE,'00000000002',2),
(4,'Sua proposta foi aprovada','2026-11-10 10:00',FALSE,'00000000005',5),
(5,'Uma proposta em que você votou foi aprovada','2026-11-10 10:00',FALSE,'00000000006',5),
(6,'Sua proposta foi removida','2026-09-16 08:01',TRUE,'00000000004',8);
