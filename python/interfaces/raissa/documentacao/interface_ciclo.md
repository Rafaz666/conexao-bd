# Interface da tabela `ciclo`: modelagem e funcionamento

**Integrante:** Raíssa Ívyna Moreira de Oliveira
**Requisito:** RF13, Gerenciar Ciclos de Orçamento

## 1. A tabela no modelo

No modelo ER, **Ciclo** é uma entidade forte, identificada por `id_ciclo`. Ela representa uma edição do orçamento participativo e tem três atributos compostos: período de envio, período de votação e período de análise, cada um com início e fim.

No mapeamento para o modelo relacional, os atributos compostos foram decompostos em colunas:

```
ciclo(id_ciclo, nome, qtd_votos, ini_envio, fim_envio,
      ini_votacao, fim_votacao, ini_analise, fim_analise)
```

O ciclo se relaciona com a região pelo relacionamento N:M **dispõe de**, que virou a tabela `dispoe_de(id_regiao, id_ciclo, valor_verba)` e guarda a verba de cada região em cada ciclo. A tabela `proposta` também aponta para o ciclo pela chave estrangeira `id_ciclo`.

## 2. Restrições da tabela

| Restrição | O que garante |
|---|---|
| `PRIMARY KEY (id_ciclo)` | Cada ciclo tem um identificador único |
| `nome UNIQUE` | Não existem dois ciclos com o mesmo nome |
| `NOT NULL` em todas as colunas | Todos os dados do ciclo são obrigatórios |
| `CHECK (qtd_votos > 0)` | Cada cidadão tem pelo menos um voto por ciclo |
| `CHECK` das datas | As fases seguem a ordem envio, votação e análise, sem sobreposição entre elas |
| `EXCLUDE USING gist (daterange(ini_envio, fim_analise, '[]') WITH &&)` | Dois ciclos não podem ter períodos sobrepostos |
| Chaves estrangeiras de `proposta` e `dispoe_de` | Um ciclo com propostas ou verbas não pode ser excluído |

## 3. Como o código funciona

O notebook está dividido em quatro partes.

**Conexão.** O código lê as credenciais do arquivo `.env` e abre duas conexões:
- `con = psycopg2.connect(...)` é usada nas gravações (INSERT, UPDATE e DELETE);
- `engine = create_engine(...)` é usada nas consultas, com `pd.read_sql_query`.

**Consultas.** `listar_ciclos()` faz o SELECT da tabela, com filtro opcional pelo nome. `proximo_id()` sugere o próximo ID livre para o cadastro.

**Gravações.** `inserir_ciclo`, `editar_ciclo` e `excluir_ciclo` montam os comandos SQL, sempre com parâmetros (`%s`) para evitar injeção de SQL. Todas passam pela função `executar`, que faz `commit` quando dá certo e `rollback` quando o banco recusa a operação.

**Tratamento de erros.** Antes de enviar, `validar` confere se os campos obrigatórios estão preenchidos. As outras regras ficam no banco. Quando o PostgreSQL recusa uma operação, `traduzir_erro` identifica o tipo de erro (`UniqueViolation`, `CheckViolation`, `ExclusionViolation`, `ForeignKeyViolation` ou `NotNullViolation`) e mostra uma mensagem clara na tela.

**Interface.** Feita com Panel. O formulário fica à esquerda e a tabela (`Tabulator`) à direita. Cada botão chama uma função, e depois de cada operação a tabela é recarregada do banco. Clicar numa linha preenche o formulário com os dados do ciclo.
