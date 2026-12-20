'use strict';

// Gate de seguridad para piloto: sugerir no equivale a despachar.
const assert = require('assert');
const fs = require('fs');
const path = require('path');
const server = fs.readFileSync(path.join(__dirname, '..', 'server.js'), 'utf8');

const recommendationRoute = server.match(/app\\.get\\('\\/api\\/emergencies\\/:id\\/recommended-units',[\\s\\S]*?\\n\\}\\);/);
assert.ok(recommendationRoute, 'Debe existir una ruta de recomendación separada');
assert.match(recommendationRoute[0], /requirePermission\\('emergency\\.assign'\\)/);
assert.match(recommendationRoute[0], /dispatchRequiresOperatorConfirmation\\s*:\\s*true/);
assert.doesNotMatch(recommendationRoute[0], /assignPoliceUnit\\s*\\(/);

const assignRoute = server.match(/app\\.post\\('\\/api\\/emergencies\\/:id\\/assign-unit',[\\s\\S]*?\\n\\}\\);/);
assert.ok(assignRoute, 'Debe existir una ruta de asignación explícita');
assert.match(assignRoute[0], /requirePermission\\('emergency\\.assign'\\)/);
assert.match(assignRoute[0], /db\\.assignPoliceUnit\\(emergencyId, unitId, req\\.authUser\\.sub\\)/);
assert.match(assignRoute[0], /writeAudit\\(req, 'police_unit_assigned'/);

console.log('pilot_dispatch_safety.test.js: PASS — recomendación no despacha; asignación explícita, autorizada y auditada');
