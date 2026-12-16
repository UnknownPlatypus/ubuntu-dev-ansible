# List all commands
_default:
    @just --list  --unsorted

# Update this PC via ansible
[working-directory: x'~/workspace/ubuntu-dev-ansible']
update-pc *args:
    git pull
    uv run ansible-playbook --ask-become-pass playbook.yml {{ args }}

# Update home server via ansible
[working-directory: x'~/workspace/home-lab/ansible']
update-home-serv *args:
    git pull
    uv run ansible-playbook playbook.yml {{ args }}

# Free disk space with each tool's own cache clean command
gc:
    cargo clean-all -i ~/workspace
    pre-commit gc
    uv cache prune
    npm cache verify
    brew cleanup
    docker image prune --force
    docker builder prune --force
    docker buildx prune --force --filter until=168h
    flatpak uninstall --unused --assumeyes
    sudo apt-get autoclean
