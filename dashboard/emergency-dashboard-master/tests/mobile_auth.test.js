'use strict';

const assert = require('node:assert/strict');
const { createFirebaseTokenVerifier } = require('../mobile_auth');
const {
  createMobileSocketAuthMiddleware,
  registerMobileSocketAuthentication
} = require('../mobile_socket_auth');

async function invoke(middleware, socket) {
  let calls = 0;
  let receivedError;
  await middleware(socket, (error) => {
    calls += 1;
    receivedError = error;
  });
  assert.equal(calls, 1, 'Socket.IO next must be called exactly once');
  return receivedError;
}

(async () => {
  let revokedCheck;
  const realVerifier = createFirebaseTokenVerifier({
    auth: { verifyIdToken: async (_token, checkRevoked) => {
      revokedCheck = checkRevoked;
      return { uid: 'revocation-checked-user', exp: 1900000001, role: 'supervisor' };
    } }
  });
  const revocationMiddleware = createMobileSocketAuthMiddleware({ verifyFirebaseIdToken: realVerifier });
  const revocationSocket = { handshake: { auth: { firebaseIdToken: 'r'.repeat(30) } } };
  assert.equal(await invoke(revocationMiddleware, revocationSocket), undefined);
  assert.equal(revokedCheck, true, 'Firebase revocation checking must remain enabled');
  assert.equal(revocationSocket.data.uid, 'revocation-checked-user');

  const roleVerifier = createFirebaseTokenVerifier({
    auth: { verifyIdToken: async () => ({ uid: 'role-user', role: 'operator' }) }
  });
  assert.deepEqual(await roleVerifier('v'.repeat(30)), {
    uid: 'role-user', email: null, exp: undefined, role: 'operator'
  });
  const unknownRoleVerifier = createFirebaseTokenVerifier({
    auth: { verifyIdToken: async () => ({ uid: 'unknown-role-user', role: 'root' }) }
  });
  assert.equal((await unknownRoleVerifier('w'.repeat(30))).role, null);

  let verifiedToken;
  const middleware = createMobileSocketAuthMiddleware({
    verifyFirebaseIdToken: async (token) => {
      verifiedToken = token;
      return { uid: 'firebase-user-42', email: 'user@example.test', exp: 1900000000 };
    }
  });
  const socket = {
    handshake: { auth: { firebaseIdToken: 'a'.repeat(30), uid: 'attacker-controlled-uid' } },
    data: {}
  };
  assert.equal(await invoke(middleware, socket), undefined);
  assert.equal(verifiedToken, 'a'.repeat(30));
  assert.equal(socket.data.uid, 'firebase-user-42');
  assert.equal(socket.data.firebaseUser.email, 'user@example.test');

  let verifierCalls = 0;
  const missingTokenMiddleware = createMobileSocketAuthMiddleware({
    verifyFirebaseIdToken: async () => { verifierCalls += 1; return { uid: 'unexpected' }; }
  });
  const missingError = await invoke(missingTokenMiddleware, { handshake: { auth: {} }, data: {} });
  assert.equal(missingError.message, 'No autorizado');
  assert.equal(missingError.data.code, 'AUTH_REQUIRED');
  assert.equal(verifierCalls, 0);

  const rejectedMiddleware = createMobileSocketAuthMiddleware({
    verifyFirebaseIdToken: async () => { throw new Error('revoked token / private verifier detail'); }
  });
  const rejectedSocket = { handshake: { auth: { firebaseIdToken: 'b'.repeat(30) } }, data: {} };
  const rejectedError = await invoke(rejectedMiddleware, rejectedSocket);
  assert.equal(rejectedError.message, 'No autorizado');
  assert.equal(rejectedError.data.code, 'AUTH_INVALID');
  assert.equal(rejectedSocket.data.uid, undefined);
  assert.equal(rejectedError.message.includes('private verifier detail'), false);

  let registeredPath;
  let registeredMiddleware;
  const fakeNamespace = { use(fn) { registeredMiddleware = fn; } };
  const fakeIo = { of(path) { registeredPath = path; return fakeNamespace; } };
  assert.equal(registerMobileSocketAuthentication(fakeIo, {
    verifyFirebaseIdToken: async () => ({ uid: 'namespace-user' })
  }), fakeNamespace);
  assert.equal(registeredPath, '/mobile');
  assert.equal(typeof registeredMiddleware, 'function');
  const namespaceSocket = { handshake: { auth: { firebaseIdToken: 'c'.repeat(30) } } };
  assert.equal(await invoke(registeredMiddleware, namespaceSocket), undefined);
  assert.equal(namespaceSocket.data.uid, 'namespace-user');

  assert.throws(() => registerMobileSocketAuthentication({}, {}), /Socket.IO válida/);
  console.log('Mobile Socket.IO Firebase auth tests: PASS');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
