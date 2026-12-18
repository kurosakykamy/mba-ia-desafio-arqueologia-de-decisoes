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

Isolar os dados de cada clínica em um schema Postgres próprio (`clinica_<slug>`), com o schema `public` guardando apenas o que é comum a todas as clínicas.

## Consequências

### Positivas

- Isolamento físico forte dos dados sensíveis de cada clínica, atendendo à orientação jurídica.
- Um filtro esquecido numa consulta não tem como mostrar paciente de outra clínica, porque a outra clínica está em outro schema.

### Negativas

- As migrations das tabelas de clínica precisam rodar em todos os schemas (`php artisan tenants:migrate`), e esse tempo cresce com o número de clínicas. Esse crescimento foi o gatilho do incidente registrado em `docs/postmortems/2022-04-12-deploy-travado.md`, em que a migration de uma coluna nova levou 5h30 para passar por 380 schemas, com clínicas recebendo erro 500 enquanto seu schema não era migrado.
- Criar uma clínica nova exige criar um schema (`php artisan tenants:criar`), um passo operacional a mais que um simples registro em tabela.
- Esses dois problemas levaram à substituição desta decisão por [ADR-013](./ADR-013-schema-unico-com-tenant-id.md).

## Evidências

- Commits: `3b304c1` — wip tenancy; `7a4da6a` — schema por clinica: migrations da clinica separadas e search_path no middleware; `797ec44` — comando tenants:migrate; `47031f4` — comando pra criar clinica nova (tenants:criar)
- Arquivos: `docs/ARQUITETURA.md`
- Rastros: `contexto/atas/2019-04-02-kickoff-tecnico.md:55` (orientação jurídica), `:57` (decisão), `:59-60` (alternativa descartada)
