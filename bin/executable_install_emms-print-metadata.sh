#!/usr/bin/env bash

set -e

LOCAL_BIN="${HOME}/.local/bin"
mkdir -p "${LOCAL_BIN}"

EMMS_DIR="${HOME}/.emacs.d/build/emms"
EMMS_EXEC="${LOCAL_BIN}/emms-print-metadata"

if [[ -x "${EMMS_EXEC}" ]]; then
    exit 0
fi

# Check for required header
TAGLIB_INCLUDE=""
for dir in /usr/include /usr/include/taglib /usr/local/include /usr/local/include/taglib /opt/homebrew/include/taglib; do
    if [[ -f "${dir}/tag_c.h" ]]; then
        TAGLIB_INCLUDE="-I${dir}"
        break
    fi
done

if [[ -z "${TAGLIB_INCLUDE}" ]]; then
    echo "taglib headers not found, skipping emms-print-metadata build"
    exit 0
fi

EMMS_UPSTREAM="https://git.savannah.gnu.org/git/emms.git"
EMMS_MIRROR="https://github.com/emacsmirror/emms.git"

if [[ -d "${EMMS_DIR}" ]]; then
    git -C "${EMMS_DIR}" pull --quiet --ff-only "${EMMS_UPSTREAM}" master ||
        git -C "${EMMS_DIR}" pull --quiet --ff-only "${EMMS_MIRROR}" master
else
    git clone --quiet "${EMMS_UPSTREAM}" "${EMMS_DIR}" ||
        git clone --quiet "${EMMS_MIRROR}" "${EMMS_DIR}"
fi

cd "${EMMS_DIR}/src" || exit 1
if cc ${TAGLIB_INCLUDE} emms-print-metadata.c -ltag_c -ltag -lz -o "${EMMS_EXEC}" 2>/dev/null; then
    echo "Installed emms-print-metadata to ${EMMS_EXEC}"
fi
