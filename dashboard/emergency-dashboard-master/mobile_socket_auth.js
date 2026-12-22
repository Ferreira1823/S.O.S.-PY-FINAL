'use strict';

const { createFirebaseTokenVerifier } = require('./mobile_auth');

/**
 * Socket.IO namespace middleware for the citizen mobile client.
 * The authenticated UID is always derived from the verified Firebase token,
 * never from handshake query/auth fields supplied as a UID by the client.
 */
function createMobileSocketAuthMiddleware(options = {}) {
  const verifyFirebaseIdToken = options.verifyFirebaseIdToken || createFirebaseTokenVerifier(options);

  return async function mobileSocketAuth(socket, next) {
    try {
      const token = socket && socket.handshake && socket.handshake.auth
        ? socket.handshake.auth.firebaseIdToken
        : undefined;
      if (typeof token !== 'string' || token.length < 20 || token.length > 10000) {
        const error = new Error('No autorizado');
        error.data = { code: 'AUTH_REQUIRED' };
        return next(error);
      }

      const identity = await verifyFirebaseIdToken(token);
      if (!identity || typeof identity.uid !== 'string' || !identity.uid) {
        const error = new Error('No autorizado');
        error.data = { code: 'AUTH_INVALID' };
        return next(error);
      }

      if (!socket.data || typeof socket.data !== 'object') socket.data = {};
      socket.data.uid = identity.uid;
      socket.data.firebaseUser = {
        uid: identity.uid,
        email: identity.email || null,
        exp: identity.exp
      };
      return next();
    } catch (_error) {
      // Do not leak token, verifier, credential, or Firebase internals to clients.
      const error = new Error('No autorizado');
      error.data = { code: 'AUTH_INVALID' };
      return next(error);
    }
  };
}

/** Attach authentication only to the /mobile namespace. */
function registerMobileSocketAuthentication(io, options = {}) {
  if (!io || typeof io.of !== 'function') {
    throw new TypeError('Se requiere una instancia Socket.IO válida');
  }
  const namespace = io.of('/mobile');
  if (!namespace || typeof namespace.use !== 'function') {
    throw new TypeError('El namespace /mobile no admite middleware');
  }
  namespace.use(createMobileSocketAuthMiddleware(options));
  return namespace;
}

module.exports = { createMobileSocketAuthMiddleware, registerMobileSocketAuthentication };
