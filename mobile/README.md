# Projeto N para celular

A pasta `web` mantém a página inicial. Exporte o perfil **Web Mobile** para gerar o jogo nessa pasta. Sirva todos os arquivos juntos em uma hospedagem estática com HTTPS. O endereço da pasta abre a tela inicial pelo `index.html`. No celular, vire a tela na horizontal e toque em **Jogar**.

Para testar no computador com Python, execute `python -m http.server 8000 --directory web` a partir desta pasta e abra `http://localhost:8000`. No celular, use o endereço HTTPS da hospedagem. O Godot exige um contexto seguro e WebGL 2.

Toque nas cartas para escolher. Na ginástica, também é possível arrastar uma carta até um espaço. No Parquinho, segure a seta para andar e toque na seta para cima com o outro dedo para pular. A personalização e as preferências ficam no armazenamento do navegador daquele endereço.

Edite o `project.godot` na raiz do repositório, o mesmo usado pelo Windows. As cenas, artes, áudios e traduções são compartilhados. A partir da raiz, execute `godot --headless --editor --import` e `godot --headless --export-release "Web Mobile"`. O perfil grava em `mobile/web/` e preserva a página de entrada `index.html`.

## Android

O APK é um produto de distribuição. O perfil **Android** permite escolher o destino no Godot. Transfira o APK assinado para o celular e toque nele para instalar.

Para exportar uma atualização pelo Godot, aumente o código da versão e selecione em **Keystore → Release** a mesma chave usada na versão anterior. Guarde a chave e as credenciais em local privado e fora do Git.
