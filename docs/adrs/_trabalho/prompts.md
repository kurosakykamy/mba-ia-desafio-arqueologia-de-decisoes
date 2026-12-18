# Prompts escritos ou adaptados

Um bloco por prompt, na ordem em que foi usado. Alimenta a seção do `README.md` da raiz que mostra os prompts da investigação.

**Regra de uso:** o prompt é registrado no momento em que é escrito/adaptado, com o objetivo real que motivou aquela chamada — não reescrito depois para parecer mais elegante.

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

Essa consulta pegou um erro antes mesmo de ele existir: eu ia escrever `SHOW_LEGEND()` para ligar a legenda do C1 — nome que inventei por analogia com outra biblioteca — e a documentação real mostrou que o macro correto é `LAYOUT_WITH_LEGEND()`, que precisa ser a última chamada do diagrama. Troquei antes de rodar o `-checkonly`, então o erro nunca chegou a aparecer como falha de compilação; ainda assim, registrei o caso em `erros-da-ia.md` porque é exatamente o tipo de afirmação que eu teria feito com confiança, sem fonte, se não tivesse consultado a documentação.
