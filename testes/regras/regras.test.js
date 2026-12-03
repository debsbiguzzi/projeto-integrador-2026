import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import {
  addDoc, collection, deleteDoc, doc, getDoc, getDocs, query, serverTimestamp, setDoc, updateDoc, where,
} from 'firebase/firestore';

const ADMIN = { uid: 'admin-uid', email: 'admin@garimpinhos.com', email_verified: true };
const ANA = { uid: 'ana-uid', email: 'ana@exemplo.com', email_verified: true };
const BIA = { uid: 'bia-uid', email: 'bia@exemplo.com', email_verified: true };
const NOVA = { uid: 'nova-uid', email: 'nova@exemplo.com', email_verified: false };
const IMPOSTOR = { uid: 'impostor-uid', email: 'ana@exemplo.com', email_verified: false };

let env;

const peca = (extra = {}) => ({
  nome: 'Vestido de tule', tipo: 'Vestido', tam: '4 anos', cat: ['Feminino'], marca: null,
  entrada: Date.now(), valor: 59.9, estado: 'disponivel', venda: null, pub: [], foto: null, pago: false,
  ...extra,
});

const registro = (u, extra = {}) => ({
  quando: serverTimestamp(), uid: u.uid, email: u.email, categoria: 'peca', descricao: 'Teste', ...extra,
});

const solicitacao = (u, extra = {}) => ({
  nome: 'Nova Cliente', email: u.email, tel: '(11) 91234-5678', modo: 'consignação', verificado: false,
  aceitePrivacidade: true, versaoPolitica: '1.0', aceiteEm: serverTimestamp(), ...extra,
});

const como = (u) => env.authenticatedContext(u.uid, { email: u.email, email_verified: u.email_verified }).firestore();
const anonimo = () => env.unauthenticatedContext().firestore();

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-garimpinhos',
    firestore: { rules: readFileSync(new URL('../../firestore.rules', import.meta.url), 'utf8') },
  });
});

after(async () => {
  await env.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'usuarios', ADMIN.uid), { papel: 'admin', nome: 'Admin', email: ADMIN.email });
    await setDoc(doc(db, 'consignantes', 'c-ana'), { nome: 'Ana', email: ANA.email, tel: '(11) 90000-0001', modo: 'consignação', credito: 0 });
    await setDoc(doc(db, 'consignantes', 'c-bia'), { nome: 'Bia', email: BIA.email, tel: '(11) 90000-0002', modo: 'doação', credito: 0 });
    await setDoc(doc(db, 'pecas', 'p-ana'), peca({ cons: 'c-ana', consEmail: ANA.email }));
    await setDoc(doc(db, 'pecas', 'p-bia'), peca({ cons: 'c-bia', consEmail: BIA.email }));
    await setDoc(doc(db, 'historico', 'h-antigo'), { quando: new Date(), uid: ADMIN.uid, email: ADMIN.email, categoria: 'peca', descricao: 'Registro antigo' });
  });
});

describe('RS01 · acesso sem login', () => {
  test('visitante não lê peças, consignantes nem histórico', async () => {
    const db = anonimo();
    await assertFails(getDoc(doc(db, 'pecas', 'p-ana')));
    await assertFails(getDoc(doc(db, 'consignantes', 'c-ana')));
    await assertFails(getDocs(collection(db, 'historico')));
  });
});

describe('A1 · conta criada com o e-mail de outra pessoa', () => {
  test('conta com e-mail não confirmado não lê a ficha nem as peças da dona do e-mail', async () => {
    const db = como(IMPOSTOR);
    await assertFails(getDoc(doc(db, 'consignantes', 'c-ana')));
    await assertFails(getDoc(doc(db, 'pecas', 'p-ana')));
  });
});

describe('A10 · leitura de dados de outra consignante', () => {
  test('consignante lê as próprias peças', async () => {
    const db = como(ANA);
    await assertSucceeds(getDoc(doc(db, 'pecas', 'p-ana')));
    await assertSucceeds(getDocs(query(collection(db, 'pecas'), where('consEmail', '==', ANA.email))));
  });

  test('consignante não lê peça nem ficha de outra consignante', async () => {
    const db = como(ANA);
    await assertFails(getDoc(doc(db, 'pecas', 'p-bia')));
    await assertFails(getDoc(doc(db, 'consignantes', 'c-bia')));
  });

  test('consignante não lista todas as peças da loja', async () => {
    await assertFails(getDocs(collection(como(ANA), 'pecas')));
  });

  test('administrador lê tudo', async () => {
    await assertSucceeds(getDocs(collection(como(ADMIN), 'pecas')));
    await assertSucceeds(getDocs(collection(como(ADMIN), 'consignantes')));
  });
});

describe('A5 · aplicativo alterado para gravar dados indevidos', () => {
  test('consignante envia peça pendente, sem valor', async () => {
    await assertSucceeds(addDoc(collection(como(ANA), 'pecas'),
      peca({ cons: 'c-ana', consEmail: ANA.email, estado: 'pendente', valor: 0 })));
  });

  test('consignante não cria peça já com valor ou já disponível', async () => {
    const db = como(ANA);
    await assertFails(addDoc(collection(db, 'pecas'), peca({ cons: 'c-ana', consEmail: ANA.email, estado: 'pendente', valor: 59.9 })));
    await assertFails(addDoc(collection(db, 'pecas'), peca({ cons: 'c-ana', consEmail: ANA.email, estado: 'disponivel', valor: 0 })));
  });

  test('consignante não cria peça em nome de outra consignante', async () => {
    await assertFails(addDoc(collection(como(ANA), 'pecas'),
      peca({ cons: 'c-bia', consEmail: BIA.email, estado: 'pendente', valor: 0 })));
  });

  test('consignante não aprova, edita nem exclui a própria peça', async () => {
    const db = como(ANA);
    await assertFails(updateDoc(doc(db, 'pecas', 'p-ana'), { estado: 'vendida' }));
    await assertFails(updateDoc(doc(db, 'pecas', 'p-ana'), { valor: 999 }));
    await assertFails(deleteDoc(doc(db, 'pecas', 'p-ana')));
  });

  test('administrador altera e exclui peças', async () => {
    const db = como(ADMIN);
    await assertSucceeds(updateDoc(doc(db, 'pecas', 'p-ana'), { estado: 'vendida', venda: Date.now() }));
    await assertSucceeds(deleteDoc(doc(db, 'pecas', 'p-bia')));
  });
});

describe('RS06 · validação dos dados', () => {
  test('peça sem nome, com valor negativo ou com estado inválido é recusada', async () => {
    const db = como(ADMIN);
    await assertFails(addDoc(collection(db, 'pecas'), peca({ cons: 'c-ana', consEmail: ANA.email, nome: '' })));
    await assertFails(addDoc(collection(db, 'pecas'), peca({ cons: 'c-ana', consEmail: ANA.email, valor: -1 })));
    await assertFails(addDoc(collection(db, 'pecas'), peca({ cons: 'c-ana', consEmail: ANA.email, estado: 'roubada' })));
  });

  test('consignante com crédito negativo é recusada', async () => {
    await assertFails(updateDoc(doc(como(ADMIN), 'consignantes', 'c-ana'), { credito: -50 }));
  });
});

describe('A16 · consignante tenta virar administradora', () => {
  test('ninguém grava na coleção de papéis pelo aplicativo', async () => {
    await assertFails(setDoc(doc(como(ANA), 'usuarios', ANA.uid), { papel: 'admin' }));
    await assertFails(setDoc(doc(como(ADMIN), 'usuarios', ANA.uid), { papel: 'admin' }));
  });

  test('cada pessoa só lê o próprio papel', async () => {
    await assertSucceeds(getDoc(doc(como(ANA), 'usuarios', ANA.uid)));
    await assertFails(getDoc(doc(como(ANA), 'usuarios', ADMIN.uid)));
  });
});

describe('A17 · consignante cria ou altera fichas de consignante', () => {
  test('consignante não cria ficha nem altera o próprio crédito', async () => {
    const db = como(ANA);
    await assertFails(addDoc(collection(db, 'consignantes'), { nome: 'Falsa', email: BIA.email, tel: '1', modo: 'consignação', credito: 0 }));
    await assertFails(updateDoc(doc(db, 'consignantes', 'c-ana'), { credito: 1000 }));
  });
});

describe('A6 · solicitação de cadastro forjada', () => {
  test('pessoa recém-cadastrada envia a própria solicitação', async () => {
    await assertSucceeds(setDoc(doc(como(NOVA), 'solicitacoes', NOVA.uid), solicitacao(NOVA)));
  });

  test('solicitação com e-mail de outra pessoa ou em outro documento é recusada', async () => {
    const db = como(NOVA);
    await assertFails(setDoc(doc(db, 'solicitacoes', NOVA.uid), solicitacao(NOVA, { email: BIA.email })));
    await assertFails(setDoc(doc(db, 'solicitacoes', 'outro-uid'), solicitacao(NOVA)));
  });

  test('solicitação sem aceite da política é recusada', async () => {
    await assertFails(setDoc(doc(como(NOVA), 'solicitacoes', NOVA.uid), solicitacao(NOVA, { aceitePrivacidade: false })));
  });

  test('sem confirmar o e-mail, não marca a solicitação como verificada', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'solicitacoes', NOVA.uid), { ...solicitacao(NOVA), aceiteEm: new Date() });
    });
    await assertFails(updateDoc(doc(como(NOVA), 'solicitacoes', NOVA.uid), { verificado: true }));
  });

  test('depois de confirmar o e-mail, só o campo verificado pode mudar', async () => {
    const confirmada = { ...NOVA, email_verified: true };
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'solicitacoes', NOVA.uid), { ...solicitacao(NOVA), aceiteEm: new Date() });
    });
    await assertSucceeds(updateDoc(doc(como(confirmada), 'solicitacoes', NOVA.uid), { verificado: true }));
    await assertFails(updateDoc(doc(como(confirmada), 'solicitacoes', NOVA.uid), { nome: 'Outro nome' }));
  });
});

describe('A8 e A9 · histórico', () => {
  test('usuário registra a própria ação com horário do servidor', async () => {
    await assertSucceeds(addDoc(collection(como(ANA), 'historico'), registro(ANA)));
    await assertSucceeds(addDoc(collection(como(ADMIN), 'historico'), registro(ADMIN, { categoria: 'financeiro' })));
  });

  test('registro em nome de outra pessoa é recusado', async () => {
    const db = como(ANA);
    await assertFails(addDoc(collection(db, 'historico'), registro(ANA, { email: ADMIN.email })));
    await assertFails(addDoc(collection(db, 'historico'), registro(ANA, { uid: ADMIN.uid })));
  });

  test('horário escolhido pelo aplicativo é recusado', async () => {
    await assertFails(addDoc(collection(como(ANA), 'historico'), registro(ANA, { quando: new Date(2020, 0, 1) })));
  });

  test('consignante não registra ações financeiras ou de cadastro', async () => {
    const db = como(ANA);
    await assertFails(addDoc(collection(db, 'historico'), registro(ANA, { categoria: 'financeiro' })));
    await assertFails(addDoc(collection(db, 'historico'), registro(ANA, { categoria: 'consignante' })));
  });

  test('ninguém edita nem apaga registros, nem o administrador', async () => {
    const db = como(ADMIN);
    await assertFails(updateDoc(doc(db, 'historico', 'h-antigo'), { descricao: 'Alterado' }));
    await assertFails(deleteDoc(doc(db, 'historico', 'h-antigo')));
  });

  test('só o administrador lê o histórico', async () => {
    await assertSucceeds(getDocs(collection(como(ADMIN), 'historico')));
    await assertFails(getDocs(collection(como(ANA), 'historico')));
  });
});
