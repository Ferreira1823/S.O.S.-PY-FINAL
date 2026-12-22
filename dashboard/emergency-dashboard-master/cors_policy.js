'use strict';

const ENV_NAME = 'DASHBOARD_CORS_ORIGINS';

function normalizeOrigin(value) {
  if (typeof value !== 'string' || value.length === 0) {
    throw new Error('CORS origin must be a non-empty string');
  }
  if (value === '*' || value.includes('*') || value === 'null') {
    throw new Error('Wildcard and opaque CORS origins are not allowed');
  }

  let parsed;
  try {
    parsed = new URL(value);
  } catch {
    throw new Error(`Invalid CORS origin: ${value}`);
  }

  if (!['http:', 'https:'].includes(parsed.protocol) ||
      parsed.username || parsed.password ||
      parsed.pathname !== '/' || parsed.search || parsed.hash ||
      parsed.origin !== value) {
    throw new Error(`CORS value must be a canonical HTTP(S) origin without path: ${value}`);
  }
  return parsed.origin;
}

function parseAllowedOrigins(value) {
  if (typeof value !== 'string' || value.trim() === '') {
    throw new Error(`${ENV_NAME} is required and must contain at least one explicit origin`);
  }

  const entries = value.split(',').map((entry) => entry.trim());
  if (entries.some((entry) => entry === '')) {
    throw new Error(`${ENV_NAME} contains an empty origin`);
  }

  const origins = entries.map(normalizeOrigin);
  if (new Set(origins).size !== origins.length) {
    throw new Error(`${ENV_NAME} contains duplicate origins`);
  }
  return Object.freeze(origins);
}

function createCorsPolicy(allowedOrigins) {
  if (!Array.isArray(allowedOrigins) || allowedOrigins.length === 0) {
    throw new Error('CORS policy requires a non-empty array of explicit origins');
  }
  const normalized = parseAllowedOrigins(allowedOrigins.join(','));
  const allowed = new Set(normalized);

  function isOriginAllowed(origin) {
    // Requests without Origin (native apps, health checks and server-to-server) are not CORS requests.
    return origin === undefined || origin === null || origin === '' || allowed.has(origin);
  }

  function originCallback(origin, callback) {
    if (typeof callback !== 'function') {
      throw new TypeError('CORS callback must be a function');
    }
    callback(null, isOriginAllowed(origin));
  }

  return Object.freeze({
    allowedOrigins: normalized,
    isOriginAllowed,
    originCallback
  });
}

function createCorsPolicyFromEnv(env = process.env) {
  if (!env || typeof env !== 'object') {
    throw new TypeError('Environment configuration must be an object');
  }
  return createCorsPolicy(parseAllowedOrigins(env[ENV_NAME]));
}

module.exports = {
  ENV_NAME,
  parseAllowedOrigins,
  createCorsPolicy,
  createCorsPolicyFromEnv
};
