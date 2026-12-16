# Festa da Gi

App web feito para o aniversário da Giovana (18 de dezembro de 2026). Cada convidado abre o site no celular, entra com o nome e participa da festa: bingo ao vivo, quatro jogos, quiz sobre a Gi, mural de fotos, galeria, dedicatórias de músicas e mensagens de feliz aniversário. O organizador acompanha e controla tudo por um painel à parte.

- **Site dos convidados:** https://festagiovana2.vercel.app/
- **Painel do organizador:** site separado, em outra conta da Vercel (protegido por PIN)
- **App Android:** APK publicado nas [releases](https://github.com/Lopex57/FestadaGI/releases) do repositório

---

## Sumário

1. [O que o convidado encontra](#o-que-o-convidado-encontra)
2. [Os jogos](#os-jogos)
3. [Painel do organizador](#painel-do-organizador)
4. [Tecnologias](#tecnologias)
5. [Arquitetura](#arquitetura)
6. [Backend no Supabase](#backend-no-supabase)
7. [Design](#design)
8. [Estrutura do repositório](#estrutura-do-repositório)
9. [Como rodar e publicar](#como-rodar-e-publicar)
10. [Histórico](#histórico)

---

## O que o convidado encontra

O site é uma sequência de telas dentro de um único `index.html`:

| Tela | O que faz |
| --- | --- |
| **Entrada** | O convidado digita só o nome (o sobrenome é opcional). O aparelho recebe um identificador guardado no `localStorage`, então ele continua logado se recarregar a página. |
| **Início (hub)** | "Happy Birthday Giovana" escrito aos poucos em gradiente, taça e bolo balançando e um carrossel de fotos da Gi em círculo. Dali saem todas as outras opções. |
| **Sobre a Gi** | **Linha do tempo** (fotos com ano, mostrando a idade da Gi em cada uma) e **Galeria**: cada convidado recebe 5 fotos sorteadas para dar "Amei" ou "Dislike" e, depois de votar nas 5, vê todas em grade e pode comentar. |
| **Mural da festa** | O convidado tira foto ou escolhe do celular, e ela aparece na hora para todo mundo. Até 15 fotos por pessoa. |
| **Uma música para a Gi** | Busca no Spotify (ou cola o link de uma faixa), ouve a prévia e escreve por que a música lembra a Gi. A aba **Playlist da Gi** mostra as músicas que ela ama. |
| **Mensagem para a Gi** | Recado de feliz aniversário, também pedido ao fim do bingo. |
| **Jogos** | Menu com Quiz da Gi, Atravesse a rua, Fuja dos macacos, Boxe dos macacos e Bingo da Gi. |
| **Obrigado** | Tela de agradecimento depois da mensagem final. |

Se o organizador remover um convidado pelo painel, o celular dele mostra o aviso "Você foi removido da festa" com um botão para entrar de novo.

O site é um **PWA instalável** (`manifest.webmanifest`, ícones 192 e 512), com tela cheia em modo `standalone`.

## Os jogos

### Bingo da Gi
- O convidado escolhe o **mundo** (Festa, Campo, Praia, Neve, Deserto ou Doce, em modo claro ou escuro) e o **bichinho** em blocos 3D (elefante, galinha, veado, macaco ou boi).
- Os números são sorteados pelo organizador no painel e **não aparecem na tela**: é preciso prestar atenção quando forem chamados.
- Só vale cartela cheia. Marcações erradas e números esquecidos são contados e aparecem no painel.
- As marcações ficam protegidas entre rodadas e sobrevivem a recarregar a página.

### Fuja dos macacos
Corrida infinita em 3D pelas ruas da cidade, com a Gi fugindo de uma turma de macacos.
- Arrastar para os lados (ou tocar no lado da tela) troca de faixa; arrastar para cima pula barreiras e cones.
- Bater em carro ou ônibus faz os macacos pegarem a Gi.
- Cada metro corrido vale 1 ponto e fica o recorde de cada convidado.

### Atravesse a rua
"Giovana tem um problema muito sério de não olhar para os dois lados antes de atravessar a rua." Jogo de travessia em 3D com blocos.
- Tocar anda para frente; arrastar vai para os lados ou para trás.
- Cada passo à frente vale 1 ponto. Dá para escolher a roupa da Gi (blusa vinho, vestido azul, vestido verde…).

**Modo noite (Fuja e Rua):** a cada partida há 1 chance em 3 de jogar à noite, com céu estrelado, objetos que brilham e neblina escura. `?noite=1` força a noite e `?noite=0` força o dia.

### Quiz da Gi
- Perguntas sobre a Gi, cadastradas no painel e sorteadas para cada convidado, com as alternativas embaralhadas.
- Acerto vale de 10 a 1 ponto: 10 para quem responde em até 2 segundos, perdendo 1 ponto a cada 2 segundos, até no mínimo 1. Erro ou tempo esgotado vale 0. No empate, vence o menor tempo.
- Pergunta em Playfair Display itálica e música própria.

### Boxe dos macacos
Luta entre **dois convidados, cada um no seu celular**, em tempo real.
- Lobby ao vivo: quem toca em "Quero lutar" aparece para os outros e pode ser desafiado.
- Tocar soca, e toques seguidos fazem a sequência jab, direto, gancho e soco de baixo para cima.
- Arrastar para o lado esquiva (se o soco do outro passar no vazio, ele perde o equilíbrio) e segurar o dedo defende.
- Quem toca mais rápido que o adversário ganha 10% de força. Rounds de 1 minuto, juíza, plateia e luta em tela cheia.
- Ranking de vitórias e lista das últimas lutas no painel.

Cada jogo tem **música própria** e efeitos sonoros, e todos guardam ranking no servidor.

## Painel do organizador

`admin.html` é um site separado, que não vai junto com o site dos convidados. Ele pede o PIN do organizador e tem estas abas:

| Aba | O que dá para fazer |
| --- | --- |
| **Visão geral** | Avisos ao vivo de entradas, recargas, saídas, bingos e mensagens, além dos líderes de cada jogo. |
| **Bingo** | Liberar o bingo, sortear números (com contagem de 30 segundos), finalizar, começar nova rodada, ver quem fez bingo, quem deixou de marcar e quem marcou errado. |
| **Atravesse a rua / Fuja dos macacos** | Ranking com o recorde de cada convidado e botão para zerar. |
| **Boxe** | Quem está no lobby agora, ranking de vitórias e últimas lutas. |
| **Quiz** | Criar, editar e remover perguntas, revelar respostas, ver as respostas por convidado, ranking e botão para zerar. |
| **Convidados** | Lista de quem entrou e o que fez em cada jogo. Remover apaga a cartela e as pontuações da pessoa, mas as mensagens ficam. |
| **Carrossel** | Fotos que passam em círculo na tela inicial dos convidados. |
| **Sobre a Gi** | Fotos da linha do tempo e da galeria, ano de nascimento da Gi e moderação dos comentários. |
| **Mural** | Moderação das fotos do mural e download do álbum inteiro em `.zip`. |
| **Músicas** | Lista das dedicatórias, botão para copiar todos os links e sincronização com a playlist "Aniversário da Gi" no Spotify. |
| **Mensagens** | Todas as mensagens de feliz aniversário. |

As fotos enviadas pelo painel são reduzidas no próprio navegador antes de subir.

## Tecnologias

| Camada | Tecnologia |
| --- | --- |
| Front-end | HTML, CSS e JavaScript puros, sem framework e sem etapa de build |
| 3D | [Three.js r128](https://threejs.org/) (WebGL com sombras, neblina, céu em cúpula e shader próprio para o modo noite) |
| Backend | [Supabase](https://supabase.com/) com `supabase-js` 2.45.4: Postgres, funções RPC, Realtime, Storage e Edge Functions |
| Música | Spotify Web API: busca por Edge Function no site dos convidados e login PKCE no painel para montar a playlist |
| Áudio | Web Audio API (`AudioContext`) e MP3 embutidos, mais vibração (`navigator.vibrate`) nos jogos |
| Álbum do mural | [JSZip 3.10.1](https://stuk.github.io/jszip/) no painel |
| Fontes | Google Fonts: Nunito, Pixelify Sans, Caveat, Sacramento, Playfair Display e Archivo |
| App instalável | PWA (Web App Manifest) |
| Android | Atividade Java mínima que abre o site em Custom Tabs (min SDK 24, target SDK 35) |
| Hospedagem | [Vercel](https://vercel.com/), com deploy por upload de `.zip` |

## Arquitetura

```
 Celulares dos convidados                       Celular/PC do organizador
 ┌──────────────────────────┐                  ┌──────────────────────────┐
 │ index.html (PWA)         │                  │ admin.html (PIN)         │
 │ telas, jogos 3D, músicas │                  │ painel, sorteio, rankings│
 └────────────┬─────────────┘                  └─────────────┬────────────┘
              │      supabase-js (RPC, tabelas, Realtime, Storage)
              └───────────────────────┬───────────────────────┘
                                      ▼
                     ┌───────────────────────────────────┐
                     │ Supabase                          │
                     │ Postgres + funções bingo_*        │
                     │ Realtime (hub, painel, boxe)      │
                     │ Storage (bucket "mural")          │
                     │ Edge Function "spotify-search"    │──▶ Spotify Web API
                     └───────────────────────────────────┘
```

Escolhas importantes:

- **Um arquivo só.** O site dos convidados inteiro está em `index.html` (cerca de 8 MB). Imagens, modelos e músicas estão embutidos em base64, então o site funciona como um único arquivo estático e carrega tudo de uma vez, sem depender de outros arquivos na Vercel.
- **Músicas dos jogos** ficam em scripts `window.FG_MUSICA`, `window.RUA_MUSICA`, `window.QUIZ_MUSICA` e `window.BOXE_MUSICA` perto do fim do `index.html`. As funções `musWant()` e `musSync()` escolhem a faixa de cada tela.
- **Modelos 3D em blocos.** Gi, macacos, bichinhos, carros e cenário são montados com caixas no código (construtor `Mg`), sem arquivos de modelo externos.
- **Lógica sensível no servidor.** Entrada, marcações do bingo, pontuações, quiz e votos passam por funções RPC no Postgres, e o cliente não grava direto nas tabelas.
- **Painel separado.** O painel saiu do site dos convidados e vive só em `admin.html`, publicado em outro endereço. Ele também trata o retorno do login do Spotify (a URI de redirecionamento é a raiz do site do painel).

## Backend no Supabase

**Tabelas** (prefixo `bingo_`): `bingo_game`, `bingo_players`, `bingo_scores`, `bingo_photos`, `bingo_gallery`, `bingo_gallery_comments`, `bingo_mural`, `bingo_songs`, `bingo_gi_playlist` e `bingo_boxe_lutas`.

**Funções RPC usadas pelos convidados:** `bingo_enter`, `bingo_leave`, `bingo_card_open`, `bingo_mark`, `bingo_score`, `bingo_message`, `bingo_message_sent`, `bingo_quiz_get`, `bingo_quiz_submit`, `bingo_quiz_mine`, `bingo_gallery_mine`, `bingo_gallery_vote`, `bingo_gallery_stats`, `bingo_gallery_comment`, `bingo_gallery_comment_mine_delete`, `bingo_mural_ticket`, `bingo_mural_add`, `bingo_mural_mine_delete`, `bingo_song_set`, `bingo_song_mine_delete` e `bingo_boxe_result`.

**Funções RPC do painel** (exigem o PIN): `bingo_pin_ok`, `bingo_admin`, `bingo_quiz_admin`, `bingo_messages_list`, `bingo_set_birth`, `bingo_song_delete`, `bingo_mural_delete` e `bingo_gallery_comment_delete`.

**Realtime:** canal `hub` (estado da festa para os convidados), `painel` (avisos ao organizador), `boxe-lobby` (quem quer lutar) e `boxe-luta-<id>` (os golpes de cada luta entre os dois celulares).

**Storage:** bucket `mural` com as fotos do mural da festa.

**Edge Function:** `spotify-search` busca faixas por nome ou pelo id do link e devolve os resultados ao site dos convidados.

## Design

### Identidade
Tom de festa afetuosa e divertida: papel creme, vermelho de laço, letras manuscritas para a Gi e fonte pixelada para os jogos. O ícone do app usa a arte da Festa da Gi.

### Cores (tema padrão)

| Token | Cor | Uso |
| --- | --- | --- |
| `--sky` | `#F7F2E9` | Fundo creme (também a cor do tema do PWA e da barra no Android) |
| `--ground` | `#E2D5C0` | Chão e superfícies secundárias |
| `--accent` | `#C8423B` | Botões e destaques (vermelho da festa) |
| `--ink` | `#1D2433` | Texto |
| `--muted` | `#566079` | Texto secundário |
| `--good` / `--bad` / `--warn` | `#147A52` / `#B3261E` / `#9A4D00` | Acerto, erro e aviso |
| `--sun` | `#FFC21A` | Detalhes amarelos |

Cada mundo do bingo (Festa, Campo, Praia, Neve, Deserto e Doce) tem sua paleta de dia e de noite, e o modo escuro troca o conjunto inteiro de tokens.

### Tipografia

| Fonte | Onde |
| --- | --- |
| **Sacramento** | "Happy Birthday" na tela inicial |
| **Caveat** | Títulos manuscritos e o nome da Gi |
| **Nunito** | Texto das telas dos jogos e do bingo |
| **Pixelify Sans** | Títulos e placares dos jogos |
| **Playfair Display itálica** | Perguntas do quiz e anos da linha do tempo |
| **Archivo** | Texto do visual principal (rótulos e etiquetas em caixa alta) |

### Princípios
- **Celular primeiro:** tudo é pensado para uma mão, com toques e arrastes grandes e vibração nos acertos e batidas.
- **Ao vivo:** fotos, dedicatórias, lobby do boxe e sorteio do bingo aparecem para todo mundo na hora.
- **3D em blocos:** personagens e cenários de caixas, com sombras, céu em cúpula que se funde à neblina no horizonte e modo noite com estrelas.
- **Animações leves:** escrita em gradiente, taça e bolo balançando, "!" pulsando e confete.

## Estrutura do repositório

```
.
├── index.html             Site dos convidados (telas, jogos, músicas e imagens embutidas)
├── admin.html             Painel do organizador (site separado)
├── manifest.webmanifest   Manifesto do PWA
├── icon-192.png           Ícone do app
├── icon-512.png           Ícone do app (alta resolução)
├── convite/
│   └── index.html         Link do convite: Android baixa o APK, os outros abrem o site
└── android/
    ├── AndroidManifest.xml  Pacote br.festadagi.app, versão 1.1
    └── FestaActivity.java   Abre o site em Custom Tabs com a cor creme da festa
```

## Como rodar e publicar

### Rodar localmente
Não há dependências nem build. Basta servir a pasta:

```bash
python3 -m http.server 8000
# convidados: http://localhost:8000/
# painel:     http://localhost:8000/admin.html
```

O site precisa de internet para falar com o Supabase e carregar Three.js, supabase-js e as fontes.

Parâmetros úteis: `?noite=1` ou `?noite=0` forçam o modo noite ou dia em Fuja dos macacos e Atravesse a rua.

### Publicar na Vercel
São dois sites, publicados por upload de `.zip`:

1. **Convidados** (`festa-da-gi-convidados.zip`): todos os arquivos do repositório **menos** `admin.html`. Publicado em https://festagiovana2.vercel.app/.
2. **Painel** (`festa-da-gi-admin.zip`): só o `admin.html`, renomeado para `index.html`, publicado em outra conta da Vercel. A URI de redirecionamento do app do Spotify tem que ser a raiz desse site.

### App Android
O APK é só um atalho: abre https://festagiovana2.vercel.app/ em Custom Tabs com a barra creme da festa. Se não houver navegador, mostra uma mensagem pedindo para ativar um. A versão 1.1 está na release `android-v1.1.0`, e o link do `convite/` entrega o APK para quem abre no Android.

## Histórico

| PR | O que entrou |
| --- | --- |
| Início | Site da festa com bingo ao vivo, PWA instalável, app Android e convite |
| — | Músicas, melhorias nos jogos e sorteio das perguntas do quiz; pontuação do quiz por tempo |
| — | Aba Playlist da Gi e menu "Dedique uma música para a Gi" |
| #11 | Boxe dos macacos: lobby ao vivo e luta entre dois celulares |
| #12 | Boxe 2: toque para socar, arraste para esquivar e ringue novo |
| #13 | Música própria do Boxe no lobby e na luta |
| #14 | Boxe 3: braços sem atravessar o corpo, plateia, iluminação, luvas e juíza |
| #15 | Painel envia as dedicatórias para a playlist "Aniversário da Gi" no Spotify |
| #16 | Modo noite, animações da tela inicial, fonte do quiz, boxe em tela cheia, céu em cúpula e sombras |
| #17 | Painel do organizador vira um site à parte |

---

Feito com carinho para a Gi. 🎂
