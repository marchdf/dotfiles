#!/usr/bin/env bash

if [[ -x "$(command -v hunspell)" ]]; then

    HUNSPELL_DICT_LOCATION="${HOME}/.local/share/hunspell/dicts"

    if [[ -f "${HUNSPELL_DICT_LOCATION}/en_US.dic" ]]; then
        exit 0
    fi

    HUNSPELL_EN_US_BASE_URL="https://github.com/en-wl/wordlist/releases/download/rel-2026.02.25/"
    HUNSPELL_EN_US_NAME="hunspell-en_US-2026.02.25.zip"

    mkdir -p "${HUNSPELL_DICT_LOCATION}"
    cd "${HUNSPELL_DICT_LOCATION}" || exit 1
    wget "${HUNSPELL_EN_US_BASE_URL}${HUNSPELL_EN_US_NAME}"
    unzip "${HUNSPELL_EN_US_NAME}" "*.aff" "*.dic" -d "${HUNSPELL_DICT_LOCATION}"
    rm "${HUNSPELL_EN_US_NAME}"
fi
