#!/usr/bin/env bash
# Valida o corpo de um PR ou de uma issue contra o seu modelo.
#
#   scripts/check_body.sh <pr|issue> <arquivo-com-o-corpo>
#
# Usado por check-pr-direction.yml e check-issue.yml.
# Confere se as secoes existem e se nada do modelo ficou por preencher.
# A qualidade do conteudo continua sendo revisao humana.
set -u
export LC_ALL=C.UTF-8

tipo=${1:-}
arquivo=${2:-}
erros=0

reprova() { printf 'REPROVADO: %s\n' "$1" >&2; erros=1; }

case "$tipo" in
    pr)    secoes=("## O que entra" "## Evidência" "## Ainda não entra")
           modelo=".github/PULL_REQUEST_TEMPLATE.md" ;;
    issue) secoes=("## Contexto" "## Esperado" "## Entrega")
           modelo=".github/ISSUE_TEMPLATE/" ;;
    *)     arquivo= ;;
esac
if [ ! -f "$arquivo" ]; then
    printf 'uso: %s <pr|issue> <arquivo>\n' "$0" >&2
    exit 2
fi
corpo=$(tr -d '\r' < "$arquivo")

for secao in "${secoes[@]}"; do
    printf '%s\n' "$corpo" | grep -qxF "$secao" || reprova "falta a secao \"$secao\"."
done

# Chaves dentro de codigo sao legitimas (DAX, JSON); fora dele, sao do modelo.
sobras=$(printf '%s\n' "$corpo" | awk '/^[[:space:]]*```/{c=!c; next} !c' | sed 's/`[^`]*`//g' \
    | grep -oE '\{[^{}]{2,}\}' | head -3)
if [ -n "$sobras" ]; then
    reprova "ficou texto do modelo por preencher:"
    printf '%s\n' "$sobras" | sed 's/^/    /' >&2
fi

if printf '%s' "$corpo" | grep -qF '<!--'; then
    reprova "ficou bloco de comentario do modelo."
fi

if [ "$erros" -ne 0 ]; then
    printf '\nModelo e exemplo: %s\n' "$modelo" >&2
    exit 1
fi
