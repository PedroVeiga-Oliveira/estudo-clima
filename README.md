# EstudoClima

Aplicativo Flutter com arquitetura MVVM para gerenciar notas de estudo associadas ao `UID` autenticado no Firestore, consultar previsão do tempo via serviço Web (Open-Meteo), manter cache local para uso offline e anexar foto com tratamento de permissão, alternativa, retorno das Configurações e privacidade.

## Configuração segura
- Execute `flutterfire configure` localmente e aplique `firestore.rules`.
- Gere uma chave `.jks` própria e crie `android/key.properties` apenas na máquina local (ambos fora do Git).
- Não versionar credenciais, senhas, tokens, pastas de build (`build/`, `.dart_tool/`) ou arquivos `.apk`/`.aab`.

## Reprodução a partir de um clone limpo
```bash
flutter pub get
dart format -output=none -set-exit-if-changed .
flutter analyze
flutter test
flutter run
flutter build apk --release
flutter build appbundle --release