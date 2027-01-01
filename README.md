# ELA

Griego para este viaje. Un solo target de Xcode, un solo `@main`, el icono dentro de su paquete.

La app en el iPhone se llama **Ela**. El target y la carpeta se llaman **ELA**, que es como ya estaba el proyecto en el Mac.

## Importar en el sitio de siempre

El proyecto queda en:

`/Users/beltran/Documents/App Griego ELA/Ela/ELA`

Cierra Xcode y, en Terminal:

```bash
gh auth login
bash -c "$(gh api repos/beltran-h/ELA/contents/import-into-xcode.sh --jq .content | base64 -d)"
```

O, si ya clonaste el repo, desde cualquier sitio:

```bash
zsh "/Users/beltran/Documents/App Griego ELA/Ela/import-into-xcode.sh"
```

El script no borra nada: mueve la carpeta que no compilaba a `Ela-backup-<fecha>` y clona esta en su lugar. Luego abre `ELA.xcodeproj`.

## Por qué el proyecto anterior no compilaba

En el navegador de Xcode convivían el template y estas fuentes:

- `ELAApp` (el template, con su `ContentView`) y `ElaApp 2` (esta app). Los dos llevan `@main`. Xcode solo acepta uno.
- `AppIcon` apuntaba a `og.jpg`, pero esa imagen no estaba dentro de `AppIcon.icon/Assets`. El fondo era un azul (`automatic-gradient`) con el modo `darken`, transparencia al 50% y escala 2.18, así que el wordmark se recortaba y se teñía.

Este repo tiene un solo `ELAApp.swift` y el icono en `ELA/AppIcon.icon/` (`icon.json` + `Assets/og.png`).

## Correrlo

1. Abre `ELA.xcodeproj` con Xcode 16 o posterior (el icono de Icon Composer pide Xcode 26).
2. Destino: un iPhone con iOS 17, o el simulador.
3. Target **ELA** → **Signing & Capabilities** → **Team**: tu Apple ID. En el simulador vale Personal Team.
4. Run.

Si el griego no suena: Ajustes → Accesibilidad → Contenido leído → Voces → Griego. “Check my Greek” escucha una vez, en griego, y solo si lo pulsas. No hay cuenta ni red. El progreso se queda en el teléfono.
