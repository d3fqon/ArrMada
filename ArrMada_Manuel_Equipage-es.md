---
titre: ArrMada
sous-titre: Manual de la tripulación
description: "Películas, series, música, libros: la guía para toda la familia"
version: 28 de diciembre de 2026 (v1.24.0)
contexte: Un PC convertido en centro multimedia autónomo
script: Projet_ArrMada_deploy-stack.sh
systeme: Debian 13, Ubuntu 24.04, Fedora 45, AlmaLinux 10 · Podman rootless
---

# Bienvenidos a bordo

ArrMada es el servidor multimedia de la casa: películas, series, música, libros y YouTube sin anuncios, todo en un mismo sitio, para toda la familia. Este es el manual de la **tripulación**: explica cómo usarlo todo, sin jerga y sin instalar nada. Quien montó el servidor y lo mantiene, el **capitán**, tiene el suyo: el *manual del capitán* (por ahora en inglés y en francés).

> ⚓ **Un manual que habla como un marinero.** Aquí, las palabras del mar y de los piratas hacen las cosas más fáciles de imaginar: el servidor es un **barco**, la familia su **tripulación**, el disco duro su **bodega**, y las aplicaciones son **marineros**, cada uno en su puesto.
>
> Es un guiño al nombre del proyecto, ArrMada (ver «¿Por qué "ArrMada"?», más abajo), y a toda una galería de referencias, de *Peter Pan* a *Piratas del Caribe*. No hace falta tener alma de marinero: cada imagen se explica la primera vez que aparece, y el pequeño glosario del final traduce las palabras técnicas al idioma de tierra firme.

> 🇫🇷 **Un barco llegado de Francia.** ArrMada nació en Francia. Configurado en español, trae las películas en versión doblada al español, con subtítulos en español, y las aplicaciones hablan español. Algunas cosas se quedan en inglés o en francés: la página de inicio (en inglés), algunas capturas de este manual y los nombres de las carpetas de red (*Livres*, *Bibliothèque*).

> 🦜 **Unas palabras del loro sobre esta traducción.** El autor no es bilingüe, por mucho que le gustaría hablar todas las lenguas de los siete mares. Solo los manuales en francés salen de su propia pluma: este es una traducción automática que nadie a bordo ha revisado (el inglés se revisó en parte, pero tampoco ahí el autor domina del todo el idioma). Si una frase suena a loro que repite lo que oyó en el puerto, ya sabes por qué: las correcciones son más que bienvenidas en el repositorio del proyecto.

**Una sola dirección que recordar: http://jollyrogerNN.local.** Todo empieza ahí: un clic en una tarjeta de la página de inicio y listo. El capítulo 1 explica cómo abrirla, el 11 qué hacer si algo falla. ¿Una palabra desconocida? El pequeño glosario del final la explica en una frase.

> En este manual, `jollyrogerNN` es el nombre del servidor y `192.168.1.X` su dirección. En tu casa, el capitán te dirá los verdaderos (por ejemplo `blackpearl`): basta con sustituirlos.

## ¿Por qué «ArrMada»?

El nombre es una palabra compuesta, y esconde varios guiños.

**Primero, «Arr».** Los programas que buscan y ordenan solos películas, series y música se llaman todos *-arr*: Sonarr, Radarr, Lidarr, Prowlarr… Se les conoce como la familia de los «\*Arr». La terminación es en sí misma una broma: es el «¡Arrr!» que gritan los piratas al abordaje.

**Luego, «Armada»:** del español *armada*, «flota armada», como la «Armada Invencible» de 1588. Toda una flota que navega junta, como los treinta servicios de este servidor.

Visto desde la otra orilla, ese «Arrr…» podría ser también la última palabra de la Arcom, la autoridad francesa contra la piratería, al descubrir esta ArrMada en el horizonte: un último sobresalto, ahogado antes de terminar de pronunciar su propio nombre.

**Y por último, «pirata», una palabra que significa «intentar».** Del latín *pirata*, tomado del griego *peira*: «el intento, la prueba», la raíz de **empírico** y de **experto**. El pirata es ante todo un audaz que prueba suerte; hacia 1700, las grandes potencias lo convierten en bandido de los mares, mientras su primo, el **corsario**, hace el mismo oficio con permiso del rey.

La palabra ha conservado un aire de aventura, de *La isla del tesoro* a las radios piratas. ArrMada no aborda ningún galeón: su único intento, en el sentido griego, es hacer mucho con poco, con un simple PC y toda una familia a bordo.

**El logotipo** retoma la bandera pirata: un casete de audio sobre dos tibias cruzadas, nacido en los años 1980 con la campaña británica anticopia «*Home Taping Is Killing Music*», y adoptado después en la vela de *The Pirate Bay*.

**Los barcos, por último,** llevan el nombre de un barco famoso, sorteado en la instalación: el **Jolly Roger** (la bandera pirata, y el barco del Capitán Garfio en *Peter Pan*), la **Black Pearl**, el **Flying Dutchman** o el **Queen Anne's Revenge** (*Piratas del Caribe*), el **Executor** y el **Devastator** (los Destructores Estelares de Darth Vader), la **Arcadia** (el Capitán Harlock), o dos de verdad: el **Belem** y la **Hermione**. El capitán de ArrMada no tiene ni garfio ni cocodrilo pisándole los talones: solo un tic-tac regular, el de las actualizaciones, los domingos a las 4 de la mañana. Un número, si lo hay («Black Pearl 02»), evita que dos barcos de la red se disputen el mismo nombre.

> La bandera es pirata, pero la tripulación respeta las reglas. ArrMada no proporciona ninguna obra: configura programas existentes. Sin descargas, el barco solo sube a bordo obras libres y sus propios archivos. Con ellas, busca lo que pide la tripulación y las novedades que el capitán le dejó seguir: cada uno es responsable de sus peticiones, porque descargar o compartir una película, una música o un libro protegidos sin el permiso de sus autores es ilegal, incluso con una VPN.

## La tripulación

Cada servicio tiene su puesto a bordo. La familia solo trata con algunos, todos a un clic desde la página de inicio:

Tabla: Los servicios de la tripulación

| A bordo | Servicio | Para qué sirve | Capítulo |
|---|---|---|---|
| El puente | Homer | La página de inicio: todo el barco de un vistazo | 2 |
| El maestro de armas | Authentik | Una sola cuenta para todos los servicios | 3 |
| La sala de proyección | Jellyfin | Películas, series y tele, en la TV, el PC o el móvil | 4 |
| El libro de deseos | Seerr | Pides una película, la tripulación hace el resto | 5 |
| El tambor de a bordo | Navidrome | Música y radios | 6 |
| La biblioteca de a bordo | Calibre-Web y Bindery | Libros, en línea o en el lector, y peticiones de libros | 7 |
| El catalejo | Invidious | YouTube sin anuncios y sin rastreo | 8 |
| El grumete | MeTube | Trae a bordo un vídeo o su música | 9 |

Entre bastidores, una veintena de marineros más buscan, descargan, ordenan y vigilan día y noche. Nadie necesita conocerlos: es cosa del capitán.

## Todo está listo: el trabajo en la sombra

Enciendes la tele, abres Jellyfin, y la película está ahí. Pones música, aparece la portada, la letra va pasando. Parece muy sencillo. No lo es en absoluto.

Normalmente, un aficionado tarda semanas en montar un servidor así: instalar cada aplicación, presentarla a las demás, crear diez veces las mismas cuentas, ajustar cientos de opciones. Aquí todo se hace en una sola pasada:

- **Una treintena de aplicaciones que ya se conocen**: se pasan películas, álbumes y libros, y se vigilan unas a otras.
- **Una sola cuenta para todo**, perfiles sin contraseña para la familia y cuentas personales preparadas.
- **Todo en español**: películas dobladas, interfaces en español, géneros de los libros en español («Aventura» en lugar de «Submarines (Ships) -- Fiction»), subtítulos si hace falta.
- **Un barco que no zarpa vacío**: radios españolas, canales de YouTube, artistas y autores seguidos, los éxitos de cartelera del momento e incluso la tele en directo por Internet.
- **Una bodega ordenada**: cada película con su título y su género, cada álbum con su portada, cada libro en su estante.
- **Una casa más tranquila**: anuncios bloqueados en todos los aparatos, y descargas que pasan por un túnel discreto (VPN).
- **Un barco que se cuida solo**: actualizaciones comprobadas antes de instalarse, limpieza del disco, revisión de salud cada mañana, alerta al capitán si algo va mal.

> **Unas palabras de a bordo.** Detrás de cada tarjeta de la página de inicio hay horas de pruebas y averías: un script de instalación que creció tanto que hubo que dividirlo, como quien ordena una bodega, en un breve director de orquesta que lee en orden diecinueve etapas (ajustes, sistema, discos, apps, cuentas, pruebas…) y una cincuentena de herramientas a bordo que cuidan del barco cada día; más de 130 opciones, una treintena de pruebas en cada instalación. Si no tienes nada que hacer, es gracias al trabajo del capitán. Un gracias o un vaso de ron siempre le alegra.

**El barco en sección.** Un barco es como un iceberg: solo se ve la punta. En **cubierta**, la familia: inicio, películas, música, libros. En la **bodega**, una pequeña tripulación trabaja día y noche, sin pedir nunca descanso ni ron.

![El barco en sección. Arriba, la cubierta: lo que ve la familia. Abajo, la bodega, donde todo ocurre solo. En rojo, el viaje de una película: (1) pedida en Seerr, (2) anotada por los intendentes, (3) buscada por el vigía, (4) descargada por el túnel discreto, (5) guardada en la sala del tesoro, (6) lista en Jellyfin. La música y los libros siguen el mismo camino. (Rótulos en francés.)](ArrMada_Documentation_images/navire-en-coupe-equipage.svg "El barco en sección, versión de la tripulación")

# La guía


## 1. Lo primero: abrir la página de inicio

**Una sola dirección que recordar: http://jollyrogerNN.local.** Abre la página de inicio en cualquier ordenador, móvil o tableta de la casa. Después, basta un clic en una tarjeta. Si no se abre, prueba `http://192.168.1.X`: la «X» la elige el router, aparece en la pantalla del servidor y en la lista de aparatos del router.

> ✅ **Ajuste recomendado: no tocar nada.** Todo funciona tal cual, en todos los aparatos. La página de inicio se adapta sola: no tienes nada que configurar.

**Dos modos, elegidos solos.** Según el aparato, la página de inicio abre los servicios de una de estas dos formas:

Tabla: Modo normal y modo de emergencia

| | Modo normal | Modo de emergencia |
|---|---|---|
| ¿Cuándo? | el router (o el aparato) lo ajustó el capitán | no se ajustó nada |
| Iniciar sesión | una sola vez para todos los servicios | cada servicio pide su contraseña |
| Anuncios | bloqueados | no bloqueados |

**El secreto del modo normal: el listín de a bordo (DNS).** Para abrir una dirección como `jellyfin.jollyrogerNN.home`, cada aparato pregunta a un **listín**, el *DNS*, a qué aparato corresponde. Normalmente responde el router, que nunca ha oído hablar del barco. Si el aparato consulta en cambio el listín **del servidor**, se gana por partida doble: cada servicio tiene su propia dirección, con una sola contraseña para todos, y las direcciones de los anuncios se quedan sin respuesta: la publicidad cae por la borda, en todos los aparatos, incluso dentro de las aplicaciones.

![El listín del servidor conoce las direcciones de los servicios y deja sin respuesta a la publicidad. (Rótulos en francés.)](ArrMada_Documentation_images/dns-annuaire.svg "El DNS, listín de a bordo")

**Para los curiosos (opcional).** El modo normal es un poco más cómodo. Lo mejor: pedírselo al capitán, que lo ajusta **una sola vez para toda la casa** en el router. Si el router no lo permite, se puede ajustar un aparato a mano, dándole como «DNS» la dirección `192.168.1.X`:

- **Windows**: [ayuda de Microsoft](https://support.microsoft.com/es-es/windows/configuraci%C3%B3n-y-tareas-de-red-esenciales-en-windows-f21a9bbc-c582-55cd-35e0-73431160a1b9); **Mac**: [ayuda de Apple](https://support.apple.com/es-es/guide/mac-help/mh14127/mac);
- **iPhone, iPad**: *Ajustes → Wi-Fi →* (i) *→ Configurar DNS → Manual*;
- **Android**: más delicado (hay que fijar también la dirección del móvil): pídeselo al capitán.

> ⚠️ **Ojo con los portátiles.** Ajustado a mano, el portátil se lleva este DNS a todas partes: en la oficina, en el hotel o en casa de amigos, ninguna web se abriría. Habría que volver a ponerlo en «automático». Ante la duda, no toques nada: el modo de emergencia funciona muy bien. En un móvil, el ajuste solo vale para el Wi-Fi de casa.

## 2. La página de inicio

Abre **http://jollyrogerNN.local**. Encontrarás:

- una tarjeta por cada servicio de la familia (películas, música, libros, peticiones…), con su piloto (verde = en línea, naranja = arrancando, rojo = avería);
- arriba, la **barra de estado**: el tiempo, el estado del servidor y los datos de acceso que hay que escribir si una página pide identificarse (un clic los copia);
- el menú **Administration**: las herramientas del capitán, guardadas aparte para que la página de inicio sea de la familia. La tripulación no tiene nada que hacer ahí;
- el menú **Quick help**, que resume lo esencial de esta guía en fichas;
- la pequeña lista de idiomas arriba a la derecha, junto al botón de tema: la página de inicio existe en inglés y en francés (la versión en español llegará más adelante). Un navegador configurado en español la muestra en inglés;
- los menús **Online manual** y **PDF manual**, que abren este manual.

![La página de inicio (aquí en francés): arriba, el estado del servidor, luego una tarjeta por servicio con su piloto; arriba a la derecha, la lista de idiomas. Un clic en el usuario o la contraseña de la barra los copia (ocultos en esta imagen).](ArrMada_Documentation_images/accueil.png "La página de inicio Homer")

![La página Quick help (aquí en francés): primeros pasos, las aplicaciones para móvil y lector, y lo que conviene saber.](ArrMada_Documentation_images/aide.png "La página Quick help de la página de inicio")

**Volver a puerto en un clic.** En cada aplicación abierta desde la página de inicio, una pequeña **pestaña con la bandera pirata** en el borde izquierdo de la pantalla lleva de vuelta al inicio (con la Cubierta, lleva de vuelta a la Cubierta). En la aplicación Jellyfin (móvil, tele), es la línea **Accueil ArrMada** del menú ☰.

![La pestaña de la bandera pirata en el borde izquierdo (aquí en Navidrome): un clic lleva de vuelta a la página de inicio.](ArrMada_Documentation_images/bouton-accueil.png "El botón de vuelta al inicio")

**En resumen.** ① Abrir **La Cubierta** desde la página de inicio. ② Elegir una pestaña: **Películas**, **Series**, **Música** o **Libros**. ③ Pulsar **Reproducir**. El resto, abajo, es para curiosos.

**La Cubierta (« Le Pont » en francés): todo en un solo lugar.** La tarjeta **La Cubierta** de la página de inicio (o http://pont.jollyrogerNN.home) abre una interfaz oscura, al estilo de una plataforma de streaming. Arriba del inicio, un gran cartel propone **Continuar** la película empezada; debajo, lo que estabas viendo, las películas, series y álbumes añadidos recientemente, y luego las aplicaciones para **Ver, escuchar, leer** (Jellyfin, Navidrome, Calibre-Web, Invidious…), luego, más discretas, las de **Pedir contenido** (Seerr, Lidarr, Bindery, MeTube: el barco hace el resto solo) y, al final, cómo **apoyar ArrMada**. El avatar se cambia en **Mis preferencias → Mi avatar** (o con un clic en tu nombre, arriba a la derecha): un dibujo de la galería, por categorías, o una foto; también aparece en la tele, en Jellyfin. Las carátulas ocupan dos filas: **Mostrar todo +** enseña el resto. Las pestañas **Música** y **Libros** solo aparecen si el capitán las ha dejado activadas. Las pestañas **Películas**, **Series**, **Música** (por álbumes o por **Artistas**) y **Libros** muestran toda la biblioteca, ordenada a tu gusto; **Descubrir** sirve para buscar y pedir una película o una serie con un toque. El seguimiento del servidor sigue a mano en el menú **Más**: **En curso**, **Calendario**, **Estado de las aplicaciones**, **Ayuda** (primeros pasos, apps para el teléfono y el lector con la dirección para copiar, manuales), **Mis preferencias**. **Reproducir** (o **Continuar**) inicia la película al momento, a pantalla completa, donde la dejaste; Jellyfin recuerda la posición y puedes terminarla en la tele. **Ver ficha** abre la película en Jellyfin (tráileres, reparto, elección de versión). Una serie continúa en el episodio siguiente. Un álbum suena allí mismo: una pequeña barra de reproducción se queda abajo mientras se navega (y en la pantalla de bloqueo del móvil). Un libro abre su ficha: **Leer** (PDF, en el navegador) o **Descargar** (EPUB, para la app de lectura del móvil). Navidrome, Calibre-Web y el lector siguen ahí, y cada aplicación conserva su tarjeta. Oscuro o claro, en español o en otros cinco idiomas: todo está en **Mis preferencias**. ¿Prefieres las tarjetas? **Mis preferencias → Interfaz → Clásica**, o **Abrir el inicio clásico** en el menú **Más**: esta elección solo vale para este dispositivo. Un clic en tu nombre, arriba a la derecha: **Mi cuenta y contraseña** y **Cerrar sesión** (de todas las aplicaciones a la vez).

## 3. Iniciar sesión

Una **sola cuenta** (Authentik) abre todos los servicios, una vez por sesión:

- dirección de conexión: http://auth.jollyrogerNN.home
- tu nombre de usuario te lo da el capitán; en esa misma dirección se cambia la contraseña (abajo de la página) y se cierra sesión (menú del avatar, arriba a la derecha);

![La página de conexión sobre el mapa del tesoro del barco: usuario y luego contraseña; debajo, la puerta de los amigos de visita (🧭 Entrar como invitado, en el idioma del barco). Una vez dentro, todos los servicios se abren sin volver a pedirla. Jack el capitán vigila Tortuga, el kraken de las peticiones las películas pedidas.](ArrMada_Documentation_images/connexion-authentik.png "La página de conexión de Authentik")

![«Mi cuenta»: cambiar la contraseña abajo de la página.](ArrMada_Documentation_images/mon-compte.png "«Mi cuenta» en Authentik")

**¿Amigos de visita?** Bajo el formulario, el botón **🧭 Entrar como invitado** abre la Cubierta sin cuenta ni contraseña: películas, series, música y libros que ya están a bordo, nada más (ni peticiones, ni ajustes; de las aplicaciones, solo Invidious, YouTube sin anuncios), y no se guarda nada de lo que ven. **Iniciar sesión**, arriba a la derecha, vuelve al formulario.

Jellyfin e Invidious no necesitan esta conexión en casa. Navidrome, Calibre-Web, Seerr, Uptime Kuma y Portainer tienen **además** su propia pantalla de conexión.

## 4. Ver una película o una serie — Jellyfin

- Navegador: **http://jellyfin.jollyrogerNN.home** (o la tarjeta Jellyfin de la página de inicio) → pulsa en tu perfil, **deja la contraseña vacía** y pulsa **Iniciar sesión**. Marca «Recordarme»: el aparato se queda conectado.
- Tele / móvil: aplicación **Jellyfin** (Android, Android TV, Fire TV), **Streamyfin** (iPhone, iPad) o **Swiftfin** (Apple TV). El servidor suele aparecer solo en la lista de servidores encontrados: elígelo. Si no, escribe solo la dirección del servidor (`192.168.1.X`, está en la página de inicio), nada más: la aplicación encuentra el resto. Llevarse películas de viaje: capítulo 10.
- **Lo más sencillo**: La Cubierta → *Más* → *Ayuda* → **📲 Instalar en este dispositivo** (o la página de inicio clásica → *Ayuda*). La página reconoce el dispositivo y ofrece: un acceso directo a ArrMada en el escritorio o la pantalla de inicio, las aplicaciones Jellyfin y de música adecuadas con la dirección del servidor para copiar, y un código QR para escanear con el móvil.
- **En la tele, paso a paso**: botón *Inicio* del mando → la tienda de apps (*Google Play* o *Appstore*) → buscar «Jellyfin» → *Instalar* → abrirla: aparece el servidor, elegirlo y luego tu perfil. Solo una vez: después, la app se abre directamente.
- **Enviar desde el móvil (Chromecast, Google TV)**: en la app Jellyfin del móvil, el botón *Enviar* (pantallita arriba) manda la película a la tele. Si la tele ya tiene la app Jellyfin, mejor usarla: mejor imagen, y basta con el mando.
- **Varias pantallas a la vez**: sí, cada uno la suya. Cuando una tele no puede leer una película tal cual, el servidor la convierte en directo: un PC viejo aguanta una o dos a la vez; más allá, la imagen puede ir a saltos. Con su propia cuenta, cada uno retoma lo que veía en cualquier pantalla.

![1. Pulsa en tu perfil (aquí «famille», en tu caso «familia», bajo la bandera de ArrMada): el modo de empleo está justo debajo.](ArrMada_Documentation_images/jellyfin-profils.png "Jellyfin: elegir el perfil")

![2. Deja la contraseña vacía, marca «Recordarme» y luego «Iniciar sesión».](ArrMada_Documentation_images/jellyfin-mot-de-passe-vide.png "Jellyfin: conexión sin contraseña")

![3. La página de inicio de Jellyfin: películas, series y TV en directo, luego «Seguir viendo» y, más abajo, las últimas películas y series añadidas (la música está en Navidrome).](ArrMada_Documentation_images/jellyfin-accueil.png "Jellyfin: página de inicio")

**Una bodega ordenada.** Cada película llega con su título en español; en la biblioteca «Películas», se filtra por género.

**Los tesoros del dominio público.** La biblioteca **Películas libres** se llena sola, unas pocas películas cada noche: los grandes clásicos libres de derechos (Chaplin, Keaton, *Metrópolis*, *El acorazado Potemkin*…) y cortometrajes, los más conocidos primero. Del mismo modo llega música libre a Navidrome (carpeta «Libre») y clásicos de la literatura universal (en inglés) a la biblioteca. Todo legal, para ver y compartir sin pensárselo. El capitán también puede quedarse ahí: sin descargas, el barco vive de esos tesoros y de tus propios archivos, sin Seerr y sin VPN.

**Una cuenta para cada uno.** El perfil «familia» lo mezcla todo: el «Seguir viendo» de los padres al lado de los dibujos de los pequeños. Por eso el servidor prepara cuatro cuentas personales (**Perfil1** a **Perfil4**), cada una con su «Seguir viendo», sus favoritos y lo que ya se ha visto. Quedan ocultas hasta que los padres las activan: lo hablan con el capitán. El perfil «familia» sigue ahí, sin contraseña. El capitán crea o activa una cuenta en dos minutos (página Ajustes, botón **👥 Gestionar la tripulación**): un usuario y una contraseña, los mismos para iniciar sesión, las películas y la música. Para un niño, elige también un **nivel de edad** (🧸 Pequeño: solo «TP»; 🧒 Niño: hasta «7»; 🧑‍🎓 Adolescente: «12»; 🎧 Adolescente mayor: «16»; 🧑 Adulto: todo; los niveles siguen la calificación del país del servidor); con el año de nacimiento, el nivel sube solo con la edad. También puede fijar un **tiempo de pantalla** diario, de 30 minutos a 4 horas.

**En español, por favor.** Cuando una película existe en varios idiomas, Jellyfin pone sola la **versión en español**: se acabó suplicarle a John Wick que hable la lengua de Cervantes. Para otro idioma, solo en esa película: en su ficha, el menú **Audio**, antes de darle a reproducir (o el icono ⚙️ durante la reproducción). Para pasar **de una vez por todas** a la versión original: icono del perfil → *Configuración* → *Reproducción* → *Idioma de audio preferido*. Una película sin versión en español se queda en su idioma original.

![4. La ficha de una película (aquí en un servidor francés): la pista de audio en el idioma de la tripulación ya está elegida; el menú Audio ofrece los demás idiomas.](ArrMada_Documentation_images/jellyfin-film-audio.png "Jellyfin: elegir el idioma del audio")

**A cada cual su idioma.** El capitán puede ajustar su cuenta de una vez por todas (*Ajustes* → 👥 *Tripulación* → *Idiomas*): películas en versión original o en otro idioma, subtítulos solo si hace falta, siempre o nunca, y en qué idioma. Uno ve la versión original subtitulada, el otro en español, con el mismo archivo. Y durante la reproducción en Le Pont, un menú arriba a la derecha cambia la **pista de audio** cuando la película tiene varias: sigue en el mismo punto. Ojo: una película que solo llegó en español no se pondrá a hablar japonés, por mucho que se insista.

**Subtítulos (modo para personas sordas).** Si el capitán lo activó, cada película y cada episodio reciben solos un subtítulo **en español**, preferiblemente uno para personas sordas (los diálogos, pero también *[portazo]* o *♪ música inquietante ♪*). Aparece automáticamente, incluso en una película en español; el botón **CC** elige otro o lo quita. Una película recién llegada puede esperar unas horas a su subtítulo. En un servidor lo bastante potente, una película sin ningún subtítulo disponible recibe incluso uno escrito por el propio servidor escuchando los diálogos: llega uno o dos días después, con las palabras pronunciadas, y a veces algún pequeño error de oído. (Así, el servidor solo puede escribir subtítulos en el idioma hablado, o en inglés.) No todos tienen que verlos: el capitán puede reservar la visualización automática a los miembros sordos o con hipoacusia («🦻 Siempre visibles», paso Idiomas de su cuenta); para los demás, los subtítulos quedan a un toque del botón **CC**.

**La tele en directo por Internet.** Jellyfin ofrece también las grandes cadenas gratuitas del país (La 1, La 2, Antena 3, Cuatro, Telecinco, laSexta…), por Internet, con su logotipo y la guía de programación: sección **TV en directo**, pestañas **Canales** y **Guía**. Cada mañana el servidor prueba cada cadena; una que no responde desaparece hasta el día siguiente. Las cadenas de pago nunca figuran.

**¿Y si la página de inicio muestra Plex?** El capitán puede añadir **Plex**, otra aplicación para las mismas películas y series, junto a Jellyfin o en su lugar en la página de inicio. Hace falta entonces una cuenta gratuita en plex.tv: el capitán te invita al «Plex Home» de la casa, y luego te conectas con esa cuenta, desde la tarjeta Plex de la página de inicio o en la aplicación **Plex** de la tele o el móvil. Las películas son las mismas: solo cambia la forma de verlas.


## 5. Pedir una película o una serie — Seerr

1. Abre **http://seerr.jollyrogerNN.home** e inicia sesión con el perfil **familia**, como en Jellyfin (contraseña vacía).
2. Busca el título → **Solicitar**.
3. La petición se acepta sola. La película se busca, se descarga y aparece sola en Jellyfin, normalmente entre unos minutos y unas horas: tiempo de hacer palomitas, o de dejarlas enfriar.

![Seerr, página Descubrir: tendencias y películas populares, o arriba la barra de búsqueda (parodias inventadas para las capturas).](ArrMada_Documentation_images/seerr-decouvrir.png "Seerr: página Descubrir")

![La ficha de una película: basta con el botón «Solicitar», arriba a la derecha.](ArrMada_Documentation_images/seerr-film.png "Seerr: ficha de una película")

**¿Y luego, qué pasa?** Nada que hacer: toda la tripulación se pone en marcha entre bastidores, en el orden de abajo. Ni siquiera hay que despertar al capitán.

![El viaje de una película: de la petición en Seerr al cartel en Jellyfin, en seis etapas. La búsqueda y la descarga pasan por el túnel del VPN. (Rótulos en francés.)](ArrMada_Documentation_images/voyage-film.svg "El viaje de una película")

Conviene saber:

- las películas llegan en **versión en español**, con calidad HD;
- una película **sin versión en español** se queda «solicitada» y se descarga en cuanto exista una. Una **serie** que tres semanas después sigue sin versión en español llega en versión original con subtítulos en español, y pasa sola al español cuando aparece;
- una película que aún está en cines solo se descarga cuando sale en vídeo bajo demanda o en Blu-ray;
- **tus peticiones tienen prioridad** sobre las descargas automáticas y empiezan enseguida.

## 6. La música — Navidrome

- Navegador: **http://navidrome.jollyrogerNN.home** (conexión a Navidrome). Si aparece en inglés en la primera visita: recarga la página (**F5**).
- **Radio**: menú **Radios**, emisoras españolas (Cadena SER, LOS40, Cadena Dial, Cadena 100, Rock FM…); un clic para escuchar.

![Navidrome: toda la música de la casa, cada álbum con su portada. El menú de la izquierda lleva a artistas, canciones, listas y radios.](ArrMada_Documentation_images/navidrome-albums.png "Navidrome: los álbumes")

![El menú Radios (aquí con emisoras francesas): un clic en una emisora para escucharla.](ArrMada_Documentation_images/navidrome-radios.png "Navidrome: las radios")

- Móvil: una aplicación «Subsonic» — Symfonium (Android, la más completa), Amperfy (iPhone), Substreamer (Android, iPhone). Servidor: `http://navidrome.jollyrogerNN.home`. Usuario y contraseña: **la misma palabra**, el nombre de tu perfil en minúsculas (`perfil1`, `perfil2`…). Se puede cambiar en Navidrome (icono del perfil → *Personal*) si te importa.
- **En un ordenador, con VLC**: la misma página (📲 *Instalar en este dispositivo*) da **ArrMada-Radios** (todas las radios de a bordo, sin pasar por Navidrome) y **ArrMada-Musique** (toda la música de la casa, por la carpeta de red **Musique**, cuenta `famille`, contraseña `famille`, solo lectura). Doble clic, y VLC suena.
- **Cada uno su cuenta**: tus listas, tus favoritos y tus «escuchados recientemente» son tuyos. Se acabó la lista «siesta» de uno arrollada por el metal del otro (y al revés).
- **Descubrimientos**: cada semana, tu lista «Découvertes» (descubrimientos) propone dos artistas parecidos a lo que escuchas y te gusta (el corazón ♥). Cuantos más corazones des, más acierta.
- **Biografías y letras**: biografías de los artistas y letras que pasan durante la escucha.

- **Análisis del sonido (AudioMuse-AI), solo en equipos potentes.** Cada noche se «escucha» la música para obtener su huella sonora. Lo que se gana:
  - en Navidrome, **mezcla instantánea** a partir de una canción: una serie de temas que *suenan parecido*, sea cual sea el artista;
  - cada domingo, **listas de ambiente**;
  - en **http://audiomuse.jollyrogerNN.home** (cuenta de administrador): búsqueda en lenguaje natural («piano tranquilo»), mapa musical, ajustes.

  Solo en un servidor lo bastante potente: si no, estas funciones no aparecen.

**¿Y si la página de inicio muestra Airsonic?** El capitán puede añadir **Airsonic**, otra aplicación para la misma música, de aspecto más clásico, con pódcast. Usuario y contraseña: los mismos que en Navidrome (tu perfil en minúsculas), y las mismas aplicaciones «Subsonic» en el móvil, con la dirección `http://airsonic.jollyrogerNN.home`. Los descubrimientos, las letras y las radios siguen en Navidrome.

## 7. Los libros — Calibre-Web y Bindery


- Leer en línea: **http://calibreweb.jollyrogerNN.home**.

![Calibre-Web, la «biblioteca de a bordo»: un clic en una portada para leer en línea o descargar el libro. El menú de la izquierda ordena por autor, serie o categoría.](ArrMada_Documentation_images/calibreweb.png "Calibre-Web: la biblioteca")

- Lector (KOReader, Moon+ Reader…): catálogo OPDS `http://calibreweb.jollyrogerNN.home/opds`.
- Kobo: la sincronización se pide al capitán, que la activa de una vez por todas (Calibre-Web → Admin → Configuración → Kobo Sync); después los libros llegan solos al lector.
- **Kindle o PocketBook**: en La Cubierta, en la ficha de un libro, **📧 Enviar a mi lector**. La primera vez, dar la dirección del lector (…@kindle.com o …@pbsync.com); la ficha explica dónde encontrarla y qué dirección aprobar en Amazon (la del capitán). Después basta un clic: el libro llega en unos minutos. Solo es posible si el capitán ha configurado su correo.
- Pedir un libro: **http://bindery.jollyrogerNN.home** → seguir a un autor o buscar un título; llega solo a Calibre-Web.

![Bindery: los autores seguidos («Monitored»). El botón verde «Add Author» sigue a uno nuevo; sus libros llegarán solos a Calibre-Web.](ArrMada_Documentation_images/bindery.png "Bindery: los autores seguidos")

- **Autores ya seguidos**: una quincena de los autores más leídos del mundo (Stephen King, Agatha Christie, Jane Austen, Charles Dickens…): sus libros llegan solos, y las novedades al publicarse. Los libros en español llegan si existen en la fuente de libros; el capitán puede cambiar la lista.
  - Un autor que no te gusta: quítalo en Bindery. Algunos libros llegan en pocos minutos, otros en unos días.
- **Dejar tus propios libros desde un ordenador**: abre la carpeta de red **Livres** (libros) y arrastra los archivos (epub, pdf, mobi, azw3, cbz…), uno a uno o carpetas enteras. Se convierten si hace falta, se ordenan en la biblioteca en uno o dos minutos y luego desaparecen de la carpeta: es normal, ya están a bordo.
  - Windows: escribe `\\jollyrogerNN.local\Livres` en la barra de direcciones del Explorador (el aparato aparece también en *Red*).
  - Mac: Finder → *Ir* → *Conectarse al servidor* → `smb://jollyrogerNN.local/Livres`.
  - Linux: gestor de archivos → `smb://jollyrogerNN.local/Livres`. Android: una aplicación de archivos que abra carpetas SMB (CX Explorador de archivos, Solid Explorer…).
  - Usuario **admin** y la contraseña que aparece arriba en la página de inicio; marca «recordar».
- Un libro suelto desde el navegador: en Calibre-Web, cuenta de administrador, botón **Subir** arriba de la página.
- Cientos de libros ya ordenados en un NAS: el capitán los copia de una vez por todas.
- **Géneros en español**: cada libro recibe uno o dos géneros sencillos (Aventura, Policíaca, Infantil y juvenil…), menú **Categorías** de Calibre-Web.
- **La biblioteca como en la estantería**: la carpeta de red **Bibliothèque** (misma dirección que *Livres*) muestra cada libro ordenado por género y luego por autor, solo para leer.

## 8. YouTube sin anuncios — Invidious

Invidious es YouTube **sin ningún anuncio**. No hace falta cuenta, y YouTube no rastrea lo que ves.

- **Abrir un vídeo**: **http://invidious.jollyrogerNN.home**, y luego la barra de búsqueda. Para un vídeo de YouTube recibido por mensaje, cambia `www.youtube.com` por `invidious.jollyrogerNN.home` en el enlace.
- **Guardar un vídeo o su música**: copia su enlace y pégalo en **MeTube** (sección siguiente). Invidious no tiene botón «Descargar» a propósito: de eso se encarga MeTube, con mucha mejor calidad.
- **La página de inicio** («Popular») muestra los últimos vídeos de los canales que sigue el servidor. Para seguir otros: inicia sesión (arriba a la derecha) y suscríbete.
- **Aplicaciones**: Clipious (Android), Yattee (iPhone).

![Invidious: la página «Popular» muestra los últimos vídeos de los canales seguidos, y la barra de búsqueda encuentra el resto. Sin anuncios.](ArrMada_Documentation_images/invidious.png "Invidious: YouTube sin anuncios")


## 9. Descargar un vídeo o su música — MeTube

MeTube trae un vídeo de YouTube (o de otras 1 800 webs) **en alta calidad con sonido**, o **solo su música**, en pocos segundos.

1. Abre **http://metube.jollyrogerNN.home** (tarjeta MeTube de la página de inicio; si lo pide, conéctate con el usuario `admin`).
2. Pega el enlace del vídeo en el campo grande.
3. Elige **Type**: **Video**, o **Audio** para la música sola.
4. Pulsa **Download**. Cuando la línea pase a **Completed**, haz clic en su título para bajar el archivo al ordenador o al móvil.

![MeTube: pega el enlace, elige Video o Audio y luego Download. Los archivos terminados aparecen en Completed (la interfaz está en inglés).](ArrMada_Documentation_images/metube.png "MeTube: descargar un vídeo o su música")

Extra: la música descargada llega **sola a Navidrome** (artista, título y portada incluidos). Los vídeos se quedan en MeTube: para conservarlos, haz clic en su título en **Completed** y guárdalos en el aparato.

> Lo que descargas se queda en casa: no difundas vídeos ni música sobre los que no tengas derechos. Como en el resto del servidor, la tripulación respeta las reglas.

## 10. Fuera de casa

El barco no sale del puerto: **los servicios solo funcionan en casa**, en la red del router. De vacaciones, en casa de amigos o con datos móviles, la página de inicio y los servicios no se encuentran, y es a propósito: nada es visible en Internet, y ningún pirata (de los de verdad, esta vez) puede llamar a la borda.

Solo el capitán conoce un pasadizo secreto, **Tailscale**: una pasarela segura por la que revisa el casco a distancia, hace el mantenimiento y previene averías, sin molestar a la tripulación.

**Llevarse películas de vacaciones.** Basta con hacer provisiones antes de zarpar: en la aplicación Jellyfin del móvil o la tableta, abre la película o el episodio y luego **Descargar** (flecha hacia abajo o menú ⋮). Después se ve **sin conexión**, en el avión, en el camping o en medio del océano.

- **Android**: la aplicación oficial **Jellyfin** lo hace; **Findroid** (gratuita) lo hace mejor, y al volver a casa anota lo que se vio sin conexión.
- **iPhone y iPad**: la aplicación **Streamyfin** (gratuita), conectada al servidor como Jellyfin, con el perfil familia (capítulo 4).
- **Piensa en el espacio**: una película en 720p ocupa de 1 a 2 GB, un episodio unos cientos de MB.
- **La música y los libros** también viajan: las aplicaciones Symfonium y Amperfy guardan álbumes y listas sin conexión (capítulo 6), y el lector se lleva sus libros (capítulo 7).

## 11. ¿No funciona?

Tabla: Problemas frecuentes y soluciones (usuarios)

| Síntoma | Qué hacer |
|---|---|
| `xxx.jollyrogerNN.home` no encontrado | El aparato no está en modo normal (capítulo 1): pasa por la página de inicio, `http://jollyrogerNN.local`. |
| Piloto naranja | Está arrancando: espera 2–3 minutos. |
| La película pedida sigue sin llegar | Paciencia, grumete: unas horas para una película corriente, más para una rareza. Una película sin versión en español o aún en cines espera tranquilamente su salida (capítulo 5). |
| Una película tiene el título o el póster equivocado, o el vídeo falla (otra película, sin sonido, imagen que salta) | En la Cubierta, abre la película (o el episodio) y luego **¿Algún problema con este título?**: elige la ficha correcta entre las propuestas, o **Buscar otra versión** (llega sola, como una petición). No hace falta el capitán. ¿Otro problema? **Otra cosa** le envía un mensaje corto al móvil. |
| Piloto rojo | Avisa al capitán. |
| «Descargas paradas (VPN caída)» en la barra | Las descargas están en pausa (sin riesgo); se reanudan solas. |
| De repente ninguna dirección `xxx.jollyrogerNN.home` funciona | Puede que la dirección del servidor haya cambiado (router apagado): avisa al capitán. |
| Un aparato ya no tiene acceso | Quizá se clasificó como «objeto conectado»: el capitán lo autoriza en **Appareils** (aparatos). |
| Va lento | Avisa al capitán **mientras** va lento: así podrá encontrar la causa. |
| La página de inicio y todos los servicios no responden durante uno o dos minutos | Hay una instalación en curso (nueva pasada del script o botón **Apply** de la página de ajustes): Pi-hole y Traefik se reinician. Espera y recarga la página. |
| El navegador habla de un certificado o de una conexión no segura | Normal: el servidor funciona con `http://`. Vuelve a escribir la dirección empezando por `http://`. |
| La página de inicio no muestra un cambio anunciado | Fuerza la recarga de la página: **Ctrl+F5** (o **Cmd+Mayús+R** en Mac). |
| Películas o música han desaparecido de golpe | Seguramente están en un disco USB adicional expulsado o desconectado: no se ha perdido nada, vuelven en cuanto se conecta el disco. Si no, avisa al capitán. |
| Ha desaparecido una película antigua que ya nadie veía | Cuando el disco se llena, el servidor hace sitio borrando las películas menos vistas. Pídela de nuevo (capítulo 5): vuelve sola. |
| Contraseña olvidada | Pedírsela al capitán: te da una nueva con un clic. |
| «Tiempo de pantalla agotado», ya no se puede reproducir nada | El tiempo de películas y series del día, fijado por los padres, se ha acabado: todo vuelve mañana por la mañana. ¿Una noche especial? El capitán puede añadir 30 minutos (página Ajustes, **👥 Gestionar la tripulación**). La música y los libros no cuentan. |
| Nada responde, ni siquiera la página de inicio, desde hace rato | Quizá el servidor esté apagado (botón «Shut down» o corte de luz): una pulsación **breve** en el botón de encendido del PC lo vuelve a arrancar, todo vuelve solo en unos 3 minutos. |

## 12. Apoyar el proyecto

ArrMada, el programa que mueve el barco, es gratuito y libre. Si te resulta útil, un **pequeño donativo mensual**, aunque sea de 1 o 2 €, ayuda a su autor a mantenerlo vivo con el tiempo (un donativo puntual también):

<!-- @@DONS@@ -->

Los mismos enlaces están al final de la página de inicio. No se paga nada solo: el enlace simplemente abre la web elegida.

# Anexo

## A. Pequeño glosario

Las palabras un poco técnicas de este manual, en lenguaje de todos los días.

- **Captura**: muchas imágenes de este manual vienen de un servidor francés: en tu caso, las palabras están en español.
- **Capitán**: en este manual, la persona que instala y mantiene el servidor. La **tripulación** es el resto de la familia.
- **DNS**: el listín de la red. Traduce un nombre fácil de recordar (`jellyfin.jollyrogerNN.home`) en una dirección IP. El del servidor puede además rechazar las direcciones de los anuncios.
- **Dirección IP**: el «número de puerta» de un aparato en la red, p. ej. `192.168.1.10`. Cada aparato de la casa tiene la suya, dada por el router.
- **`.home`**: la terminación de las direcciones de los **servicios** del servidor (`jellyfin.jollyrogerNN.home`…), que responde el DNS del servidor. El aparato tiene que usar ese DNS, y a cambio obtiene: un nombre por servicio y la conexión única.
- **Homer**: la página de inicio, con sus tarjetas y sus pilotos verdes, naranjas o rojos.
- **`.local`**: la terminación de las direcciones para el nombre de un aparato que se anuncia solo en la red de casa (mDNS, también llamado Bonjour). `jollyrogerNN.local` es el barco en persona: la página de inicio, la carpeta Livres, SSH. Sin ningún ajuste, pero un solo nombre por aparato.
- **Lector**: una tableta de tinta electrónica hecha para leer libros (Kobo, Kindle…).
- **Metadatos**: todo lo que describe una obra sin formar parte de ella: título, año, cartel, sinopsis, portada del álbum, nombre del autor.
- **NAS**: una caja de discos conectada a la red que guarda archivos para toda la casa. El servidor puede guardar o leer allí películas, música y libros.
- **OPDS**: un catálogo de libros que los lectores y las aplicaciones de lectura saben recorrer, para bajar un libro directamente de la biblioteca del servidor.
- **Router**: la caja de tu proveedor de Internet. Conecta la casa a Internet y reparte las direcciones IP.
- **SDH**: subtítulos «para personas sordas»: los diálogos, pero también los ruidos, la música y quién habla («[portazo]»).
- **Servidor**: un ordenador que se queda encendido para dar servicio a los demás aparatos. Aquí, el PC donde funciona ArrMada (uno antiguo sirve muy bien).
- **SMB / Samba**: el idioma para compartir archivos de Windows, que también entienden los Mac y los NAS. Las carpetas de red «Livres» y «Bibliothèque» son recursos compartidos SMB; Samba es el programa que lo habla en el servidor.
- **SSO** (*Single Sign-On*, conexión única): un solo usuario y una sola contraseña para todos los servicios, en lugar de uno por programa.
- **Streaming**: un vídeo o una música enviados poco a poco mientras se ven, sin esperar a que esté todo descargado.
- **Subtítulos**: el texto de los diálogos abajo de la imagen. Bazarr los busca solo, en español.
- **Torrent**: una forma de descargar un archivo tomando trocitos de mucha gente a la vez, y compartiendo lo que ya se ha recibido.
- **Transcodificación**: convertir un vídeo, sobre la marcha, a un formato o calidad que la pantalla pueda reproducir. Exigente en cálculo: se encarga la tarjeta gráfica del servidor.
- **Uptime Kuma, Portainer**: dos herramientas del capitán; una comprueba que cada servicio responde, la otra gestiona los contenedores. La tripulación puede ignorarlas sin remordimientos.
- **VPN**: un túnel seguro hacia un servidor al otro lado del mundo. Las descargas por torrent pasan por él: vistas desde fuera, no vienen de ti.
