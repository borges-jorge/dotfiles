#!/usr/bin/env bash
# Valida o assunto de um commit ou o titulo de um PR. Regras: .gitmessage.
#
#   scripts/check_subject.sh "<assunto>" [arquivo-com-a-mensagem-inteira]
#
# Usado por .githooks/commit-msg e por check-pr-direction.yml.
set -u
export LC_ALL=C.UTF-8

assunto=${1:-}
arquivo=${2:-}
tipos='feat|fix|docs|chore|refactor|test|style|ci|build|perf|revert'
erros=0

reprova() { printf 'REPROVADO: %s\n' "$1" >&2; erros=1; }

if ! printf '%s' "$assunto" | grep -Eq "^($tipos)(\([a-z0-9._/-]+\))?: .+"; then
    reprova "nao segue <tipo>(<escopo>): <descricao>."
    printf '  Tipos: %s\n' "${tipos//|/ }" >&2
fi

tamanho=$(printf '%s' "$assunto" | wc -m)
[ "$tamanho" -le 72 ] || reprova "tem $tamanho caracteres; o limite e 72."

if printf '%s' "$assunto" | grep -Eq '(SC-[0-9]|FR-[0-9]|RNF[0-9]|RF[0-9]|M[0-9]+\.[0-9]|US[0-9]|\bT[0-9]{3}\b|\bR[0-9]{1,2}\b|§)'; then
    reprova "cita identificador de artefato (SC, FR, T, R, M, RF, RNF, US, §); se precisar, vai no corpo."
fi

descricao=${assunto#*: }
verbo=$(printf '%s' "${descricao%% *}" | tr '[:upper:]' '[:lower:]')
if printf '%s' "$verbo" | grep -Eq '(ar|er|ir)$'; then
    reprova "\"$verbo\" esta no infinitivo; use o presente (\"adiciona\", nao \"adicionar\")."
fi

if printf '%s' "$descricao" | grep -Eq '^(plan|clarify|tasks|analyze|specify|implement|refino|re-tasks)\b'; then
    reprova "cita o comando em vez do que mudou (\"deriva a guarda do config\", nao \"plan: guarda do config\")."
fi

texto=$assunto
[ -n "$arquivo" ] && [ -f "$arquivo" ] && texto=$(grep -v '^#' "$arquivo")
if printf '%s' "$texto" | grep -Eiq 'co-authored-by|generated with|🤖|\bby (claude|copilot|chatgpt|gemini)\b'; then
    reprova "cita co-autoria ou ferramenta de IA."
fi

if [ "$erros" -ne 0 ]; then
    printf '\nRecebido: %s\nRegras e exemplos: .gitmessage\n' "$assunto" >&2
    exit 1
fi
