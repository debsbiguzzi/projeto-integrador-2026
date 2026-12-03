# SmartBrechó Garimpinhos

Projeto Integrador do 2º semestre do curso de Cibersegurança da Pontifícia Universidade Católica de Campinas (2026).

Aplicativo web para a gestão de um brechó infantil que trabalha com peças em consignação e doação. Ele controla o estoque, o prazo máximo de 90 dias por peça e o repasse de 50% às consignantes, permite que as consignantes criem conta e acompanhem as próprias peças, e registra cada ação em um histórico que não pode ser alterado.

## Equipe

- Lucas Gomez
- Gabriel Spaziante
- Diego Peixoto
- Victor Alves
- Debora Biguzzi

## Testes

Como executar os testes unitários, das regras e de ataque: [testes/README.md](testes/README.md).

## Tecnologias

- **Flutter** e **Dart**, executados no navegador do computador ou do celular, com interface responsiva
- **Firebase Authentication**: login, criação de conta, verificação de e-mail e recuperação de senha
- **Cloud Firestore**: banco de dados em tempo real, protegido pelas regras de `firestore.rules`
- **GitHub Actions**: pipeline de DevSecOps em `.github/workflows/devsecops.yml`

## Estrutura

```
lib/
  core/          regras de negócio (prazo, comissão, validações) e tema visual
  modelos/       usuário, consignante, peça, solicitação e histórico
  estado/        classe Loja: todas as leituras e escritas no Firestore
  telas/         login, visão geral, estoque, cadastros, consignantes, financeiro, histórico
  componentes/   botões, cartões, cartão da peça, logo e política de privacidade
test/            testes unitários das regras de negócio
testes/
  regras/        testes das regras do Firestore no emulador
  ataques/       testes de ataque contra o projeto real
web/             página e ícones da versão web
firestore.rules  regras de segurança do banco de dados
```

## Como rodar

Requisitos: Flutter 3.35 ou mais novo. Guarde o projeto em uma pasta sem acentos nem caracteres especiais no caminho (por exemplo, `C:\dev`).

```
flutter pub get
flutter run -d chrome
```

Se o banco estiver vazio, entre como administrador e clique em **Popular dados de demonstração**. As credenciais das contas de teste ficam com a equipe e não são guardadas no repositório.

## Segurança

- As permissões são verificadas no servidor, pelas regras do Firestore, e não pela interface.
- O papel de administrador fica na coleção `usuarios`, que nenhum usuário do aplicativo consegue alterar.
- A consignante só vê os próprios dados, e somente depois de confirmar o e-mail.
- Novos cadastros de consignantes passam pela aprovação de um administrador.
- Os dados gravados são validados quanto a tipo, tamanho e valores permitidos.
- Cada alteração é gravada junto com um registro no histórico, com autor e horário do servidor; ninguém edita ou apaga esses registros.

## Testes e DevSecOps

A cada envio para o `main` e a cada Pull Request, o pipeline executa:

1. procura de segredos expostos com o Gitleaks;
2. procura de dependências vulneráveis com o OSV-Scanner;
3. análise estática e testes unitários do Flutter;
4. testes das regras do Firestore no emulador do Firebase.

A publicação no Firebase Hosting só acontece se todas as etapas passarem. O Dependabot verifica atualizações de dependências toda semana.
