# ADR-007: SMS via Twilio como canal de lembrete

- **Status:** Accepted
- **Data:** 2020-03-10
- **Decisores:** Rafael Lima, Helena Duarte, Juliana Prado, Marcos Teixeira
- **Relações:** depends on [ADR-006](./ADR-006-abstracao-canal-lembrete.md); amended by [ADR-014](./ADR-014-whatsapp-como-canal-principal.md)

## Contexto e problema

Helena Duarte relatou que, em conversa com seis clínicas, todas relataram que o paciente não lê e-mail; a Odonto Vila Mariana media faltas em 22% em fevereiro (`contexto/slack/arquitetura.md:46-47`). As clínicas pediam SMS, e muitas pediam WhatsApp (`contexto/slack/arquitetura.md:49`).

## Opções consideradas

- **Continuar só no e-mail, melhorando texto e horário de envio** — Marcos Teixeira propôs mandar o lembrete 24h antes e de novo 2h antes. Helena Duarte descartou: "acho que não resolve. o paciente não abre o e-mail, não é questão de horário" (`contexto/slack/arquitetura.md:51-52`).
- **WhatsApp oficial** — descartado para este momento por ser "bem burocrático" (`contexto/slack/arquitetura.md:50`), com o registro explícito de que a interface ficaria preparada para adicioná-lo depois (`contexto/slack/arquitetura.md:55`; ver [ADR-006](./ADR-006-abstracao-canal-lembrete.md)).
- **SMS via provedor externo (Twilio)** (escolhida) — considerado rápido de implementar (`contexto/slack/arquitetura.md:50`); Twilio escolhido por ter API simples e número brasileiro (`contexto/slack/arquitetura.md:54`).

## Decisão

Adotar SMS via Twilio como canal de lembrete, implementado como uma das implementações da interface `CanalLembrete` ([ADR-006](./ADR-006-abstracao-canal-lembrete.md)). Em 2020-03-16, o SMS passou a ser o canal padrão no lugar do e-mail (commit `ecca671`).

## Consequências

### Positivas

- O SMS entrou em produção em 2020-03-16, primeiro nas três clínicas parceiras (`contexto/slack/arquitetura.md:65`).

### Negativas

- Cada mensagem é paga (`contexto/slack/arquitetura.md:63-64`), e em 2023 o custo pesou contra o SMS como canal principal: "o SMS é o 18% do piloto. é caro por mensagem e paciente lê muito menos que whatsapp" (`contexto/slack/geral.md:94`, ver [ADR-014](./ADR-014-whatsapp-como-canal-principal.md)).

## Evidências

- Commits: `8aad430` — canal de sms (twilio); `ecca671` — config dos lembretes no env
- Arquivos: `app/Lembretes/Canais/SmsTwilio.php`, `config/lembretes.php`
- Rastros: `contexto/slack/arquitetura.md:46-65` (discussão, decisão e entrada em produção), `contexto/slack/geral.md:94` (avaliação posterior do custo)
