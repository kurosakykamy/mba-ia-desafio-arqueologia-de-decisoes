# ADR-010: Saída da VPS única para a AWS

- **Status:** Accepted
- **Data:** 2021-06-07
- **Decisores:** Rafael Lima (anuncia a migração concluída; as fontes não dizem quem a decidiu. Thiago Fonseca é autor de `cad4e26` e `d93c79b`)

## Contexto e problema

Até este ponto, a Horalis rodava em uma única VPS: nginx, PHP-FPM, Postgres e o cron no mesmo servidor (`docs/ARQUITETURA.md` §Infraestrutura). Em 2021-06-07, Rafael Lima anuncia no canal `#arquitetura` que "a migração da VPS pra AWS terminou na sexta. RDS, ElastiCache, aplicação e worker rodando lá. a VPS desliga dia 30" (`contexto/slack/arquitetura.md:105`) — no mesmo dia em que também anuncia a chegada de Thiago Fonseca para cuidar de infraestrutura (`contexto/slack/arquitetura.md:103`).

## Opções consideradas

As fontes não registram nenhuma discussão prévia sobre essa migração — apenas o anúncio de que ela já havia terminado.

**Needs Input:** as fontes não registram o motivo da saída da VPS nem as alternativas avaliadas; a discussão pode ter ocorrido em call ou DM, que o `contexto/LEIA-ME.md` avisa não estarem no material (`contexto/LEIA-ME.md:13`).

## Decisão

Migrar a infraestrutura da VPS única para a AWS: banco de dados em RDS (Postgres gerenciado), Redis em ElastiCache, aplicação e worker rodando na AWS (`contexto/slack/arquitetura.md:105`).

## Consequências

### Positivas

- Permitiu rodar uma segunda instância da aplicação atrás de um balanceador, cerca de dois meses depois (`contexto/slack/arquitetura.md:113`).

### Negativas

- A introdução de múltiplas instâncias expôs em produção duas falhas de design que dependiam de estado local do servidor (sessão em arquivo e anexos em disco) — problemas só descobertos quando a segunda instância entrou no ar (ver [ADR-011](./ADR-011-anexos-no-s3.md)).

## Evidências

- Commits: `69b2887` — chore: configuração para rodar atrás do load balancer; `cad4e26` — chore: remove script de deploy da vps; `d93c79b` — feat(infra): scheduler em contêiner próprio
- Arquivos: `docker-compose.yml`
- Rastros: `contexto/slack/arquitetura.md:103` (contexto: chegada do Thiago), `:105` (anúncio da conclusão), `contexto/LEIA-ME.md:13` (aviso de que decisões aparecem só depois de tomadas)
