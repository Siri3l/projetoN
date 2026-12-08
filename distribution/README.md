# Distribuição pública do NDeCê

O repositório reúne o projeto editável do Godot, os recursos usados pelo jogo e os testes. Instaladores e arquivos Web são resultados de compilação. Use os [Releases do GitHub](https://github.com/Siri3l/projetoN/releases) para versões revisadas.

## Compilar para Windows

No GitHub, abra **Actions → Windows build → Run workflow**. O fluxo usa o Godot 4.7.2 oficial, verifica os downloads, roda os testes do menu e da memória e monta um pacote Windows x86-64. No computador, execute `pwsh -File distribution/Build-Windows.ps1`. O resultado fica em `build/public-preview/windows/package/`.

O envio do pacote como artefato do Actions está desmarcado por padrão. Marque **Upload the Windows package after reviewing its assets and licenses** quando os recursos do pacote estiverem autorizados para distribuição pública. Use somente a pasta `package/` para preparar o Release. A pasta `work/` guarda arquivos de compilação locais.

## Exportar pelo editor

Instale os modelos oficiais do Godot 4.7.2 e crie as pastas de destino antes de abrir **Projeto → Exportar**. Um arquivo vazio `build/.gdignore` mantém os resultados da exportação fora da árvore de recursos do editor.

| Perfil | Saída padrão |
| --- | --- |
| NDeCê (Windows) | `build/release/NDeCe-Windows.exe` |
| Linux x86_64 | `build/release/NDeCe-Linux.x86_64` |
| macOS Universal | `build/release/NDeCe-macOS.zip` |
| Android | `build/release/NDeCe-Android.apk` |
| Web Mobile | `build/web/jogo.html` |

O [guia para Android e navegador](MOBILE.md) explica a assinatura de atualizações do APK e a preparação da página inicial da Web.

## Separar materiais de trabalho

Mantenha originais, planilhas, registros de exportação, arquivos de teste e materiais particulares em `private/`, que o Git ignora. Mantenha chaves de assinatura e senhas em local privado. As opções de exportação excluem testes, arquivos temporários, versões geradas e a pasta privada.

Arquivos removidos da versão atual podem continuar no histórico do Git. Conferir as versões antigas faz parte da revisão antes de compartilhar dados sensíveis.

## Preparar a candidatura à SignPath

1. Resolva no [inventário de licenças](../docs/LICENCAS.md) as permissões dos recursos presentes no pacote.
2. Gere o artefato revisado pelo fluxo do GitHub e publique uma versão de teste gratuita em Releases.
3. Use os links do repositório, da versão pública e da execução do Actions na [candidatura à SignPath](https://signpath.org/apply). A integração da assinatura vem após a aprovação da fundação. [Requisitos do GitHub para builds confiáveis](https://docs.signpath.io/trusted-build-systems/github)
