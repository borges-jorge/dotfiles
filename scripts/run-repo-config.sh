#!/usr/bin/env bash
# ---
# description: >
#   Script de configuração de repositório Python com uv, hooks de qualidade
#   de código e branch protection. Deve ser executado dentro do repo já
#   criado e clonado via `gh repo create`.
# uso: |
#   curl -fsSL https://raw.githubusercontent.com/borges-jorge/dotfiles/master/scripts/run-repo-config.sh | bash
# o_que_faz:
#   - uv init: Cria estrutura do projeto
#   - uv add: Adiciona ignr, commitizen, pre-commit
#   - ignr -n python: Gera .gitignore completo para Python, mais as regras
#     de Power BI que impedem versionar dados do modelo semantico
#     (*.pbix, *.abf, **/.pbi/localSettings.json)
#   - .pre-commit.yaml: check-yaml, black, large-files, commitizen
#   - .githooks/pre-commit, pre-push, post-checkout: bloqueiam commit/push
#     direto em master/qa e avisam sobre convenção de nome de branch
#   - .gitmessage, .githooks/commit-msg e scripts/check_*.sh: modelo de commit
#     com exemplo e validacao do assunto
#   - .github/PULL_REQUEST_TEMPLATE.md e ISSUE_TEMPLATE/: modelos com exemplo
#   - bootstrap master/qa: commita o setup, envia ao remoto e só então
#     ativa core.hooksPath
#   - protect-branches.yml + check-pr-direction.yml: adicionados via PR
#     (chore/branch-protection-workflows -> qa -> master), com merge
#     automático via gh, terminando com checkout em qa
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

# Modelos de contribuicao (commit, PR, issues, validadores): templates/repo no
# dotfiles. Baixados antes de tudo, para falhar aqui e nao no meio do setup.
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
git clone -q --depth 1 "${DOTFILES_REPO:-https://github.com/borges-jorge/dotfiles}" "$tmp/df"
modelos="$tmp/df/templates/repo"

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
    gh label create delivery:prd --color 5319E7 --description "Validado: entrega por PRD, no ciclo do SDD" || true
    gh label create delivery:simple --color C5DEF5 --description "Validado: PR direto, sem PRD" || true
}

uv init

rm -f main.py

uv add ignr commitizen pre-commit

uv venv

uv sync

source .venv/bin/activate

# uv init já cria um .gitignore minimo; remove antes pra ignr nao cair no
# prompt interativo de overwrite (que quebra com EOF quando rodado via
# curl | bash, sem stdin).
rm -f .gitignore
ignr -n python

cat << 'EOF' >> .gitignore
.idea/

## Power BI - nunca versionar dados do modelo semantico
# .pbix embute o dataset importado; no PBIP o dado fica no cache .abf
*.pbix
*.abf
# configuracao local da maquina (credenciais/bindings), nao e definicao do projeto
**/.pbi/localSettings.json
EOF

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

mkdir -p .githooks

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


cp "$modelos"/.githooks/* .githooks/
mkdir -p scripts
cp "$modelos"/scripts/* scripts/
cp "$modelos/.gitmessage" .gitmessage

chmod +x .githooks/pre-commit .githooks/pre-push .githooks/post-checkout \
    .githooks/commit-msg scripts/check_subject.sh scripts/check_body.sh

# Commits de master enviados antes de .github/workflows existir e antes
# de core.hooksPath ser ativado: protect-branches.yml ainda nao existe
# nessa ref, entao o push nao aciona o workflow.
git add .python-version pyproject.toml uv.lock
git commit -m "chore: setup python project with uv"

git add .gitignore
git commit -m "chore: add gitignore"

git add README.md
git commit -m "docs: add project readme"

git add .pre-commit.yaml
git commit -m "chore: configure pre-commit hooks"

git add .gitmessage
# No /mnt/c (WSL) o git ignora o chmod: grava o bit de execucao no indice.
git add --chmod=+x .githooks/pre-commit .githooks/pre-push .githooks/post-checkout \
    .githooks/commit-msg scripts/check_subject.sh scripts/check_body.sh
git commit -m "chore: add git hooks and commit message template"

# Pushes nao-fatais: se o remoto faltar ou recusar, o script segue e ainda
# ativa o core.hooksPath (a proteção local nao pode depender do push remoto).
git push -u origin master || echo "AVISO: push em master falhou; siga via PR."

git checkout -b qa
git push -u origin qa || echo "AVISO: push em qa falhou; siga via PR."

# Ativa a proteção local: commits/pushes diretos passam a ser bloqueados.
# Feito apos os pushes (para nao bloquear o push inicial de master/qa) e
# sempre alcancado, mesmo que os pushes acima falhem.
git config core.hooksPath .githooks
git config commit.template .gitmessage

mkdir -p .github/workflows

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

cp -r "$modelos"/.github/. .github/

# qa esta protegida (core.hooksPath ativo): os workflows entram por uma
# branch chore/ + PR. Merge com --merge (nunca squash/rebase): "Merge
# pull request #" e o formato de mensagem que o protect-branches.yml
# aceita sem reverter.
git checkout -b chore/branch-protection-workflows
git add .github
git commit -m "ci: add branch protection workflows"
git push -u origin chore/branch-protection-workflows

gh pr create --base qa --head chore/branch-protection-workflows \
    --title "ci: add branch protection workflows" --body "$(corpo_pr)"
gh pr merge chore/branch-protection-workflows --merge --delete-branch

git checkout qa
git pull --ff-only origin qa
git branch -D chore/branch-protection-workflows 2>/dev/null || true

# Propaga o mesmo conteudo (agora com os workflows) de qa para master.
gh pr create --base master --head qa \
    --title "ci: add branch protection workflows" --body "$(corpo_pr)"
gh pr merge qa --merge

git fetch origin master:master

cria_labels

printf '\nmaster e qa configurados e sincronizados com o remoto.\n'
