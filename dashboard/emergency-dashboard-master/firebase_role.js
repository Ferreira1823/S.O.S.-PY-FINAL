'use strict';

// Firebase Custom Claims son confiables solo después de verifyIdToken(..., true).
// No se admiten aliases, roles enviados por el cliente ni valores desconocidos.
const INSTITUTIONAL_ROLES = Object.freeze(['admin', 'supervisor', 'operator', 'viewer']);

function resolveFirebaseRole(decodedToken) {
  if (!decodedToken || typeof decodedToken !== 'object') return null;
  const role = decodedToken.role;
  return INSTITUTIONAL_ROLES.includes(role) ? role : null;
}

module.exports = { INSTITUTIONAL_ROLES, resolveFirebaseRole };
