# Inventário do estado atual (HEAD)

Levantado a partir do `docker-compose.yml`, `.env.example`, `composer.json` e do código em `app/`, `config/`, `database/migrations/`, `routes/` — nunca do `docs/ARQUITETURA.md`, que descreve o sistema de 2019. Fonte única para docs/HLD.md e docs/c4/.

## Containers (de `docker-compose.yml`)

| Container | Imagem/base | Papel |
|---|---|---|
| `nginx` | `nginx:1.27.5-alpine` | Front HTTP, serve `public/`, encaminha requisições PHP ao `app` via FastCGI |
| `app` | build próprio, `php:8.2.34-fpm-bookworm` (Laravel 10.10) | PHP-FPM rodando a aplicação Laravel; roda `migrate`+`seed` no entrypoint |
| `worker` | mesma imagem do `app` | `queue:work redis --queue=notificacoes,default --tries=3 --timeout=60` |
| `scheduler` | mesma imagem do `app` | `schedule:work` — dispara `lembretes:enfileirar` a cada 10 min |
| `postgres` | `postgres:16.15-alpine` | Banco relacional, schema único |
| `redis` | `redis:7.2.16-alpine` | Fila (`notificacoes`, `default`), cache e sessão |
| `s3` | `adobe/s3mock:4.7.0` | Simula o S3 em desenvolvimento; produção usa S3 real (`league/flysystem-aws-s3-v3`) |

Não existem mais no compose: `mailhog` (removido, commit `9ca4b39`), qualquer referência a VPS ou `scripts/deploy.sh`, ou um container de busca (Meilisearch, removido pelos reverts `c99efbb`/`307e564`/`a9de541`).

## Componentes da aplicação (dentro do container `app`)

- **Painel (Blade):** `app/Http/Controllers/{Agenda,Agendamento,Anexo,Lista Espera,Paciente,Profissional}Controller.php`, autenticado por sessão (`auth` + `tenant`).
- **API `/api/v1` (REST):** `app/Http/Controllers/Api/V1/{Auth,Agendamento,Horario}Controller.php`, autenticado por Sanctum (`auth:sanctum` + `tenant`).
- **Tenancy:** `app/Tenancy/{TenantContext,TenantScope,BelongsToTenant}.php` + `app/Http/Middleware/IdentificarTenant.php` — escopo global por `tenant_id`, resolvido do usuário (painel) ou do dono do token (API).
- **Agenda:** `app/Agenda/Disponibilidade.php` — serviço compartilhado entre painel e API para cálculo de horários livres.
- **Lembretes:** `app/Console/Commands/EnfileirarLembretes.php` → `app/Jobs/EnviarLembreteAgendamento.php` → `app/Lembretes/{CanalLembrete,CanalComFallback,FabricaDeCanais}.php` → `app/Lembretes/Canais/{WhatsAppCloud,SmsTwilio,LogCanal}.php`.
- **Anexos:** `app/Anexos/ArmazenamentoAnexos.php` — grava no disco `s3`, gera URL pré-assinada de 10 minutos.
- **Criptografia:** `app/Criptografia/HashCpf.php` — HMAC-SHA256 para busca por CPF; CPF e notas clínicas com cast `encrypted` nos models.
- **Eventos:** `app/Events/AgendamentoStatusAlterado.php` → `app/Listeners/{AvisarListaEspera,RegistrarMudancaDeStatus}.php`.
- **Models:** `app/Models/{Agendamento,Anexo,Bloqueio,Disponibilidade,ListaEspera,Paciente,Profissional,Servico,Tenant,User}.php` — todos usam a trait `BelongsToTenant` (e têm `tenant_id`), exceto `Tenant`, que é o model global.

## Integrações externas

- **Meta WhatsApp Cloud API** — `app/Lembretes/Canais/WhatsAppCloud.php`, `config/lembretes.php` (`WHATSAPP_API_VERSION`, `WHATSAPP_TOKEN`, `WHATSAPP_PHONE_NUMBER_ID`, `WHATSAPP_TEMPLATE`).
- **Twilio (SMS)** — `app/Lembretes/Canais/SmsTwilio.php`, fallback do WhatsApp.
- **Amazon S3** — disco `s3` em `config/filesystems.php`, usado para anexos.
- **Sentry** — `config/sentry.php`, pacote `sentry/sentry-laravel` (`^4.1`) no `composer.json`.

## Modelo de dados (schema único)

- `tenants` — única tabela global, sem `tenant_id`.
- `users` — login da equipe da clínica; tem `tenant_id` desde a criação da tabela (`database/migrations/2014_10_12_000000_create_users_table.php`), filtrada por escopo global como as demais.
- `profissionais`, `servicos`, `disponibilidades`, `bloqueios`, `pacientes`, `agendamentos`, `anexos`, `lista_espera` — todas com `tenant_id` (migration `database/migrations/2022_06_09_162000_add_tenant_id_to_tabelas_da_clinica.php`), filtradas por escopo global (`app/Tenancy/TenantScope.php`).
- `pacientes.cpf` e `agendamentos.notas_clinicas` — cast `encrypted`; `pacientes.cpf_hash` — HMAC para busca.
- `personal_access_tokens` — tokens do Sanctum, com `expires_at` desde `database/migrations/2023_07_11_140500_add_expires_at_to_personal_access_tokens_table.php`.

## Lista de mecanismos mortos (não podem aparecer como atuais no HLD nem no C4)

| Mecanismo morto | Onde a IA vai buscá-lo | Prova de que morreu / confirmação no HEAD |
|---|---|---|
| Schema por clínica, `clinica_<slug>`, `search_path` por tenant, `tenants:migrate`, `tenants:criar`, `database/migrations/tenant`, middleware `DefinirSchemaTenant` | `docs/ARQUITETURA.md` | Commit `827b1b7` remove o mecanismo; hoje existe `app/Tenancy/TenantScope.php` e `app/Http/Middleware/IdentificarTenant.php`; `config/database.php` tem só `search_path => 'public'` (default genérico do Laravel, não por tenant); não existe `database/migrations/tenant/` no HEAD |
| Anexos em storage/app/anexos (disco local) | `docs/ARQUITETURA.md` §Anexos | Commit `1eec607`; hoje `app/Anexos/ArmazenamentoAnexos.php` usa o disco `s3` |
| Sessão em arquivo (`storage/framework/sessions`) | `docs/ARQUITETURA.md` §Autenticação | Commit `4e96d46`; `.env.example` tem `SESSION_DRIVER=redis` |
| Lembrete por e-mail e SMTP | `docs/ARQUITETURA.md` §Lembretes | Commit `5b4aca3`; `config/lembretes.php` tem `'canais' => ['whatsapp', 'sms']`, sem e-mail |
| `mailhog` no compose | `docs/ARQUITETURA.md` §Infraestrutura | Commit `9ca4b39`; não existe no `docker-compose.yml` atual |
| VPS única e `scripts/deploy.sh` | `docs/ARQUITETURA.md` §Infraestrutura | Commit `cad4e26`; hoje a aplicação roda em containers (ver ADR-010) |
| Comando `lembretes:enviar` (envio síncrono) | `docs/ARQUITETURA.md` §Lembretes | Commit `d79772d`; hoje `app/Console/Commands/EnfileirarLembretes.php` só enfileira |
| Meilisearch / Laravel Scout | `contexto/slack/geral.md` (maio/2023) | Reverts `c99efbb`, `307e564`, `a9de541`; não existe no `docker-compose.yml` nem no `composer.json` |
| php-cs-fixer | commit `d747518` (introdução, 2019) | Commit `d179407`; hoje `pint.json` na raiz |
| Microsserviço de agenda em 2020; app em React Native com API GraphQL | `docs/ARQUITETURA.md` §Próximos passos | Nunca existiram no código; o que existe é `app/Agenda/Disponibilidade.php` dentro do monólito e uma API REST (`routes/api.php`) |

## Conferência: todos os sete containers aparecem

`nginx`, `app`, `worker`, `scheduler`, `postgres`, `redis`, `s3` — confirmados linha a linha contra `docker-compose.yml`.
