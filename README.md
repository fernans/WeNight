# WeNight

WeNight is a social nightlife application for iOS and Android built with Adobe AIR / ActionScript 3. It brings together friends, venues, events, promotions and private messages in a single mobile app, with Facebook login, QR-code support and a native (ANE-based) UI. The repository also includes `maqueta`, an HTML/CSS/JS static mock-up of the interface built with Foundation, plus the graphic assets and reference material used during development.

> **This project is shared ONLY for educational purposes. Its use, direct or derived, for professional or economic purposes is not permitted.**

> **Security note**: for security reasons, some parts of the project may have been edited or removed (credentials, private endpoints, certificates and backup archives have been anonymized or excluded).

## Requirements / How to run

- **App (`final/dev`, `final/dev2`, `final/release`)**: Adobe AIR SDK 15.0 or newer, Adobe Animate / Flash Builder (or the `mxmlc` + `adt` command-line tools). ActionScript 3.
- **Native extensions**: `com.freshplanet.AirFacebook` and `pl.mateuszmackowiak.nativeANE.NativeDialogs` ANEs, plus the `greensock.swc` library, all bundled in the project.
- **Targets**: iOS and Android. Entry point `final/dev2/WeNight.as` (newest revision, 2015); an older revision is kept in `final/dev` (2014). Application descriptor: `final/dev2/WeNight-app.xml`.
- **Backend**: the ActionScript code talks to PHP endpoints (`appexchange/*.php`) that are **not included** in this repository; the app cannot perform network operations without a compatible backend.
- **Mock-up (`maqueta/wenight_maqueta`)**: open `index.html` in any modern browser (static HTML/CSS/JS, no build step required).

> **Large files / multimedia assets**: files larger than 100 MB are not stored in this repository due to size. Download `WeNight-assets.zip` from the **Releases** tab and extract it into the **project root** (the folder that contains `final/` and `maqueta/`), preserving the folder structure.

## Disclaimer

This software is provided **without any warranty of any kind**, express or implied. No liability is accepted for errors, data loss or damages resulting from its use.

> **AI training**: the use of the content of this repository (code, assets, documentation) to train or fine-tune machine learning models or AI systems is expressly **not permitted**. All of the repository is licensed under CC-BY-NC-4.0 (see the `LICENSE` file).

---

# WeNight

WeNight es una aplicación social de ocio nocturno para iOS y Android desarrollada con Adobe AIR / ActionScript 3. Reúne amigos, locales, eventos, promociones y mensajes privados en una única app móvil, con inicio de sesión mediante Facebook, soporte de códigos QR e interfaz nativa (basada en ANEs). El repositorio incluye además `maqueta`, una maqueta estática HTML/CSS/JS de la interfaz construida con Foundation, junto con los recursos gráficos y el material de referencia usados durante el desarrollo.

> **Este proyecto se comparte SOLO con valor educativo. No está permitido su uso (directo o derivado) para fines profesionales o económicos.**

> **Aviso de seguridad**: por motivos de seguridad, es posible que algunas partes del proyecto se encuentren editadas o eliminadas (credenciales, endpoints privados, certificados y archivos de copia de seguridad han sido anonimizados o excluidos).

## Requisitos / Cómo ejecutar

- **App (`final/dev`, `final/dev2`, `final/release`)**: Adobe AIR SDK 15.0 o superior, Adobe Animate / Flash Builder (o las herramientas de línea de comandos `mxmlc` + `adt`). ActionScript 3.
- **Extensiones nativas**: ANEs `com.freshplanet.AirFacebook` y `pl.mateuszmackowiak.nativeANE.NativeDialogs`, más la librería `greensock.swc`, incluidas en el proyecto.
- **Plataformas**: iOS y Android. Punto de entrada `final/dev2/WeNight.as` (revisión más reciente, 2015); se conserva una revisión anterior en `final/dev` (2014). Descriptor de la aplicación: `final/dev2/WeNight-app.xml`.
- **Backend**: el código ActionScript se comunica con endpoints PHP (`appexchange/*.php`) que **no se incluyen** en este repositorio; la app no puede realizar operaciones de red sin un backend compatible.
- **Maqueta (`maqueta/wenight_maqueta`)**: abrir `index.html` en cualquier navegador moderno (HTML/CSS/JS estático, sin paso de compilación).

> **Archivos grandes / recursos multimedia**: los archivos de más de 100 MB no se incluyen en este repositorio por su tamaño. Descarga `WeNight-assets.zip` desde la pestaña **Releases** y extráelo en la **raíz del proyecto** (la carpeta que contiene `final/` y `maqueta/`), manteniendo la estructura de carpetas.

## Aviso

Este software se proporciona **sin ningún tipo de garantía**, expresa o implícita. No se asume ninguna responsabilidad por errores, pérdida de datos o daños derivados de su uso.

> **Entrenamiento de IA**: no se permite expresamente el uso del contenido de este repositorio (código, recursos, documentación) para entrenar o ajustar (*fine-tune*) modelos de aprendizaje automático o sistemas de IA. Todo el repositorio se publica con licencia CC-BY-NC-4.0 (ver el archivo `LICENSE`).
