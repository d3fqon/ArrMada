---
titre: ArrMada
sous-titre: Manuale dell'equipaggio
description: "Film, serie, musica, libri: la guida per tutta la famiglia"
version: 28 dicembre 2026 (v1.24.0)
contexte: Un PC trasformato in centro multimediale autonomo
script: Projet_ArrMada_deploy-stack.sh
systeme: Debian 13, Ubuntu 24.04, Fedora 45, AlmaLinux 10 · Podman rootless
---

# Benvenuti a bordo

ArrMada è il server multimediale di casa: film, serie, musica, libri e YouTube senza pubblicità, tutto in un unico posto, per tutta la famiglia. Questo è il manuale dell'**equipaggio**: spiega come usare tutto, senza gergo e senza installare niente. Chi ha preparato il server e lo cura, il **capitano**, ha il suo: il *manuale del capitano* (per ora in inglese e in francese).

> ⚓ **Un manuale che parla da marinaio.** Qui le parole del mare e dei pirati rendono le cose più facili da immaginare: il server è una **nave**, la famiglia il suo **equipaggio**, il disco rigido la sua **stiva**, e le applicazioni sono **marinai**, ognuno al suo posto.
>
> È un occhiolino al nome del progetto, ArrMada (vedi «Perché "ArrMada"?», più avanti), e a tutta una galleria di riferimenti, da *Peter Pan* a *Pirati dei Caraibi*. Non serve avere il piede marino: ogni immagine è spiegata la prima volta che compare, e il piccolo glossario in fondo traduce le parole tecniche nella lingua della terraferma.

> 🇫🇷 **Una nave arrivata dalla Francia.** ArrMada è nata in Francia. Impostata in italiano, porta i film doppiati in italiano, con sottotitoli in italiano, e le applicazioni parlano italiano. Alcune cose restano in inglese o in francese: la pagina iniziale (in inglese), alcune schermate di questo manuale e i nomi delle cartelle di rete (*Livres*, *Bibliothèque*).

> 🦜 **Due parole del pappagallo su questa traduzione.** L'autore non è bilingue, per quanto gli piacerebbe parlare tutte le lingue dei sette mari. Solo i manuali in francese escono dalla sua penna: questo è una traduzione automatica che nessuno a bordo ha riletto (quello inglese è stato riletto in parte, ma anche lì l'autore non è del tutto padrone della lingua). Se una frase suona come un pappagallo che ripete quel che ha sentito al porto, ecco il perché: le correzioni sono benvenute sul repository del progetto.

**Un solo indirizzo da ricordare: http://jollyrogerNN.local.** Tutto parte da lì: un clic su una scheda della pagina iniziale e via. Il capitolo 1 spiega come aprirla, l'11 cosa fare se qualcosa non va. Una parola sconosciuta? Il piccolo glossario in fondo la spiega in una frase.

> In questo manuale, `jollyrogerNN` è il nome del server e `192.168.1.X` il suo indirizzo. A casa tua, il capitano ti dirà quelli veri (per esempio `blackpearl`): basta sostituirli.

## Perché «ArrMada»?

Il nome è una parola composta, e nasconde più di un occhiolino.

**Prima di tutto «Arr».** I programmi che cercano e mettono in ordine da soli film, serie e musica si chiamano tutti *-arr*: Sonarr, Radarr, Lidarr, Prowlarr… Sono la famiglia degli «\*Arr». La desinenza è già di per sé uno scherzo: è l'«Arrr!» che gridano i pirati all'arrembaggio.

**Poi «Armada»:** dallo spagnolo *armada*, «flotta armata», come l'«Invincibile Armata» del 1588. Un'intera flotta che naviga insieme, come la trentina di servizi di questo server.

Vista dall'altra sponda, quell'«Arrr…» potrebbe anche essere l'ultima parola dell'Arcom, l'autorità francese contro la pirateria, scoprendo questa ArrMada all'orizzonte: un ultimo sussulto, soffocato prima di finire di pronunciare il proprio nome.

**E infine «pirata», una parola che vuol dire «tentare».** Dal latino *pirata*, preso dal greco *peira*: «il tentativo, la prova», la radice di **empirico** e di **esperto**. Il pirata è prima di tutto un audace che tenta la sorte; verso il 1700 le grandi potenze ne fanno un bandito dei mari, mentre suo cugino, il **corsaro**, fa lo stesso mestiere con il permesso del re.

La parola ha conservato un profumo d'avventura, dall'*Isola del tesoro* alle radio pirata. ArrMada non arrembra nessun galeone: il suo unico tentativo, nel senso greco, è fare tanto con poco, con un semplice PC e tutta una famiglia a bordo.

**Il logo** riprende la bandiera pirata: una musicassetta su due tibie incrociate, nata negli anni '80 con la campagna anticopia britannica «*Home Taping Is Killing Music*», poi ripresa sulla vela di *The Pirate Bay*.

**Le navi, infine,** portano il nome di una nave famosa, sorteggiato all'installazione: la **Jolly Roger** (la bandiera pirata, e la nave di Capitan Uncino in *Peter Pan*), la **Black Pearl**, l'**Olandese Volante** (`flyingdutchman`) o la **Queen Anne's Revenge** (*Pirati dei Caraibi*), l'**Executor** e il **Devastator** (gli Star Destroyer di Darth Vader), l'**Arcadia** (Capitan Harlock), o due vere: il **Belem** e l'**Hermione**. Il capitano di ArrMada non ha né uncino né coccodrillo alle calcagna: solo un tic-tac regolare, quello degli aggiornamenti, la domenica alle 4 del mattino. Un numero, se c'è («Black Pearl 02»), evita che due navi della rete si contendano lo stesso nome.

> La bandiera è pirata, ma l'equipaggio rispetta le regole. ArrMada non fornisce alcuna opera: configura programmi esistenti. Senza download, la nave imbarca solo opere libere e i tuoi file. Con i download, va a prendere ciò che l'equipaggio chiede e le novità che il capitano le ha permesso di seguire: ognuno resta responsabile delle proprie richieste, perché scaricare o condividere un film, un brano musicale o un libro protetti senza il permesso degli autori è illegale, anche con una VPN.

## L'equipaggio

Ogni servizio ha il suo posto a bordo. La famiglia ne incontra solo alcuni, tutti a un clic dalla pagina iniziale:

Tabella: I servizi dell'equipaggio

| A bordo | Servizio | A cosa serve | Capitolo |
|---|---|---|---|
| La plancia | Homer | La pagina iniziale: tutta la nave a colpo d'occhio | 2 |
| Il maestro d'armi | Authentik | Un solo account per tutti i servizi | 3 |
| La sala di proiezione | Jellyfin | Film, serie e TV, sul televisore, sul PC o sul telefono | 4 |
| Il libro dei desideri | Seerr | Chiedi un film, l'equipaggio fa il resto | 5 |
| Il tamburo di bordo | Navidrome | Musica e radio | 6 |
| La biblioteca di bordo | Calibre-Web e Bindery | Libri, online o sull'e-reader, e richieste di libri | 7 |
| Il cannocchiale | Invidious | YouTube senza pubblicità e senza tracciamento | 8 |
| Il mozzo | MeTube | Porta a bordo un video o la sua musica | 9 |

Dietro le quinte, una ventina di altri marinai cercano, scaricano, riordinano e sorvegliano giorno e notte. Nessuno deve conoscerli: è affare del capitano.

## Tutto è pronto: il lavoro nell'ombra

Accendi la TV, apri Jellyfin, e il film è lì. Fai partire la musica, appare la copertina, il testo scorre. Sembra semplicissimo. Non lo è affatto.

Di solito un appassionato impiega settimane a montare un server così: installare ogni applicazione, presentarla alle altre, creare dieci volte gli stessi account, regolare centinaia di opzioni. Qui tutto si fa in un solo passaggio:

- **Una trentina di applicazioni che si conoscono già**: si passano film, album e libri, e si sorvegliano a vicenda.
- **Un solo account per tutto**, profili senza password per la famiglia e account personali pronti.
- **Tutto in italiano**: film doppiati, interfacce in italiano, generi dei libri in italiano («Avventura» invece di «Submarines (Ships) -- Fiction»), sottotitoli se serve.
- **Una nave che non salpa vuota**: radio italiane, canali YouTube, artisti e autori seguiti, i successi del momento al cinema e perfino la TV in diretta via Internet.
- **Una stiva in ordine**: ogni film con il suo titolo e il suo genere, ogni album con la sua copertina, ogni libro sul suo scaffale.
- **Una casa più tranquilla**: pubblicità bloccata su tutti i dispositivi, e download che passano da un tunnel discreto (VPN).
- **Una nave che si cura da sola**: aggiornamenti controllati prima di installarli, pulizia del disco, check-up ogni mattina, allerta al capitano se qualcosa non va.

> **Una parola da bordo.** Dietro ogni scheda della pagina iniziale ci sono ore di prove e di guasti: uno script d'installazione diventato così grande che è stato diviso, come si mette in ordine una stiva, in un breve direttore d'orchestra che legge in ordine diciannove tappe (impostazioni, sistema, dischi, app, account, test…) e una cinquantina di strumenti a bordo che si prendono cura della nave ogni giorno; più di 130 opzioni, una trentina di test a ogni installazione. Se tu non hai niente da fare, è grazie al lavoro del capitano. Un grazie o un bicchiere di rum gli fa sempre piacere.

**La nave in sezione.** Una nave è come un iceberg: se ne vede solo la punta. Sul **ponte**, la famiglia: pagina iniziale, film, musica, libri. Nella **stiva**, una piccola ciurma lavora giorno e notte, senza mai chiedere pause né rum.

![La nave in sezione. In alto il ponte: ciò che vede la famiglia. In basso la stiva, dove tutto avviene da solo. In rosso, il viaggio di un film: (1) chiesto in Seerr, (2) annotato dai furieri, (3) cercato dalla vedetta, (4) scaricato attraverso il tunnel discreto, (5) riposto nella stanza del tesoro, (6) pronto in Jellyfin. Musica e libri seguono la stessa strada. (Didascalie in francese.)](ArrMada_Documentation_images/navire-en-coupe-equipage.svg "La nave in sezione, versione dell'equipaggio")

# La guida


## 1. Per prima cosa: aprire la pagina iniziale

**Un solo indirizzo da ricordare: http://jollyrogerNN.local.** Apre la pagina iniziale su qualsiasi computer, telefono o tablet di casa. Poi basta un clic su una scheda. Se non si apre, prova `http://192.168.1.X`: la «X» la sceglie il router, è indicata sullo schermo del server e nell'elenco dei dispositivi del router.

> ✅ **Impostazione consigliata: non toccare niente.** Tutto funziona così com'è, su tutti i dispositivi. La pagina iniziale si adatta da sola: non c'è niente da regolare.

**Due modalità, scelte da sole.** A seconda del dispositivo, la pagina iniziale apre i servizi in uno di questi due modi:

Tabella: Modalità normale e modalità di emergenza

| | Modalità normale | Modalità di emergenza |
|---|---|---|
| Quando? | il router (o il dispositivo) è stato regolato dal capitano | non è stato regolato niente |
| Accesso | una volta sola per tutti i servizi | ogni servizio chiede la sua password |
| Pubblicità | bloccata | non bloccata |

**Il segreto della modalità normale: la rubrica di bordo (DNS).** Per aprire un indirizzo come `jellyfin.jollyrogerNN.home`, ogni dispositivo chiede a una **rubrica**, il *DNS*, a quale apparecchio corrisponde. Di solito risponde il router, che della nave non ha mai sentito parlare. Se invece il dispositivo consulta la rubrica **del server**, ci guadagna due volte: ogni servizio ha il suo indirizzo, con una sola password per tutti, e gli indirizzi della pubblicità restano senza risposta: la pubblicità finisce fuori bordo, su tutti i dispositivi, anche dentro le app.

![La rubrica del server conosce gli indirizzi dei servizi e lascia senza risposta la pubblicità. (Didascalie in francese.)](ArrMada_Documentation_images/dns-annuaire.svg "Il DNS, rubrica di bordo")

**Per i curiosi (facoltativo).** La modalità normale è un po' più comoda. Meglio di tutto: chiederla al capitano, che la regola **una volta per tutta la casa** nel router. Se il router non lo permette, si può regolare un dispositivo a mano, dandogli come «DNS» l'indirizzo `192.168.1.X`:

- **Windows**: [guida di Microsoft](https://support.microsoft.com/it-it/windows/impostazioni-e-attivit%C3%A0-di-rete-essenziali-in-windows-f21a9bbc-c582-55cd-35e0-73431160a1b9); **Mac**: [guida di Apple](https://support.apple.com/it-it/guide/mac-help/mh14127/mac);
- **iPhone, iPad**: *Impostazioni → Wi-Fi →* (i) *→ Configura DNS → Manuale*;
- **Android**: più delicato (bisogna fissare anche l'indirizzo del telefono): chiedi al capitano.

> ⚠️ **Attenzione ai portatili.** Regolato a mano, il portatile si porta dietro questo DNS ovunque: in ufficio, in albergo o dagli amici, nessun sito si aprirebbe. Bisognerebbe rimetterlo su «automatico». Nel dubbio, non toccare niente: la modalità di emergenza funziona benissimo. Su un telefono, la regolazione vale solo per il Wi-Fi di casa.

## 2. La pagina iniziale

Apri **http://jollyrogerNN.local**. Ci trovi:

- una scheda per ogni servizio della famiglia (film, musica, libri, richieste…), con la sua spia (verde = online, arancione = in avvio, rosso = guasto);
- in alto, la **barra di stato**: il meteo, lo stato del server e le credenziali da inserire se una pagina chiede di accedere (un clic le copia);
- il menu **Administration**: gli strumenti del capitano, messi da parte perché la pagina iniziale resti della famiglia. L'equipaggio non ha niente da fare lì;
- il menu **Quick help**, che riassume l'essenziale di questa guida in schede;
- il piccolo elenco delle lingue in alto a destra, accanto al pulsante del tema: la pagina iniziale esiste in inglese e in francese (la versione italiana arriverà più avanti). Un browser impostato in italiano la mostra in inglese;
- i menu **Online manual** e **PDF manual**, che aprono questo manuale.

![La pagina iniziale (qui in francese): in alto lo stato del server, poi una scheda per servizio con la sua spia; in alto a destra, l'elenco delle lingue. Un clic su utente o password nella barra li copia (nascosti in questa immagine).](ArrMada_Documentation_images/accueil.png "La pagina iniziale Homer")

![La pagina Quick help (qui in francese): i primi passi, le app per telefono ed e-reader, e cosa conviene sapere.](ArrMada_Documentation_images/aide.png "La pagina Quick help della pagina iniziale")

**Tornare in porto con un clic.** In ogni applicazione aperta dalla pagina iniziale, una piccola **linguetta con la bandiera pirata** sul bordo sinistro dello schermo riporta alla pagina iniziale (con il Ponte, riporta al Ponte). Nell'app Jellyfin (telefono, TV) è la voce **Accueil ArrMada** del menu ☰.

![La linguetta con la bandiera pirata sul bordo sinistro (qui in Navidrome): un clic riporta alla pagina iniziale.](ArrMada_Documentation_images/bouton-accueil.png "Il pulsante per tornare alla pagina iniziale")

**In breve.** ① Aprire **Il Ponte** dalla pagina iniziale. ② Scegliere una scheda: **Film**, **Serie**, **Musica** o **Libri**. ③ Cliccare su **Riproduci**. Il resto, qui sotto, è per i curiosi.

**Il Ponte (« Le Pont » in francese): tutto in un solo posto.** La scheda **Il Ponte** della pagina iniziale (oppure http://pont.jollyrogerNN.home) apre un'interfaccia scura, in stile piattaforma di streaming. In cima alla home, una grande locandina propone di **Riprendere** il film iniziato; sotto, quello che stavi guardando, i film, le serie e gli album aggiunti di recente, poi le app per **Guardare, ascoltare, leggere** (Jellyfin, Navidrome, Calibre-Web, Invidious…), poi, più discrete, quelle per **Chiedere un contenuto** (Seerr, Lidarr, Bindery, MeTube: la nave fa il resto da sola) e, in fondo, come **sostenere ArrMada**. L'avatar si cambia in **Le mie preferenze → Il mio avatar** (o con un clic sul tuo nome, in alto a destra): un disegno della galleria, per categorie, o una foto; compare anche sulla TV, in Jellyfin. Le copertine stanno su due righe: **Mostra tutto +** fa vedere il resto. Le schede **Musica** e **Libri** compaiono solo se il capitano le ha lasciate attive. Le schede **Film**, **Serie**, **Musica** (per album o per **Artisti**) e **Libri** mostrano tutta la libreria, ordinata come preferisci; **Scopri** serve a cercare e chiedere un film o una serie con un tocco. Il monitoraggio del server resta a portata di mano nel menu **Altro**: **In corso**, **Calendario**, **Stato delle app**, **Aiuto** (primi passi, app per telefono ed e-reader con l'indirizzo da copiare, manuali), **Le mie preferenze**. **Riproduci** (o **Riprendi**) avvia subito il film a schermo intero, dal punto in cui ti eri fermato; Jellyfin ricorda la posizione e puoi finirlo sulla TV. **Vedi scheda** apre il film in Jellyfin (trailer, cast, scelta della versione). Una serie riprende dall'episodio successivo. Un album suona proprio lì: una piccola barra di riproduzione resta in basso mentre si naviga (e sulla schermata di blocco del telefono). Un libro apre la sua scheda: **Leggi** (PDF, nel browser) o **Scarica** (EPUB, per l'app di lettura del telefono). Navidrome, Calibre-Web e l'e-reader restano lì e ogni app conserva la sua scheda. Scuro o chiaro, in italiano o in altre cinque lingue: tutto in **Le mie preferenze**. Preferisci le schede? **Le mie preferenze → Interfaccia → Classica**, oppure **Apri la home classica** nel menu **Altro**: la scelta vale solo per questo dispositivo. Un clic sul tuo nome, in alto a destra: **Il mio account e password** ed **Esci** (da tutte le app in una volta).

## 3. Accedere

Un **solo account** (Authentik) apre tutti i servizi, una volta per sessione:

- indirizzo di accesso: http://auth.jollyrogerNN.home
- il tuo nome utente te lo dà il capitano; allo stesso indirizzo si cambia la password (in fondo alla pagina) e si esce (menu dell'avatar in alto a destra);

![La pagina di accesso sulla mappa del tesoro della nave: nome utente, poi password; sotto, la porta degli amici di passaggio (🧭 Entra come ospite, nella lingua della nave). Una volta dentro, tutti i servizi si aprono senza chiederla di nuovo. Jack il capitano veglia su Tortuga, il kraken delle richieste sui film chiesti.](ArrMada_Documentation_images/connexion-authentik.png "La pagina di accesso di Authentik")

![«Il mio account»: cambiare la password in fondo alla pagina.](ArrMada_Documentation_images/mon-compte.png "«Il mio account» in Authentik")

**Amici di passaggio?** Sotto il modulo, il pulsante **🧭 Entra come ospite** apre il Ponte senza account né password: film, serie, musica e libri già a bordo, nient'altro (né richieste, né impostazioni; delle app, solo Invidious, YouTube senza pubblicità), e non resta traccia di ciò che guardano. **Accedi**, in alto a destra, riporta al modulo.

Jellyfin e Invidious non hanno bisogno di questo accesso in casa. Navidrome, Calibre-Web, Seerr, Uptime Kuma e Portainer hanno **in più** la loro schermata di accesso.

## 4. Guardare un film o una serie — Jellyfin

- Browser: **http://jellyfin.jollyrogerNN.home** (o la scheda Jellyfin della pagina iniziale) → clicca sul tuo profilo, **lascia la password vuota** e clicca **Accedi**. Spunta «Ricordami»: il dispositivo resta collegato.
- TV / telefono: app **Jellyfin** (Android, Android TV, Fire TV), **Streamyfin** (iPhone, iPad) o **Swiftfin** (Apple TV). Di solito il server compare da solo nell'elenco dei server trovati: sceglilo. Altrimenti inserisci solo l'indirizzo del server (`192.168.1.X`, è sulla pagina iniziale), nient'altro: l'app trova il resto. Portare i film in viaggio: capitolo 10.
- **Il modo più semplice**: Il Ponte → *Altro* → *Aiuto* → **📲 Installa su questo dispositivo** (o la pagina iniziale classica → *Aiuto*). La pagina riconosce il dispositivo e propone: un collegamento ArrMada sul desktop o nella schermata Home, le app Jellyfin e musica giuste con l'indirizzo del server da copiare, e un codice QR da scansionare col telefono.
- **Sulla TV, passo per passo**: tasto *Home* del telecomando → lo store delle app (*Google Play* o *Appstore*) → cercare «Jellyfin» → *Installa* → aprirla: il server compare, sceglierlo, poi il proprio profilo. Una volta sola: poi l'app si apre direttamente.
- **Inviare dal telefono (Chromecast, Google TV)**: nell'app Jellyfin del telefono, il tasto *Trasmetti* (piccolo schermo in alto) manda il film sulla TV. Se la TV ha già l'app Jellyfin, meglio usarla: immagine migliore, e basta il telecomando.
- **Più schermi insieme**: sì, ognuno il suo. Quando una TV non sa leggere un film così com'è, il server lo converte in diretta: un vecchio PC ne regge uno o due alla volta, oltre l'immagine può scattare. Con il proprio account, ognuno ritrova dove era arrivato su qualsiasi schermo.

![1. Clicca sul tuo profilo (qui «famille», da te «famiglia», sotto la bandiera di ArrMada): le istruzioni sono proprio sotto.](ArrMada_Documentation_images/jellyfin-profils.png "Jellyfin: scegliere il profilo")

![2. Lascia la password vuota, spunta «Ricordami», poi «Accedi».](ArrMada_Documentation_images/jellyfin-mot-de-passe-vide.png "Jellyfin: accesso senza password")

![3. La pagina iniziale di Jellyfin: film, serie e TV in diretta, poi «Continua a guardare» e, più in basso, gli ultimi film e serie aggiunti (la musica è in Navidrome).](ArrMada_Documentation_images/jellyfin-accueil.png "Jellyfin: pagina iniziale")

**Una stiva in ordine.** Ogni film arriva con il suo titolo italiano; nella libreria «Film» si filtra per genere.

**I tesori del pubblico dominio.** La libreria **Film liberi** si riempie da sola, qualche film a notte: i grandi classici liberi da diritti (Chaplin, Keaton, *Metropolis*, *La corazzata Potëmkin*…) e cortometraggi, i più noti per primi. Allo stesso modo arriva musica libera in Navidrome (cartella «Libre») e classici della letteratura mondiale (in inglese) in biblioteca. Tutto legale, da guardare e condividere senza pensieri. Il capitano può anche fermarsi qui: senza download, la nave vive di questi tesori e dei tuoi file, senza Seerr e senza VPN.

**Un account per ciascuno.** Il profilo «famiglia» mescola tutto: il «Continua a guardare» dei genitori accanto ai cartoni dei più piccoli. Per questo il server prepara quattro account personali (**Profilo1**–**Profilo4**), ognuno con il suo «Continua a guardare», i suoi preferiti e ciò che ha già visto. Restano nascosti finché i genitori non li attivano: ne parlano con il capitano. Il profilo «famiglia» resta sempre lì, senza password. Il capitano crea o attiva un account in due minuti (pagina Impostazioni, pulsante **👥 Gestire l'equipaggio**): un nome utente e una password, gli stessi per l'accesso, i film e la musica. Per un bambino sceglie anche una **fascia d'età** (🧸 Piccolo: solo «T»; 🧒 Bambino: fino a «6+»; 🧑‍🎓 Ragazzo: «14+»; 🧑 Adulto: tutto; i livelli seguono la classificazione del paese del server, in Italia senza «16»); con l'anno di nascita, la fascia sale da sola con l'età. Può anche fissare un **tempo davanti allo schermo** giornaliero, da 30 minuti a 4 ore.

**In italiano, per favore.** Quando un film esiste in più lingue, Jellyfin fa partire da solo la **versione italiana**: niente più suppliche a John Wick perché parli la lingua di Dante. Per un'altra lingua, solo per quel film: nella sua scheda, il menu **Audio**, prima di avviare (o l'icona ⚙️ durante la riproduzione). Per passare **una volta per tutte** alla versione originale: icona del profilo → *Impostazioni* → *Riproduzione* → *Lingua audio preferita*. Un film senza versione italiana resta nella sua lingua originale.

![4. La scheda di un film (qui su un server francese): la traccia audio nella lingua dell'equipaggio è già scelta; il menu Audio propone le altre lingue.](ArrMada_Documentation_images/jellyfin-film-audio.png "Jellyfin: scegliere la lingua dell'audio")

**A ognuno la sua lingua.** Il capitano può regolare il suo account una volta per tutte (*Impostazioni* → 👥 *Equipaggio* → *Lingue*): film in versione originale o in un'altra lingua, sottotitoli solo se serve, sempre o mai, e in quale lingua. Uno guarda in originale con i sottotitoli, l'altro in italiano, dallo stesso file. E durante la visione in Le Pont, un menu in alto a destra cambia la **traccia audio** quando il film ne ha più di una: riprende dallo stesso punto. Nota: un film arrivato solo in italiano non si metterà a parlare giapponese, nemmeno insistendo.

**Sottotitoli (modalità per sordi).** Se il capitano l'ha attivata, ogni film ed episodio riceve da solo un sottotitolo **in italiano**, se possibile uno per sordi (i dialoghi, ma anche *[porta che sbatte]* o *♪ musica inquietante ♪*). Compare automaticamente, anche su un film in italiano; il pulsante **CC** ne sceglie un altro o lo toglie. Un film appena arrivato può aspettare qualche ora il suo sottotitolo. Su un server abbastanza potente, un film per cui non esiste alcun sottotitolo ne riceve perfino uno scritto dal server stesso ascoltando i dialoghi: arriva uno o due giorni dopo, con le parole pronunciate, e a volte qualche piccolo errore d'orecchio. (Così il server può scrivere sottotitoli solo nella lingua parlata, o in inglese.) Non tutti devono vederli: il capitano può riservare la visualizzazione automatica ai membri sordi o ipoudenti («🦻 Sempre visibili», passo Lingue del loro account); per gli altri, i sottotitoli restano a portata del tasto **CC**.

**La TV in diretta via Internet.** Jellyfin propone anche i grandi canali gratuiti del Paese (Rai 1, Rai 2, Rai 3, Canale 5, Italia 1, La7…), via Internet, con il loro logo e la guida dei programmi: sezione **TV in diretta**, schede **Canali** e **Guida**. Ogni mattina il server prova ogni canale; uno che non risponde sparisce fino al giorno dopo. I canali a pagamento non ci sono mai.

**E se la pagina iniziale mostra Plex?** Il capitano può aggiungere **Plex**, un'altra app per gli stessi film e serie, accanto a Jellyfin o al suo posto sulla pagina iniziale. Serve allora un account gratuito su plex.tv: il capitano ti invita nel «Plex Home» di casa, poi accedi con quell'account, dalla scheda Plex della pagina iniziale o nell'app **Plex** della TV o del telefono. I film sono gli stessi: cambia solo il modo di guardarli.


## 5. Chiedere un film o una serie — Seerr

1. Apri **http://seerr.jollyrogerNN.home** e accedi con il profilo **famiglia**, come in Jellyfin (password vuota).
2. Cerca il titolo → **Richiedi**.
3. La richiesta è accettata da sola. Il film viene cercato, poi scaricato, e compare da solo in Jellyfin, di solito tra qualche minuto e qualche ora: il tempo di fare i popcorn, o di lasciarli raffreddare.

![Seerr, pagina Scopri: tendenze e film popolari, oppure in alto la barra di ricerca (locandine sfocate in questa immagine).](ArrMada_Documentation_images/seerr-decouvrir.png "Seerr: pagina Scopri")

![La scheda di un film: basta il pulsante «Richiedi» in alto a destra.](ArrMada_Documentation_images/seerr-film.png "Seerr: scheda di un film")

**E dopo, cosa succede?** Niente da fare: tutto l'equipaggio si mette in moto dietro le quinte, nell'ordine qui sotto. Non serve nemmeno svegliare il capitano.

![Il viaggio di un film: dalla richiesta in Seerr alla locandina in Jellyfin, in sei tappe. Ricerca e download passano dal tunnel della VPN. (Didascalie in francese.)](ArrMada_Documentation_images/voyage-film.svg "Il viaggio di un film")

Da sapere:

- i film arrivano in **versione italiana**, in qualità HD;
- un film **senza versione italiana** resta «richiesto» e viene scaricato appena ne esiste una. Una **serie** che dopo tre settimane non ha ancora la versione italiana arriva in originale con sottotitoli italiani, e passa da sola all'italiano quando esce;
- un film ancora nelle sale viene scaricato solo quando esce in streaming o in Blu-ray;
- **le tue richieste hanno la precedenza** sui download automatici e partono subito.

## 6. La musica — Navidrome

- Browser: **http://navidrome.jollyrogerNN.home** (accesso a Navidrome). Se alla prima visita compare in inglese: ricarica la pagina (**F5**).
- **Radio**: menu **Radio**, stazioni italiane (Rai Radio 1, 2 e 3, RTL 102.5, Radio 105, Virgin Radio, Radio Monte Carlo); un clic per ascoltare.

![Navidrome: tutta la musica di casa, ogni album con la sua copertina. Il menu a sinistra porta ad artisti, brani, playlist e radio.](ArrMada_Documentation_images/navidrome-albums.png "Navidrome: gli album")

![Il menu Radio (qui con stazioni francesi): un clic su una stazione per ascoltarla.](ArrMada_Documentation_images/navidrome-radios.png "Navidrome: le radio")

- Telefono: un'app «Subsonic» — Symfonium (Android, la più completa), Amperfy (iPhone), Substreamer (Android, iPhone). Server: `http://navidrome.jollyrogerNN.home`. Nome utente e password: **la stessa parola**, il nome del tuo profilo in minuscolo (`profilo1`, `profilo2`…). Si può cambiare in Navidrome (icona del profilo → *Personale*) se ci tieni.
- **Su un computer, con VLC**: la stessa pagina (📲 *Installa su questo dispositivo*) fornisce **ArrMada-Radios** (tutte le radio di bordo, senza Navidrome) e **ArrMada-Musique** (tutta la musica di casa, tramite la cartella di rete **Musique**, account `famille`, password `famille`, sola lettura). Doppio clic, e VLC suona.
- **Ognuno il suo account**: le tue playlist, i tuoi preferiti e i tuoi «ascoltati di recente» restano tuoi. Basta con la playlist «pisolino» dell'uno travolta dal metal dell'altro (e viceversa).
- **Scoperte**: ogni settimana la tua playlist «Découvertes» (scoperte) propone due artisti vicini a ciò che ascolti e ami (il cuore ♥). Più cuori dai, più ci prende.
- **Biografie e testi**: biografie degli artisti e testi che scorrono durante l'ascolto.

- **Analisi del suono (AudioMuse-AI), solo sui computer potenti.** Ogni notte la musica viene «ascoltata» per ricavarne l'impronta sonora. Cosa ci guadagni:
  - in Navidrome, **mix istantaneo** a partire da un brano: una serie di pezzi che *suonano simili*, qualunque sia l'artista;
  - ogni domenica, **playlist d'atmosfera**;
  - su **http://audiomuse.jollyrogerNN.home** (account admin): ricerca in linguaggio naturale («piano tranquillo»), mappa musicale, impostazioni.

  Solo su un server abbastanza potente: altrimenti queste funzioni non compaiono.

**E se la pagina iniziale mostra Airsonic?** Il capitano può aggiungere **Airsonic**, un'altra app per la stessa musica, dall'aspetto più classico, con i podcast. Nome utente e password: gli stessi di Navidrome (il tuo profilo in minuscolo), e le stesse app «Subsonic» sul telefono, con l'indirizzo `http://airsonic.jollyrogerNN.home`. Scoperte, testi e radio restano in Navidrome.

## 7. I libri — Calibre-Web e Bindery


- Leggere online: **http://calibreweb.jollyrogerNN.home**.

![Calibre-Web, la «biblioteca di bordo»: un clic su una copertina per leggere online o scaricare il libro. Il menu a sinistra ordina per autore, serie o categoria.](ArrMada_Documentation_images/calibreweb.png "Calibre-Web: la biblioteca")

- E-reader (KOReader, Moon+ Reader…): catalogo OPDS `http://calibreweb.jollyrogerNN.home/opds`.
- Kobo: la sincronizzazione si chiede al capitano, che la attiva una volta per tutte (Calibre-Web → Admin → Configurazione → Kobo Sync); poi i libri arrivano da soli sull'e-reader.
- **Kindle o PocketBook**: nel Ponte, nella scheda di un libro, **📧 Invia al mio e-reader**. La prima volta, indicare l'indirizzo dell'e-reader (…@kindle.com o …@pbsync.com); la scheda spiega dove trovarlo e quale indirizzo approvare su Amazon (quello del capitano). Poi basta un clic: il libro arriva in pochi minuti. Possibile solo se il capitano ha impostato la sua e-mail.
- Chiedere un libro: **http://bindery.jollyrogerNN.home** → seguire un autore o cercare un titolo; arriva da solo in Calibre-Web.

![Bindery: gli autori seguiti («Monitored»). Il pulsante verde «Add Author» ne segue uno nuovo; i suoi libri arriveranno da soli in Calibre-Web.](ArrMada_Documentation_images/bindery.png "Bindery: gli autori seguiti")

- **Autori già seguiti**: una quindicina degli autori più letti al mondo (Stephen King, Agatha Christie, Jane Austen, Charles Dickens…): i loro libri arrivano da soli, le novità all'uscita. I libri in italiano arrivano se esistono nella fonte dei libri; il capitano può cambiare l'elenco.
  - Un autore che non piace: toglilo in Bindery. Alcuni libri arrivano in pochi minuti, altri in qualche giorno.
- **Depositare i tuoi libri da un computer**: apri la cartella di rete **Livres** (libri) e trascinaci i file (epub, pdf, mobi, azw3, cbz…), uno alla volta o cartelle intere. Vengono convertiti se serve, sistemati in biblioteca in un paio di minuti, poi spariscono dalla cartella: è normale, sono a bordo.
  - Windows: scrivi `\\jollyrogerNN.local\Livres` nella barra degli indirizzi di Esplora file (il dispositivo compare anche in *Rete*).
  - Mac: Finder → *Vai* → *Connessione al server* → `smb://jollyrogerNN.local/Livres`.
  - Linux: gestore file → `smb://jollyrogerNN.local/Livres`. Android: un'app di file capace di aprire le cartelle SMB (CX File Explorer, Solid Explorer…).
  - Utente **admin** e la password indicata in alto sulla pagina iniziale; spunta «ricorda».
- Un singolo libro dal browser: in Calibre-Web, account admin, pulsante **Carica** in cima alla pagina.
- Centinaia di libri già ordinati su un NAS: il capitano li fa copiare una volta per tutte.
- **Generi in italiano**: ogni libro riceve uno o due generi semplici (Avventura, Gialli, Ragazzi…), menu **Categorie** di Calibre-Web.
- **La biblioteca come sullo scaffale**: la cartella di rete **Bibliothèque** (stesso indirizzo di *Livres*) mostra ogni libro ordinato per genere e poi per autore, in sola lettura.

## 8. YouTube senza pubblicità — Invidious

Invidious è YouTube **senza alcuna pubblicità**. Nessun account necessario, e YouTube non traccia ciò che guardi.

- **Aprire un video**: **http://invidious.jollyrogerNN.home**, poi la barra di ricerca. Per un video YouTube ricevuto in un messaggio, sostituisci `www.youtube.com` con `invidious.jollyrogerNN.home` nel link.
- **Tenere un video o la sua musica**: copia il link e incollalo in **MeTube** (sezione seguente). Invidious non ha volutamente un pulsante «Scarica»: se ne occupa MeTube, con qualità molto migliore.
- **La pagina iniziale** («Popolari») mostra gli ultimi video dei canali seguiti dal server. Per seguirne altri: accedi (in alto a destra) e iscriviti.
- **App**: Clipious (Android), Yattee (iPhone).

![Invidious: la pagina «Popolari» mostra gli ultimi video dei canali seguiti, e la barra di ricerca trova tutto il resto. Nessuna pubblicità.](ArrMada_Documentation_images/invidious.png "Invidious: YouTube senza pubblicità")


## 9. Scaricare un video o la sua musica — MeTube

MeTube recupera un video di YouTube (o di altri 1 800 siti) **in alta qualità con l'audio**, oppure **solo la sua musica**, in pochi secondi.

1. Apri **http://metube.jollyrogerNN.home** (scheda MeTube della pagina iniziale; se richiesto, accedi con l'utente `admin`).
2. Incolla il link del video nel campo grande.
3. Scegli **Type**: **Video**, oppure **Audio** per la sola musica.
4. Clicca **Download**. Quando la riga passa in **Completed**, clicca sul titolo per scaricare il file sul computer o sul telefono.

![MeTube: incolla il link, scegli Video o Audio, poi Download. I file finiti compaiono in Completed (l'interfaccia è in inglese).](ArrMada_Documentation_images/metube.png "MeTube: scaricare un video o la sua musica")

Bonus: la musica scaricata arriva **da sola in Navidrome** (artista, titolo e copertina compresi). I video restano in MeTube: per tenerli, clicca sul titolo in **Completed** e salvali sul dispositivo.

> Ciò che scarichi resta in casa: non diffondere video o musica su cui non hai diritti. Come per il resto del server, l'equipaggio rispetta le regole.

## 10. Fuori casa

La nave non lascia il porto: **i servizi funzionano solo in casa**, sulla rete del router. In vacanza, dagli amici o con i dati mobili, la pagina iniziale e i servizi non si trovano, ed è voluto: niente è visibile su Internet, e nessun pirata (uno vero, stavolta) può bussare alla murata.

Solo il capitano conosce un passaggio segreto, **Tailscale**: una passerella sicura da cui controlla lo scafo a distanza, fa la manutenzione e previene i guasti, senza disturbare l'equipaggio.

**Portare i film in vacanza.** Basta fare provviste prima di salpare: nell'app Jellyfin del telefono o del tablet, apri il film o l'episodio, poi **Scarica** (freccia verso il basso o menu ⋮). Dopo si guarda **offline**, in aereo, in campeggio o in mezzo all'oceano.

- **Android**: l'app ufficiale **Jellyfin** lo fa; **Findroid** (gratuita) lo fa meglio, e al ritorno a casa segna ciò che è stato visto offline.
- **iPhone e iPad**: l'app **Streamyfin** (gratuita), da collegare al server come Jellyfin, con il profilo famiglia (capitolo 4).
- **Pensa allo spazio**: un film in 720p pesa da 1 a 2 GB, un episodio qualche centinaio di MB.
- **Musica e libri** viaggiano anche loro: le app Symfonium e Amperfy tengono album e playlist offline (capitolo 6), e l'e-reader si porta dietro i suoi libri (capitolo 7).

## 11. Non funziona?

Tabella: Problemi frequenti e soluzioni (utenti)

| Sintomo | Cosa fare |
|---|---|
| `xxx.jollyrogerNN.home` non trovato | Il dispositivo non è in modalità normale (capitolo 1): passa dalla pagina iniziale, `http://jollyrogerNN.local`. |
| Spia arancione | Sta partendo: aspetta 2–3 minuti. |
| Il film chiesto non è ancora arrivato | Pazienza, mozzo: qualche ora per un film comune, di più per una rarità. Un film senza versione italiana o ancora al cinema aspetta tranquillo la sua uscita (capitolo 5). |
| Un film ha il titolo o la locandina sbagliati, o il video non va (film sbagliato, niente audio, immagine che scatta) | Nel Ponte, apri il film (o l'episodio), poi **Qualcosa non va con questo titolo?**: scegli la scheda giusta tra quelle proposte, oppure **Cerca un'altra versione** (arriva da sola, come una richiesta). Non serve il capitano. Un altro problema: **Altro** gli manda un breve messaggio sul telefono. |
| Spia rossa | Avvisa il capitano. |
| «Download fermi (VPN interrotta)» nella barra | I download sono in pausa (nessun rischio); ripartono da soli. |
| All'improvviso nessun indirizzo `xxx.jollyrogerNN.home` funziona più | Forse l'indirizzo del server è cambiato (router spento): avvisa il capitano. |
| Un dispositivo non ha più accesso | Forse è stato classificato come «oggetto connesso»: il capitano lo autorizza in **Appareils** (dispositivi). |
| È lento | Avvisa il capitano **mentre** è lento: così potrà trovarne la causa. |
| Pagina iniziale e servizi non rispondono per un minuto o due | È in corso un'installazione (nuovo passaggio dello script o pulsante **Apply** della pagina delle impostazioni): Pi-hole e Traefik si riavviano. Aspetta, poi ricarica la pagina. |
| Il browser parla di certificato o di connessione non sicura | Normale: il server funziona in `http://`. Riscrivi l'indirizzo cominciando con `http://`. |
| La pagina iniziale non mostra una modifica annunciata | Forza il ricaricamento della pagina: **Ctrl+F5** (o **Cmd+Maiusc+R** su Mac). |
| Film o musica spariti all'improvviso | Probabilmente sono su un disco USB aggiuntivo espulso o scollegato: non si è perso niente, tornano appena il disco è ricollegato. Altrimenti avvisa il capitano. |
| È sparito un vecchio film che nessuno guardava più | Quando il disco si riempie, il server fa spazio cancellando i film meno guardati. Richiederlo di nuovo (capitolo 5): torna da solo. |
| Password dimenticata | Chiedere al capitano: ne dà una nuova con un clic. |
| «Tempo davanti allo schermo esaurito», non si riproduce più nulla | Il tempo di film e serie del giorno, deciso dai genitori, è finito: tutto torna domattina. Una serata speciale? Il capitano può aggiungere 30 minuti (pagina Impostazioni, **👥 Gestire l'equipaggio**). La musica e i libri non contano. |
| Non risponde più niente, nemmeno la pagina iniziale, da un bel po' | Forse il server è spento (pulsante «Shut down» o blackout): una pressione **breve** sul pulsante di accensione del PC lo riavvia, tutto torna da solo in circa 3 minuti. |

## 12. Sostenere il progetto

ArrMada, il programma che fa andare la nave, è gratuito e libero. Se ti è utile, una **piccola donazione mensile**, anche di 1 o 2 €, aiuta il suo autore a tenerlo in vita nel tempo (va bene anche una donazione una tantum):

<!-- @@DONS@@ -->

Gli stessi link sono in fondo alla pagina iniziale. Niente viene pagato da solo: il link apre semplicemente il sito scelto.

# Appendice

## A. Piccolo glossario

Le parole un po' tecniche di questo manuale, in lingua di tutti i giorni.

- **Capitano**: in questo manuale, la persona che installa e cura il server. L'**equipaggio** è il resto della famiglia.
- **DNS**: la rubrica della rete. Traduce un nome facile da ricordare (`jellyfin.jollyrogerNN.home`) in un indirizzo IP. Quello del server può anche rifiutare gli indirizzi della pubblicità.
- **E-reader**: un tablet a inchiostro elettronico fatto per leggere libri (Kobo, Kindle…).
- **`.home`**: la desinenza degli indirizzi dei **servizi** del server (`jellyfin.jollyrogerNN.home`…), a cui risponde il DNS del server. Il dispositivo deve usare quel DNS, e ci guadagna: un nome per servizio e l'accesso unico.
- **Homer**: la pagina iniziale, con le sue schede e le spie verdi, arancioni o rosse.
- **Indirizzo IP**: il «numero civico» di un dispositivo sulla rete, es. `192.168.1.10`. Ogni dispositivo di casa ha il suo, dato dal router.
- **`.local`**: la desinenza degli indirizzi per il nome di un dispositivo che si annuncia da solo sulla rete di casa (mDNS, detto anche Bonjour). `jollyrogerNN.local` è la nave in persona: la pagina iniziale, la cartella Livres, SSH. Nessuna regolazione, ma un solo nome per dispositivo.
- **Metadati**: tutto ciò che descrive un'opera senza farne parte: titolo, anno, locandina, trama, copertina dell'album, nome dell'autore.
- **NAS**: un box di dischi collegato alla rete che conserva i file per tutta la casa. Il server può salvarvi o leggervi film, musica e libri.
- **OPDS**: un catalogo di libri che e-reader e app di lettura sanno sfogliare, per scaricare un libro direttamente dalla biblioteca del server.
- **Router**: il modem del tuo operatore. Collega la casa a Internet e distribuisce gli indirizzi IP.
- **Schermata**: molte immagini di questo manuale vengono da un server francese: da te, le parole sono in italiano.
- **SDH**: sottotitoli «per sordi»: i dialoghi, ma anche i rumori, la musica e chi parla («[porta che sbatte]»).
- **Server**: un computer che resta acceso per servire gli altri dispositivi. Qui, il PC su cui gira ArrMada (uno vecchio va benissimo).
- **SMB / Samba**: la lingua di condivisione file di Windows, capita anche da Mac e NAS. Le cartelle di rete «Livres» e «Bibliothèque» sono condivisioni SMB; Samba è il programma che la parla sul server.
- **Sottotitoli**: il testo dei dialoghi in basso nell'immagine. Bazarr li cerca da solo, in italiano.
- **SSO** (*Single Sign-On*, accesso unico): un solo nome utente e una sola password per tutti i servizi, invece di uno per programma.
- **Streaming**: un video o una musica inviati un po' alla volta mentre li guardi, senza aspettare che tutto sia scaricato.
- **Torrent**: un modo di scaricare un file prendendo pezzetti da tante persone insieme, e ridistribuendo ciò che si è già ricevuto.
- **Transcodifica**: convertire un video, al volo, in un formato o una qualità che lo schermo sa riprodurre. Impegnativa per il calcolo: se ne occupa la scheda grafica del server.
- **Uptime Kuma, Portainer**: due strumenti del capitano; uno controlla che ogni servizio risponda, l'altro gestisce i container. L'equipaggio può ignorarli senza rimorsi.
- **VPN**: un tunnel sicuro verso un server dall'altra parte del mondo. I download torrent ci passano dentro: visti da fuori, non vengono da te.
