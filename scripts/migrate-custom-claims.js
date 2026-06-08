/**
 * Migración de Custom Claims
 * ===========================
 * Asigna custom claims ({ role }) a todos los usuarios existentes
 * basándose en su rol almacenado en Firestore (users/{uid}.role).
 *
 * Uso:
 *   export GOOGLE_APPLICATION_CREDENTIALS="ruta/a/service-account-key.json"
 *   node scripts/migrate-custom-claims.js
 *
 * Sin key file: usar `firebase login` y el script usará ADC.
 *   firebase login
 *   node scripts/migrate-custom-claims.js
 */

const admin = require('firebase-admin');
const { initializeApp, applicationDefault } = require('firebase-admin/app');

// Intentar con credenciales por defecto (ADC) o service account
try {
  admin.initializeApp({
    credential: applicationDefault(),
    projectId: 'bridgemind-e8d53',
  });
} catch (e) {
  admin.initializeApp({
    projectId: 'bridgemind-e8d53',
  });
}

const db = admin.firestore();
const auth = admin.auth();

async function migrateClaims() {
  console.log('📥 Leyendo usuarios desde Firestore...\n');

  const snapshot = await db.collection('users').get();

  if (snapshot.empty) {
    console.log('⚠️  No hay usuarios en Firestore.');
    return;
  }

  console.log(`📊 Total usuarios encontrados: ${snapshot.size}\n`);

  const results = { success: 0, skipped: 0, error: 0 };

  for (const doc of snapshot.docs) {
    const uid = doc.id;
    const data = doc.data();
    const role = data?.role;

    if (!role || !['patient', 'psychologist'].includes(role)) {
      console.log(`  ⏭️  ${uid}: sin rol válido ("${role}"), se omite`);
      results.skipped++;
      continue;
    }

    try {
      await auth.setCustomUserClaims(uid, { role });
      console.log(`  ✅ ${uid}: role=${role}`);
      results.success++;
    } catch (error) {
      console.error(`  ❌ ${uid}: ${error.message}`);
      results.error++;
    }
  }

  console.log('\n═══════════════════════════════════════');
  console.log('  RESUMEN');
  console.log('═══════════════════════════════════════');
  console.log(`  ✅ Asignados:  ${results.success}`);
  console.log(`  ⏭️  Omitidos:   ${results.skipped}`);
  console.log(`  ❌ Con error:  ${results.error}`);
  console.log('═══════════════════════════════════════\n');
}

migrateClaims().catch(console.error);
