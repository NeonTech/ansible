#!/usr/bin/env sh

set -o errexit -o nounset

vault_password_file=vault-password-file
if [ ! -f $vault_password_file ]; then
    printf "%s not found: re-execute in root of the repository\n" $vault_password_file >&2
    exit 1
fi

usage() {
    printf "Usage: %s <env> <host> <user>\n" "$0" >&2
    exit 1
}

[ $# -eq 3 ] || usage
env=$1
host=$2
user=$3

# Start a temporary ssh-agent...
eval "$(ssh-agent -s)" >/dev/null
# ...that is killed when this script exits
trap 'ssh-agent -k >/dev/null' EXIT

key=ssh/$env/${host}_$user
ansible-vault view --vault-password-file "$vault_password_file" "$key" | ssh-add -q -

ssh \
    -o IdentitiesOnly=yes \
    -o IdentityFile="$key.pub" \
    -o GlobalKnownHostsFile=/dev/null \
    -o UserKnownHostsFile="ssh/$env/known_hosts" \
    "$user@$host.neontech.dev"
