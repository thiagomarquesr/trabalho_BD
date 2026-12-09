# Testes realizados

- criação e cancelamento por funções;
- conflito de horário e intervalos consecutivos;
- capacidade excedida e limite de três reservas futuras;
- auditoria de criação e cancelamento;
- 10.000 reservas de demonstração;
- ausência de reservas ativas sobrepostas;
- consistência entre `taxa_ocupacao` e `mv_ocupacao_mensal`;
- uso dos índices com `EXPLAIN ANALYZE`;
- role restrita sem `SELECT` direto nas tabelas;
- concorrência em duas sessões.

Os testes que alteravam dados foram executados em transações revertidas quando isso era apropriado. A população demonstrativa foi persistida intencionalmente.
