'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const source = fs.readFileSync(path.join(__dirname, '..', 'server.js'), 'utf8');

assert.match(source, /registerMobileSocketAuthentication\(io\)/);
assert.match(source, /async function handleMobileMessage\(data, socket\)/);
assert.match(source, /socket\.data\.uid/);
assert.match(source, /ownerUid: socket && socket\.data && socket\.data\.uid/);

const handlers = [
  ['emergency_activated', 'handleEmergencyActivated'],
  ['emergency_resolved', 'handleEmergencyResolved'],
  ['location_update', 'handleLocationUpdate'],
  ['emergency_cancelled', 'handleEmergencyCancelled']
];
for (const [event, handler] of handlers) {
  const dispatch = new RegExp(`case '${event}':[\\s\\S]{0,500}${handler}\\(data, socket\\)`);
  assert.match(source, dispatch, `${event} must pass the authenticated socket`);
}

for (const name of ['handleEmergencyResolved', 'handleLocationUpdate', 'handleEmergencyCancelled']) {
  const start = source.indexOf(`async function ${name}`);
  assert.notEqual(start, -1, `${name} must exist`);
  const next = source.indexOf('\nasync function ', start + 1);
  const body = source.slice(start, next === -1 ? source.length : next);
  assert.match(body, /socket\.data\.uid/, `${name} must derive UID from socket.data.uid`);
  assert.match(body, /db\.getOwnedEmergency\(data\.emergencyId, verifiedUid\)/, `${name} must read by owner UID`);
  assert.match(body, /db\.updateOwnedEmergency\(emergency, verifiedUid\)/, `${name} must update by owner UID`);
}

const activationStart = source.indexOf('async function handleEmergencyActivated');
const activationEnd = source.indexOf('\nasync function handleEmergencyResolved', activationStart);
const activation = source.slice(activationStart, activationEnd);
assert.match(activation, /ownerUid: socket && socket\.data && socket\.data\.uid/);
assert.match(activation, /await db\.createEmergency\(emergency\)/);
console.log('mobile handler ownership contract: PASS');