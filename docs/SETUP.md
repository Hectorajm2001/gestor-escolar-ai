# Guía de Instalación y Despliegue en Android (Setup)

Guía paso a paso para compilar, ejecutar y conectar **NEXUS Academic / Gestor Escolar** en un emulador o dispositivo físico Android.

---

## 1. Requisitos Previos

* **Flutter SDK:** Versión `>= 3.19.0` (Dart `>= 3.3.0`).
* **Android Studio & SDK:** API Level 34 o superior (Android 14+).
* **Ollama (Opcional para IA local):** Instalado en tu computadora con al menos un modelo descargado:
  ```bash
  ollama run llama3.1:8b
  ```

---

## 2. Instalación de Dependencias

Ejecuta en la raíz del proyecto:
```bash
flutter pub get
```

---

## 3. Conexión con Ollama Local en Android

Para que la app en Android pueda comunicarse con tu servidor Ollama:

### Caso A: Ejecutando en Emulador Oficial de Android
1. Inicia Ollama en tu sistema:
   ```bash
   ollama serve
   ```
2. En la app (Ajustes de IA), ingresa como endpoint:
   ```
   http://10.0.2.2:11434
   ```
3. Presiona el botón **PROBAR CONEXIÓN (PING)** para verificar que aparezca `✅ Conexión Exitosa`.

### Caso B: Ejecutando en Dispositivo Físico Android (Misma red Wi-Fi)
1. Inicia Ollama permitiendo conexiones de red local:
   ```bash
   OLLAMA_HOST=0.0.0.0:11434 ollama serve
   ```
2. Obtén la IP local de tu computadora (ej. `192.168.1.75`).
3. En la app (Ajustes de IA), ingresa como endpoint:
   ```
   http://192.168.1.75:11434
   ```

---

## 4. Ejecución en Android

Para iniciar en modo desarrollo:
```bash
flutter run
```

Para generar el APK de producción:
```bash
flutter build apk --release
```
El archivo generado se ubicará en: `build/app/outputs/flutter-apk/app-release.apk`.
