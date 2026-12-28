---
titre: ArrMada
sous-titre: Manual da tripulação
description: "Filmes, séries, música, livros: o guia para a família toda"
version: 28 de dezembro de 2026 (v1.24.0)
contexte: Um PC transformado em central de mídia autônoma
script: Projet_ArrMada_deploy-stack.sh
systeme: Debian 13, Ubuntu 24.04, Fedora 45, AlmaLinux 10 · Podman rootless
---

# Bem-vindos a bordo

ArrMada é o servidor de mídia da casa: filmes, séries, música, livros e YouTube sem anúncios, tudo num só lugar, para a família toda. Este é o manual da **tripulação**: explica como usar tudo, sem jargão e sem instalar nada. Quem montou o servidor e cuida dele, o **capitão**, tem o seu: o *manual do capitão* (por enquanto em inglês e em francês).

> ⚓ **Um manual que fala como marinheiro.** Aqui, as palavras do mar e dos piratas deixam as coisas mais fáceis de imaginar: o servidor é um **navio**, a família a sua **tripulação**, o disco rígido o seu **porão**, e os aplicativos são **marujos**, cada um no seu posto.
>
> É uma piscadela para o nome do projeto, ArrMada (veja «Por que "ArrMada"?», mais abaixo), e para toda uma galeria de referências, de *Peter Pan* a *Piratas do Caribe*. Não é preciso ter pé de marinheiro: cada imagem é explicada na primeira vez que aparece, e o pequeno glossário no final traduz as palavras técnicas para a língua de terra firme.

> 🇫🇷 **Um navio vindo da França.** O ArrMada nasceu na França. Configurado em português, ele traz os filmes dublados em português, com legendas em português, e os aplicativos falam português. Algumas coisas continuam em inglês ou em francês: a página inicial (em inglês), algumas capturas deste manual e os nomes das pastas de rede (*Livres*, *Bibliothèque*).

> 🦜 **Uma palavrinha do papagaio sobre esta tradução.** O autor não é bilíngue, por mais que adorasse falar todas as línguas dos sete mares. Só os manuais em francês saíram da pena dele: este é uma tradução automática que ninguém a bordo revisou (o inglês foi revisado em parte, mas ali também o autor não domina totalmente o idioma). Se uma frase soar como papagaio repetindo o que ouviu no porto, é por isso: correções são muito bem-vindas no repositório do projeto.

**Um só endereço para lembrar: http://jollyrogerNN.local.** Tudo começa aí: um clique num cartão da página inicial e pronto. O capítulo 1 explica como abri-la, o 11 o que fazer se algo der errado. Uma palavra desconhecida? O pequeno glossário no final explica em uma frase.

> Neste manual, `jollyrogerNN` é o nome do servidor e `192.168.1.X` o seu endereço. Na sua casa, o capitão vai dizer os verdadeiros (por exemplo `blackpearl`): é só substituir.

## Por que «ArrMada»?

O nome é uma palavra-valise, e esconde várias piscadelas.

**Primeiro, «Arr».** Os programas que procuram e organizam sozinhos filmes, séries e música se chamam todos *-arr*: Sonarr, Radarr, Lidarr, Prowlarr… É a família dos «\*Arr». A terminação já é uma piada: é o «Arrr!» que os piratas gritam na abordagem.

**Depois, «Armada»:** do espanhol *armada*, «frota armada», como a «Armada Invencível» de 1588. Uma frota inteira navegando junta, como os cerca de trinta serviços deste servidor.

Visto da outra margem, esse «Arrr…» poderia ser também a última palavra da Arcom, a autoridade francesa contra a pirataria, ao descobrir esta ArrMada no horizonte: um último sobressalto, sufocado antes de terminar de pronunciar o próprio nome.

**E, por fim, «pirata», uma palavra que quer dizer «tentar».** Do latim *pirata*, tirado do grego *peira*: «a tentativa, a prova», a raiz de **empírico** e de **perito**. O pirata é antes de tudo um ousado que tenta a sorte; por volta de 1700, as grandes potências fazem dele um bandido dos mares, enquanto o seu primo, o **corsário**, faz o mesmo ofício com a permissão do rei.

A palavra guardou um ar de aventura, da *Ilha do Tesouro* às rádios piratas. O ArrMada não aborda nenhum galeão: a sua única tentativa, no sentido grego, é fazer muito com pouco, com um simples PC e uma família inteira a bordo.

**O logotipo** retoma a bandeira pirata: uma fita cassete sobre dois ossos cruzados, nascida nos anos 1980 com a campanha britânica anticópia «*Home Taping Is Killing Music*», e depois adotada na vela do *The Pirate Bay*.

**Os navios, por fim,** levam o nome de um navio famoso, sorteado na instalação: o **Jolly Roger** (a bandeira pirata, e o navio do Capitão Gancho em *Peter Pan*), o **Black Pearl**, o **Holandês Voador** (`flyingdutchman`) ou o **Queen Anne's Revenge** (*Piratas do Caribe*), o **Executor** e o **Devastator** (os Destróieres Estelares de Darth Vader), a **Arcadia** (Capitão Harlock), ou dois de verdade: o **Belem** e a **Hermione**. O capitão do ArrMada não tem gancho nem crocodilo no seu encalço: só um tique-taque regular, o das atualizações, aos domingos às 4 da manhã. Um número, se houver («Black Pearl 02»), evita que dois navios da rede disputem o mesmo nome.

> A bandeira é pirata, mas a tripulação respeita as regras. O ArrMada não fornece nenhuma obra: ele configura programas que já existem. Sem downloads, o navio só traz a bordo obras livres e os seus próprios arquivos. Com eles, busca o que a tripulação pede e as novidades que o capitão deixou ele acompanhar: cada um é responsável pelos seus pedidos, porque baixar ou compartilhar um filme, uma música ou um livro protegidos sem a permissão dos autores é ilegal, mesmo com uma VPN.

## A tripulação

Cada serviço tem o seu posto a bordo. A família só lida com alguns, todos a um clique da página inicial:

Tabela: Os serviços da tripulação

| A bordo | Serviço | Para que serve | Capítulo |
|---|---|---|---|
| A ponte de comando | Homer | A página inicial: o navio inteiro num relance | 2 |
| O mestre de armas | Authentik | Uma só conta para todos os serviços | 3 |
| A sala de projeção | Jellyfin | Filmes, séries e TV, na TV, no PC ou no celular | 4 |
| O livro de pedidos | Seerr | Você pede um filme, a tripulação faz o resto | 5 |
| O tambor de bordo | Navidrome | Música e rádios | 6 |
| A biblioteca de bordo | Calibre-Web e Bindery | Livros, on-line ou no leitor digital, e pedidos de livros | 7 |
| A luneta | Invidious | YouTube sem anúncios e sem rastreamento | 8 |
| O grumete | MeTube | Traz a bordo um vídeo ou a sua música | 9 |

Nos bastidores, uns vinte outros marujos procuram, baixam, organizam e vigiam dia e noite. Ninguém precisa conhecê-los: é assunto do capitão.

## Tudo está pronto: o trabalho nos bastidores

Você liga a TV, abre o Jellyfin, e o filme está lá. Coloca uma música, a capa aparece, a letra vai passando. Parece muito simples. Não é nem um pouco.

Normalmente, um entusiasta leva semanas para montar um servidor assim: instalar cada aplicativo, apresentá-lo aos outros, criar dez vezes as mesmas contas, ajustar centenas de opções. Aqui, tudo é feito de uma só vez:

- **Uns trinta aplicativos que já se conhecem**: passam filmes, álbuns e livros uns aos outros, e se vigiam mutuamente.
- **Uma só conta para tudo**, perfis sem senha para a família e contas pessoais prontas.
- **Tudo em português**: filmes dublados, interfaces em português, gêneros dos livros em português («Aventura» em vez de «Submarines (Ships) -- Fiction»), legendas se precisar.
- **Um navio que não zarpa vazio**: rádios brasileiras, canais do YouTube, artistas e autores seguidos, os sucessos do cinema do momento e até TV ao vivo pela Internet.
- **Um porão arrumado**: cada filme com o seu título e o seu gênero, cada álbum com a sua capa, cada livro na sua prateleira.
- **Uma casa mais tranquila**: anúncios bloqueados em todos os aparelhos, e downloads que passam por um túnel discreto (VPN).
- **Um navio que se cuida sozinho**: atualizações verificadas antes de instalar, faxina do disco, check-up toda manhã, alerta ao capitão se algo der errado.

> **Uma palavra de bordo.** Por trás de cada cartão da página inicial há horas de testes e panes: um script de instalação que ficou tão grande que foi preciso dividi-lo, como quem arruma um porão, em um maestro curto que lê em ordem dezenove etapas (configurações, sistema, discos, apps, contas, testes…) e umas cinquenta ferramentas a bordo que cuidam do navio todo dia; mais de 130 opções, uns trinta testes a cada instalação. Se você não tem nada para fazer, é graças ao trabalho do capitão. Um obrigado ou um copo de rum sempre faz bem.

**O navio em corte.** Um navio é como um iceberg: só se vê a ponta. No **convés**, a família: página inicial, filmes, música, livros. No **porão**, uma pequena equipe trabalha dia e noite, sem nunca pedir folga nem rum.

![O navio em corte. Em cima, o convés: o que a família vê. Embaixo, o porão, onde tudo acontece sozinho. Em vermelho, a viagem de um filme: (1) pedido no Seerr, (2) anotado pelos intendentes, (3) procurado pelo vigia, (4) baixado pelo túnel discreto, (5) guardado na sala do tesouro, (6) pronto no Jellyfin. Música e livros seguem o mesmo caminho. (Legendas em francês.)](ArrMada_Documentation_images/navire-en-coupe-equipage.svg "O navio em corte, versão da tripulação")

# O guia


## 1. Primeiro: abrir a página inicial

**Um só endereço para lembrar: http://jollyrogerNN.local.** Ele abre a página inicial em qualquer computador, celular ou tablet da casa. Depois, basta um clique num cartão. Se não abrir, tente `http://192.168.1.X`: o «X» é escolhido pelo roteador, aparece na tela do servidor e na lista de aparelhos do roteador.

> ✅ **Ajuste recomendado: não mexer em nada.** Tudo funciona como está, em todos os aparelhos. A página inicial se adapta sozinha: você não tem nada para configurar.

**Dois modos, escolhidos sozinhos.** Conforme o aparelho, a página inicial abre os serviços de um destes dois jeitos:

Tabela: Modo normal e modo de emergência

| | Modo normal | Modo de emergência |
|---|---|---|
| Quando? | o roteador (ou o aparelho) foi ajustado pelo capitão | nada foi ajustado |
| Entrar | uma só vez para todos os serviços | cada serviço pede a sua senha |
| Anúncios | bloqueados | não bloqueados |

**O segredo do modo normal: a lista telefônica de bordo (DNS).** Para abrir um endereço como `jellyfin.jollyrogerNN.home`, cada aparelho pergunta a uma **lista telefônica**, o *DNS*, a qual aparelho ele corresponde. Normalmente quem responde é o roteador, que nunca ouviu falar do navio. Se o aparelho consultar a lista **do servidor**, ganha duas vezes: cada serviço tem o seu próprio endereço, com uma só senha para todos, e os endereços dos anúncios ficam sem resposta: a publicidade vai para o mar, em todos os aparelhos, até dentro dos aplicativos.

![A lista do servidor conhece os endereços dos serviços e deixa a publicidade sem resposta. (Legendas em francês.)](ArrMada_Documentation_images/dns-annuaire.svg "O DNS, lista telefônica de bordo")

**Para os curiosos (opcional).** O modo normal é um pouco mais confortável. O melhor: pedir ao capitão, que ajusta **uma só vez para a casa toda** no roteador. Se o roteador não permitir, dá para ajustar um aparelho à mão, dando a ele como «DNS» o endereço `192.168.1.X`:

- **Windows**: [ajuda da Microsoft](https://support.microsoft.com/pt-br/windows/configura%C3%A7%C3%B5es-e-tarefas-de-rede-essenciais-no-windows-f21a9bbc-c582-55cd-35e0-73431160a1b9); **Mac**: [ajuda da Apple](https://support.apple.com/pt-br/guide/mac-help/mh14127/mac);
- **iPhone, iPad**: *Ajustes → Wi-Fi →* (i) *→ Configurar DNS → Manual*;
- **Android**: mais delicado (é preciso fixar também o endereço do celular): peça ao capitão.

> ⚠️ **Cuidado com os notebooks.** Ajustado à mão, o notebook leva esse DNS para todo lugar: no trabalho, no hotel ou na casa de amigos, nenhum site abriria. Seria preciso voltar para «automático». Na dúvida, não mexa em nada: o modo de emergência funciona muito bem. Num celular, o ajuste vale só para o Wi-Fi de casa.

## 2. A página inicial

Abra **http://jollyrogerNN.local**. Você vai encontrar:

- um cartão para cada serviço da família (filmes, música, livros, pedidos…), com a sua luz (verde = no ar, laranja = iniciando, vermelha = pane);
- em cima, a **barra de status**: o tempo, o estado do servidor e os dados de acesso a digitar se uma página pedir login (um clique copia);
- o menu **Administration**: as ferramentas do capitão, guardadas à parte para que a página inicial seja da família. A tripulação não tem nada a fazer lá;
- o menu **Quick help**, que resume o essencial deste guia em fichas;
- a pequena lista de idiomas no alto à direita, ao lado do botão de tema: a página inicial existe em inglês e em francês (a versão em português virá mais tarde). Um navegador em português a mostra em inglês;
- os menus **Online manual** e **PDF manual**, que abrem este manual.

![A página inicial (aqui em francês): em cima, o estado do servidor, depois um cartão por serviço com a sua luz; no alto à direita, a lista de idiomas. Um clique no usuário ou na senha da barra copia (escondidos nesta imagem).](ArrMada_Documentation_images/accueil.png "A página inicial Homer")

![A página Quick help (aqui em francês): primeiros passos, os aplicativos para celular e leitor digital, e o que é bom saber.](ArrMada_Documentation_images/aide.png "A página Quick help da página inicial")

**Voltar ao porto com um clique.** Em cada aplicativo aberto pela página inicial, uma pequena **aba com a bandeira pirata** na borda esquerda da tela leva de volta à página inicial (com o Convés, leva de volta ao Convés). No aplicativo Jellyfin (celular, TV), é a linha **Accueil ArrMada** do menu ☰.

![A aba da bandeira pirata na borda esquerda (aqui no Navidrome): um clique leva de volta à página inicial.](ArrMada_Documentation_images/bouton-accueil.png "O botão de volta à página inicial")

**Resumindo.** ① Abrir **O Convés** pela página inicial. ② Escolher uma aba: **Filmes**, **Séries**, **Música** ou **Livros**. ③ Clicar em **Assistir**. O resto, abaixo, é para os curiosos.

**O Convés (« Le Pont » em francês): tudo num só lugar.** O cartão **O Convés** da página inicial (ou http://pont.jollyrogerNN.home) abre uma interface escura, no estilo de uma plataforma de streaming. No topo do início, um grande cartaz propõe **Continuar** o filme começado; abaixo, o que você estava assistindo, os filmes, séries e álbuns adicionados recentemente, e depois os aplicativos para **Assistir, ouvir, ler** (Jellyfin, Navidrome, Calibre-Web, Invidious…), depois, mais discretos, os de **Pedir conteúdo** (Seerr, Lidarr, Bindery, MeTube: o navio faz o resto sozinho) e, no fim, como **apoiar o ArrMada**. O avatar se troca em **Minhas preferências → Meu avatar** (ou com um clique no seu nome, no alto à direita): um desenho da galeria, por categorias, ou uma foto; ele aparece também na TV, no Jellyfin. As capas ocupam duas linhas: **Mostrar tudo +** mostra o resto. As abas **Música** e **Livros** só aparecem se o capitão as deixou ligadas. As abas **Filmes**, **Séries**, **Música** (por álbuns ou por **Artistas**) e **Livros** mostram toda a biblioteca, na ordem que você quiser; **Descobrir** serve para buscar e pedir um filme ou uma série com um toque. O acompanhamento do servidor continua à mão no menu **Mais**: **Em andamento**, **Calendário**, **Estado dos aplicativos**, **Ajuda** (primeiros passos, apps para o celular e o leitor com o endereço para copiar, manuais), **Minhas preferências**. **Assistir** (ou **Continuar**) começa o filme na hora, em tela cheia, de onde você parou; o Jellyfin guarda a posição e dá para terminar na TV. **Ver detalhes** abre o filme no Jellyfin (trailers, elenco, escolha da versão). Uma série continua no próximo episódio. Um álbum toca ali mesmo: uma pequena barra de reprodução fica embaixo enquanto se navega (e na tela de bloqueio do celular). Um livro abre a sua ficha: **Ler** (PDF, no navegador) ou **Baixar** (EPUB, para o app de leitura do celular). Navidrome, Calibre-Web e o leitor digital continuam lá, e cada aplicativo mantém o seu cartão. Escuro ou claro, em português ou em outros cinco idiomas: tudo fica em **Minhas preferências**. Prefere os cartões? **Minhas preferências → Interface → Clássica**, ou **Abrir o início clássico** no menu **Mais**: essa escolha vale só para este aparelho. Um clique no seu nome, no canto superior direito: **Minha conta e senha** e **Sair** (de todos os apps de uma vez).

## 3. Entrar

Uma **só conta** (Authentik) abre todos os serviços, uma vez por sessão:

- endereço de login: http://auth.jollyrogerNN.home
- o seu nome de usuário é dado pelo capitão; no mesmo endereço você troca a senha (no fim da página) e sai (menu do avatar no alto à direita);

![A página de login sobre o mapa do tesouro do navio: usuário, depois senha; embaixo, a porta dos amigos de passagem (🧭 Entrar como convidado, no idioma do navio). Depois de entrar, todos os serviços abrem sem pedir de novo. Jack, o capitão, vigia Tortuga; o kraken dos pedidos, os filmes pedidos.](ArrMada_Documentation_images/connexion-authentik.png "A página de login do Authentik")

![«Minha conta»: trocar a senha no fim da página.](ArrMada_Documentation_images/mon-compte.png "«Minha conta» no Authentik")

**Amigos de passagem?** Embaixo do formulário, o botão **🧭 Entrar como convidado** abre o Convés sem conta nem senha: filmes, séries, música e livros que já estão a bordo, nada mais (nem pedidos, nem ajustes; dos aplicativos, só o Invidious, YouTube sem anúncios), e nada do que assistem fica guardado. **Entrar**, no alto à direita, volta ao formulário.

Jellyfin e Invidious não precisam desse login em casa. Navidrome, Calibre-Web, Seerr, Uptime Kuma e Portainer têm **além disso** a sua própria tela de login.

## 4. Assistir a um filme ou uma série — Jellyfin

- Navegador: **http://jellyfin.jollyrogerNN.home** (ou o cartão Jellyfin da página inicial) → clique no seu perfil, **deixe a senha vazia** e clique em **Entrar**. Marque «Lembrar de mim»: o aparelho continua conectado.
- TV / celular: aplicativo **Jellyfin** (Android, Android TV, Fire TV), **Streamyfin** (iPhone, iPad) ou **Swiftfin** (Apple TV). O servidor costuma aparecer sozinho na lista de servidores encontrados: escolha-o. Senão, digite só o endereço do servidor (`192.168.1.X`, está na página inicial), nada mais: o aplicativo encontra o resto. Levar filmes na viagem: capítulo 10.
- **O mais simples**: O Convés → *Mais* → *Ajuda* → **📲 Instalar neste aparelho** (ou a página inicial clássica → *Ajuda*). A página reconhece o aparelho e oferece: um atalho do ArrMada na área de trabalho ou na tela inicial, os aplicativos Jellyfin e de música certos com o endereço do servidor para copiar, e um QR code para escanear com o celular.
- **Na TV, passo a passo**: botão *Início* do controle → a loja de apps (*Google Play* ou *Appstore*) → buscar «Jellyfin» → *Instalar* → abrir: o servidor aparece, escolha-o e depois o seu perfil. Só uma vez: depois o app abre direto.
- **Enviar do celular (Chromecast, Google TV)**: no app Jellyfin do celular, o botão *Transmitir* (telinha no alto) manda o filme para a TV. Se a TV já tem o app Jellyfin, melhor usá-lo: imagem melhor, e o controle basta.
- **Várias telas ao mesmo tempo**: sim, cada um a sua. Quando uma TV não consegue ler um filme como ele é, o servidor converte ao vivo: um PC antigo aguenta um ou dois de cada vez; além disso a imagem pode travar. Com a própria conta, cada um retoma o que via em qualquer tela.

![1. Clique no seu perfil (aqui «famille», na sua casa «familia», sob a bandeira do ArrMada): as instruções estão logo abaixo.](ArrMada_Documentation_images/jellyfin-profils.png "Jellyfin: escolher o perfil")

![2. Deixe a senha vazia, marque «Lembrar de mim», depois «Entrar».](ArrMada_Documentation_images/jellyfin-mot-de-passe-vide.png "Jellyfin: login sem senha")

![3. A página inicial do Jellyfin: filmes, séries e TV ao vivo, depois «Continuar assistindo» e, mais abaixo, os últimos filmes e séries adicionados (a música fica no Navidrome).](ArrMada_Documentation_images/jellyfin-accueil.png "Jellyfin: página inicial")

**Um porão arrumado.** Cada filme chega com o seu título em português; na biblioteca «Filmes», filtra-se por gênero.

**Os tesouros do domínio público.** A biblioteca **Filmes livres** se enche sozinha, alguns filmes por noite: os grandes clássicos livres de direitos (Chaplin, Keaton, *Metrópolis*, *O Encouraçado Potemkin*…) e curtas-metragens, os mais conhecidos primeiro. Do mesmo jeito chegam música livre no Navidrome (pasta «Libre») e clássicos da literatura mundial (em inglês) na biblioteca. Tudo legal, para assistir e compartilhar sem preocupação. O capitão pode até parar por aí: sem downloads, o navio vive desses tesouros e dos seus próprios arquivos, sem Seerr e sem VPN.

**Uma conta para cada um.** O perfil «familia» mistura tudo: o «Continuar assistindo» dos pais ao lado do desenho dos pequenos. Por isso o servidor prepara quatro contas pessoais (**Perfil1** a **Perfil4**), cada uma com o seu «Continuar assistindo», os seus favoritos e o que já foi visto. Elas ficam escondidas até os pais as ativarem: eles combinam com o capitão. O perfil «familia» continua sempre lá, sem senha. O capitão cria ou ativa uma conta em dois minutos (página Configurações, botão **👥 Gerenciar a tripulação**): um usuário e uma senha, os mesmos para entrar, os filmes e a música. Para uma criança, ele escolhe também uma **faixa etária** (🧸 Pequeno: só «L»; 🧒 Criança: até «10»; 🧑‍🎓 Adolescente: «12»; 🎧 Adolescente mais velho: «16»; 🧑 Adulto: tudo; os níveis seguem a classificação indicativa do país do servidor); com o ano de nascimento, a faixa sobe sozinha com a idade. Ele também pode definir um **tempo de tela** diário, de 30 minutos a 4 horas.

**Em português, por favor.** Quando um filme existe em vários idiomas, o Jellyfin coloca sozinho a **versão dublada em português**: chega de implorar ao John Wick que fale a língua de Machado de Assis. Para outro idioma, só nesse filme: na página dele, o menu **Áudio**, antes de dar play (ou o ícone ⚙️ durante a reprodução). Para passar **de uma vez por todas** à versão original: ícone do perfil → *Configurações* → *Reprodução* → *Idioma de áudio preferido*. Um filme sem versão em português fica no idioma original.

![4. A página de um filme (aqui num servidor francês): a faixa de áudio no idioma da tripulação já está escolhida; o menu Áudio oferece os outros idiomas.](ArrMada_Documentation_images/jellyfin-film-audio.png "Jellyfin: escolher o idioma do áudio")

**A cada um o seu idioma.** O capitão pode ajustar a sua conta de uma vez por todas (*Configurações* → 👥 *Tripulação* → *Idiomas*): filmes na versão original ou em outro idioma, legendas só se necessário, sempre ou nunca, e em qual idioma. Um assiste no original legendado, o outro em português, com o mesmo arquivo. E durante a reprodução no Le Pont, um menu no alto à direita troca a **faixa de áudio** quando o filme tem várias: continua no mesmo ponto. Aviso: um filme que só chegou em português não vai começar a falar japonês, nem com muita insistência.

**Legendas (modo para surdos).** Se o capitão ativou, cada filme e cada episódio recebem sozinhos uma legenda **em português**, de preferência uma para surdos (os diálogos, mas também *[porta batendo]* ou *♪ música sinistra ♪*). Ela aparece automaticamente, mesmo num filme dublado; o botão **CC** escolhe outra ou tira. Um filme recém-chegado pode esperar algumas horas pela legenda. Num servidor potente o bastante, um filme sem nenhuma legenda disponível ganha até uma escrita pelo próprio servidor ouvindo os diálogos: ela chega um ou dois dias depois, com as palavras faladas, e às vezes um pequeno erro de ouvido. (Assim, o servidor só consegue escrever legendas no idioma falado, ou em inglês.) Nem todo mundo precisa vê-las: o capitão pode reservar a exibição automática aos membros surdos ou com deficiência auditiva («🦻 Sempre visíveis», etapa Idiomas da conta deles); para os outros, as legendas ficam a um toque do botão **CC**.

**TV ao vivo pela Internet.** O Jellyfin também oferece os grandes canais abertos do país (Globo, SBT, Record, Band, TV Cultura, RedeTV!…), pela Internet, com o logotipo e o guia de programação: seção **TV ao vivo**, abas **Canais** e **Guia**. Toda manhã o servidor testa cada canal; um que não responde some até o dia seguinte. Canais pagos nunca aparecem.

**E se a página inicial mostrar o Plex?** O capitão pode adicionar o **Plex**, outro aplicativo para os mesmos filmes e séries, ao lado do Jellyfin ou no lugar dele na página inicial. Aí é preciso uma conta gratuita em plex.tv: o capitão convida você para o «Plex Home» da casa, e depois você entra com essa conta, pelo cartão Plex da página inicial ou no aplicativo **Plex** da TV ou do celular. Os filmes são os mesmos: só muda o jeito de assistir.


## 5. Pedir um filme ou uma série — Seerr

1. Abra **http://seerr.jollyrogerNN.home** e entre com o perfil **familia**, como no Jellyfin (senha vazia).
2. Procure o título → **Solicitar**.
3. O pedido é aceito sozinho. O filme é procurado, baixado, e aparece sozinho no Jellyfin, normalmente entre alguns minutos e algumas horas: tempo de fazer a pipoca, ou de deixá-la esfriar.

![Seerr, página Descobrir: tendências e filmes populares, ou em cima a barra de busca (paródias inventadas para as imagens).](ArrMada_Documentation_images/seerr-decouvrir.png "Seerr: página Descobrir")

![A página de um filme: basta o botão «Solicitar», no alto à direita.](ArrMada_Documentation_images/seerr-film.png "Seerr: página de um filme")

**E depois, o que acontece?** Nada a fazer: a tripulação toda entra em ação nos bastidores, na ordem abaixo. Nem é preciso acordar o capitão.

![A viagem de um filme: do pedido no Seerr ao cartaz no Jellyfin, em seis etapas. Busca e download passam pelo túnel da VPN. (Legendas em francês.)](ArrMada_Documentation_images/voyage-film.svg "A viagem de um filme")

Bom saber:

- os filmes chegam **dublados em português**, em qualidade HD;
- um filme **sem versão em português** fica «solicitado» e é baixado assim que existir uma. Uma **série** que, três semanas depois, ainda não tem versão em português chega no original com legendas em português, e passa sozinha para o português quando ela sair;
- um filme que ainda está nos cinemas só é baixado quando sai em streaming ou em Blu-ray;
- **os seus pedidos têm prioridade** sobre os downloads automáticos e começam na hora.

## 6. A música — Navidrome

- Navegador: **http://navidrome.jollyrogerNN.home** (login no Navidrome). Se aparecer em inglês na primeira visita: recarregue a página (**F5**).
- **Rádio**: menu **Rádios**, emissoras brasileiras (Antena 1, Nova Brasil FM, CBN São Paulo, Rádio Globo); um clique para ouvir.

![Navidrome: toda a música da casa, cada álbum com a sua capa. O menu à esquerda leva a artistas, faixas, playlists e rádios.](ArrMada_Documentation_images/navidrome-albums.png "Navidrome: os álbuns")

![O menu Rádios (aqui com emissoras francesas): um clique numa emissora para ouvir.](ArrMada_Documentation_images/navidrome-radios.png "Navidrome: as rádios")

- Celular: um aplicativo «Subsonic» — Symfonium (Android, o mais completo), Amperfy (iPhone), Substreamer (Android, iPhone). Servidor: `http://navidrome.jollyrogerNN.home`. Usuário e senha: **a mesma palavra**, o nome do seu perfil em minúsculas (`perfil1`, `perfil2`…). Dá para trocar no Navidrome (ícone do perfil → *Pessoal*) se fizer questão.
- **No computador, com o VLC**: a mesma página (📲 *Instalar neste aparelho*) traz **ArrMada-Radios** (todas as rádios de bordo, sem passar pelo Navidrome) e **ArrMada-Musique** (toda a música da casa, pela pasta de rede **Musique**, conta `famille`, senha `famille`, só leitura). Dois cliques, e o VLC toca.
- **Cada um com a sua conta**: as suas playlists, os seus favoritos e os seus «ouvidos recentemente» são seus. Chega da playlist «soneca» de um, atropelada pelo metal do outro (e vice-versa).
- **Descobertas**: toda semana, a sua playlist «Découvertes» (descobertas) sugere dois artistas parecidos com o que você ouve e curte (o coração ♥). Quanto mais corações, mais ela acerta.
- **Biografias e letras**: biografias dos artistas e letras que passam enquanto você ouve.

- **Análise do som (AudioMuse-AI), só em máquinas potentes.** Toda noite a música é «ouvida» para tirar a sua impressão sonora. O que você ganha:
  - no Navidrome, **mix instantâneo** a partir de uma faixa: uma sequência de músicas que *soam parecido*, seja qual for o artista;
  - todo domingo, **playlists de clima**;
  - em **http://audiomuse.jollyrogerNN.home** (conta de administrador): busca em linguagem natural («piano tranquilo»), mapa musical, ajustes.

  Só num servidor potente o bastante: senão, essas funções não aparecem.

**E se a página inicial mostrar o Airsonic?** O capitão pode adicionar o **Airsonic**, outro aplicativo para a mesma música, de visual mais clássico, com podcasts. Usuário e senha: os mesmos do Navidrome (o seu perfil em minúsculas), e os mesmos aplicativos «Subsonic» no celular, com o endereço `http://airsonic.jollyrogerNN.home`. Descobertas, letras e rádios continuam no Navidrome.

## 7. Os livros — Calibre-Web e Bindery


- Ler on-line: **http://calibreweb.jollyrogerNN.home**.

![Calibre-Web, a «biblioteca de bordo»: um clique numa capa para ler on-line ou baixar o livro. O menu à esquerda organiza por autor, série ou categoria.](ArrMada_Documentation_images/calibreweb.png "Calibre-Web: a biblioteca")

- Leitor digital (KOReader, Moon+ Reader…): catálogo OPDS `http://calibreweb.jollyrogerNN.home/opds`.
- Kobo: a sincronização é pedida ao capitão, que a ativa de uma vez por todas (Calibre-Web → Admin → Configuração → Kobo Sync); depois os livros chegam sozinhos ao leitor.
- **Kindle ou PocketBook**: no Convés, na ficha de um livro, **📧 Enviar para meu leitor**. Na primeira vez, informe o endereço do leitor (…@kindle.com ou …@pbsync.com); a ficha explica onde encontrá-lo e qual endereço aprovar na Amazon (o do capitão). Depois basta um clique: o livro chega em poucos minutos. Só é possível se o capitão tiver configurado o e-mail dele.
- Pedir um livro: **http://bindery.jollyrogerNN.home** → seguir um autor ou procurar um título; ele chega sozinho no Calibre-Web.

![Bindery: os autores seguidos («Monitored»). O botão verde «Add Author» segue um novo; os livros dele chegarão sozinhos no Calibre-Web.](ArrMada_Documentation_images/bindery.png "Bindery: os autores seguidos")

- **Autores já seguidos**: uns quinze dos autores mais lidos do mundo (Stephen King, Agatha Christie, Jane Austen, Charles Dickens…): os livros deles chegam sozinhos, e os lançamentos quando saem. Livros em português chegam se existirem na fonte de livros; o capitão pode mudar a lista.
  - Um autor de que você não gosta: tire-o no Bindery. Alguns livros chegam em poucos minutos, outros em alguns dias.
- **Deixar os seus próprios livros a partir de um computador**: abra a pasta de rede **Livres** (livros) e arraste os arquivos (epub, pdf, mobi, azw3, cbz…), um por um ou pastas inteiras. Eles são convertidos se preciso, organizados na biblioteca em um ou dois minutos, e depois somem da pasta: é normal, já estão a bordo.
  - Windows: digite `\\jollyrogerNN.local\Livres` na barra de endereço do Explorador de Arquivos (o aparelho aparece também em *Rede*).
  - Mac: Finder → *Ir* → *Conectar ao Servidor* → `smb://jollyrogerNN.local/Livres`.
  - Linux: gerenciador de arquivos → `smb://jollyrogerNN.local/Livres`. Android: um aplicativo de arquivos que abra pastas SMB (CX Explorador de Arquivos, Solid Explorer…).
  - Usuário **admin** e a senha que aparece no alto da página inicial; marque «lembrar».
- Um único livro pelo navegador: no Calibre-Web, conta de administrador, botão **Enviar** no alto da página.
- Centenas de livros já organizados num NAS: o capitão os copia de uma vez por todas.
- **Gêneros em português**: cada livro recebe um ou dois gêneros simples (Aventura, Policial, Infantojuvenil…), menu **Categorias** do Calibre-Web.
- **A biblioteca como na estante**: a pasta de rede **Bibliothèque** (mesmo endereço de *Livres*) mostra cada livro organizado por gênero e depois por autor, só para leitura.

## 8. YouTube sem anúncios — Invidious

O Invidious é o YouTube **sem nenhum anúncio**. Não precisa de conta, e o YouTube não rastreia o que você assiste.

- **Abrir um vídeo**: **http://invidious.jollyrogerNN.home**, depois a barra de busca. Para um vídeo do YouTube recebido por mensagem, troque `www.youtube.com` por `invidious.jollyrogerNN.home` no link.
- **Guardar um vídeo ou a sua música**: copie o link e cole no **MeTube** (seção seguinte). O Invidious não tem botão «Baixar» de propósito: quem cuida disso é o MeTube, com qualidade muito melhor.
- **A página inicial** («Populares») mostra os últimos vídeos dos canais que o servidor segue. Para seguir outros: entre (no alto à direita) e inscreva-se.
- **Aplicativos**: Clipious (Android), Yattee (iPhone).

![Invidious: a página «Populares» mostra os últimos vídeos dos canais seguidos, e a barra de busca encontra todo o resto. Sem anúncios.](ArrMada_Documentation_images/invidious.png "Invidious: YouTube sem anúncios")


## 9. Baixar um vídeo ou a sua música — MeTube

O MeTube traz um vídeo do YouTube (ou de outros 1 800 sites) **em alta qualidade com som**, ou **só a música**, em poucos segundos.

1. Abra **http://metube.jollyrogerNN.home** (cartão MeTube da página inicial; se pedir, entre com o usuário `admin`).
2. Cole o link do vídeo no campo grande.
3. Escolha **Type**: **Video**, ou **Audio** para só a música.
4. Clique em **Download**. Quando a linha passar para **Completed**, clique no título para baixar o arquivo no computador ou no celular.

![MeTube: cole o link, escolha Video ou Audio, depois Download. Os arquivos prontos aparecem em Completed (a interface é em inglês).](ArrMada_Documentation_images/metube.png "MeTube: baixar um vídeo ou a sua música")

Bônus: a música baixada chega **sozinha no Navidrome** (artista, título e capa incluídos). Os vídeos ficam no MeTube: para guardá-los, clique no título em **Completed** e salve no aparelho.

> O que você baixa fica em casa: não espalhe vídeos ou músicas sobre os quais você não tem direitos. Como no resto do servidor, a tripulação respeita as regras.

## 10. Fora de casa

O navio não sai do porto: **os serviços só funcionam em casa**, na rede do roteador. Nas férias, na casa de amigos ou no 4G/5G, a página inicial e os serviços ficam inacessíveis, e é de propósito: nada fica visível na Internet, e nenhum pirata (de verdade, desta vez) pode bater no costado.

Só o capitão conhece uma passagem secreta, o **Tailscale**: uma passarela segura por onde ele inspeciona o casco a distância, faz a manutenção e previne avarias, sem incomodar a tripulação.

**Levar filmes nas férias.** Basta fazer provisões antes de zarpar: no aplicativo Jellyfin do celular ou do tablet, abra o filme ou o episódio, depois **Baixar** (seta para baixo ou menu ⋮). Depois ele roda **off-line**, no avião, no camping ou no meio do oceano.

- **Android**: o aplicativo oficial **Jellyfin** faz isso; o **Findroid** (gratuito) faz melhor, e ao voltar para casa registra o que foi visto off-line.
- **iPhone e iPad**: o aplicativo **Streamyfin** (gratuito), conectado ao servidor como o Jellyfin, com o perfil familia (capítulo 4).
- **Pense no espaço**: um filme em 720p ocupa de 1 a 2 GB, um episódio algumas centenas de MB.
- **Música e livros** também viajam: os aplicativos Symfonium e Amperfy guardam álbuns e playlists off-line (capítulo 6), e o leitor digital leva os seus livros (capítulo 7).

## 11. Não funciona?

Tabela: Problemas frequentes e soluções (usuários)

| Sintoma | O que fazer |
|---|---|
| `xxx.jollyrogerNN.home` não encontrado | O aparelho não está no modo normal (capítulo 1): passe pela página inicial, `http://jollyrogerNN.local`. |
| Luz laranja | Está iniciando: espere 2–3 minutos. |
| O filme pedido ainda não chegou | Paciência, grumete: algumas horas para um filme comum, mais para uma raridade. Um filme sem versão em português ou ainda nos cinemas espera tranquilo o lançamento (capítulo 5). |
| Um filme está com o título ou o pôster errado, ou o vídeo tem problema (filme errado, sem som, imagem travando) | No Convés, abra o filme (ou o episódio) e depois **Algum problema com este título?**: escolha a ficha certa entre as sugeridas, ou **Procurar outra versão** (ela chega sozinha, como um pedido). Não precisa do capitão. Outro problema: **Outra coisa** manda para ele uma mensagem curta no celular. |
| Luz vermelha | Avise o capitão. |
| «Downloads parados (VPN caída)» na barra | Os downloads estão em pausa (sem risco); voltam sozinhos. |
| De repente nenhum endereço `xxx.jollyrogerNN.home` funciona | Talvez o endereço do servidor tenha mudado (roteador desligado): avise o capitão. |
| Um aparelho perdeu o acesso | Talvez tenha sido classificado como «objeto conectado»: o capitão o autoriza em **Appareils** (aparelhos). |
| Está lento | Avise o capitão **enquanto** está lento: assim ele consegue achar a causa. |
| A página inicial e todos os serviços não respondem por um ou dois minutos | Há uma instalação em andamento (nova passada do script ou botão **Apply** da página de ajustes): Pi-hole e Traefik reiniciam. Espere, depois recarregue a página. |
| O navegador fala de certificado ou de conexão não segura | Normal: o servidor funciona em `http://`. Digite de novo o endereço começando por `http://`. |
| A página inicial não mostra uma mudança anunciada | Force o recarregamento da página: **Ctrl+F5** (ou **Cmd+Shift+R** no Mac). |
| Filmes ou músicas sumiram de repente | Provavelmente estão num HD USB extra ejetado ou desconectado: nada se perdeu, eles voltam assim que o disco for reconectado. Senão, avise o capitão. |
| Sumiu um filme antigo que ninguém assistia mais | Quando o disco enche, o servidor abre espaço apagando os filmes menos assistidos. Peça de novo (capítulo 5): ele volta sozinho. |
| Esqueci a senha | Pedir ao capitão: ele dá uma nova com um clique. |
| «Tempo de tela esgotado», nada mais toca | O tempo de filmes e séries do dia, definido pelos pais, acabou: tudo volta amanhã de manhã. Uma noite especial? O capitão pode adicionar 30 minutos (página Configurações, **👥 Gerenciar a tripulação**). A música e os livros não contam. |
| Nada responde, nem a página inicial, há um bom tempo | Talvez o servidor esteja desligado (botão «Shut down» ou queda de energia): um toque **curto** no botão liga/desliga do PC o religa, tudo volta sozinho em uns 3 minutos. |

## 12. Apoiar o projeto

O ArrMada, o programa que move o navio, é gratuito e livre. Se ele é útil para você, uma **pequena doação mensal**, nem que seja de 1 ou 2 €, ajuda o autor a mantê-lo vivo com o tempo (uma doação avulsa também):

<!-- @@DONS@@ -->

Os mesmos links estão no fim da página inicial. Nada é pago sozinho: o link só abre o site escolhido.

# Anexo

## A. Pequeno glossário

As palavras um pouco técnicas deste manual, em linguagem do dia a dia.

- **Captura de tela**: muitas imagens deste manual vêm de um servidor francês: na sua casa, as palavras estão em português.
- **Capitão**: neste manual, a pessoa que instala e cuida do servidor. A **tripulação** é o resto da família.
- **DNS**: a lista telefônica da rede. Traduz um nome fácil de lembrar (`jellyfin.jollyrogerNN.home`) num endereço IP. O do servidor também pode recusar os endereços dos anúncios.
- **Endereço IP**: o «número da casa» de um aparelho na rede, ex. `192.168.1.10`. Cada aparelho da casa tem o seu, dado pelo roteador.
- **`.home`**: a terminação dos endereços dos **serviços** do servidor (`jellyfin.jollyrogerNN.home`…), respondidos pelo DNS do servidor. O aparelho precisa usar esse DNS, e ganha com isso: um nome por serviço e o login único.
- **Homer**: a página inicial, com os seus cartões e as suas luzes verdes, laranja ou vermelhas.
- **Legendas**: o texto dos diálogos embaixo da imagem. O Bazarr as procura sozinho, em português.
- **Leitor digital**: um tablet de tinta eletrônica feito para ler livros (Kobo, Kindle…).
- **`.local`**: a terminação dos endereços para o nome de um aparelho que se anuncia sozinho na rede de casa (mDNS, também chamado Bonjour). `jollyrogerNN.local` é o navio em pessoa: a página inicial, a pasta Livres, SSH. Nenhum ajuste, mas um só nome por aparelho.
- **Metadados**: tudo o que descreve uma obra sem fazer parte dela: título, ano, cartaz, sinopse, capa do álbum, nome do autor.
- **NAS**: uma caixa de discos ligada à rede que guarda arquivos para a casa toda. O servidor pode guardar ou ler ali filmes, música e livros.
- **OPDS**: um catálogo de livros que os leitores digitais e aplicativos de leitura sabem percorrer, para baixar um livro direto da biblioteca do servidor.
- **Roteador**: o aparelho da sua operadora de Internet. Liga a casa à Internet e distribui os endereços IP.
- **SDH**: legendas «para surdos»: os diálogos, mas também os ruídos, a música e quem fala («[porta batendo]»).
- **Servidor**: um computador que fica ligado para servir os outros aparelhos. Aqui, o PC onde roda o ArrMada (um antigo serve muito bem).
- **SMB / Samba**: a língua de compartilhamento de arquivos do Windows, entendida também por Macs e NAS. As pastas de rede «Livres» e «Bibliothèque» são compartilhamentos SMB; o Samba é o programa que a fala no servidor.
- **SSO** (*Single Sign-On*, login único): um só usuário e uma só senha para todos os serviços, em vez de um por programa.
- **Streaming**: um vídeo ou uma música enviados aos poucos enquanto você assiste, sem esperar baixar tudo.
- **Torrent**: um jeito de baixar um arquivo pegando pedacinhos de muita gente ao mesmo tempo, e repassando o que já recebeu.
- **Transcodificação**: converter um vídeo, na hora, para um formato ou qualidade que a tela consiga reproduzir. Pesado para o processador: quem cuida disso é a placa de vídeo do servidor.
- **Uptime Kuma, Portainer**: duas ferramentas do capitão; uma verifica se cada serviço responde, a outra gerencia os contêineres. A tripulação pode ignorá-las sem remorso.
- **VPN**: um túnel seguro até um servidor do outro lado do mundo. Os downloads por torrent passam por ele: vistos de fora, não vêm de você.
