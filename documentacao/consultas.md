# Consultas analíticas

As cinco consultas estão em [07_consultas.sql](../07_consultas.sql).

1. Reservas por sala: mede a utilização absoluta de cada espaço.
2. Usuários acima da média: usa `HAVING` e uma subconsulta para destacar usuários com maior uso.
3. Ocupação por tipo e mês: usa uma CTE para resumir a materialized view por tipo de espaço.
4. Ranking de salas: usa `RANK() OVER` para ordenar salas por número de reservas.
5. Meses acima da média: compara a quantidade de reservas de cada mês com a média mensal usando subconsulta.

As consultas foram executadas após a população de 10.000 reservas. Os resultados reais estão registrados no diário de desenvolvimento.
