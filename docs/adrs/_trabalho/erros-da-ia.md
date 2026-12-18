# Diário de erros da IA

Registro de toda afirmação feita por uma ferramenta de IA durante este trabalho que uma fonte (commit, arquivo ou rastro) derrubou. Alimenta a seção do `README.md` da raiz que descreve os erros concretos pegos neste processo.

**Regra de uso:** toda vez que uma afirmação da IA for derrubada por uma fonte, a linha é registrada **na hora**, não reconstruída de memória no fim do trabalho.

| Data | Onde | O que a IA afirmou | Evidência que denunciou | Correção aplicada |
|---|---|---|---|---|
| 2026-12-18 | ADR-004 (anexos em disco local), seção Decisão | Citei `storage/app/anexos` entre crases como caminho de evidência, como se fosse um arquivo versionado no repositório | `verificar-evidencias.ps1` acusou `FALHA path storage/app/anexos (sem historico em main)`; `git log main --oneline -- storage/app/anexos` realmente volta vazio — é um diretório de runtime, excluído do versionamento pelo próprio `storage/app/.gitignore` (`*` com exceção de `public/`) | Removi as crases do caminho no corpo da ADR (deixou de ser uma citação de evidência) e mantive como evidência apenas `docs/ARQUITETURA.md:53-55`, que descreve esse mesmo mecanismo e está de fato versionado |
| 2026-12-18 | `docs/c4/horalis-c1.puml` | Escrevi `SHOW_LEGEND()` para ligar a legenda do diagrama C4, um nome de macro que não existe na biblioteca C4-PlantUML — inventei o nome por analogia com outras bibliotecas de diagrama | Consultei o Context7 (`/plantuml-stdlib/c4-plantuml`) antes de rodar o `-checkonly`, que retornou a documentação real dos macros de layout e mostrou que o nome correto é `LAYOUT_WITH_LEGEND()`, sem parênteses de legenda alternativos, e que precisa ser a última chamada do diagrama | Troquei `SHOW_LEGEND()` por `LAYOUT_WITH_LEGEND()` antes mesmo de rodar o PlantUML — o erro nunca chegou a aparecer como falha de compilação |
