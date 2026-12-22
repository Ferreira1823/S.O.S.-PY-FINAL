'use strict';
const assert = require('node:assert/strict');
const { migrateOwnerUid, getOwnedEmergency, updateOwnedEmergency, createOwnedEmergency } = require('../emergency_ownership');

(async () => {
  let columns = [{ name: 'id' }];
  let altered = 0;
  const migrationDb = {
    all(sql, params, cb) { assert.match(sql, /PRAGMA table_info/); cb(null, columns); },
    run(sql, cb) { assert.match(sql, /ALTER TABLE emergencies ADD COLUMN owner_uid TEXT/); altered++; columns.push({ name: 'owner_uid' }); cb(null); }
  };
  assert.equal(await migrateOwnerUid(migrationDb), true);
  assert.equal(await migrateOwnerUid(migrationDb), false);
  assert.equal(altered, 1);

  let lastQuery;
  const queryDb = { get(sql, params, cb) { lastQuery = { sql, params }; cb(null, null); } };
  assert.equal(await getOwnedEmergency(queryDb, 'e-1', 'uid-A'), null);
  assert.deepEqual(lastQuery.params, ['e-1', 'uid-A']);
  assert.match(lastQuery.sql, /id = \? AND owner_uid = \?/);
  await assert.rejects(() => getOwnedEmergency(queryDb, 'e-1', ''), /UID/);

  let updateCall;
  const updateDb = { run(sql, params, cb) {
    updateCall = { sql, params };
    cb.call({ changes: 0 }, null);
  } };
  assert.equal(await updateOwnedEmergency(updateDb, 'e-1', 'uid-B', 'UPDATE emergencies SET status = ? WHERE id = ?', ['resolved']), false);
  assert.match(updateCall.sql, /WHERE id = \? AND owner_uid = \?$/);
  assert.deepEqual(updateCall.params, ['resolved', 'e-1', 'uid-B']);

  let insertCall;
  const insertDb = { run(sql, params, cb) { insertCall = { sql, params }; cb.call({ lastID: 7 }, null); } };
  assert.equal(await createOwnedEmergency(insertDb, 'INSERT INTO emergencies (id, status, owner_uid) VALUES (?, ?, ?)', ['e-1', 'active'], 'uid-A'), 7);
  assert.deepEqual(insertCall.params, ['e-1', 'active', 'uid-A']);
  await assert.rejects(() => createOwnedEmergency(insertDb, 'INSERT INTO emergencies (id) VALUES (?)', ['e-2'], null), /UID/);
  console.log('Emergency ownership tests: PASS');
})().catch((error) => { console.error(error); process.exitCode = 1; });
