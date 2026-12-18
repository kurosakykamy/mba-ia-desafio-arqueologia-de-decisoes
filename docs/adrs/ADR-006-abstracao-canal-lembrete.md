# ADR-006: Abstração `CanalLembrete` para múltiplos canais de lembrete

- **Status:** Accepted
- **Data:** 2020-03-10
- **Decisores:** Rafael Lima

## Contexto e problema

Helena Duarte relatou que conversou com seis clínicas na semana e todas diziam a mesma coisa: paciente não lê e-mail. A Odonto Vila Mariana havia medido faltas subindo para 22% em fevereiro (`contexto/slack/arquitetura.md:46-47`). As clínicas pediam SMS e, em menor medida, WhatsApp. Era preciso decidir como a aplicação enviaria lembretes por mais de um canal sem acoplar o job de envio a um provedor específico (ver também [ADR-007](./ADR-007-sms-via-twilio.md)).

## Opções consideradas

As fontes não registram uma alternativa explícita a uma camada de abstração — a decisão nasce diretamente da constatação de que mais de um canal seria necessário (SMS de imediato, WhatsApp no futuro).

## Decisão

Criar uma interface `CanalLembrete` com um método `enviar($paciente, $mensagem)`. O e-mail passa a ser apenas uma implementação dessa interface; o SMS é outra implementação; quando o WhatsApp chegar, será mais uma (`contexto/slack/arquitetura.md:56-57`).

## Consequências

### Positivas

- Quando o WhatsApp foi adicionado em 2023, entrou como mais uma implementação de `CanalLembrete`, com uma cadeia que tenta o WhatsApp e cai para o SMS, e o job de envio quase não precisou ser alterado (`contexto/slack/geral.md:90`).
- Juliana Prado resumiu o resultado prático da decisão: "a interface de 2020 se pagou" (`contexto/slack/geral.md:91`).

### Negativas

- Nenhuma consequência negativa está registrada nas fontes.

## Evidências

- Commits: `850b301` — interface de canal pros lembretes
- Arquivos: `app/Lembretes/CanalLembrete.php`
- Rastros: `contexto/slack/arquitetura.md:56-57` (decisão), `contexto/slack/geral.md:90-91` (resultado três anos depois)
