# Testes do SmartBrechó Garimpinhos

## 1. Testes unitários (regras de negócio)

Ficam em `test/regras_test.dart` e cobrem o prazo de 90 dias, a comissão de 50%, os filtros do estoque e as validações dos formulários.

```powershell
flutter test
```

## 2. Testes das regras do Firestore (emulador)

Ficam em `testes/regras/regras.test.js`. Cada grupo de testes corresponde a uma ameaça da modelagem STRIDE (A1, A5, A6, A8, A9, A10, A16, A17) ou a um requisito de segurança (RS01, RS06). Os testes rodam no emulador do Firebase e não tocam nos dados reais.

Requisitos: Node.js 24 ou mais novo e Java 21 ou mais novo.

```powershell
cd testes/regras
npm install
npm test
```

## 3. Testes de ataque contra o projeto real

Ficam em `testes/ataques/ataques.mjs`. O script entra com uma conta de consignante de teste (aprovada e com e-mail confirmado) e tenta 12 ações proibidas, como ler dados de outras consignantes, virar administradora, cadastrar peça com valor e forjar registros no histórico. Todas devem aparecer como BLOQUEADO. Ao final, o resultado é salvo em `testes/ataques/resultado-<data>.md`.

```powershell
cd testes/ataques
npm install
$env:ATAQUE_EMAIL = "conta-de-teste@exemplo.com"
$env:ATAQUE_SENHA = "senha-da-conta-de-teste"
npm run atacar
Remove-Item Env:ATAQUE_SENHA
```

Use sempre uma conta criada só para teste, nunca a de um administrador.

## 4. Varredura do site publicado (OWASP ZAP)

Depois que o app estiver no Firebase Hosting, rode a varredura básica do OWASP ZAP (precisa do Docker):

```powershell
docker run --rm -v ${PWD}:/zap/wrk -t ghcr.io/zaproxy/zaproxy:stable zap-baseline.py -t https://garimpinhos-afc4a.web.app -r relatorio-zap.html
```

## 5. Pipeline de DevSecOps

O arquivo `.github/workflows/devsecops.yml` roda a cada envio para o `main` e a cada Pull Request:

| Etapa | Ferramenta | O que bloqueia |
| --- | --- | --- |
| Segredos expostos | Gitleaks | Senhas, chaves e tokens no código ou no histórico |
| Dependências vulneráveis | OSV-Scanner | Pacotes com vulnerabilidades conhecidas |
| Análise e testes do app | flutter analyze, flutter test | Erros de código e regras de negócio quebradas |
| Regras do Firestore | Emulador do Firebase | Qualquer regra que deixe de bloquear um ataque |
| Publicação | Firebase Hosting | Só publica se todas as etapas acima passarem |

A publicação fica desligada até a variável `PUBLICAR_HOSTING` do repositório ser `true`. O Dependabot (`.github/dependabot.yml`) abre Pull Requests semanais com atualizações de dependências.
