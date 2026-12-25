#!/usr/bin/env sh

set -o errexit -o nounset

requirements=requirements.txt
if [ ! -f $requirements ]; then
    printf "%s not found: re-execute in root of the repository\n" $requirements >&2
    exit 1
fi

venv_dir=.venv
python -m venv $venv_dir
# shellcheck source=.venv/bin/activate
. $venv_dir/bin/activate

pip install --requirement $requirements
ansible-galaxy install --role-file requirements.yml

vault_password_file=vault-password-file
if [ ! -f $vault_password_file ]; then
    printf "\n"
    stty -echo
    printf "Paste or type Ansible vault password: "
    read -r VAULT_PASSWORD
    stty echo
    printf "\n"

    touch $vault_password_file
    chmod 600 $vault_password_file
    printf %s "$VAULT_PASSWORD" >$vault_password_file
fi
