# ADR-004: Anexos no disco local do servidor

- **Status:** Superseded
- **Data:** 2019-06-07
- **Decisores:** Juliana Prado
- **Relações:** superseded by [ADR-011](./ADR-011-anexos-no-s3.md)

## Contexto e problema

Exames e documentos enviados pela recepção ficam separados por agendamento, e o download confere o login (`docs/ARQUITETURA.md:55`). A ata do kickoff não lista anexos no escopo do MVP (`contexto/atas/2019-04-02-kickoff-tecnico.md:22-26`).

## Opções consideradas

As fontes não registram nenhuma outra opção avaliada para o armazenamento inicial de anexos. `docs/ARQUITETURA.md` descreve o mecanismo implementado, mas não registra por que o disco local foi escolhido em vez de qualquer outra alternativa.

**Needs Input:** nenhuma fonte explica a escolha do disco local nem registra alternativas consideradas.

## Decisão

Os anexos de um agendamento ficam no disco local do servidor, em storage/app/anexos (disco `anexos` em `config/filesystems.php`), separados por agendamento. O download passa pelo Laravel, que confere o login antes de entregar o arquivo (`docs/ARQUITETURA.md:53-55`).

## Consequências

### Positivas

- O download passa pelo Laravel, que confere o login antes de entregar o arquivo (`docs/ARQUITETURA.md:55`).

### Negativas

- Não escala para múltiplas instâncias da aplicação: quando uma segunda instância entrou no ar em 2021, um anexo enviado por uma instância passou a dar 404 ao ser baixado por outra, porque o arquivo só existia no disco local de quem recebeu o upload (`contexto/slack/arquitetura.md:113-116`). Esse problema motivou a substituição por [ADR-011](./ADR-011-anexos-no-s3.md).

## Evidências

- Commits: `33e9bfb` — upload de anexos no agendamento
- Arquivos: `docs/ARQUITETURA.md`
- Rastros: `docs/ARQUITETURA.md:53-55` (mecanismo, sem justificativa de escolha), `contexto/slack/arquitetura.md:114-117` (sintoma que motivou a substituição)
