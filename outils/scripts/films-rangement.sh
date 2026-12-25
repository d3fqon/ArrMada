#!/usr/bin/env bash
# Généré par __SCRIPT__ : range les films de Radarr par genre (FILMS_PAR_GENRE), sous leur titre français. Lancé par
# films-rangement.timer ; à la main : systemctl --user start films-rangement (en __USER__),
# journal : journalctl _SYSTEMD_USER_UNIT=films-rangement.service
set -uo pipefail
PAR_GENRE=__GENRE__
FILMS="__MEDIA_ROOT__/films"   # = /data/films dans Radarr
K=$(awk -F= '$1=="RADARR_API_KEY"{print $2}' "__ENV__" 2>/dev/null)
R="http://127.0.0.1:7878/api/v3"
# Dossiers de genre (noms français des genres TMDb, « Autres » à défaut) : seuls ceux-là sont créés et nettoyés.
GENRES='{"Animation":"Animation","Documentary":"Documentaires","Horror":"Horreur","Science Fiction":"Science-fiction",
 "Western":"Western","War":"Guerre","Action":"Action","Adventure":"Aventure","Comedy":"Comédie","Crime":"Policier",
 "Thriller":"Thriller","Mystery":"Thriller","Drama":"Drame","Romance":"Romance","Fantasy":"Fantastique",
 "Family":"Famille","History":"Histoire","Music":"Musique","TV Movie":"Téléfilms"}'
log() { echo "[films-rangement] $*"; }
[[ -n "$K" ]] || { log "Clé API Radarr introuvable dans __ENV__."; exit 1; }
films=$(curl -sf -m 60 -H "X-Api-Key: ${K}" "${R}/movie") || { log "Radarr injoignable : rangement au prochain passage."; exit 0; }
# Genre principal : un genre « fort » l'emporte (un dessin animé familial va dans Animation, pas dans Famille), sinon
# le premier genre de TMDb. Nom du dossier : titre (français, langue des infos de Radarr) et année, sans les caractères
# interdits (« : » devient « - », comme Radarr). Un film déjà dans un dossier de genre n'est plus déplacé : pour en
# changer, Radarr → le film → Modifier → Chemin (/data/films/Comédie/…), le choix est gardé.
a_ranger=$(jq -r --argjson g "$PAR_GENRE" --argjson fr "$GENRES" '
  ["Animation","Documentary","Horror","Science Fiction","Western","War"] as $forts
  | ([$fr[]] + ["Autres"]) as $dossiers
  | .[] | select((.path // "") | startswith("/data/films/"))
  | select(($g and ((.path | capture("^/data/films/(?<d>[^/]+)/[^/]+$").d // "") as $d | $dossiers | index($d))) | not)
  | (.genres // []) as $gs
  | ([$forts[] | select(. as $f | $gs | index($f))][0] // $gs[0] // "") as $p
  | ((.title // "") + (if (.year // 0) > 0 then " (\(.year))" else "" end)
     | gsub(" *: +"; " - ") | gsub(":"; "-") | gsub("  +"; " ") | gsub("[/\\\\?*\"<>|\t]"; "") | sub("^[. ]+"; "") | sub("[. ]+$"; "")) as $nom
  | select($nom != "")
  | ("/data/films/" + (if $g then ($fr[$p] // "Autres") + "/" else "" end) + $nom) as $voulu
  | select(.path != $voulu) | "\(.id)\t\($voulu)"' <<<"$films" 2>/dev/null) || { log "Liste des films illisible."; exit 1; }
deplaces=0; bloques=0
while IFS=$'\t' read -r id voulu; do
  [[ -n "$id" ]] || continue
  if [[ -e "${FILMS}${voulu#/data/films}" ]]; then   # même titre et même année qu'un autre film : on n'écrase rien
    bloques=$((bloques+1)); log "laissé en place (${voulu#/data/films/} existe déjà) : film #${id}"; continue
  fi
  m=$(curl -sf -m 30 -H "X-Api-Key: ${K}" "${R}/movie/${id}") || continue
  if curl -sf -m 60 -o /dev/null -X PUT -H "X-Api-Key: ${K}" -H "Content-Type: application/json" \
      -d "$(jq -c --arg p "$voulu" '.path = $p' <<<"$m")" "${R}/movie/${id}?moveFiles=true"; then
    deplaces=$((deplaces+1)); log "rangé : ${voulu#/data/films/}"
  else log "refusé par Radarr : ${voulu#/data/films/}"; fi
done <<<"$a_ranger"
# Dossiers de genre restés vides (genre changé, film supprimé, rangement par genre retiré) : retirés.
while IFS= read -r d; do rmdir "${FILMS}/${d}" 2>/dev/null || true; done < <(jq -r '([.[]] + ["Autres"]) | unique[]' <<<"$GENRES")
(( deplaces + bloques == 0 )) || log "Terminé : ${deplaces} film(s) rangé(s), ${bloques} laissé(s) en place."
exit 0
