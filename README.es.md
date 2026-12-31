<p align="center">
  <img src="ArrMada_Documentation_images/logo-anime.webp" alt="ArrMada" width="180">
</p>

<h1 align="center">ArrMada</h1>

<p align="center">
  <b>Un script todo en uno para el servidor multimedia de toda la familia, y mucho más.</b><br>
  <sub>Autoalojado · Jellyfin / Plex · Sonarr · Radarr · Lidarr · Prowlarr · qBittorrent + VPN · Seerr · Navidrome · Authentik SSO · Pi-hole</sub><br>
  En un simple PC, aunque sea antiguo.<br>
  Películas, series, música, libros, TV en directo y YouTube sin anuncios, con una sola cuenta.
</p>

<p align="center"><sub>ℹ️ Sé que otros proyectos pueden parecer similares, algunos con un nombre casi idéntico. ArrMada es bastante diferente y no ofrece las mismas funciones: instala y cuida todo el servidor de casa (películas, música, libros, VPN, cuentas de la familia, actualizaciones…), y probablemente llega más lejos en ese terreno.</sub></p>

<p align="center">
  <a href="https://github.com/d3fqon/ArrMada/releases/latest"><b>⬇️ Descargar la última versión</b></a> ·
  <a href="https://d3fqon.github.io/ArrMada/">🌐 Sitio web</a> ·
  <a href="ArrMada_Manuel_Equipage-es.md">Manual de la tripulación</a> ·
  <a href="README.md">Descripción completa (inglés)</a>
</p>

<p align="center">
  <a href="https://github.com/d3fqon/ArrMada/releases/latest"><img src="https://img.shields.io/github/v/release/d3fqon/ArrMada?label=version&color=2f62cf" alt="version"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/d3fqon/ArrMada?color=blue" alt="GPL-3.0"></a>
  <img src="https://img.shields.io/badge/Debian%20%7C%20Ubuntu%20%7C%20Fedora%20%7C%20Alma-%E2%9C%93-A81D33?logo=linux&logoColor=white" alt="Debian | Ubuntu | Fedora | AlmaLinux">
  <img src="https://img.shields.io/badge/Podman-rootless-892CA0?logo=podman&logoColor=white" alt="Podman rootless">
  <img src="https://img.shields.io/badge/idiomas-6-success" alt="6 idiomas">
  <a href="https://github.com/d3fqon/ArrMada"><img src="https://img.shields.io/github/stars/d3fqon/ArrMada?style=social" alt="stars"></a>
</p>

<p align="center"><sub><a href="README.md">🇬🇧 English</a> · <a href="README.fr.md">🇫🇷 Français</a> · <a href="README.de.md">🇩🇪 Deutsch</a> · <a href="README.es.md">🇪🇸 Español</a> · <a href="README.it.md">🇮🇹 Italiano</a> · <a href="README.pt-BR.md">🇧🇷 Português</a></sub></p>

<p align="center">
  <a href="https://youtu.be/OUXhbOIvBZ0"><img src="ArrMada_Documentation_images/video-presentation.jpg" alt="ArrMada" width="780"></a><br>
  <sub><a href="https://youtu.be/OUXhbOIvBZ0">▶️ Ver el vídeo de presentación en YouTube (3 min)</a> · <a href="https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada_Presentation_es.mp4">descargarlo</a> · <a href="https://youtu.be/bcIf04qg7aU">🇬🇧 English version</a></sub>
</p>

> 🗣️ Esta página se tradujo con ayuda de una herramienta de traducción automática. El autor prueba sobre todo la versión francesa; las correcciones de hablantes nativos son bienvenidas ([abrir un issue](https://github.com/d3fqon/ArrMada/issues)).

---

## ⚓ En dos palabras

¿Tienes un PC olvidado en el trastero? ArrMada lo convierte en un **centro multimedia autónomo** para casa:

- 🎬 **Jellyfin**: películas y series en la tele, el PC, la tableta o el móvil, cada uno con su perfil (o **Plex**, como opción);
- 📡 **TV en directo** en Jellyfin: las grandes cadenas gratuitas del país por Internet, con logotipos y guía de programación;
- 🙋 **Seerr**: pides una película, el barco la busca, la ordena y avisa cuando está lista;
- 🎵 **Navidrome**: música y radios españolas, con letras y portadas (o **Airsonic**, como opción);
- 📚 **Calibre-Web**: libros, en línea o en el lector, con géneros en español;
- 📺 **Invidious**: YouTube sin anuncios ni rastreo;
- 🔑 **Una sola cuenta** para todas las apps, 🛡️ **menos anuncios** en todos los aparatos (Pi-hole);
- 📜 **Modo libre de derechos**, por defecto: sin VPN ni cuenta, 100 % legal (películas de dominio público, música libre, clásicos). Las descargas son opcionales, desactivadas por defecto, requieren **tu propia suscripción VPN de pago** (no incluida) y pasan **siempre** por ella;
- 🔧 **Una página de ajustes** en el navegador, actualizaciones comprobadas, copia de seguridad cada noche, revisión de salud cada mañana (con botón de reparación), actualización en un clic.

### 🧭 Dos interfaces, cada uno elige la suya

<table>
<tr>
<td width="50%" align="center" valign="top"><img src="ArrMada_Documentation_images/le-pont-es.png" alt="La Cubierta, la interfaz unificada (recomendada): películas, series, música y libros en un solo lugar; «Reproducir» inicia la película ahí mismo; los invitados entran sin contraseña"><br><b>🧭 La Cubierta, la interfaz unificada (recomendada)</b><br><sub>películas, series, música y libros en un solo lugar; «Reproducir» inicia la película ahí mismo; los invitados entran sin contraseña</sub></td>
<td width="50%" align="center" valign="top"><img src="ArrMada_Documentation_images/accueil-en.png" alt="La interfaz clásica: una tarjeta por app, para quien prefiere elegir la suya"><br><b>🏠 La interfaz clásica</b><br><sub>una tarjeta por app, para quien prefiere elegir la suya</sub></td>
</tr>
</table>

### 📸 A bordo

<p align="center">
  <a href="https://d3fqon.github.io/ArrMada/demo/"><b>▶ Probar la demo en línea</b></a><br>
  <sub><i>Demo: datos ficticios, sin servidor, para imitar lo más posible una instalación real. Las películas son obras libres (dominio público o licencia libre) reproducidas desde YouTube, con carteles y retratos de época de Wikimedia Commons (<a href="pont/demo/img/CREDITS.md">créditos</a>); en su casa vienen de su propia biblioteca.</i></sub>
</p>

<table>
<tr>
<td width="50%" align="center"><img src="ArrMada_Documentation_images/jellyfin-accueil.png" alt="Jellyfin: el cine de la familia"><br><sub>🎬 Jellyfin: el cine de la familia</sub></td>
<td width="50%" align="center"><img src="ArrMada_Documentation_images/navidrome-albums.png" alt="Navidrome: música y radio"><br><sub>🎵 Navidrome: música y radio</sub></td>
</tr>
<tr>
<td align="center"><img src="ArrMada_Documentation_images/seerr-decouvrir.png" alt="Seerr: pedir una película"><br><sub>🙋 Seerr: pedir una película</sub></td>
<td align="center"><img src="ArrMada_Documentation_images/reglages.png" alt="La página de ajustes, sin terminal"><br><sub>🔧 La página de ajustes, sin terminal</sub></td>
</tr>
</table>

## 🏴‍☠️ ¿Una seedbox? Sí, y mucho más

En una frase, para entendidos: **una seedbox y un stack *arr con Jellyfin, montados con un solo comando, para casa.**

- **Como una seedbox** (opción P2P, con tu propia suscripción VPN): qBittorrent tras la VPN, compartir en trackers privados con gestión del ratio, torrents gratuitos (« freeleech ») para subir el ratio, cross-seeding.
- **Turbo**: quita los límites de qBittorrent y el freno de las horas punta: durante un freeleech (el barco lo propone), de noche o durante un tiempo fijado (ideal en vacaciones), y después vuelven sus ajustes. Un tracker en freeleech tiene prioridad.
- **No como una seedbox**: no se queda en la descarga, todo llega hasta el sofá (Jellyfin, la Cubierta, perfiles de la familia, subtítulos, TV en directo, libros, música); funciona en casa, en tu propio equipo, tus discos y tu NAS, no en un servidor alquilado en un centro de datos; está hecho para una familia que no quiere saber qué es un tracker (un asistente, una página de ajustes, reparaciones automáticas); y el P2P es solo una opción: el modo libre, por defecto, no necesita VPN y solo descarga obras de dominio público, totalmente legal (además de tus archivos y tu NAS).
- **¿Y junto a una seedbox alquilada?** Ninguna ventaja real, sea cual sea el montaje (P2P confiado a la seedbox, o una mezcla de ambos): una VPN cuesta unos pocos euros al mes, una seedbox de 5 a 20; en casa, el espacio es el de tus discos (decenas de TB) frente a 1 a 4 TB alquilados; y ArrMada ya cuida el ratio por sí solo (se sigue compartiendo, torrents gratuitos, cross-seeding). El único límite es la conexión de casa: con una línea lenta (ADSL, 4G) o un router que limita la subida, una seedbox todavía puede ayudar al ratio en trackers privados exigentes.

## 🌍 Idioma

ArrMada nació en Francia y se dirige ante todo a hogares francófonos. La **primera pregunta del asistente** pasa los ajustes predefinidos al **español**: películas dobladas, subtítulos en español, radios y cadenas de TV españolas, géneros de los libros, sitios de búsqueda. **La Cubierta**, la página de inicio de la familia, habla español, igual que el manual de la tripulación; el asistente y la página de ajustes también; la página de inicio clásica (tarjetas) está en inglés; los mensajes del script siguen en francés.

## 🧭 Qué hace falta

- 💻 Un PC con 4 GB de memoria (8 recomendados), conectado a Internet. Probado en un PC de 2017.
- 🐧 Probado en **Debian 13**, **Ubuntu 24.04 LTS**, **Fedora 45** y **AlmaLinux 10** (SELinux activo); debería funcionar también en sus derivadas (Rocky Linux, RHEL…), sin garantía.
- 🏴‍☠️ Un VPN solo para las descargas. Sin VPN, el barco navega en modo libre de derechos.

## 🚀 Instalación

**Lo más fácil: la memoria USB** (un PC viejo, sin saber nada de Linux). Descarga [`ArrMada-USB.iso`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-USB.iso), cópiala en una memoria USB con [balenaEtcher](https://etcher.balena.io), conecta el PC al router con un cable y arráncalo desde la memoria. Elige tu idioma en el menú: ⚠️ **el disco del PC se borra**, y luego todo se instala solo. Cuando la pantalla muestre la dirección del barco (por ejemplo `http://blackpearl.local`, el nombre se sortea), abre esa dirección desde un móvil o un ordenador de casa: el asistente toma el relevo. ¿Ya tienes Debian o Ubuntu? La línea de abajo hace lo mismo.

**Máquina virtual lista para importar**: [`ArrMada-VM.qcow2`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-VM.qcow2) para TrueNAS SCALE, Unraid y Proxmox VE, [`ArrMada-VM.ova`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-VM.ova) para VMware ESXi, VMware Workstation y VirtualBox. Impórtala (4 núcleos y 8 GB de RAM recomendados, red en modo puente) y arráncala: su consola muestra la dirección del asistente. El disco crece solo si lo amplías (64 GB por defecto).

En el servidor, pega **una sola línea** en el terminal. **Debian** (pide la contraseña de root):

```bash
su - -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Ubuntu** y derivadas (pide tu propia contraseña):

```bash
sudo bash -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Fedora**, **AlmaLinux**, **Rocky Linux**, **RHEL** (pide tu propia contraseña; SELinux puede seguir activo):

```bash
sudo bash -c 'curl -fsSL https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

El script muestra entonces la dirección de un **asistente** que se abre desde cualquier ordenador de la casa: primero se elige el idioma, luego las fuentes, el VPN y las cuentas de la familia. Tras 20 a 40 minutos, la página de inicio está en `http://<nombre-del-equipo>.local`.

**Proxmox VE**: en el shell del anfitrión Proxmox, un solo comando crea la máquina virtual y lanza la instalación:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/d3fqon/ArrMada/main/proxmox/arrmada-vm.sh)"
```

## ⚠️ Aviso

ArrMada no es un programa de descargas: es un **script de instalación y configuración**. No contiene, aloja ni enlaza **ninguna obra**, y no inventa ningún programa: instala piezas libres y legales, publicadas desde hace años por sus autores (Jellyfin, Navidrome, Sonarr, Radarr, Prowlarr, qBittorrent, Calibre…), las preconfigura y las hace trabajar juntas. Como una navaja suiza, todo depende del uso que se le dé.

- ✅ **Legal de entrada**: el **modo libre de derechos** (sin VPN ni torrents) solo sube a bordo obras de dominio público o con licencia libre (WikiFlix, Creative Commons, Proyecto Gutenberg…), además de sus propios discos y archivos.
- 🏴‍☠️ **Bajo tu responsabilidad**: las **descargas por torrent** son una opción, marcada o no al instalar. Activadas, traen lo que pide la familia y, con las descargas automáticas, novedades que el barco busca por sí solo (películas de éxito, artistas y autores seguidos): depende de ti dejar solo lo que tienes derecho a descargar.
- ⚖️ **Lo que dice la ley**: descargar o compartir una obra protegida sin permiso de sus titulares es ilegal en Francia y en la mayoría de los países. Un torrent también comparte lo que recibe, lo que cuenta como puesta a disposición. La copia privada no cubre una fuente ilícita, y una VPN protege la privacidad: no vuelve legal lo que no lo es.

El software se ofrece «tal cual», sin garantía.

## 📜 Licencia

Script: **GPL-3.0**; manuales e imágenes: **CC BY-SA 4.0**. Detalles, donaciones y la lista completa del software a bordo: en el [README en inglés](README.md).
