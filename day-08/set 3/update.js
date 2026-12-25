const db = db.getSiblingDB("retailInventoryDB");

// Single-document atomic conditional decrement (no multi-document transaction needed)
const res = db.products.updateOne(
  { _id: 1, stock_qty: { $gte: 2 } },
  { $inc: { stock_qty: -2 } }
);

printjson({
  matchedCount: res.matchedCount,
  modifiedCount: res.modifiedCount
});