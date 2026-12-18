# ADR-013: Schema único com `tenant_id` e escopo global na aplicação

- **Status:** Accepted
- **Data:** 2022-06-28
- **Decisores:** Rafael Lima, Juliana Prado, Marcos Teixeira, Thiago Fonseca, Beatriz Nogueira
- **Relações:** supersedes [ADR-002](./ADR-002-schema-por-clinica.md); depends on [ADR-012](./ADR-012-criptografia-de-campo-cpf-notas-clinicas.md)

## Contexto e problema

Esta decisão cumpre a ação "Avaliar o modelo de multi-tenancy (responsável: Rafael)" do postmortem do deploy de 2022-04-12, em que o `tenants:migrate` levou 5h30 para passar pelos 380 schemas existentes, deixando clínicas com erro 500 até que seu schema fosse migrado (`docs/postmortems/2022-04-12-deploy-travado.md:11`). A reunião de 2022-05-20 nomeou os dois problemas que qualquer opção precisaria resolver: o tempo de migration crescendo com o número de clínicas (380 então, previsão comercial de passar de 600 até o fim de 2023), e o estado misto durante o deploy, com parte das clínicas no schema novo e parte no antigo (`contexto/atas/2022-05-20-reuniao-tenancy.md:14-17`).

## Opções consideradas

- **(a) Manter um schema por clínica, rodando as migrations em paralelo** — Juliana Prado apresentou um protótipo que reduziria o tempo de 5h30 para cerca de 50 minutos com 8 processos em paralelo. Descartada: só reduz o tempo, não muda a natureza do problema — continua crescendo com o número de clínicas, o deploy continua tendo estado misto (por menos tempo, mas tem), e o paralelismo é limitado pela carga que o banco aguenta em horário de uso; Thiago Fonseca alertou que índices em tabelas grandes em paralelo podem derrubar o desempenho para todos (`contexto/atas/2022-05-20-reuniao-tenancy.md:23-27`).
- **(b) Um banco por clínica** — levantada por Thiago Fonseca por completude. Descartada: piora o problema de migração (380 bancos em vez de 380 schemas, cada um com conexão própria) e agrava o custo e a gestão de conexões, quando o limite de conexões do RDS já era uma preocupação (`contexto/atas/2022-05-20-reuniao-tenancy.md:29-33`).
- **(c) Schema único com Row Level Security (RLS) do Postgres** — trazida por Beatriz Nogueira: todas as tabelas com coluna de clínica e políticas de RLS filtrando pela clínica da sessão. Descartada por dois motivos: conflita com o pool de conexões (seria preciso setar e limpar uma variável de sessão a cada requisição ou transação, com risco de uma requisição herdar a variável da anterior e enxergar dados de outra clínica — exatamente o que se queria evitar); e o time não dominava RLS, tornando erros de política difíceis de perceber em testes (`contexto/atas/2022-05-20-reuniao-tenancy.md:35-44`).
- **(d) Schema único com coluna `tenant_id` e escopo global na aplicação** (escolhida) — todas as tabelas de clínica passam a ter `tenant_id`; uma trait `BelongsToTenant` nos models aplica um escopo global que filtra por `tenant_id`; um middleware identifica a clínica do usuário logado (ou do token, na API) para a requisição; o comando `tenants:migrate` deixa de existir, voltando a ser `php artisan migrate` normal (`contexto/atas/2022-05-20-reuniao-tenancy.md:46-53`).

## Decisão

Adotar a opção (d): unificar todas as clínicas em um schema único, com isolamento garantido por `tenant_id` e escopo global na aplicação. A migration passa a rodar uma única vez, independentemente do número de clínicas, e o deploy deixa de ter estado misto (`contexto/atas/2022-05-20-reuniao-tenancy.md:55`). A migração só começaria depois que a criptografia de campo de CPF e notas clínicas estivesse em produção ([ADR-012](./ADR-012-criptografia-de-campo-cpf-notas-clinicas.md)), condição explícita da ata (`contexto/atas/2022-05-20-reuniao-tenancy.md:64-66`).

### Divergência entre fontes

A ata da reunião de decisão (`contexto/atas/2022-05-20-reuniao-tenancy.md:62`) registra, como "efeito colateral bem-vindo" e explicitamente **não** como motivo da escolha, que um schema único reduziria o número de conexões e o volume de metadados, permitindo possivelmente uma instância de RDS menor depois da migração — e cita que "Rafael pediu para não vender a mudança internamente como economia, porque o motivo é o deploy". Já o canal `#geral` do Slack, em 2023-10-17 — mais de um ano depois —, registra Helena Duarte perguntando se "a unificação do banco foi pra economizar no RDS", com Thiago Fonseca confirmando que "a conta caiu bastante depois disso" (`contexto/slack/geral.md:103-104`).

Esta ADR adota a versão da ata como o motivo da decisão. A ata é um registro contemporâneo e detalhado da própria reunião em que a decisão foi tomada, assinado por quem participou, descrevendo quatro opções com motivos de descarte específicos — exatamente o tipo de fonte que o `contexto/LEIA-ME.md` recomenda priorizar. A afirmação do Slack é uma lembrança de corredor, 17 meses depois, feita no contexto de montar uma apresentação para o conselho — o tipo de situação que o próprio `contexto/LEIA-ME.md:15` alerta: "as pessoas falam de memória [...] e nem sempre é precisa". A economia de custo é registrada aqui como uma **consequência observada**, não como o motivo da decisão.

## Consequências

### Positivas

- A migration passa a rodar uma única vez, eliminando o crescimento do tempo de deploy com o número de clínicas.
- O deploy deixa de ter estado misto: ou a tabela tem a coluna nova para todas as clínicas, ou não tem para nenhuma.
- Redução do número de conexões e do volume de metadados do banco, com possível redução de custo de infraestrutura — efeito colateral observado, não objetivo da decisão (ver Divergência acima).

### Negativas

- Uma consulta que fuja do escopo global (SQL cru, `DB::table`, `withoutGlobalScopes`) pode trazer dados de outra clínica — mitigado com testes de isolamento entre clínicas na suíte de testes e revisão obrigatória de qualquer uso dessas fugas de escopo (`contexto/atas/2022-05-20-reuniao-tenancy.md:59`).
- A separação física entre clínicas deixa de existir, aumentando o peso dos dados sensíveis gravados em texto claro — mitigado pela criptografia de campo definida como pré-condição em [ADR-012](./ADR-012-criptografia-de-campo-cpf-notas-clinicas.md).

## Evidências

- Commits: `396964c` — escopo global de tenant nos models; `e75b0d0` — middleware IdentificarTenant; `08fab1a` — tabelas da clínica no schema public com tenant_id; `f60eb60` — comando para copiar os dados dos schemas; `827b1b7` — refactor: remove schema por clínica
- Arquivos: `app/Tenancy/TenantScope.php`, `app/Tenancy/BelongsToTenant.php`, `app/Http/Middleware/IdentificarTenant.php`, `database/migrations/2022_06_09_162000_add_tenant_id_to_tabelas_da_clinica.php`, `database/migrations/2022_06_28_113000_remove_schema_from_tenants_table.php`
- Rastros: `docs/postmortems/2022-04-12-deploy-travado.md:11` (gatilho); `contexto/atas/2022-05-20-reuniao-tenancy.md:14-66` (opções, decisão e condição); `contexto/slack/geral.md:103-104` (fonte divergente)
