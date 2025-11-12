# 📱 Guía para Firmar y Subir App a Google Play

## 🔐 Paso 1: Generar la Keystore

Ejecuta este comando en la terminal (en la raíz del proyecto):

```bash
keytool -genkey -v -keystore android/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

**Información que te pedirá:**

- **Contraseña**: Elige una contraseña segura (guárdala bien)
- **Nombre y apellidos**: Tu nombre
- **Unidad organizativa**: Tu empresa (puede ser tu nombre)
- **Organización**: Nombre de tu organización
- **Ciudad**: Tu ciudad
- **Estado/Provincia**: Tu estado
- **Código de país**: MX (o el de tu país)

**⚠️ IMPORTANTE:**

- Guarda la keystore en un lugar seguro
- **NO la pierdas** - si la pierdes, no podrás actualizar tu app
- Guarda las contraseñas en un lugar seguro

## 📝 Paso 2: Configurar key.properties

Edita el archivo `android/key.properties` y reemplaza:

```
storePassword=TU_PASSWORD_AQUI
keyPassword=TU_PASSWORD_AQUI
keyAlias=upload
storeFile=../upload-keystore.jks
```

Con tus contraseñas reales.

## 🔒 Paso 3: Agregar key.properties al .gitignore

**IMPORTANTE:** Agrega esto a tu `.gitignore` para no subir las contraseñas:

```
# Keystore files
*.jks
*.keystore
key.properties
```

## 🏗️ Paso 4: Compilar el AAB (Android App Bundle)

Ejecuta este comando:

```bash
flutter build appbundle --release
```

El archivo se generará en:

```
build/app/outputs/bundle/release/app-release.aab
```

## 📤 Paso 5: Subir a Google Play Console

1. Ve a [Google Play Console](https://play.google.com/console)
2. Crea una nueva app o selecciona una existente
3. Ve a "Producción" → "Crear nueva versión"
4. Sube el archivo `app-release.aab`
5. Completa la información de la app
6. Revisa y publica

## 🔄 Para Actualizaciones Futuras

Cada vez que quieras actualizar tu app:

1. Incrementa el `versionCode` en `pubspec.yaml`:

   ```yaml
   version: 1.0.0+1 # Cambia el +1 a +2, +3, etc.
   ```

2. Compila el nuevo AAB:

   ```bash
   flutter build appbundle --release
   ```

3. Sube el nuevo AAB a Google Play Console

## ⚠️ Notas Importantes

- **Mantén la keystore segura**: Si la pierdes, no podrás actualizar tu app
- **Version Code**: Debe incrementarse en cada actualización
- **Version Name**: Puede ser el mismo (1.0.0, 1.0.1, etc.)
- **Application ID**: Cambia `com.example.app_productos` por uno único (ej: `com.tunegocio.app_productos`)

## 🛠️ Comandos Útiles

```bash
# Ver información de la keystore
keytool -list -v -keystore android/upload-keystore.jks -alias upload

# Compilar APK (para pruebas)
flutter build apk --release

# Compilar AAB (para Google Play)
flutter build appbundle --release

# Limpiar build anterior
flutter clean
```
