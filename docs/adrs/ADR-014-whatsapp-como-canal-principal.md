# ADR-014: WhatsApp Cloud API como canal principal, com fallback para SMS

- **Status:** Accepted
- **Data:** 2023-09-12
- **Decisores:** Rafael Lima, Juliana Prado, Beatriz Nogueira, Helena Duarte, Thiago Fonseca
- **Relações:** amends [ADR-007](./ADR-007-sms-via-twilio.md); depends on [ADR-006](./ADR-006-abstracao-canal-lembrete.md)

## Contexto e problema

A Horalis vinha enviando lembretes por SMS desde [ADR-007](./ADR-007-sms-via-twilio.md). Um piloto de WhatsApp em 40 clínicas, em julho e agosto de 2023, mediu as faltas em consultas; Rafael Lima anunciou os números (`contexto/slack/geral.md:87`).

## Opções consideradas

- **Continuar só no SMS** — questionada por Thiago Fonseca ("por que não ficamos só no SMS, já que funcionava?"). Rafael respondeu que o SMS era "o 18% do piloto" — isto é, os 18% de faltas eram o resultado com SMS — além de ser caro por mensagem e menos lido que o WhatsApp (`contexto/slack/geral.md:93-94`).
- **WhatsApp via um Business Solution Provider (BSP)** — Thiago Fonseca perguntou por que não passar por um BSP em vez da Cloud API da Meta diretamente, por ser "o caminho mais comum". Juliana Prado explicou que dois BSPs foram avaliados e descartados: cobram por mensagem em cima do que a Meta já cobra, e seriam mais um intermediário guardando dado de paciente (`contexto/slack/geral.md:95-96`).
- **Cloud API da Meta diretamente** (escolhida) — ficou simples: template aprovado no gerenciador da Meta e uma chamada HTTP por lembrete (`contexto/slack/geral.md:97`).

## Decisão

Tornar o WhatsApp, via Cloud API da Meta, o canal principal dos lembretes em todas as clínicas, com o SMS como fallback. O WhatsApp só é usado para o paciente com `aceita_whatsapp` marcado no cadastro; sem esse aceite, ou se a mensagem falhar, o SMS sai como antes (`contexto/slack/geral.md:85-86`). A implementação entrou como mais uma implementação de `CanalLembrete` ([ADR-006](./ADR-006-abstracao-canal-lembrete.md)), com uma cadeia que tenta o WhatsApp e cai para o SMS, quase sem alterar o job de envio (`contexto/slack/geral.md:90`).

## Consequências

### Positivas

- No piloto (40 clínicas, julho e agosto de 2023), as faltas caíram de 18% para 11% (`contexto/slack/geral.md:87`).
- A interface `CanalLembrete`, criada em 2020, absorveu o novo canal sem exigir mudanças relevantes no job de envio (`contexto/slack/geral.md:90`).

### Negativas

- O WhatsApp só alcança quem deu o aceite, que no lançamento era marcado apenas no cadastro do painel; no app ficou para a versão seguinte (`contexto/slack/geral.md:86`, `:92`).

## Evidências

- Commits: `174d1ba` — canal de whatsapp pela cloud api; `e1dc55f` — opt-in de whatsapp no cadastro do paciente; `16d93d2` — whatsapp como canal principal com fallback para sms
- Arquivos: `app/Lembretes/Canais/WhatsAppCloud.php`, `app/Lembretes/CanalComFallback.php`
- Rastros: `contexto/slack/geral.md:85-98` (anúncio, números do piloto e decisão completa)
