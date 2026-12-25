# ADR-007: SMS via Twilio como canal de lembrete

- **Status:** Accepted
- **Data:** 2020-03-10
- **Decisores:** Rafael Lima, Helena Duarte, Juliana Prado, Marcos Teixeira
- **Relações:** depends on [ADR-006](./ADR-006-abstracao-canal-lembrete.md); amended by [ADR-014](./ADR-014-whatsapp-como-canal-principal.md)

## Contexto e problema

Helena Duarte relatou que, em conversa com seis clínicas, todas relataram que o paciente não lê e-mail; a Odonto Vila Mariana media faltas em 22% em fevereiro (`contexto/slack/arquitetura.md:46-47`). As clínicas pediam SMS e, em menor medida, WhatsApp.

## Opções consideradas

- **Continuar só no e-mail, melhorando texto e horário de envio** — Marcos Teixeira propôs mandar o lembrete 24h antes e de novo 2h antes. Helena Duarte descartou: "acho que não resolve. o paciente não abre o e-mail, não é questão de horário" (`contexto/slack/arquitetura.md:51-52`).
- **WhatsApp oficial** — descartado para este momento por ser "bem burocrático" (`contexto/slack/arquitetura.md:50`), com o registro explícito de que a interface ficaria preparada para adicioná-lo depois (ver [ADR-006](./ADR-006-abstracao-canal-lembrete.md)).
- **SMS via provedor externo (Twilio)** (escolhida) — considerado rápido de implementar; Twilio escolhido por ter API simples e número brasileiro (`contexto/slack/arquitetura.md:53-54`).

## Decisão

Adotar SMS via Twilio como canal de lembrete, implementado como uma das implementações da interface `CanalLembrete` ([ADR-006](./ADR-006-abstracao-canal-lembrete.md)).

## Consequências

### Positivas

- Lembrete passou a chegar por um canal com maior chance de leitura que o e-mail, segundo o diagnóstico de Helena Duarte.

### Negativas

- Custo por mensagem enviada — mais tarde confirmado como o motivo de o SMS perder o papel de canal principal: "o SMS é o 18% do piloto [de WhatsApp]. é caro por mensagem e paciente lê muito menos que whatsapp" (`contexto/slack/geral.md:94`, ver [ADR-014](./ADR-014-whatsapp-como-canal-principal.md)).

## Evidências

- Commits: `8aad430` — canal de sms (twilio); `ecca671` — config dos lembretes no env
- Arquivos: `app/Lembretes/Canais/SmsTwilio.php`, `config/lembretes.php`
- Rastros: `contexto/slack/arquitetura.md:46-54` (discussão e decisão), `contexto/slack/geral.md:94` (avaliação posterior do custo)
