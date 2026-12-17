# GeneXus Dark 18: modo oscuro para el IDE de GeneXus

Script de AutoHotkey que le da un **modo oscuro al editor de GeneXus 18**, que de fábrica se ve casi todo en blanco. El estilo por defecto imita el **Dark Modern de VS Code**: fondo gris oscuro y texto gris claro, sin negro ni blanco puros, para cansar menos la vista.

Solo afecta a la ventana de GeneXus. El resto de los programas (Chrome, VS Code, el Explorador, etc.) se ven igual que siempre.

---

## Qué hace

- Oscurece **solo la ventana principal de GeneXus** y todo lo que se abre dentro de ella: editores, propiedades, KB Explorer, Output, diálogos y menús.
- **Conserva el tono de los colores.** Los encabezados azules siguen siendo azules, los textos verdes del Output siguen verdes y los íconos mantienen sus colores. Solo se invierte el brillo.
- **No interfiere con el trabajo.** La capa oscura deja pasar los clics y el teclado, así que GeneXus se usa normalmente.
- **Sigue a la ventana** si la movés, la cambiás de tamaño o la maximizás.
- **Se esconde sola** cuando minimizás GeneXus y vuelve cuando lo restaurás.
- Trae **4 temas**, que se cambian con un atajo o desde el ícono de la bandeja.
- **Recuerda el último tema elegido** entre reinicios.

### Cómo funciona (en criollo)

GeneXus no tiene un tema oscuro completo, y no se le puede "inyectar" uno. El script usa una función que trae Windows, la *Magnification API* (la misma de la Lupa), para poner encima de GeneXus una capa transparente a los clics. Esa capa muestra lo que hay debajo con un filtro de color: invierte el brillo y mantiene el tono. Unas 60 veces por segundo, el script revisa que la capa siga en el lugar y en la posición correcta respecto de las otras ventanas.

---

## Requisitos

| Requisito | Detalle |
|---|---|
| Sistema operativo | Windows 10 u 11 |
| GeneXus | GeneXus 18 (detecta el proceso `GeneXus.exe`) |
| AutoHotkey | **Versión 2** (no funciona con la 1.1) |

---

## Instalación

### 1. Instalar AutoHotkey v2

1. Entrá a la página oficial: **https://www.autohotkey.com/**
2. Hacé clic en **Download** y elegí **Download v2.0**.
   Enlace directo al instalador: **https://www.autohotkey.com/download/ahk-v2.exe**
3. Ejecutá el instalador y aceptá las opciones por defecto.
4. Al terminar se abre la ventana **AutoHotkey Dash**. Eso confirma que quedó bien instalado. No hace falta configurar nada ahí, así que podés cerrarla.

> Nota: a veces Google Safe Browsing marca la descarga de AutoHotkey como sospechosa. Es un falso positivo conocido, y la misma página oficial lo explica. Descargalo siempre desde autohotkey.com.

#### ¿Qué son "AutoHotkey Dash" y "AutoHotkey Window Spy" en el menú Inicio?

Después de instalar AutoHotkey aparecen dos accesos nuevos en el menú Inicio, marcados como **"Nueva"**. **Los dos son normales y seguros**: vienen incluidos en el instalador oficial de AutoHotkey y no son programas extraños ni algo que se haya colado.

| Programa | Qué es | ¿Lo necesitás para este script? |
|---|---|---|
| **AutoHotkey Dash** | Panel de bienvenida de AutoHotkey, con accesos a la ayuda, la configuración y las herramientas. Se abre solo al terminar la instalación. | No |
| **AutoHotkey Window Spy** | Herramienta para quienes escriben scripts. Al pasar el mouse sobre una ventana muestra datos técnicos: nombre del proceso, clase de la ventana, coordenadas, colores. Sirve para saber a qué ventana apuntar en un script. | No |

Para tener en cuenta:
- **Ninguno de los dos se ejecuta solo** ni queda corriendo en segundo plano. Solo se abren si hacés clic en ellos.
- **Window Spy no espía ni registra nada.** Muestra información en pantalla mientras está abierto y no guarda ni envía datos a ningún lado. El nombre ("spy", espía) se refiere a que "inspecciona" ventanas.
- **El modo oscuro no los usa.** Podés ignorarlos.
- **No se desinstalan por separado**, porque son parte de AutoHotkey. Si no querés verlos en el menú Inicio, podés borrar solo sus accesos directos (clic derecho → **Más** → **Abrir ubicación de archivo** → borrar el acceso directo). Eso no afecta el funcionamiento del script.

### 2. Ejecutar el script

1. Abrí esta carpeta (`GeneXus-Dark18-Hotkey`).
2. Hacé **doble clic** en **`GeneXusDark18Hotkey.ahk`**.
   Si en vez de ejecutarse se abre en un editor, hacé clic derecho en el archivo y elegí **Run script**.
3. Junto al reloj de Windows aparece una **"H" verde**. Si no la ves, tocá la flechita `^` de la bandeja.
4. Pasá a GeneXus: ya debería verse oscuro.

### 3. Ajustes recomendados de Windows (importantes)

Hay dos efectos visuales de Windows que muestran GeneXus en blanco por un instante, porque los dibuja Windows por su cuenta y la capa no puede cubrirlos. Conviene desactivarlos:

1. Presioná **`Win + R`**, escribí **`SystemPropertiesPerformance`** y presioná **Enter**.
2. En la pestaña **Efectos visuales**, **destildá** estas dos opciones:
   - ☐ **Animar las ventanas al minimizar y maximizar**: evita el destello blanco al minimizar o restaurar GeneXus.
   - ☐ **Habilitar Peek**: evita que GeneXus se vea blanco al pasar el mouse por su miniatura en la barra de tareas mientras estás en otro programa.
3. Hacé clic en **Aceptar**. Se aplica al momento.

Al tocar cualquier casilla, Windows pasa automáticamente a la opción **Personalizar**. Es normal. Para revertir, volvé a tildar las dos casillas.

### 4. (Opcional) Que arranque con Windows

1. Presioná **`Win + R`**, escribí **`shell:startup`** y presioná **Enter**.
2. En la carpeta que se abre, creá un **acceso directo** a `GeneXusDark18Hotkey.ahk`: clic derecho sobre el archivo, **Crear acceso directo**, y arrastrás el acceso directo a esa carpeta.

---

## Uso

### Atajos de teclado

| Atajo | Acción |
|---|---|
| **Ctrl + Alt + I** | Activar o desactivar el modo oscuro |
| **Ctrl + Alt + M** | Pasar al siguiente tema (muestra el nombre unos segundos) |

### Menú del ícono (clic derecho en la "H" verde)

```
✓ Activado              Ctrl+Alt+I
  Tema                  ▸  ✓ VS Code Dark
                             VS Code Dark suave
                             Alto contraste (negro puro)
                             Inversion simple
  Siguiente tema        Ctrl+Alt+M
  ─────────────
  Salir
```

El tema activo aparece con una tilde. Si pasás el mouse por el ícono, también se ve el tema actual.

### Temas disponibles

| Tema | Descripción |
|---|---|
| **VS Code Dark** (por defecto) | Fondo `#1E1E1E` y texto `#D4D4D4`, como VS Code. Colores levemente suavizados. |
| **VS Code Dark suave** | Menos contraste. Más cómodo de noche o con poca luz. |
| **Alto contraste** | Negro puro y blanco puro. Máxima nitidez, pero cansa más. |
| **Inversión simple** | Invierte todo, incluidos los colores (el azul pasa a naranja, por ejemplo). |

---

## Qué esperar

| Situación | Resultado |
|---|---|
| Trabajando en GeneXus | Oscuro |
| Clic en la barra de tareas o en el menú Inicio | Oscuro |
| Cambiar a otro programa y volver | Oscuro |
| Diálogos y menús de GeneXus dentro de su ventana | Oscuros |
| Minimizar o restaurar | Oscuro, si desactivaste la animación (paso 3) |
| Peek de la miniatura desde otro programa | Se evita desactivando "Habilitar Peek" (paso 3) |
| Miniatura chiquita de la barra de tareas | **Blanca**: la dibuja Windows y no se puede cambiar |

### Limitaciones conocidas

- **Las imágenes también se invierten.** Por ejemplo, las imágenes de un Web Panel o los logos. Para verlas con sus colores reales, apagalo un momento con **Ctrl + Alt + I**.
- **Lo que sobresale del borde de la ventana no se oscurece.** Un menú desplegable o un tooltip que se sale del borde de GeneXus se ve claro en la parte de afuera.
- **Puede notarse un pequeño retraso** al hacer scroll rápido o al arrastrar la ventana, porque la capa se refresca unas 60 veces por segundo.
- Está pensado para **una sola ventana principal de GeneXus** abierta.

---

## Archivos

| Archivo | Para qué es |
|---|---|
| `GeneXusDark18Hotkey.ahk` | El script |
| `README.md` | Este documento |
| `%APPDATA%\GeneXusDark.ini` | Lo crea el script para recordar el último tema. Se puede borrar sin problema. |

---

## Solución de problemas

**Al abrir el script aparece un mensaje de error.**
Verificá que tengas instalado AutoHotkey **v2** y no la 1.1. En la ventana de error, el botón **Reload** vuelve a cargar el script.

**No aparece la "H" verde.**
Puede estar escondida en la flechita `^` de la bandeja. Si tampoco está ahí, el script no está corriendo: volvé a hacer doble clic en el `.ahk`.

**GeneXus no se oscurece.**
- Revisá que esté **Activado** en el menú del ícono, o presioná **Ctrl + Alt + I**.
- Hacé clic una vez en la ventana de GeneXus para que el script la detecte.

**Quedaron dos capas, o se ve raro después de mover el archivo.**
Si ejecutaste el script desde dos ubicaciones distintas, puede haber dos copias corriendo. Hacé clic derecho en cada "H" verde, elegí **Salir** y volvé a abrir una sola.

**Modo diagnóstico.**
En el script, cambiá `DEBUG := false` por `DEBUG := true`. Va a escribir un registro en `%TEMP%\GeneXusDark.log`, útil para ver qué pasa en cada cambio de foco.

---

## Personalización

Al principio de `GeneXusDark18Hotkey.ahk` hay algunos valores que se pueden tocar:

- **`TARGET_EXE`**: el nombre del proceso a oscurecer (por defecto `GeneXus.exe`).
- **`INTERVAL`**: los milisegundos entre refrescos (por defecto `16`, unos 60 cuadros por segundo). Un valor más alto consume menos CPU, pero se nota más el retraso.
- **Temas**: cada tema se define con `SmartMatrix(fondo, texto, saturacion)`, con valores entre 0 y 1. Por ejemplo, `SmartMatrix(0.118, 0.83, 0.85)` da un fondo al 11,8 % de brillo (#1E1E1E), texto al 83 % (#D4D4D4) y colores al 85 % de intensidad. Podés agregar tus propios temas a la lista `MODES`.

Después de editar, recargá el script: clic derecho en la "H" y **Reload Script**, o doble clic en el `.ahk` otra vez.

---

## Desinstalar

1. Clic derecho en la "H" verde y **Salir**.
2. Si lo agregaste al inicio, borrá el acceso directo de `shell:startup`.
3. (Opcional) Volvé a tildar las dos opciones de `SystemPropertiesPerformance`.
4. (Opcional) Desinstalá AutoHotkey desde **Configuración → Aplicaciones**.
