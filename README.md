# Mercenarios - Battle Royale de bajo consumo

Juego battle royale estilo Mercenarios, optimizado para correr en PCs sin GPU dedicada
(20-30 FPS). Offline primero; integracion de servidor mas adelante.

## Clonar y ejecutar (para revision)

```bash
git clone https://github.com/Gc2oseas/mercenarios.git
cd mercenarios
```

1. Instalar **Godot 4.7** (estable): https://godotengine.org/download
2. Abrir Godot → **Import** → seleccionar `project.godot` de esta carpeta.
3. Escena principal: `scenes/main_menu.tscn` (Jugar = campo de batalla, Ciudad = hub).

Desde linea de comandos:

```bash
godot --path .
```

En Windows, `run_low.bat` lanza el juego en modo bajo consumo (opengl3, 1024x576, max 30 FPS).

> Nota: este repositorio excluye las carpetas `recursosab/` y `assets/source_original/`
> (fuentes 3D crudas, ~3.4 GB) y el binario de Godot. Solo contiene el proyecto jugable (~45 MB).

## Estructura

```
Mercenarios/
  project.godot
  default_bus_layout.tscn   # buses de audio Master/Music/SFX
  scenes/        # main_menu, game, player, city_hub, weapon_*, character_*
  scripts/
    autoload/    # GameManager, AudioManager
    player/      # controlador tercera persona
    weapons/     # armas con sonidos (rifle, shotgun, RPG explosivo)
    world/       # edificios destructibles, anillo, loot, canon, generador de mapa
    ai/          # NPC nivel medio sin aim assist
    ui/          # HUD, tienda, menu
  assets/        # modelos (.glb), texturas, sonidos (.ogg), icono
```

## Mecanicas implementadas (base)

- Controlador tercera persona (WASD, Shift correr, Ctrl agacharse, Q dash, Espacio saltar).
- Arma por defecto AK47 con sonidos de disparo, recarga (R) e impactos.
- Edificios destructibles: RPG/explosivos los derriban; la destruccion persiste
  durante la partida y se repara al iniciar la siguiente.
- Anillo (zona segura) que cierra hasta 0 en maximo 25 minutos; dano fuera.
- 100 jugadores por partida; si faltan reales se rellena con NPC de nivel medio
  sin asistencia de punteria.
- Partida inicia cada 3 minutos (lobby).
- Ciudad (hub): vender recursos (metal/tela/medicina), comprar armas y tickets
  de avion para entrar al campo.
- Canon fijo en el mapa con proyectiles explosivos.
- Loot en el campo (recursos, medkits, tickets).
- Personaje Kael con texturas completas 2048x2048 (diffuse + normal).

## Rendimiento (bajo consumo)

- Renderer: `gl_compatibility` (OpenGL 3 / sin features modernas).
- Resolucion 3D al 75%, sin SSAO, SSIL, glow ni fog volumetrico.
- MSAA desactivado, sombras 1024px.
- Objetivo: 20-30 FPS en PCs sin GPU dedicada.

## Modelos y movilidad reutilizada
- OpenStrike: `operator.glb`, `carbine.glb`, `dmr.glb`, `shotgun.glb` + texturas de concreto/asfalto + sonidos de disparo.
- Flying-Mech-Controller: aceleracion/desaceleracion suave y dash (Q) inspirados en su player.gd.
- Godot-Engine-FPS: shake de camara al disparar y crouch (Ctrl).
- Repos revisados no directamente reutilizables en Godot: SR-BattleRoyale (backend Node/SQL), CoD4-Mod-Tools (exes), mauritius-3D-openworld (three.js), OpenWorldMap (Unreal), Map-Generation (solo videos).

## Controles

- **WASD** mover · **Shift** correr · **Ctrl** agacharse · **Q** dash · **Espacio** saltar
- **Click izq** disparar · **Click der** apuntar (ADS) · **R** recargar
- Mira circular al caminar; punto rojo al apuntar.

## Proximos pasos

- Integrar servidor multijugador (Godot multiplayer / ENet).
- Balance de armas y loot.
- Mas variantes de edificios y personajes.

## Programas recomendados para instalar (opcional)

- Blender (modelado 3D low-poly) - winget: `winget install BlenderFoundation.Blender`
- Krita o GIMP (texturas) - winget: `winget install Krita.Krita`
- Audacity (audio) - winget: `winget install Audacity.Audacity`
- Extension de VS Code "godot-tools" para GDScript.
