<p align="center">
  <img src="ArrMada_Documentation_images/logo-anime.webp" alt="ArrMada" width="180">
</p>

<h1 align="center">ArrMada</h1>

<p align="center">
  <b>Um script tudo em um para o servidor de mídia da família toda, e muito mais.</b><br>
  <sub>Auto-hospedado · Jellyfin / Plex · Sonarr · Radarr · Lidarr · Prowlarr · qBittorrent + VPN · Seerr · Navidrome · Authentik SSO · Pi-hole</sub><br>
  Num simples PC, até antigo.<br>
  Filmes, séries, música, livros, TV ao vivo e YouTube sem anúncios, com uma só conta.
</p>

<p align="center"><sub>ℹ️ Sei que outros projetos podem parecer semelhantes, alguns com um nome quase idêntico. O ArrMada é bem diferente e não oferece as mesmas funções: ele instala e cuida de todo o servidor da casa (filmes, música, livros, VPN, contas da família, atualizações…), e provavelmente vai mais longe nesse terreno.</sub></p>

<p align="center">
  <a href="https://github.com/d3fqon/ArrMada/releases/latest"><b>⬇️ Baixar a última versão</b></a> ·
  <a href="https://d3fqon.github.io/ArrMada/">🌐 Site</a> ·
  <a href="ArrMada_Manuel_Equipage-pt-BR.md">Manual da tripulação</a> ·
  <a href="README.md">Descrição completa (inglês)</a>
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
  <a href="https://youtu.be/jSGH13yw6-4"><img src="ArrMada_Documentation_images/video-presentation.jpg" alt="ArrMada" width="780"></a><br>
  <sub><a href="https://youtu.be/jSGH13yw6-4">▶️ Assistir ao vídeo de apresentação no YouTube (3 min)</a> · <a href="https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada_Presentation_pt-BR.mp4">baixar</a> · <a href="https://youtu.be/bcIf04qg7aU">🇬🇧 English version</a></sub>
</p>

> 🗣️ Esta página foi traduzida com ajuda de uma ferramenta de tradução automática. O autor testa principalmente a versão francesa; correções de falantes nativos são bem-vindas ([abrir uma issue](https://github.com/d3fqon/ArrMada/issues)).

---

## ⚓ Em poucas palavras

Tem um PC encostado no quartinho? O ArrMada o transforma numa **central de mídia autônoma** para a casa:

- 🎬 **Jellyfin**: filmes e séries na TV, no PC, no tablet ou no celular, cada um com o seu perfil (ou **Plex**, como opção);
- 📡 **TV ao vivo** no Jellyfin: os grandes canais abertos do país pela Internet, com logotipos e guia de programação;
- 🙋 **Seerr**: você pede um filme, o navio vai buscar, organiza e avisa quando estiver pronto;
- 🎵 **Navidrome**: música e rádios brasileiras, com letras e capas (ou **Airsonic**, como opção);
- 📚 **Calibre-Web**: livros, on-line ou no leitor digital, com gêneros em português;
- 📺 **Invidious**: YouTube sem anúncios nem rastreamento;
- 🔑 **Uma só conta** para todos os apps, 🛡️ **menos anúncios** em todos os aparelhos (Pi-hole);
- 📜 **Modo livre de direitos**, padrão: sem VPN nem conta, 100% legal (filmes de domínio público, música livre, clássicos). Os downloads são opcionais, desligados por padrão, exigem **sua própria assinatura de VPN paga** (não incluída) e passam **sempre** por ela;
- 🔧 **Uma página de ajustes** no navegador, atualizações verificadas, backup toda noite, check-up toda manhã (com botão de reparo), atualização com um clique.

### 🧭 Duas interfaces, cada um escolhe a sua

<table>
<tr>
<td width="50%" align="center" valign="top"><img src="ArrMada_Documentation_images/le-pont-pt-BR.png" alt="O Convés, a interface unificada (recomendada): filmes, séries, música e livros num só lugar; “Assistir” começa o filme ali mesmo; convidados entram sem senha"><br><b>🧭 O Convés, a interface unificada (recomendada)</b><br><sub>filmes, séries, música e livros num só lugar; “Assistir” começa o filme ali mesmo; convidados entram sem senha</sub></td>
<td width="50%" align="center" valign="top"><img src="ArrMada_Documentation_images/accueil-en.png" alt="A interface clássica: um cartão por app, para quem prefere escolher o seu"><br><b>🏠 A interface clássica</b><br><sub>um cartão por app, para quem prefere escolher o seu</sub></td>
</tr>
</table>

### 📸 A bordo

<p align="center">
  <a href="https://d3fqon.github.io/ArrMada/demo/"><b>▶ Experimentar a demo online</b></a><br>
  <sub><i>Demo: dados fictícios, sem servidor, para imitar ao máximo uma instalação real. Os filmes são obras livres (domínio público ou licença livre) tocadas do YouTube, com cartazes e retratos de época do Wikimedia Commons (<a href="pont/demo/img/CREDITS.md">créditos</a>); na sua casa, eles vêm da sua própria biblioteca.</i></sub>
</p>

<table>
<tr>
<td width="50%" align="center"><img src="ArrMada_Documentation_images/jellyfin-accueil.png" alt="Jellyfin: o cinema da família"><br><sub>🎬 Jellyfin: o cinema da família</sub></td>
<td width="50%" align="center"><img src="ArrMada_Documentation_images/navidrome-albums.png" alt="Navidrome: música e rádio"><br><sub>🎵 Navidrome: música e rádio</sub></td>
</tr>
<tr>
<td align="center"><img src="ArrMada_Documentation_images/seerr-decouvrir.png" alt="Seerr: pedir um filme"><br><sub>🙋 Seerr: pedir um filme</sub></td>
<td align="center"><img src="ArrMada_Documentation_images/reglages.png" alt="A página de configurações, sem terminal"><br><sub>🔧 A página de configurações, sem terminal</sub></td>
</tr>
</table>

## 🏴‍☠️ Uma seedbox? Sim, e muito mais

Numa frase, para quem entende: **uma seedbox e uma stack *arr com Jellyfin, montadas com um só comando, para a casa.**

- **Como uma seedbox** (opção P2P, com sua própria assinatura de VPN): qBittorrent atrás da VPN, compartilhamento em trackers privados com gestão do ratio, torrents gratuitos (« freeleech ») para subir o ratio, cross-seeding.
- **Turbo**: remove os limites do qBittorrent e o freio dos horários de pico: durante um freeleech (o navio sugere), à noite ou por um período definido (ideal nas férias), e depois suas configurações voltam. Um tracker em freeleech tem prioridade.
- **Diferente de uma seedbox**: não para no download, tudo chega até o sofá (Jellyfin, o Convés, perfis da família, legendas, TV ao vivo, livros, música); roda em casa, no seu próprio hardware, seus discos e seu NAS, não num servidor alugado num data center; é feito para uma família que não quer saber o que é um tracker (um assistente, uma página de ajustes, consertos automáticos); e o P2P é só uma opção: o modo livre, padrão, dispensa VPN e só baixa obras em domínio público, totalmente legal (além dos seus arquivos e do seu NAS).
- **E junto com uma seedbox alugada?** Nenhuma vantagem real, seja qual for a montagem (P2P entregue à seedbox, ou uma mistura dos dois): uma VPN custa poucos euros por mês, uma seedbox de 5 a 20; em casa, o espaço é o dos seus discos (dezenas de TB) contra 1 a 4 TB alugados; e o ArrMada já cuida do ratio sozinho (compartilhamento mantido, torrents gratuitos, cross-seeding). O único limite é a conexão da casa: com uma linha lenta (ADSL, 4G) ou um roteador que limita o upload, uma seedbox ainda pode ajudar o ratio em trackers privados exigentes.

## 🌍 Idioma

O ArrMada nasceu na França e se dirige antes de tudo a lares francófonos. A **primeira pergunta do assistente** passa as predefinições para o **português do Brasil**: filmes dublados, legendas em português, rádios e canais de TV brasileiros, gêneros dos livros, sites de busca. **O Convés**, a página inicial da família, fala português, assim como o manual da tripulação; o assistente e a página de configurações também; a página inicial clássica (cartões) está em inglês; as mensagens do script continuam em francês.

## 🧭 O que é preciso

- 💻 Um PC com 4 GB de memória (8 recomendados), ligado à Internet. Testado num PC de 2017.
- 🐧 Testado no **Debian 13**, no **Ubuntu 24.04 LTS**, no **Fedora 45** e no **AlmaLinux 10** (SELinux ativo); deve funcionar também nos derivados (Rocky Linux, RHEL…), sem garantia.
- 🏴‍☠️ Uma VPN só para os downloads. Sem VPN, o navio navega no modo livre de direitos.

## 🚀 Instalação

**O mais fácil: o pendrive** (um PC parado, sem saber nada de Linux). Baixe [`ArrMada-USB.iso`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-USB.iso), grave-o num pendrive com o [balenaEtcher](https://etcher.balena.io), ligue o PC ao roteador com um cabo e dê boot pelo pendrive. Escolha o idioma no menu: ⚠️ **o disco do PC é apagado**, e depois tudo se instala sozinho. Quando a tela mostrar o endereço do navio (por exemplo `http://blackpearl.local`, o nome é sorteado), abra esse endereço num celular ou computador da casa: o assistente assume. Já tem Debian ou Ubuntu? A linha abaixo faz o mesmo.

**Máquina virtual pronta para importar**: [`ArrMada-VM.qcow2`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-VM.qcow2) para TrueNAS SCALE, Unraid e Proxmox VE, [`ArrMada-VM.ova`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-VM.ova) para VMware ESXi, VMware Workstation e VirtualBox. Importe-a (4 núcleos e 8 GB de RAM recomendados, rede em modo bridge) e inicie: o console mostra o endereço do assistente. O disco cresce sozinho se você aumentá-lo (64 GB por padrão).

No servidor, cole **uma única linha** no terminal. **Debian** (pede a senha de root):

```bash
su - -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Ubuntu** e derivados (pede a sua própria senha):

```bash
sudo bash -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Fedora**, **AlmaLinux**, **Rocky Linux**, **RHEL** (pede a sua própria senha; o SELinux pode continuar ativo):

```bash
sudo bash -c 'curl -fsSL https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

O script mostra então o endereço de um **assistente** para abrir em qualquer computador da casa: primeiro escolha o idioma, depois as fontes, a VPN e as contas da família. Depois de 20 a 40 minutos, a página inicial fica em `http://<nome-da-máquina>.local`.

**Proxmox VE**: no shell do host Proxmox, um único comando cria a máquina virtual e inicia a instalação:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/d3fqon/ArrMada/main/proxmox/arrmada-vm.sh)"
```

## ⚠️ Aviso

O ArrMada não é um programa de download: é um **script de instalação e configuração**. Ele não contém, hospeda nem indexa **nenhuma obra**, e não inventa nenhum programa: instala peças livres e legais, publicadas há anos pelos seus autores (Jellyfin, Navidrome, Sonarr, Radarr, Prowlarr, qBittorrent, Calibre…), pré-configura e faz elas trabalharem juntas. Como um canivete suíço, tudo depende do uso que se faz dele.

- ✅ **Legal de cara**: o **modo livre de direitos** (sem VPN nem torrents) só traz a bordo obras em domínio público ou com licença livre (WikiFlix, Creative Commons, Projeto Gutenberg…), além dos seus próprios discos e arquivos.
- 🏴‍☠️ **Sob sua responsabilidade**: os **downloads por torrent** são uma opção, marcada ou não na instalação. Ativados, trazem o que a família pede e, com os downloads automáticos, novidades que o navio busca sozinho (filmes de sucesso, artistas e autores seguidos): cabe a você deixar só o que tem o direito de baixar.
- ⚖️ **O que diz a lei**: baixar ou compartilhar uma obra protegida sem autorização dos titulares é ilegal na França e na maioria dos países. Um torrent também compartilha o que recebe, o que conta como disponibilização. A cópia privada não cobre uma fonte ilícita, e uma VPN protege a privacidade: não torna legal o que não é.

O software é fornecido «como está», sem garantia.

## 📜 Licença

Script: **GPL-3.0**; manuais e imagens: **CC BY-SA 4.0**. Detalhes, doações e a lista completa dos programas a bordo: no [README em inglês](README.md).
