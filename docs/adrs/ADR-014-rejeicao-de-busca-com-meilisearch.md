# ADR-014: Não adotar Scout/Meilisearch na busca de pacientes

- **Status:** Rejected
- **Data:** 2023-06-06
- **Decisores:** Marcos Teixeira, Thiago Fonseca, Rafael Lima

## Contexto e problema

Clínicas grandes reclamavam da busca de pacientes: se a recepção digitasse o nome com erro ou sem acento, o paciente não aparecia na busca (`contexto/slack/geral.md:65-66`).

## Opções consideradas

- **Laravel Scout + Meilisearch, em teste controlado de duas semanas** (testada e depois rejeitada) — Marcos Teixeira e Thiago Fonseca propuseram testar um buscador tolerante a erros de digitação e falta de acento; Rafael Lima aprovou como teste, com prazo de duas semanas para decidir (`contexto/slack/geral.md:70-72`).
- **Manter a busca no banco, com possível melhoria de filtro** — opção padrão caso o teste não comprovasse ganho suficiente.

## Decisão

Reverter a adoção do Scout/Meilisearch. Depois de testado, o resultado foi: "não compensou" — é mais um serviço para manter (índice, reindexação quando falha, backup, alerta), e, para o volume então existente, a diferença foi pequena (`contexto/slack/geral.md:76-77`). Thiago Fonseca observou que a maior clínica tinha cerca de 30 mil pacientes, volume que a busca no banco já atendia, com espaço para melhorar o filtro por nome se necessário (`:78`). Rafael Lima concluiu: "tranquilo, era pra isso que servia o teste. pode reverter" (`:79`).

## Consequências

### Positivas

- Evitou manter um serviço adicional (índice de busca, reindexação, backup, alerta) sem ganho proporcional de valor no volume de dados da época.

### Negativas

- O problema original — busca sensível a erro de digitação e falta de acento — continua sem solução registrada além da melhoria pontual de filtro mencionada por Thiago Fonseca.

## Evidências

- Commits: `a08461f` — busca de pacientes com scout (poc); `8629f57` — indexa pacientes no meilisearch; `c99efbb`, `307e564`, `a9de541` — os três reverts da adoção
- Arquivos: `docker-compose.yml`
- Rastros: `contexto/slack/geral.md:65-80` (problema, teste, resultado e decisão de reverter)
