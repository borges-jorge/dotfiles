---
name: Bug
about: Comportamento errado, com evidência
title: "{tema}: {o que acontece de errado, no presente}"
labels: [bug]
---

<!--
Um bug precisa de evidência observável: valor, saída, captura. Sem ela é suspeita.
Uma issue por defeito. Apague os blocos de comentário antes de abrir.

═══ EXEMPLO COMPLETO (caso fictício) ═══════════════════════════════════════════

Título: comissoes: venda online usa o percentual da loja

## Contexto

Relatório de Comissões, página Resumo, usado pela área comercial para conferir o valor a
pagar a cada equipe no fechamento do mês. A diferença apareceu em 03/04/2026, na conferência
de março contra a tabela de comissões vigente. O erro existe desde janeiro, quando a Equipe
Alfa começou a vender online; até dezembro toda venda era em loja.

## Problema

A medida `Valor Comissão` multiplica todas as vendas da equipe pelo percentual da loja e
ignora a coluna `ft_vendas[Canal]`. As vendas estão corretas; só a comissão do canal online
sai errada. A Equipe Beta, que só vende em loja, fecha com a tabela, e por isso o total não
chamou atenção antes.

Março/2026, tabela exportada da página Resumo:

| Equipe | Canal  | Vendas  | Tabela | Esperado | Relatório |
|--------|--------|---------|--------|----------|-----------|
| Alfa   | Loja   | 100.000 | 5%     | 5.000    | 5.000     |
| Alfa   | Online | 200.000 | 3%     | 6.000    | 10.000    |
| Beta   | Loja   |  80.000 | 4%     | 3.200    | 3.200     |
| Total  |        | 380.000 |        | 14.200   | 18.200    |

## Esperado

Cada venda usa o percentual do seu canal. Março fecha em R$ 14.200, e os valores de Alfa
Loja e de Beta não mudam.

## Entrega

PRD: só se prova correto executando o refresh e comparando os valores (critério 1), e muda
o número que o relatório mostra (critério 2). Risco baixo: alcança uma medida e uma página,
não grava dado e volta com um revert.

## Como reproduzir

1. Abrir o relatório de Comissões na página Resumo.
2. Filtrar Equipe = Alfa e Mês = março/2026.
3. Abrir a tabela por canal: Online mostra R$ 10.000 sobre R$ 200.000, ou seja, 5%.

## Impacto

A área pagaria R$ 4.000 a mais em março e R$ 8.000 no acumulado desde janeiro.
Contorno: calcular o canal online à parte, numa planilha.
════════════════════════════════════════════════════════════════════════════════
-->

## Contexto

<!-- Onde acontece e quem usa? Quando e como foi percebido? Desde quando existe? -->

{Onde, quem usa, como foi percebido e desde quando.}

## Problema

<!-- O que sai errado, e o que ao lado continua certo? Mostre a evidência: tabela,
     saída ou captura. Só aponte a causa se ela estiver provada. -->

{O que acontece hoje, com a evidência.}

## Esperado

<!-- Que resultado exato mostraria que foi corrigido? O que não pode mudar? -->

{Resultado correto, com valores.}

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

## Como reproduzir

<!-- Passos que alguém de fora consiga seguir, com os filtros e a condição. -->

1. {passo}
2. {passo}
3. {o que se observa}

## Impacto

<!-- Quem é afetado, em quanto, e existe contorno? -->

{Consequência hoje.} Contorno: {como contornar, ou "nenhum"}.
