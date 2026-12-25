# ADR-008: API REST versionada na URL (`/api/v1`), dentro do monólito

- **Status:** Accepted
- **Data:** 2021-02-17
- **Decisores:** Rafael Lima, Beatriz Nogueira, Marcos Teixeira
- **Relações:** relates to [ADR-001](./ADR-001-monolito-laravel-com-blade.md)

## Contexto e problema

Rafael Lima e Beatriz Nogueira fecharam o escopo da primeira versão do app do paciente: ver horários livres, marcar, ver os agendamentos e cancelar (`contexto/slack/arquitetura.md:80`). Beatriz perguntou se precisaria de uma API, já que tudo até então era Blade; Rafael confirmou que a API moraria no mesmo monólito, em `routes/api.php` (`contexto/slack/arquitetura.md:81-82`). Era preciso decidir como versionar essa API, considerando que um app de loja não pode ser forçado a atualizar: pacientes poderiam ficar meses com uma versão antiga instalada, então a API não poderia quebrar contrato livremente (`contexto/slack/arquitetura.md:83-84`).

## Opções consideradas

- **Versão informada no header HTTP** — Marcos Teixeira perguntou se não seria "mais correto". Beatriz respondeu que até seria, mas a versão na URL é mais fácil de enxergar no log e de rotear, e no app é só a base URL que muda (`contexto/slack/arquitetura.md:85-86`).
- **Versão na URL (`/api/v1`)** (escolhida) — "vai de URL. simples"; se a API mudar muito, cria-se `/api/v2` e a `/api/v1` continua viva até os clientes atualizarem (`contexto/slack/arquitetura.md:83-84`, `:87`).
- **API GraphQL** — registrada em 2019 como próximo passo para o app do paciente (`docs/ARQUITETURA.md:69`).

**Needs Input:** falta saber se GraphQL foi reavaliada em 2021 e por que foi abandonada; a conversa de 2021 já parte de REST (`contexto/slack/arquitetura.md:83`).

## Decisão

Construir a API como REST, versionada na URL (`/api/v1`), dentro do próprio monólito Laravel, em `routes/api.php`.

## Consequências

### Positivas

- A versão na URL é fácil de enxergar no log e de rotear (`contexto/slack/arquitetura.md:86`).
- A compatibilidade se sustentou na prática: em 2023, com uma nova versão do app, "o app 3.0 continua usando `/api/v1`, não precisou de v2" (`contexto/slack/arquitetura.md:157`).

### Negativas

- O contrato da v1 não pode ser quebrado, e uma mudança grande obriga a manter a v1 no ar ao lado da v2 (`contexto/slack/arquitetura.md:83-84`).

## Evidências

- Commits: `4381c6b` — instala sanctum; `c1f87bc` — horários livres do profissional; `5d1b376` — agendamentos do paciente
- Arquivos: `routes/api.php`
- Rastros: `contexto/slack/arquitetura.md:80-87` (decisão), `:157` (confirmação em 2023 de que a v2 não foi necessária); `docs/ARQUITETURA.md:69` (GraphQL planejada em 2019)
