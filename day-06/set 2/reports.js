// ============================================================================
// Question 5: MongoDB 8.0 Aggregation Pipelines on claims_notes collection
// ============================================================================

use("insurance_db");

db.claims_notes.drop();

db.claims_notes.insertMany([
  {
    claim_id: "C101",
    status: "SETTLED",
    damage_category: "Collision",
    filed_date: ISODate("2026-05-01T00:00:00Z"),
    settled_date: ISODate("2026-05-11T00:00:00Z"),
    note: "Front bumper replaced."
  },
  {
    claim_id: "C102",
    status: "SETTLED",
    damage_category: "Medical",
    filed_date: ISODate("2026-07-10T00:00:00Z"),
    settled_date: ISODate("2026-07-25T00:00:00Z"),
    note: "Hospitalization reimbursement."
  },
  {
    claim_id: "C103",
    status: "OPEN",
    damage_category: "Medical",
    filed_date: ISODate("2026-10-01T00:00:00Z"),
    settled_date: null,
    note: "Awaiting discharge summary."
  },
  {
    claim_id: "C104",
    status: "SETTLED",
    damage_category: "Collision",
    filed_date: ISODate("2026-08-12T00:00:00Z"),
    settled_date: ISODate("2026-08-20T00:00:00Z"),
    note: "Rear fender repair."
  },
  {
    claim_id: "C105",
    status: "REJECTED",
    damage_category: "Theft",
    filed_date: ISODate("2026-09-01T00:00:00Z"),
    settled_date: null,
    note: "Policy exclusion applied."
  },
  {
    claim_id: "C106",
    status: "SETTLED",
    damage_category: "Water Damage",
    filed_date: ISODate("2026-10-05T00:00:00Z"),
    settled_date: ISODate("2026-10-17T00:00:00Z"),
    note: "Basement pipe leak."
  },
  {
    claim_id: "C107",
    status: "OPEN",
    damage_category: "Collision",
    filed_date: ISODate("2026-11-12T00:00:00Z"),
    settled_date: null,
    note: "Surveyor report pending."
  }
]);

// Q5.1: Claims per status
const claimsPerStatus = db.claims_notes.aggregate([
  {
    $group: {
      _id: "$status",
      claim_count: { $sum: 1 }
    }
  },
  { $sort: { claim_count: -1 } }
]).toArray();

// Q5.2: Average settlement time (in days) for settled claims
const avgSettlementTime = db.claims_notes.aggregate([
  {
    $match: {
      status: "SETTLED",
      settled_date: { $ne: null }
    }
  },
  {
    $project: {
      settlement_days: {
        $divide: [
          { $subtract: ["$settled_date", "$filed_date"] },
          1000 * 60 * 60 * 24
        ]
      }
    }
  },
  {
    $group: {
      _id: null,
      settled_claims: { $sum: 1 },
      avg_settlement_days: { $avg: "$settlement_days" }
    }
  }
]).toArray();

// Q5.3: Top three damage categories
const topThreeDamageCategories = db.claims_notes.aggregate([
  {
    $group: {
      _id: "$damage_category",
      claim_count: { $sum: 1 }
    }
  },
  { $sort: { claim_count: -1 } },
  { $limit: 3 }
]).toArray();

printjson({
  claimsPerStatus,
  avgSettlementTime,
  topThreeDamageCategories
});
