# Prompts escritos ou adaptados

Um bloco por prompt, na ordem em que foi usado. Alimenta a seção do `README.md` da raiz que mostra os prompts da investigação.

**Regra de uso:** o prompt é registrado no momento em que é escrito/adaptado, com o objetivo real que motivou aquela chamada — não reescrito depois para parecer mais elegante.

## Extração de decisões a partir do git log + rastros (Tarefa 2)

**Objetivo:** montar o mapa de evidências que vira a única fonte autorizada para as 16 ADRs, obrigando toda decisão candidata a vir com um commit, um arquivo e, quando existir, um rastro citado por `arquivo:linha` — nunca uma afirmação solta.

```
Para cada decisão arquitetural candidata encontrada no histórico do git e nos
rastros de contexto/ e docs/: registre a data da decisão, os commits-âncora
(hash + mensagem), o(s) caminho(s) de arquivo afetados, e o rastro do porquê
citado como "arquivo:linha" exata, nunca um resumo sem referência. Se nenhuma
fonte explicar o motivo ou as alternativas, marque como lacuna explícita em
vez de inferir um motivo plausível. Sempre que duas fontes divergirem sobre o
motivo de uma mesma decisão, registre as duas versões antes de escolher uma.
```

Essa instrução é a que efetivamente produziu `docs/adrs/_trabalho/mapa-de-evidencias.md`: cada uma das 16 linhas do núcleo segue exatamente esse formato, e é o que tornou possível, mais tarde, marcar `ADR-010` e `ADR-016` como `Needs Input` em vez de inventar um motivo para a migração à AWS ou para a remoção do e-mail, e registrar a divergência de `ADR-013` (ata de 2022-05-20 vs. Slack de 2023-10-17) em vez de escolher uma fonte sem justificar.

## Auditoria semântica de uma ADR pronta: "de onde saiu esta frase?" (Tarefa 9)

**Objetivo:** depois de uma ADR escrita, reler cada afirmação de motivo perguntando se ela está literalmente numa fonte ou se é uma paráfrase razoável demais para ser verificada — o tipo de erro que passa despercebido numa primeira leitura porque soa coerente.

```
Releia o ADR-013 (schema único com tenant_id) frase por frase. Para cada
afirmação de motivo, alternativa descartada ou consequência: aponte a citação
exata (arquivo:linha) que a sustenta. Se não houver uma citação que sustente
literalmente a frase, sinalize como risco de paráfrase não verificada em vez
de aceitar a frase como está.
```

Rodei essa auditoria contra `ADR-013`, `ADR-005` e `ADR-010` depois de escritas (ver o resultado abaixo, antes do commit final). Nas três, toda afirmação de motivo rastreou de volta a uma citação já presente na seção de Evidências; não apareceu nenhuma frase nova para corrigir nesta rodada — o que é consistente com o fato de essas três ADRs terem sido escritas lendo a fonte linha a linha, no mesmo momento, em vez de resumidas de memória depois.

## Consulta ao Context7 para a sintaxe do C4-PlantUML (Tarefa 8)

**Objetivo:** o enunciado avisa que o gerador de C4 do plugin do professor parte de um FDD, documento que este repositório não tem. Em vez de adaptar aquele prompt, usei o `docs/HLD.md` e o `docs/adrs/_trabalho/estado-atual.md` (escritos na Tarefa 7) como a fonte estruturada que caberia a um FDD, e escrevi os três `.puml` manualmente. Antes de escrever o primeiro, consultei a documentação oficial da biblioteca C4-PlantUML via Context7, em vez de confiar na memória do treinamento sobre os nomes exatos dos macros.

```
Consultar /plantuml-stdlib/c4-plantuml no Context7 para a assinatura exata dos
macros de diagrama de contexto (Person, System, System_Ext, Rel) antes de
escrever o C1; depois, para os macros de container (Container, ContainerDb,
ContainerQueue, System_Boundary, Rel com parâmetro de tecnologia) antes do C2;
depois, para os macros de componente (Component, ComponentDb,
Container_Boundary) antes do C3.
```

Essa consulta trouxe a documentação de `LAYOUT_WITH_LEGEND()`, que usei para ligar a legenda do C1 e que funciona (precisa ser a última chamada do diagrama). Registrei na hora, como "erro corrigido", que eu teria escrito antes `SHOW_LEGEND()` e que esse nome "não existe" — mas nunca testei essa segunda afirmação, só assumi que, como minha busca trouxe `LAYOUT_WITH_LEGEND()` e não o outro nome, o outro não existia. Uma revisão de branch inteira, mais tarde, compilou `SHOW_LEGEND()` isoladamente e ele existe (`-checkonly` saiu em `0`). Corrigi o diário e o README para remover essa afirmação falsa — ver `erros-da-ia.md`, que registra este exato caso como o erro mais revelador do processo: uma consulta real à documentação, interpretada longe demais.
