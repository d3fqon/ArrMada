#!/usr/bin/env bash
# Généré par __SCRIPT__ : genres des livres en français, et livres-par-genre/<Genre>/<Auteur>/. Lancé par
# livres-rangement.timer ; à la main : systemctl --user start livres-rangement (en __USER__),
# journal : journalctl _SYSTEMD_USER_UNIT=livres-rangement.service
set -uo pipefail
LIVRES="__MEDIA_ROOT__/livres"            # = /calibre-library dans calibreweb
RANGES="__MEDIA_ROOT__/livres-par-genre"
ETAT="__BASE__/scripts/livres-rangement.etat"   # identifiants (uuid) des livres dont les étiquettes sont déjà traduites
log() { echo "[livres-rangement] $*"; }
cdb() { podman exec -u abc -e HOME=/tmp calibreweb calibredb "$@" --with-library /calibre-library 2>/dev/null; }
liste() { cdb list --for-machine --fields uuid,title,authors,tags,formats; }
# Genres, du plus précis au plus vague : le premier trouvé est le genre principal. « Romans » seulement à défaut d'autre.
REGLES='[
 ["Jeunesse","juvenile|children|enfant|jeunesse|fairy tale|conte"],
 ["BD et mangas","comic|bande dessin|manga|graphic novel"],
 ["Science-fiction","science.?fiction|sci-fi|dystop|space opera"],
 ["Fantasy","fantasy|fantastique|magic|dragon"],
 ["Horreur","horror|horreur|ghost|vampire|épouvante|epouvante"],
 ["Policier","detective|mystery|crime|murder|policier|polar|thriller|suspense|espionage|espionnage"],
 ["Roman historique","historical fiction|roman historique"],
 ["Aventure","adventure|aventure|voyages|sea stories|pirate|explor"],
 ["Romance","love stor|romance|sentimental"],
 ["Poésie","poetry|poésie|poesie|poems|poèmes"],
 ["Théâtre","^drama$|plays|théâtre|theatre|tragéd|tragedies|comedies"],
 ["Biographies","biograph|memoir|mémoires"],
 ["Histoire","^history|-- history|histoire"],
 ["Philosophie","philosoph"],
 ["Sciences","^science$|^sciences|mathemat|physics|chemistry|biology|astronom"],
 ["Cuisine","cook|cuisine|recipe|recette"],
 ["Romans","fiction|roman|novel|littérature|literature"]
]'
podman container exists calibreweb 2>/dev/null || exit 0
livres=$(liste) || { log "Calibre-Web injoignable : rangement au prochain passage."; exit 0; }
# 1. Étiquettes en français (livres jamais traités)
touch "$ETAT"; traduits=0
# (uuid plutôt que n° : une bibliothèque recréée redonne les mêmes n° à d'autres livres)
while IFS=$'\t' read -r id uuid tags; do
  [[ -n "$id" && -n "$uuid" ]] || continue
  cdb set_metadata --field "tags:${tags}" "$id" >/dev/null && { echo "$uuid" >> "$ETAT"; traduits=$((traduits+1)); }
done < <(jq -r --argjson r "$REGLES" --rawfile e "$ETAT" '
  ($e | split("\n") | map(select(. != ""))) as $faits
  | .[] | select(.uuid as $u | $faits | index($u) | not)
  | [(.tags // [])[] | ascii_downcase] as $t
  | [$r[] | . as [$g, $re] | select(any($t[]; test($re))) | $g] as $gs
  | (if ($gs | length) > 1 then $gs - ["Romans"] else $gs end)[0:3] as $gs
  | "\(.id)\t\(.uuid)\t\(if ($gs | length) == 0 then "Divers" else $gs | join(",") end)"' <<<"$livres")
(( traduits == 0 )) || { log "${traduits} livre(s) : genres mis en français."; livres=$(liste) || exit 0; }
# 2. livres-par-genre/<Genre>/<Auteur>/<Titre>.<format> : liens physiques ; repli : copie, si les deux dossiers sont
#    sur des disques différents (disques d'appoint réunis) — un lien symbolique serait invisible dans le dossier réseau.
#    Titre (100 caractères) et auteur (80) raccourcis : un nom de plus de 255 octets ne peut pas exister sur le disque.
#    Un seul dossier par auteur, quelle que soit l écriture du fichier : « Nom, Prénom » remis à l endroit (l ordre déjà
#    connu ailleurs l emporte), un nom de famille seul rejoint l unique auteur qui le porte, le premier des coauteurs.
mkdir -p "$RANGES"
voulus=$(jq -r --argjson r "$REGLES" '
  ([$r[][0]] + ["Divers"]) as $genres
  | def brut: (.authors // "Inconnu") | split(" & ")[0] | gsub("  +"; " ") | sub("^ "; "") | sub(" $"; "");
  ([.[] | brut | select(contains(",") | not) | select(contains(" "))] | unique) as $connus
  | def auteur:
      brut as $a | ($a | split(",") | map(sub("^ +"; "") | sub(" +$"; "")) | map(select(. != ""))) as $p
      | if ($p | length) == 2 and any($p[]; contains(" ") | not)
        then "\($p[1]) \($p[0])" as $inv | "\($p[0]) \($p[1])" as $dir
          | if any($connus[]; . == $inv) then $inv elif any($connus[]; . == $dir) then $dir else $inv end
        elif ($p | length) > 1 then $p[0]
        elif ($a | contains(" ")) then $a
        else [$connus[] | select(endswith(" " + $a))] as $c | if ($c | length) == 1 then $c[0] else $a end
        end;
  def propre: gsub(" *: +"; " - ") | gsub("[/\\\\?*\"<>|:\t\n]"; "") | gsub("  +"; " ") | sub("^[. ]+"; "") | sub("[. ]+$"; "");
  [ .[] | ([(.tags // [])[] | select(. as $x | $genres | index($x))][0] // "Divers") as $g
        | (auteur | propre | .[0:80] | sub("[. ]+$"; "")) as $a
        | (.title // "Sans titre" | propre | .[0:100] | sub("[. ]+$"; "")) as $ti
        | .id as $id | (.formats // [])[] | {id: $id, src: ., d: "\($g)/\(if $a == "" then "Inconnu" else $a end)/\($ti)", ext: (split(".") | last)} ]
  | group_by(.d + "." + .ext)
  | .[] | if length > 1 then .[] | .d += " (\(.id))" else .[0] end
  | "\(.src | sub("^/calibre-library/"; ""))\t\(.d).\(.ext)"' <<<"$livres") || { log "Liste des livres illisible."; exit 1; }
poses=0
while IFS=$'\t' read -r src dst; do
  [[ -n "$src" && -f "${LIVRES}/${src}" ]] || continue
  [[ "${RANGES}/${dst}" -ef "${LIVRES}/${src}" ]] && continue
  [[ -f "${RANGES}/${dst}" && ! "${LIVRES}/${src}" -nt "${RANGES}/${dst}" \
     && $(stat -c %s "${RANGES}/${dst}") == $(stat -c %s "${LIVRES}/${src}") ]] && continue   # copie déjà à jour
  mkdir -p "$(dirname "${RANGES}/${dst}")"
  ln -f "${LIVRES}/${src}" "${RANGES}/${dst}" 2>/dev/null || cp -fp "${LIVRES}/${src}" "${RANGES}/${dst}" || continue
  poses=$((poses+1))
done <<<"$voulus"
# Ce qui n'est plus voulu (livre supprimé, genre ou titre changé) : retiré, puis les dossiers vides. Liste vide
# (bibliothèque illisible, NAS absent) : rien n'est retiré.
retires=0
[[ -n "$voulus" ]] && while IFS= read -r -d '' f; do
  rel=${f#"${RANGES}/"}
  cut -f2 <<<"$voulus" | grep -qxF -- "$rel" && continue
  rm -f -- "$f" && retires=$((retires+1))
done < <(find "$RANGES" -mindepth 1 \( -type f -o -type l \) -print0)
find "$RANGES" -mindepth 1 -type d -empty -delete 2>/dev/null || true
(( poses + retires == 0 )) || log "Rangement : ${poses} livre(s) posé(s), ${retires} retiré(s) dans livres-par-genre."
exit 0
