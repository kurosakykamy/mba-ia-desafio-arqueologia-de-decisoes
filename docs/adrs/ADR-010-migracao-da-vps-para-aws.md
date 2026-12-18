# ADR-010: Saída da VPS única para a AWS

- **Status:** Accepted
- **Data:** 2021-06-07
- **Decisores:** Rafael Lima (único nome que aparece nas fontes; nenhuma outra pessoa é citada na decisão ou na execução da migração)

## Contexto e problema

Até este ponto, a Horalis rodava em uma única VPS: nginx, PHP-FPM, Postgres e o cron no mesmo servidor (`docs/ARQUITETURA.md` §Infraestrutura). Em 2021-06-07, Rafael Lima anuncia no canal `#arquitetura` que "a migração da VPS pra AWS terminou na sexta. RDS, ElastiCache, aplicação e worker rodando lá. a VPS desliga dia 30" (`contexto/slack/arquitetura.md:105`) — no mesmo dia em que também anuncia a chegada de Thiago Fonseca para cuidar de infraestrutura (`contexto/slack/arquitetura.md:103`).

## Opções consideradas

As fontes não registram nenhuma discussão prévia sobre essa migração — apenas o anúncio de que ela já havia terminado.

**Needs Input:** as fontes não registram o motivo da saída da VPS nem as alternativas avaliadas; a discussão provavelmente ocorreu em call ou DM, dos canais de comunicação que o `contexto/LEIA-ME.md` avisa que se perderam (`contexto/LEIA-ME.md:13`).

## Decisão

Migrar a infraestrutura da VPS única para a AWS: banco de dados em RDS (Postgres gerenciado), Redis em ElastiCache, aplicação e worker rodando em contêineres na AWS.

## Consequências

### Positivas

- Infraestrutura gerenciada (RDS, ElastiCache) reduz a carga operacional de administrar banco e cache manualmente.
- Abriu caminho para rodar múltiplas instâncias da aplicação atrás de um balanceador, o que de fato ocorreu logo em seguida.

### Negativas

- A introdução de múltiplas instâncias expôs, por teste direto em produção, duas falhas de design que dependiam de estado local do servidor (sessão em arquivo e anexos em disco) — problemas só descobertos quando uma segunda instância foi de fato testada (ver [ADR-011](./ADR-011-anexos-no-s3.md)).

## Evidências

- Commits: `69b2887` — chore: configuração para rodar atrás do load balancer; `cad4e26` — chore: remove script de deploy da vps; `d93c79b` — feat(infra): scheduler em contêiner próprio
- Arquivos: `docker-compose.yml`
- Rastros: `contexto/slack/arquitetura.md:103` (contexto: chegada do Thiago), `:105` (anúncio da conclusão), `contexto/LEIA-ME.md:13` (aviso de que decisões aparecem só depois de tomadas)
