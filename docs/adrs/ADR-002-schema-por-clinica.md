# ADR-002: Isolamento multi-tenant por schema Postgres por clínica

- **Status:** Superseded
- **Data:** 2019-05-08
- **Decisores:** Rafael Lima (CTO), Helena Duarte (CEO, trouxe a orientação jurídica)
- **Relações:** superseded by [ADR-013](./ADR-013-schema-unico-com-tenant-id.md)

## Contexto e problema

A Horalis guarda dados de saúde de pacientes, que a LGPD trata como dados sensíveis. No kickoff técnico, Helena Duarte trouxe a orientação do advogado da empresa (Dr. Otávio): como o sistema guardaria dados sensíveis de várias clínicas, ele recomendou isolar os dados de cada clínica da forma mais forte viável, para que um erro de programação não expusesse pacientes de uma clínica para outra (`contexto/atas/2019-04-02-kickoff-tecnico.md:55`).

## Opções consideradas

- **Um schema Postgres por clínica** (escolhida) — cada clínica ganha seu próprio schema (`clinica_<slug>`) com as mesmas tabelas; a aplicação identifica a clínica pelo usuário logado e aponta para o schema certo em cada requisição (`contexto/atas/2019-04-02-kickoff-tecnico.md:57`).
- **Banco único com uma coluna `clinica_id`, filtrando por ela nas consultas** — descartada pelo risco de vazamento de dados entre clínicas: bastaria uma consulta sem o filtro para mostrar dados de outra clínica. Com schemas separados, uma consulta esquecida não enxerga outra clínica (`contexto/atas/2019-04-02-kickoff-tecnico.md:59-60`).

## Decisão

Isolar os dados de cada clínica em um schema Postgres próprio (`clinica_<slug>`), com o schema `public` guardando apenas o que é comum a todas as clínicas (`contexto/atas/2019-04-02-kickoff-tecnico.md:57`; `docs/ARQUITETURA.md:25`).

## Consequências

### Positivas

- Os dados de saúde de uma clínica nunca ficam na mesma tabela que os de outra, atendendo à orientação jurídica (`docs/ARQUITETURA.md:28`).
- Uma consulta esquecida não enxerga outra clínica (`contexto/atas/2019-04-02-kickoff-tecnico.md:60`).

### Negativas

- As migrations das tabelas de clínica precisam rodar em todos os schemas (`contexto/atas/2019-04-02-kickoff-tecnico.md:62`), e o tempo cresce com o número de clínicas (`docs/postmortems/2022-04-12-deploy-travado.md:57`): em 2022, uma coluna nova levou 5h30 para passar por 380 schemas, com erro 500 nas clínicas ainda não migradas (`docs/postmortems/2022-04-12-deploy-travado.md:11`).
- Cada clínica nova exige criar o seu schema (`contexto/atas/2019-04-02-kickoff-tecnico.md:62`).
- O tempo de migration e o estado misto durante o deploy levaram à substituição por [ADR-013](./ADR-013-schema-unico-com-tenant-id.md) (`contexto/atas/2022-05-20-reuniao-tenancy.md:14-17`).

## Evidências

- Commits: `3b304c1` — wip tenancy; `7a4da6a` — schema por clinica: migrations da clinica separadas e search_path no middleware; `797ec44` — comando tenants:migrate; `47031f4` — comando pra criar clinica nova (tenants:criar)
- Arquivos: `docs/ARQUITETURA.md`
- Rastros: `contexto/atas/2019-04-02-kickoff-tecnico.md:55` (orientação jurídica), `:57` (decisão), `:59-60` (alternativa descartada)
