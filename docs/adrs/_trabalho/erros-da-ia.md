# Diário de erros da IA

Registro de toda afirmação feita por uma ferramenta de IA durante este trabalho que uma fonte (commit, arquivo ou rastro) derrubou. Alimenta a seção do `README.md` da raiz que descreve os erros concretos pegos neste processo.

**Regra de uso:** toda vez que uma afirmação da IA for derrubada por uma fonte, a linha é registrada **na hora**, não reconstruída de memória no fim do trabalho.

| Data | Onde | O que a IA afirmou | Evidência que denunciou | Correção aplicada |
|---|---|---|---|---|
| 2026-12-18 | ADR-004 (anexos em disco local), seção Decisão | Citei `storage/app/anexos` entre crases como caminho de evidência, como se fosse um arquivo versionado no repositório | `verificar-evidencias.ps1` acusou `FALHA path storage/app/anexos (sem historico em main)`; `git log main --oneline -- storage/app/anexos` realmente volta vazio — é um diretório de runtime, excluído do versionamento pelo próprio `storage/app/.gitignore` (`*` com exceção de `public/`) | Removi as crases do caminho no corpo da ADR (deixou de ser uma citação de evidência) e mantive como evidência apenas `docs/ARQUITETURA.md:53-55`, que descreve esse mesmo mecanismo e está de fato versionado |
