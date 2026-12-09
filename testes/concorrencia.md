# Teste de concorrência

## Objetivo

Verificar o comportamento da restrição `sem_conflito` quando duas sessões tentam criar reservas sobrepostas na mesma sala.

## Cenário executado

- Sessão A iniciou uma transação.
- Sessão A chamou `criar_reserva` para a sala 1, de 10h a 12h em 01/03/2027.
- Sessão A permaneceu aberta por cinco segundos antes do `COMMIT`.
- Sessão B chamou `criar_reserva` para a mesma sala, de 11h a 13h.
- Sessão B aguardou a decisão da Sessão A e recebeu erro após o commit.

## Resultado real

A Sessão A criou a reserva `10024` e confirmou a transação. A Sessão B recebeu erro de violação da restrição de exclusão `sem_conflito` (`SQLSTATE 23P01`). O detalhe do PostgreSQL identificou a sobreposição entre os intervalos `[10h, 12h)` e `[11h, 13h)`.

Após o teste, a reserva `10024` foi cancelada pela função `cancelar_reserva`. A consulta final confirmou zero reservas ativas no intervalo utilizado no teste.

## Conclusão

O conflito foi tratado pelo PostgreSQL, depois que a primeira transação confirmou a reserva. A regra não depende de uma verificação isolada na aplicação Python.
