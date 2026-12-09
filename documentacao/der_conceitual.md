# DER conceitual

O diagrama abaixo segue a separação conceitual entre entidades e relacionamentos. Entidades são representadas por retângulos no SVG; relacionamentos, por losangos. As cardinalidades indicam a participação mínima e máxima.

![DER conceitual](./der_conceitual.svg)

## Entidades

- **Usuario**: id_usuario, nome, matricula e email.
- **Sala**: id_sala, nome, tipo e capacidade.
- **Recurso**: id_recurso e nome.
- **Reserva**: id_reserva, periodo, quantidade_pessoas, status e data_criacao.
- **LogReserva**: id_log, operacao, data_operacao, status_anterior e status_novo.

## Relacionamentos

- Um usuário pode realizar zero ou muitas reservas; cada reserva pertence a exatamente um usuário.
- Uma sala pode possuir zero ou muitas reservas; cada reserva utiliza exatamente uma sala.
- Uma sala pode disponibilizar zero ou muitos recursos, e um recurso pode estar em zero ou muitas salas. `quantidade` é atributo desse relacionamento N:M; no modelo lógico ele se transforma em `sala_recurso`.
- Uma reserva pode possuir zero ou muitos registros de log; cada log pertence a uma reserva.
