# ADR-015: Remoção do canal de e-mail dos lembretes

- **Status:** Accepted
- **Data:** 2023-12-05
- **Decisores:** Juliana Prado (autora do commit; nenhuma outra pessoa é citada em relação a esta decisão)
- **Relações:** supersedes [ADR-003](./ADR-003-lembrete-por-email-sincrono.md)

## Contexto e problema

O e-mail foi o canal original dos lembretes ([ADR-003](./ADR-003-lembrete-por-email-sincrono.md)). Em 2020-03-16, o SMS passou a ser o canal padrão, e o e-mail continuou selecionável pela variável `LEMBRETES_CANAL` (commit `ecca671`). Em 2023-09-12, o WhatsApp virou o canal principal, com o SMS de fallback (`contexto/slack/geral.md:85`, ver [ADR-014](./ADR-014-whatsapp-como-canal-principal.md)), e a configuração passou a listar apenas os dois (commit `16d93d2`). A classe do canal de e-mail ficou no código sem nenhuma referência.

## Opções consideradas

Nenhuma fonte (ata, e-mail, Slack) registra uma discussão sobre remover o canal de e-mail; há apenas o commit que executa a remoção.

**Needs Input:** falta saber por que o canal foi removido e se manter o e-mail como opção chegou a ser avaliado.

## Decisão

Remover o canal de e-mail do código: o commit `5b4aca3` apaga `app/Lembretes/Canais/EmailCanal.php`.

## Consequências

### Positivas

- O código deixa de carregar uma implementação de canal sem uso (commit `5b4aca3`).

**Needs Input:** falta saber que benefício se esperava da remoção.

### Negativas

**Needs Input:** nenhuma fonte registra consequência negativa; falta saber se houve alguma.

## Evidências

- Commits: `ecca671` — SMS vira o canal padrão; `16d93d2` — whatsapp como canal principal com fallback para sms; `5b4aca3` — remove canal de e-mail dos lembretes; `9ca4b39` — remove mailhog do compose (limpeza do ambiente de desenvolvimento)
- Arquivos: `app/Lembretes/Canais/EmailCanal.php`, `config/lembretes.php`
- Rastros: `contexto/slack/geral.md:85-86` (WhatsApp principal e SMS de fallback; o e-mail não é citado)
