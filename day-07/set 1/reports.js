// Day 7 - Set 1: Logistics Shipment Analysis (MongoDB 8.0)
use("logisticsDB");

// Pipeline 1: Shipments with their delivery events
db.shipments.aggregate([
  {
    $lookup: {
      from: "deliveryEvents",
      localField: "shipment_id",
      foreignField: "shipment_id",
      as: "events"
    }
  }
]);

// Pipeline 2: Customers with their shipments
db.customers.aggregate([
  {
    $lookup: {
      from: "shipments",
      localField: "customer_id",
      foreignField: "customer_id",
      as: "shipments"
    }
  }
]);

// Pipeline 3: Carriers with delay statistics
db.carriers.aggregate([
  {
    $lookup: {
      from: "shipments",
      localField: "carrier_id",
      foreignField: "carrier_id",
      as: "carrier_shipments"
    }
  },
  { $unwind: { path: "$carrier_shipments", preserveNullAndEmptyArrays: true } },
  {
    $group: {
      _id: { carrier_id: "$carrier_id", carrier_name: "$carrier_name" },
      totalShipments: { $sum: { $cond: [{ $ifNull: ["$carrier_shipments", false] }, 1, 0] } },
      avgDelayDays: { $avg: "$carrier_shipments.delay_days" }
    }
  },
  { $sort: { avgDelayDays: -1 } }
]);