# Understanding the `ansible/` Directory (Beginner's Guide)

> **Purpose of this document:** A self-contained, beginner-friendly reference covering Ansible's core concepts and terminology, followed by how Ansible works in this dotfiles repository — specifically [`ansible.cfg`](../ansible/ansible.cfg), [`inventory.ini`](../ansible/inventory.ini), and [`site.yml`](../ansible/site.yml). Written both as a personal memory refresher and as documentation for anyone new to Ansible browsing this repo.

---

## Core Ansible Concepts & Terms

If you are brand new to Ansible (or coming back after a few months), start here. These are the foundational terms you will see throughout Ansible docs and this repository.

### Foundational Ideas

- **Control Node**: The machine where Ansible is installed and where you run `ansible-playbook`.
- **Managed Node (Host)**: A target machine that Ansible configures. Normally these are remote Linux servers reached over SSH; in this repo, the control node and managed node are the **same machine (`localhost`)**.
- **Agentless**: Ansible does not require a background daemon or agent running on managed nodes — only Python and a connection method (SSH for remote hosts, or direct local execution for `localhost`).
- **Declarative & Idempotent**: Instead of imperative shell scripts (*"run step 1, then step 2"*), you declare the **desired end state** (*"ensure package X is installed"*). Ansible inspects the current state first and only applies changes when something is missing or out of sync. Running the same playbook twice produces the same final state — the second run reports tasks as `ok` (green) instead of `changed` (yellow).

### The Building Blocks (Biggest to Smallest)

```text
Playbook (site.yml)
 └── Play (maps target Hosts from Inventory to work)
      ├── pre_tasks / tasks / post_tasks
      │    └── Task (one step calling a Module)
      └── Roles (reusable folders, e.g. roles/hyprland/)
           └── Task (calls a Module from a Collection)
```

- **Inventory** (`inventory.ini`): The list of managed hosts (optionally organized into `[groups]`) and how Ansible should connect to them.
- **Playbook** (`site.yml`): A YAML file containing one or more plays that define the end-to-end configuration you want to apply.
- **Play**: A single top-level item inside a playbook that binds target hosts (`hosts: localhost`) to the `pre_tasks`, `roles`, `tasks`, and `post_tasks` to run on them.
- **Role** (`roles/<name>/`): A self-contained directory that groups related tasks (and optionally its own default variables, files, templates, or handlers). When a playbook includes a role, Ansible automatically executes `roles/<name>/tasks/main.yml`.
- **Task**: A single step inside a play or role (e.g., *"install a package"*, *"edit an INI setting"*). Each task calls one **module**.
- **Module**: The executable unit (usually Python) that performs the actual work on the host — for example, `ansible.builtin.dnf` (manage Fedora packages), `ansible.builtin.file` (manage files/symlinks), or `community.general.dconf` (manage GNOME settings).
- **Collection** (`requirements.yml`): A packaged bundle of extra modules and plugins distributed through **Ansible Galaxy** (Ansible's package registry). Built-in modules live in `ansible.builtin`; community-maintained modules (like `copr`, `dconf`, `flatpak`, and `ini_file`) live in collections such as `community.general`.

### Data, Control Flow & Runtime Concepts

- **Variables & Jinja2 (`{{ ... }}`)**: Reusable data (package lists, paths, feature toggles) kept separate from task logic — for example in `group_vars/all.yml`, or overridden on the fly with `-e key=value`. Variables are interpolated in YAML using Jinja2 syntax like `{{ target_user }}`.
- **Facts (`ansible_facts`)**: System metadata Ansible automatically discovers about each host before running tasks (OS distribution, version, hostname, architecture, etc.).
- **Conditionals, Loops & `register`**:
  - `when:` runs a task only if an expression evaluates to true.
  - `loop:` repeats a task over a list of values (referenced as `{{ item }}`).
  - `register:` stores a task's result in a variable so later tasks can inspect it.
- **Handlers**: Special tasks that run only when another task reports `changed` and explicitly triggers them via `notify:` (commonly used to reload or restart a service once at the end of a play).
- **Become (`become: true` / `-K` / `--ask-become-pass`)**: Ansible's term for privilege escalation (`sudo`), letting a playbook run as your regular user by default and elevate only on tasks that need `root`.
- **Tags (`--tags`)**: Labels attached to roles or tasks so you can run just a subset of a playbook (e.g., `--tags hyprland`). The built-in `always` tag ensures critical tasks (like safety checks) run even when filtering by tag.
- **Check Mode (`--check`)**: Dry-run mode where Ansible previews what *would* change without modifying the machine (for modules that support it; often paired with `--diff`).

---

## The 30-Second Mental Model

With those concepts in mind, here is how Ansible is wired up in **this** repository — targeting just one machine: **your local Fedora workstation**.

When you run `ansible-playbook site.yml` from inside `ansible/`, here is how the core files work together:

```text
  You run:  cd ansible && ansible-playbook site.yml --ask-become-pass
                                    │
        ┌───────────────────────────┼───────────────────────────┐
        ▼                           ▼                           ▼
  ansible.cfg                 inventory.ini             group_vars/all.yml
  "How should the Ansible     "WHICH machines are       "What variables &
   CLI behave?"                we configuring?"          package lists apply?"
        │                     (Just localhost,          (Loaded automatically
        │                      without SSH)              for all hosts)
        └───────────────────────────┬───────────────────────────┘
                                    ▼
                                 site.yml
                      "WHAT should happen, and in
                       what order?" (Main playbook)
                                    │
        ┌───────────────┬───────────┴───────────┬───────────────┐
        ▼               ▼                       ▼               ▼
   pre_tasks         roles/                 (in order)      post_tasks
  (OS & user      1. fedora_base            4. gnome        (Final manual
   safety         2. packages               5. hyprland      reminders)
   checks)        3. dotfiles
```

---

## 1. `ansible.cfg` — Ansible's Settings File

[`ansible/ansible.cfg`](../ansible/ansible.cfg) configures **how the `ansible-playbook` program itself behaves** when you run it. Without it, you would have to pass extra flags on the command line every single time (like `-i inventory.ini`) or live with less readable terminal output.

> **Important gotcha:** Ansible automatically looks for an `ansible.cfg` file in your **current working directory**.
> - If you run `cd ansible && ansible-playbook site.yml`, Ansible reads `ansible/ansible.cfg` automatically (so you don't need `-i inventory.ini`).
> - If you run from the repo root (`ansible-playbook -i ansible/inventory.ini ansible/site.yml`), Ansible does **not** see `ansible/ansible.cfg` unless you pass `ANSIBLE_CONFIG=ansible/ansible.cfg` or `cd ansible` first.

### Line-by-Line Breakdown

Here is the entire [`ansible/ansible.cfg`](../ansible/ansible.cfg):

```ini
[defaults]
verbosity = 1
inventory = ./inventory.ini
roles_path = ./roles
stdout_callback = ansible.builtin.default
result_format = yaml
interpreter_python = auto_silent
retry_files_enabled = false
gathering = smart

[privilege_escalation]
become_method = sudo
```

| Setting | What it does | Why we set it |
| --- | --- | --- |
| `[defaults]` | Section header for general Ansible settings. | Standard INI section required by Ansible. |
| `verbosity = 1` | Equivalent to always passing `-v` on the command line. | Shows slightly more detail for each task (like output messages) without flooding your screen. |
| `inventory = ./inventory.ini` | Tells Ansible where to find the list of target machines by default. | Lets you run `ansible-playbook site.yml` instead of `ansible-playbook -i inventory.ini site.yml`. |
| `roles_path = ./roles` | Tells Ansible where to look for reusable role folders (`fedora_base`, `packages`, etc.). | Ensures Ansible finds our local `ansible/roles/` directory cleanly. |
| `stdout_callback = ansible.builtin.default` | Selects the plugin that formats terminal output. | Standard built-in output plugin (used together with `result_format`). |
| `result_format = yaml` | Formats task output/errors as readable multi-line YAML instead of a cramped single-line JSON blob. | Makes debugging failed tasks dramatically easier to read. |
| `interpreter_python = auto_silent` | Lets Ansible auto-detect the system's Python interpreter (`python3`) without printing a noisy discovery warning every run. | Ansible runs Python modules under the hood; this avoids harmless boilerplate warnings. |
| `retry_files_enabled = false` | Stops Ansible from creating `site.retry` files on disk whenever a run fails. | Keeps the Git working tree clean from temporary `.retry` clutter. |
| `gathering = smart` | Tells Ansible to collect system "facts" (OS name, distro version, CPU, etc.) only if not already cached. | Avoids redundant fact-gathering overhead while keeping OS checks fast. |
| `[privilege_escalation]` | Section header controlling how Ansible becomes `root` when a task needs admin rights. | Separates privilege settings from general defaults. |
| `become_method = sudo` | Uses `sudo` (rather than `su`, `doas`, etc.) whenever a task has `become: true`. | Standard privilege escalation method on Fedora. |

---

## 2. `inventory.ini` — The List of Target Machines

In Ansible, an **inventory** is simply the list of computers ("hosts") that Ansible is allowed to manage, optionally organized into `[groups]`.

In a company datacenter, an `inventory.ini` might look like this:

```ini
[webservers]
web1.example.com
web2.example.com

[databases]
db1.example.com
```

Even though this dotfiles repo only configures **your own computer**, Ansible still requires an inventory to know *what* to run against and *how* to connect to it.

### Line-by-Line Breakdown

Here is the entire [`ansible/inventory.ini`](../ansible/inventory.ini):

```ini
[local]
localhost ansible_connection=local
```

- **`[local]`** — Defines a host group named `local`. Groups are written in square brackets; any hosts listed below belong to that group.
- **`localhost`** — The hostname of the machine to configure (meaning *this* computer).
- **`ansible_connection=local`** — The key trick for local dotfiles! By default, Ansible tries to connect to every host over **SSH** (even `localhost`). Setting `ansible_connection=local` tells Ansible: *"Don't use SSH — just execute tasks directly in the local shell."*

### How `inventory.ini` Connects to `group_vars/all.yml`

Notice there is a folder called `ansible/group_vars/` containing [`all.yml`](../ansible/group_vars/all.yml), yet nothing in `site.yml` explicitly imports it. Why does it still work?

In Ansible, **`all` is a special built-in group** that automatically includes every host in your inventory (including `localhost`). Whenever Ansible loads `inventory.ini`, it automatically looks for `group_vars/all.yml` next to it and loads all those variables (`hyprland_packages`, `stow_packages`, `system_hostname`, etc.) into memory for every play and role.

*(And if you ever have multiple machines in the future — say a laptop and a desktop — you can add a `host_vars/<hostname>.yml` file to override variables for just one machine.)*

---

## 3. `site.yml` — The Main Playbook

### Why Is It Called `site.yml`?

`site.yml` is a **long-standing official Ansible naming convention** (not a hard technical requirement — you *could* name it `playbook.yml` or `main.yml` and it would work identically).

The name comes from Ansible's roots in infrastructure management, where a single repository manages an entire company **"site"** (all servers, databases, firewalls, and services in a datacenter). By convention:
- Smaller, single-purpose playbooks are named after what they manage (e.g., `webservers.yml`, `databases.yml`).
- The **top-level master playbook** that ties everything together is named **`site.yml`** — think of it like `main.py`, `index.html`, or `Makefile`.

In a dotfiles repo, your workstation *is* your "site", and `site.yml` is the single entry point that orchestrates the entire provisioning process from start to finish.

### What `site.yml` Does (Section by Section)

A playbook is a YAML list of **plays** (notice the leading `-` on line 2). Our [`ansible/site.yml`](../ansible/site.yml) contains **one play** divided into four parts:

#### Part A: Play Header (Lines 2–6)

```yaml
- name: Provision Fedora workstation and stow dotfiles
  hosts: localhost
  connection: local
  gather_facts: true
  become: false
```

- **`name:`** — Human-readable title printed when the play starts.
- **`hosts: localhost`** — Targets `localhost` from `inventory.ini`.
- **`connection: local`** — Reinforces running locally without SSH (useful if someone runs `site.yml` without `inventory.ini`).
- **`gather_facts: true`** — Before running any tasks, Ansible inspects your system and populates `ansible_facts` (OS distribution, version, hostname, architecture, etc.). We use this immediately in `pre_tasks` to verify you're on Fedora.
- **`become: false`** — **Runs the play as your normal user by default**, NOT as `root`. This is an important best practice: tasks that touch `$HOME` (like GNU Stow, Flatpaks, `dconf`, `rustup`) must run as your regular user, while only tasks that genuinely need admin rights (like `dnf install` or editing `/etc/dnf/dnf.conf`) explicitly opt in with `become: true`.

#### Part B: `pre_tasks` — Safety Checks (Lines 8–27)

`pre_tasks` always run **before** any roles. Ours runs two assertions using `ansible.builtin.assert`:

1. **Fedora check** (`ansible_facts['distribution'] == 'Fedora'`): Aborts immediately with a friendly error if you accidentally run this playbook on Ubuntu, Arch, etc., since it uses Fedora-specific tools (`dnf`, COPR, RPM Fusion).
2. **Non-root check** (`target_user != 'root'`): Aborts if you ran `sudo ansible-playbook ...` directly. You should always run `ansible-playbook` as your regular user and let Ansible escalate with `--ask-become-pass` (`-K`) only where needed.

Notice both checks have:

```yaml
tags:
  - always
```

`always` is a special Ansible tag meaning: **run these tasks even when the user filters by `--tags`** (e.g., `--tags hyprland`). That way, safety checks are never accidentally skipped.

#### Part C: `roles` — The Actual Provisioning Pipeline (Lines 29–47)

Instead of cramming hundreds of tasks into one giant `site.yml`, tasks are organized into modular folders under `ansible/roles/`. `site.yml` simply lists them **in the exact order they should run**:

```yaml
  roles:
    - role: fedora_base
      tags: [fedora_base, base]
    - role: packages
      tags: [packages]
    - role: dotfiles
      tags: [dotfiles, stow]
    - role: gnome
      tags: [gnome]
    - role: hyprland
      tags: [hyprland, noctalia]
```

Order matters here:
1. **`fedora_base`** configures DNF, enables RPM Fusion, and installs base codecs/drivers first.
2. **`packages`** enables COPRs/Terra/Flathub and installs CLI tools (including `stow`), GUI apps, Flatpaks, `rustup`, and Bitwarden CLI.
3. **`dotfiles`** uses `stow` (installed in step 2) to symlink configs from `stow/` into `$HOME`.
4. **`gnome`** installs GNOME extensions/Flatpaks and restores `gnome/settings.ini`.
5. **`hyprland`** enables the Hyprland COPRs and installs Hyprland, Noctalia v5, portals, and helpers.

Each role is assigned **tags** (including convenient aliases like `base`, `stow`, `noctalia`) so you can run just one slice whenever you tweak something:

```bash
cd ansible
ansible-playbook site.yml --tags hyprland -K          # Only run the hyprland role
ansible-playbook site.yml --tags dotfiles,hyprland -K # Run two roles
```

#### Part D: `post_tasks` — Final Reminders (Lines 49–60)

`post_tasks` always run **after** all roles finish. Here it uses `ansible.builtin.debug` to print a short checklist of manual follow-up steps that aren't automated (Firefox OpenH264 toggle, Hasklug Nerd Font, JetBrains Toolbox, Vimium import). Like `pre_tasks`, it has `tags: [always]` so it shows at the end of every run.

---

## Common Commands Cheat Sheet

Run these from inside `ansible/` (so `ansible.cfg` is picked up automatically):

```bash
# 1. Check YAML / playbook syntax without changing anything
ansible-playbook site.yml --syntax-check

# 2. Full workstation run (prompts once for your sudo password)
ansible-playbook site.yml -K

# 3. Run only one or two roles
ansible-playbook site.yml --tags dotfiles
ansible-playbook site.yml --tags hyprland -K

# 4. Dry-run ("check mode") to preview changes where supported
ansible-playbook site.yml --tags dotfiles --check --diff

# 5. Override variables from group_vars/all.yml for one run
ansible-playbook site.yml -K -e set_hostname=false -e restore_gnome_dconf=false
```
