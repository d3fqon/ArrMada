<p align="center">
  <img src="ArrMada_Documentation_images/logo-anime.webp" alt="ArrMada" width="180">
</p>

<h1 align="center">ArrMada</h1>

<p align="center">
  <b>Um script tudo em um para o servidor de mídia da família toda, e muito mais.</b><br>
  Num simples PC, até antigo.<br>
  Filmes, séries, música, livros, TV ao vivo e YouTube sem anúncios, com uma só conta.
</p>

<p align="center">
  <a href="https://github.com/d3fqon/ArrMada/releases/latest"><b>⬇️ Baixar a última versão</b></a> ·
  <a href="ArrMada_Manuel_Equipage-pt-BR.md">Manual da tripulação</a> ·
  <a href="README.md">Descrição completa (inglês)</a>
</p>

<p align="center"><sub><a href="README.md">🇬🇧 English</a> · <a href="README.fr.md">🇫🇷 Français</a> · <a href="README.de.md">🇩🇪 Deutsch</a> · <a href="README.es.md">🇪🇸 Español</a> · <a href="README.it.md">🇮🇹 Italiano</a> · <a href="README.pt-BR.md">🇧🇷 Português</a></sub></p>

<p align="center">
  <a href="https://youtu.be/Ac8xPj0bcf0"><img src="ArrMada_Documentation_images/video-presentation.jpg" alt="ArrMada" width="780"></a><br>
  <sub><a href="https://youtu.be/Ac8xPj0bcf0">▶️ Vídeo de apresentação (em inglês, 3 min)</a> · <a href="https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada_Presentation_pt-BR.mp4">🇧🇷 Baixar o vídeo em português</a></sub>
</p>

> 🗣️ Esta página foi traduzida com ajuda de IA. O autor testa principalmente a versão francesa; correções de falantes nativos são bem-vindas ([abrir uma issue](https://github.com/d3fqon/ArrMada/issues)).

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
- 📜 **Modo livre de direitos**: sem VPN nem conta, 100% legal (filmes de domínio público, música livre, clássicos). Os downloads são opcionais e passam **sempre** por uma VPN;
- 🔧 **Uma página de ajustes** no navegador, atualizações verificadas, backup toda noite, check-up toda manhã, atualização com um clique.

<p align="center">
  <img src="ArrMada_Documentation_images/accueil-en.png" alt="ArrMada" width="780">
</p>

## 🌍 Idioma

O ArrMada nasceu na França e se dirige antes de tudo a lares francófonos. A **primeira pergunta do assistente** passa as predefinições para o **português do Brasil**: filmes dublados, legendas em português, rádios e canais de TV brasileiros, gêneros dos livros, sites de busca. A página inicial e a de ajustes estão em inglês, o manual da tripulação em português; as mensagens do script continuam em francês.

## 🧭 O que é preciso

- 💻 Um PC com 4 GB de memória (8 recomendados), ligado à Internet. Testado num PC de 2017.
- 🐧 Testado no **Debian 13**; deve funcionar também no Ubuntu e derivados, sem garantia.
- 🏴‍☠️ Uma VPN só para os downloads. Sem VPN, o navio navega no modo livre de direitos.

## 🚀 Instalação

No servidor, cole **uma única linha** no terminal. **Debian** (pede a senha de root):

```bash
su - -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Ubuntu** e derivados (pede a sua própria senha):

```bash
sudo bash -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

O script mostra então o endereço de um **assistente** para abrir em qualquer computador da casa: primeiro escolha o idioma, depois as fontes, a VPN e as contas da família. Depois de 15 a 30 minutos, a página inicial fica em `http://<nome-da-máquina>.local`.

**Proxmox VE**: no shell do host Proxmox, um único comando cria a máquina virtual e inicia a instalação:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/d3fqon/ArrMada/main/proxmox/arrmada-vm.sh)"
```

## ⚠️ Aviso

O ArrMada é uma ferramenta de instalação e organização. Ele não fornece, hospeda nem indexa **nenhuma obra**. Baixar ou compartilhar uma obra protegida sem autorização dos titulares é ilegal, com ou sem VPN: cada um responde pelos seus pedidos. O ArrMada foi pensado para a rede de casa e **não deve ficar exposto diretamente na Internet**.

## 📜 Licença

Script: **GPL-3.0**; manuais e imagens: **CC BY-SA 4.0**. Detalhes, doações e a lista completa dos programas a bordo: no [README em inglês](README.md).
