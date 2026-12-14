#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "${SCRIPT_DIR}/../.." && pwd)"
SUBMODULE_DIR="${ROOT}/tools/XenosRecomp"
PATCH_DIR="${SCRIPT_DIR}"
EXPECTED_COMMIT="70a084c2392378818a4da4086e8e3420b4c3ea8d"

if ! git -C "${SUBMODULE_DIR}" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "Erro: tools/XenosRecomp não está inicializado. Rode git submodule update --init tools/XenosRecomp." >&2
    exit 1
fi

ACTUAL_COMMIT="$(git -C "${SUBMODULE_DIR}" rev-parse HEAD)"
if [[ "${ACTUAL_COMMIT}" != "${EXPECTED_COMMIT}" ]]; then
    echo "Erro: XenosRecomp está em ${ACTUAL_COMMIT}; este patch exige ${EXPECTED_COMMIT}." >&2
    exit 1
fi

apply_xenos_patch() {
    local file="$1"
    local marker="$2"
    local required="$3"
    local patch_name="$4"
    local target="${SUBMODULE_DIR}/${file}"
    local patch_file="${PATCH_DIR}/${patch_name}"

    if grep -Fq "${marker}" "${target}"; then
        if ! grep -Fq "${required}" "${target}"; then
            echo "Erro: ${file} contém o marcador do patch, mas falta '${required}'." >&2
            exit 1
        fi
        echo "Já aplicado: ${patch_name}"
        return
    fi

    git -C "${SUBMODULE_DIR}" apply --check --directory=XenosRecomp "${patch_file}"
    git -C "${SUBMODULE_DIR}" apply --directory=XenosRecomp "${patch_file}"

    if ! grep -Fq "${marker}" "${target}" || ! grep -Fq "${required}" "${target}"; then
        echo "Erro: a verificação pós-aplicação falhou para ${patch_name}." >&2
        exit 1
    fi
    echo "Aplicado: ${patch_name}"
}

apply_xenos_patch \
    "XenosRecomp/shader_common.h" \
    "HASWELL_VULKAN_UBO_ABI" \
    "#define DEFINE_SHARED_CONSTANTS()" \
    "xenos-shader-common-uniform-buffers.patch"

apply_xenos_patch \
    "XenosRecomp/shader_recompiler.cpp" \
    "cbuffer SharedConstants : register(b0, space6)" \
    "DEFINE_SHARED_CONSTANTS();" \
    "xenos-recompiler-uniform-buffers.patch"

echo "XenosRecomp: patches Haswell Vulkan verificados."
