'use strict';

const assert = require('node:assert/strict');
const {
  createDashboardHttpAuthMiddleware,
  readBearerToken,
  createDashboardSocketAuthMiddleware,
  registerDashboardSocketAuthentication
} = require('../dashboard_auth');

function responseRecorder() {
  return {
    statusCode: null,
    body: null,
    status(code) { this.statusCode = code; return this; },
    json(body) { this.body = body; return this; }
  };
}

async function invokeHttp(middleware, authorization, initialAuth) {
  const req = { headers: authorization === undefined ? {} : { authorization }, auth: initialAuth };
  const res = responseRecorder();
  let nextCalls = 0;
  await middleware(req, res, () => { nextCalls += 1; });
  return { req, res, nextCalls };
}

async function invokeSocket(middleware, auth = {}) {
  const socket = { handshake: { auth }, data: {} };
  let calls = 0;
  let receivedError;
  await middleware(socket, (error) => { calls += 1; receivedError = error; });
  assert.equal(calls, 1);
  return { socket, error: receivedError };
}

(async () => {
  const validToken = 's'.repeat(30);
  assert.equal(readBearerToken(`Bearer ${validToken}`), validToken);
  assert.equal(readBearerToken(`Bearer ${'x'.repeat(10)}`), null);
  assert.equal(readBearerToken(`Bearer ${validToken} extra`), null);
  const validIdentity = { uid: 'institution-user', email: 'ops@example.test', exp: 1900000000, role: 'operator' };
  let seenToken;
  const verifier = async (token) => { seenToken = token; return validIdentity; };

  const allowed = await invokeHttp(createDashboardHttpAuthMiddleware({
    verifyFirebaseIdToken: verifier, requiredPermission: 'emergency.resolve'
  }), `Bearer ${validToken}`, { uid: 'attacker', role: 'admin' });
  assert.equal(allowed.nextCalls, 1);
  assert.equal(allowed.res.statusCode, null);
  assert.equal(seenToken, validToken);
  assert.deepEqual(allowed.req.auth, validIdentity);
  assert.equal(Object.isFrozen(allowed.req.auth), true);

  const missing = await invokeHttp(createDashboardHttpAuthMiddleware({ verifyFirebaseIdToken: verifier }));
  assert.equal(missing.res.statusCode, 401);
  assert.equal(missing.res.body.code, 'AUTH_REQUIRED');

  const invalid = await invokeHttp(createDashboardHttpAuthMiddleware({
    verifyFirebaseIdToken: async () => { throw new Error('private firebase detail'); }
  }), `Bearer ${validToken}`);
  assert.equal(invalid.res.statusCode, 401);
  assert.equal(invalid.res.body.code, 'AUTH_INVALID');
  assert.equal(JSON.stringify(invalid.res.body).includes('private firebase detail'), false);

  const noRole = await invokeHttp(createDashboardHttpAuthMiddleware({
    verifyFirebaseIdToken: async () => ({ uid: 'no-role' })
  }), `Bearer ${validToken}`);
  assert.equal(noRole.res.statusCode, 403);
  assert.equal(noRole.res.body.code, 'ROLE_REQUIRED');

  const unknownRole = await invokeHttp(createDashboardHttpAuthMiddleware({
    verifyFirebaseIdToken: async () => ({ uid: 'unknown-role', role: 'root' })
  }), `Bearer ${validToken}`);
  assert.equal(unknownRole.res.statusCode, 403);
  assert.equal(unknownRole.res.body.code, 'ROLE_REQUIRED');

  const denied = await invokeHttp(createDashboardHttpAuthMiddleware({
    verifyFirebaseIdToken: async () => ({ uid: 'viewer-user', role: 'viewer' }),
    requiredPermission: 'emergency.resolve'
  }), `Bearer ${validToken}`);
  assert.equal(denied.res.statusCode, 403);
  assert.equal(denied.res.body.code, 'PERMISSION_DENIED');

  const socketAllowed = await invokeSocket(createDashboardSocketAuthMiddleware({
    verifyFirebaseIdToken: verifier, requiredPermission: 'emergency.resolve'
  }), { firebaseIdToken: validToken, uid: 'spoofed', role: 'admin' });
  assert.equal(socketAllowed.error, undefined);
  assert.equal(socketAllowed.socket.data.uid, 'institution-user');
  assert.equal(socketAllowed.socket.data.role, 'operator');

  const socketNoRole = await invokeSocket(createDashboardSocketAuthMiddleware({
    verifyFirebaseIdToken: async () => ({ uid: 'no-role' })
  }), { firebaseIdToken: validToken });
  assert.equal(socketNoRole.error.data.code, 'ROLE_REQUIRED');

  const socketDenied = await invokeSocket(createDashboardSocketAuthMiddleware({
    verifyFirebaseIdToken: async () => ({ uid: 'viewer-user', role: 'viewer' }),
    requiredPermission: 'emergency.resolve'
  }), { firebaseIdToken: validToken });
  assert.equal(socketDenied.error.data.code, 'PERMISSION_DENIED');

  const socketMissing = await invokeSocket(createDashboardSocketAuthMiddleware({
    verifyFirebaseIdToken: verifier
  }));
  assert.equal(socketMissing.error.data.code, 'AUTH_REQUIRED');

  let registeredPath;
  let registered;
  const namespace = { use(fn) { registered = fn; } };
  const io = { of(path) { registeredPath = path; return namespace; } };
  assert.equal(registerDashboardSocketAuthentication(io, { verifyFirebaseIdToken: verifier }), namespace);
  assert.equal(registeredPath, '/dashboard');
  assert.equal(typeof registered, 'function');

  console.log('Dashboard HTTP/Socket.IO auth tests: PASS');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
