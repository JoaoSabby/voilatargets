#!/usr/bin/env bash
# Atualiza o codigo Go do Voila que vai no pacote, a partir de uma tag do repositorio dele.
#
# Uso: tools/update_voila.sh <tag> <pasta do repositorio voila>
# Exemplo: tools/update_voila.sh v1.1.0 ../voila

set -euo pipefail

v_tag="${1:?informe a tag do Voila}"
v_path_voila="${2:?informe a pasta do repositorio voila}"
v_path_package="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Arquivo novo ao lado do atual; a troca so acontece depois do git archive terminar bem
v_file_archive="${v_path_package}/src/voila.tar.gz"
git -C "${v_path_voila}" -c core.autocrlf=false archive --prefix=voila-src/ "${v_tag}" \
  cmd internal vendor go.mod go.sum LICENSE | gzip -9n > "${v_file_archive}.tmp"
mv "${v_file_archive}.tmp" "${v_file_archive}"

# Versao do Voila declarada pelo pacote
sed -i "s|^Config/voila/version: .*|Config/voila/version: ${v_tag#v}|" \
  "${v_path_package}/DESCRIPTION"

echo "Voila ${v_tag} copiado. Confira inst/COPYRIGHTS se o vendor/ mudou."
