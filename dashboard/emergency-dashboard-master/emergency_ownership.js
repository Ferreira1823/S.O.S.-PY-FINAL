'use strict';

// SQLite ownership primitives. UID must come from a verified Firebase token,
// never from a mobile message payload.
function migrateOwnerUid(db) {
  if (!db || typeof db.all !== 'function' || typeof db.run !== 'function') {
    return Promise.reject(new TypeError('SQLite database adapter required'));
  }
  return new Promise((resolve, reject) => {
    db.all('PRAGMA table_info(emergencies)', [], (error, columns) => {
      if (error) return reject(error);
      if ((columns || []).some((column) => column.name === 'owner_uid')) return resolve(false);
      db.run('ALTER TABLE emergencies ADD COLUMN owner_uid TEXT', (alterError) => {
        if (alterError) return reject(alterError);
        resolve(true);
      });
    });
  });
}

function requireUid(uid) {
  if (typeof uid !== 'string' || !uid.trim()) throw new TypeError('Verified Firebase UID required');
  return uid;
}

async function getOwnedEmergency(db, emergencyId, verifiedUid) {
  const uid = requireUid(verifiedUid);
  return new Promise((resolve, reject) => {
    db.get('SELECT * FROM emergencies WHERE id = ? AND owner_uid = ?', [emergencyId, uid],
      (error, row) => error ? reject(error) : resolve(row || null));
  });
}

async function updateOwnedEmergency(db, emergencyId, verifiedUid, updateSql, updateParams) {
  const uid = requireUid(verifiedUid);
  if (typeof updateSql !== 'string' || !/^UPDATE emergencies SET /i.test(updateSql) ||
      !/WHERE id = \?$/i.test(updateSql.trim())) {
    return Promise.reject(new TypeError('Only a parameterized emergencies UPDATE ending in WHERE id = ? is accepted'));
  }
  return new Promise((resolve, reject) => {
    db.run(updateSql.replace(/WHERE id = \?$/i, 'WHERE id = ? AND owner_uid = ?'),
      [...updateParams, emergencyId, uid], function (error) {
        if (error) return reject(error);
        resolve(this.changes > 0);
      });
  });
}

async function createOwnedEmergency(db, insertSql, params, verifiedUid) {
  const uid = requireUid(verifiedUid);
  if (typeof insertSql !== 'string' || !/^INSERT INTO emergencies\s*\([^)]*owner_uid[^)]*\)/i.test(insertSql)) {
    return Promise.reject(new TypeError('Parameterized emergencies INSERT required'));
  }
  return new Promise((resolve, reject) => {
    db.run(insertSql, [...params, uid], function (error) {
      if (error) return reject(error);
      resolve(this.lastID);
    });
  });
}

module.exports = { migrateOwnerUid, getOwnedEmergency, updateOwnedEmergency, createOwnedEmergency };
