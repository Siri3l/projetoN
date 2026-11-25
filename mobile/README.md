# Projeto N para celular

A pasta `web` contém o jogo exportado. Sirva essa pasta em uma hospedagem estática com HTTPS, mantendo todos os arquivos juntos. O endereço da pasta abre a tela inicial pelo `index.html`. No celular, vire a tela na horizontal e toque em **Jogar**. O primeiro carregamento transfere cerca de 70 MB antes da compressão do servidor.

Para testar no computador com Python, execute `python -m http.server 8000 --directory web` a partir desta pasta e abra `http://localhost:8000`. No celular, use o endereço HTTPS da hospedagem. O Godot exige um contexto seguro e WebGL 2.

Toque nas cartas para escolher. Na ginástica, também é possível arrastar uma carta até um espaço. No Parquinho, segure a seta para andar e toque na seta para cima com o outro dedo para pular. A personalização e as preferências ficam no armazenamento do navegador daquele endereço.

Edite o `project.godot` na raiz do repositório, o mesmo usado pelo Windows. As cenas, artes, áudios e traduções são compartilhados. A partir da raiz, execute `godot --headless --editor --import` e `godot --headless --export-release "Web Mobile"`. O perfil grava em `mobile/web/` e preserva a página de entrada `index.html`.

## Android

O instalador de teste está em `android/ProjetoN.apk`. Transfira esse arquivo para o celular e toque nele para instalar. O jogo inclui os recursos no próprio APK.

Para exportar uma atualização pelo Godot, use o perfil **Android**, aumente o código da versão e selecione a mesma chave de teste em **Keystore → Release**. O arquivo local é `assinatura-local/teste.p12`, o alias é `androiddebugkey` e a senha de teste é `android`. Essa chave fica fora do Git. Guarde uma cópia para poder atualizar a instalação de teste.
