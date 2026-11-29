# Genera el keystore de SUBIDA en Windows (PowerShell). Guárdalo FUERA del repositorio.
$ks = "$HOME\upload-keystore.jks"
keytool -genkeypair -v -keystore $ks -alias upload -keyalg RSA -keysize 2048 -validity 10000 `
  -dname "CN=Tu Nombre, OU=Estudiante, O=Universidad Politecnica de Centro, L=Villahermosa, ST=Tabasco, C=MX"
Write-Host "Keystore creado en: $ks"
Write-Host "Base64 para el secret KEYSTORE_BASE64 (se copia al portapapeles):"
[Convert]::ToBase64String([IO.File]::ReadAllBytes($ks)) | Set-Clipboard
Write-Host "Listo: pega el contenido en GitHub > Settings > Secrets > KEYSTORE_BASE64"
