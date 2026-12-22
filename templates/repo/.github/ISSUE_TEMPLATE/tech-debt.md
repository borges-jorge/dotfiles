---
name: Tech-debt / adiado
about: Algo entendido e adiado de propósito
title: "{tema}: {o que fica limitado ou errado, no presente}"
labels: [tech-debt, deferred]
---

<!--
Tech-debt é uma decisão: foi encontrado, entendido e adiado, com motivo e custo.
Se ainda não foi analisado, é bug ou chore. Uma issue por achado.
Apague os blocos de comentário antes de abrir.

═══ EXEMPLO COMPLETO (caso fictício) ═══════════════════════════════════════════

Título: comissoes: percentual novo altera os meses já fechados

## Contexto

Notado na correção do canal online (#12). Os percentuais estão escritos na medida
`% Comissão`, sem data de início ou fim. Hoje são duas equipes e três percentuais, todos
válidos desde janeiro, então o resultado atual está correto.

## Problema

A medida aplica o percentual atual a qualquer data. Quando a tabela mudar, o relatório
recalcula o passado. Simulação: o canal online da Alfa passa de 3% para 4% em julho.

| Período         | Vendas  | Valor fechado | Após a mudança |
|-----------------|---------|---------------|----------------|
| Janeiro a março | 400.000 | 12.000        | 16.000         |

## Esperado

Cada venda usa o percentual vigente na sua data. Um percentual novo entra como uma linha
na tabela de comissões, sem editar medida, e os meses fechados não mudam.

## Entrega

PRD: muda a regra de cálculo (critério 3) e o modelo, com uma tabela nova. Risco médio:
alcança todas as páginas, e a conferência dos meses fechados precisa entrar no aceite.

## Por que foi adiado

Nenhum percentual muda antes de julho, e falta a área comercial definir quem mantém a tabela.

## Gatilho

O primeiro aviso de mudança de percentual ou a entrada de uma terceira equipe.

## Custo de esperar

Se um percentual mudar antes disso, o histórico deixa de bater com o que já foi pago.

## Proposta

Tabela `dim_comissao` com equipe, canal, percentual, início e fim da vigência.
════════════════════════════════════════════════════════════════════════════════
-->

## Contexto

<!-- De que trabalho veio? Como está hoje, e por que ainda não é um erro? -->

{Origem e situação atual.}

## Problema

<!-- O que falha ou custa caro, e em que condição? Mostre com número ou simulação. -->

{Limitação, com a evidência.}

## Esperado

<!-- Que estado mostraria, no futuro, que isto foi resolvido? -->

{Estado correto.}

## Entrega

<!-- Por qual caminho isto é entregue? Decida antes de começar.
     PRD (ciclo do SDD), se valer pelo menos um:
       1. só se prova correto executando (teste, refresh, deploy); ler o diff não basta
       2. muda comportamento em execução: tela, número, API, dado gravado, deploy
       3. muda requisito, regra de negócio ou restrição
       4. toca segurança, LGPD ou schema de banco
     Tarefa simples, se não valer nenhum: PR direto docs, chore ou fix.
     Diga o caminho, o critério e, em caso de fronteira, o risco e o alcance.
     O responsável valida com a label delivery:prd ou delivery:simple. -->

{PRD ou tarefa simples}: {critério que decide}.

## Por que foi adiado

<!-- O que teve prioridade, ou o que precisa existir antes? -->

{Motivo.}

## Gatilho

<!-- Que acontecimento concreto traz isto de volta? -->

{Condição que reabre o assunto.}

## Custo de esperar

<!-- O que piora enquanto isto fica aberto? -->

{Consequência.}

## Proposta

<!-- Opcional. Apague se não houver. -->

{Caminho sugerido.}
