undefined

## Générer un APK de débogage

Sur une machine avec SDK complet, depuis frontend, exécuter `flutter build apk --debug`. Sur ce poste, Flutter sélectionne par défaut un SDK incomplet. Après la résolution des dépendances, cette variante utilise les outils disponibles sur D et le cache de dépendances local.

~~~powershell
Set-Location D:\APPMOBILE
$env:JAVA_HOME = 'D:\Java\jdk-21'
$env:GRADLE_RO_DEP_CACHE = 'D:\Chatbot\build\gradle-home\caches'
.\prepare_offline.ps1
.\build_android.ps1 -Sdk D:\Chatbot\build\android-sdk
~~~

Cette variante suppose que Gradle et les dépendances ont déjà été mis en cache sur ce poste. Pour installer l’APK sur un téléphone de test connecté par USB, utiliser

~~~powershell
& 'D:\Chatbot\build\android-sdk\platform-tools\adb.exe' install -r frontend\build\app\outputs\flutter-apk\app-debug.apk
~~~

L’APK par défaut vise l’émulateur pour AquaBot. Pour un téléphone physique, configurer l’adresse du PC lors de la compilation comme expliqué plus haut.
La préparation du dépôt local peut télécharger les descripteurs Kotlin et annotations ainsi que kotlin-stdlib-common depuis Maven Central si ces fichiers manquent.
