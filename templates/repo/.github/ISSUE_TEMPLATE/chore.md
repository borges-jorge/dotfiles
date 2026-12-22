---
name: Chore
about: Manutenção, sem mudar comportamento
title: "{tema}: {o que está pendente, no presente}"
labels: [chore]
---

<!--
Chore não muda comportamento: limpeza, atualização, nomes, organização.
Se algo está errado, é bug. Se foi analisado e adiado, é tech-debt.
Apague os blocos de comentário antes de abrir.

═══ EXEMPLO COMPLETO (caso fictício) ═══════════════════════════════════════════

Título: comissoes: medidas do modelo seguem três padrões de nome

## Contexto

O modelo juntou medidas de duas planilhas antigas, cada uma com o seu padrão. São 14
medidas: 6 como `Vlr_Comissao`, 5 como `Total Vendas` e 3 como `pct comissao`. Quem monta uma
página precisa abrir a fórmula para saber qual usar.

## Trabalho

- [ ] Renomear as 9 medidas fora do padrão `Total Vendas`
- [ ] Preencher a descrição das 14 medidas
- [ ] Atualizar a lista em `comissoes/powerbi/docs/`

## Esperado

As 14 medidas no mesmo padrão e com descrição. Nenhum visual com campo quebrado, e os
totais de março iguais aos de antes.

## Por que agora

A página de Equipes, próxima da fila, usa 8 dessas medidas. Renomear depois dela significa
revisar também os visuais novos.

## Não inclui

Mudança de fórmula ou remoção de medidas sem uso.
════════════════════════════════════════════════════════════════════════════════
-->

## Contexto

<!-- Como está hoje, em números? Como chegou aqui, e quem isso atrapalha? -->

{Situação atual e origem.}

## Trabalho

<!-- Ações verificáveis, com os arquivos ou objetos reais. -->

- [ ] {ação}
- [ ] {ação}

## Esperado

<!-- Que estado mostra que terminou, e o que tem de continuar igual? -->

{Estado depois do trabalho.}

## Por que agora

<!-- O que isto destrava, ou quanto custa adiar? Sem resposta, não abra ainda. -->

{Motivo.}

## Não inclui

<!-- O trabalho vizinho que fica de fora. -->

{Limite do escopo.}
