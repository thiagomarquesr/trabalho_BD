# Modelo lógico

## Relações

```text
usuario(
  id_usuario PK,
  nome NOT NULL,
  matricula UNIQUE NOT NULL,
  email UNIQUE NOT NULL
)

sala(
  id_sala PK,
  nome UNIQUE NOT NULL,
  tipo NOT NULL CHECK (SALA ou LABORATORIO),
  capacidade NOT NULL CHECK (> 0)
)

recurso(
  id_recurso PK,
  nome UNIQUE NOT NULL
)

sala_recurso(
  id_sala PK/FK -> sala,
  id_recurso PK/FK -> recurso,
  quantidade NOT NULL CHECK (> 0)
)

reserva(
  id_reserva PK,
  id_usuario FK -> usuario,
  id_sala FK -> sala,
  periodo TSTZRANGE,
  quantidade_pessoas,
  status status_reserva,
  data_criacao
)

log_reserva(
  id_log PK,
  id_reserva FK -> reserva,
  operacao,
  data_operacao,
  status_anterior status_reserva,
  status_novo status_reserva
)
```

As chaves estrangeiras de `sala_recurso` usam `ON DELETE CASCADE`, pois a associação não deve permanecer sem a sala ou o recurso. As chaves de `reserva` e `log_reserva` usam `ON DELETE RESTRICT`, preservando reservas e auditoria.
