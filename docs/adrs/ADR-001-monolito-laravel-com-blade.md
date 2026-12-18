# ADR-001: Monólito Laravel com Blade, sem front-end separado

- **Status:** Accepted
- **Data:** 2019-04-02
- **Decisores:** Rafael Lima (CTO), Juliana Prado (desenvolvedora)
- **Relações:** relates to [ADR-008](./ADR-008-api-rest-versionada-na-url.md)

## Contexto e problema

No kickoff técnico do projeto, a Horalis tinha um prazo de três meses para colocar o MVP em produção em três clínicas parceiras, com a primeira mensalidade das parceiras começando a contar em julho — prazo descrito como inegociável (`contexto/atas/2019-04-02-kickoff-tecnico.md:28`). O time técnico era formado por duas pessoas: Rafael Lima (CTO) e Juliana Prado (desenvolvedora) (`contexto/atas/2019-04-02-kickoff-tecnico.md:7`). Era preciso decidir a stack e a forma de construir o sistema.

## Opções consideradas

- **Monólito em PHP com Laravel, telas renderizadas no servidor em Blade, sem front-end separado** (escolhida) — o time já domina PHP e Laravel e já entregou projetos assim; com três meses de prazo, não há espaço para aprender uma stack nova nem para manter dois projetos (API + front); as telas do MVP são formulários e listagens, sem necessidade de interface muito dinâmica (`contexto/atas/2019-04-02-kickoff-tecnico.md:36-40`).
- **Back-end em Node com uma SPA em React** — descartada porque ninguém do time tinha experiência real com essa combinação e o prazo do MVP não comportava a curva de aprendizado. Rafael Lima registrou que pode fazer sentido rever a decisão no futuro, se houver app ou front mais rico, mas não naquele momento (`contexto/atas/2019-04-02-kickoff-tecnico.md:42-43`).

## Decisão

Construir a Horalis como um monólito em PHP com Laravel, com as telas do painel renderizadas no servidor em Blade, sem front-end separado nem build de JavaScript (`contexto/atas/2019-04-02-kickoff-tecnico.md:34`).

## Consequências

### Positivas

- Permitiu entregar o MVP dentro do prazo de três meses: o projeto iniciou em 2019-04-01 (commit `c5c258b`) e o MVP foi ao ar para as três clínicas parceiras em 2019-07-01 (`contexto/slack/arquitetura.md:9`).
- Um único serviço para construir, testar e implantar, sem coordenar front-end e back-end separados.

### Negativas

- O painel não tem interface dinâmica (SPA); qualquer interação mais rica exige recarregar a página ou JavaScript manual sobre o Blade.
- Quando a aplicação precisou expor dados para um cliente externo (o app do paciente, ver [ADR-008](./ADR-008-api-rest-versionada-na-url.md)), a API foi construída dentro do mesmo monólito em vez de um serviço dedicado — uma consequência direta de não ter havido, em 2019, nenhuma camada de API desacoplada da camada Blade.

## Evidências

- Commits: `c5c258b` — projeto inicial (laravel 5.8); `92b00f0` — remove frontend do skeleton, vamos de blade puro
- Arquivos: `composer.json`, `app/Http/Controllers/AgendaController.php`
- Rastros: `contexto/atas/2019-04-02-kickoff-tecnico.md:34` (decisão), `:36-40` (motivos), `:42-43` (alternativa descartada)
