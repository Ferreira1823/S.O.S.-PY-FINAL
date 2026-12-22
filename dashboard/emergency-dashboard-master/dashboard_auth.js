'use strict';

const { createFirebaseTokenVerifier } = require('./mobile_auth');
const { roleHasPermission } = require('./authz');

const TOKEN_PATTERN = /^Bearer ([^\\s]+)$/i;

function readBearerToken(header) {
  if (typeof header !== 'string') return null;
  const match = TOKEN_PATTERN.exec(header.trim());
  if (!match) return null;
  const token = match[1];
  return token.length >= 20 && token.length <= 10000 ? token : null;
}

function resolveDashboardIdentity(identity) {
  if (!identity || typeof identity.uid !== 'string' || !identity.uid) return 'AUTH_INVALID';
  if (!['admin', 'supervisor', 'operator', 'viewer'].includes(identity.role)) return 'ROLE_REQUIRED';
  return null;
}

function createDashboardHttpAuthMiddleware(options = {}) {
  const verifyFirebaseIdToken = options.verifyFirebaseIdToken || createFirebaseTokenVerifier(options);
  const requiredPermission = options.requiredPermission;

  return async function dashboardHttpAuth(req, res, next) {
    const token = readBearerToken(req && req.headers ? req.headers.authorization : undefined);
    if (!token) return res.status(401).json({ error: 'No autorizado', code: 'AUTH_REQUIRED' });

    let identity;
    try {
      identity = await verifyFirebaseIdToken(token);
    } catch (_error) {
      return res.status(401).json({ error: 'No autorizado', code: 'AUTH_INVALID' });
    }

    const identityError = resolveDashboardIdentity(identity);
    if (identityError) {
      const code = identityError === 'ROLE_REQUIRED' ? 'ROLE_REQUIRED' : 'AUTH_INVALID';
      return res.status(code === 'ROLE_REQUIRED' ? 403 : 401).json({ error: 'Acceso denegado', code });
    }
    if (requiredPermission && !roleHasPermission(identity.role, requiredPermission)) {
      return res.status(403).json({ error: 'Acceso denegado', code: 'PERMISSION_DENIED' });
    }

    req.auth = Object.freeze({
      uid: identity.uid,
      email: identity.email || null,
      exp: identity.exp,
      role: identity.role
    });
    return next();
  };
}

function createDashboardSocketAuthMiddleware(options = {}) {
  const verifyFirebaseIdToken = options.verifyFirebaseIdToken || createFirebaseTokenVerifier(options);
  const requiredPermission = options.requiredPermission;

  return async function dashboardSocketAuth(socket, next) {
    const token = socket && socket.handshake && socket.handshake.auth
      ? socket.handshake.auth.firebaseIdToken
      : undefined;
    if (typeof token !== 'string' || token.length < 20 || token.length > 10000) {
      const error = new Error('No autorizado');
      error.data = { code: 'AUTH_REQUIRED' };
      return next(error);
    }

    try {
      const identity = await verifyFirebaseIdToken(token);
      const identityError = resolveDashboardIdentity(identity);
      if (identityError) {
        const error = new Error('Acceso denegado');
        error.data = { code: identityError };
        return next(error);
      }
      if (requiredPermission && !roleHasPermission(identity.role, requiredPermission)) {
        const error = new Error('Acceso denegado');
        error.data = { code: 'PERMISSION_DENIED' };
        return next(error);
      }
      if (!socket.data || typeof socket.data !== 'object') socket.data = {};
      socket.data.uid = identity.uid;
      socket.data.role = identity.role;
      socket.data.firebaseUser = Object.freeze({
        uid: identity.uid,
        email: identity.email || null,
        exp: identity.exp,
        role: identity.role
      });
      return next();
    } catch (_error) {
      const error = new Error('No autorizado');
      error.data = { code: 'AUTH_INVALID' };
      return next(error);
    }
  };
}

function registerDashboardSocketAuthentication(io, options = {}) {
  if (!io || typeof io.of !== 'function') {
    throw new TypeError('Se requiere una instancia Socket.IO válida');
  }
  const namespace = io.of('/dashboard');
  if (!namespace || typeof namespace.use !== 'function') {
    throw new TypeError('El namespace /dashboard no admite middleware');
  }
  namespace.use(createDashboardSocketAuthMiddleware(options));
  return namespace;
}

module.exports = {
  readBearerToken,
  createDashboardHttpAuthMiddleware,
  createDashboardSocketAuthMiddleware,
  registerDashboardSocketAuthentication
};
