#!/usr/bin/env python3
"""Documentation ArrMada : Markdown -> HTML (page web) + PDF (WeasyPrint), mise en page professionnelle.

Usage : python3 ArrMada_Documentation_outils/generer_doc.py /home/user   (contient les ArrMada_Manuel_*.md et ArrMada_Documentation_images/)
Deux manuels : ArrMada_Manuel_Equipage (la famille) et ArrMada_Manuel_Capitaine (l'administrateur), en français, et leur
version anglaise (…-en.md, facultative). Chacun donne son .html et son .pdf ; polices web communes dans ArrMada_Documentation_fonts/.
En anglais : « Table: légende », renvois « see 4.4 », « chapter 3 », « (appendix B) », « captain's manual, 4.10 ».
Renvois d'un manuel à l'autre, cliquables : « manuel de l'équipage, 6 », « manuel du capitaine, 4.10 » (« 3 et 4 » aussi).
Syntaxe propre au document : bloc d'en-tête --- clé: valeur --- (page de garde) ; « Tableau : légende » juste
avant un tableau ; ![légende longue](image "titre court") pour les figures (le titre court va dans la liste).
"""
import html, os, re, subprocess, sys, unicodedata
import markdown

D = os.path.abspath(sys.argv[1])
MANUELS = {  # fichier -> (nom dans le texte des renvois, titre court du lien vers l'autre manuel, langue)
    "ArrMada_Manuel_Equipage": ("manuel de l'équipage", "Manuel de l'équipage", "fr"),
    "ArrMada_Manuel_Capitaine": ("manuel du capitaine", "Manuel du capitaine", "fr"),
    "ArrMada_Manuel_Equipage-en": ("crew manual", "Crew manual", "en"),
    "ArrMada_Manuel_Capitaine-en": ("captain's manual", "Captain's manual", "en"),
    "ArrMada_Manuel_Equipage-de": ("Handbuch der Crew", "Handbuch der Crew", "de"),
    "ArrMada_Manuel_Equipage-es": ("manual de la tripulación", "Manual de la tripulación", "es"),
    "ArrMada_Manuel_Equipage-it": ("manuale dell'equipaggio", "Manuale dell'equipaggio", "it"),
    "ArrMada_Manuel_Equipage-pt-BR": ("manual da tripulação", "Manual da tripulação", "pt-BR"),
}
# Manuel pas encore traduit : le lien « l'autre manuel » mène à sa version anglaise
AUTRE_REPLI = {"Equipage": "ArrMada_Manuel_Capitaine-en", "Capitaine": "ArrMada_Manuel_Equipage-en"}
# Libellés de la mise en page, par langue
L = {
    "fr": {"figure": "Figure", "tableau": "Tableau", "marque_tab": "Tableau : ", "toc": "Table des matières", "sommaire": "Sommaire",
           "lof": "Liste des figures", "lot": "Liste des tableaux", "pdf": "Version PDF", "projet": "Projet", "version": "Version",
           "le_projet": "Le projet", "script": "Script d'installation", "plateforme": "Plateforme", "version_du": "Version du ",
           "pied": "Logiciel libre, créé par d3fqon · github.com/d3fqon/ArrMada · Manuel sous licence CC BY-SA 4.0",
           "ref": r"\b(voir (?:la )?|chapitre )", "annexe": "annexe", "liaisons": "(?:, | à | et )", "et": "et", "chapitre": "chapitre"},
    "en": {"figure": "Figure", "tableau": "Table", "marque_tab": "Table: ", "toc": "Table of contents", "sommaire": "Contents",
           "lof": "List of figures", "lot": "List of tables", "pdf": "PDF version", "projet": "Project", "version": "Version",
           "le_projet": "The project", "script": "Install script", "plateforme": "Platform", "version_du": "Version of ",
           "pied": "Free software, created by d3fqon · github.com/d3fqon/ArrMada · Manual licensed under CC BY-SA 4.0",
           "ref": r"\b([Ss]ee (?:section )?|[Cc]hapter |[Ss]ection )", "annexe": "appendix", "liaisons": "(?:, | to | and )", "et": "and", "chapitre": "chapter"},
    "de": {"figure": "Abbildung", "tableau": "Tabelle", "marque_tab": "Tabelle: ", "toc": "Inhaltsverzeichnis", "sommaire": "Inhalt",
           "lof": "Abbildungsverzeichnis", "lot": "Tabellenverzeichnis", "pdf": "PDF-Version", "projet": "Projekt", "version": "Version",
           "le_projet": "Das Projekt", "script": "Installationsskript", "plateforme": "Plattform", "version_du": "Stand: ",
           "pied": "Freie Software, erstellt von d3fqon · github.com/d3fqon/ArrMada · Handbuch unter der Lizenz CC BY-SA 4.0",
           "ref": r"\b([Ss]iehe (?:Abschnitt )?|[Kk]apitel |[Aa]bschnitt )", "annexe": "Anhang", "liaisons": "(?:, | bis | und )", "et": "und", "chapitre": "Kapitel"},
    "es": {"figure": "Figura", "tableau": "Tabla", "marque_tab": "Tabla: ", "toc": "Índice", "sommaire": "Índice",
           "lof": "Lista de figuras", "lot": "Lista de tablas", "pdf": "Versión PDF", "projet": "Proyecto", "version": "Versión",
           "le_projet": "El proyecto", "script": "Script de instalación", "plateforme": "Plataforma", "version_du": "Versión del ",
           "pied": "Software libre, creado por d3fqon · github.com/d3fqon/ArrMada · Manual con licencia CC BY-SA 4.0",
           "ref": r"\b([Vv]er (?:la sección )?|[Cc]apítulo |[Ss]ección )", "annexe": "anexo", "liaisons": "(?:, | a | y )", "et": "y", "chapitre": "capítulo"},
    "it": {"figure": "Figura", "tableau": "Tabella", "marque_tab": "Tabella: ", "toc": "Indice", "sommaire": "Indice",
           "lof": "Elenco delle figure", "lot": "Elenco delle tabelle", "pdf": "Versione PDF", "projet": "Progetto", "version": "Versione",
           "le_projet": "Il progetto", "script": "Script di installazione", "plateforme": "Piattaforma", "version_du": "Versione del ",
           "pied": "Software libero, creato da d3fqon · github.com/d3fqon/ArrMada · Manuale con licenza CC BY-SA 4.0",
           "ref": r"\b([Vv]edi (?:la sezione )?|[Cc]apitolo |[Ss]ezione )", "annexe": "appendice", "liaisons": "(?:, | a | e )", "et": "e", "chapitre": "capitolo"},
    "pt-BR": {"figure": "Figura", "tableau": "Tabela", "marque_tab": "Tabela: ", "toc": "Sumário", "sommaire": "Sumário",
           "lof": "Lista de figuras", "lot": "Lista de tabelas", "pdf": "Versão PDF", "projet": "Projeto", "version": "Versão",
           "le_projet": "O projeto", "script": "Script de instalação", "plateforme": "Plataforma", "version_du": "Versão de ",
           "pied": "Software livre, criado por d3fqon · github.com/d3fqon/ArrMada · Manual sob a licença CC BY-SA 4.0",
           "ref": r"\b([Vv]er (?:a seção )?|[Cc]apítulo |[Ss]eção )", "annexe": "anexo", "liaisons": "(?:, | a | e )", "et": "e", "chapitre": "capítulo"},
}
# Textes des liens de dons, par langue (repli : anglais)
DONS = {
    "fr": ("💳 Don mensuel ou ponctuel, montant libre (PayPal)", "☕ Offrir un café (Buy Me a Coffee)", "⭐ Le dépôt du projet",
           "*Les liens de dons arrivent bientôt : en attendant, un « merci capitaine ! » fait aussi plaisir.*"),
    "en": ("💳 Monthly or one-off donation, any amount (PayPal)", "☕ Buy a coffee (Buy Me a Coffee)", "⭐ The project repository",
           "*Donation links are coming soon: in the meantime, a « thank you, captain! » is always welcome.*"),
    "de": ("💳 Monatliche oder einmalige Spende, Betrag frei (PayPal)", "☕ Einen Kaffee spendieren (Buy Me a Coffee)", "⭐ Das Repository des Projekts",
           "*Die Spendenlinks kommen bald: Bis dahin freut sich der Kapitän auch über ein „Danke, Käpt'n!“.*"),
    "es": ("💳 Donación mensual o puntual, importe libre (PayPal)", "☕ Invitar a un café (Buy Me a Coffee)", "⭐ El repositorio del proyecto",
           "*Los enlaces de donación llegarán pronto: mientras tanto, un «¡gracias, capitán!» también se agradece.*"),
    "it": ("💳 Donazione mensile o una tantum, importo libero (PayPal)", "☕ Offrire un caffè (Buy Me a Coffee)", "⭐ Il repository del progetto",
           "*I link per le donazioni arriveranno presto: nel frattempo, un «grazie, capitano!» fa sempre piacere.*"),
    "pt-BR": ("💳 Doação mensal ou avulsa, valor livre (PayPal)", "☕ Pagar um café (Buy Me a Coffee)", "⭐ O repositório do projeto",
           "*Os links de doação chegam em breve: enquanto isso, um “valeu, capitão!” também é bem-vindo.*"),
}
FONTS = os.path.join(D, "ArrMada_Documentation_fonts")
SRC_FONTS = {  # fichier web -> police système (paquets fonts-inter, fonts-inconsolata)
    "Inter-Regular": "/usr/share/fonts/opentype/inter/Inter-Regular.otf",
    "Inter-Italic": "/usr/share/fonts/opentype/inter/Inter-Italic.otf",
    "Inter-SemiBold": "/usr/share/fonts/opentype/inter/Inter-SemiBold.otf",
    "Inter-Bold": "/usr/share/fonts/opentype/inter/Inter-Bold.otf",
    "InterDisplay-Bold": "/usr/share/fonts/opentype/inter/InterDisplay-Bold.otf",
    "Inconsolata": "/usr/share/fonts/truetype/inconsolata/Inconsolata.otf",
}
UNICODES = "U+0020-007E,U+00A0-00FF,U+0152-0153,U+2009,U+2010-2027,U+202F,U+2030-203A,U+20AC,U+2190-2195,U+2212,U+2264-2265"

# --- Polices web : sous-ensemble latin en WOFF2 (quelques dizaines de Ko chacune)
os.makedirs(FONTS, exist_ok=True)
for name, src in SRC_FONTS.items():
    out = os.path.join(FONTS, name + ".woff2")
    if not os.path.exists(out) or os.path.getmtime(out) < os.path.getmtime(src):
        subprocess.run([sys.executable, "-m", "fontTools.subset", src, f"--unicodes={UNICODES}",
                        "--flavor=woff2", "--layout-features=*", f"--output-file={out}"], check=True)

def slug(value, sep):
    v = unicodedata.normalize("NFKD", value).encode("ascii", "ignore").decode()
    v = re.sub(r"[^\w\s-]", "", v).strip().lower()
    return re.sub(r"[%s\s]+" % sep, sep, v)

# Liens de dons de l'auteur (ARRMADA_DON_* et ARRMADA_DEPOT, en tête du script) : posés à la place de @@DONS@@ dans les
# chapitres « Soutenir le projet ». Sans lien : une phrase d'attente.
def _var(n):
    try: t = open(os.path.join(D, "Projet_ArrMada_deploy-stack.sh"), encoding="utf-8").read()
    except OSError: return ""
    m = re.search(r'^' + n + r'="\$\{' + n + r':-([^}"]*)\}"', t, re.M)
    return m.group(1).strip() if m else ""

def dons_md(langue="fr"):
    en = langue != "fr"   # « : » sans espace avant, hors français
    t_pp, t_cafe, t_depot, t_attente = DONS.get(langue, DONS["en"])
    l = [f"- **{t}**{':' if en else ' :'} <{u}>" for t, u in (
        (t_pp, _var("ARRMADA_DON_PAYPAL")), (t_cafe, _var("ARRMADA_DON_CAFE")), (t_depot, _var("ARRMADA_DEPOT"))) if u]
    # Cryptomonnaies : un QR code par adresse (qrencode, comme la page Soutenir de l'accueil), avec le préfixe que
    # comprennent les portefeuilles (bitcoin:, ethereum:…). Sans qrencode : l'adresse seule.
    prefixe = {"bitcoin": "bitcoin", "btc": "bitcoin", "ethereum": "ethereum", "eth": "ethereum",
               "litecoin": "litecoin", "ltc": "litecoin", "monero": "monero", "xmr": "monero"}
    qr = []
    for c in filter(None, _var("ARRMADA_DON_CRYPTO").split("|")):
        nom, _, adr = c.partition(":")
        if not adr: continue
        fic = "qr-" + slug(nom, "-") + ".svg"
        uri = (prefixe[nom.lower()] + ":" + adr) if nom.lower() in prefixe else adr
        try:
            subprocess.run(["qrencode", "-t", "SVG", "-m", "2", "-l", "M", "-o",
                            os.path.join(D, "ArrMada_Documentation_images", fic), uri], check=True, capture_output=True)
            qr.append(f'<div class="qrd"><img src="ArrMada_Documentation_images/{fic}" alt="QR code {html.escape(nom)}">'
                      f'<b>{html.escape(nom)}</b><code>{html.escape(adr)}</code></div>')
        except (OSError, subprocess.CalledProcessError):
            l.append(f"- **{nom}**{':' if en else ' :'} `{adr}`")
    if qr:
        l.append("\n" + '<div class="qrdons">' + "".join(qr) + "</div>\n")
    if l: return "\n".join(l)
    return t_attente

def lire(nom):
    src = open(os.path.join(D, nom + ".md"), encoding="utf-8").read().replace("<!-- @@DONS@@ -->", "@@DONS@@").replace("@@DONS@@", dons_md(MANUELS[nom][2]))
    meta = {}
    m = re.match(r"---\n(.*?)\n---\n", src, re.S)
    if m:
        for line in m.group(1).splitlines():
            k, _, v = line.partition(":"); meta[k.strip()] = v.strip().strip('"')   # guillemets YAML facultatifs (GitHub lit aussi cet en-tête)
        src = src[m.end():]
    conv = markdown.Markdown(extensions=["tables", "fenced_code", "toc"], extension_configs={"toc": {"slugify": slug}})
    body = conv.convert(src)
    return meta, body, conv.toc_tokens

# Numéros des titres (« 4.10 », « 6 », « A ») -> identifiant d'ancre ; le premier rencontré l'emporte
def numbers(tokens, acc):
    for tk in tokens:
        mo = re.match(r"([0-9]+(?:\.[0-9]+)?|[A-Z])\.?\s", tk["name"])
        if mo: acc.setdefault(mo.group(1), tk["id"])
        numbers(tk["children"], acc)
    return acc

LUS = {nom: lire(nom) for nom in MANUELS if os.path.exists(os.path.join(D, nom + ".md"))}
NUMS = {nom: numbers(lu[2], {}) for nom, lu in LUS.items()}
# « manuel de l'équipage, 6 » / « manuel du capitaine, 4.10 et 4.11 » -> liens vers l'autre manuel (de la même langue)
def ext_re(langue):
    lg = L[langue]
    noms = "|".join(re.escape(t) for t, _, l in MANUELS.values() if l == langue)
    return re.compile(r"(?i)\b(" + noms + r"), ((?:" + lg["chapitre"] + " |" + lg["annexe"] + r" )?(?:[0-9]+(?:\.[0-9]+)?|[A-D])(?: " + lg["et"] + r" [0-9]+(?:\.[0-9]+)?)*)")

def rendre(nom, meta, body, toc_tokens):
  HTML, PDF = (os.path.join(D, nom + e) for e in (".html", ".pdf"))
  langue = MANUELS[nom][2]; lg = L[langue]; EXT = ext_re(langue)
  autre = next((n for n in MANUELS if n != nom and MANUELS[n][2] == langue and os.path.exists(os.path.join(D, n + ".md"))), None) \
      or AUTRE_REPLI["Equipage" if "Equipage" in nom else "Capitaine"]

  body = re.sub(r"\s*<hr />\s*", "\n", body)                      # séparateurs : remplacés par les sauts de page
  body = body.replace("<blockquote>", '<blockquote class="note">')

  figures, tables = [], []
  def fig(mo):
      attrs = dict(re.findall(r'(\w+)="([^"]*)"', mo.group(1)))
      n = len(figures) + 1; fid = f"figure-{n}"
      short = attrs.get("title") or attrs.get("alt", "")
      figures.append((fid, n, short))
      cls = ' class="schema"' if attrs["src"].endswith(".svg") else ""
      return (f'<figure id="{fid}"{cls}><img src="{attrs["src"]}" alt="{attrs.get("alt", "")}" loading="lazy">'
              f'<figcaption><span class="num">{lg["figure"]} {n}</span>{attrs.get("alt", "")}</figcaption></figure>')
  body = re.sub(r"<p><img ([^>]*?)\s*/?></p>", fig, body)

  def tab(mo):
      n = len(tables) + 1; tid = f"tableau-{n}"
      tables.append((tid, n, html.unescape(mo.group(1))))
      return f'<div class="tw"><table id="{tid}"><caption><span class="num">{lg["tableau"]} {n}</span>{mo.group(1)}</caption>'
  body = re.sub(r"<p>" + re.escape(lg["marque_tab"]) + r"(.*?)</p>\s*<table>", tab, body)
  body = body.replace("</table>", "</table></div>")
  assert "<table>" not in body, f"tableau sans légende « {lg['marque_tab']}… »"
  # Tableau long (plus de 8 lignes) : il peut se couper d'une page à l'autre (en-tête répété). Sinon, poussé entier à la
  # page suivante, il laisserait derrière lui une page presque vide.
  body = re.sub(r'<div class="tw">(<table\b(?:(?!</table>).)*</table>)',
                lambda mo: ('<div class="tw long">' if mo.group(1).count("<tr") > 18 else '<div class="tw">') + mo.group(1), body, flags=re.S)
  # Mise en page : un titre de section reste collé au paragraphe, à la liste ou à la figure qui le suit (jamais seul en bas de page)
  body = re.sub(r'(<h([23])\b[^>]*>(?:(?!</h\2>).)*</h\2>)\s*(<(p|figure|pre|blockquote)[\s>](?:(?!<h[1-6]).)*?</\4>|<(ul|ol)>(?:(?!<(?:ul|ol)>|<h[1-6]).)*?</\5>)',
                r'<div class="ensemble">\1\3</div>', body, flags=re.S)
  body = re.sub(r'(<h2\b[^>]*>(?:(?!</h2>).)*</h2>)\s*<div class="ensemble">', r'<div class="ensemble">\1', body, flags=re.S)   # chapitre + 1re section
  body = re.sub(r'(</h[23]>)\s*<div class="tw( long)?">', r'\1<div class="tw\2 apres-titre">', body)                                          # titre + tableau
  # Bloc titre dont le texte est très court (une phrase d'introduction) : l'élément suivant le rejoint (liste, code, paragraphe),
  # ou, si c'est un tableau, ne peut pas en être séparé
  def _court(mo):
      texte = re.sub(r"<[^>]+>", "", mo.group(1).split("</h3>")[-1].split("</h2>")[-1])
      if len(texte) > 220:
          return mo.group(0)
      suite = mo.group(2)
      if suite.startswith('<div class="tw'):
          return mo.group(0).replace(suite, suite[:-2] + ' apres-titre">', 1)
      return '<div class="ensemble">' + mo.group(1) + suite + '</div>'
  body = re.sub(r'<div class="ensemble">((?:(?!</div>).)*)</div>\s*(<div class="tw(?: long)?">|<pre>(?:(?!</pre>).)*</pre>|<(?:ul|ol)>(?:(?!<(?:ul|ol)>|<h[1-6]).)*?</(?:ul|ol)>|<p>(?:(?!</p>).)*</p>)',
                _court, body, flags=re.S)
  # Chapitre à introduction courte : il reste avec sa première section
  def _chapitre(mo):
      texte = re.sub(r"<[^>]+>", "", mo.group(1).split("</h2>")[-1])
      return mo.group(0) if len(texte) > 400 else '<div class="ensemble">' + mo.group(1) + mo.group(2) + '</div>'
  body = re.sub(r'<div class="ensemble">(<h2\b(?:(?!</div>).)*)</div>\s*<div class="ensemble">((?:(?!</div>).)*)</div>', _chapitre, body, flags=re.S)
  body = re.sub(r'<div class="ensemble">(<h2\b(?:(?!</div>).)*)</div>\s*(<h3\b[^>]*>(?:(?!</h3>).)*</h3>)(?=<div class="tw(?: long)? apres-titre">)',
                _chapitre, body, flags=re.S)   # … ou avec le titre de sa première section, si celle-ci commence par un tableau

  # --- Table des matières, listes des figures et des tableaux
  def toc_list(tokens):
      items = []
      for t in tokens:
          sub = toc_list(t["children"]) if t["children"] else ""
          items.append(f'<li class="l{t["level"]}"><a href="#{t["id"]}">{t["name"]}</a>{sub}</li>')
      return "<ul>" + "".join(items) + "</ul>"
  toc_html = toc_list(toc_tokens)

  # --- Renvois cliquables (« voir 4.4 », « chapitre 3 », « (4.10) », « (annexe B) ») dans le manuel, et vers l'autre manuel
  num = NUMS[nom]
  REF = re.compile(lg["ref"] + r"([0-9]+(?:\.[0-9]+)?)(?![0-9.]*[0-9])")
  PAREN = re.compile(r"\((" + lg["annexe"] + r" [A-Z]|[0-9]+\.[0-9]+(?:" + lg["liaisons"] + r"[0-9]+\.[0-9]+)*)\)")
  def link_refs(chunk):
      def sub(mo):
          tid = num.get(mo.group(2))
          return f'{mo.group(1)}<a class="xref" href="#{tid}">{mo.group(2)}</a>' if tid else mo.group(0)
      def psub(mo):
          if mo.group(0).startswith("(" + lg["annexe"]):
              tid = num.get(mo.group(1)[-1])
              return f'({lg["annexe"]} <a class="xref" href="#{tid}">{mo.group(1)[-1]}</a>)' if tid else mo.group(0)
          nums = re.findall(r"[0-9]+\.[0-9]+", mo.group(0))
          if not all(n in num for n in nums): return mo.group(0)
          return re.sub(r"[0-9]+\.[0-9]+", lambda m: f'<a class="xref" href="#{num[m.group(0)]}">{m.group(0)}</a>', mo.group(0))
      def esub(mo):   # vers l'autre manuel
          cible = next((n for n, (t, _, l) in MANUELS.items() if t == mo.group(1).lower() and l == langue), None)
          if cible == nom or cible not in NUMS: return mo.group(0)
          def un(m):
              tid = NUMS[cible].get(m.group(0))
              return f'<a class="xref ext" href="{cible}.html#{tid}">{m.group(0)}</a>' if tid else m.group(0)
          return mo.group(1) + ", " + re.sub(r"[0-9]+(?:\.[0-9]+)?|\b[A-D]$", un, mo.group(2))
      out, inside = [], 0
      for piece in re.split(r"(<[^>]+>)", chunk):
          if piece.startswith("<"):
              tag = re.match(r"</?(\w+)", piece)
              if tag and tag.group(1) in ("code", "a", "pre", "h1", "h2", "h3"):
                  inside += -1 if piece.startswith("</") else 1
              out.append(piece)
          else:
              if inside: out.append(piece); continue
              parts_ = EXT.split(piece)   # les renvois vers l'autre manuel d'abord, sans repasser dessus ensuite
              res = []
              for k in range(0, len(parts_), 3):
                  res.append(REF.sub(sub, PAREN.sub(psub, parts_[k])))
                  if k + 2 < len(parts_): res.append(esub(re.match(EXT, parts_[k + 1] + ", " + parts_[k + 2])))
              out.append("".join(res))
      return "".join(out)
  body = link_refs(body)
  nrefs = body.count('class="xref"')
  lof = "".join(f'<li><a href="#{i}"><span class="num">{lg["figure"]} {n}</span>{html.escape(t)}</a></li>' for i, n, t in figures)
  lot = "".join(f'<li><a href="#{i}"><span class="num">{lg["tableau"]} {n}</span>{html.escape(t)}</a></li>' for i, n, t in tables)

  logo = open(os.path.join(D, "ArrMada_Documentation_images", "logo.svg"), encoding="utf-8").read()
  logo = re.sub(r'\s(width|height)="\d+"', "", logo.replace("<title>ArrMada</title>", ""), count=2)
  favicon = "data:image/svg+xml," + re.sub(r"[\n\"#%<>]", lambda c: {"\n": " ", '"': "'", "#": "%23", "%": "%25", "<": "%3C", ">": "%3E"}[c.group(0)], logo)
  E = html.escape
  title = meta.get("titre", "ArrMada")
  lien_autre = f' <a class="side-pdf" href="{autre}.html">{E(MANUELS[autre][1])} →</a>' if autre in LUS else ""

  css = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "doc_style.css"), encoding="utf-8").read()
  css = css.replace('"Version du @@VERSION@@"', '"' + lg["version_du"] + '@@VERSION@@"').replace('content: "Sommaire"', 'content: "' + lg["sommaire"] + '"')
  css = css.replace("@@VERSION@@", meta.get("version", "")).replace("@@TITRE@@", title).replace("@@SOUSTITRE@@", meta.get("sous-titre", "Documentation"))
  # Logo des en-têtes de page du PDF : le même SVG, en 4,5 mm (WeasyPrint prend la taille écrite dans le SVG)
  import base64
  logo_entete = logo.replace("<svg ", '<svg width="4.5mm" height="4.5mm" ', 1)
  css = css.replace("@@LOGO_ENTETE@@", "data:image/svg+xml;base64," + base64.b64encode(logo_entete.encode()).decode())


  page = f"""<!DOCTYPE html>
  <html lang="{langue}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{E(title)} — {E(meta.get("sous-titre", "Documentation"))}</title>
  <meta name="author" content="{lg["projet"]} {E(title)}"><meta name="description" content="{E(meta.get("description", ""))}">
  <meta name="dcterms.created" content="{E(meta.get("version", ""))}">
  <link rel="icon" href="{favicon}">
  <style>
  {css}
  </style></head><body>
  <header class="cover" id="top">
    <div class="cover-band">
      <div class="cover-logo">{logo}</div>
      <div class="cover-kicker">{lg["projet"]} {E(title)}</div>
      <div class="cover-title">{E(title)}</div>
      <div class="cover-subtitle">{E(meta.get("sous-titre", ""))}</div>
      <div class="cover-desc">{E(meta.get("description", ""))}</div>
    </div>
    <dl class="cover-meta">
      <div><dt>{lg["version"]}</dt><dd>{E(meta.get("version", ""))}</dd></div>
      <div><dt>{lg["le_projet"]}</dt><dd>{E(meta.get("contexte", ""))}</dd></div>
      <div><dt>{lg["script"]}</dt><dd><code>{E(meta.get("script", ""))}</code></dd></div>
      <div><dt>{lg["plateforme"]}</dt><dd>{E(meta.get("systeme", ""))}</dd></div>
    </dl>
    <div class="cover-foot">{lg["pied"]}</div>
  </header>
  <nav class="toc front" id="sommaire" aria-label="{lg["toc"]}">
    <h1 class="front-title">{lg["toc"]}</h1>
    {toc_html}
  </nav>
  <section class="lists front">
    <h1 class="front-title" id="liste-figures">{lg["lof"]}</h1>
    <ul class="lof">{lof}</ul>
    <h1 class="front-title" id="liste-tableaux">{lg["lot"]}</h1>
    <ul class="lot">{lot}</ul>
  </section>
  <aside class="sidetoc" id="sidetoc" aria-label="{lg["sommaire"]}">
    <a class="side-brand" href="#top"><span class="side-logo">{logo}</span><span>{E(title)}<small>{E(meta.get("sous-titre", "Documentation"))}</small></span></a>
    <a class="side-pdf" href="{nom}.pdf">{lg["pdf"]}</a>{lien_autre}
    {toc_html}
    <div class="side-lists"><a href="#liste-figures">{lg["lof"]}</a><a href="#liste-tableaux">{lg["lot"]}</a></div>
  </aside>
  <button class="side-toggle" id="side-toggle" aria-controls="sidetoc" aria-expanded="false">☰ {lg["sommaire"]}</button>
  <main>
  {body}
  </main>
  <script>
  // Sommaire latéral : surligne la section en cours de lecture ; sur petit écran, s'ouvre par le bouton.
  (() => {{
    const side = document.getElementById("sidetoc"), btn = document.getElementById("side-toggle");
    const links = new Map([...side.querySelectorAll("a[href^='#']")].map(a => [a.getAttribute("href").slice(1), a]));
    const heads = [...document.querySelectorAll("main h1[id], main h2[id], main h3[id]")];
    let cur = null;
    const mark = () => {{
      let id = null;
      for (const h of heads) {{ if (h.getBoundingClientRect().top < 120) id = h.id; else break; }}
      if (id === cur) return; cur = id;
      side.querySelectorAll(".active, .open").forEach(e => e.classList.remove("active", "open"));
      const a = id && links.get(id); if (!a) return;
      a.classList.add("active");
      for (let li = a.closest("li"); li; li = li.parentElement.closest("li")) li.classList.add("open");
      const r = a.getBoundingClientRect(), s = side.getBoundingClientRect();
      if (r.top < s.top + 60 || r.bottom > s.bottom - 20) a.scrollIntoView({{block: "center"}});
    }};
    document.addEventListener("scroll", mark, {{passive: true}}); mark();
    btn.addEventListener("click", () => {{ const o = side.classList.toggle("shown"); btn.setAttribute("aria-expanded", o); }});
    side.addEventListener("click", e => {{ if (e.target.closest("a") && innerWidth < 1100) {{ side.classList.remove("shown"); btn.setAttribute("aria-expanded", false); }} }});
  }})();
  </script>
  </body></html>
  """
  open(HTML, "w", encoding="utf-8").write(page)
  subprocess.run(["weasyprint", "--quiet", "-e", "utf-8", "--presentational-hints", HTML, PDF], check=True)
  print(f"{nom} : {len(figures)} figures, {len(tables)} tableaux, {nrefs} renvois -> {HTML}, {PDF}")


if not LUS:
    sys.exit("Aucun manuel (ArrMada_Manuel_Equipage.md, ArrMada_Manuel_Capitaine.md) dans " + D)
for nom, (meta, body, toc_tokens) in LUS.items():
    rendre(nom, meta, body, toc_tokens)
