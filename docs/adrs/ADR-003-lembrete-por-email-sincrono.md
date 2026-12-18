# ADR-003: Lembrete de consulta por e-mail, síncrono, via cron

- **Status:** Superseded
- **Data:** 2019-06-04
- **Decisores:** Juliana Prado, Rafael Lima
- **Relações:** superseded by [ADR-016](./ADR-016-remocao-do-canal-de-email.md); amended by [ADR-005](./ADR-005-fila-redis-para-lembretes.md)

## Contexto e problema

O escopo do MVP incluía lembrete do atendimento para o paciente por e-mail (`contexto/atas/2019-04-02-kickoff-tecnico.md:25`), com até 24 horas de antecedência (`docs/ARQUITETURA.md:49`). No lançamento, a Horalis atendia três clínicas parceiras, com baixo volume de agendamentos.

## Opções consideradas

As fontes não registram alternativas avaliadas para a forma de envio (por exemplo, um desenho assíncrono desde o início). O Slack só registra o anúncio de que o lembrete ficou pronto, no formato em que foi construído.

**Needs Input:** não há rastro de uma discussão prévia sobre enviar de forma síncrona ou assíncrona; é plausível que o volume baixo (3 clínicas) tenha tornado a pergunta irrelevante na época, mas essa suposição não está em nenhuma fonte.

## Decisão

Um comando agendado no cron, rodando a cada 10 minutos, percorre os agendamentos das próximas 24 horas que ainda não tiveram lembrete enviado e envia o e-mail de forma síncrona, pelo SMTP configurado: "por enquanto síncrono mesmo, são 3 clínicas" (`contexto/slack/arquitetura.md:7-8`).

## Consequências

### Positivas

- Simples de implementar e suficiente para o volume do MVP (3 clínicas).

### Negativas

- Não escala: por volta de 2020, com mais clínicas, o tempo de execução do comando passou a ultrapassar o intervalo de 10 minutos entre execuções do cron, causando lembretes duplicados e atrasados — o problema que motiva [ADR-005](./ADR-005-fila-redis-para-lembretes.md).
- O canal único (e-mail) foi substituído por completo em [ADR-016](./ADR-016-remocao-do-canal-de-email.md).

## Evidências

- Commits: `2187466` — lembrete de consulta por email
- Arquivos: `docs/ARQUITETURA.md`
- Rastros: `contexto/slack/arquitetura.md:7` (lembrete pronto), `:8` (síncrono, 3 clínicas)
