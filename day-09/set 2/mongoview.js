const insuranceDb = db.getSiblingDB("insuranceRenewalsDB");

insuranceDb.createView(
  "vw_unresolved_complaints",
  "customerCommunications",
  [
    { $match: { category: "COMPLAINT", status: { $ne: "RESOLVED" } } },
    { $project: { _id: 1, customerId: 1, policyId: 1, channel: 1, status: 1, createdAt: 1 } }
  ]
);

printjson(insuranceDb.vw_unresolved_complaints.find().toArray());