@echo off
echo Generando keystore para firma de la app...
echo.

keytool -genkey -v -keystore upload-keystore.jks ^
    -keyalg RSA -keysize 2048 -validity 10000 ^
    -alias upload ^
    -storepass appsystemsales ^
    -keypass "appsystemsales*" ^
    -dname "CN=Rowan Ojeda Kumul, OU=sales apps, O=apps sales, L=Merida, ST=Yucatan, C=MX"

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ✅ Keystore generada exitosamente!
    echo Archivo: android\upload-keystore.jks
    echo.
    echo Próximo paso: Ejecuta "flutter build appbundle --release"
) else (
    echo.
    echo ❌ Error al generar la keystore
)

pause

