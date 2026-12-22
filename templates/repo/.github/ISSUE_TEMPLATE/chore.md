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

Título: comissoes: 14 medidas do modelo estão sem descrição

## Contexto

O modelo juntou as medidas de duas planilhas antigas, e nenhuma das 14 tem descrição. Três
calculam vendas com filtros diferentes (`Total Vendas`, `Total Vendas Líquidas` e `Total
Vendas Canal`), e quem monta uma página precisa abrir a fórmula para saber qual usar.

## Trabalho

- [ ] Preencher a descrição das 14 medidas em `_medidas.tmdl`
- [ ] Dizer, nas três de vendas, o que cada uma inclui e exclui
- [ ] Atualizar a lista em `comissoes/powerbi/docs/`

## Esperado

As 14 medidas com descrição visível no painel de campos. Nenhuma fórmula muda: o diff só
tem linhas de descrição.

## Entrega

Tarefa simples: só muda texto descritivo, e o diff basta para conferir. Nenhum critério de
PRD se aplica.

## Por que agora

A página de Equipes, próxima da fila, usa 8 dessas medidas e vai ser feita por quem não
conhece o modelo.

## Não inclui

Renomear medidas ou mudar fórmulas.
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

## Por que agora

<!-- O que isto destrava, ou quanto custa adiar? Sem resposta, não abra ainda. -->

{Motivo.}

## Não inclui

<!-- O trabalho vizinho que fica de fora. -->

{Limite do escopo.}
