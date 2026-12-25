# HLD — Horalis (estado atual, HEAD do repositório)

Retrato da Horalis como ela está hoje, conferido no código. Não descreve `docs/ARQUITETURA.md` (escrito em 2019) nem nenhuma decisão já substituída — essas ficam registradas nas ADRs correspondentes, em `docs/adrs/`.

## Objetivo técnico

A Horalis é um monólito Laravel 10 / PHP 8.2 que atende dois públicos: a equipe da clínica (recepção, profissionais e administradores), pelo painel web renderizado em Blade, e o app do paciente, por uma API REST versionada (`/api/v1`). O sistema cobre agenda de profissionais, cadastro de pacientes, marcação/cancelamento de atendimentos, anexos clínicos e lembretes automáticos multicanal, com isolamento lógico de dados entre centenas de clínicas (tenants) num único banco. ([ADR-001](adrs/ADR-001-monolito-laravel-com-blade.md), [ADR-008](adrs/ADR-008-api-rest-versionada-na-url.md))

## Arquitetura geral

```
navegador --> nginx --> PHP-FPM (app, Laravel) --> Postgres (schema único)
app mobile --> nginx --> PHP-FPM (app, /api/v1)        |
                              |                         +--> Redis (fila, cache, sessão)
                              +--> S3 (anexos)           
                              +--> Sentry (erros)

scheduler --> lembretes:enfileirar --> fila "notificacoes" (Redis) --> worker --> WhatsApp Cloud API / Twilio (SMS)
```

Sete containers compõem o sistema hoje: `nginx`, `app` (PHP-FPM), `worker` (fila), `scheduler` (agendador), `postgres`, `redis` e `s3` (produção usa Amazon S3; o compose de desenvolvimento usa um mock). Não há front-end separado nem build de JavaScript — todo o painel é Blade. ([ADR-001](adrs/ADR-001-monolito-laravel-com-blade.md))

## Componentes

- **Painel (Blade):** controllers em `app/Http/Controllers/` (`Agenda`, `Agendamento`, `Anexo`, `ListaEspera`, `Paciente`, `Profissional`), atrás dos middlewares `auth` + `tenant`.
- **API `/api/v1` (REST):** controllers em `app/Http/Controllers/Api/V1/` (`Auth`, `Agendamento`, `Horario`), atrás de `auth:sanctum` + `tenant`. ([ADR-008](adrs/ADR-008-api-rest-versionada-na-url.md), [ADR-009](adrs/ADR-009-autenticacao-com-sanctum.md))
- **Tenancy:** `app/Tenancy/TenantContext.php`, `app/Tenancy/TenantScope.php`, `app/Tenancy/BelongsToTenant.php` e o middleware `app/Http/Middleware/IdentificarTenant.php` aplicam um escopo global por `tenant_id` em todas as tabelas de clínica. ([ADR-013](adrs/ADR-013-schema-unico-com-tenant-id.md))
- **Agenda:** `app/Agenda/Disponibilidade.php`, serviço de cálculo de horários livres compartilhado entre painel e API.
- **Lembretes:** `app/Console/Commands/EnfileirarLembretes.php` seleciona agendamentos e despacha `app/Jobs/EnviarLembreteAgendamento.php`, que usa `app/Lembretes/CanalComFallback.php` sobre a abstração `CanalLembrete` para tentar WhatsApp e cair para SMS. ([ADR-005](adrs/ADR-005-fila-redis-para-lembretes.md), [ADR-006](adrs/ADR-006-abstracao-canal-lembrete.md), [ADR-014](adrs/ADR-014-whatsapp-como-canal-principal.md))
- **Anexos:** `app/Anexos/ArmazenamentoAnexos.php` grava no disco S3 e gera URLs pré-assinadas de 10 minutos para download. ([ADR-011](adrs/ADR-011-anexos-no-s3.md))
- **Criptografia:** `app/Criptografia/HashCpf.php` gera o hash HMAC-SHA256 usado na busca por CPF; CPF e notas clínicas são gravados com cast `encrypted` nos models. ([ADR-012](adrs/ADR-012-criptografia-de-campo-cpf-notas-clinicas.md))
- **Eventos:** `app/Events/AgendamentoStatusAlterado.php`, consumido por `app/Listeners/AvisarListaEspera.php` e `app/Listeners/RegistrarMudancaDeStatus.php`.

## Fluxo de requisição

**Painel (Blade):** `navegador → nginx → PHP-FPM (app)`, passando pelos middlewares `auth` (sessão) e `tenant` (`IdentificarTenant`, que resolve a clínica a partir do usuário autenticado e define o `TenantContext`); o controller Blade renderiza a view.

**API (`/api/v1`):** `app mobile → nginx → PHP-FPM (app)`, passando por `auth:sanctum` (token opaco) e `tenant`; o tenant é identificado pelo dono do token (o paciente autenticado), não por um parâmetro da requisição (commit `9356b12`).

**Fluxo assíncrono de lembretes:** o container `scheduler` dispara `lembretes:enfileirar` a cada 10 minutos, com `withoutOverlapping` (`app/Console/Kernel.php`); o comando percorre cada tenant, seleciona agendamentos das próximas N horas sem lembrete enviado e despacha um job por lembrete na fila `notificacoes` do Redis; o `worker` processa a fila, e `EnviarLembreteAgendamento` chama `CanalComFallback`, que tenta o WhatsApp e cai para o SMS se o paciente não tiver optado por WhatsApp ou se o envio falhar. ([ADR-005](adrs/ADR-005-fila-redis-para-lembretes.md), [ADR-014](adrs/ADR-014-whatsapp-como-canal-principal.md))

## Modelo de dados

Schema Postgres único (não há mais schema por clínica). Só `tenants` é tabela global, sem `tenant_id`. Todas as demais — `users` (login da equipe da clínica) e as tabelas de clínica propriamente ditas (`profissionais`, `servicos`, `disponibilidades`, `bloqueios`, `pacientes`, `agendamentos`, `anexos`, `lista_espera`) — têm a coluna `tenant_id`, preenchida automaticamente na criação e filtrada por um escopo global (`BelongsToTenant` + `TenantScope`) em toda consulta Eloquent. ([ADR-013](adrs/ADR-013-schema-unico-com-tenant-id.md))

Dados sensíveis: `pacientes.cpf` e `agendamentos.notas_clinicas` usam o cast `encrypted` do Laravel; `pacientes.cpf_hash` guarda um HMAC-SHA256 do CPF (chave em `CPF_HASH_KEY`) para permitir a busca sem expor o valor em texto claro. ([ADR-012](adrs/ADR-012-criptografia-de-campo-cpf-notas-clinicas.md))

Autenticação: `personal_access_tokens` (Sanctum) guarda os tokens do app do paciente, com expiração (`expires_at`, desde a migration `2023_07_11_140500`).

## Interfaces públicas

**API REST (`routes/api.php`, prefixo `/api/v1`):**

| Método | Rota | Autenticação |
|---|---|---|
| POST | `/api/v1/auth/token` | pública (login) |
| GET | `/api/v1/horarios` | `auth:sanctum` + `tenant` |
| GET | `/api/v1/agendamentos` | `auth:sanctum` + `tenant` |
| POST | `/api/v1/agendamentos` | `auth:sanctum` + `tenant` |
| DELETE | `/api/v1/agendamentos/{id}` | `auth:sanctum` + `tenant` |

**Painel (`routes/web.php`):** `/login`, `/agenda`, `/agendamentos/novo`, `/agendamentos` (store), `/agendamentos/{id}/status`, `/agendamentos/{id}/anexos` (upload/download), `/pacientes` (listagem, busca, ficha, cadastro), `/profissionais`, `/lista-espera` — todas atrás de `auth` + `tenant`.

**Operacional:** `GET /health`, pública, usada para healthcheck.

## Escalabilidade

A aplicação roda em containers (`app`, `worker`, `scheduler`) que podem ser escalados horizontalmente — o estado que antes impedia isso (sessão em arquivo, anexos em disco local) foi removido. ([ADR-010](adrs/ADR-010-migracao-da-vps-para-aws.md), [ADR-011](adrs/ADR-011-anexos-no-s3.md)) O gargalo de migração por schema que motivou o incidente de 2022 não existe mais: a migration roda uma vez, independentemente do número de clínicas. ([ADR-013](adrs/ADR-013-schema-unico-com-tenant-id.md)) O envio de lembretes é assíncrono e não bloqueia a requisição nem o deploy. ([ADR-005](adrs/ADR-005-fila-redis-para-lembretes.md))

## Segurança

- Autenticação do painel por sessão (cookie); autenticação da API por Sanctum, token opaco por dispositivo, revogável apagando a linha no banco, com expiração desde 2023. ([ADR-009](adrs/ADR-009-autenticacao-com-sanctum.md))
- Isolamento entre clínicas garantido por escopo global de Eloquent (`tenant_id`), coberto por teste automatizado (`tests/Feature/Tenancy/IsolamentoEntreClinicasTest.php`).
- Dados sensíveis (CPF, notas clínicas) criptografados em nível de campo, com hash HMAC separado para busca por CPF. ([ADR-012](adrs/ADR-012-criptografia-de-campo-cpf-notas-clinicas.md))
- Anexos nunca públicos: download por URL pré-assinada do S3, com validade de 10 minutos. ([ADR-011](adrs/ADR-011-anexos-no-s3.md))

## Observabilidade

- Erros reportados ao Sentry (`config/sentry.php`, pacote `sentry/sentry-laravel`).
- Log padrão em `stderr` (canal `stderr` em `config/logging.php`), adequado a containers.
- Mudança de status de agendamento registrada em log pelo listener `RegistrarMudancaDeStatus`.
- O que **não** existe no código: nenhuma métrica de aplicação (p.ex. Prometheus), nenhum tracing distribuído configurado além do que o SDK do Sentry oferece por padrão, e nenhum alerta definido em código — qualquer alerta hoje depende de configuração manual no painel do Sentry.

## Riscos

- **Fuga do escopo de tenant:** qualquer uso de `DB::table` ou `withoutGlobalScopes` no código ignora o filtro automático de `tenant_id` e pode expor dados de uma clínica para outra. A própria ata de decisão da unificação de schema (2022-05-20) já identificava esse risco e recomendava revisão obrigatória desses pontos — não há, no código hoje, uma checagem automatizada (lint ou CI) que impeça esse uso.
- **`docs/ARQUITETURA.md` desatualizado no repositório:** o documento descreve o sistema de 2019 (schema por clínica, anexos em disco local, sessão em arquivo, lembrete só por e-mail, VPS única) e nenhuma dessas afirmações é verdadeira hoje. Ele continua no repositório sem aviso de obsolescência, e uma leitura apressada — humana ou de IA — pode tomá-lo como descrição do estado atual.
- **Ausência de verificação automatizada do tempo de execução de `lembretes:enfileirar`:** o incidente de 2022 (postmortem) nasceu de um comando que cresceu com o número de clínicas sem que ninguém tivesse visibilidade prévia do tempo de execução; a causa raiz direta daquele incidente (migração por schema) foi eliminada, mas não há, no código, nenhum alerta equivalente para o tempo do `lembretes:enfileirar` crescer de forma semelhante à medida que o número de clínicas aumenta.
- **Chave de hash de CPF e chave de criptografia de campo sem rotação visível no código:** `CPF_HASH_KEY` e a chave de criptografia do Laravel (`APP_KEY`) não têm, no repositório, nenhum mecanismo de rotação documentado ou automatizado.
