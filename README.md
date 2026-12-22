# dotfiles

Configurações pessoais de desenvolvimento. Scripts e configs organizados por categoria.

## Estrutura

| Pasta | Conteúdo |
|-------|---------|
| `scripts/` | Scripts executáveis de setup |
| `templates/repo/` | Modelos de commit, PR e issue, com validadores, que os scripts de setup instalam em cada repositório |
| `git/` | Configurações globais do git |
| `shell/` | Aliases, funções e variáveis de ambiente |
| `config/` | Configurações de ferramentas diversas |
| `claude/` | Configurações globais do Claude Code (settings, hooks, skills) |

## Uso rápido

### Configurar novo repositório Python

```bash
gh repo create meu-projeto --private --clone
cd meu-projeto
curl -fsSL https://raw.githubusercontent.com/<user>/dotfiles/main/scripts/run-repo-config.sh | bash
```

### Configurar Claude Code numa nova máquina

```bash
curl -fsSL https://raw.githubusercontent.com/borges-jorge/dotfiles/master/scripts/setup-claude.sh | bash
```

Aplica `claude/settings.json`, o hook `block-ai-coauthor`, a linha de status (`claude/statusline.sh`) e as skills em `~/.claude`.

A linha de status mostra modelo e esforço, contexto, limites da sessão e da semana, conta, cache e custo estimado.
