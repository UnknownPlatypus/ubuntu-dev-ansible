---
name: discover
description: Use when performing monthly tool audit of ubuntu-dev-ansible, checking for deprecated or redundant developer tools, or discovering new CLI tools that fit the dev profile
---

# Tool Discovery

## Overview

Monthly audit and discovery sweep for the ubuntu-dev-ansible repo. Two phases: (1) audit installed tools for deprecation, redundancy, and suboptimal installs, (2) discover new tools matching the user's dev profile. Always complete audit before discovery — audit results inform what gaps exist.

## When to Use

- Monthly tool audit cycle
- Suspecting a tool is deprecated or superseded
- Looking for new CLI tools to add to the setup
- Checking for redundant installations across package managers (e.g. same tool in both brew and uv)

## User Profile

- Primary work: Python/Django web development
- Side work: Open-source maintenance & contributions (ruff, django, shellcheck, pre-commit ecosystem)
- Tool preferences: Rust-rewritten CLI tools, modern Python tooling, TUI interfaces, brew/uv/cargo-installable
- Setup: Ubuntu machines provisioned via this ansible repo

## Step 1 — Build Tool Inventory

Read these files to build a complete inventory of every tool currently installed:

- `roles/thibaut/vars/main.yml` — tool lists: `thibaut_apt_packages`, `thibaut_deb_packages`, `thibaut_brew_packages`, `thibaut_script_installs`, `thibaut_uv_tools`
- `roles/thibaut/tasks/installs.yml` — Rust toolchains, Podman Desktop (Flathub) and the custom installers it imports from `roles/thibaut/tasks/packages/*.yml`

Rust dev tools (cargo-nextest, cargo-insta, …) go through brew, there is no cargo list.

Extract every tool name and its install method. Present a brief summary:

- Total tool count
- Breakdown by install method (apt: N, deb: N, brew: N, script: N, uv: N, custom: N)

## Step 2 — Audit Current Setup

Analyze the installed tools for issues. Use batched parallel WebSearch calls (issue multiple searches in one tool-call block).

**Search categories** (skip categories with no installed tools):

- CLI replacements & shell productivity
- Git & version control workflow
- Python/Django development
- Code quality & formatting
- Containers & DevOps
- Monitoring & debugging
- Security & networking
- AI/LLM tooling

**Budget:** ~2 searches per relevant category (~12-16 total).

**Example search queries:**

- "best modern CLI tools 2025 2026" (cross-reference what's installed)
- "deprecated python developer tools" (check for staleness)
- "[specific-tool] deprecated alternative replacement" (for tools that seem old)
- "duplicate overlapping CLI tools" (find redundancies)

**Flag these issue types:**

- **Deprecated:** tool is no longer maintained or archived
- **Superseded:** a clearly better tool now exists for the same purpose
- **Redundant:** two installed tools do the same thing (check both brew and uv lists for duplicates)
- **Suboptimal install:** tool is available via a simpler/faster package manager than currently used, e.g. a brew tool whose project publishes its own build on PyPI belongs in uv
- **Renamed/moved:** tool has changed names or repos

**For each finding, record:**

- Tool name
- Status (deprecated / superseded / redundant / suboptimal install / renamed)
- What's currently installed and how
- Recommendation
- Source link

**Calibration — the kind of findings you should catch:**

- lychee and typos-cli were installed via both brew AND uv (redundant — kept a single install of each)
- aoe and herdr were both installed as AI coding agent session managers (redundant — dropped aoe)

These were real issues in past configs, now fixed. Use them as a baseline for the level of analysis expected.

Known exceptions, accepted as-is: djade + djangofmt (the user benchmarks djangofmt against djade), caprine (still works for the user despite the messenger.com shutdown).

## Step 3 — Discover New Tools

Complete the audit phase fully before starting discovery, since audit results inform what to suggest — no point recommending a tool if the audit already flagged a better alternative in that space.

First, read the discard log at `discarded.md` — tools the user rejected in previous runs. Everything on it is off the table for suggestions.

Search for new tools that fit the user profile but aren't installed. Use batched parallel WebSearch calls.

**Budget:** ~2 searches per category (~16 total). Prioritize categories where the current setup has fewer tools — that's where gaps are most likely.

**Example search queries:**

- "best new CLI tools 2025 2026"
- "trending rust CLI tools github"
- "new python developer tools 2025 2026"
- "modern git workflow tools"
- "django developer tools 2025 2026"
- "best terminal TUI tools"
- "new devops CLI tools"
- "AI coding tools CLI 2025 2026"

**Filter criteria — only suggest tools that:**

- Are NOT already installed (check against the inventory)
- Are NOT in the discard log (`discarded.md`) — the user already rejected these
- Are actively maintained (recent commits, not archived)
- Match user style: Rust CLIs, modern Python tooling, TUI interfaces, installable via uv/brew/cargo
- Have reasonable maturity (not a weekend project — look for >500 GitHub stars or established reputation)
- Complement existing tools without significant overlap

**For each suggestion, record:**

- Tool name and one-line description
- Category
- Why it fits this specific setup (reference existing tools it complements)
- Install method (brew / uv / cargo / apt / custom)
- Popularity signal (GitHub stars, last release date)
- Link to repo or homepage

**Target:** 5-15 quality suggestions. Quality over quantity.

**Calibration — the kind of tools you should find:**

- zoxide (smart cd replacement) — complements fzf and atuin
- delta (syntax-highlighting git diff pager) — pairs with bat/ripgrep
- lazygit (git TUI) — sibling of lazydocker which is already installed

These are examples of real gaps in the current setup. Use them as a baseline for fit and quality.

## Step 4 — Present Merged Report

Combine audit and discovery results into a single report:

```
## Tool Discovery Report — [today's date]

### Summary
- Audit: N findings (N deprecated, N superseded, N redundant, N suboptimal, N renamed)
- New tools: N suggestions across N categories

---

### Audit Findings

#### [Issue Type]

##### [Tool Name]
- **Status:** ...
- **Current:** ...
- **Recommendation:** ...
- **Source:** ...

(group by issue type, only show sections with findings)

---

### New Discoveries

#### [Category Name]

##### [Tool Name] — one-line description
- **Why it fits you:** ...
- **Install method:** ...
- **Popularity:** ...
- **Link:** ...

(group by category, only show categories with suggestions)
```

**Handling sparse results:** If web searches return nothing useful for a category, skip that category in the report. If an entire phase produces no results, still present the other phase. Never fail silently — always present whatever you found.

After presenting the report, ask:

> "Which tools would you like me to add? Which should I discard (never suggest again)? Which audit recommendations should I act on? You can reference them by name or number."

## Step 5 — Implement Selected Changes

For each tool the user selects:

### Simple package additions

Add to the appropriate list in `roles/thibaut/vars/main.yml`:

- **apt:** Add to `thibaut_apt_packages` with a comment describing the tool
- **deb:** Add to `thibaut_deb_packages` with a `name` and a `url` that always points to the latest `.deb`
- **uv:** preferred over brew whenever the project publishes the CLI on PyPI itself (its own CI uploads the wheels, at the same version as brew). Add to `thibaut_uv_tools` as `- name: toolname # description`
- **brew:** only when there is no such PyPI build. Add to `thibaut_brew_packages` with a comment describing the tool (also for Rust/cargo tools)
- **official install.sh:** Add to `thibaut_script_installs` with `url`, `sha256: TODO` right below it, `update_cmd` if the tool self-updates, and `tag: llm` if it needs a GPU, then run `just pin-installers` to fill in the hash

Maintain alphabetical order within each section. Match the existing comment style.

### Custom installers

Only when none of the lists above fit. Create `roles/thibaut/tasks/packages/<tool-name>.yml`, e.g. GitHub release tracking: fetch the latest version from the GitHub API, compare with the installed version, download if different.

Always use `changed_when` to track actual changes.

Then add the include to `roles/thibaut/tasks/installs.yml`:

```yaml
- name: Install <tool-name>
  ansible.builtin.import_tasks: packages/<tool-name>.yml
  tags:
    - <tool-name>
```

### Dotfiles / config

If the tool needs configuration:

Create the config file at its path relative to `~` under `roles/thibaut/files/home/` (e.g. `home/.config/<tool>/config.toml`). `roles/thibaut/tasks/system/dotfiles.yml` copies that whole tree into `~`.

### Removals (for redundancy fixes)

Remove the tool from the appropriate list in `roles/thibaut/vars/main.yml`.
The playbook never uninstalls, so also give the user the matching `brew uninstall` or `uv tool uninstall` command.

### Record discards

Append every tool the user chose to discard as a row in the discard log at `discarded.md`, sorted by tool name:

| Tool | Category | Reason | Date |

Use today's date. Record the user's reason if given, otherwise `not selected`. Step 3 reads this log, so a discarded tool never resurfaces.

Completion criterion: every tool the user discarded has a matching row in `discarded.md`.

### Bashrc updates

If the tool needs PATH or env var additions, edit the `block:` content of the existing `blockinfile` task in `roles/thibaut/tasks/system/dotfiles.yml` (marker: `# {mark} ANSIBLE MANAGED BLOCK: tools`). Do not add a second `blockinfile` task.

### Important

- Do NOT auto-commit. Leave all changes for the user to review.
- Do NOT run the ansible playbook.
- Present a summary of all changes made at the end.
