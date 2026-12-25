# Mapa de evidências das decisões arquiteturais (2019–2025)

Fonte única autorizada para as ADRs. Nenhuma ADR pode citar hash, caminho ou rastro que não esteja aqui. Todo hash e caminho abaixo foi conferido com `git cat-file -e` e `git log main --oneline -- <caminho>` antes de entrar nesta lista (ver `verificar-evidencias.ps1` e o resultado no Passo 5 desta tarefa).

Convenção de rastro: `arquivo:linha` ou `arquivo:linhaA-linhaB`, contado na versão do rastro lida nesta investigação (os arquivos de `contexto/` e `docs/` não mudam de conteúdo, só poderiam mudar de posição se reformatados — não há indício disso).

## Núcleo — vira ADR (15, ordem cronológica)

### 1 — 2019-04-02 — Monólito PHP/Laravel com Blade, sem SPA
- Commits: `c5c258b` (2019-04-01, projeto inicial laravel 5.8), `92b00f0` (2019-04-01, remove frontend do skeleton)
- Caminhos: `composer.json`, `app/Http/Controllers/AgendaController.php`
- Rastro do porquê: `contexto/atas/2019-04-02-kickoff-tecnico.md:34` (decisão), `:36-40` (motivos: domínio do time, prazo, telas simples), `:42-43` (alternativa Node+SPA React descartada por falta de experiência e prazo)
- Status proposto: Accepted
- Relações propostas: relates to #8 (a API nasce dentro deste monólito)
- Lacunas: nenhuma — motivo e alternativa bem documentados

### 2 — 2019-05-08 — Isolamento multi-tenant por schema Postgres por clínica
- Commits: `3b304c1` (2019-05-06, wip tenancy), `7a4da6a` (2019-05-08, schema por clinica + search_path), `797ec44` (2019-05-10, tenants:migrate), `47031f4` (2019-05-17, tenants:criar)
- Caminhos: `docs/ARQUITETURA.md` (§Banco de dados e clínicas, linhas 21-37)
- Rastro do porquê: `contexto/atas/2019-04-02-kickoff-tecnico.md:55` (orientação do advogado via LGPD), `:57` (decisão), `:59-60` (alternativa `clinica_id` descartada por risco de vazamento)
- Status proposto: **Superseded** (por #13)
- Relações propostas: superseded by #13
- Lacunas: nenhuma

### 3 — 2019-06-04 — Lembrete de consulta por e-mail, síncrono, via cron
- Commits: `2187466` (2019-06-04, lembrete de consulta por email)
- Caminhos: `docs/ARQUITETURA.md` (§Lembretes, linhas 47-51)
- Rastro do porquê: `contexto/slack/arquitetura.md:7` (lembrete pronto), `:8` ("por enquanto síncrono mesmo, são 3 clínicas")
- Status proposto: **Superseded** (por #15), **amended by** #5
- Relações propostas: superseded by #15; amended by #5
- Lacunas: nenhuma

### 4 — 2019-06-07 — Anexos no disco local do servidor
- Commits: `33e9bfb` (2019-06-07, upload de anexos no agendamento)
- Caminhos: `docs/ARQUITETURA.md` (§Anexos, linhas 53-55)
- Rastro do porquê: `docs/ARQUITETURA.md:53-55` (mecanismo); **nenhuma fonte justifica a escolha do disco local em vez de outra opção**
- Status proposto: **Superseded** (por #11)
- Relações propostas: superseded by #11
- Lacunas: `Needs Input` nas alternativas consideradas — nenhuma fonte registra outra opção avaliada para o armazenamento inicial de anexos

### 5 — 2020-02-12 — Lembretes em fila assíncrona (Redis) com worker dedicado
- Commits: `e4cf1d5` (2020-02-12, redis e worker no docker-compose), `2fb26b9` (2020-02-13, job de envio), `d79772d` (2020-02-17, lembretes:enfileirar), `6252025` (2020-02-19, failed jobs), `8142e75` (2020-02-27, evita duplicado)
- Caminhos: `app/Jobs/EnviarLembreteAgendamento.php`, `app/Console/Commands/EnfileirarLembretes.php`
- Rastro do porquê: `contexto/slack/arquitetura.md:12-16` (sintoma: duplicidade e lentidão do SMTP), `:23-24` (opção database descartada — polling pesa no Postgres), `:27-28` (opção SQS descartada — não estão na AWS), `:29-31` (Redis escolhido — leve), `:32` (nome do job e fila)
- Status proposto: Accepted
- Relações propostas: amends #3
- Lacunas: nenhuma

### 6 — 2020-03-10 — Abstração `CanalLembrete` para múltiplos canais
- Commits: `850b301` (2020-03-10, interface de canal pros lembretes)
- Caminhos: `app/Lembretes/CanalLembrete.php`
- Rastro do porquê: `contexto/slack/arquitetura.md:56` (decisão da interface, antecipando WhatsApp futuro), `:57` (SMS como primeira implementação)
- Status proposto: Accepted
- Relações propostas: depends on nenhuma; #7, #14 depend on esta
- Lacunas: nenhuma

### 7 — 2020-03-10 — SMS via Twilio como canal de lembrete
- Commits: `8aad430` (2020-03-12, canal de sms twilio), `ecca671` (2020-03-16, config dos lembretes no env)
- Caminhos: `app/Lembretes/Canais/SmsTwilio.php`, `config/lembretes.php`
- Rastro do porquê: `contexto/slack/arquitetura.md:46-47` (faltas em 22%, pesquisa com 6 clínicas), `:49-53` (paciente não lê e-mail; WhatsApp descartado por burocracia no momento; SMS por ser rápido de implementar), `:54` (provedor Twilio, API simples, número BR)
- Status proposto: Accepted
- Relações propostas: depends on #6; **amended by** #14
- Lacunas: nenhuma

### 8 — 2021-02-17 — API REST versionada na URL (`/api/v1`), dentro do monólito
- Commits: `4381c6b` (2021-03-02, instala sanctum), `c1f87bc` (2021-03-09, horários livres), `5d1b376` (2021-03-11, agendamentos do paciente)
- Caminhos: `routes/api.php`
- Rastro do porquê: `contexto/slack/arquitetura.md:82` (API mora no monólito, `routes/api.php`), `:83-84` (versão na URL; app de loja não força atualização), `:85-86` (alternativa versão no header descartada — menos visível em log/roteamento), `:87` (decisão fechada)
- Status proposto: Accepted
- Relações propostas: relates to #1; depends on nenhuma; #9 depends on esta
- Lacunas: nenhuma

### 9 — 2021-02-17 — Autenticação do app com Laravel Sanctum
- Commits: `4381c6b` (2021-03-02, instala sanctum), `e75f608` (2021-03-04, login do paciente por token)
- Caminhos: `config/sanctum.php`, `app/Http/Controllers/Api/V1/AuthController.php`
- Rastro do porquê: `contexto/slack/arquitetura.md:88` (proposta JWT com tymon/jwt-auth), `:89-90` (JWT descartado — difícil revogar), `:91` (Sanctum escolhido — token opaco revogável, oficial do Laravel), `:93` (decisão fechada)
- Status proposto: Accepted
- Relações propostas: depends on #8
- Lacunas: nenhuma

### 10 — 2021-06-07 — Saída da VPS única para a AWS (múltiplas instâncias + balanceador)
- Commits: `69b2887` (2021-05-11, config para load balancer), `cad4e26` (2021-06-08, remove script de deploy da vps), `d93c79b` (2021-06-15, scheduler em contêiner próprio)
- Caminhos: `docker-compose.yml`
- Rastro do porquê: `contexto/slack/arquitetura.md:105` (Rafael anuncia que a migração **terminou** na sexta anterior) — **nenhuma fonte registra a discussão prévia, o motivo ou as alternativas avaliadas**
- Status proposto: Accepted
- Relações propostas: nenhuma registrada
- Lacunas: `Needs Input` — o porquê da saída da VPS (custo? escala? confiabilidade?) e as alternativas avaliadas não aparecem em nenhum rastro disponível; `contexto/LEIA-ME.md:13` avisa que decisões aparecem só depois de tomadas, quando a discussão ocorreu em call ou DM

### 11 — 2021-08-10 — Anexos no S3 com URL pré-assinada
- Commits: `72295a3` (2021-08-10, disco s3 e serviço s3 local no compose), `1eec607` (2021-08-11, anexos no s3 com url temporária), `220dd2e` (2021-08-12, comando para migrar anexos locais)
- Caminhos: `app/Anexos/ArmazenamentoAnexos.php`
- Rastro do porquê: `contexto/slack/arquitetura.md:114-117` (sintoma: anexo 404 e sessão perdida com duas instâncias), `:119-120` (segunda instância removida como paliativo), `:121` (decisão: S3 com `temporaryUrl`, nunca público)
- Status proposto: Accepted
- Relações propostas: supersedes #4; depends on #10 (só é necessário por causa da arquitetura multi-instância)
- Lacunas: nenhuma

### 12 — 2022-05-10 — Criptografia de campo em CPF e notas clínicas, com `cpf_hash`
- Commits: `1be1d22` (2022-05-10, criptografia de cpf e notas clínicas), `98ff77d` (2022-05-12, busca de paciente por cpf com hash), `1896d92` (2022-05-17, comando para criptografar dados existentes)
- Caminhos: `app/Criptografia/HashCpf.php`, `app/Models/Paciente.php`
- Rastro do porquê: `contexto/emails/2022-05-03-dpo-criptografia.md:16-17` (ponto 1: campo a campo), `:19-20` (ponto 2: criptografia de disco do RDS não basta — considerada e insuficiente), `:22-23` (ponto 3: hash HMAC para busca), `:25-26` (ponto 4: unificar só depois)
- Status proposto: Accepted
- Relações propostas: nenhuma dos pacientes; #13 depends on esta
- Lacunas: nenhuma

### 13 — 2022-06-28 — Schema único com `tenant_id` e escopo global na aplicação
- Commits: `396964c` (2022-06-07, escopo global de tenant), `e75b0d0` (2022-06-08, middleware IdentificarTenant), `08fab1a` (2022-06-09, tabelas no schema public com tenant_id), `f60eb60` (2022-06-14, comando para copiar dados), `827b1b7` (2022-06-28, remove schema por clínica)
- Caminhos: `app/Tenancy/TenantScope.php`, `app/Tenancy/BelongsToTenant.php`, `app/Http/Middleware/IdentificarTenant.php`, `database/migrations/2022_06_09_162000_add_tenant_id_to_tabelas_da_clinica.php`, `database/migrations/2022_06_28_113000_remove_schema_from_tenants_table.php`
- Rastro do porquê: `docs/postmortems/2022-04-12-deploy-travado.md:11` (gatilho: 5h30 de migration em 380 schemas), `contexto/atas/2022-05-20-reuniao-tenancy.md:23-27` (opção a: paralelizar migrations, descartada), `:29-33` (opção b: banco por clínica, descartada), `:35-44` (opção c: RLS, descartada — risco de pool de conexões e falta de domínio), `:46-55` (opção d: `tenant_id` + escopo global, **escolhida** — fim do estado misto), `:62` (efeito colateral de economia de RDS citado e explicitamente **não** adotado como motivo)
- **Divergência entre fontes:** `contexto/slack/geral.md:103-104` (2023-10-17, Helena Duarte: "a unificação do banco foi pra economizar no RDS", Thiago Fonseca confirma) contradiz a ata, que é peremptória ao dizer que a economia foi efeito colateral e pediu para não vender a mudança como economia (`contexto/atas/2022-05-20-reuniao-tenancy.md:62`). Adotar a ata: é registro contemporâneo e detalhado da própria decisão (2022-05-20), feito por quem participou, contra uma afirmação de corredor 17 meses depois para uma apresentação ao conselho — exatamente o tipo de "pessoas falam de memória" que `contexto/LEIA-ME.md:15` alerta.
- Status proposto: Accepted
- Relações propostas: supersedes #2; depends on #12 (condição explícita na ata)
- Lacunas: nenhuma (divergência registrada, não é lacuna)

### 14 — 2023-09-12 — WhatsApp Cloud API como canal principal, com fallback para SMS
- Commits: `174d1ba` (2023-09-05, canal de whatsapp pela cloud api), `e1dc55f` (2023-09-06, opt-in de whatsapp), `16d93d2` (2023-09-12, whatsapp principal com fallback)
- Caminhos: `app/Lembretes/Canais/WhatsAppCloud.php`, `app/Lembretes/CanalComFallback.php`
- Rastro do porquê: `contexto/slack/geral.md:85-87` (anúncio; opt-in `aceita_whatsapp`; piloto 40 clínicas, faltas de 18% para 11%), `:93-94` (pergunta sobre manter só SMS — respondida: SMS era o 18% do piloto, caro e menos lido), `:95-96` (pergunta sobre BSP vs Cloud API direta — BSPs descartados por custo extra e mais um intermediário com dado de paciente), `:97` (Cloud API direta escolhida — template aprovado + chamada HTTP)
- Status proposto: Accepted
- Relações propostas: amends #7; depends on #6
- Lacunas: nenhuma

### 15 — 2023-12-05 — Remoção do canal de e-mail dos lembretes
- Commits: `5b4aca3` (2023-12-05, remove canal de e-mail dos lembretes), `9ca4b39` (2024-06-11, remove mailhog do compose)
- Caminhos: `app/Lembretes/Canais/EmailCanal.php`, `config/lembretes.php`
- Rastro do porquê: **nenhum rastro menciona esta remoção** — nem Slack, nem ata, nem e-mail
- Status proposto: Accepted
- Relações propostas: supersedes #3
- Lacunas: `Needs Input` — nenhuma fonte explica o porquê; a hipótese óbvia ("o WhatsApp+SMS já cobria tudo") é plausível mas não está escrita em lugar nenhum, então não entra na ADR como motivo

## Reserva — só entra se a triagem (Tarefa 4) cortar alguém do núcleo

### R1 — 2021-08-17 — Sessões no Redis em vez de arquivo
- Commits: `4e96d46` (2021-08-17, sessões no redis)
- Caminhos: `config/session.php`
- Rastro do porquê: `contexto/slack/arquitetura.md:122` (sessão vai pro Redis, "no mesmo movimento"), `:126` (`SESSION_DRIVER=redis`, usa a conexão que já existe)
- Observação: decisão real e evidente, mas é um efeito colateral pequeno da mesma thread de #11 (mesmo incidente, mesma reunião); preferível mantê-la citada dentro da ADR de #11 a abrir uma ADR própria, a menos que a triagem decida o contrário

### R2 — 2019-04-01 — PostgreSQL como banco relacional
- Commits: `c5c258b` (2019-04-01), `9657955` (2019-04-03, config pt-br e timezone)
- Caminhos: `config/database.php`
- Rastro do porquê: `contexto/atas/2019-04-02-kickoff-tecnico.md:47` ("Banco: Postgres (o Rafael já deixou configurado)") — não há motivo nem alternativa registrada
- Observação: `Needs Input` puro, sem nenhuma opção considerada nas fontes; candidata fraca para ADR própria

### R3 — 2019-09-10 — Sentry como ferramenta de rastreio de erros
- Commits: `2bc64ae` (2019-09-10, sentry), `4e03756` (2024-09-24, sentry-laravel 4)
- Caminhos: `config/sentry.php`
- Rastro do porquê: nenhum — não aparece em nenhuma ata, e-mail ou canal de Slack exportado
- Observação: vigente no HEAD, mas sem qualquer rastro do porquê; `Needs Input` total

### R4 — 2025-01-21 — Serviço de disponibilidade compartilhado entre painel e API
- Commits: `e3b2252` (2025-01-21, extrai disponibilidade da agenda para um serviço), `8cd4f7d` (2025-02-18, horários livres usam o serviço)
- Caminhos: `app/Agenda/Disponibilidade.php`
- Rastro do porquê: nenhum
- Observação: parece mais refactor de manutenção (DRY entre painel e API) do que decisão estrutural nova; limítrofe no critério "estrutural" — candidata provável a descarte na triagem, não a ADR

### R5 — 2023-06-06 — Teste de Scout/Meilisearch na busca de pacientes
- Commits: `a08461f` (2023-05-16, poc scout), `8629f57` (2023-05-18, indexa pacientes), `c99efbb`/`307e564`/`a9de541` (2023-06-06, os três reverts)
- Caminhos: `docker-compose.yml`
- Rastro do porquê: `contexto/slack/geral.md:65-66` (reclamação de busca sem acento), `:70-72` (decisão de testar por 2 semanas), `:76-78` (resultado: não compensou — mais um serviço pra manter, ganho pequeno no volume atual), `:80` (revertido)
- Observação: experimento temporário revertido, não é decisão de arquitetura; estava no núcleo como ADR `Rejected` e saiu após a correção do professor

---

**Contagem:** 15 núcleo + 5 reserva = 20 candidatos, atendendo ao mínimo de 20 exigido pelo critério de conclusão da Tarefa 2.
