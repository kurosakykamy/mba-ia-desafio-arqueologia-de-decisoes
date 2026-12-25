# ADR-006: Abstração `CanalLembrete` para múltiplos canais de lembrete

- **Status:** Accepted
- **Data:** 2020-03-10
- **Decisores:** Rafael Lima

## Contexto e problema

Helena Duarte relatou que conversou com seis clínicas na semana e todas diziam a mesma coisa: paciente não lê e-mail. A Odonto Vila Mariana havia medido faltas subindo para 22% em fevereiro (`contexto/slack/arquitetura.md:46-47`). As clínicas pediam SMS, e muitas pediam WhatsApp (`contexto/slack/arquitetura.md:49`), que Helena pediu para deixar preparado (`:55`). Era preciso decidir como a aplicação enviaria lembretes por mais de um canal sem que o job chamasse o provedor diretamente (`:56`) (ver também [ADR-007](./ADR-007-sms-via-twilio.md)).

## Opções consideradas

- **Job de envio chamando o Twilio diretamente** — descartada: o job não chama o Twilio direto, para que o WhatsApp entre depois como mais uma implementação (`contexto/slack/arquitetura.md:55-57`).
- **Interface `CanalLembrete`** (escolhida) — o SMS é uma implementação, o e-mail outra, e o WhatsApp será mais uma (`contexto/slack/arquitetura.md:56-57`).

## Decisão

Criar uma interface `CanalLembrete` com um método `enviar($paciente, $mensagem)`. O e-mail passa a ser apenas uma implementação dessa interface; o SMS é outra implementação; quando o WhatsApp chegar, será mais uma (`contexto/slack/arquitetura.md:56-57`).

## Consequências

### Positivas

- Quando o WhatsApp foi adicionado em 2023, entrou como mais uma implementação de `CanalLembrete`, com uma cadeia que tenta o WhatsApp e cai para o SMS, e o job de envio quase não precisou ser alterado (`contexto/slack/geral.md:90`).
- Juliana Prado resumiu o resultado prático da decisão: "a interface de 2020 se pagou" (`contexto/slack/geral.md:91`).

### Negativas

- No desenho inicial, um único canal valia para todas as clínicas, configurado no `.env`; a clínica não escolhia (`contexto/slack/arquitetura.md:58-59`).

## Evidências

- Commits: `850b301` — interface de canal pros lembretes
- Arquivos: `app/Lembretes/CanalLembrete.php`
- Rastros: `contexto/slack/arquitetura.md:55-59` (decisão e limite inicial), `contexto/slack/geral.md:90-91` (resultado três anos depois)
