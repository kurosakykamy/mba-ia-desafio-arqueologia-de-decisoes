# ADR-005: Lembretes em fila assíncrona no Redis com worker dedicado

- **Status:** Accepted
- **Data:** 2020-02-12
- **Decisores:** Rafael Lima, Juliana Prado, Marcos Teixeira
- **Relações:** amends [ADR-003](./ADR-003-lembrete-por-email-sincrono.md)

## Contexto e problema

Em 2020-02-11, a Clínica Movimento reclamou de pacientes recebendo o lembrete duas ou três vezes. Marcos Teixeira investigou: o comando `lembretes:enviar` havia levado 14 minutos para rodar no dia anterior às 18h; como o cron chama o comando a cada 10 minutos, a execução seguinte começava antes da anterior terminar, e as duas pegavam os mesmos agendamentos (`contexto/slack/arquitetura.md:13-14`). Juliana Prado apontou a causa de fundo: "quando eu escrevi isso eram 3 clínicas e rodava em 20 segundos"; o envio era síncrono, uma conexão SMTP por e-mail, e o SMTP da VPS ficava lento à tarde (`contexto/slack/arquitetura.md:15-16`).

## Opções consideradas

- **`withoutOverlapping` como paliativo** — Rafael Lima propôs; Juliana apontou que resolveria a duplicação, mas a execução seguinte simplesmente pularia e os lembretes atrasariam — não resolve o tempo (`contexto/slack/arquitetura.md:17-18`).
- **Fila com driver `database`** — Marcos levantou por ser o mais fácil, sem subir nada novo. Rafael descartou: o worker ficaria fazendo polling e lock na tabela `jobs` o tempo todo, pesando no Postgres, que já ficava apertado na VPS à tarde; havia ainda a dúvida de em qual schema a tabela ficaria (`contexto/slack/arquitetura.md:24-26`).
- **SQS** — Juliana considerou interessante, mas a empresa não estava na AWS; Rafael recusou abrir conta na AWS só para ter fila, com a ressalva de que a decisão seria revista se um dia migrassem para lá (`contexto/slack/arquitetura.md:27-28`).
- **Redis + worker dedicado** (escolhida) — considerada leve por Juliana (`contexto/slack/arquitetura.md:29-30`).

## Decisão

Mover o envio de lembretes para uma fila assíncrona no Redis, com um worker dedicado. O comando vira `lembretes:enfileirar`: apenas seleciona o que precisa sair e despacha um job por lembrete (`EnviarLembreteAgendamento`, na fila `notificacoes`, separada da `default` porque haveria outras coisas nela). Um lock no cache por agendamento evita despachar o mesmo lembrete duas vezes se o worker atrasar (`contexto/slack/arquitetura.md:31-35`).

## Consequências

### Positivas

- O tempo do `enfileirar` caiu para 3 segundos, contra os 14 minutos do comando anterior (`contexto/slack/arquitetura.md:43`).
- Nenhuma reclamação de lembrete duplicado desde a entrada em produção (`contexto/slack/arquitetura.md:44`).

### Negativas

- Em 2024, com o provedor de SMS instável, o worker (timeout menor que o do job) matava o job antes do fim, ele voltava para a fila e às vezes o SMS já tinha saído, gerando lembretes presos e repetidos; corrigido com ajuste de timeout e tentativas (`contexto/slack/arquitetura.md:162-165`).

## Evidências

- Commits: `e4cf1d5` — redis e worker no docker-compose; `2fb26b9` — job de envio do lembrete; `d79772d` — lembretes:enviar vira lembretes:enfileirar; `6252025` — tabela de failed jobs; `8142e75` — evita lembrete duplicado na fila
- Arquivos: `app/Jobs/EnviarLembreteAgendamento.php`, `app/Console/Commands/EnfileirarLembretes.php`
- Rastros: `contexto/slack/arquitetura.md:12-35` (discussão completa), `:43-44` (resultado), `:162-165` (incidente de 2024)
