# ADR-016: Remoção do canal de e-mail dos lembretes

- **Status:** Accepted
- **Data:** 2023-12-05
- **Decisores:** Juliana Prado (autora do commit; nenhuma outra pessoa é citada em relação a esta decisão)
- **Relações:** supersedes [ADR-003](./ADR-003-lembrete-por-email-sincrono.md)

## Contexto e problema

Desde [ADR-015](./ADR-015-whatsapp-como-canal-principal.md), o WhatsApp era o canal principal de lembretes, com SMS como fallback. O e-mail, canal original desde [ADR-003](./ADR-003-lembrete-por-email-sincrono.md), permanecia configurado em paralelo.

## Opções consideradas

Nenhuma fonte (ata, e-mail, Slack) registra uma discussão sobre remover o canal de e-mail — apenas o commit que executa a remoção.

**Needs Input:** nenhuma fonte explica o porquê desta remoção. A hipótese óbvia — que WhatsApp e SMS já cobriam a necessidade de notificação, tornando o e-mail redundante — é plausível à luz dos números do piloto registrados em [ADR-015](./ADR-015-whatsapp-como-canal-principal.md), mas essa justificativa não está escrita em nenhuma fonte disponível, e por isso não é registrada aqui como motivo.

## Decisão

Remover o canal de e-mail da configuração de lembretes (`contexto/` não traz discussão; decisão registrada apenas pelo commit `5b4aca3`).

## Consequências

### Positivas

- Simplifica a configuração de canais de lembrete, mantendo apenas WhatsApp (principal) e SMS (fallback).

### Negativas

- Nenhuma consequência negativa está registrada nas fontes.

## Evidências

- Commits: `5b4aca3` — remove canal de e-mail dos lembretes; `9ca4b39` — remove mailhog do compose
- Arquivos: `config/lembretes.php`
