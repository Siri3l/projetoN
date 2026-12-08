# NDeCê no Android e no navegador

## Navegador

1. Na raiz do projeto, crie `build/web/`.
2. Exporte o perfil **Web Mobile** para `build/web/jogo.html`.
3. Copie [`distribution/web/index.html`](web/index.html) para `build/web/index.html`.

Para testar no computador, execute `python -m http.server 8000 --directory build/web` na raiz do projeto e abra `http://localhost:8000`. Para disponibilizar o jogo no celular, publique juntos os arquivos de `build/web/` em uma hospedagem HTTPS. O navegador precisa oferecer WebGL 2. No celular, vire a tela na horizontal e toque em **Jogar**.

Toque nas cartas para escolher. Na ginástica, também é possível arrastar uma carta até um espaço. No Parquinho, segure a seta para andar e toque na seta para cima com o outro dedo para pular. A personalização e as preferências ficam no armazenamento do navegador daquele endereço.

Para exportar pela linha de comando, use `godot --headless --editor --import` e depois `godot --headless --export-release "Web Mobile"`, com o diretório de saída já criado.

## Android

O perfil **Android** exporta para `build/release/NDeCe-Android.apk`. Transfira o APK assinado para o celular e toque nele para instalar.

Para exportar uma atualização pelo Godot, aumente o código da versão e selecione em **Keystore → Release** a mesma chave usada na versão anterior. Guarde a chave e as credenciais em `private/`, fora do Git.
