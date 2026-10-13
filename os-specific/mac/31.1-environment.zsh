OP_SOCK="${HOME}/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
OP_LINK="${HOME}/.ssh/1password_agent.sock"

if [[ -S "${OP_SOCK}" ]]
then
    export SSH_AUTH_SOCK="${OP_SOCK}"
elif [[ -S "$(launchctl getenv SSH_AUTH_SOCK)" ]]
then
    export SSH_AUTH_SOCK="$(launchctl getenv SSH_AUTH_SOCK)"
fi

# Homebrew workaround: point brew at a space-free symlink to the 1Password socket
if [[ "${SSH_AUTH_SOCK}" == "${OP_SOCK}" ]]; then
    [[ -L "${OP_LINK}" ]] || ln -sf "${OP_SOCK}" "${OP_LINK}"
    if [[ -S "${OP_LINK}" ]]; then
        alias brew="SSH_AUTH_SOCK=${OP_LINK} brew"
    fi
fi
unset OP_SOCK OP_LINK
