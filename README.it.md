<p align="center">
  <img src="ArrMada_Documentation_images/logo-anime.webp" alt="ArrMada" width="180">
</p>

<h1 align="center">ArrMada</h1>

<p align="center">
  <b>Uno script tutto in uno per il media server di tutta la famiglia, e molto altro.</b><br>
  <sub>Self-hosted · Jellyfin / Plex · Sonarr · Radarr · Lidarr · Prowlarr · qBittorrent + VPN · Seerr · Navidrome · Authentik SSO · Pi-hole</sub><br>
  Su un semplice PC, anche vecchio.<br>
  Film, serie, musica, libri, TV in diretta e YouTube senza pubblicità, con un solo account.
</p>

<p align="center"><sub>ℹ️ So che altri progetti possono sembrare simili, alcuni con un nome quasi identico. ArrMada è piuttosto diverso e non offre le stesse funzioni: installa e cura tutto il server di casa (film, musica, libri, VPN, account della famiglia, aggiornamenti…), e probabilmente va più lontano su questo terreno.</sub></p>

<p align="center">
  <a href="https://github.com/d3fqon/ArrMada/releases/latest"><b>⬇️ Scarica l'ultima versione</b></a> ·
  <a href="https://d3fqon.github.io/ArrMada/">🌐 Sito web</a> ·
  <a href="ArrMada_Manuel_Equipage-it.md">Manuale dell'equipaggio</a> ·
  <a href="README.md">Descrizione completa (inglese)</a>
</p>

<p align="center">
  <a href="https://github.com/d3fqon/ArrMada/releases/latest"><img src="https://img.shields.io/github/v/release/d3fqon/ArrMada?label=version&color=2f62cf" alt="version"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/d3fqon/ArrMada?color=blue" alt="GPL-3.0"></a>
  <img src="https://img.shields.io/badge/Debian%20%7C%20Ubuntu%20%7C%20Fedora%20%7C%20Alma-%E2%9C%93-A81D33?logo=linux&logoColor=white" alt="Debian | Ubuntu | Fedora | AlmaLinux">
  <img src="https://img.shields.io/badge/Podman-rootless-892CA0?logo=podman&logoColor=white" alt="Podman rootless">
  <img src="https://img.shields.io/badge/lingue-6-success" alt="6 lingue">
  <a href="https://github.com/d3fqon/ArrMada"><img src="https://img.shields.io/github/stars/d3fqon/ArrMada?style=social" alt="stars"></a>
</p>

<p align="center"><sub><a href="README.md">🇬🇧 English</a> · <a href="README.fr.md">🇫🇷 Français</a> · <a href="README.de.md">🇩🇪 Deutsch</a> · <a href="README.es.md">🇪🇸 Español</a> · <a href="README.it.md">🇮🇹 Italiano</a> · <a href="README.pt-BR.md">🇧🇷 Português</a></sub></p>

<p align="center">
  <a href="https://youtu.be/wzObXdwPZ7k"><img src="ArrMada_Documentation_images/video-presentation.jpg" alt="ArrMada" width="780"></a><br>
  <sub><a href="https://youtu.be/wzObXdwPZ7k">▶️ Guarda il video di presentazione su YouTube (3 min)</a> · <a href="https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada_Presentation_it.mp4">scaricalo</a> · <a href="https://youtu.be/bcIf04qg7aU">🇬🇧 English version</a></sub>
</p>

> 🗣️ Questa pagina è stata tradotta con l'aiuto di uno strumento di traduzione automatica. L'autore prova soprattutto la versione francese; le correzioni dei madrelingua sono benvenute ([aprire una issue](https://github.com/d3fqon/ArrMada/issues)).

---

## ⚓ In due parole

Hai un PC che dorme in soffitta? ArrMada lo trasforma in un **media center autonomo** per la casa:

- 🎬 **Jellyfin**: film e serie sulla TV, sul PC, sul tablet o sul telefono, ognuno con il suo profilo (o **Plex**, come opzione);
- 📡 **TV in diretta** in Jellyfin: i grandi canali gratuiti del Paese via Internet, con loghi e guida dei programmi;
- 🙋 **Seerr**: chiedi un film, la nave va a prenderlo, lo sistema e avvisa quando è pronto;
- 🎵 **Navidrome**: musica e radio italiane, con testi e copertine (o **Airsonic**, come opzione);
- 📚 **Calibre-Web**: libri, online o sull'e-reader, con i generi in italiano;
- 📺 **Invidious**: YouTube senza pubblicità né tracciamento;
- 🔑 **Un solo account** per tutte le app, 🛡️ **meno pubblicità** su tutti i dispositivi (Pi-hole);
- 📜 **Modalità libera da diritti**, predefinita: senza VPN né account, 100% legale (film di pubblico dominio, musica libera, classici). I download sono facoltativi, disattivati di default, richiedono **il tuo abbonamento VPN a pagamento** (non incluso) e passano **sempre** da lì;
- 🔧 **Una pagina di impostazioni** nel browser, aggiornamenti verificati, backup ogni notte, check-up ogni mattina (con pulsante di riparazione), aggiornamento con un clic.

### 🧭 Due interfacce, ognuno sceglie la sua

<table>
<tr>
<td width="50%" align="center" valign="top"><img src="ArrMada_Documentation_images/le-pont-it.png" alt="Il Ponte, l'interfaccia unificata (consigliata): film, serie, musica e libri in un unico posto; «Riproduci» avvia il film lì stesso; gli ospiti entrano senza password"><br><b>🧭 Il Ponte, l'interfaccia unificata (consigliata)</b><br><sub>film, serie, musica e libri in un unico posto; «Riproduci» avvia il film lì stesso; gli ospiti entrano senza password</sub></td>
<td width="50%" align="center" valign="top"><img src="ArrMada_Documentation_images/accueil-en.png" alt="L'interfaccia classica: una scheda per app, per chi preferisce scegliere la propria"><br><b>🏠 L'interfaccia classica</b><br><sub>una scheda per app, per chi preferisce scegliere la propria</sub></td>
</tr>
</table>

### 📸 A bordo

<p align="center">
  <a href="https://d3fqon.github.io/ArrMada/demo/"><b>▶ Prova la demo online</b></a><br>
  <sub><i>Demo: dati fittizi, senza server, per imitare il più possibile un'installazione reale. I film sono opere libere (pubblico dominio o licenza libera) riprodotte da YouTube, con manifesti e ritratti d'epoca da Wikimedia Commons (<a href="pont/demo/img/CREDITS.md">crediti</a>); a casa tua arrivano dalla tua libreria.</i></sub>
</p>

<table>
<tr>
<td width="50%" align="center"><img src="ArrMada_Documentation_images/jellyfin-accueil.png" alt="Jellyfin: il cinema di famiglia"><br><sub>🎬 Jellyfin: il cinema di famiglia</sub></td>
<td width="50%" align="center"><img src="ArrMada_Documentation_images/navidrome-albums.png" alt="Navidrome: musica e radio"><br><sub>🎵 Navidrome: musica e radio</sub></td>
</tr>
<tr>
<td align="center"><img src="ArrMada_Documentation_images/seerr-decouvrir.png" alt="Seerr: chiedere un film"><br><sub>🙋 Seerr: chiedere un film</sub></td>
<td align="center"><img src="ArrMada_Documentation_images/reglages.png" alt="La pagina delle impostazioni, senza terminale"><br><sub>🔧 La pagina delle impostazioni, senza terminale</sub></td>
</tr>
</table>

## 🏴‍☠️ Una seedbox? Sì, e molto di più

In una frase, per gli esperti: **una seedbox e uno stack *arr con Jellyfin, installati con un solo comando, per casa.**

- **Come una seedbox** (opzione peer-to-peer, con il tuo abbonamento VPN): qBittorrent dietro la VPN, condivisione sui tracker privati con gestione del ratio, torrent gratuiti (« freeleech ») per alzare il ratio, cross-seeding.
- **Turbo**: toglie i limiti di qBittorrent e il freno delle ore di punta: durante un freeleech (la nave lo propone), di notte o per un periodo stabilito (ideale in vacanza), poi tornano le vostre impostazioni. Un tracker in freeleech ha la precedenza.
- **Non come una seedbox**: non si ferma al download, tutto arriva fino al divano (Jellyfin, il Ponte, profili della famiglia, sottotitoli, TV in diretta, libri, musica); gira in casa, sul tuo hardware, i tuoi dischi e il tuo NAS, non su un server noleggiato in un data center; è fatto per una famiglia che non vuole sapere cos'è un tracker (una procedura guidata, una pagina delle impostazioni, riparazioni automatiche); e il peer-to-peer è solo un'opzione: la modalità libera, predefinita, non richiede VPN e scarica solo opere di pubblico dominio, del tutto legale (oltre ai tuoi file e al tuo NAS).
- **E insieme a una seedbox a noleggio?** Nessun vero vantaggio, qualunque sia la configurazione (peer-to-peer affidato alla seedbox, o un misto dei due): una VPN costa pochi euro al mese, una seedbox da 5 a 20; a casa lo spazio è quello dei tuoi dischi (decine di TB) contro 1-4 TB a noleggio; e ArrMada si occupa già del ratio da solo (condivisione mantenuta, torrent gratuiti, cross-seeding). L'unico limite è la connessione di casa: con una linea lenta (ADSL, 4G) o un router che limita l'upload, una seedbox può ancora aiutare il ratio sui tracker privati più esigenti.

## 🌍 Lingua

ArrMada è nata in Francia e si rivolge prima di tutto alle famiglie francofone. La **prima domanda dell'assistente** porta le preimpostazioni in **italiano**: film doppiati, sottotitoli in italiano, radio e canali TV italiani, generi dei libri, siti di ricerca. **Il Ponte**, la pagina iniziale della famiglia, parla italiano, come il manuale dell'equipaggio; la pagina iniziale classica (schede) è in inglese; le impostazioni sono in italiano; i messaggi dello script restano in francese.

## 🧭 Cosa serve

- 💻 Un PC con 4 GB di memoria (8 consigliati), collegato a Internet. Provato su un PC del 2017.
- 🐧 Provato su **Debian 13**, **Ubuntu 24.04 LTS**, **Fedora 45** e **AlmaLinux 10** (SELinux attivo); dovrebbe funzionare anche sulle loro derivate (Rocky Linux, RHEL…), senza garanzia.
- 🏴‍☠️ Una VPN solo per i download. Senza VPN, la nave naviga in modalità libera da diritti.

## 🚀 Installazione

**La via più semplice: la chiavetta USB** (un PC da riciclare, nessuna conoscenza di Linux). Scarica [`ArrMada-USB.iso`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-USB.iso), copiala su una chiavetta USB con [balenaEtcher](https://etcher.balena.io), collega il PC al router con un cavo e avvialo dalla chiavetta. Scegli la lingua nel menu: ⚠️ **il disco del PC viene cancellato**, poi tutto si installa da solo. Quando lo schermo mostra l'indirizzo della nave (per esempio `http://blackpearl.local`, il nome è sorteggiato), apri quell'indirizzo da un telefono o un computer di casa: l'assistente prende il comando. Debian o Ubuntu già installato? La riga qui sotto fa lo stesso.

**Macchina virtuale pronta da importare**: [`ArrMada-VM.qcow2`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-VM.qcow2) per TrueNAS SCALE, Unraid e Proxmox VE, [`ArrMada-VM.ova`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-VM.ova) per VMware ESXi, VMware Workstation e VirtualBox. Importala (4 core e 8 GB di RAM consigliati, rete in modalità bridge) e avviala: la sua console mostra l'indirizzo dell'assistente. Il disco cresce da solo se lo ingrandisci (64 GB di default).

Sul server, incolla **una sola riga** nel terminale. **Debian** (chiede la password di root):

```bash
su - -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Ubuntu** e derivate (chiede la tua password):

```bash
sudo bash -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Fedora**, **AlmaLinux**, **Rocky Linux**, **RHEL** (chiede la tua password; SELinux può restare attivo):

```bash
sudo bash -c 'curl -fsSL https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

Lo script mostra poi l'indirizzo di un **assistente** da aprire da qualsiasi computer di casa: prima si sceglie la lingua, poi le fonti, la VPN e gli account della famiglia. Dopo 20–40 minuti, la pagina iniziale è su `http://<nome-macchina>.local`.

**Proxmox VE**: nella shell dell'host Proxmox, un solo comando crea la macchina virtuale e avvia l'installazione:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/d3fqon/ArrMada/main/proxmox/arrmada-vm.sh)"
```

## ⚠️ Avvertenza

ArrMada non è un programma di download: è uno **script di installazione e configurazione**. Non contiene, ospita né indicizza **alcuna opera**, e non inventa alcun software: installa componenti liberi e legali, pubblicati da anni dai loro autori (Jellyfin, Navidrome, Sonarr, Radarr, Prowlarr, qBittorrent, Calibre…), li preconfigura e li fa lavorare insieme. Come un coltellino svizzero, tutto dipende dall'uso che se ne fa.

- ✅ **Legale fin da subito**: la **modalità libera da diritti** (senza VPN né torrent) imbarca solo opere di pubblico dominio o con licenza libera (WikiFlix, Creative Commons, Progetto Gutenberg…), oltre ai tuoi dischi e file.
- 🏴‍☠️ **Sotto la tua responsabilità**: i **download via torrent** sono un'opzione, spuntata o no all'installazione. Attivi, scaricano ciò che la famiglia chiede e, con i download automatici, novità che la nave va a cercare da sola (film di successo, artisti e autori seguiti): sta a te lasciare solo ciò che hai il diritto di scaricare.
- ⚖️ **Cosa dice la legge**: scaricare o condividere un'opera protetta senza il permesso dei titolari dei diritti è illegale in Francia come nella maggior parte dei paesi. Un torrent condivide anche ciò che riceve, e questo conta come messa a disposizione. La copia privata non copre una fonte illecita, e una VPN protegge la privacy: non rende legale ciò che non lo è.

Il software è fornito «così com'è», senza garanzia.

## 📜 Licenza

Script: **GPL-3.0**; manuali e immagini: **CC BY-SA 4.0**. Dettagli, donazioni e l'elenco completo dei software a bordo: nel [README in inglese](README.md).
