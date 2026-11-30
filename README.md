# CardDealer

Repositorio público de desarrollo del repartidor de cartas.

## Objetivo

Mantener en un único repositorio el firmware ESP32, la aplicación Flutter, la documentación y las pruebas.

## Stack aprobado para la primera etapa

- Firmware: PlatformIO + Arduino Framework (C++) + NimBLE-Arduino.
- Placa: ESP32 DevKit de 38 pines con ESP32-WROOM-32D.
- Aplicación: Flutter + Dart.
- Arquitectura móvil: Very Good Architecture, organizada por features, con BLoC/Cubit.
- CI: GitHub Actions.
- iOS: compilación en runner macOS y generación de IPA sin firma para el flujo de instalación AppDB que se validará.
- Android: APK de depuración para pruebas.
- Editor: VS Code.
- Asistencia de desarrollo: Codex.

## Estructura

```text
.github/workflows/   Automatización CI y compilaciones
docs/                Especificaciones y decisiones
firmware/esp32/      Firmware del ESP32
mobile/flutter/      Aplicación Flutter
tests/               Pruebas y herramientas comunes
AGENTS.md            Instrucciones permanentes para Codex
```

## Primeros pasos en Windows 11

1. Instalar Git.
2. Instalar VS Code.
3. Instalar la extensión PlatformIO IDE.
4. Instalar Flutter y Dart.
5. Instalar Android Studio únicamente para Android SDK/emulador, si se necesita.
6. Instalar la extensión oficial de Codex e iniciar sesión con la cuenta de ChatGPT.
7. Autenticarse en GitHub con la cuenta que será propietaria del repositorio.
8. Clonar este repositorio y abrir [CardDealer.code-workspace](CardDealer.code-workspace) en VS Code.

## GitHub Actions

- `flutter-ci.yml`: análisis, pruebas y APK debug. Se activa cuando cambia `mobile/flutter/`.
- `firmware-ci.yml`: compilación PlatformIO. Se activa cuando cambia `firmware/esp32/`.
- `ios-unsigned-ipa.yml`: ejecución manual en macOS para crear un IPA sin firma.

Los workflows Flutter y firmware omiten el trabajo si todavía no existe el proyecto correspondiente. El workflow iOS es manual y requiere que el proyecto Flutter ya esté creado.

## Importante sobre iOS y AppDB

El workflow `ios-unsigned-ipa.yml` construye la aplicación con `--no-codesign` y empaqueta el `.app` como un IPA sin firma. Ese archivo **no se puede instalar directamente** en iOS: debe pasar por el método de firma/instalación AppDB que esté configurado para el dispositivo.

La documentación pública de AppDB distingue el uso normal de AppDB para instalar aplicaciones de sus herramientas de publicación (`appdb-build-tools`) para Publisher Area. No se automatiza ninguna firma hasta validar cuál de esos flujos se utilizará para CardDealer.

## Seguridad del repositorio público

Nunca subir:
- certificados `.p12`, `.pfx`, `.cer` privados;
- perfiles `.mobileprovision`;
- claves `.p8`, `.pem`, `.key`, `.jks`, `.keystore`;
- contraseñas, tokens, UDID ni archivos de pairing;
- archivos `.env` reales.

No colocar secretos en código, commits, logs ni artefactos. Los workflows iniciales no requieren secretos y usan permisos de solo lectura.

## Estado

Este paquete es un esqueleto inicial. Todavía no contiene la aplicación Flutter ni el firmware BLE completo. Esos módulos se crearán y probarán por etapas, respetando la especificación BLE v1.0.
