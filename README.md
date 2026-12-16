# ubuntu-dev-ansible

I use this project to configure my ubuntu machine. That way I can wipe
and re-install with less effort.

## Getting Started

1. `sudo apt install curl`
2. `curl -LsSf https://astral.sh/uv/install.sh | sh`
3. `uv sync -p 3.12 && . .venv/bin/activate`
4. `ansible-galaxy role install markosamuli.linuxbrew`
5. `ansible-playbook --ask-become-pass playbook.yml`

On a machine with a GPU, add the LLM tools (Unsloth Studio, Strata, Open WebUI) with `--tags llm`, or `--tags all,llm` for a full run.

For Guitar Rig (Wine, Native Access and a launcher), use `--tags guitar-rig`, or `--tags all,guitar-rig` for a full run.

## Debugging

- Playbooks run through the [Mitogen](https://mitogen.networkgenomics.com/ansible_detailed.html) strategy by default. Prefix a run with `ANSIBLE_STRATEGY=linear` to fall back to stock Ansible
- Print current ansible facts filtered using `ansible localhost -m ansible.builtin.setup -c local -a 'filter=ansible_d*'`

## Fork! Copy! Adapt!

The recommanded way to interract with this repository is to make a fork/copy and adapt the code to fit your needs (bring your dotfiles and shiny packages)
Pull requests are still more than welcome to improve this version!

This repository is public domain, distributed under the Unlicense, so you can
do whatever you want with it, see LICENSE.

## Credits

Thank you, Adam, for your [macos-ansible project](https://github.com/adamchainz/mac-ansible) and [blog post](https://adamj.eu/tech/2019/03/20/how-i-provision-my-macbook-with-ansible/), that inspired this project.
