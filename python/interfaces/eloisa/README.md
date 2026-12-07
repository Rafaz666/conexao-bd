# Gerenciamento de Votos — Orçamento Participativo------------------------------------------------------

*Aluno:* Eloisa Valentine Castelan Tereza 582252  
*Disciplina:* Fundamentos de Banco de Dados- Noite  
*Instituição:* UFC — Campus Quixadá
*Professora:* Lívia Almada
## 1. Objetivo-----------------------------------------------------------------------------------------

Implementar uma interface gráfica para o gerenciamento dos registros da tabela `vota` do sistema de Orçamento Participativo, atendendo ao requisito funcional RF15.

## 2. Tecnologias utilizadas----------------------------------------------------------------------------

- Python 3.12
- PostgreSQL
- Psycopg2
- SQLAlchemy
- Pandas
- Panel
- Matplotlib
- Python-dotenv
- Jupyter Notebook

## 3. Funcionalidades--------------------------------------------------------------------------------------

- Consulta de todos os votos cadastrados.
- Consulta de votos por CPF.
- Inserção de novos votos.
- Atualização de votos existentes.
- Exclusão de votos.
- Preenchimento automático dos campos ao selecionar um registro.
- Mensagens de sucesso e erro.
- Visualização de gráficos e indicadores estatísticos.

## 4. Regras de negócio------------------------------------------------------------------------------------

- Validação dos campos obrigatórios.
- Validação do formato do CPF e da data.
- Verificação da existência do cidadão e da proposta.
- Impedimento de votos duplicados.
- Verificação da região do cidadão e da proposta.
- Respeito ao limite de votos por ciclo.
- Validação do período de votação.

## 5. Banco de dados-----------------------------------------------------------------------------------

A tabela `vota` possui os seguintes atributos:

| Atributo | Tipo |
|---|---|
| cpf | CHAR(11) |
| id_proposta | INTEGER |
| data_hora | TIMESTAMP |

A chave primária é composta pelos atributos `cpf` e `id_proposta`.

O CPF é uma chave estrangeira relacionada à tabela `cidadao`, enquanto o ID da proposta é uma chave estrangeira relacionada à tabela `proposta`.

As consultas são realizadas utilizando SQLAlchemy e Pandas. As operações de inserção, atualização e exclusão utilizam Psycopg2, com controle de transações por meio de `commit` e `rollback`.

## 6. Gráficos e indicadores-----------------------------------------------------------------------------

- Quantidade de votos por proposta.
- Distribuição de votos por região.
- Quantidade de votos por ciclo.
- Total de votos registrados.
- Total de propostas votadas.
- Total de cidadãos participantes.

## 7. Estrutura dos arquivos-----------------------------------------------------------------------------

- `CRUD-vota.ipynb`: código e interface gráfica.
- `README.md`: documentação e instruções de execução.
- `requirements.txt`: dependências necessárias.

## 8. Como instalar e executar---------------------------------------------------------------------------

### 8.1. Pré-requisitos

- Python 3.12, versão utilizada no desenvolvimento.
- PostgreSQL instalado e em execução.
- Banco de dados do projeto.
- VS Code ou outro editor de código.
- Terminal.

### 8.2. Baixar os arquivos

Baixe a pasta `eloisa` disponibilizada no Google Drive ou no repositório do grupo.

Abra a pasta no VS Code e abra um terminal dentro dela.

### 8.3. Criar um ambiente virtual

Execute:

```bash
python -m venv venv
```

No Linux ou WSL, caso necessário, utilize `python3` no lugar de `python`.

Ative o ambiente virtual de acordo com o sistema operacional.

**Linux ou WSL:**

```bash
source venv/bin/activate
```

**Windows — PowerShell:**

```powershell
.\venv\Scripts\Activate.ps1
```

### 8.4. Instalar as dependências

Com o ambiente virtual ativado, execute:

```bash
pip install -r requirements.txt
```

### 8.5. Configurar o banco de dados

1. Abra o pgAdmin.
2. Conecte-se ao servidor PostgreSQL.
3. Crie um banco chamado `orcamento_participativo`, caso ainda não exista.
4. Selecione o banco criado.
5. Abra a ferramenta Query Tool.
6. Abra o script SQL oficial do projeto de Orçamento Participativo.
7. Execute o script para criar e popular as tabelas.

Caso o banco do projeto já esteja configurado, não é necessário executar novamente o script de criação.

### 8.6. Configurar a conexão

Crie um arquivo chamado `.env` na mesma pasta do notebook.

Preencha o arquivo com as configurações do seu PostgreSQL:

```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=orcamento_participativo
DB_USER=postgres
DB_PASS=SUA_SENHA
```

Substitua `SUA_SENHA` pela senha do seu PostgreSQL e ajuste o usuário, o host e a porta conforme sua instalação.

Caso esteja utilizando WSL com o PostgreSQL instalado no Windows, poderá ser necessário substituir `localhost` pelo endereço IP do host Windows e configurar a permissão de conexão.

**Atenção:** o arquivo `.env` contém informações privadas e não deve ser publicado no GitHub nem compartilhado no Google Drive.

### 8.7. Iniciar a aplicação

No terminal, dentro da pasta que contém o notebook, execute:

```bash
panel serve CRUD-vota.ipynb --show
```

Caso o navegador não abra automaticamente, acesse:

http://localhost:5006/CRUD-vota

Mantenha o terminal aberto enquanto estiver utilizando o sistema.

Para encerrar a aplicação, pressione `Ctrl + C` no terminal.

## 9. Como utilizar o sistema---------------------------------------------------------------------------

### Consultar

Informe um CPF para consultar os votos de um cidadão ou deixe o campo vazio para consultar todos os registros.

### Inserir

Preencha o CPF, o ID da proposta e a data e hora do voto. Clique em Inserir.

Formato da data: `AAAA-MM-DD HH:MM:SS`.

### Atualizar

Selecione um registro na tabela. Os campos serão preenchidos automaticamente. Altere a proposta ou a data e hora e clique em Atualizar.

### Excluir

Selecione o registro desejado e clique em Excluir.

### Gráficos

Retorne à página inicial e acesse a opção de gráficos para visualizar os indicadores e as estatísticas de votação.

## 10. Testes realizados---------------------------------------------------------------------------------

- Consulta de registros.
- Inserção de votos.
- Atualização de votos.
- Exclusão de votos.
- Validação de campos obrigatórios.
- Tentativa de inserção de voto duplicado.
- Tentativa de votação em proposta de outra região.
- Validação do limite de votos por ciclo.
- Validação do período de votação.
- Exibição dos gráficos e indicadores.

Os testes foram realizados com sucesso no ambiente de desenvolvimento.

## 11. Possíveis problemas-----------------------------------------------------------------------------

**Erro de conexão com o banco:** verifique se o PostgreSQL está em execução e se as informações do arquivo `.env` estão corretas.

**Biblioteca não encontrada:** confirme se o ambiente virtual está ativado e execute novamente `pip install -r requirements.txt`.

**O navegador não abriu:** acesse manualmente o endereço informado pelo Panel no terminal.

**Tabela não encontrada:** verifique se o script SQL oficial do projeto foi executado no banco correto.

## 12. Considerações finais------------------------------------------------------------------------------

A interface permite gerenciar os votos do sistema de Orçamento Participativo, respeitando as regras de negócio e utilizando operações reais no banco de dados PostgreSQL.