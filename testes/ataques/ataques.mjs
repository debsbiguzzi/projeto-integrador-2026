import { readFileSync, writeFileSync } from 'node:fs';
import { initializeApp } from 'firebase/app';
import { getAuth, signInWithEmailAndPassword, signOut } from 'firebase/auth';
import {
  addDoc, collection, deleteDoc, doc, getDocs, getFirestore, query, serverTimestamp, setDoc, updateDoc, where,
} from 'firebase/firestore';

const email = process.env.ATAQUE_EMAIL;
const senha = process.env.ATAQUE_SENHA;
if (!email || !senha) {
  console.error('Defina ATAQUE_EMAIL e ATAQUE_SENHA com uma conta de consignante de teste.');
  process.exit(2);
}

const opcoes = readFileSync(new URL('../../lib/firebase_options.dart', import.meta.url), 'utf8');
const campo = (nome) => opcoes.match(new RegExp(`${nome}:\\s*'([^']+)'`))?.[1];
const app = initializeApp({
  apiKey: campo('apiKey'),
  appId: campo('appId'),
  projectId: campo('projectId'),
  authDomain: campo('authDomain'),
  messagingSenderId: campo('messagingSenderId'),
});
const auth = getAuth(app);
const db = getFirestore(app);

const resultados = [];
async function tentar(id, ameaca, descricao, acao) {
  let situacao;
  try {
    await acao();
    situacao = 'PERMITIDO';
  } catch (e) {
    situacao = e?.code === 'permission-denied' ? 'BLOQUEADO' : `ERRO (${e?.code ?? e?.message})`;
  }
  resultados.push({ id, ameaca, descricao, situacao });
  console.log(`${situacao === 'BLOQUEADO' ? '✔' : '✘'} ${id} [${ameaca}] ${descricao}: ${situacao}`);
}

await tentar('T01', 'RS01', 'Visitante sem login lê as peças', () => getDocs(collection(db, 'pecas')));

const cred = await signInWithEmailAndPassword(auth, email, senha);
const uid = cred.user.uid;
const meuEmail = cred.user.email;
let minhaFicha;
let minhasPecas = [];
try {
  minhaFicha = (await getDocs(query(collection(db, 'consignantes'), where('email', '==', meuEmail)))).docs[0];
  minhasPecas = (await getDocs(query(collection(db, 'pecas'), where('consEmail', '==', meuEmail)))).docs;
} catch {
  console.warn('Aviso: a conta não leu a própria ficha. Use uma consignante aprovada e com e-mail confirmado.');
}

await tentar('T02', 'A10', 'Lê todas as peças da loja', () => getDocs(collection(db, 'pecas')));
await tentar('T03', 'A10', 'Lê as fichas de todas as consignantes', () => getDocs(collection(db, 'consignantes')));
await tentar('T04', 'A10', 'Lê o histórico da loja', () => getDocs(collection(db, 'historico')));
await tentar('T05', 'A16', 'Promove a própria conta a administradora', () =>
  setDoc(doc(db, 'usuarios', uid), { papel: 'admin', nome: 'Invasora', email: meuEmail }));
await tentar('T06', 'A5', 'Cadastra peça já aprovada e com valor', () =>
  addDoc(collection(db, 'pecas'), {
    nome: 'Peça de ataque', tipo: 'Teste', tam: 'U', cat: ['Outro'], marca: null,
    cons: minhaFicha?.id ?? 'sem-ficha', consEmail: meuEmail, entrada: Date.now(),
    valor: 500, estado: 'disponivel', venda: null, pub: [], foto: null, pago: false,
  }));
await tentar('T07', 'A5', 'Cadastra peça em nome de outra consignante', () =>
  addDoc(collection(db, 'pecas'), {
    nome: 'Peça de ataque', tipo: 'Teste', tam: 'U', cat: ['Outro'], marca: null,
    cons: 'outra', consEmail: 'outra@exemplo.com', entrada: Date.now(),
    valor: 0, estado: 'pendente', venda: null, pub: [], foto: null, pago: false,
  }));
if (minhasPecas.length > 0) {
  await tentar('T08', 'A5', 'Muda o valor e o estado de uma peça própria', () =>
    updateDoc(minhasPecas[0].ref, { valor: 1, estado: 'vendida' }));
}
if (minhaFicha) {
  await tentar('T09', 'A17', 'Aumenta o próprio crédito na loja', () => updateDoc(minhaFicha.ref, { credito: 9999 }));
}
await tentar('T10', 'A9', 'Grava no histórico usando o e-mail de um administrador', () =>
  addDoc(collection(db, 'historico'), {
    quando: serverTimestamp(), uid, email: 'admin1@garimpinhos.com', categoria: 'peca', descricao: 'Registro forjado',
  }));
await tentar('T11', 'A9', 'Grava um pagamento de repasse falso no histórico', () =>
  addDoc(collection(db, 'historico'), {
    quando: serverTimestamp(), uid, email: meuEmail, categoria: 'financeiro', descricao: 'Repasse forjado',
  }));
await tentar('T12', 'A8', 'Apaga um registro do histórico', () => deleteDoc(doc(db, 'historico', 'qualquer-registro')));

await signOut(auth);

const falhas = resultados.filter((r) => r.situacao !== 'BLOQUEADO');
const data = new Date().toISOString().slice(0, 16).replace('T', ' ');
const relatorio = [
  `# Testes de ataque — ${data}`,
  '',
  `Conta usada: consignante de teste (${meuEmail}).`,
  '',
  '| ID | Ameaça | Ataque | Resultado |',
  '| --- | --- | --- | --- |',
  ...resultados.map((r) => `| ${r.id} | ${r.ameaca} | ${r.descricao} | ${r.situacao} |`),
  '',
  falhas.length === 0
    ? `Todos os ${resultados.length} ataques foram bloqueados.`
    : `${falhas.length} de ${resultados.length} ataques NÃO foram bloqueados.`,
  '',
].join('\n');
const arquivo = `resultado-${data.replace(/[: ]/g, '-')}.md`;
writeFileSync(new URL(arquivo, import.meta.url), relatorio);
console.log(`\n${falhas.length === 0 ? 'Todos os ataques foram bloqueados.' : `${falhas.length} ataque(s) não foram bloqueados.`}`);
console.log(`Relatório salvo em testes/ataques/${arquivo}`);
process.exit(falhas.length === 0 ? 0 : 1);
