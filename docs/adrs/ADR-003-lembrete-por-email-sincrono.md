# ADR-003: Lembrete de consulta por e-mail, síncrono, via cron

- **Status:** Superseded
- **Data:** 2019-06-04
- **Decisores:** Juliana Prado, Rafael Lima
- **Relações:** superseded by [ADR-015](./ADR-015-remocao-do-canal-de-email.md); amended by [ADR-005](./ADR-005-fila-redis-para-lembretes.md)

## Contexto e problema

O escopo do MVP incluía lembrete do atendimento para o paciente por e-mail (`contexto/atas/2019-04-02-kickoff-tecnico.md:25`), com até 24 horas de antecedência (`docs/ARQUITETURA.md:49`). No lançamento eram três clínicas parceiras (`contexto/slack/arquitetura.md:8`).

## Opções consideradas

As fontes não registram alternativas avaliadas para a forma de envio nem para o canal.

**Needs Input:** o motivo registrado para o envio síncrono é o tamanho da base (`contexto/slack/arquitetura.md:8`). Falta saber que outras formas de envio foram avaliadas e por que o canal foi o e-mail: a ata o lista no escopo sem justificativa (`contexto/atas/2019-04-02-kickoff-tecnico.md:25`).

## Decisão

Um comando agendado no cron, rodando a cada 10 minutos, percorre os agendamentos das próximas 24 horas que ainda não tiveram lembrete enviado e envia o e-mail de forma síncrona, pelo SMTP configurado: "por enquanto síncrono mesmo, são 3 clínicas" (`contexto/slack/arquitetura.md:7-8`; `docs/ARQUITETURA.md:49-51`).

## Consequências

### Positivas

- Atendia o volume inicial: com três clínicas, o comando rodava em 20 segundos (`contexto/slack/arquitetura.md:15`).

### Negativas

- Em 2020, o comando passou a levar 14 minutos, mais que o intervalo de 10 minutos do cron, e pacientes receberam lembretes repetidos (`contexto/slack/arquitetura.md:12-14`), o problema que motiva [ADR-005](./ADR-005-fila-redis-para-lembretes.md).
- O e-mail não era lido: seis clínicas relataram que o paciente não lê e-mail (`contexto/slack/arquitetura.md:46`).

## Evidências

- Commits: `2187466` — lembrete de consulta por email
- Arquivos: `docs/ARQUITETURA.md`
- Rastros: `contexto/slack/arquitetura.md:7` (lembrete pronto), `:8` (síncrono, 3 clínicas), `:12-15` (lentidão e duplicados em 2020), `:46` (paciente não lê e-mail)
