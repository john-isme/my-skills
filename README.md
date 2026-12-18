# my-skills

Personal Claude Code skills, portable across machines.

## Skills

| Skill | What it does |
|---|---|
| `architect` | Lock down interfaces, data types, module boundaries, and contracts before writing cross-function code. |
| `arena` | Explore multiple approaches in parallel and synthesize the strongest parts into one solution. |
| `benchmark-checklist` | Audit a benchmark claim or number before trusting or reporting it. |
| `codebase-design` | Shared vocabulary and principles for designing deep modules, seams, and testable interfaces. |
| `brain-storm` | For a new requirement, map the affected platforms, how they integrate, and acceptance criteria for each. |
| `blast-radius` | Identify what a seemingly small change can break and prove impact by running real code, tests, or checks. |
| `component-map` | Find repeated raw UI blocks (e.g. `<button style>`), group them into reusable components, and register them so new UI reuses them. |
| `feature-map` | Map user-facing features, entry points, routes/UI selectors, key flows, and related files/tests. |
| `improve-codebase-architecture` | Scan a codebase for deepening opportunities, present them as a visual HTML report, then grill through the one you pick. |
| `how` | Explain how a part of the system works by tracing actual code execution paths. |
| `interrogate` | Stress-test a diff or change adversarially, keeping only proven issues. |
| `swarm` | Split work into independent sub-tasks across parallel agents and merge into one report. |
| `tdd` | Write a failing test first, verify it fails for the right reason, then implement until tests pass. |
| `unslop` | Remove unnecessary complexity, fluff, vague claims, and unverified statements. |
| `why` | Explain why code is written a certain way from git history and PR/commit context. |

`feature-map`, `component-map` and `brain-storm` are original; `codebase-design` and `improve-codebase-architecture` are copied from [mattpocock/skills](https://github.com/mattpocock/skills/tree/main/skills/engineering); the rest are condensed adaptations of skills from [pstack](https://github.com/poteto) by poteto.

## Install / update (choose which skills)

```bash
git clone <this-repo> ~/Work/personal/my-skills
cd ~/Work/personal/my-skills

./install.sh list            # status of every skill: new / update / ok / linked
./install.sh                 # interactive: pick by number, name, 'all' or 'changed'
./install.sh why tdd 3       # add/update only these (names or list numbers)
./install.sh --changed       # add/update only skills that are new or differ
./install.sh --all           # everything
./install.sh --link why      # symlink instead of copy, so repo edits apply live
./install.sh --force why     # reinstall even if already up to date
```

Skills that are already up to date are skipped. Before an installed skill is replaced, it is backed up to
`~/.claude/skills-backup/<timestamp>/<name>`, outside the skills folder so Claude doesn't load it twice.
Set `CLAUDE_SKILLS_DIR` to install somewhere else (e.g. a project's `.claude/skills`).

## Add / update a skill in this repo

Edited a skill in `~/.claude/skills` or made a new one? Copy it back into the repo:

```bash
./install.sh save why          # update the repo copy
./install.sh save my-new-skill # add a new skill to the repo (then add a row to the table above)
```

## Layout

```
skills/<name>/SKILL.md   one folder per skill (frontmatter: name, description)
install.sh               installer
```
