# Decisões arquiteturais da Horalis

Porta de entrada para as decisões arquiteturais da Horalis, reconstruídas a partir do código, do histórico do git e dos rastros disponíveis em `contexto/` e `docs/`. Veja o [README da raiz](../../README.md) para como esta investigação foi conduzida.

## Todas as ADRs

| ADR | Título | Status | Data | Link |
|---|---|---|---|---|
| ADR-001 | Monólito Laravel com Blade, sem front-end separado | Accepted | 2019-04-02 | [ADR-001](./ADR-001-monolito-laravel-com-blade.md) |
| ADR-002 | Isolamento multi-tenant por schema Postgres por clínica | Superseded | 2019-05-08 | [ADR-002](./ADR-002-schema-por-clinica.md) |
| ADR-003 | Lembrete de consulta por e-mail, síncrono, via cron | Superseded | 2019-06-04 | [ADR-003](./ADR-003-lembrete-por-email-sincrono.md) |
| ADR-004 | Anexos no disco local do servidor | Superseded | 2019-06-07 | [ADR-004](./ADR-004-anexos-em-disco-local.md) |
| ADR-005 | Lembretes em fila assíncrona no Redis com worker dedicado | Accepted | 2020-02-12 | [ADR-005](./ADR-005-fila-redis-para-lembretes.md) |
| ADR-006 | Abstração `CanalLembrete` para múltiplos canais de lembrete | Accepted | 2020-03-10 | [ADR-006](./ADR-006-abstracao-canal-lembrete.md) |
| ADR-007 | SMS via Twilio como canal de lembrete | Accepted | 2020-03-10 | [ADR-007](./ADR-007-sms-via-twilio.md) |
| ADR-008 | API REST versionada na URL (`/api/v1`), dentro do monólito | Accepted | 2021-02-17 | [ADR-008](./ADR-008-api-rest-versionada-na-url.md) |
| ADR-009 | Autenticação do app com Laravel Sanctum | Accepted | 2021-02-17 | [ADR-009](./ADR-009-autenticacao-com-sanctum.md) |
| ADR-010 | Saída da VPS única para a AWS | Accepted | 2021-06-07 | [ADR-010](./ADR-010-migracao-da-vps-para-aws.md) |
| ADR-011 | Anexos no S3 com URL pré-assinada | Accepted | 2021-08-10 | [ADR-011](./ADR-011-anexos-no-s3.md) |
| ADR-012 | Criptografia de campo em CPF e notas clínicas | Accepted | 2022-05-10 | [ADR-012](./ADR-012-criptografia-de-campo-cpf-notas-clinicas.md) |
| ADR-013 | Schema único com `tenant_id` e escopo global na aplicação | Accepted | 2022-06-28 | [ADR-013](./ADR-013-schema-unico-com-tenant-id.md) |
| ADR-014 | WhatsApp Cloud API como canal principal, com fallback para SMS | Accepted | 2023-09-12 | [ADR-014](./ADR-014-whatsapp-como-canal-principal.md) |
| ADR-015 | Remoção do canal de e-mail dos lembretes | Accepted | 2023-12-05 | [ADR-015](./ADR-015-remocao-do-canal-de-email.md) |

## Linha do tempo

**2019**
- 2019-04-02 — [ADR-001](./ADR-001-monolito-laravel-com-blade.md) — Monólito Laravel com Blade, sem front-end separado
- 2019-05-08 — [ADR-002](./ADR-002-schema-por-clinica.md) — Isolamento por schema por clínica *(substituída por ADR-013 em 2022)*
- 2019-06-04 — [ADR-003](./ADR-003-lembrete-por-email-sincrono.md) — Lembrete por e-mail síncrono *(substituída por ADR-015 em 2023; emendada por ADR-005 em 2020)*
- 2019-06-07 — [ADR-004](./ADR-004-anexos-em-disco-local.md) — Anexos em disco local *(substituída por ADR-011 em 2021)*

**2020**
- 2020-02-12 — [ADR-005](./ADR-005-fila-redis-para-lembretes.md) — Lembretes em fila assíncrona no Redis
- 2020-03-10 — [ADR-006](./ADR-006-abstracao-canal-lembrete.md) — Abstração `CanalLembrete`
- 2020-03-10 — [ADR-007](./ADR-007-sms-via-twilio.md) — SMS via Twilio *(emendada por ADR-014 em 2023)*

**2021**
- 2021-02-17 — [ADR-008](./ADR-008-api-rest-versionada-na-url.md) — API REST versionada na URL
- 2021-02-17 — [ADR-009](./ADR-009-autenticacao-com-sanctum.md) — Autenticação com Laravel Sanctum
- 2021-06-07 — [ADR-010](./ADR-010-migracao-da-vps-para-aws.md) — Saída da VPS única para a AWS
- 2021-08-10 — [ADR-011](./ADR-011-anexos-no-s3.md) — Anexos no S3 com URL pré-assinada

**2022**
- 2022-05-10 — [ADR-012](./ADR-012-criptografia-de-campo-cpf-notas-clinicas.md) — Criptografia de campo em CPF e notas clínicas
- 2022-06-28 — [ADR-013](./ADR-013-schema-unico-com-tenant-id.md) — Schema único com `tenant_id` e escopo global

**2023**
- 2023-09-12 — [ADR-014](./ADR-014-whatsapp-como-canal-principal.md) — WhatsApp Cloud API como canal principal
- 2023-12-05 — [ADR-015](./ADR-015-remocao-do-canal-de-email.md) — Remoção do canal de e-mail

```mermaid
timeline
    title Linha do tempo das decisões arquiteturais da Horalis
    2019 : ADR-001 Monólito Laravel + Blade
         : ADR-002 Schema por clínica
         : ADR-003 Lembrete por e-mail síncrono
         : ADR-004 Anexos em disco local
    2020 : ADR-005 Fila Redis
         : ADR-006 Abstração CanalLembrete
         : ADR-007 SMS via Twilio
    2021 : ADR-008 API REST /api/v1
         : ADR-009 Sanctum
         : ADR-010 VPS para AWS
         : ADR-011 Anexos no S3
    2022 : ADR-012 Criptografia de CPF/notas
         : ADR-013 Schema único + tenant_id
    2023 : ADR-014 WhatsApp principal
         : ADR-015 Remove canal de e-mail
```

## Grafo de relações

Cada seta representa exatamente uma relação declarada nos metadados de uma ADR (ver seção `Relações` de cada arquivo). Toda relação de `supersedes`/`superseded by` e `amends`/`amended by` é desenhada uma única vez, com a seta apontando na direção de `superseded by` / `amended by` / `depends on` / `relates to`.

```mermaid
graph LR
    ADR001["ADR-001 Monólito Laravel + Blade"]
    ADR002["ADR-002 Schema por clínica"]
    ADR003["ADR-003 Lembrete por e-mail síncrono"]
    ADR004["ADR-004 Anexos em disco local"]
    ADR005["ADR-005 Fila Redis"]
    ADR006["ADR-006 Abstração CanalLembrete"]
    ADR007["ADR-007 SMS via Twilio"]
    ADR008["ADR-008 API REST /api/v1"]
    ADR009["ADR-009 Sanctum"]
    ADR010["ADR-010 VPS para AWS"]
    ADR011["ADR-011 Anexos no S3"]
    ADR012["ADR-012 Criptografia de CPF/notas"]
    ADR013["ADR-013 Schema único + tenant_id"]
    ADR014["ADR-014 WhatsApp principal"]
    ADR015["ADR-015 Remove canal de e-mail"]

    ADR002 -->|superseded by| ADR013
    ADR003 -->|superseded by| ADR015
    ADR003 -->|amended by| ADR005
    ADR004 -->|superseded by| ADR011
    ADR001 -->|relates to| ADR008
    ADR007 -->|depends on| ADR006
    ADR007 -->|amended by| ADR014
    ADR009 -->|depends on| ADR008
    ADR011 -->|depends on| ADR010
    ADR013 -->|depends on| ADR012
    ADR014 -->|depends on| ADR006
```

## Candidatos avaliados que não viraram ADR

Decisão aplicada: a regra dos 3 Es (estrutural, evidente, estável). Falhar em qualquer um tira o candidato da lista de ADRs.

| Candidato | Evidência | Por que ficou de fora |
|---|---|---|
| Upgrades de framework e PHP (Laravel 6/8/9/10) | Commits `5f57d55`, `2069974`, `9cae2ef`, `40d1dc9` | Falha em **estrutural** — manutenção de dependências, não muda a forma do sistema; o próprio Slack confirma que a API "não mudou nada pra fora, só dependência" |
| Troca do php-cs-fixer pelo Pint | Commits `d179407`, `97ab0bf` | Falha em **estrutural** — ferramenta de formatação de código, sem efeito na arquitetura |
| Regra de não fazer deploy na sexta-feira | `contexto/slack/arquitetura.md:40` e `:77-78` | Falha em **estrutural** — norma de processo de equipe, não decisão de arquitetura |
| Correção do fuso horário dos lembretes | Commit `81c9949`, `contexto/slack/geral.md:25-39` | Falha em **estrutural** — correção de um defeito (comparação em UTC vs. horário local), não uma escolha entre alternativas |
| Ajuste de `timeout`/`tries`/`backoff` dos jobs de lembrete | Commit `83763e2`, `contexto/slack/arquitetura.md:162-169` | Falha em **estrutural** — sintonia de parâmetro operacional dentro de um mecanismo já decidido (ver ADR-005) |
| Separar a agenda num microsserviço em 2020 | `docs/ARQUITETURA.md` §Próximos passos | Falha em **evidente** — plano registrado em 2019, nunca executado; não existe no HEAD nem em nenhum commit |
| App em React Native com API GraphQL | `docs/ARQUITETURA.md` §Próximos passos | Falha em **evidente** — nunca existiu; o que foi construído foi REST dentro do monólito (ver ADR-008) |
| Lista de espera | Commits `7af58ab`, `9a2bd0e` | Falha em **estrutural** — funcionalidade de produto, não decisão de arquitetura |
| Rota de health check | Commit `3f8c39d` | Falha em **estrutural** — endpoint operacional padrão, sem decisão de arquitetura por trás |
| Remoção do mailhog do compose | Commit `9ca4b39` | Falha em **estrutural** — ajuste do ambiente de desenvolvimento, não do sistema em produção |
| Busca de pacientes com Scout/Meilisearch (teste de 2023) | Commits `a08461f`, `0494bd3`, `8629f57`; reverts `a9de541`, `307e564`, `c99efbb`; `contexto/slack/geral.md:65-80` | Falha em **estável** — nasceu como teste de duas semanas e foi revertido 21 dias depois do primeiro commit. Falha em **estrutural** — os reverts devolveram o código ao estado anterior e nada dele existe no HEAD. É **evidente** (commits e Slack), mas isso não basta: foi um experimento temporário, não uma decisão de arquitetura |

Dois candidatos sem nenhuma discussão sobre o porquê nas fontes — o motivo do descarte está em cada linha:

| Candidato | Evidência | Por que ficou de fora |
|---|---|---|
| PostgreSQL como banco relacional | Commits `c5c258b`, `9657955`; `contexto/atas/2019-04-02-kickoff-tecnico.md:47` ("o Rafael já deixou configurado") | Não é decisão independente — listado como detalhe de stack dentro da mesma decisão de ADR-001, sem deliberação ou alternativa próprias |
| Sentry como ferramenta de rastreio de erros | Commits `2bc64ae`, `4e03756` | Falha em **estrutural** — adoção de ferramenta de observabilidade de terceiro, não muda a forma do sistema, comparável ao Pint |

E um candidato descartado por não ser uma decisão independente:

| Candidato | Evidência | Por que ficou de fora |
|---|---|---|
| Sessões no Redis (em vez de arquivo) | Commit `4e96d46` | Não é um candidato independente — é parte da mesma decisão e do mesmo incidente de [ADR-011](./ADR-011-anexos-no-s3.md) (anexos no S3), registrada e citada dentro dessa ADR |

Candidato descartado por falhar em estrutural, por ser refactor de manutenção:

| Candidato | Evidência | Por que ficou de fora |
|---|---|---|
| Serviço de disponibilidade compartilhado entre painel e API | Commits `e3b2252`, `8cd4f7d` | Falha em **estrutural** — extração de código já existente para reuso (DRY entre painel e API), não uma mudança na forma do sistema |
