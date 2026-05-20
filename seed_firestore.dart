// // seed_firestore.dart
// //
// // Run ONCE to create the required documents in your live Firestore database.
// // This is only needed for the UI — the test seeds its own data via fake_cloud_firestore.
// //
// // Prerequisites:
// //   1. Firebase project created and connected (flutterfire configure done)
// //   2. Firestore security rules deployed (see firestore.rules)
// //   3. Run from project root: dart run seed_firestore.dart
// //
// // What it creates:
// //   events/dragon_raid  → {slots_filled: 0, max_slots: 15}
// //   events/world_boss   → {name: "World Boss", spawnAt: <24hrs from now>}

// import 'dart:io';

// void main() {
//   // This script just prints the Firebase Console manual steps.
//   // Dart CLI cannot run FlutterFire without a full Flutter app context,
//   // so the cleanest approach is to seed via the Firebase Console directly.
//   // The alternative (a Node.js script) is also shown below.

//   print('');
//   print('============================================================');
//   print('  Project Aether — Firestore Seed Instructions');
//   print('============================================================');
//   print('');
//   print('OPTION A: Firebase Console (easiest, no extra tools)');
//   print('─────────────────────────────────────────────────────');
//   print('1. Go to https://console.firebase.google.com');
//   print('2. Select your project → Firestore Database');
//   print('');
//   print('Create document 1:');
//   print('  Collection : events');
//   print('  Document ID: dragon_raid');
//   print('  Fields:');
//   print('    slots_filled  (number) = 0');
//   print('    max_slots     (number) = 15');
//   print('');
//   print('Create document 2:');
//   print('  Collection : events');
//   print('  Document ID: world_boss');
//   print('  Fields:');
//   print('    name     (string)    = "World Boss"');
//   print('    spawnAt  (timestamp) = <pick a time 24 hours from now>');
//   print('');
//   print('──────────────────────────────────────────────────────');
//   print('OPTION B: Node.js seed script (if you have Node installed)');
//   print('──────────────────────────────────────────────────────');
//   print('');
//   print('1. npm install firebase-admin');
//   print('2. Download your service account key from:');
//   print(
//       '   Firebase Console → Project Settings → Service Accounts → Generate new private key');
//   print('3. Save it as serviceAccountKey.json in the project root');
//   print('4. Run: node seed.js');
//   print('');
//   print('(seed.js content is printed below — copy it to a file named seed.js)');
//   print('');

//   // Print the Node.js seed script content directly
//   const String nodeScript = r"""
// // seed.js — run with: node seed.js
// const admin = require('firebase-admin');
// const serviceAccount = require('./serviceAccountKey.json');

// admin.initializeApp({
//   credential: admin.credential.cert(serviceAccount)
// });

// const db = admin.firestore();

// async function seed() {
//   // Raid document — only create if it doesn't exist
//   const raidRef = db.collection('events').doc('dragon_raid');
//   const raidSnap = await raidRef.get();
//   if (!raidSnap.exists) {
//     await raidRef.set({ slots_filled: 0, max_slots: 15 });
//     console.log('✅ Created events/dragon_raid');
//   } else {
//     console.log('ℹ️  events/dragon_raid already exists — skipping');
//   }

//   // Boss document — 24 hours from now
//   const bossRef = db.collection('events').doc('world_boss');
//   const bossSnap = await bossRef.get();
//   if (!bossSnap.exists) {
//     const spawnAt = new Date(Date.now() + 24 * 60 * 60 * 1000);
//     await bossRef.set({ name: 'World Boss', spawnAt: spawnAt });
//     console.log('✅ Created events/world_boss');
//   } else {
//     console.log('ℹ️  events/world_boss already exists — skipping');
//   }

//   console.log('');
//   console.log('Seed complete. Your UI should now work.');
//   process.exit(0);
// }

// seed().catch(err => {
//   console.error('❌ Seed failed:', err);
//   process.exit(1);
// });
// """;

//   print(nodeScript);

//   print('============================================================');
//   print('REMINDER: Also deploy your security rules before testing UI:');
//   print('  firebase deploy --only firestore:rules');
//   print('============================================================');
//   print('');

//   exit(0);
// }
