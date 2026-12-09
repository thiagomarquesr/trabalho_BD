# Normalização até a 3FN

## 1FN

Os atributos são atômicos: cada coluna armazena um valor ou um intervalo único. A associação de vários recursos não é armazenada em uma lista dentro de `sala`; ela é representada por linhas de `sala_recurso`.

## 2FN

As relações com chave simples dependem integralmente de sua chave. Em `sala_recurso`, a chave é `(id_sala, id_recurso)` e `quantidade` depende da combinação dos dois identificadores, não apenas de um deles.

## 3FN

Não há dependência transitiva entre atributos não-chave: nome e e-mail dependem de `id_usuario`; nome, tipo e capacidade dependem de `id_sala`; nome do recurso depende de `id_recurso`. Por isso os nomes não são repetidos em `reserva`.

Separar `usuario`, `sala` e `recurso` evita anomalias de inserção, atualização e remoção. A tabela `reserva` armazena apenas as referências e os dados próprios da reserva.

`log_reserva` contém informações históricas da operação e dos status. Esses valores são deliberadamente registrados como histórico; não substituem as relações atuais e não são usados para repetir nome de usuário ou sala.

As chaves candidatas adicionais são `usuario.matricula`, `usuario.email`, `sala.nome` e `recurso.nome`, todas protegidas por `UNIQUE`. Assim, as relações atendem à 3FN conforme as dependências funcionais adotadas no projeto.
