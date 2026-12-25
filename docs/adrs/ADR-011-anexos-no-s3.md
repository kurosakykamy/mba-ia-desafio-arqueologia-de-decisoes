# ADR-011: Anexos no S3 com URL pré-assinada

- **Status:** Accepted
- **Data:** 2021-08-10
- **Decisores:** Rafael Lima, Thiago Fonseca, Juliana Prado, Marcos Teixeira
- **Relações:** supersedes [ADR-004](./ADR-004-anexos-em-disco-local.md); depends on [ADR-010](./ADR-010-migracao-da-vps-para-aws.md)

## Contexto e problema

Em 2021-08-10, Thiago Fonseca informa que subiu na véspera uma segunda instância da aplicação atrás do balanceador (`contexto/slack/arquitetura.md:113`). No mesmo dia, Helena Duarte repassou uma reclamação da Clínica Movimento: "o anexo sumiu" — um exame enviado pela recepção de manhã dava 404 ao ser aberto (`contexto/slack/arquitetura.md:114`). Marcos Teixeira conseguiu reproduzir o problema de forma intermitente (`:115`). Juliana Prado diagnosticou: o anexo ia para storage/app/anexos, disco local do servidor; o upload caía numa instância e o download, em outra (`:116`). O mesmo tipo de problema explicava outra reclamação do dia — usuários sendo deslogados do nada — porque a sessão também ficava em arquivo local (`:117-118`). Como paliativo imediato, a segunda instância foi removida, voltando a rodar uma só até a correção (`:119-120`).

## Opções consideradas

**Needs Input:** falta saber se outras formas de armazenamento compartilhado foram avaliadas; as fontes vão direto ao S3 (`contexto/slack/arquitetura.md:121`).

## Decisão

Mover os anexos para o S3, com download por URL pré-assinada (`temporaryUrl`) de validade curta; o arquivo nunca fica público (`contexto/slack/arquitetura.md:121`). No mesmo movimento, a sessão passou a usar o Redis (ElastiCache), eliminando a segunda causa do mesmo incidente (`:122`). O bucket foi criado com bloqueio de acesso público e criptografia, com uma role restrita a `put`/`get` (`:123`, `:127`), e um comando migrou os anexos já existentes do disco local para o S3 (`:128`).

## Consequências

### Positivas

- Resolveu o 404 intermitente: testado alternando instâncias, upload e download funcionaram em ambas (`contexto/slack/arquitetura.md:132`).
- Permitiu reativar as duas instâncias atrás do balanceador (`:131`).

### Negativas

- Exigiu migrar cerca de 41 mil arquivos do disco local para o S3 antes de poder apagar o armazenamento antigo (`contexto/slack/arquitetura.md:131`).

## Evidências

- Commits: `72295a3` — disco s3 e serviço s3 local no compose; `1eec607` — anexos no s3 com url temporária; `220dd2e` — comando para migrar anexos locais para o s3; `4e96d46` — sessões no redis
- Arquivos: `app/Anexos/ArmazenamentoAnexos.php`, `config/session.php`
- Rastros: `contexto/slack/arquitetura.md:113-132` (incidente, decisão e execução completos)
