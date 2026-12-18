# Triagem pelos 3 Es e numeração congelada

Regra dos 3 Es: uma decisão pede ADR quando é **estrutural** (muda a forma do sistema, não só o conteúdo), **evidente** (dá para sustentar com commit/arquivo/rastro) e **estável** (não é um detalhe que muda toda semana). Falhar em qualquer um dos três tira a decisão da lista de ADRs.

## Passo 1 — Veredito dos 3 Es por candidato do núcleo

| # | Decisão | Estrutural | Evidente | Estável | Veredito |
|---|---|---|---|---|---|
| 1 | Monólito PHP/Laravel + Blade | Sim — define a forma inteira do sistema | Sim — ata + 2 commits | Sim — vigente 6 anos | **ADR** |
| 2 | Schema por clínica | Sim — isolamento de dados estrutural | Sim — ata + 4 commits | Não permanece (substituída em 2022), mas foi estável por 3 anos — estabilidade é sobre o momento da decisão, não sobre durar para sempre | **ADR** (Superseded) |
| 3 | Lembrete por e-mail síncrono | Sim — define o mecanismo de notificação | Sim — slack | Estável até 2020 (substituída) | **ADR** (Superseded) |
| 4 | Anexos em disco local | Sim — define armazenamento | Sim (mecanismo), fraco no porquê — `Needs Input` não invalida a ADR, só limita o conteúdo | Estável até 2021 | **ADR** (Superseded) |
| 5 | Fila Redis + worker | Sim — muda de síncrono para assíncrono | Sim — slack rico em opções | Sim — vigente | **ADR** |
| 6 | Abstração `CanalLembrete` | Sim — define um ponto de extensão usado por todos os canais seguintes | Sim — slack | Sim — vigente | **ADR** |
| 7 | SMS via Twilio | Sim — primeiro canal externo de notificação | Sim — slack | Parcialmente (amended em 2023, mas a decisão em si foi estável por 3 anos) | **ADR** |
| 8 | API REST em `/api/v1` | Sim — abre a aplicação a um cliente externo | Sim — slack rico | Sim — vigente sem v2 até hoje | **ADR** |
| 9 | Sanctum | Sim — define o modelo de autenticação do app | Sim — slack | Sim — vigente | **ADR** |
| 10 | VPS → AWS | Sim — muda a topologia de infraestrutura inteira | Fraco (só o commit e o anúncio de conclusão) — mas **evidente não é ausência de dúvida, é sustentável por fonte**; o mecanismo (múltiplas instâncias, load balancer) está provado pelos commits | Sim — vigente | **ADR** (com `Needs Input` no porquê) |
| 11 | S3 + URL pré-assinada | Sim — muda armazenamento e introduz dependência externa | Sim — slack detalhado | Sim — vigente | **ADR** |
| 12 | Criptografia de CPF/notas | Sim — muda o modelo de dados e a política de segurança | Sim — e-mail da DPO | Sim — vigente | **ADR** |
| 13 | Schema único + `tenant_id` | Sim — muda o isolamento multi-tenant inteiro | Sim — ata extensa + postmortem | Sim — vigente | **ADR** |
| 14 | Não adotar Scout/Meilisearch | Sim — decisão de não mudar a arquitetura de busca, documentada como teste formal com critério de saída | Sim — slack antes/depois | Sim — não foi retomada | **ADR** (Rejected) |
| 15 | WhatsApp principal + fallback | Sim — muda o canal principal de notificação | Sim — slack com números do piloto | Sim — vigente | **ADR** |
| 16 | Remoção do e-mail | Sim — remove um mecanismo inteiro | Fraco no porquê, mas o commit prova o fato consumado | Sim — vigente | **ADR** (com `Needs Input` no porquê) |

## Passo 1 — Veredito dos 3 Es por candidato de reserva

| Candidato | Estrutural | Evidente | Estável | Veredito |
|---|---|---|---|---|
| R1 — Sessões no Redis | Sim, mas é um efeito colateral pequeno da mesma decisão de #11 (mesmo incidente, mesma reunião, mesmo commit da thread) | Sim | Sim | **Não vira ADR própria** — fica citada dentro de ADR-011 como parte da mesma mudança de infraestrutura. Não entra nem como ADR nem na lista de descartados, porque não é um candidato independente: é um detalhe da decisão 11 |
| R2 — PostgreSQL como banco | **Não é uma decisão independente** — a ata do kickoff lista "Banco: Postgres (o Rafael já deixou configurado)" como um dos "outros pontos de stack" dentro do mesmo §2 que decide o monólito Laravel/Blade (ADR-001); não há um momento de deliberação próprio, nem alternativa alguma foi posta em jogo | Sim, o fato em si | Sim | **Não vira ADR própria** — é um detalhe de implementação dentro da mesma decisão de stack de ADR-001, não um ponto de decisão separado. Diferente de ADR-010 e ADR-016, que são decisões estruturais isoladas (uma troca de infraestrutura inteira; a remoção de um canal inteiro) cujo porquê simplesmente não foi registrado — aqui o próprio ponto de decisão nunca existiu isolado |
| R3 — Sentry | **Não** — adotar uma ferramenta de terceiro para coletar erros não muda a forma do sistema (quem fala com quem, como os dados fluem); é comparável à adoção do Pint, já descartada por este motivo, não a uma decisão arquitetural | Sim, o fato em si | Sim | **Descartada — falha em estrutural**: adoção de ferramenta de observabilidade, sem alternativa alguma em jogo nas fontes; não é do mesmo tipo de ADR-010/ADR-016, cuja estrutura (topologia de infra; canal de notificação) é inquestionavelmente arquitetural mesmo sem o porquê registrado |
| R4 — Serviço de disponibilidade compartilhado | **Não** — é extração de código já existente para reuso (DRY entre painel e API), não uma mudança na forma do sistema | Sim (2 commits) | Sim | **Descartada — falha em estrutural**: é refactor de manutenção, não decisão arquitetural nova |

> Nota sobre R2 e R3: diferente dos itens 10 e 16 do núcleo (que têm `Needs Input` mas têm *outra* evidência robusta — infraestrutura multi-instância real, ou um commit datado e specífico que materializa uma mudança clara), R2 e R3 não têm nenhuma discussão, nem mesmo um anúncio "terminou isso". São candidatas fracas demais para sustentar uma ADR de 6 seções com evidência mínima exigida — a leitura mais correta dos 3 Es aqui é tratá-las como **estruturais mas não evidentes o bastante**, e descartá-las com essa justificativa, em vez de forçar uma ADR que seria 90% `Needs Input`.

## Passo 2 — Lista de descartados (10 itens, evidência + regra dos 3 Es)

| Candidato | Evidência | Falha em |
|---|---|---|
| Upgrades de framework e PHP (Laravel 6/8/9/10) | `5f57d55` (2019-12-10), `2069974` (2021-01-12), `9cae2ef` (2022-09-13), `40d1dc9` (2023-07-11) | **estrutural** — manutenção de dependências, não muda a forma do sistema; o próprio slack (2023-07-05) confirma "a api não mudou nada pra fora, só dependência" |
| Troca do php-cs-fixer pelo Pint | `d179407` (2023-01-10), `97ab0bf` (2023-01-10), `contexto/slack/geral.md:49-57` | **estrutural** — ferramenta de formatação de código, sem efeito na arquitetura |
| Regra de não fazer deploy na sexta | `contexto/slack/arquitetura.md:40` (2020-02-14), `:77-78` (2020-11-27) | **estrutural** — norma de processo de equipe, não decisão de arquitetura |
| Correção do fuso horário dos lembretes | `81c9949` (2022-11-08), `contexto/slack/geral.md:25-39` | **estrutural** — correção de um defeito (bug de UTC vs. horário local), não uma escolha entre alternativas |
| Ajuste de `timeout`/`tries`/`backoff` dos jobs | `83763e2` (2024-03-12), `contexto/slack/arquitetura.md:162-169` | **estrutural** — sintonia de parâmetro operacional dentro de um mecanismo (a fila) já decidido em ADR-005 |
| Separar a agenda num microsserviço em 2020 | `docs/ARQUITETURA.md` §Próximos passos | **evidente** — plano registrado em 2019, nunca executado; não existe no HEAD nem em nenhum commit |
| App em React Native com API GraphQL | `docs/ARQUITETURA.md` §Próximos passos | **evidente** — nunca existiu; o que foi construído foi REST dentro do monólito (ADR-008), um caminho diferente do planejado |
| Lista de espera | `7af58ab` (2023-08-08), `9a2bd0e` (2023-08-10) | **estrutural** — funcionalidade de produto (mais uma tela e um fluxo), não uma decisão de arquitetura |
| Rota de health check | `3f8c39d` (2021-06-22) | **estrutural** — endpoint operacional padrão, sem decisão de arquitetura por trás |
| Remoção do mailhog do compose | `9ca4b39` (2024-06-11) | **estrutural** — ajuste do ambiente de desenvolvimento, não do sistema em produção |

**Total: 10 descartados**, acima do mínimo de 4 exigido pelo critério do índice.

## Passo 3 — Numeração congelada (16 ADRs, ordem cronológica)

| Número | Arquivo | Título | Data | Status | Relações |
|---|---|---|---|---|---|
| ADR-001 | `ADR-001-monolito-laravel-com-blade.md` | Monólito Laravel com Blade, sem front-end separado | 2019-04-02 | Accepted | relates to ADR-008 |
| ADR-002 | `ADR-002-schema-por-clinica.md` | Isolamento multi-tenant por schema Postgres por clínica | 2019-05-08 | Superseded | superseded by ADR-013 |
| ADR-003 | `ADR-003-lembrete-por-email-sincrono.md` | Lembrete de consulta por e-mail, síncrono via cron | 2019-06-04 | Superseded | superseded by ADR-016; amended by ADR-005 |
| ADR-004 | `ADR-004-anexos-em-disco-local.md` | Anexos no disco local do servidor | 2019-06-07 | Superseded | superseded by ADR-011 |
| ADR-005 | `ADR-005-fila-redis-para-lembretes.md` | Lembretes em fila assíncrona no Redis com worker dedicado | 2020-02-12 | Accepted | amends ADR-003 |
| ADR-006 | `ADR-006-abstracao-canal-lembrete.md` | Abstração `CanalLembrete` para múltiplos canais | 2020-03-10 | Accepted | — |
| ADR-007 | `ADR-007-sms-via-twilio.md` | SMS via Twilio como canal de lembrete | 2020-03-10 | Accepted | depends on ADR-006; amended by ADR-015 |
| ADR-008 | `ADR-008-api-rest-versionada-na-url.md` | API REST versionada na URL (`/api/v1`) | 2021-02-17 | Accepted | relates to ADR-001 |
| ADR-009 | `ADR-009-autenticacao-com-sanctum.md` | Autenticação do app com Laravel Sanctum | 2021-02-17 | Accepted | depends on ADR-008 |
| ADR-010 | `ADR-010-migracao-da-vps-para-aws.md` | Saída da VPS única para a AWS | 2021-06-07 | Accepted | — |
| ADR-011 | `ADR-011-anexos-no-s3.md` | Anexos no S3 com URL pré-assinada | 2021-08-10 | Accepted | supersedes ADR-004; depends on ADR-010 |
| ADR-012 | `ADR-012-criptografia-de-campo-cpf-notas-clinicas.md` | Criptografia de campo em CPF e notas clínicas | 2022-05-10 | Accepted | — |
| ADR-013 | `ADR-013-schema-unico-com-tenant-id.md` | Schema único com `tenant_id` e escopo global | 2022-06-28 | Accepted | supersedes ADR-002; depends on ADR-012 |
| ADR-014 | `ADR-014-rejeicao-de-busca-com-meilisearch.md` | Não adotar Scout/Meilisearch na busca de pacientes | 2023-06-06 | Rejected | — |
| ADR-015 | `ADR-015-whatsapp-como-canal-principal.md` | WhatsApp Cloud API como canal principal, fallback SMS | 2023-09-12 | Accepted | amends ADR-007; depends on ADR-006 |
| ADR-016 | `ADR-016-remocao-do-canal-de-email.md` | Remoção do canal de e-mail dos lembretes | 2023-12-05 | Accepted | supersedes ADR-003 |

Verificação: 16 números, `001`–`016`, sem buraco; datas em ordem não decrescente (`2019-04-02` → `2023-12-05`); os dois pares do mesmo dia (`2020-03-10`: ADR-006/007; `2021-02-17`: ADR-008/009) respeitam a regra do enunciado ("decisões do mesmo dia podem vir em qualquer ordem") e, aqui, a ordem escolhida também respeita a dependência (a base antes do que depende dela).

## Passo 4 — Matriz de relações (verificação de simetria)

| Par | Lado A | Lado B | Fonte da relação | Simétrica? |
|---|---|---|---|---|
| ADR-002 / ADR-013 | ADR-002: `superseded by` ADR-013, status `Superseded` | ADR-013: `supersedes` ADR-002 | `contexto/atas/2022-05-20-reuniao-tenancy.md:53` (comando `tenants:migrate` deixa de existir) | Sim |
| ADR-004 / ADR-011 | ADR-004: `superseded by` ADR-011, status `Superseded` | ADR-011: `supersedes` ADR-004 | `contexto/slack/arquitetura.md:121` (anexos vão para o S3) | Sim |
| ADR-003 / ADR-016 | ADR-003: `superseded by` ADR-016, status `Superseded` | ADR-016: `supersedes` ADR-003 | commit `5b4aca3` (remove canal de e-mail dos lembretes) | Sim |
| ADR-003 / ADR-005 | ADR-003: `amended by` ADR-005 | ADR-005: `amends` ADR-003 | `contexto/slack/arquitetura.md:19` (tirar o envio de dentro do comando, mesmo comando original) | Sim |
| ADR-007 / ADR-015 | ADR-007: `amended by` ADR-015 | ADR-015: `amends` ADR-007 | `contexto/slack/geral.md:90` ("entrou como mais uma implementação do CanalLembrete, com uma cadeia que tenta o whatsapp e cai pro sms") | Sim |
| ADR-006 → ADR-007 | ADR-007: `depends on` ADR-006 | (unilateral — `depends on` não exige o par) | `contexto/slack/arquitetura.md:56-57` (interface criada antes do SMS ser plugado) | N/A — unilateral por definição |
| ADR-006 → ADR-015 | ADR-015: `depends on` ADR-006 | (unilateral) | `contexto/slack/geral.md:90` (WhatsApp é "mais uma implementação" da mesma interface) | N/A |
| ADR-012 → ADR-013 | ADR-013: `depends on` ADR-012 | (unilateral) | `contexto/atas/2022-05-20-reuniao-tenancy.md:64-66` (condição explícita: unificação só começa depois da criptografia em produção) | N/A |
| ADR-008 → ADR-009 | ADR-009: `depends on` ADR-008 | (unilateral) | `contexto/slack/arquitetura.md:80-93` (Sanctum decidido na mesma reunião que fecha a API, como resposta à pergunta "hoje tudo é Blade, né?") | N/A |
| ADR-010 → ADR-011 | ADR-011: `depends on` ADR-010 | (unilateral) | `contexto/slack/arquitetura.md:113-117` (o problema do anexo só aparece com duas instâncias, que é o ADR-010) | N/A |
| ADR-001 ↔ ADR-008 | ADR-001: `relates to` ADR-008 | ADR-008: `relates to` ADR-001 | `contexto/slack/arquitetura.md:82` ("tudo blade. a api mora no mesmo monolito") | Sim (relates to é declarado nos dois lados por serem do mesmo vínculo, mas o critério só exige isso para supersedes/amends) |

**Resultado:** os três pares `supersedes`/`superseded by` e os dois pares `amends`/`amended by` são simétricos nos dois arquivos. Nenhuma relação entra sem fonte citada. `depends on` é intencionalmente unilateral (convenção do MADR: só o lado dependente declara a relação).
