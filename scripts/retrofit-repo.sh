#!/usr/bin/env bash
# ---
# description: >
#   Retrofit idempotente: aplica a um repositório Python já existente o MESMO
#   setup do run-repo-config.sh (uv, .gitignore, pre-commit, .githooks,
#   branches master/qa e workflows de branch protection). A diferença é que
#   só cria o que ainda não existe — nada presente é sobrescrito, a não ser com
#   --atualizar — e ao final lista tudo que foi pulado por já existir.
# uso: |
#   cd meu-repo-existente
#   curl -fsSL https://raw.githubusercontent.com/borges-jorge/dotfiles/master/scripts/retrofit-repo.sh | bash
#
#   Para trazer os modelos ja instalados para a versao atual, numa branch de
#   trabalho e sem mudancas pendentes:
#   curl -fsSL https://raw.githubusercontent.com/borges-jorge/dotfiles/master/scripts/retrofit-repo.sh | bash -s -- --atualizar
# o_que_faz:
#   - uv init: Cria estrutura do projeto (só se não houver pyproject.toml)
#   - uv add: Adiciona ignr, commitizen, pre-commit (só os que faltarem)
#   - uv venv + uv sync: Cria o ambiente (só se .venv não existir)
#   - .gitignore: Gera via ignr -n python se ausente; garante .idea/ .venv
#     __pycache__/ .env (adiciona só as entradas que faltarem)
#   - Power BI: garante *.pbix, *.abf e **/.pbi/localSettings.json no
#     .gitignore e tira do índice esses arquivos se já estiverem versionados
#     (dados do modelo semântico nunca devem ir para o git)
#   - .pre-commit.yaml: Criado se não existir
#   - .githooks/pre-commit, pre-push, post-checkout: cada um criado se faltar
#   - .gitmessage, .githooks/commit-msg, scripts/check_*.sh e modelos de PR e
#     de issue: copiados de templates/repo, cada um se faltar
#   - repo ja configurado: exige uma branch de trabalho, commita nela e deixa
#     o PR com voce
#   - --atualizar: troca os arquivos de templates/repo que estiverem diferentes
#     do modelo, inclusive os adaptados; revise o diff no PR
#   - commit + push master: versiona o que foi adicionado (antes de ativar
#     core.hooksPath, para os hooks não bloquearem o próprio bootstrap)
#   - branch qa: criada e enviada se ainda não existir
#   - core.hooksPath: ativado se ainda não apontar para .githooks
#   - protect-branches.yml + check-pr-direction.yml: criados se faltarem e,
#     quando novos, adicionados via PR (chore/branch-protection-workflows ->
#     qa -> master) com merge automático via gh
#   - Ao final: imprime tudo que foi pulado (já existia)
# camadas_de_protecao: |
#   checkout local  ->  .githooks/post-checkout      (aviso: branch protegido ou nome inválido)
#   commit local    ->  .githooks/pre-commit          (bloqueia na origem)
#   mensagem        ->  .githooks/commit-msg          (bloqueia fora do padrão)
#   push local      ->  .githooks/pre-push            (bloqueia antes de enviar)
#   push remoto     ->  protect-branches.yml          (reverte se bypass local)
#   PR direction    ->  check-pr-direction.yml        (bloqueia PR fora do fluxo feature->qa->master)
#   PR texto        ->  check-pr-direction.yml        (reprova título e corpo fora do modelo)
#   issue           ->  check-issue.yml               (falha e comenta o que falta)
#
#   Os hooks locais podem ser burlados com --no-verify. O GitHub Actions é a
#   camada que não tem bypass local.
# ---
set -euo pipefail

info() { printf '\033[0;34m[INFO]\033[0m  %s\n' "$*"; }
ok()   { printf '\033[0;32m[OK]\033[0m    %s\n' "$*"; }
skip() { printf '\033[0;33m[SKIP]\033[0m  %s\n' "$*"; }
warn() { printf '\033[0;31m[WARN]\033[0m  %s\n' "$*" >&2; }

atualizar=0
case "${1:-}" in
    "") ;;
    --atualizar) atualizar=1 ;;
    *) warn "Opcao desconhecida: $1 (aceita: --atualizar)"; exit 1 ;;
esac

# Acumula o que foi pulado para o resumo final.
SKIPPED=()
record_skip() { SKIPPED+=("$1"); skip "$1"; }

if ! git rev-parse --git-dir > /dev/null 2>&1; then
    warn "Nao e um repositorio git. Execute dentro de um repo."
    exit 1
fi

tem_remoto() { git remote get-url origin > /dev/null 2>&1; }

branch_base=$(git symbolic-ref --short HEAD 2>/dev/null || echo "master")
if [ "$branch_base" != "master" ]; then
    warn "Branch atual e '$branch_base' (esperado 'master'). O esquema assume master/qa."
fi

# Repo ja configurado: master e qa estao protegidas, entao tudo entra por um
# commit na branch atual e o PR fica com voce.
ja_configurado=0
if [ "$(git config --local core.hooksPath 2>/dev/null || true)" = ".githooks" ]; then
    ja_configurado=1
    case "$branch_base" in
        master|qa)
            warn "Repo ja configurado e '$branch_base' e protegida. Crie uma branch antes:"
            warn "  git switch -c chore/modelos-de-contribuicao"
            exit 1 ;;
    esac
fi

# --atualizar troca arquivos existentes: so com o repo configurado, para tudo
# aparecer no diff de um PR, e sem mudanca pendente que pudesse se perder.
if [ "$atualizar" = "1" ]; then
    if [ "$ja_configurado" = "0" ]; then
        warn "--atualizar exige o repo ja configurado. Se este clone e novo, rode antes:"
        warn "  git config core.hooksPath .githooks"
        exit 1
    fi
    if [ -n "$(git status --porcelain)" ]; then
        warn "--atualizar exige a pasta sem mudancas pendentes. Faca commit ou stash antes."
        exit 1
    fi
fi

# Modelos de contribuicao (commit, PR, issues, validadores): templates/repo no
# dotfiles. Baixados antes de tudo, para falhar aqui e nao no meio do setup.
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
git clone -q --depth 1 "${DOTFILES_REPO:-https://github.com/borges-jorge/dotfiles}" "$tmp/df"
modelos="$tmp/df/templates/repo"

# Copia um arquivo de templates/repo, se ainda nao existir; com --atualizar,
# tambem troca o que estiver diferente do modelo. Retorna 1 se pulou.
instala() {
    if [ -f "$1" ]; then
        if cmp -s "$modelos/$1" "$1"; then
            record_skip "$1 (igual ao modelo)"
            return 1
        fi
        if [ "$atualizar" = "0" ]; then
            record_skip "$1 (diferente do modelo; --atualizar troca)"
            return 1
        fi
        cp "$modelos/$1" "$1"
        ok "$1 atualizado"
        return 0
    fi
    mkdir -p "$(dirname "$1")"
    cp "$modelos/$1" "$1"
    ok "$1 criado"
}

corpo_pr() {
    cat << 'EOF'
## O que entra

- `.github/workflows/`: proteção de master e qa, direção dos PRs, validação de PRs e de issues
- `.github/PULL_REQUEST_TEMPLATE.md` e `.github/ISSUE_TEMPLATE/`: modelos com exemplo

## Evidência

Arquivos copiados de `templates/repo` do dotfiles pelo script de configuração.

## Ainda não entra

Nada, o escopo fecha aqui.
EOF
}

# Labels usadas pelos modelos de issue. Falha nao e fatal: a que ja existe fica.
cria_labels() {
    gh label create chore --color C2E0C6 --description "Manutenção, sem mudar comportamento" || true
    gh label create tech-debt --color FBCA04 --description "Dívida técnica" || true
    gh label create deferred --color C5DEF5 --description "Adiado de propósito" || true
}

# --- 1. Projeto uv --------------------------------------------------------
if [ -f pyproject.toml ]; then
    record_skip "pyproject.toml (projeto uv ja iniciado)"
else
    info "uv init..."
    uv init
    rm -f main.py
    ok "uv init"
fi

# --- 2. Dependencias (so as que faltarem) --------------------------------
for dep in ignr commitizen pre-commit; do
    if grep -qi "$dep" pyproject.toml 2>/dev/null; then
        record_skip "dependencia $dep"
    else
        info "uv add $dep..."
        uv add "$dep"
        ok "dependencia $dep adicionada"
    fi
done

# --- 3. Ambiente virtual --------------------------------------------------
if [ -d .venv ]; then
    record_skip ".venv (ambiente virtual)"
else
    info "uv venv..."
    uv venv
    ok ".venv criado"
fi
uv sync

# --- 4. .gitignore --------------------------------------------------------
if [ -f .gitignore ]; then
    record_skip ".gitignore (mantido; nao regenerado)"
else
    info "gerando .gitignore (ignr -n python)..."
    uv run ignr -n python
    ok ".gitignore criado"
fi
# Garante as entradas essenciais (impede que git add -A versione o .venv).
for entry in ".idea/" ".venv" "__pycache__/" ".env"; do
    if grep -qxF "$entry" .gitignore 2>/dev/null; then
        record_skip ".gitignore entrada '$entry'"
    else
        printf '%s\n' "$entry" >> .gitignore
        ok ".gitignore: '$entry' adicionado"
    fi
done

# Power BI: nunca versionar dados do modelo semantico. O .pbix embute o
# dataset importado; no PBIP o dado fica no cache .abf.
pbi_faltando=()
for entry in "*.pbix" "*.abf" "**/.pbi/localSettings.json"; do
    if grep -qxF "$entry" .gitignore 2>/dev/null; then
        record_skip ".gitignore entrada '$entry'"
    else
        pbi_faltando+=("$entry")
    fi
done
if [ "${#pbi_faltando[@]}" -gt 0 ]; then
    printf '\n## Power BI - nunca versionar dados do modelo semantico\n' >> .gitignore
    for entry in "${pbi_faltando[@]}"; do
        printf '%s\n' "$entry" >> .gitignore
        ok ".gitignore: '$entry' adicionado"
    done
fi

# O .gitignore nao afeta o que ja esta versionado: tira esses arquivos do
# indice (a copia local fica). O historico antigo continua com o dado.
if [ -n "$(git ls-files -- '*.pbix' '*.abf' '*/.pbi/localSettings.json')" ]; then
    warn "dados do Power BI estavam versionados; removendo do indice:"
    git ls-files -- '*.pbix' '*.abf' '*/.pbi/localSettings.json' >&2
    git ls-files -z -- '*.pbix' '*.abf' '*/.pbi/localSettings.json' | xargs -0 git rm -q --cached --
    warn "o historico ainda contem esses arquivos. Para apagar de todos os commits:"
    warn "  git filter-repo --invert-paths --path-glob '*.abf' --path-glob '*.pbix'"
fi

# --- 5. .pre-commit.yaml --------------------------------------------------
if [ -f .pre-commit.yaml ]; then
    record_skip ".pre-commit.yaml"
else
    cat << 'EOF' > .pre-commit.yaml
repos: # See more at https://pre-commit.com/
-   repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.5.0
    hooks:
    -   id: check-yaml
-   repo: https://github.com/psf/black
    rev: 23.12.1
    hooks:
    -   id: black
-   repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.5.0
    hooks:
    -   id: check-added-large-files
        args: ['--maxkb=500']
-   repo: https://github.com/commitizen-tools/commitizen
    rev: v3.13.0
    hooks:
      - id: commitizen
        stages: [commit-msg]
EOF
    ok ".pre-commit.yaml criado"
fi

# --- 6. .githooks/ (cada hook so se faltar) ------------------------------
mkdir -p .githooks

if [ -f .githooks/pre-commit ]; then
    record_skip ".githooks/pre-commit"
else
    cat << 'EOF' > .githooks/pre-commit
#!/usr/bin/env bash
protected='^(master|qa)$'
branch=$(git symbolic-ref --short HEAD 2>/dev/null)

if printf '%s' "$branch" | grep -Eq "$protected"; then
    printf 'pre-commit BLOCKED: commits diretos em %s nao sao permitidos.\n' "$branch" >&2
    printf 'Crie um feature branch:  git switch -c feature/<nome>\n' >&2
    exit 1
fi
EOF
    ok ".githooks/pre-commit criado"
fi

if [ -f .githooks/pre-push ]; then
    record_skip ".githooks/pre-push"
else
    cat << 'EOF' > .githooks/pre-push
#!/usr/bin/env bash
protected='^refs/heads/(master|qa)$'
blocked=0

while read -r _local_ref _local_sha remote_ref _remote_sha; do
  if printf '%s' "$remote_ref" | grep -Eq "$protected"; then
    printf 'pre-push BLOCKED: %s e PR-only (master/qa).\n' "$remote_ref" >&2
    printf 'Abra um PR:  gh pr create --base %s\n' \
      "$(printf '%s' "$remote_ref" | sed -E 's#refs/heads/##')" >&2
    blocked=1
  fi
done

exit "$blocked"
EOF
    ok ".githooks/pre-push criado"
fi

for arquivo in .githooks/post-checkout .githooks/commit-msg .gitmessage \
    scripts/check_subject.sh scripts/check_body.sh; do
    instala "$arquivo" || true
done

chmod +x .githooks/pre-commit .githooks/pre-push .githooks/post-checkout \
    .githooks/commit-msg scripts/check_subject.sh scripts/check_body.sh 2>/dev/null || true

# --- 7. Commit + push do que foi adicionado (antes do hooksPath) ---------
git add -A
# No /mnt/c (WSL) o git ignora o chmod: grava o bit de execucao no indice.
git add --chmod=+x .githooks/pre-commit .githooks/pre-push .githooks/post-checkout \
    .githooks/commit-msg scripts/check_subject.sh scripts/check_body.sh
if git diff --cached --quiet; then
    record_skip "commit (nada novo para versionar)"
else
    git commit -m "chore: retrofit uv + branch protection config"
    ok "mudancas commitadas"
    if tem_remoto; then
        git push -u origin "$branch_base" \
            || warn "push em $branch_base falhou (protecao ja ativa?); envie via PR."
    fi
fi

# --- 8. Branch qa ---------------------------------------------------------
if git show-ref --verify --quiet refs/heads/qa \
   || ( tem_remoto && git ls-remote --exit-code --heads origin qa > /dev/null 2>&1 ); then
    record_skip "branch qa"
else
    git checkout -b qa
    tem_remoto && git push -u origin qa || true
    git checkout "$branch_base"
    ok "branch qa criada"
fi

# --- 9. core.hooksPath ----------------------------------------------------
if [ "$(git config --local core.hooksPath 2>/dev/null || true)" = ".githooks" ]; then
    record_skip "core.hooksPath (ja aponta para .githooks)"
else
    git config core.hooksPath .githooks
    ok "core.hooksPath ativado"
fi
git config commit.template .gitmessage

# --- 10. Workflows (criados se faltarem; landados via PR se novos) --------
mkdir -p .github/workflows
wf_novo=0

if [ -f .github/workflows/protect-branches.yml ]; then
    record_skip ".github/workflows/protect-branches.yml"
else
    cat << 'EOF' > .github/workflows/protect-branches.yml
name: protect-branches

on:
  push:
    branches: [master, qa]

jobs:
  revert-direct-push:
    runs-on: ubuntu-latest
    permissions:
      contents: write
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 2
          token: ${{ secrets.GITHUB_TOKEN }}
      - name: revert if not PR merge
        run: |
          MSG=$(git log -1 --pretty=%s)
          if ! echo "$MSG" | grep -qE '^Merge pull request #'; then
            echo "::error::Push direto detectado em $(git branch --show-current). Use um PR."
            git config user.email "github-actions[bot]@users.noreply.github.com"
            git config user.name "github-actions[bot]"
            git revert HEAD --no-edit
            git push
            exit 1
          fi
EOF
    wf_novo=1
    ok "protect-branches.yml criado"
fi

for arquivo in .github/workflows/check-pr-direction.yml \
    .github/workflows/check-issue.yml \
    .github/PULL_REQUEST_TEMPLATE.md \
    .github/ISSUE_TEMPLATE/bug.md \
    .github/ISSUE_TEMPLATE/chore.md \
    .github/ISSUE_TEMPLATE/tech-debt.md; do
    if instala "$arquivo"; then wf_novo=1; fi
done

if [ "$wf_novo" = "1" ] && [ "$ja_configurado" = "1" ]; then
    git add .github
    git commit -m "ci: add contribution templates and checks"
    ok "modelos commitados em $branch_base; abra o PR para qa"
elif [ "$wf_novo" = "1" ] && tem_remoto; then
    # qa esta protegida: os workflows entram por uma branch chore/ + PR.
    # Merge com --merge (nunca squash/rebase): "Merge pull request #" e o
    # formato que o protect-branches.yml aceita sem reverter.
    info "adicionando workflows via PR (chore -> qa -> master)..."
    git checkout -b chore/branch-protection-workflows
    git add .github
    git commit -m "ci: add branch protection workflows"
    git push -u origin chore/branch-protection-workflows
    gh pr create --base qa --head chore/branch-protection-workflows \
        --title "ci: add branch protection workflows" --body "$(corpo_pr)" \
        || warn "gh pr create (->qa) falhou (PR ja existe?)"
    gh pr merge chore/branch-protection-workflows --merge --delete-branch \
        || warn "gh pr merge (chore->qa) falhou"
    git checkout qa
    git pull --ff-only origin qa
    git branch -D chore/branch-protection-workflows 2>/dev/null || true
    gh pr create --base master --head qa \
        --title "ci: add branch protection workflows" --body "$(corpo_pr)" \
        || warn "gh pr create (->master) falhou (PR ja existe?)"
    gh pr merge qa --merge || warn "gh pr merge (qa->master) falhou"
    git fetch origin master:master
    git checkout "$branch_base" 2>/dev/null || true
    ok "workflows adicionados via PR"
elif [ "$wf_novo" = "0" ]; then
    record_skip "fluxo de PR dos workflows (workflows ja presentes)"
fi

if tem_remoto; then cria_labels; fi

# --- Resumo ---------------------------------------------------------------
printf '\nRetrofit concluido.\n'
if [ "${#SKIPPED[@]}" -eq 0 ]; then
    printf 'Nada foi pulado — tudo foi criado do zero.\n'
else
    printf '\nNao criado (ja existia):\n'
    for item in "${SKIPPED[@]}"; do
        printf '  - %s\n' "$item"
    done
fi
