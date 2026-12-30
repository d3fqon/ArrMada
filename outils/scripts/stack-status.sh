#!/usr/bin/env bash
# Écrit homer/status.json, lu par le bandeau « État des applications » de Homer.
# Lancé chaque minute par stack-status.timer (systemd --user). Aucun nom de service en dur :
# la liste attendue est lue dans le docker-compose.yml, et les cartes dans homer-cards.txt
# (généré avec la page Homer).
set -u
BASE_DIR="__BASE_DIR__"
MEDIA_ROOT="__MEDIA_ROOT__"
WEATHER_LAT="__WEATHER_LAT__"; WEATHER_LON="__WEATHER_LON__"; WEATHER_CITY="__WEATHER_CITY__"
out="${BASE_DIR}/homer/status.json"
wcache="${BASE_DIR}/scripts/.weather-cache.json"

label() {
  case "$1" in
    calibreweb) echo "Calibre-Web" ;;   qbittorrent) echo "qBittorrent" ;;   uptimekuma) echo "Uptime Kuma" ;;
    pihole) echo "Pi-hole" ;;           authentik-server) echo "Authentik" ;; authentik-worker) echo "Authentik worker" ;;
    authentik-redis) echo "Redis" ;;    postgresql) echo "PostgreSQL" ;;      gluetun) echo "VPN (Gluetun)" ;;
    invidious-companion) echo "Invidious companion" ;;                     invidious-db) echo "PostgreSQL (Invidious)" ;;
    appareils-web) echo "Appareils (web)" ;;   pont-web) echo "Le Pont" ;;
    *) echo "${1^}" ;;
  esac
}

declare -A st=() state=()
while IFS='|' read -r n s; do [[ -n "$n" ]] && st[$n]="$s"; done < <(podman ps -a --format '{{.Names}}|{{.Status}}' 2>/dev/null)

# Conteneurs déjà visibles sur une carte (LED) : pas répétés dans la grille du bandeau.
declare -A oncard=([homer]=1)   # Homer : si la page s'affiche, il marche
while IFS='|' read -r cts _; do for n in $cts; do oncard[$n]=1; done; done < "${BASE_DIR}/scripts/homer-cards.txt"

# Absents du bandeau (ni pastille, ni compte, ni "en panne") : Traefik sert la page elle-même (s'il tombe, rien ne
# s'affiche). Toujours vérifiés par le bilan de fin de Projet_ArrMada_deploy-stack.sh.
declare -A hidden=([traefik]=1)

declare -A emo=([ok]="🟢" [wait]="🟠" [ko]="🔴")
ok=0 total=0 wait=0 down=() dots="" applis=""
while IFS= read -r n; do
  [[ -z "$n" || -n "${hidden[$n]:-}" ]] && continue
  total=$((total+1)); s="${st[$n]:-absent}"
  if [[ "$s" == Up* && "$s" != *unhealthy* && "$s" != *starting* ]]; then c=ok; ok=$((ok+1))
  elif [[ "$s" == Up*starting* ]]; then c='wait'; wait=$((wait+1))
  else c=ko; down+=("$(label "$n")"); fi
  state[$n]=$c; applis+="${n}"$'\t'"${c}"$'\t'"${s}"$'\n'   # pour le Pont (État des applications)
  [[ -n "${oncard[$n]:-}" ]] || dots+="<span title=\"${s//\"/}\">${emo[$c]} $(label "$n")</span>"
done < <(awk '$1=="container_name:"{print $2}' "${BASE_DIR}/docker-compose.yml")

# LED des cartes Homer : couleur = pire état des conteneurs de la carte. Homer ne permet pas de
# styler une carte, on cible donc la carte par son lien (:has) via un <style> injecté dans le bandeau.
declare -A color=([ok]="#2fbf71" [wait]="#f0a202" [ko]="#e5484d")
css=""
# Carte « Disques » (@disques) : voyant et texte tirés de l'état d'arrmada-stockage (reglages/stockage.json, toutes les
# 2 min). Rouge : NAS d'appoint en panne ou disque branché hors du pool ; orange : disque presque plein (< 10 % libres)
# ou collection du NAS absente ; vert sinon (un disque USB débranché est normal).
stj="${BASE_DIR}/reglages/stockage.json"; dtxt=""
if [[ -r "$stj" ]] && jq -e .disques "$stj" >/dev/null 2>&1; then
  state[@disques]=$(jq -r '[.disques[] | if (.type == "nas" and .etat != "actif") or (.type == "disque" and .etat != "actif") or (.etat == "actif" and .type != "nas-lecture" and .dans_pool == false and .type != "interne") then "ko"
      elif (.type == "nas-lecture" and .etat != "actif") or (.etat == "actif" and (.taille // 0) > 0 and (.libre // 0) * 10 < .taille) then "wait" else "ok" end]
      | if index("ko") then "ko" elif index("wait") then "wait" else "ok" end' "$stj")
  dtxt=$(jq -r 'def go: if . >= 1e12 then ((. / 1e11 | floor) / 10 | tostring) + " To" else ((. / 1e9) | round | tostring) + " Go" end | gsub("\\."; ",");
      (if .pool then "\(.libre | go) libres sur \(.taille | go)"
       else (.disques[] | select(.type == "interne") | "Disque du serveur : \(.libre | go) libres") end)
      + ([.disques[] | select(.type != "interne") |
          if .type == "usb" then (if .etat == "actif" then "✓ USB \(.nom)" else "○ USB \(.nom) débranché" end)
          elif .type == "disque" then (if .etat == "actif" then "✓ \(.nom)" else "✗ \(.nom) absent" end)
          elif .type == "nas" then (if .etat == "actif" then "✓ NAS" elif .etat == "ecriture_refusee" then "✗ NAS écriture refusée" elif .etat == "pas_dedie" then "✗ NAS : dossier pas dédié" else "✗ NAS injoignable" end)
          else (if .etat == "actif" then empty else "✗ collection \(.bibliotheque)" end) end] | map(" · " + .) | join(""))' "$stj" 2>/dev/null | tr -d '"\\')
else
  state[@disques]=ok
fi
# Carte « Bilan » (@bilan) : voyant = pire ligne du dernier bilan (arrmada-doctor-doctor --page, chaque matin ou bouton) ;
# texte = points en ordre et sujets à voir. Orange aussi si le bilan date de plus de 2 jours (minuterie arrêtée ?).
bj="${BASE_DIR}/reglages/bilan.json"; btxt=""
if [[ -r "$bj" ]] && jq -e .lignes "$bj" >/dev/null 2>&1; then
  state[@bilan]=$(jq -r '[.lignes[].niveau] | if index("panne") then "ko" elif index("attention") then "wait" else "ok" end' "$bj" 2>/dev/null || echo ok)
  (( $(date +%s) - $(jq -r '.maj // 0' "$bj") > 172800 )) && [[ "${state[@bilan]}" == ok ]] && state[@bilan]='wait'
  btxt=$(jq -r '([.lignes[] | select(.niveau == "ok")] | length) as $o | (.lignes | length) as $n
      | "✓ \($o)/\($n) en ordre" + ([.lignes[] | select(.niveau != "ok") | (if .niveau == "panne" then " · ❌ " else " · ⚠️ " end) + .sujet] | join(""))
      + " · " + (.maj | strflocaltime("%d/%m %H:%M"))' "$bj" 2>/dev/null | tr -d '"\\')
else
  state[@bilan]=ok
fi
while IFS='|' read -r cts url; do
  [[ -z "$url" ]] && continue
  worst=ok
  for n in $cts; do
    case "${state[$n]:-ko}" in ko) worst=ko ;; wait) [[ $worst == ok ]] && worst='wait' ;; esac
  done
  sel=".card:has(a[href=\"${url}\"])"
  css+="${sel}::after{background:${color[$worst]};--led:${color[$worst]}$([[ $worst == ko ]] && echo ';animation:led-blink 1s infinite')}"
done < "${BASE_DIR}/scripts/homer-cards.txt"
# Texte de la carte « Disques » : remplace son sous-titre fixe (Homer n'affiche que du texte figé)
if [[ -n "$dtxt" ]]; then
  durl=$(awk -F'|' '$1=="@disques"{print $2; exit}' "${BASE_DIR}/scripts/homer-cards.txt")
  [[ -n "$durl" ]] && css+=".card:has(a[href=\"${durl}\"]) .subtitle{font-size:0}.card:has(a[href=\"${durl}\"]) .subtitle::after{content:\"${dtxt}\";font-size:.85rem}"
fi
if [[ -n "$btxt" ]]; then
  burl=$(awk -F'|' '$1=="@bilan"{print $2; exit}' "${BASE_DIR}/scripts/homer-cards.txt")
  [[ -n "$burl" ]] && css+=".card:has(a[href=\"${burl}\"]) .subtitle{font-size:0}.card:has(a[href=\"${burl}\"]) .subtitle::after{content:\"${btxt}\";font-size:.85rem}"
fi

# Icônes colorées (assets/icons/st-*.svg) ; texte en rouge (st-alert) au-delà de 90 % ou VPN coupé
if ! grep -qE '^\s*container_name:\s*gluetun\s*$' "${BASE_DIR}/docker-compose.yml"; then vpn=""   # sans téléchargements : pas de VPN
else [[ "${st[gluetun]:-}" == *"(healthy)"* ]] && vpn='<span class="st-mot-box" title="VPN actif"><img class="st-img" src="assets/icons/st-vpn.svg" alt="VPN actif"><span class="st-mot">VPN actif</span></span>' \
  || vpn='<img class="st-img" src="assets/icons/st-vpn-off.svg" alt=""><span class="st-alert">VPN <b>coupé</b></span>'; fi
disk=$(timeout 10 df -P -h "$MEDIA_ROOT" 2>/dev/null | awk 'NR==2{print $5" utilisés, "$4" libres"}' || true)
read -r dpct < <(timeout 10 df -P "$MEDIA_ROOT" 2>/dev/null | awk 'NR==2{print $5+0}')
(( ${dpct:-0} >= 90 )) && dcls="st-alert" || dcls=""; dicon='<img class="st-img" src="assets/icons/st-disque.svg" alt="">'
# Santé SMART (disque-sante.timer, root) : « Disque à surveiller / en panne » en rouge, détail au survol
IFS='|' read -r dsante dsante_txt 2>/dev/null < "${BASE_DIR}/scripts/disque-sante.txt" || dsante=""
case "$dsante" in
  attention) dcls="st-alert"; dlib="Disque <b>à surveiller</b>" ;;
  panne)     dcls="st-alert"; dlib="Disque <b>en panne</b>" ;;
  *)         dlib="<span class=\"st-mot\">Disque </span>${dpct:-?} %" ;;
esac

# CPU : charge réelle mesurée sur 1 s (/proc/stat), plus parlante que le load average ; title = load average 1/5/15 min
read -r _ u1 n1 s1 i1 w1 q1 sq1 st1 _ < /proc/stat; sleep 1
read -r _ u2 n2 s2 i2 w2 q2 sq2 st2 _ < /proc/stat
busy=$(( (u2+n2+s2+q2+sq2+st2) - (u1+n1+s1+q1+sq1+st1) )); idle=$(( (i2+w2) - (i1+w1) ))
cpu=$(( (busy + idle) > 0 ? 100 * busy / (busy + idle) : 0 ))
(( cpu >= 90 )) && ccls="st-alert" || ccls=""; cicon='<img class="st-img" src="assets/icons/st-cpu.svg" alt="">'
load=$(cut -d' ' -f1-3 /proc/loadavg)
# RAM : "utilisée" = totale - disponible (le cache disque, libérable à tout moment, n'est pas compté)
read -r mtot mavail < <(awk '/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2} END{print t, a}' /proc/meminfo)
mpct=$(( mtot > 0 ? 100 * (mtot - mavail) / mtot : 0 ))
mem=$(awk -v t="$mtot" -v a="$mavail" 'BEGIN{printf "%.1f / %.1f Go", (t-a)/1048576, t/1048576}' | tr . ,)
(( mpct >= 90 )) && mcls="st-alert" || mcls=""; micon='<img class="st-img" src="assets/icons/st-ram.svg" alt="">'

# Météo (Open-Meteo, sans clé) : rafraîchie toutes les 30 min, le cache évite un appel par minute.
weather=""
if [[ -n "$WEATHER_LAT" ]]; then
  if [[ -z "$(find "$wcache" -mmin -30 2>/dev/null)" ]]; then
    curl -sf -m 10 "https://api.open-meteo.com/v1/forecast?latitude=${WEATHER_LAT}&longitude=${WEATHER_LON}&current=temperature_2m,weather_code,is_day,wind_speed_10m&daily=temperature_2m_min,temperature_2m_max&forecast_days=1&timezone=auto" \
      -o "${wcache}.tmp" && mv -f "${wcache}.tmp" "$wcache" || rm -f "${wcache}.tmp"
  fi
  if [[ -s "$wcache" && -d "${BASE_DIR}/pont/data" ]]; then   # le Pont lit le même relevé (accueil unifié)
    cmp -s "$wcache" "${BASE_DIR}/pont/data/meteo.json" || cp -f "$wcache" "${BASE_DIR}/pont/data/meteo.json" 2>/dev/null || true
  fi
  if [[ -s "$wcache" ]]; then
    read -r t code day wind tmin tmax < <(jq -r '[(.current.temperature_2m|round), .current.weather_code, .current.is_day, (.current.wind_speed_10m|round), (.daily.temperature_2m_min[0]|round), (.daily.temperature_2m_max[0]|round)] | @tsv' "$wcache" 2>/dev/null) || t=""
    if [[ -n "${t:-}" ]]; then
      case "$code" in
        0) wl="Ciel dégagé"; wi=$([[ $day == 1 ]] && echo "☀️" || echo "🌙") ;;
        1|2) wl="Éclaircies"; wi=$([[ $day == 1 ]] && echo "⛅" || echo "☁️") ;;
        3) wl="Couvert"; wi="☁️" ;;
        45|48) wl="Brouillard"; wi="🌫️" ;;
        51|53|55|56|57) wl="Bruine"; wi="🌦️" ;;
        61|63|65|66|67|80|81|82) wl="Pluie"; wi="🌧️" ;;
        71|73|75|77|85|86) wl="Neige"; wi="❄️" ;;
        95|96|99) wl="Orage"; wi="⛈️" ;;
        *) wl="—"; wi="🌡️" ;;
      esac
      weather="<span>${wi} ${WEATHER_CITY} : <b>${t} °C</b>, ${wl} (${tmin}° / ${tmax}°, 💨 ${wind} km/h)</span>"
    fi
  fi
fi

# Inscriptions ouvertes sur un tracker privé où le navire n'a pas de compte (trackers-inscriptions.timer, toutes les 6 h)
insc_json=$(jq -c '[.sites[]? | select(.signaler == true) | {nom, url}]' "${BASE_DIR}/reglages/inscriptions.json" 2>/dev/null) || insc_json="[]"
[[ -n "$insc_json" ]] || insc_json="[]"
insc_html=$(jq -r 'map("<a href=\"\(.url)\" target=\"_blank\" rel=\"noopener\">\(.nom | @html)</a>") | join(", ")' <<<"$insc_json" 2>/dev/null)
if (( ${#down[@]} > 0 )); then
  style="is-danger"; title="${#down[@]} service(s) en panne : $(IFS=,; echo "${down[*]}" | sed 's/,/, /g')"
elif (( wait > 0 )); then
  style="is-warning"; title="Démarrage en cours (${ok}/${total} prêts)"
else
  style="is-success"; title="Tout fonctionne (${ok}/${total})"
fi
# Météo à gauche et état de la machine à droite sur une ligne, puis conteneurs sans carte (s'il y en a), puis logins.
content="<style>${css}</style>"
# Météo : bloc à part, placé par custom.css à droite dans l'en-tête du bandeau (à côté de « Tout fonctionne »)
[[ -n "$weather" ]] && content+="<div class=\"st-weather\">${weather}</div>"
# Métriques réduites au % d'utilisation ; le détail s'affiche au survol (title)
# Identifiants (homer-creds.html) : la 1re ligne (« Se connecter ») partage la ligne des métriques, à gauche
creds=$(cat "${BASE_DIR}/scripts/homer-creds.html" 2>/dev/null) || creds=""
login=${creds%%$'\n'*}; rest=""; [[ "$creds" == *$'\n'* ]] && rest=${creds#*$'\n'}
# Turbo : conseillé quand C411 est entièrement gratuit ; signalé s'il reste actif ensuite (bande passante des heures de
# pointe non préservée). Même information pour le Pont (systeme.json) et le bandeau.
TURBO_ACTIF=__TURBO_ACTIF__ turbo=""
# shellcheck disable=SC2050   # repère remplacé à l'installation
if [[ "__FREELEECH__" != false ]]; then
  c4=$(jq -r 'if .etat == "ok" then (.freeleech == true) else empty end' "${BASE_DIR}/reglages/c411-profil.json" 2>/dev/null) || c4=""
  if [[ "$c4" == true && "$TURBO_ACTIF" != true ]]; then turbo=proposer
  elif [[ "$c4" == false && "$TURBO_ACTIF" == true ]]; then turbo=encore; fi
fi
# Mêmes mesures pour le Pont (accueil unifié) : pont/data/systeme.json, lu par /api/systeme (hors invités)
if [[ -d "${BASE_DIR}/pont/data" ]]; then
  if [[ -z "$vpn" ]]; then vetat=""; elif [[ "$vpn" == *st-alert* ]]; then vetat=coupe; else vetat=ok; fi
  dlibre=$(timeout 10 df -P -h "$MEDIA_ROOT" 2>/dev/null | awk 'NR==2{print $4}' || true)
  nav=$(jq -c '{installee, derniere, disponible: (.disponible == true and (.dev | not))}' "${BASE_DIR}/reglages/navire.json" 2>/dev/null) || nav=null
  [[ -n "$nav" ]] || nav=null
  jq -n --argjson arrmada "$nav" --argjson inscriptions "${insc_json:-[]}" --arg turbo "$turbo" --arg vpn "$vetat" --argjson dpct "${dpct:-0}" --arg dlibre "${dlibre:-}" --arg dsante "${dsante:-}" --argjson cpu "${cpu:-0}" \
    --arg load "$load" --argjson mpct "${mpct:-0}" --arg mem "$mem" --argjson maj "$(date +%s)" --arg applis "$applis" \
    '{vpn:$vpn, disque:{pct:$dpct, libre:$dlibre, sante:$dsante}, cpu:$cpu, charge:$load, ram:{pct:$mpct, detail:$mem}, maj:$maj, arrmada:$arrmada, inscriptions:$inscriptions, turbo:$turbo,
      applis:[$applis | split("\n")[] | select(length > 0) | split("\t") | {id:.[0], etat:.[1], statut:.[2]}]}' \
    > "${BASE_DIR}/pont/data/systeme.json.tmp" 2>/dev/null && mv -f "${BASE_DIR}/pont/data/systeme.json.tmp" "${BASE_DIR}/pont/data/systeme.json" \
    || rm -f "${BASE_DIR}/pont/data/systeme.json.tmp"
fi
content+="<div class=\"st-line st-split\">${login}<div class=\"st-metrics\">${vpn:+<span>${vpn}</span>}<span class=\"${dcls}\" title=\"Disque : ${disk:-?}${dsante_txt:+ — santé : ${dsante_txt}}\">${dicon}${dlib}</span><span class=\"${ccls}\" title=\"Processeur (charge moyenne 1/5/15 min : ${load})\">${cicon}<span class=\"st-mot\">CPU </span>${cpu} %</span><span class=\"${mcls}\" title=\"Mémoire : ${mem}\">${micon}<span class=\"st-mot\">RAM </span>${mpct} %</span></div></div>"
[[ -n "$dots" ]] && content+="<div class=\"st-line\">${dots}</div>"
[[ -n "$insc_html" ]] && content+="<div class=\"st-line st-insc\">🎟️ Inscriptions ouvertes : ${insc_html} <span class=\"st-mot\">(page Réglages, Trackers privés)</span></div>"
[[ "$turbo" == proposer ]] && content+="<div class=\"st-line st-insc\">🚀 C411 est entièrement gratuit : le Turbo peut valoir le coup <span class=\"st-mot\">(il fait sauter les limites et le bridage des heures de pointe ; page Réglages, Partage et ratio)</span></div>"
[[ "$turbo" == encore ]] && content+="<div class=\"st-line st-insc\">⚠️ Freeleech terminé, Turbo encore actif <span class=\"st-mot\">(bande passante non préservée aux heures de pointe ; page Réglages, Partage et ratio)</span></div>"
content+="${rest}"

tmp=$(mktemp "${out}.XXXXXX") || exit 1
jq -n --arg t "$title" --arg s "$style" --arg c "$content" '{title:$t, style:$s, content:$c}' > "$tmp" \
  && chmod 644 "$tmp" && mv -f "$tmp" "$out" || rm -f "$tmp"
# Version anglaise du bandeau (status-en.json), servie aux navigateurs en anglais (voir traduire-en.py)
[[ -f "${BASE_DIR}/scripts/traduire-en.py" ]] && python3 -I "${BASE_DIR}/scripts/traduire-en.py" "$out" "${out%.json}-en.json.tmp" \
  && chmod 644 "${out%.json}-en.json.tmp" && mv -f "${out%.json}-en.json.tmp" "${out%.json}-en.json"
