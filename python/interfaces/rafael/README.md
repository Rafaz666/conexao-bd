# 🗳️ CRUD de Propostas

Interface do **Antônio Rafael** para o projeto **Orçamento Participativo** (Fundamentos de BD 2026.2, UFC Quixadá).
Arquivo: `interfaces/rafael/CRUD-proposta.ipynb` · Requisitos: **RF07** (cadastrar proposta) e **RF10** (consultar e filtrar).

---

## 👋 1. Do que se trata

No Orçamento Participativo, moradores enviam **propostas** de melhoria para a sua região, votam nas melhores e acompanham o que for executado.

A **proposta** é a peça central do sistema: votos, fotos, moderação, análise e notificações dependem dela. Esta interface deixa você mexer nela sem escrever SQL:

| Botão | O que faz |
|---|---|
| 📋 **Listar** | Mostra as propostas, com filtros por região, categoria e status |
| ➕ **Inserir** | Cadastra uma proposta nova |
| ✏️ **Editar** | Altera uma proposta existente |
| 🗑️ **Excluir** | Remove uma proposta que não tenha registros ligados a ela |

```
Navegador  ⇄  Panel (formulário + tabela)  ⇄  Python  ⇄  PostgreSQL
```

> A interface não guarda nada. Quem guarda os dados é o PostgreSQL, então o banco precisa estar ligado antes.

---

## 🗂️ 2. A tabela `proposta`

| Coluna | Tipo | Regras | O que é |
|---|---|---|---|
| `id_proposta` | inteiro | **PK** | Identificador |
| `titulo` | texto (120) | obrigatório | Título curto |
| `descricao` | texto | obrigatório | Explicação da melhoria |
| `data_envio` | data e hora | obrigatório | Quando foi enviada |
| `status` | texto (15) | obrigatório, um de 9 valores, padrão `enviada` | Situação atual |
| `custo_estimado` | número (12,2) | obrigatório, maior que 0 | Custo em reais |
| `cpf` | texto (11) | obrigatório, **FK** → cidadão | Quem enviou |
| `id_categoria` | inteiro | obrigatório, **FK** → categoria | Saúde, lazer... |
| `id_regiao` | inteiro | obrigatório, **FK** → região | Onde será feita |
| `id_ciclo` | inteiro | obrigatório, **FK** → ciclo | Em qual ciclo foi enviada |

**Status aceitos:** `enviada`, `removida`, `em votação`, `em análise`, `aprovada`, `rejeitada`, `em licitação`, `em execução`, `concluída`.

💡 O `total_votos` do ER **não é coluna**. Ele é calculado contando os registros de `vota`.

### E no modelo ER?

A proposta se liga a 10 coisas. Em quatro delas ela guarda a chave estrangeira (autor, categoria, região e ciclo). Nas outras, é a outra tabela que guarda a proposta:

| Relacionamento | Com | No relacional |
|---|---|---|
| envia | Cidadão | `cpf` dentro de `proposta` |
| classificada em | Categoria | `id_categoria` dentro de `proposta` |
| beneficia | Região | `id_regiao` dentro de `proposta` |
| pertence a | Ciclo | `id_ciclo` dentro de `proposta` |
| vota | Cidadão (N:N) | tabela própria `vota` |
| é moderada em | Moderação | `id_proposta` em `moderacao` |
| refere-se a | Notificação | `id_proposta` em `notificacao` |
| possui | Foto (entidade fraca) | PK composta em `foto` |
| acompanha | Atualização de Execução (fraca) | PK composta em `atualizacao_de_execucao` |
| é analisada em | Análise de Viabilidade (fraca) | PK/FK em `analise_de_viabilidade` |

⚠️ **Por isso excluir é delicado:** seis tabelas apontam para `proposta`, e o banco **não deixa** apagar uma proposta que ainda tenha registros nelas.

---

## ⚙️ 3. Como o código funciona

O notebook é lido de cima para baixo, em quatro blocos.

**🔌 Conexão**
Procura o arquivo `.env` (na pasta atual e nas de cima) e abre duas conexões: `con` (psycopg2) para gravar e `engine` (SQLAlchemy) para ler.

**🔍 Consultas (RF10)**
`listar_propostas(região, categoria, status)` faz um `SELECT` com `JOIN`, então a tabela mostra *"Centro"* em vez de `1`. Se um filtro está em "Todas", ele é ignorado. Os valores vão como parâmetros, nunca colados no texto do SQL.

**💾 Escritas (RF07)**
`inserir_proposta`, `editar_proposta` e `excluir_proposta` passam por `executar`, que faz **commit** se deu certo e **rollback** se o banco recusou. A proteção tem duas camadas:

1. `validar`: barra campo vazio e custo ≤ 0 antes de chegar ao banco.
2. Restrições do banco: PK, FKs e `CHECK`.

Quando o banco recusa, `traduzir_erro` troca o erro técnico por uma frase em português:

| Erro do banco | Mensagem |
|---|---|
| ID repetido | Já existe uma proposta com esse ID. |
| Custo inválido | O custo estimado deve ser maior que zero. |
| Status inválido | Status inválido. Use um dos status da lista. |
| Exclusão com registros ligados | Essa proposta não pode ser excluída porque já tem votos, fotos, moderações... |
| Autor, categoria, região ou ciclo inexistente | Autor, categoria, região ou ciclo não existe no banco. |
| Título grande demais | O título passou do limite de 120 caracteres. |

**🖥️ Interface (Panel)**
Formulário à esquerda, tabela à direita. **Clicar numa linha** joga os dados no formulário. Uma faixa colorida mostra o resultado: 🟩 sucesso, 🟨 validação, 🟥 erro do banco, 🟦 informação.

---

## ▶️ 4. Como rodar

1. **Ligue o banco** (na pasta do `docker-compose.yml`):
   ```bash
   docker compose up -d
   ```
2. **Crie o `.env`** na raiz, copiando o `.env-example`:
   ```
   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME=orcamento_participativo
   DB_USER=postgres
   DB_PASS=sua_senha
   ```
   O nome tem que ser exatamente `.env`. E ele **não** deve ir para o Git.
3. **Instale as dependências** (com o ambiente virtual ativo):
   ```bash
   pip install -r requirements.txt
   ```
4. **Crie as tabelas e os dados**, se o banco estiver vazio: rode `sql/01_criacao.sql` e depois `sql/02_povoamento.sql`.
5. **Abra a interface** (na raiz do repositório):
   ```bash
   panel serve interfaces/rafael/CRUD-proposta.ipynb --show
   ```
   Se o navegador não abrir: `http://localhost:5006/CRUD-proposta`. Deixe o terminal aberto.

🪟 **No Windows:** ative o venv com `.\<pasta-do-venv>\Scripts\Activate.ps1`. Se o PowerShell bloquear, rode antes `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass`.

---

## 🎯 5. Exemplo passo a passo

**➕ Inserir**
1. Clique em **Limpar formulário** (o ID `9` e a data já vêm preenchidos).
2. Preencha: título `Praça com academia ao ar livre`, descrição `Aparelhos de ginástica e iluminação`, custo `45000`, status `enviada`, autor `Ana Souza`, categoria `Lazer`, região `Centro`, ciclo `Ciclo 2026`.
3. Clique em **Inserir** → faixa verde "Proposta inserida." e a linha 9 aparece.

**✏️ Editar**
1. Clique na linha 9.
2. Troque o status para `em votação` e clique em **Editar** → "Proposta atualizada."

**🗑️ Excluir**
1. Com a linha 9 selecionada, clique em **Excluir** → "Proposta excluída."

**🔍 Filtrar**
1. Região = `Centro` e status = `em análise` → aparece só a proposta 6.

---

## ✅ 6. Testes

Use o banco recém-povoado (8 propostas), nesta ordem.

| # | O que fazer | O que deve acontecer |
|---|---|---|
| T1 | Abrir a interface | 8 propostas na tabela |
| T2 | Região = `Centro` | 3 propostas (1, 2 e 6) |
| T3 | Região = `Campo Novo` | 4 propostas (3, 4, 7 e 8) |
| T4 | Categoria = `Lazer` | 2 propostas (1 e 4) |
| T5 | Status = `em análise` | 2 propostas (6 e 7) |
| T6 | Filtros em "Todas" | Voltam as 8 |
| T7 | Inserir a proposta do exemplo | "Proposta inserida." (9 linhas) |
| T8 | Editar o status da 9 | "Proposta atualizada." |
| T9 | Excluir a 9 | "Proposta excluída." (volta a 8) |
| T10 | Inserir com título vazio | "Preencha os campos obrigatórios: Título." |
| T11 | Inserir com custo `0` | "O custo estimado deve ser maior que zero." |
| T12 | Inserir com ID `1` | "Já existe uma proposta com esse ID." |
| T13 | Excluir a proposta `1` | Bloqueado: tem votos, fotos, moderação etc. |
| T14 | Editar com ID `99` | "Não existe proposta com ID 99." |

📝 No T13, as 8 propostas do povoamento têm moderação, então **nenhuma** pode ser excluída. Só uma proposta nova, como a do exemplo.

**Conferindo direto no banco** (Docker):
```bash
docker exec -it orcamento_participativo_db psql -U postgres -d orcamento_participativo \
  -c "SELECT id_proposta, titulo, status FROM proposta ORDER BY id_proposta;"
```

---

## 🛠️ 7. Deu erro? Veja aqui

O erro de verdade aparece no **terminal** do `panel serve`, não no navegador. Aba em branco quase sempre quer dizer que o código falhou ao iniciar.

| O que apareceu | Por quê | Como resolver |
|---|---|---|
| `no password supplied` | O `.env` não foi encontrado | Confira o nome (`.env`, não `.env-example`), a pasta, e reinicie |
| `UnicodeDecodeError ... 0xe3` | Erro do Postgres em português escondendo o real. Costuma ser senha errada ou **dois Postgres na porta 5432** | Pare o Postgres do Windows, ou use a porta `5433:5432` no Docker e `DB_PORT=5433` no `.env` |
| `password authentication failed` | Senha do `.env` diferente da do banco | Use a do `docker-compose.yml` |
| `relation "proposta" does not exist` | Banco sem tabelas | Rode `01_criacao.sql` e `02_povoamento.sql` |
| `connection refused` | Banco desligado | `docker compose up -d` |
| `panel` não reconhecido | Venv não ativado | Ative o venv no terminal |
| `docker` não reconhecido | Docker Desktop fechado | Abra o Docker Desktop e um terminal novo |
| `DB_NAME variable is not set` | Compose rodado fora da pasta do `.env` | Rode na pasta certa ou copie o `.env` para lá |

---

## 📌 8. Limites

- O **ID não muda** pela edição: ele é a chave do `UPDATE`.
- Regras que dependem do momento do sistema (fase do ciclo, limite de votos, verba da região) ficam para a aplicação, não para esta interface.
- Feita para demonstração e uso individual, sem login.

---

## 📁 9. Arquivos

| Arquivo | Para quê |
|---|---|
| `interfaces/rafael/CRUD-proposta.ipynb` | Código da interface |
| `sql/01_criacao.sql` | Cria as 16 tabelas |
| `sql/02_povoamento.sql` | Dados de exemplo |
| `.env-example` | Modelo das credenciais |
| `docker-compose.yml` | Sobe o PostgreSQL 16 |
| `requirements.txt` | Dependências Python |