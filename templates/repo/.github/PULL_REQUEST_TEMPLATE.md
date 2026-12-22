<!--
TÍTULO: mesmas regras do assunto de commit (.gitmessage). Até 72 caracteres.
Apague os blocos de comentário antes de abrir; o check do PR reprova se ficarem.

═══ EXEMPLO COMPLETO (caso fictício) ═══════════════════════════════════════════

Título: fix(comissoes): aplica o percentual do canal online

## O que entra

- `_medidas.tmdl`, medida `Valor Comissão`: cálculo por equipe e canal, somado depois
- `_medidas.tmdl`, medida `% Comissão`: percentual de cada canal, em vez de um só por equipe
- `comissoes/README.md`: regra de cálculo por canal, com o exemplo de março/2026

## Evidência

Refresh completo sem erro no Power BI Desktop. Conferido contra a tabela de comissões vigente:

| Equipe | Canal  | Antes  | Depois | Tabela |
|--------|--------|--------|--------|--------|
| Alfa   | Loja   | 5.000  | 5.000  | 5.000  |
| Alfa   | Online | 10.000 | 6.000  | 6.000  |
| Beta   | Loja   | 3.200  | 3.200  | 3.200  |
| Total  |        | 18.200 | 14.200 | 14.200 |

RLS testado com "Exibir como": o usuário da Alfa vê só a Alfa, com total de R$ 11.000.

## Ainda não entra

Os percentuais continuam escritos na medida. Levá-los para uma tabela com vigência fica
com a #13, porque depende de definir quem mantém essa tabela.

## Pendências

- #13: um percentual novo altera os meses já fechados
════════════════════════════════════════════════════════════════════════════════
-->

## O que entra

<!-- Uma linha por entrega: arquivo, medida ou página, e o que passa a existir.
     Descreva o estado, não a ação. Mais de oito linhas costuma ser mais de um PR. -->

- {arquivo ou componente}: {o que passa a existir}

## Evidência

<!-- O que prova que funciona? Antes e depois com números, saída de teste, job de CI,
     refresh sem erro, RLS conferido. "Testei localmente" não prova nada.
     Cole aqui o que só existe na sua tela: depois do merge isso se perde. -->

{Como foi conferido, contra o quê e com que resultado.}

## Ainda não entra

<!-- O que alguém esperaria encontrar aqui e não vai? Para onde foi, e por quê?
     Se não houver nada: "Nada, o escopo fecha aqui." -->

{Limite do escopo.}

## Pendências

<!-- Issues abertas por causa deste trabalho. Apague a seção se não houver. -->

- #{número}: {uma frase}
