# projeto-integrador-02-2026
App Flutter de gestão de estoque do brechó infantil SmartBrechó Garimpinhos.

## Banco de dados (Firebase)
- **Authentication**: login por e-mail e senha
- **Cloud Firestore**: coleções `consignantes` e `pecas`
- Regras de acesso em `firestore.rules`: admin lê e edita tudo; cliente só vê as próprias peças e só envia peça como pendente

## Rodar
```
flutter pub get
flutter run -d chrome
```
Na primeira vez, entrar como admin e clicar em "Popular dados de demonstração".
