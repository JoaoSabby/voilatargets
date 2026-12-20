#!/usr/bin/env bash
# Atualiza o codigo Go do Voila que vai no pacote, a partir de uma tag do repositorio dele,
# e prepara a versao nova do pacote: soma 1 ao minor e registra no NEWS.md.
#
# Uso: tools/update_voila.sh <tag> <pasta do repositorio voila>
# Exemplo: tools/update_voila.sh v1.2.0 ../voila

set -euo pipefail

v_tag="${1:?informe a tag do Voila}"
v_path_voila="${2:?informe a pasta do repositorio voila}"
v_path_package="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
v_file_description="${v_path_package}/DESCRIPTION"
v_file_news="${v_path_package}/NEWS.md"

# So aceita tag de versao, porque ela entra nos comandos sed abaixo
if [[ ! "${v_tag}" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "ERRO: a tag ${v_tag} nao segue o formato v1.2.3." >&2
  exit 1
fi

# Toda biblioteca do vendor/ precisa estar em inst/COPYRIGHTS
v_modules="$(git -C "${v_path_voila}" show "${v_tag}:vendor/modules.txt" |
  sed -nE 's/^# ([^ ]+) .*/\1/p' | sed -E 's|/v[0-9]+$||')"
while read -r v_module; do
  if ! grep -qF -- "- ${v_module} (" "${v_path_package}/inst/COPYRIGHTS"; then
    echo "ERRO: inclua a biblioteca ${v_module} em inst/COPYRIGHTS." >&2
    exit 1
  fi
done <<< "${v_modules}"

# Arquivo novo ao lado do atual; a troca so acontece depois do git archive terminar bem
v_file_archive="${v_path_package}/src/voila.tar.gz"
git -C "${v_path_voila}" -c core.autocrlf=false archive --prefix=voila-src/ "${v_tag}" \
  cmd internal vendor go.mod go.sum LICENSE | gzip -9n > "${v_file_archive}.tmp"
mv "${v_file_archive}.tmp" "${v_file_archive}"

# Versao do Voila e versao nova do pacote: x.y.z vira x.(y+1).0
v_current="$(sed -n 's/^Version: //p' "${v_file_description}")"
IFS=. read -r v_major v_minor _ <<< "${v_current}"
v_next="${v_major}.$((v_minor + 1)).0"
sed -i -e "s|^Config/voila/version: .*|Config/voila/version: ${v_tag#v}|" \
  -e "s|^Version: .*|Version: ${v_next}|" "${v_file_description}"

# Entrada no NEWS.md
{
  printf '# voilatargets %s\n\n* Traz o Voilà %s.\n\n' "${v_next}" "${v_tag#v}"
  cat "${v_file_news}"
} > "${v_file_news}.tmp"
mv "${v_file_news}.tmp" "${v_file_news}"

echo "Voila ${v_tag} copiado; pacote na versao ${v_next}."
