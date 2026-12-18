# Arqueologia de Decisões — Horalis

Este fork reconstrói, a partir do código, do histórico do git e dos rastros incompletos em `contexto/` e `docs/`, as decisões arquiteturais da Horalis entre 2019 e 2025 e o retrato da arquitetura de hoje. A última decisão que virou ADR é de 2023-12-05; os candidatos de 2024 e 2025 (ajuste de parâmetros de job, extração de um serviço de disponibilidade) foram avaliados e descartados pela regra dos 3 Es — ver a lista de descartados em `docs/adrs/README.md`. O enunciado original deste desafio está no [repositório base](https://github.com/devfullcycle/mba-ia-desafio-arqueologia-de-decisoes) e, neste fork, no commit [`683762f`](../../blob/683762ff17c93179b597bb06c703a80d82d82d06/README.md), onde ainda era o `README.md` da raiz.

## Ferramentas de IA e o papel de cada uma

- **Claude Code (Claude Sonnet 5)** conduziu a investigação inteira: leu as seis fontes de `contexto/` e `docs/` por completo, extraiu e verificou o histórico do git, escreveu as 16 ADRs, o índice, o HLD, os três diagramas C4 e este README, sempre dentro do loop de verificação descrito abaixo. Nenhuma afirmação de motivo foi escrita sem citação — uma delas apontava para a linha vizinha da certa, corrigida na varredura final (ver erro 3 abaixo).
- **Context7** (MCP) forneceu a documentação da biblioteca C4-PlantUML (`/plantuml-stdlib/c4-plantuml`) antes da escrita de cada nível do C4, para a assinatura de macros como `Container`, `Component` e `Rel`. Uma consulta incompleta ao Context7 é também a origem do erro 2 abaixo — vale como alerta de que até uma consulta à documentação real pode ser interpretada longe demais.
- **PlantUML 1.2026.10 (jar oficial) + JDK 17**, rodando localmente, compilaram e renderizaram os três diagramas C4 antes de qualquer commit — o mesmo `-checkonly` que o avaliador roda.
- **`mermaid-cli` (`@mermaid-js/mermaid-cli`, via `npx`)** renderizou localmente os dois blocos Mermaid do índice (linha do tempo e grafo de relações) para confirmar que compilam com o mesmo motor que o GitHub usa, sem depender de abrir o GitHub antes da entrega estar pronta.
- O que ficou por minha conta, fora da IA: decidir a escolha das 16 decisões e dos descartes, redigir e conferir manualmente cada citação de `arquivo:linha` contra o conteúdo real do arquivo, escrever e rodar um script PowerShell (`verificar-evidencias.ps1`) que reproduz localmente as mesmas checagens de evidência do avaliador (`git cat-file -e`, `git log main -- <caminho>`), e decidir, nas duas vezes em que as fontes divergiram, qual adotar e por quê.

## Como organizei o trabalho

Nesta ordem, cada etapa só começando depois que a anterior passava na sua própria verificação:

1. **Diários primeiro.** Antes de tocar em qualquer fonte, criei `docs/adrs/_trabalho/erros-da-ia.md` e `prompts.md` vazios, com a regra de que todo erro e todo prompt seriam registrados no momento em que acontecessem — não reconstruídos de memória no fim.
2. **Rastros antes do código.** Li os sete rastros inteiros (`contexto/LEIA-ME.md`, as duas atas, o e-mail da DPO, os dois canais de Slack, o postmortem) e o `docs/ARQUITETURA.md`, sem resumir, antes de olhar qualquer linha de código do estado atual.
3. **Mapa de evidências antes das ADRs.** Construí `docs/adrs/_trabalho/mapa-de-evidencias.md`: uma linha por decisão candidata, com commit, arquivo e rastro citado por `arquivo:linha`, e um script (`verificar-evidencias.ps1`) que confere cada hash e cada caminho contra o git — as mesmas checagens do critério de aceite. Só depois desse mapa passar com `FALHAS: 0` é que comecei a escrever prosa.
4. **Triagem pelos 3 Es antes de escrever qualquer ADR.** Apliquei estrutural/evidente/estável a cada candidato, congelei a numeração `ADR-001`–`ADR-016` e montei a matriz de relações (`supersedes`, `amends`, `depends on`) antes de escrever o primeiro arquivo — renumerar depois custaria reescrever todos os links cruzados.
5. **As 16 ADRs, em lotes de 4**, cada lote verificado (evidências + formato) e commitado antes do próximo.
6. **Índice** (`docs/adrs/README.md`), construído lendo os metadados dos arquivos reais — nunca da memória do que eu achava que tinha escrito.
7. **Toolchain do PlantUML validada cedo** (Tarefa 3 do plano de execução), antes de qualquer HLD ou C4, porque o enunciado avisa que deixar a compilação para o fim trava a entrega.
8. **HLD antes do C4.** O HLD exigiu ler o código do HEAD inteiro (rotas, middlewares, models, config, migrations); o inventário resultante (`estado-atual.md`) virou a fonte única dos três diagramas C4, substituindo o FDD que o gerador do plugin esperaria e que este repositório não tem.
9. **Este README por último**, alimentado pelos dois diários mantidos desde o passo 1.

## Prompts que escrevi ou adaptei

O registro completo está em `docs/adrs/_trabalho/prompts.md`. Dois exemplos:

**Extração de decisões a partir do `git log` + rastros (Tarefa 2)** — a instrução que efetivamente produziu o mapa de evidências, proibindo qualquer citação sem referência exata:

```
Para cada decisão arquitetural candidata encontrada no histórico do git e nos
rastros de contexto/ e docs/: registre a data da decisão, os commits-âncora
(hash + mensagem), o(s) caminho(s) de arquivo afetados, e o rastro do porquê
citado como "arquivo:linha" exata, nunca um resumo sem referência. Se nenhuma
fonte explicar o motivo ou as alternativas, marque como lacuna explícita em
vez de inferir um motivo plausível. Sempre que duas fontes divergirem sobre o
motivo de uma mesma decisão, registre as duas versões antes de escolher uma.
```

**Auditoria semântica de uma ADR pronta (Tarefa 9)** — reler cada afirmação de motivo perguntando se ela está literalmente numa fonte:

```
Releia o ADR-013 (schema único com tenant_id) frase por frase. Para cada
afirmação de motivo, alternativa descartada ou consequência: aponte a citação
exata (arquivo:linha) que a sustenta. Se não houver uma citação que sustente
literalmente a frase, sinalize como risco de paráfrase não verificada em vez
de aceitar a frase como está.
```

## Erros concretos da IA que peguei

**1. Citação de evidência que não existe no git.** Ao escrever a `ADR-004` (anexos em disco local), citei `storage/app/anexos` entre crases como se fosse um caminho versionado no repositório. O script `verificar-evidencias.ps1` acusou `FALHA path storage/app/anexos (sem historico em main)`; `git log main --oneline -- storage/app/anexos` de fato volta vazio, porque é um diretório de runtime excluído do versionamento pelo próprio `storage/app/.gitignore`. Corrigi removendo as crases do caminho no corpo da ADR — deixou de ser lido como citação de evidência — e mantive como evidência real apenas `docs/ARQUITETURA.md:53-55`, que descreve o mesmo mecanismo e está de fato versionado.

**2. Uma afirmação de "erro corrigido" que era, ela mesma, falsa.** Ao escrever `docs/c4/horalis-c1.puml`, usei o macro `LAYOUT_WITH_LEGEND()` para a legenda e registrei no diário que isso corrigia um erro — ter tentado antes `SHOW_LEGEND()`, um nome que eu teria inventado e que "não existe" na biblioteca. Essa afirmação nunca foi testada: consultei o Context7 sobre `LAYOUT_WITH_LEGEND()`, encontrei a documentação dele, e concluí — sem perguntar especificamente sobre o outro nome — que o outro não existia. Uma revisão de branch inteira, já no fim do trabalho, compilou `SHOW_LEGEND()` isoladamente contra o mesmo `plantuml.jar` desta entrega: `-checkonly` saiu com código `0`. O macro existe. Removi a entrada falsa do diário e desta lista; os diagramas continuam corretos com `LAYOUT_WITH_LEGEND()`, que também funciona, só a história de por que o troquei estava errada. Fica como o exemplo mais incômodo deste processo: até a ferramenta que eu uso para verificar pode ser usada de um jeito que não prova o que eu quero provar — consultar documentação sobre *uma* alternativa não é o mesmo que confirmar que a *outra* não existe.

**3. Citação de linha errada por um, pega só na varredura manual final.** Na `ADR-007` (SMS via Twilio), citei `contexto/slack/arquitetura.md:49` para a frase "whatsapp oficial hoje é bem burocrático". O script de evidências não pega esse tipo de erro — o arquivo existe, a linha existe, só o conteúdo da linha é outro. Na varredura semântica final (releitura frase a frase contra a fonte, antes de fechar a entrega), a linha 49 se mostrou ser uma mensagem de Helena Duarte ("SMS. e muitas pedem WhatsApp, mas sei que isso é mais complicado"), vizinha do assunto mas não a frase citada; a frase real, de Juliana Prado, está na linha 50. Corrigi a citação. Esse é o motivo de a Tarefa 10 do plano de execução incluir uma varredura manual além do script: nenhuma ferramenta confere se a citação aponta para a frase certa, só se o arquivo e a linha existem.

Também apareceram, no caminho, bugs no meu próprio script de verificação (não na documentação): `Join-Path` do PowerShell concatenando errado um caminho já absoluto, `Get-Content` sem `-Encoding UTF8` corrompendo os acentos de "Opções"/"Decisão" nos cabeçalhos das ADRs e fazendo um cheque de formato dar falso-negativo, e o regex de crase simples lendo um bloco de código cercado por três crases (o diagrama ASCII do HLD) como uma única citação gigante. Esses e os três erros acima estão registrados, com a causa e a correção, em `docs/adrs/_trabalho/erros-da-ia.md`.

## Onde está cada parte e ordem sugerida de leitura

1. **`docs/adrs/README.md`** — comece aqui: lista as 16 ADRs com status e data, a linha do tempo, o grafo de relações (Mermaid) e os candidatos que avaliei e descartei pela regra dos 3 Es.
2. **`docs/adrs/ADR-001-*.md` a `ADR-016-*.md`** — as decisões em si, em ordem cronológica, cada uma com contexto, opções consideradas, decisão, consequências e evidências.
3. **`docs/HLD.md`** — o retrato da Horalis como ela está hoje (HEAD), com link para as ADRs vigentes de cada escolha que descreve.
4. **`docs/c4/horalis-c{1,2,3}.puml`** — os diagramas C4 do mesmo sistema do HLD, em três níveis. Compilam com `java -jar plantuml.jar -checkonly "docs/c4/*.puml"` (requer PlantUML + Java 11+; o ambiente desta investigação tinha só Java 8 no PATH, resolvido apontando para um JDK 17 instalado à parte).
5. **`docs/adrs/_trabalho/`** — material de apoio, não avaliado como ADR: o mapa de evidências, a triagem pelos 3 Es, o inventário do estado atual, o gabarito usado para as 16 ADRs, o script de verificação de evidências e os dois diários (erros da IA, prompts) que alimentaram este README.
