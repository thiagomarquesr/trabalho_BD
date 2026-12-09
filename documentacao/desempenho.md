# Desempenho

Os índices adicionais estão em [08_indices.sql](../08_indices.sql):

- `idx_reserva_usuario_inicio_ativa` para consultas por usuário e início do período;
- `idx_reserva_sala_inicio_ativa` para consultas por sala e início do período.

Antes dos índices, as consultas de referência usavam `Seq Scan`. Depois, a consulta por usuário usou `Bitmap Index Scan` e a consulta por sala/período usou `Index Scan`.

Os tempos registrados foram:

| Consulta | Antes | Depois |
| --- | ---: | ---: |
| Usuário | 0,451 ms | 0,256 ms |
| Sala e período | 0,215 ms | 0,026 ms |

Os tempos são observações de uma execução e podem variar por cache e carga do servidor.
