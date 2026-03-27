const admin = require("firebase-admin");
const serviceAccount = require("./serviceAccountKey.json");

admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
const db = admin.firestore();

// Paste the 187 routes here as an array
const routes = [
  {
    busName: "Achim Paribahan Bus Route (আছিম পরিবহন)",
    stops: ["Gabtoli","Technical","Ansar Camp","Mirpur 1","Sony Cinema Hall",
            "Mirpur 2","Mirpur 10","Mirpur 11","Purobi","Kalshi","ECB Square",
            "MES","Shewra","Kuril Bishwa Road","Nadda","Bashundhara","Bashotla",
            "Shahjadpur","Uttar Badda","Badda","Madhya Badda","Merul",
            "Rampura Bridge","Banasree","Demra Staff Quarter"],
  },
  // Add remaining routes here...
];

async function seed() {
  const batchSize = 500;
  let batch = db.batch();
  let count = 0;
  const allStops = new Set();

  for (const r of routes) {
    const ref = db.collection("routes").doc();
    batch.set(ref, {
      busName: r.busName,
      busNameBn: r.busNameBn || "",
      stops: r.stops,
      startPoint: r.stops[0],
      endPoint: r.stops[r.stops.length - 1],
      isApproved: true,
      createdBy: "admin",
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    r.stops.forEach(s => allStops.add(s));
    count++;

    if (count % batchSize === 0) {
      await batch.commit();
      batch = db.batch();
    }
  }

  // Store stop index for autocomplete
  batch.set(db.collection("search_index").doc("stops_list"), {
    allStops: Array.from(allStops).sort(),
  });

  await batch.commit();
  console.log(`Seeded ${routes.length} routes, ${allStops.size} unique stops.`);
}

seed();
