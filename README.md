# Sistema de Reserva de Salas e Laboratórios

Projeto acadêmico de Banco de Dados para reserva de salas e laboratórios.

## Tecnologias

- PostgreSQL e PL/pgSQL;
- Python e psycopg;
- pgAdmin 4, VS Code e Git.

A aplicação não utiliza ORM. As regras de negócio e o acesso aos dados ficam no PostgreSQL.

## Ordem de execução

Em um banco novo, execute os arquivos na ordem:

1. `01_tabelas.sql`
2. `restricoes.sql`
3. `03_funcoes.sql`
4. `04_triggers.sql`
5. `05_views_ocupacao.sql`
6. `06_dados.sql`
7. `07_consultas.sql`
8. `08_indices.sql`
9. `09_permissoes.sql`

`06_dados.sql` é uma população demonstrativa e deve ser executado uma única vez no banco. Depois de inserir dados, atualize a materialized view:

```sql
REFRESH MATERIALIZED VIEW mv_ocupacao_mensal;
```

## Configuração da aplicação

Crie um ambiente virtual e instale as dependências:

```powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
py -m pip install -r requirements.txt
```

Defina as variáveis do arquivo `.env.example` no ambiente local. Não versione `.env` nem use a senha do administrador. Como `app_reservas` é uma role de grupo sem login, um administrador deve criar localmente um login e atribuir a role:

```sql
CREATE ROLE usuario_app_reservas LOGIN PASSWORD 'defina uma senha local';
GRANT app_reservas TO usuario_app_reservas;
```

A senha deve ficar somente na configuração local do ambiente.

Execute:

```powershell
py main.py
```

O menu consulta a agenda, cria e cancela reservas por funções do banco e consulta a ocupação pela materialized view. A aplicação não executa `INSERT`, `UPDATE` ou `DELETE` diretamente nas tabelas.

## Documentação

- [DER conceitual](./documentacao/der_conceitual.md)
- [Modelo lógico](./documentacao/modelo_logico.md)
- [Normalização](./documentacao/normalizacao.md)
- [Consultas](./documentacao/consultas.md)
- [Desempenho](./documentacao/desempenho.md)
- [Testes](./documentacao/testes.md)
- [Concorrência](./testes/concorrencia.md)

O diário pessoal de desenvolvimento está em `diario_desenvolvimento.md` e não faz parte dos arquivos versionados neste momento.
