# ADR-009: Autenticação do app com Laravel Sanctum

- **Status:** Accepted
- **Data:** 2021-02-17
- **Decisores:** Rafael Lima, Beatriz Nogueira, Juliana Prado
- **Relações:** depends on [ADR-008](./ADR-008-api-rest-versionada-na-url.md)

## Contexto e problema

Ao definir a API do app do paciente ([ADR-008](./ADR-008-api-rest-versionada-na-url.md)), era preciso escolher o mecanismo de autenticação. Beatriz Nogueira propôs JWT com a biblioteca `tymon/jwt-auth`, que já usava em um emprego anterior (`contexto/slack/arquitetura.md:88`).

## Opções consideradas

- **JWT stateless (`tymon/jwt-auth`)** — Juliana Prado apontou o problema de revogação: "jwt stateless é chato de revogar. paciente perde o celular, clínica bloqueia o paciente, como derruba o token?" (`contexto/slack/arquitetura.md:89`). Beatriz sugeriu blacklist no cache ou token curto com refresh (`:90`); Rafael Lima observou que isso equivaleria a reinventar sessão em cima de JWT (`:91`).
- **Laravel Sanctum** (escolhida) — token opaco guardado no banco; revogar é apagar a linha. Oficial do Laravel, uma dependência de terceiro a menos (`contexto/slack/arquitetura.md:91-92`).

## Decisão

Adotar Sanctum, com um token por dispositivo (`contexto/slack/arquitetura.md:93`).

## Consequências

### Positivas

- Revogação simples: apagar a linha do token no banco, sem necessidade de blacklist ou expiração curta com refresh.
- Uma dependência de terceiro a menos, por ser solução oficial do Laravel.

### Negativas

- O paciente faz login antes de se saber a clínica, e a tabela de tokens ficou no schema da clínica: o app precisou enviar o identificador da clínica no login e no header `X-Clinica`, com o middleware ajustando o schema antes do Sanctum (`contexto/slack/arquitetura.md:94-95`), no desenho de schema por clínica então vigente.

## Evidências

- Commits: `4381c6b` — instala sanctum; `e75f608` — login do paciente por token
- Arquivos: `config/sanctum.php`, `app/Http/Controllers/Api/V1/AuthController.php`
- Rastros: `contexto/slack/arquitetura.md:88-93` (discussão e decisão), `:94-95` (consequência para o login)
