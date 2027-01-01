<p align="center">
  <a href="README.md">English</a> ·
  <a href="README.zh-Hans.md">简体中文</a> ·
  <a href="README.zh-Hant.md">繁體中文</a> ·
  <a href="README.ja.md">日本語</a> ·
  <strong>Español</strong>
</p>

# network-assistant

<img src="logo.jpg" alt="Icono de Asistente de Red" width="96" align="right" />

**Asistente de Red** es una caja de herramientas Flutter para ingenieros de red centrada en el uso sin conexión: **74 herramientas de red y operaciones**, **34 guías rápidas de comandos sin conexión (4589 comandos)** en 7 áreas y una **base de datos de fabricantes IEEE OUI** integrada. Se distribuye con compilaciones nativas para Windows, Linux, macOS, iOS y Android, con temas oscuro / claro y cinco idiomas de interfaz.

Divide subredes, planifica VLAN, comprueba solapamientos de direcciones, genera pools DHCP y configuraciones de dispositivos o resume rutas nada más abrirlo; también puedes buscar y copiar comandos sin conexión.

## Capturas de pantalla

| **Comandos · 34 guías sin conexión** | **Herramientas · 74 herramientas** | **Ajustes** |
| --- | --- | --- |
| <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/commands-light.png" /><img src="docs/shots/commands.png" width="230" alt="Pantalla de comandos: 34 guías sin conexión y búsqueda" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/tools-light.png" /><img src="docs/shots/tools.png" width="230" alt="Pantalla de herramientas: 74 herramientas por categoría" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/settings-light.png" /><img src="docs/shots/settings.png" width="230" alt="Pantalla de ajustes: apariencia, idioma y valores predeterminados" /></picture> |
| **Calculadora de subredes** | **Solapamiento CIDR** | **Pool DHCP** |
| <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/ip_calc-light.png" /><img src="docs/shots/ip_calc.png" width="230" alt="Resultado de la calculadora de subredes" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/cidr_overlap-light.png" /><img src="docs/shots/cidr_overlap.png" width="230" alt="Informe de solapamiento CIDR" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/dhcp_pool-light.png" /><img src="docs/shots/dhcp_pool.png" width="230" alt="Pool DHCP y generación de configuración" /></picture> |
| **Planificador de VLAN** | **Resumen de rutas** | **Herramienta IPv6** |
| <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/vlan_planner-light.png" /><img src="docs/shots/vlan_planner.png" width="230" alt="Planificador de direcciones VLAN con exportación CSV" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/route_sum-light.png" /><img src="docs/shots/route_sum.png" width="230" alt="Resultado del resumen de rutas" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/ipv6_tool-light.png" /><img src="docs/shots/ipv6_tool.png" width="230" alt="Herramienta de subredes IPv6" /></picture> |

<sub>Capturas de móvil (390×844). En GitHub, cada imagen cambia entre modo oscuro y claro según el tema del sistema.</sub>

## Aspectos destacados

- **74 herramientas de red y operaciones** en 6 categorías: 70 calculan por completo en local o usan tablas integradas; las 4 herramientas en línea llevan la marca ☁.
- **34 guías rápidas de comandos sin conexión** (7 áreas, 4589 comandos) con búsqueda global, búsqueda dentro de cada guía y copia con un toque.
- **Consulta de fabricantes IEEE OUI sin conexión**: más de 59.000 asignaciones MAC integradas, sin necesidad de red.
- **Compilaciones nativas** para Windows, Linux, macOS, iOS y Android; apariencia oscura / clara y cinco idiomas de interfaz.
- Cada herramienta recuerda su última entrada; fija tus favoritas; copia filas individuales o informes completos.

## Descarga

Los paquetes de la versión **v1.4.0** para las cinco plataformas están publicados en [GitHub Releases](https://github.com/freewu/network-assistant/releases/tag/v1.4.0):

- [Windows x64 (zip)](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-windows-x64.zip)
- [Linux x64 (tar.gz)](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-linux-x64.tar.gz)
- [macOS (zip)](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-macos.zip)
- [iOS (sin firmar, zip)](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-ios-unsigned.zip)
- [Android (APK)](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-android.apk)

## Comandos (consulta sin conexión)

La primera pestaña de navegación, **Comandos**, muestra las 34 guías integradas repartidas en 7 áreas de red. Filtra por área, busca comandos y descripciones en todas las guías, abre una guía para recorrer grupos plegables, busca dentro de ella y toca un comando para copiarlo.

| Área | Guías integradas |
| --- | --- |
| Sistema y shell | Linux (sistema / diagnóstico de red / firewall), Windows CMD (diagnóstico de red), `tc` control de tráfico, rendimiento de Linux (CPU / memoria / IO de disco / diagnóstico de red y perfilado con `perf`) |
| Diagnóstico de red y captura de paquetes | `curl`, `nmap`, `tcpdump`, filtros de visualización de Wireshark, `nc` escucha y reenvío de puertos |
| Pruebas de carga y rendimiento | `ab`, `wrk`, `wrk2`, `k6`, `vegeta`, `hey` |
| Contenedores y Kubernetes | Docker, `K8S` (Service / Ingress y diagnóstico), `nerdctl`, `istioctl`, `cilium` |
| Servicios web y balanceo de carga | Nginx, OpenResty, APISIX, Traefik, HAProxy, Keepalived |
| Seguridad y certificados | `openssl`, `certbot`, `ssh-keygen` |
| Virtualización y gestión fuera de banda | `virsh` (KVM), ESXi `esxcli`, XenServer `xe`, `ipmitool`, `racadm` |

- Los datos se exportan en tiempo de compilación a `assets/db/commands.json` con `tool/export_commands.py` y se cargan totalmente sin conexión en tiempo de ejecución, sin dependencias de base de datos.
- 34 guías / 7 áreas / 4589 comandos; las guías completas de red incluyen «Combinaciones habituales» y «Preguntas frecuentes».
- Toca una fila de comando o su icono de copia para copiarlo con un aviso; el desplegable de área y la búsqueda se pueden combinar.

## Herramientas (74)

La pestaña **Herramientas** presenta las 74 herramientas como una lista de aplicaciones: ábrela y úsala al instante. 70 herramientas calculan únicamente en local o usan tablas integradas; cuatro necesitan conexión y llevan la marca ☁: **geolocalización IP, consulta DNS, consulta WHOIS y diagnóstico de red**. La página agrupa las herramientas en seis categorías con filtro desplegable y búsqueda.

### Direcciones y subredes (15)

| Herramienta | Qué hace |
| --- | --- |
| **Calculadora de subredes** | Red, broadcast y hosts utilizables |
| **División de subredes** | Divide una red en subredes iguales |
| **Planificador VLSM** | Asigna subredes de mayor a menor |
| **Tabla de subredes** | Todos los prefijos para una IP |
| **Conversor de máscaras** | Máscara, comodín y CIDR |
| **Detector de solapamiento** | Detecta subredes que se solapan |
| **Planificador DHCP** | Excluye IP fijas y genera configuración |
| **Herramienta IPv6** | Comprimir, expandir y subredes |
| **Inspector de IP** | Privada, loopback, multicast |
| **Ordenar IP** | Ordena y elimina duplicados |
| **Protocolos IP** | TCP 6, UDP 17, ICMP 1… |
| **Conversor de MAC** | Formatos y EUI-64 |
| **Fabricante por MAC** | Consulta el fabricante IEEE y su dirección |
| **Calculadora de máscara comodín** | Convierte máscara, comodín y CIDR |
| **Planificador IPAM** | Gestiona asignaciones, detecta solapamientos y busca la siguiente subred |

### Enrutamiento y conmutación (8)

| Herramienta | Qué hace |
| --- | --- |
| **Sumarización de rutas** | Combina rutas en un resumen |
| **Distancia administrativa** | Preferencia Huawei y AD Cisco |
| **Planificador VLAN** | Subredes y puertas de enlace por VLAN |
| **Comprobador de VLAN** | Qué significa 1 - 4094 |
| **Panel de velocidad y dúplex** | Marca puertos half-duplex y con velocidad incorrecta |
| **Verificador de AS** | Valida rangos AS, públicos/privados y genera config BGP |
| **Asistente de ACL** | Convierte reglas ACL, detecta conflictos y genera configuración |
| **Generador de configuración de rutas** | Genera plantillas de configuración para Cisco, Huawei y H3C |

### Diagnóstico y consultas (8)

| Herramienta | Qué hace |
| --- | --- |
| **Conversor de ancho de banda** | bps y B/s, y tiempo de transferencia |
| **Ancho de banda-retardo** | BDP = ancho de banda × RTT |
| **Geolocalización IP ☁** | País, ciudad, ISP y ASN |
| **Consulta DNS ☁** | Registros A / AAAA / MX / TXT por DoH |
| **Servidores DNS** | DNS públicos y de operadores |
| **Consulta WHOIS ☁** | Registrador, estado y caducidad |
| **Diagnóstico de red ☁** | Sonda TCP, escaneo de puertos y velocidad |
| **Verificador de registros DNS** | Valida registros de zona y detecta conflictos CNAME y duplicados |

### Protocolos y visualización (8)

| Herramienta | Qué hace |
| --- | --- |
| **Máscara en binario** | Expande un CIDR en 32 bits y cambia el prefijo |
| **Máscara en recta numérica** | Mira cómo los bits de máscara dividen la red |
| **Bits de subred** | Visualiza cada bit de una dirección IPv4/IPv6 |
| **Espacio de direcciones CIDR** | Dibuja subredes como bloques y detecta solapamientos |
| **Trazador de rutas** | Dibuja la ruta de reenvío con coincidencia de prefijo más largo |
| **Aislamiento VLAN** | Organiza puertos y troncales en dominios de difusión |
| **Fragmentación MTU** | Simula la fragmentación IPv4 y el bit DF |
| **Cabeceras de paquete** | Desglosa cabeceras IPv4/TCP/UDP con checksum en vivo |

### Operación de sistemas (27)

| Herramienta | Qué hace |
| --- | --- |
| **Permisos chmod** | Genera comandos chmod y convierte modos numéricos y simbólicos |
| **Calculadora umask** | Convierte umask a permisos, octal ↔ rwx y comandos chmod |
| **Pronóstico de disco** | Estima cuándo alcanza el umbral o se llena y la ampliación necesaria |
| **Generador fstab** | Edita y valida entradas de /etc/fstab con comandos listos |
| **Generador Sysctl** | Elige parámetros del kernel y genera configuración y comandos |
| **Generador de unidades Systemd** | Genera archivos .service y comandos de instalación |
| **Filtro de palabras dmesg** | Filtra y resalta registros del kernel y genera comandos |
| **Planificador LVM** | Calcula capacidad del VG por discos y PE, divide LVs y genera comandos |
| **Calculadora de almacenamiento NVR** | Estima la capacidad de grabación y discos según el bitrate |
| **Planificador de cuotas** | Estima capacidad e inodos y genera comandos de cuota |
| **Calculadora de capacidad RAID** | Calcula capacidad útil, sobrecarga y tolerancia por nivel RAID |
| **Analizador lsblk** | Reconstruye la estructura de discos y detecta dispositivos sin montar o formatear |
| **Reglas de control de tráfico tc** | Genera comandos HTB / TBF / netem para limitar ancho de banda y simular redes |
| **Calculadora de ventana de respaldo y RPO/RTO** | Estima ventana de respaldo, RPO/RTO real, cadena de restauración y retención según datos, política, ancho de banda y compresión/deduplicación |
| **Estimador de IOPS de disco / rendimiento RAID** | Estima IOPS aleatorias, ancho de banda secuencial, penalización de escritura y reconstrucción según disco, nivel RAID y lecturas/escrituras |
| **Estimador de capacidad y retención de logs** | Estima almacenamiento, nodos y shards de ES y genera configuraciones ILM / logrotate / Loki |
| **Planificador de recursos de nodos y Pods de K8s** | Estima Pods programables por nodo, nodos necesarios y utilización, y genera el YAML de Deployment |
| **Calculadora de capacidad de almacenamiento de Prometheus** | Estima el disco TSDB y la tasa de escritura desde series activas, intervalo de scrape y días de retención; genera parámetros de arranque, reglas de alerta y comandos de análisis |
| **Calculadora de concurrencia y ancho de banda del servidor** | Estima QPS, conexiones concurrentes y ancho de banda a partir de PV diarios, factor pico, tiempo y tamaño de respuesta; sugiere servidores y ajustes de Nginx/Tomcat |
| **Analizador de salida de ss / netstat** | Pega la salida de ss o netstat para analizar puertos en escucha, estados de conexión y procesos, señalando riesgos de exposición y conexiones anómalas |
| **Generador de tabla de planificación de puertos** | Organiza el plan de puertos por servicio, protocolo, rango, nodo y exposición; detecta conflictos y riesgos públicos; exporta Markdown / CSV |
| **Planificador Swap / ulimit** | Planifica Swap y swappiness según RAM y escenario, calcula nofile/nproc desde la concurrencia y genera sysctl, limits.conf y systemd |
| **Generador de Docker daemon.json** | Genera visualmente /etc/docker/daemon.json con data-root, rotación de logs, pools de direcciones, espejos y seguridad, más validación y comandos de diagnóstico |
| **Generador de reglas auditd** | Genera /etc/audit/rules.d/audit.rules con controles globales, watches, llamadas al sistema y comandos privilegiados |
| **Generador de configuración TLS** | Genera configuración TLS moderna para Nginx / Apache con protocolos, cifrados, HSTS, OCSP, HTTP/2, mTLS y comandos de verificación |
| **Generador de IP estática Netplan** | Genera YAML de Netplan para Ubuntu / Debian con múltiples NIC, doble pila, rutas estáticas y comandos de despliegue |
| **Generador Bond / Bridge / VLAN** | Genera configuraciones de Bond, Bridge y VLAN en formatos nmcli, netplan, ifcfg y systemd-networkd |

### Seguridad y configuración (8)

| Herramienta | Qué hace |
| --- | --- |
| **Generador de sshd_config** | Genera fragmentos sshd_config seguros con validación y comandos de recarga |
| **Generador de configuración nginx** | Genera configuraciones vhost y comandos de despliegue por escenario |
| **Generador htpasswd** | Genera líneas de autenticación básica bcrypt / apr1 / SHA1 sin conexión |
| **Reglas de iptables** | Analiza reglas de firewall y genera comandos, scripts y escenarios comunes |
| **Generador de claves SSH** | Genera pares Ed25519 / RSA / ECDSA y huellas SHA256 localmente |
| **Generador de configuración de fail2ban** | Genera jail.local a partir de jails sshd / Nginx y política de bloqueo, con análisis de riesgos y comandos de desbloqueo |
| **Generador de reglas de firewall (iptables / nftables)** | Genera scripts de firewall listos para ejecutar según política, límite SSH y reglas de permiso, con riesgos y persistencia |
| **Generador de configuración sudoers** | Genera fragmentos /etc/sudoers.d según usuario/grupo, hosts y comandos permitidos, con riesgos y validación |

- Cada herramienta recuerda su última entrada (clave `tool.<id de herramienta>`, un pequeño JSON); se guarda al salir de la página y 400 ms después de dejar de escribir.
- Las herramientas con pestañas tienen una pestaña predeterminada configurable en Ajustes: conversor de máscaras, conversor de ancho de banda, pool DHCP, diagnóstico de red y reglas iptables.
- Las herramientas en línea solo envían solicitudes HTTPS (`HttpClient` de `dart:io`) y sondas TCP Socket.
- Los datos de fabricantes MAC proceden del registro IEEE OUI (`https://standards-oui.ieee.org/`), generados por `tool/export_oui.py` e integrados sin conexión.
- Las filas de resultado tienen un botón de copiar a la derecha; los resultados por lotes permiten copiar todas las filas o copiar un informe.
- Fija una herramienta o un manual de comandos con el icono de chincheta en la esquina superior derecha; la cantidad se ajusta en Ajustes (2–5, 3 por defecto) y se cuenta por separado para herramientas y manuales.
- La página de herramientas agrupa en seis categorías, ofrece filtro desplegable y búsqueda por nombre, descripción y categoría, con estado vacío y «Limpiar búsqueda». Las herramientas se abren dentro del `Navigator` anidado de la pestaña Herramientas, por lo que la navegación inferior permanece visible y Atrás vuelve a la lista.

## Ajustes

- Apariencia: seguir el sistema / claro / oscuro.
- Idioma: 简体中文、繁體中文、English、日本語、Español (la interfaz, las herramientas y las páginas de comandos cambian al instante).
- Valores predeterminados de herramientas: pestaña inicial de cada una de las cinco herramientas con pestañas.
- Bandeja del sistema (solo escritorio de Windows): activa «Minimizar a la bandeja al cerrar» para que el botón cerrar oculte la ventana en la bandeja mientras la app sigue ejecutándose; el icono de la bandeja y el menú contextual dibujado a medida siguen el modo de visualización claro / oscuro, un clic restaura la ventana y el menú permite mostrar / ocultar, cambiar idioma y modo de visualización o salir.
- Datos de comandos: cantidad de guías / comandos, fecha de generación y origen de los datos.
- Acerca de: versión y enlace al repositorio (copia con un clic); los títulos de ventana de escritorio añaden la versión (p. ej. «Asistente de Red 1.4.0»).
- Los ajustes se guardan solo en este dispositivo: `%APPDATA%\network-assistant\settings.json` en Windows y `~/.config/network-assistant/settings.json` en el resto.

## Desarrollo

El proyecto se gestiona con justfile; las operaciones habituales pasan por `just` (en WSL cambia automáticamente a rutas de Windows mediante `cmd.exe`):

```bash
just            # lista todas las recetas
just check      # formato + análisis estático + todas las pruebas (obligatorio antes de commit)
just test       # todas las pruebas; just test-tools / test-commands / test-core / test-widget
just dev        # depuración en la plataforma de escritorio actual: Windows → windows, macOS → macos
just run        # ejecución local; windows / linux / macos / ios / android eligen plataforma
just icons      # regenera los iconos de las cinco plataformas desde logo.jpg
just build-windows / build-linux / build-macos / build-ios / build-apk
just site       # vista previa local del sitio (docs/index.html, puerto 8766)
```

- Flutter 3.47 / Dart 3.13.
- Todos los cálculos de red están en `lib/core/` (Dart puro, independiente de Flutter y con pruebas unitarias): `ipv4.dart`, `ipv6.dart`, `number_format.dart`, `template.dart`.
- Consulta de comandos: modelos en `lib/models/command_models.dart`, carga y búsqueda en `lib/services/command_store.dart` (`assets/db/commands.json`) y páginas en `lib/ui/commands/`.
- Un directorio por herramienta en `lib/ui/tools/<id>/`: `defined.dart` (`ToolInfo`: id, icono, color, categoría, constructor de página), `<tool>_lang.dart` (nombre y descripción en cinco idiomas), `<tool>_strings.dart` (mapa de textos de la página), `<tool>_page.dart` (monta componentes compartidos); los cálculos y datos viven en `<tool>.dart`. Registra las herramientas nuevas en `lib/ui/tools/tool_catalog.dart` y, si tienen pestañas, en `lib/ui/tools/tool_tabs.dart`.
- UI compartida: `FilterSearchField` / `FilterSelectBox` en `lib/ui/widgets/filter_bar.dart`; el State de las páginas de herramientas usa el mixin `AppAppearanceAware` para reconstruirse al cambiar tema / idioma, y `ToolDraft('<id>')` para los borradores.
- Sitio web en `docs/`: `index.html` estático con `assets/site.css`, `assets/site.js` y `assets/i18n.js`; idiomas zh-Hans / zh-Hant / en / ja / es con cambio manual oscuro / claro; las capturas son de móvil (390×844) guardadas como pares `<name>.png` y `<name>-light.png` en `docs/shots/`; vista previa con `just site`.
- Subir un tag `v*` dispara `.github/workflows/release.yml`, que compila y publica el GitHub Release de cinco plataformas.
- Las normas de colaboración (incluida la obligación de hacer commit y push tras cada tarea) están en [AGENTS.md](AGENTS.md).

```text
lib/
  core/       Dart puro: IPv4 / IPv6 / formato numérico / plantillas
  l10n/       textos de la app, textos de comandos, cambio de idioma
  models/     modelos de datos de comandos
  services/   almacén de comandos, ajustes, cliente de red / TCP, bandeja
  state/      SettingsController, notificador de apariencia
  theme/      AppColors y temas
  ui/
    commands/ lista de comandos, detalle de guía y acciones de copia
    widgets/  barra de filtros, tarjetas de ajustes y componentes comunes
    tools/    contenedor de herramientas y un directorio por herramienta
assets/db/
  commands.json        34 guías, 4589 comandos
  ieee_oui.tsv.gz      base de fabricantes IEEE OUI sin conexión
docs/
  index.html           sitio estático (5 idiomas, oscuro / claro manual)
  assets/              site.css, site.js, i18n.js
  shots/               capturas de móvil (390×844), pares oscuro + claro
tool/                  generación de iconos y exportación de comandos / OUI
test/
  commands_test.dart   datos de comandos, copia y página
  core_test.dart       formato numérico y plantillas
  ip_test.dart         cálculos puros de IPv4 / IPv6
  tools_test.dart      catálogo, cobertura de textos y lógica de herramientas
  smoke_test.dart      cada página de herramienta se renderiza en cinco idiomas
```

## Licencia

Licencia MIT; consulta [LICENSE](LICENSE).
