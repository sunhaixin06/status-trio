# Status Trio DIY

[English](README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · **Português (Brasil)** · [Русский](README.ru.md)

Status Trio DIY é um monitor de estado nativo do macOS baseado no Status Trio. A branch `diy/tech-bold` troca o layout circular por uma faixa compacta. Mostre bateria, conexão, volume ou métricas de hardware na barra de menus, no Dock ou nos dois.

![Três layouts DIY em modo claro, escuro, com bateria fraca e sem conexão, e no mudo](screenshots/status-trio-diy-layouts.png)

## Layouts e leituras

Em **Ajustes → Ícone do app → Aparência geral**, compare os três layouts nos modos claro e escuro. A prévia simula o estado normal, carregamento, mudo e bateria fraca sem conexão, sem mudar o estado real do Mac.

| Layout | O que mostra |
| --- | --- |
| **Linha compacta** | Bateria, conexão e indicador à direita, em linha e sem contorno. |
| **Três células** | Uma cápsula agrupa os três indicadores, com linhas finas entre eles. |
| **Duas cápsulas de conexão** | A bateria fica em uma cápsula; a conexão e o indicador à direita dividem a outra. Mostra a banda do Wi-Fi ou a indicação LAN quando disponível. |

- **Arco superior:** bateria do Mac, bateria dos AirPods ou uma métrica de hardware. A leitura dos AirPods depende do dispositivo e da permissão; é possível selecionar uma fonte alternativa.
- **Ícone central:** rede, dispositivo Bluetooth, fonte de entrada atual, porcentagem da bateria, potência em watts ou estado de carregamento.
- **Indicador inferior:** volume, Wi-Fi, bateria, métrica de hardware personalizada ou oculto. Escolha quatro pontos, uma barra horizontal ou uma vertical. Métricas personalizadas mostram valor, unidade e indicador, sem ícone extra. **Tamanho da leitura** ajusta o texto entre 85% e 120%.
- **Aparência:** ajuste o tamanho do ícone e a espessura do indicador. A animação do raio de carregamento pode ser ativada separadamente para a barra de menus e o Dock.

Clique no ícone para abrir o painel com detalhes da bateria, fluxo de energia, rede, Bluetooth, áudio, brilho e monitoramento de hardware. Esta versão acrescenta a porcentagem de pressão da memória quando disponível, a classificação de consumo dos apps nos últimos 60 segundos (com atribuição à GPU quando compatível) e o IP local sem permissão de Localização. O nome da rede Wi-Fi ainda pode exigir essa permissão.

## Posição do ícone principal

Ajustes → Ícone do app → Ícone principal → Aparência → **Posição do ícone principal** define o que a posição da barra de menus, que normalmente mostra o ícone principal, exibe: o ícone principal (padrão), nada, ou um dos seus anéis no lugar dele.

- **Oculto** remove a posição sem deixar área clicável ou focalizável; os demais anéis mantêm posição, ordem e interruptores.
- **Um anel** desenha a cena dele nessa posição enquanto o anel mantém o próprio item, então um anel já desativado pode servir de substituto.
- Se o anel for excluído ou voltar a ser texto, a posição retorna ao ícone principal; escolher Oculto nunca reverte.

## Instalar a versão local DIY

O pacote local verificado é **1.13.1 (build 138) para Apple Silicon**. Abra `Status-Trio-DIY-1.13.1-138-arm64.dmg` e arraste **Status Trio DIY.app** para **Aplicativos**. O identificador do pacote é `local.statustrio.diy.status-strip`, diferente do original.

- O pacote tem assinatura ad hoc e não foi notarizado pela Apple. Os controles de energia que exigem o auxiliar privilegiado não funcionam com essa assinatura.
- O pacote DIY desativa as atualizações automáticas do projeto original e a telemetria de produção. O Homebrew e as versões oficiais instalam Status Trio, não DIY.
- O alvo de implantação é o macOS 13 e foi conferido no binário. A execução no Ventura ainda não foi validada.
- Download: [versões do Gitee](https://gitee.com/sidney_admin/status-trio-diy/releases) · [GitHub Releases](https://github.com/sunhaixin06/status-trio/releases)

## Compilar e verificar

São necessários o Swift 6 e o SDK do macOS 26 ou posterior. Para compilar o auxiliar de bateria do celular a partir do código-fonte, instale `autoconf`, `automake`, `libtool` e `pkg-config`. Consulte as [instruções de compilação](Support/MobileBatteryHelper/ThirdPartyNotices/NOTICE.md).

```bash
git clone --branch diy/tech-bold https://github.com/sunhaixin06/status-trio.git status-trio-diy
# Gitee mirror: git clone --branch diy/tech-bold https://gitee.com/sidney_admin/status-trio-diy.git status-trio-diy
cd status-trio-diy
bash scripts/verify-local.sh full
bash scripts/package-diy.sh 138 ./dist/diy
```

O script gera o pacote para a arquitetura do Mac sem abrir, instalar ou publicar o app. O número do build deve ser maior que o de `Support/Info.plist`. Se o DMG já existir, use outro número ou diretório. Para alterações só na documentação, execute `bash scripts/verify-local.sh docs`.

O build 138 integra o `main` do projeto original (`8623e5ea8`) em `diy/tech-bold` arquivo por arquivo, mantendo a faixa de status DIY em vez de substituir a branch. Passaram os 5304 testes Swift, o `verify-local.sh full`, a compilação Release, os contratos do pacote e a montagem do DMG em modo somente leitura. A interface visível e os acessórios físicos não foram testados. O `scripts/release-gitee.sh` empacota, envia para os dois espelhos e publica uma versão no Gitee em uma etapa; ele lê `GITEE_TOKEN` do ambiente.

## Projeto original e licença

O Status Trio original foi criado por [lingyired](https://github.com/lingyired). As versões oficiais e as capturas anteriores são do [projeto original](https://github.com/lingyired/status-trio).

Copyright 2026 lingyired. Licença [Apache-2.0](LICENSE). Consulte [NOTICE](NOTICE) e as [licenças de terceiros](docs/legal/third-party-licenses.md).
