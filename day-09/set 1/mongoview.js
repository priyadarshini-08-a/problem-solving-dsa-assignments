// Day 9 - Set 1: MongoDB 8.0 View for Order Status Counts
const fulfilmentDb = db.getSiblingDB("retailFulfilmentDB");

fulfilmentDb.createView(
  "vw_order_status_counts",
  "orders",
  [
    { $group: { _id: "$status", orderCount: { $sum: 1 }, totalAmount: { $sum: "$subtotal" } } },
    { $sort: { orderCount: -1 } }
  ]
);

printjson(fulfilmentDb.vw_order_status_counts.find().toArray());