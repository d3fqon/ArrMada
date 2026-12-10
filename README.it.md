<p align="center">
  <img src="ArrMada_Documentation_images/logo-anime.webp" alt="ArrMada" width="180">
</p>

<h1 align="center">ArrMada</h1>

<p align="center">
  <b>Uno script tutto in uno per il media server di tutta la famiglia, e molto altro.</b><br>
  Su un semplice PC, anche vecchio.<br>
  Film, serie, musica, libri, TV in diretta e YouTube senza pubblicità, con un solo account.
</p>

<p align="center">
  <a href="https://github.com/d3fqon/ArrMada/releases/latest"><b>⬇️ Scarica l'ultima versione</b></a> ·
  <a href="ArrMada_Manuel_Equipage-it.md">Manuale dell'equipaggio</a> ·
  <a href="README.md">Descrizione completa (inglese)</a>
</p>

<p align="center"><sub><a href="README.md">🇬🇧 English</a> · <a href="README.fr.md">🇫🇷 Français</a> · <a href="README.de.md">🇩🇪 Deutsch</a> · <a href="README.es.md">🇪🇸 Español</a> · <a href="README.it.md">🇮🇹 Italiano</a> · <a href="README.pt-BR.md">🇧🇷 Português</a></sub></p>

<p align="center">
  <a href="https://youtu.be/Ac8xPj0bcf0"><img src="ArrMada_Documentation_images/video-presentation.jpg" alt="ArrMada" width="780"></a><br>
  <sub><a href="https://youtu.be/Ac8xPj0bcf0">▶️ Video di presentazione (in inglese, 3 min)</a> · <a href="https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada_Presentation_it.mp4">🇮🇹 Scarica il video in italiano</a></sub>
</p>

> 🗣️ Questa pagina è stata tradotta con l'aiuto dell'IA. L'autore prova soprattutto la versione francese; le correzioni dei madrelingua sono benvenute ([aprire una issue](https://github.com/d3fqon/ArrMada/issues)).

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
- 📜 **Modalità libera da diritti**: senza VPN né account, 100% legale (film di pubblico dominio, musica libera, classici). I download sono facoltativi e passano **sempre** da una VPN;
- 🔧 **Una pagina di impostazioni** nel browser, aggiornamenti verificati, backup ogni notte, check-up ogni mattina, aggiornamento con un clic.

<p align="center">
  <img src="ArrMada_Documentation_images/accueil-en.png" alt="ArrMada" width="780">
</p>

## 🌍 Lingua

ArrMada è nata in Francia e si rivolge prima di tutto alle famiglie francofone. La **prima domanda dell'assistente** porta le preimpostazioni in **italiano**: film doppiati, sottotitoli in italiano, radio e canali TV italiani, generi dei libri, siti di ricerca. La pagina iniziale e quella delle impostazioni sono in inglese, il manuale dell'equipaggio in italiano; i messaggi dello script restano in francese.

## 🧭 Cosa serve

- 💻 Un PC con 4 GB di memoria (8 consigliati), collegato a Internet. Provato su un PC del 2017.
- 🐧 Provato su **Debian 13**; dovrebbe funzionare anche su Ubuntu e derivate, senza garanzia.
- 🏴‍☠️ Una VPN solo per i download. Senza VPN, la nave naviga in modalità libera da diritti.

## 🚀 Installazione

Sul server, incolla **una sola riga** nel terminale. **Debian** (chiede la password di root):

```bash
su - -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Ubuntu** e derivate (chiede la tua password):

```bash
sudo bash -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

Lo script mostra poi l'indirizzo di un **assistente** da aprire da qualsiasi computer di casa: prima si sceglie la lingua, poi le fonti, la VPN e gli account della famiglia. Dopo 15–30 minuti, la pagina iniziale è su `http://<nome-macchina>.local`.

**Proxmox VE**: nella shell dell'host Proxmox, un solo comando crea la macchina virtuale e avvia l'installazione:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/d3fqon/ArrMada/main/proxmox/arrmada-vm.sh)"
```

## ⚠️ Avvertenza

ArrMada è uno strumento di installazione e organizzazione. Non fornisce, ospita né indicizza **alcuna opera**. Scaricare o condividere un'opera protetta senza il permesso dei titolari dei diritti è illegale, con o senza VPN: ognuno risponde delle proprie richieste. ArrMada è pensata per la rete di casa e **non va esposta direttamente su Internet**.

## 📜 Licenza

Script: **GPL-3.0**; manuali e immagini: **CC BY-SA 4.0**. Dettagli, donazioni e l'elenco completo dei software a bordo: nel [README in inglese](README.md).
