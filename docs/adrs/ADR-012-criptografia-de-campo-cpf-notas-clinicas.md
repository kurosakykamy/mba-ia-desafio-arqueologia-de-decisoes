# ADR-012: Criptografia de campo em CPF e notas clínicas

- **Status:** Accepted
- **Data:** 2022-05-10
- **Decisores:** Rafael Lima, Juliana Prado, Paula Mendes (DPO, consultoria externa)

## Contexto e problema

A equipe avaliava deixar de separar cada clínica em seu próprio schema e passar a guardar os dados de todas as clínicas juntos, identificando a clínica de cada registro por uma coluna (ver [ADR-013](./ADR-013-schema-unico-com-tenant-id.md)). Paula Mendes, DPO externa, foi consultada sobre o impacto dessa mudança do ponto de vista da LGPD, já que a separação por schema hoje garante "de graça" um nível de proteção que a unificação removeria (`contexto/emails/2022-05-03-dpo-criptografia.md:14`).

## Opções consideradas

- **Confiar apenas na criptografia de disco do RDS, já ativa** — a DPO considerou insuficiente: a criptografia em repouso do banco gerenciado "protege contra outro tipo de risco (alguém levar o disco ou um backup). Não protege contra acesso pela aplicação nem contra consultas: qualquer pessoa ou rotina com acesso ao banco, ou uma consulta mal escrita que traga registros de outra clínica, enxerga os dados em texto claro" (`contexto/emails/2022-05-03-dpo-criptografia.md:19-20`).
- **Criptografia de campo em nível de aplicação, com hash para busca** (escolhida) — ver Decisão.

## Decisão

Seguir as quatro recomendações da DPO (`contexto/emails/2022-05-03-dpo-criptografia.md:16-26`): (1) CPF e notas clínicas gravados já criptografados pela aplicação, campo a campo; (2) manter a criptografia de disco do RDS, mas sem contar com ela como proteção suficiente; (3) guardar ao lado do CPF um hash com chave (HMAC) para permitir a busca sem expor o valor original, com a chave mantida separada do banco; (4) só unificar os dados das clínicas depois que a criptografia estiver em produção e os dados existentes já convertidos. A equipe aceitou: "Vamos fazer a criptografia de CPF e notas clínicas antes de qualquer unificação" (`contexto/emails/2022-05-03-dpo-criptografia.md:52`).

## Consequências

### Positivas

- Reduz a exposição de dados sensíveis em texto claro, atendendo à recomendação da DPO e preparando o terreno para a unificação de banco ([ADR-013](./ADR-013-schema-unico-com-tenant-id.md)).

### Negativas

- A busca por CPF deixa de ser uma comparação direta e passa a depender de um hash com chave própria, mais um segredo a guardar separado do banco (`contexto/emails/2022-05-03-dpo-criptografia.md:23`).

## Evidências

- Commits: `1be1d22` — criptografia de cpf e notas clínicas; `98ff77d` — busca de paciente por cpf com hash; `1896d92` — comando para criptografar dados existentes
- Arquivos: `app/Criptografia/HashCpf.php`, `app/Models/Paciente.php`
- Rastros: `contexto/emails/2022-05-03-dpo-criptografia.md:14` (contexto), `:16-26` (as quatro recomendações), `:19-20` (alternativa considerada e descartada), `:52` (aceite da equipe)
