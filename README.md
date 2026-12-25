# Arqueologia de Decisões — Horalis

Este fork reconstrói, a partir do código, do histórico do git e dos rastros incompletos em `contexto/` e `docs/`, as decisões arquiteturais da Horalis entre 2019 e 2025 e o retrato da arquitetura de hoje. A última decisão que virou ADR é de 2023-12-05; os candidatos de 2024 e 2025 (ajuste de parâmetros de job, extração de um serviço de disponibilidade) foram avaliados e descartados pela regra dos 3 Es — ver a lista de descartados em `docs/adrs/README.md`. O enunciado original deste desafio está no [repositório base](https://github.com/devfullcycle/mba-ia-desafio-arqueologia-de-decisoes) e, neste fork, no commit [`683762f`](../../blob/683762ff17c93179b597bb06c703a80d82d82d06/README.md), onde ainda era o `README.md` da raiz.

## Ferramentas de IA e o papel de cada uma

- **Claude Code** fez a investigação e escreveu a entrega. O **Claude Opus 5** fez a análise inicial e o plano de ação; o **Claude Sonnet 5** executou as tarefas (mapa de evidências, ADRs, índice, HLD, C4 e este README); um subagente **Opus 5** fez a revisão final do branch inteiro, sem o contexto de quem escreveu.
- **Context7** (MCP) forneceu a documentação da biblioteca C4-PlantUML (`/plantuml-stdlib/c4-plantuml`) antes da escrita de cada nível do C4, para a assinatura de macros como `Container`, `Component` e `Rel`. Uma consulta incompleta ao Context7 é também a origem do erro 2 abaixo — vale como alerta de que até uma consulta à documentação real pode ser interpretada longe demais.
- **PlantUML 1.2026.10 (jar oficial) + JDK 17**, rodando localmente, compilaram os três diagramas C4 com o mesmo `-checkonly` que o avaliador roda.
- **`mermaid-cli`** renderizou localmente os dois blocos Mermaid do índice, e o **Playwright** abriu o índice publicado no GitHub para confirmar a renderização.
- **O que eu fiz:** escrevi os pedidos, escolhi a forma de execução (na própria sessão, com uma revisão independente no fim), mantive o plano de trabalho fora do git, autorizei a publicação, conferi o resultado e trouxe de volta o comentário do professor, aprovando os ajustes. A escolha das decisões e dos descartes, a redação, a conferência das citações e o script de verificação (`verificar-evidencias.ps1`) foram feitos pela IA.

## Como organizei o trabalho

Os passos abaixo foram executados pela IA, a partir do plano que pedi, nesta ordem e cada um só começando depois que o anterior passava na sua verificação:

1. **Diários primeiro.** Antes de tocar em qualquer fonte, foram criados `docs/adrs/_trabalho/erros-da-ia.md` e `prompts.md`, para registrar erros e prompts durante o trabalho. A regra não foi cumprida por inteiro: parte das entradas só foi escrita depois, e está indicada como tal.
2. **Rastros antes do código.** Leitura completa dos oito arquivos de rastro (`contexto/`, o `docs/ARQUITETURA.md` e o postmortem) antes do código do estado atual.
3. **Mapa de evidências antes das ADRs.** Construção de `docs/adrs/_trabalho/mapa-de-evidencias.md`: uma linha por decisão candidata, com commit, arquivo e rastro citado por `arquivo:linha`, e um script (`verificar-evidencias.ps1`) que confere cada hash e cada caminho contra o git — as mesmas checagens do critério de aceite. Só depois desse mapa passar com `FALHAS: 0` é que começou a escrita da prosa.
4. **Triagem pelos 3 Es antes de escrever qualquer ADR.** Cada candidato passou por estrutural/evidente/estável; a numeração `ADR-001`–`ADR-016` foi congelada e a matriz de relações (`supersedes`, `amends`, `depends on`), montada antes do primeiro arquivo. Depois da correção do professor, a ADR do teste de Meilisearch saiu e a numeração passou a `ADR-001`–`ADR-015`.
5. **As ADRs, em lotes de 4**, cada lote verificado (evidências + formato) e commitado antes do próximo. Foram escritas 16; hoje são 15.
6. **Índice** (`docs/adrs/README.md`), construído lendo os metadados dos arquivos reais — nunca da memória do que se achava ter escrito.
7. **Toolchain do PlantUML validada cedo** (Tarefa 3 do plano de execução), antes de qualquer HLD ou C4, porque o enunciado avisa que deixar a compilação para o fim trava a entrega.
8. **HLD antes do C4.** O HLD exigiu ler o código do HEAD inteiro (rotas, middlewares, models, config, migrations); o inventário resultante (`estado-atual.md`) virou a fonte única dos três diagramas C4, substituindo o FDD que o gerador do plugin esperaria e que este repositório não tem.
9. **Este README por último**, alimentado pelos dois diários.
10. **Correção do professor:** remoção da ADR do teste de Meilisearch, renumeração, inclusão do tema nos descartados e nova verificação.

## Prompts que escrevi ou adaptei

O registro completo está em `docs/adrs/_trabalho/prompts.md`.

**Pedido inicial** (escrito por mim; o caminho local do arquivo foi abreviado):

```
este repositório contém um desafio técnico a ser entregue. Leia atentamente o
arquivo README.md, que descreve o contexto do projeto (o SaaS Horalis) e os
requisitos/instruções formais do desafio de "Arqueologia de Decisões". Em
seguida, analise a estrutura e o conteúdo do código-fonte do repositório
(incluindo histórico do git, documento de arquitetura e demais artefatos
mencionados no README) para entender o estado atual do projeto. Com base nessa
análise, crie um plano de ação detalhado e sequencial para realizar todas as
entregas exigidas pelo desafio, especificando as etapas, os artefatos a serem
produzidos e os critérios de conclusão de cada entrega.
```

**Ajuste pedido pelo professor** (escrito por mim, seguido do comentário recebido):

```
tivemos um retorno do professor sobre essa tarefa analise o comentario e crie
uma plano par fazermos os ajustes
```

Dois prompts de trabalho, redigidos pela IA e registrados depois das tarefas a que se referem.

**Extração de decisões a partir do `git log` + rastros** (reconstrução da instrução que guiou o mapa de evidências):

```
Para cada decisão arquitetural candidata encontrada no histórico do git e nos
rastros de contexto/ e docs/: registre a data da decisão, os commits-âncora
(hash + mensagem), o(s) caminho(s) de arquivo afetados, e o rastro do porquê
citado como "arquivo:linha" exata, nunca um resumo sem referência. Se nenhuma
fonte explicar o motivo ou as alternativas, marque como lacuna explícita em
vez de inferir um motivo plausível. Sempre que duas fontes divergirem sobre o
motivo de uma mesma decisão, registre as duas versões antes de escolher uma.
```

**Auditoria semântica de uma ADR pronta**, rodada nas 15 ADRs na rodada de correção (resultado no erro 5):

```
Releia o ADR-013 (schema único com tenant_id) frase por frase. Para cada
afirmação de motivo, alternativa descartada ou consequência: aponte a citação
exata (arquivo:linha) que a sustenta. Se não houver uma citação que sustente
literalmente a frase, sinalize como risco de paráfrase não verificada em vez
de aceitar a frase como está.
```

## Erros concretos da IA que foram pegos

Quem pegou: o erro 1, o script de verificação; o 2, o revisor independente; o 3, a releitura final; o 4, o professor; o 5, a auditoria frase a frase. A primeira pessoa nos relatos 1 a 3 é da IA, que os redigiu.

**1. Citação de evidência que não existe no git.** Ao escrever a `ADR-004` (anexos em disco local), citei `storage/app/anexos` entre crases como se fosse um caminho versionado no repositório. O script `verificar-evidencias.ps1` acusou `FALHA path storage/app/anexos (sem historico em main)`; `git log main --oneline -- storage/app/anexos` de fato volta vazio, porque é um diretório de runtime excluído do versionamento pelo próprio `storage/app/.gitignore`. Corrigi removendo as crases do caminho no corpo da ADR — deixou de ser lido como citação de evidência — e mantive como evidência real apenas `docs/ARQUITETURA.md:53-55`, que descreve o mesmo mecanismo e está de fato versionado.

**2. Uma afirmação de "erro corrigido" que era, ela mesma, falsa.** Ao escrever `docs/c4/horalis-c1.puml`, usei o macro `LAYOUT_WITH_LEGEND()` para a legenda e registrei no diário que isso corrigia um erro — ter tentado antes `SHOW_LEGEND()`, um nome que eu teria inventado e que "não existe" na biblioteca. Essa afirmação nunca foi testada: consultei o Context7 sobre `LAYOUT_WITH_LEGEND()`, encontrei a documentação dele, e concluí — sem perguntar especificamente sobre o outro nome — que o outro não existia. Uma revisão de branch inteira, já no fim do trabalho, compilou `SHOW_LEGEND()` isoladamente contra o mesmo `plantuml.jar` desta entrega: `-checkonly` saiu com código `0`. O macro existe. Removi a entrada falsa do diário e desta lista; os diagramas continuam corretos com `LAYOUT_WITH_LEGEND()`, que também funciona, só a história de por que o troquei estava errada. Fica como o exemplo mais incômodo deste processo: até a ferramenta que eu uso para verificar pode ser usada de um jeito que não prova o que eu quero provar — consultar documentação sobre *uma* alternativa não é o mesmo que confirmar que a *outra* não existe.

**3. Citação de linha errada por um, pega só na varredura manual final.** Na `ADR-007` (SMS via Twilio), citei `contexto/slack/arquitetura.md:49` para a frase "whatsapp oficial hoje é bem burocrático". O script de evidências não pega esse tipo de erro — o arquivo existe, a linha existe, só o conteúdo da linha é outro. Na varredura semântica final (releitura frase a frase contra a fonte, antes de fechar a entrega), a linha 49 se mostrou ser uma mensagem de Helena Duarte ("SMS. e muitas pedem WhatsApp, mas sei que isso é mais complicado"), vizinha do assunto mas não a frase citada; a frase real, de Juliana Prado, está na linha 50. Corrigi a citação. Esse é o motivo de a Tarefa 10 do plano de execução incluir uma varredura manual além do script: nenhuma ferramenta confere se a citação aponta para a frase certa, só se o arquivo e a linha existem.

**4. Experimento revertido registrado como decisão.** A triagem aceitou o teste de Scout/Meilisearch como ADR com status `Rejected`, com o argumento de que era um teste formal com critério de saída. O professor apontou que era um experimento temporário revertido, e as próprias fontes mostravam isso: "ok, mas é teste. duas semanas e a gente decide" (`contexto/slack/geral.md:71`), 21 dias entre o primeiro commit e os três reverts, e nenhuma diferença no código depois deles (`git diff a08461f~1 c99efbb` vazio). A correção foi remover a ADR, renumerar as seguintes e levar o tema para os descartados do índice, com a justificativa dos 3 Es.

**5. Afirmações sem fonte dentro de ADRs, e uma auditoria que não tinha sido feita.** O `prompts.md` dizia que as ADR-013, 005 e 010 tinham passado pela auditoria frase a frase sem nada a corrigir. Ela não tinha sido executada dessa forma. Executada agora, achou: na ADR-013, uma recomendação atribuída ao `contexto/LEIA-ME.md` que o arquivo não faz, uma ata descrita como "assinada" e uma afirmação de Helena transformada em pergunta; na ADR-010, a frase de que só Rafael aparecia na execução, quando dois dos três commits citados são de Thiago (`git show -s cad4e26 d93c79b`), além de uma consequência sem fonte; na ADR-005, duas citações que paravam uma linha antes e uma consequência negativa genérica, trocada pelo incidente real de 2024 (`contexto/slack/arquitetura.md:162-165`). Depois, as outras 12 ADRs passaram pela mesma leitura. O pior achado foi na ADR-015: ela dizia que o commit `5b4aca3` tirava o e-mail da configuração e que o canal seguia ativo em paralelo, mas o commit só apaga uma classe que já não tinha referências desde setembro de 2023, e o SMS era o padrão desde 2020. Havia ainda consequências sem fonte (ADR-001, 003, 004 e 007), um "em menor medida" que ninguém disse (ADR-006 e 007), uma causa errada na substituição do schema por clínica (ADR-002) e respostas "nenhuma consequência registrada" onde as fontes tinham a consequência ou onde cabia `Needs Input`. Tudo corrigido, sem mudar datas, status ou relações.

Também apareceram, no caminho, bugs no meu próprio script de verificação (não na documentação): `Join-Path` do PowerShell concatenando errado um caminho já absoluto, `Get-Content` sem `-Encoding UTF8` corrompendo os acentos de "Opções"/"Decisão" nos cabeçalhos das ADRs e fazendo um cheque de formato dar falso-negativo, e o regex de crase simples lendo um bloco de código cercado por três crases (o diagrama ASCII do HLD) como uma única citação gigante. Esses e os cinco erros acima estão registrados, com a causa e a correção, em `docs/adrs/_trabalho/erros-da-ia.md`.

## Onde está cada parte e ordem sugerida de leitura

1. **`docs/adrs/README.md`** — comece aqui: lista as 15 ADRs com status e data, a linha do tempo, o grafo de relações (Mermaid) e os candidatos que avaliei e descartei pela regra dos 3 Es.
2. **`docs/adrs/ADR-001-*.md` a `ADR-015-*.md`** — as decisões em si, em ordem cronológica, cada uma com contexto, opções consideradas, decisão, consequências e evidências.
3. **`docs/HLD.md`** — o retrato da Horalis como ela está hoje (HEAD), com link para as ADRs vigentes de cada escolha que descreve.
4. **`docs/c4/horalis-c{1,2,3}.puml`** — os diagramas C4 do mesmo sistema do HLD, em três níveis. Compilam com `java -jar plantuml.jar -checkonly "docs/c4/*.puml"` (requer PlantUML + Java 11+; o ambiente desta investigação tinha só Java 8 no PATH, resolvido apontando para um JDK 17 instalado à parte).
5. **`docs/adrs/_trabalho/`** — material de apoio, não avaliado como ADR: o mapa de evidências, a triagem pelos 3 Es, o inventário do estado atual, o gabarito usado para as ADRs, o script de verificação de evidências e os dois diários (erros da IA, prompts) que alimentaram este README.
