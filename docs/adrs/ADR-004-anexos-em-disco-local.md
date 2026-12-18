# ADR-004: Anexos no disco local do servidor

- **Status:** Superseded
- **Data:** 2019-06-07
- **Decisores:** Juliana Prado
- **Relações:** superseded by [ADR-011](./ADR-011-anexos-no-s3.md)

## Contexto e problema

O MVP precisava permitir que a recepção anexasse exames e documentos a um agendamento, com download restrito a usuários autenticados.

## Opções consideradas

As fontes não registram nenhuma outra opção avaliada para o armazenamento inicial de anexos. `docs/ARQUITETURA.md` descreve o mecanismo implementado, mas não registra por que o disco local foi escolhido em vez de qualquer outra alternativa.

**Needs Input:** nenhuma fonte explica a escolha do disco local nem alternativas consideradas (por exemplo, um serviço de objeto já nesta época); a aplicação rodava em uma única VPS, o que torna o disco local uma escolha operacionalmente óbvia, mas essa justificativa não está escrita em nenhuma fonte.

## Decisão

Os anexos de um agendamento ficam no disco local do servidor, em storage/app/anexos (disco `anexos` em `config/filesystems.php`), separados por agendamento. O download passa pelo Laravel, que confere o login antes de entregar o arquivo (`docs/ARQUITETURA.md:53-55`).

## Consequências

### Positivas

- Simples de implementar, sem dependência externa — adequado a uma aplicação rodando em uma única VPS.

### Negativas

- Não escala para múltiplas instâncias da aplicação: quando uma segunda instância foi testada em 2021, um anexo enviado por uma instância passou a dar 404 ao ser baixado por outra, porque o arquivo só existia no disco local de quem recebeu o upload (`contexto/slack/arquitetura.md:114-117`). Esse problema motivou a substituição por [ADR-011](./ADR-011-anexos-no-s3.md).

## Evidências

- Commits: `33e9bfb` — upload de anexos no agendamento
- Arquivos: `docs/ARQUITETURA.md`
- Rastros: `docs/ARQUITETURA.md:53-55` (mecanismo, sem justificativa de escolha), `contexto/slack/arquitetura.md:114-117` (sintoma que motivou a substituição)
