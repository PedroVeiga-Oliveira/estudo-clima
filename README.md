Markdown

# EstudoClima

Aplicativo Flutter (`br.unilavras.estudoclima`) em arquitetura **MVVM** com notas de estudo vinculadas ao `UID` no **Cloud Firestore**, previsão do tempo via **Open-Meteo**, cache local offline e anexo de fotos com tratamento de permissões, fluxo alternativo, retorno das Configurações e privacidade.

## Configuração segura

- Rode `flutterfire configure` localmente para gerar a configuração do Firebase e aplique `firestore.rules` (acesso restrito ao `UID` proprietário).
- Gere sua chave (`.jks` / `.keystore`) e crie `android/key.properties` apenas na máquina local (fora do Git).
- Não versione segredos, `.env`, `build/`, `.dart_tool/`, `.apk` ou `.aab`.

## Reprodução (SDK 37, Java 17)

1. Instala as dependências do projeto e vincula o Firebase na máquina local:

```bash
flutter pub get
flutterfire configure
Confere formatação, análise estática e roda os testes unitários e de widget:

Bash
dart format -output=none -set-exit-if-changed .
flutter analyze
flutter test
Executa o app no emulador/dispositivo (e, se quiser, roda o teste de integração no emulador):

Bash
flutter run
# Opcional — teste de integração no emulador/dispositivo:
# flutter test integration_test
Gera os artefatos finais de release para Android (APK e App Bundle):

Bash
flutter build apk --release
flutter build appbundle --release
```
