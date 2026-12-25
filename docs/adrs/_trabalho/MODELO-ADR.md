# Gabarito de ADR (MADR adaptado para este desafio)

Todas as 15 ADRs seguem esta estrutura, sem exceção. Regras:

- A linha `**Relações:**` **some inteiramente** quando a ADR não tem nenhuma relação com outra.
- Quando há mais de uma relação, cada uma vai em sua própria linha dentro do mesmo bloco de metadados.
- Toda vez que uma fonte não responde o porquê ou as alternativas, isso vira uma linha própria: `**Needs Input:** <o que falta saber e qual fonte, se existisse, provavelmente responderia>`. Nunca substituir por uma hipótese.
- Quando as fontes divergem sobre o motivo, entra uma subseção `### Divergência entre fontes` dentro de "Decisão", com as duas versões, qual foi adotada e por quê.
- A seção `## Evidências` é obrigatória e é o que o `verificar-evidencias.ps1` varre — todo hash e todo caminho citados na ADR têm que estar literalmente entre crases nesta seção (ou em qualquer outra, o script varre o arquivo inteiro).
- Status e termos de relação em inglês (`Proposed`, `Accepted`, `Rejected`, `Deprecated`, `Superseded`; `supersedes`, `superseded by`, `amends`, `amended by`, `depends on`, `relates to`). Todo o resto em português.
- Data no formato `AAAA-MM-DD`, a data da decisão (não a do commit mais recente que a implementa).

```markdown
# ADR-NNN: <Título em Title Case>

- **Status:** Accepted
- **Data:** AAAA-MM-DD
- **Decisores:** <nomes de pessoas que aparecem nas fontes como responsáveis pela decisão>
- **Relações:** supersedes [ADR-00X](./ADR-00X-titulo.md)

## Contexto e problema

<O problema que motivou a decisão, com base nas fontes. Cite a fonte inline quando fizer uma afirmação de fato ou de motivo.>

## Opções consideradas

- **Opção A** — <descrição>
- **Opção B** — descartada porque <motivo, com fonte>
- **Opção C** — descartada porque <motivo, com fonte>

<Se as fontes não registram alternativas, diz isso explicitamente: "As fontes não registram outras opções avaliadas." e, se for o caso, acrescenta o Needs Input correspondente.>

## Decisão

<O que foi decidido, em uma ou duas frases, com a fonte que sustenta.>

### Divergência entre fontes

<Só existe esta subseção quando há divergência real documentada. Formato: "A fonte X diz [...]. A fonte Y diz [...]. Esta ADR adota [...] porque [...]".>

**Needs Input:** <quando aplicável>

## Consequências

### Positivas

- <consequência, com fonte quando a fonte afirma, ou marcada como inferência óbvia do mecanismo quando não há fonte explícita>

### Negativas

- <idem>

## Evidências

- Commits: `hash` — mensagem do commit
- Arquivos: `caminho/do/arquivo.ext`
- Rastros: `contexto/caminho/arquivo.md:linha` — citação curta do que a linha diz
```
