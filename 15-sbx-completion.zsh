# Description: Cache `sbx completion zsh` in an fpath dir; regenerate when sbx is upgraded.
if (( $+commands[sbx] )); then
    __sbx_comp_dir="${ZSH_CACHE_DIR}/completions"
    [[ -d "${__sbx_comp_dir}" ]] || mkdir -p "${__sbx_comp_dir}"
    # `-nt` follows symlinks, so a brew upgrade (new binary) invalidates the cache
    if [[ ! -s "${__sbx_comp_dir}/_sbx" || "${commands[sbx]}" -nt "${__sbx_comp_dir}/_sbx" ]]; then
        sbx completion zsh >| "${__sbx_comp_dir}/_sbx.tmp" && command mv "${__sbx_comp_dir}/_sbx.tmp" "${__sbx_comp_dir}/_sbx"
    fi
    fpath=("${__sbx_comp_dir}" $fpath)
    unset __sbx_comp_dir
fi
