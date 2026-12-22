'use strict';

const assert = require('node:assert/strict');
const {
  parseAllowedOrigins,
  createCorsPolicy,
  createCorsPolicyFromEnv
} = require('../cors_policy');

const expected = ['https://dashboard.example.org', 'http://localhost:3000'];
assert.deepEqual(parseAllowedOrigins(expected.join(',')), expected);
assert.throws(() => parseAllowedOrigins(undefined), /DASHBOARD_CORS_ORIGINS is required/);
assert.throws(() => parseAllowedOrigins(''), /DASHBOARD_CORS_ORIGINS is required/);
assert.throws(() => parseAllowedOrigins('https://dashboard.example.org,'), /empty origin/);
assert.throws(() => parseAllowedOrigins('*'), /Wildcard/);
assert.throws(() => parseAllowedOrigins('https://*.example.org'), /Wildcard/);
assert.throws(() => parseAllowedOrigins('null'), /Wildcard and opaque/);
assert.throws(() => parseAllowedOrigins('https://dashboard.example.org/admin'), /without path/);
assert.throws(() => parseAllowedOrigins('https://user:pass@example.org'), /without path/);
assert.throws(() => parseAllowedOrigins('ftp://dashboard.example.org'), /without path/);
assert.throws(() => parseAllowedOrigins('https://dashboard.example.org,https://dashboard.example.org'), /duplicate/);

const policy = createCorsPolicyFromEnv({ DASHBOARD_CORS_ORIGINS: expected.join(',') });
assert.deepEqual(policy.allowedOrigins, expected);
assert.equal(policy.isOriginAllowed('https://dashboard.example.org'), true);
assert.equal(policy.isOriginAllowed('http://localhost:3000'), true);
assert.equal(policy.isOriginAllowed('https://evil.example.org'), false);
assert.equal(policy.isOriginAllowed(undefined), true);
assert.equal(policy.isOriginAllowed(''), true);

let callbackResult;
policy.originCallback('https://dashboard.example.org', (error, allowed) => {
  assert.equal(error, null);
  callbackResult = allowed;
});
assert.equal(callbackResult, true);
policy.originCallback('https://evil.example.org', (error, allowed) => {
  assert.equal(error, null);
  callbackResult = allowed;
});
assert.equal(callbackResult, false);

console.log('CORS policy tests: PASS');
