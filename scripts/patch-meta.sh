#!/bin/sh
# Vervangt de DocuSeal naam in de paginatitel en og:site_name door BRAND_NAME (runtime).
# De "Powered by DocuSeal" vermelding blijft staan: die is verplicht volgens
# LICENSE_ADDITIONAL_TERMS van DocuSeal.
set -eu
meta=/app/app/views/shared/_meta.html.erb
head=/app/app/views/layouts/_head_tags.html.erb
old="(signed_in? ? 'DocuSeal' : 'DocuSeal | Open Source Document Signing')"
new="ENV.fetch('BRAND_NAME', 'Alfalfa')"

check() {
  grep -qF "$2" "$1" || { echo "patch-meta: verwachte tekst niet gevonden in $1: $2" >&2; exit 1; }
}

check "$meta" "$old"
check "$head" "$old"
check "$meta" '<meta property="og:site_name" content="DocuSeal">'

sed -i "s/(signed_in? ? 'DocuSeal' : 'DocuSeal | Open Source Document Signing')/$new/" "$meta" "$head"
sed -i "s/<meta property=\"og:site_name\" content=\"DocuSeal\">/<meta property=\"og:site_name\" content=\"<%= $new %>\">/" "$meta"
