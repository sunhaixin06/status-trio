# Status Trio DIY

[English](README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · **Español** · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md)

Status Trio DIY es una aplicación nativa de macOS para consultar el estado del sistema, basada en Status Trio. La rama `diy/tech-bold` sustituye el diseño circular por una tira compacta. Muestra la batería, la conexión, el volumen o métricas de hardware en la barra de menús, en el Dock o en ambos.

![Los tres diseños DIY en modo claro, oscuro, con batería baja y sin conexión, y en silencio](screenshots/status-trio-diy-layouts.png)

## Diseños y lecturas

En **Ajustes → Icono de la app → Apariencia general** se comparan los tres diseños en modo claro y oscuro. La vista previa muestra el estado normal, la carga, el silencio y la batería baja sin conexión, sin cambiar el estado real del Mac.

| Diseño | Qué muestra |
| --- | --- |
| **Fila compacta** | Batería, conexión e indicador derecho en una sola fila, sin marco. |
| **Tres celdas** | Una cápsula agrupa las tres lecturas, separadas por líneas finas. |
| **Dos cápsulas de conexión** | La batería ocupa una cápsula; la conexión y el indicador derecho comparten la otra. Muestra la banda Wi-Fi o la etiqueta LAN si está disponible. |

- **Arco superior:** batería del Mac, batería de los AirPods o una métrica de hardware. La lectura de los AirPods depende del dispositivo y del permiso; se puede elegir una fuente de respaldo.
- **Icono central:** red, dispositivo Bluetooth, fuente de entrada actual, porcentaje de batería, potencia en vatios o estado de carga.
- **Indicador inferior:** volumen, Wi-Fi, batería, una métrica de hardware personalizada u oculto. Puede mostrar cuatro puntos, una barra horizontal o una vertical. Las métricas personalizadas muestran el valor, la unidad y el indicador sin un icono adicional. **Tamaño de lectura** ajusta el texto del 85 al 120 %.
- **Apariencia:** ajusta el tamaño del icono y el grosor del indicador. La animación del rayo de carga se activa por separado para la barra de menús y el Dock.

Haz clic en el icono para abrir el panel con detalles de batería, flujo de energía, red, Bluetooth, audio, brillo y métricas de hardware. Esta versión añade el porcentaje de presión de memoria cuando está disponible y una clasificación del consumo de las apps durante los últimos 60 segundos, con atribución a la GPU si se admite. La IP local se muestra sin permiso de Localización; el nombre de la red Wi-Fi aún puede requerirlo.

## Instalar la compilación local DIY

El paquete local verificado es **1.12.0 (compilación 121) para Apple Silicon**. Abre `Status-Trio-DIY-1.12.0-121-arm64.dmg` y arrastra **Status Trio DIY.app** a **Aplicaciones**. Su identificador `local.statustrio.diy.status-strip` es distinto del de la aplicación original.

- El paquete tiene firma ad hoc, sin notarización de Apple. Los controles de energía que requieren el asistente con privilegios no funcionan con esta firma.
- El paquete DIY desactiva las actualizaciones automáticas del proyecto original y la telemetría de producción. Homebrew y las publicaciones oficiales instalan Status Trio, no DIY.
- El objetivo de despliegue es macOS 13 y se verificó en el binario. Falta la prueba de ejecución en Ventura.

## Compilar y verificar

Se requieren Swift 6 y el SDK de macOS 26 o posterior. Para compilar desde cero el asistente de batería del teléfono, instala `autoconf`, `automake`, `libtool` y `pkg-config`; consulta las [notas de compilación](Support/MobileBatteryHelper/ThirdPartyNotices/NOTICE.md).

```bash
git clone --branch diy/tech-bold https://github.com/sunhaixin06/status-trio.git status-trio-diy
cd status-trio-diy
bash scripts/verify-local.sh full
bash scripts/package-diy.sh 121 ./dist/diy
```

El script genera un paquete para la arquitectura del Mac sin abrir, instalar ni publicar la aplicación. El número de compilación debe ser mayor que el de `Support/Info.plist`. Si el DMG ya existe, elige otro número o directorio. Para cambios exclusivamente de documentación, ejecuta `bash scripts/verify-local.sh docs`.

La compilación 121 integra el `main` del proyecto original (`bfd2653`) en `diy/tech-bold` archivo por archivo, conservando la franja de estado DIY en lugar de reemplazar la rama. Pasaron las 1444 pruebas Swift, `verify-local.sh full`, la compilación Release, los contratos del paquete y el montaje del DMG en modo de solo lectura. No se probaron la interfaz visible ni los accesorios físicos.

## Proyecto original y licencia

Status Trio fue creado por [lingyired](https://github.com/lingyired). Las publicaciones oficiales y las capturas antiguas corresponden al [proyecto original](https://github.com/lingyired/status-trio).

Copyright 2026 lingyired. Licencia [Apache-2.0](LICENSE); consulta [NOTICE](NOTICE) y las [licencias de terceros](docs/legal/third-party-licenses.md).
