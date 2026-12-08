-- Orçamento Participativo (PostgreSQL 16)
-- Script 1 de 2: criação das tabelas e das restrições de integridade.
-- Rode num banco vazio. Em seguida rode o 02_povoamento.sql.

CREATE TABLE usuario (
    cpf               CHAR(11)     PRIMARY KEY,
    nome              VARCHAR(100) NOT NULL,
    email             VARCHAR(100) NOT NULL UNIQUE,
    senha_hash        VARCHAR(255) NOT NULL,
    situacao          VARCHAR(10)  NOT NULL DEFAULT 'ativa' CHECK (situacao IN ('ativa','desativada')),
    tentativas_falhas INTEGER      NOT NULL DEFAULT 0 CHECK (tentativas_falhas >= 0),
    bloqueado_ate     TIMESTAMP
);

CREATE TABLE regiao (
    id_regiao INTEGER     PRIMARY KEY,
    nome      VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE cidadao (
    cpf       CHAR(11) PRIMARY KEY REFERENCES usuario (cpf),
    id_regiao INTEGER  NOT NULL REFERENCES regiao (id_regiao)
);

CREATE TABLE moderador (
    cpf CHAR(11) PRIMARY KEY REFERENCES usuario (cpf)
);

CREATE TABLE administrador (
    cpf CHAR(11) PRIMARY KEY REFERENCES usuario (cpf)
);

CREATE TABLE categoria (
    id_categoria INTEGER      PRIMARY KEY,
    nome         VARCHAR(60)  NOT NULL UNIQUE,
    descricao    VARCHAR(255),
    situacao     VARCHAR(10)  NOT NULL DEFAULT 'ativa' CHECK (situacao IN ('ativa','desativada'))
);

CREATE TABLE ciclo (
    id_ciclo    INTEGER     PRIMARY KEY,
    nome        VARCHAR(80) NOT NULL UNIQUE,
    qtd_votos   INTEGER     NOT NULL CHECK (qtd_votos > 0),
    ini_envio   DATE        NOT NULL,
    fim_envio   DATE        NOT NULL,
    ini_votacao DATE        NOT NULL,
    fim_votacao DATE        NOT NULL,
    ini_analise DATE        NOT NULL,
    fim_analise DATE        NOT NULL,
    CHECK (ini_envio <= fim_envio AND fim_envio < ini_votacao
       AND ini_votacao <= fim_votacao AND fim_votacao < ini_analise
       AND ini_analise <= fim_analise),
    -- RF13: dois ciclos não podem ter períodos sobrepostos (do início do envio ao fim da análise)
    CONSTRAINT ciclo_sem_sobreposicao
        EXCLUDE USING gist (daterange(ini_envio, fim_analise, '[]') WITH &&)
);

CREATE TABLE dispoe_de (
    id_regiao   INTEGER       REFERENCES regiao (id_regiao),
    id_ciclo    INTEGER       REFERENCES ciclo (id_ciclo),
    valor_verba NUMERIC(12,2) NOT NULL CHECK (valor_verba > 0),
    PRIMARY KEY (id_regiao, id_ciclo)
);

CREATE TABLE proposta (
    id_proposta    INTEGER       PRIMARY KEY,
    titulo         VARCHAR(120)  NOT NULL,
    descricao      TEXT          NOT NULL,
    data_envio     TIMESTAMP     NOT NULL,
    status         VARCHAR(15)   NOT NULL DEFAULT 'enviada' CHECK (status IN
        ('enviada','removida','em votação','em análise','aprovada','rejeitada',
         'em licitação','em execução','concluída')),
    custo_estimado NUMERIC(12,2) NOT NULL CHECK (custo_estimado > 0),
    cpf            CHAR(11)      NOT NULL REFERENCES cidadao (cpf),
    id_categoria   INTEGER       NOT NULL REFERENCES categoria (id_categoria),
    id_regiao      INTEGER       NOT NULL REFERENCES regiao (id_regiao),
    id_ciclo       INTEGER       NOT NULL REFERENCES ciclo (id_ciclo)
);

CREATE TABLE foto (
    num_foto     INTEGER,
    id_proposta  INTEGER      REFERENCES proposta (id_proposta),
    arquivo      VARCHAR(255) NOT NULL,
    nome_arquivo VARCHAR(100) NOT NULL,
    data_envio   TIMESTAMP    NOT NULL,
    PRIMARY KEY (num_foto, id_proposta)
);

CREATE TABLE moderacao (
    id_moderacao  INTEGER     PRIMARY KEY,
    resultado     VARCHAR(20) NOT NULL CHECK (resultado IN ('aprovada','rejeitada','ajustes solicitados')),
    data          TIMESTAMP   NOT NULL,
    justificativa TEXT,
    observacoes   TEXT,
    cpf           CHAR(11)    NOT NULL REFERENCES moderador (cpf),
    id_proposta   INTEGER     NOT NULL REFERENCES proposta (id_proposta),
    CHECK (resultado = 'aprovada' OR justificativa IS NOT NULL)
);

CREATE TABLE vota (
    cpf         CHAR(11)  REFERENCES cidadao (cpf),
    id_proposta INTEGER   REFERENCES proposta (id_proposta),
    data_hora   TIMESTAMP NOT NULL,
    PRIMARY KEY (cpf, id_proposta)
);

CREATE TABLE analise_de_viabilidade (
    id_proposta     INTEGER       PRIMARY KEY REFERENCES proposta (id_proposta),
    parecer         VARCHAR(10)   NOT NULL CHECK (parecer IN ('viável','inviável')),
    custo_analisado NUMERIC(12,2) CHECK (custo_analisado > 0),
    justificativa   TEXT,
    data            DATE          NOT NULL,
    cpf             CHAR(11)      NOT NULL REFERENCES administrador (cpf),
    CHECK (parecer <> 'viável' OR custo_analisado IS NOT NULL),
    CHECK (parecer <> 'inviável' OR justificativa IS NOT NULL)
);

CREATE TABLE atualizacao_de_execucao (
    num_atualizacao INTEGER,
    id_proposta     INTEGER     REFERENCES proposta (id_proposta),
    data            DATE        NOT NULL,
    status_execucao VARCHAR(15) NOT NULL CHECK (status_execucao IN ('em licitação','em execução','concluída')),
    descricao       TEXT        NOT NULL,
    observacoes     TEXT,
    cpf             CHAR(11)    NOT NULL REFERENCES administrador (cpf),
    PRIMARY KEY (num_atualizacao, id_proposta)
);

CREATE TABLE foto_da_atualizacao (
    num_foto        INTEGER,
    arquivo         VARCHAR(255) NOT NULL,
    nome_arquivo    VARCHAR(100) NOT NULL,
    data_envio      TIMESTAMP    NOT NULL,
    num_atualizacao INTEGER,
    id_proposta     INTEGER,
    PRIMARY KEY (num_foto, num_atualizacao, id_proposta),
    FOREIGN KEY (num_atualizacao, id_proposta)
        REFERENCES atualizacao_de_execucao (num_atualizacao, id_proposta)
);

CREATE TABLE notificacao (
    id_notificacao INTEGER      PRIMARY KEY,
    mensagem       VARCHAR(255) NOT NULL,
    data           TIMESTAMP    NOT NULL,
    lida           BOOLEAN      NOT NULL DEFAULT FALSE,
    cpf            CHAR(11)     NOT NULL REFERENCES cidadao (cpf),
    id_proposta    INTEGER      NOT NULL REFERENCES proposta (id_proposta)
);

