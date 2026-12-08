# Interface CRUD da tabela `ciclo`

**Projeto:** Orçamento Participativo (Fundamentos de Bancos de Dados 2026.2, UFC Quixadá)
**Integrante:** Raíssa Ívyna Moreira de Oliveira
**Requisito de origem:** RF13, Gerenciar Ciclos de Orçamento

A interface lista, insere, edita e exclui ciclos de orçamento direto no PostgreSQL. As consultas usam SQLAlchemy com pandas, e as gravações usam psycopg2.

## Conteúdo da pasta

| Arquivo ou pasta | O que tem |
|---|---|
| `CRUD-ciclo.ipynb` | A interface (notebook com Panel) |
| `requirements.txt` | Bibliotecas Python necessárias |
| `.env-example` | Modelo do arquivo de conexão com o banco |
| `sql/` | Scripts de criação (`01_criacao.sql`) e povoamento (`02_povoamento.sql`) do banco da equipe |
| `diagramas/` | Diagrama ER (imagem e arquivo do ERDPlus) e diagrama do esquema relacional |
| `documentacao/` | Explicação da modelagem da tabela ciclo e do código da interface (`interface_ciclo.md`) |
| `apresentacao/` | Roteiro do vídeo e print da interface |

## Como rodar

**1. Criar o banco.** No pgAdmin, crie um banco chamado `orcamento_participativo`. Abra o *Query Tool* e rode `sql/01_criacao.sql` e depois `sql/02_povoamento.sql`, nessa ordem.

**2. Criar o `.env`.** Nesta pasta, crie um arquivo chamado `.env` com o mesmo conteúdo do `.env-example`, trocando `sua_senha` pela senha do usuário `postgres`.

**3. Instalar as bibliotecas.** No terminal, dentro desta pasta:

```bash
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
```

- `python -m venv venv` cria um ambiente virtual só para este projeto.
- `venv\Scripts\activate` ativa o ambiente no Windows. No Linux ou macOS, use `source venv/bin/activate`.
- `pip install -r requirements.txt` instala pandas, SQLAlchemy, psycopg2, Panel, python-dotenv e nbconvert.

**4. Abrir a interface:**

```bash
panel serve CRUD-ciclo.ipynb --show
```

O `panel serve` transforma o notebook numa página web, e o `--show` abre a página no navegador. Para fechar, aperte `Ctrl + C` no terminal.

## O que a interface faz

- **Listar:** mostra todos os ciclos, com busca por nome.
- **Inserir:** cadastra um ciclo novo. O formulário já sugere o próximo ID livre.
- **Editar:** clicar numa linha da tabela carrega o ciclo no formulário. É só alterar e clicar em Editar.
- **Excluir:** remove o ciclo do ID informado.

## Erros tratados

| Situação | Quem bloqueia | Mensagem |
|---|---|---|
| Campo obrigatório vazio | Interface | Lista os campos que faltam |
| ID repetido | Banco (chave primária) | "Já existe um ciclo com esse ID." |
| Nome repetido | Banco (UNIQUE) | "Já existe um ciclo com esse nome." |
| Votos por cidadão menor ou igual a zero | Banco (CHECK) | "A quantidade de votos por cidadão deve ser maior que zero." |
| Fases fora de ordem | Banco (CHECK) | "As datas não respeitam a ordem das fases." |
| Datas sobrepostas às de outro ciclo | Banco (EXCLUDE) | "As datas desse ciclo se sobrepõem às de outro ciclo." |
| Excluir ciclo com propostas ou verbas | Banco (chave estrangeira) | "Esse ciclo não pode ser excluído porque já tem propostas ou verbas ligadas a ele." |
