// ============================================================================
// Set 1 - Retail Sales Reporting (MongoDB 8.0 - mongosh)
// ============================================================================
use("retail_db");

db.orders.drop();
db.order_items.drop();

db.orders.insertMany([
  { order_id: "O1", customer_id: 1, city: "Chennai",   order_date: ISODate("2026-10-05T00:00:00Z"), status: "COMPLETED", total_amount: 640 },
  { order_id: "O2", customer_id: 1, city: "Chennai",   order_date: ISODate("2026-10-18T00:00:00Z"), status: "COMPLETED", total_amount: 160 },
  { order_id: "O3", customer_id: 1, city: "Chennai",   order_date: ISODate("2026-11-02T00:00:00Z"), status: "COMPLETED", total_amount: 100 },
  { order_id: "O4", customer_id: 1, city: "Chennai",   order_date: ISODate("2026-11-15T00:00:00Z"), status: "PENDING",    total_amount:  50 },
  { order_id: "O5", customer_id: 2, city: "Bengaluru", order_date: ISODate("2026-11-15T00:00:00Z"), status: "COMPLETED", total_amount: 600 },
  { order_id: "O6", customer_id: 3, city: "Chennai",   order_date: ISODate("2026-11-20T00:00:00Z"), status: "COMPLETED", total_amount: 200 },
  { order_id: "O7", customer_id: 4, city: "Mumbai",    order_date: ISODate("2026-12-01T00:00:00Z"), status: "CANCELLED",  total_amount:  40 }
]);

db.order_items.insertMany([
  { order_id: "O1", product_id: "P1", product_name: "Laptop",    status: "COMPLETED", quantity: 1, unit_price: 600 },
  { order_id: "O1", product_id: "P2", product_name: "Mouse",     status: "COMPLETED", quantity: 1, unit_price:  40 },
  { order_id: "O2", product_id: "P3", product_name: "Desk Lamp", status: "COMPLETED", quantity: 2, unit_price:  80 },
  { order_id: "O3", product_id: "P4", product_name: "Notebook",  status: "COMPLETED", quantity: 5, unit_price:  20 },
  { order_id: "O4", product_id: "P5", product_name: "Mug",       status: "PENDING",   quantity: 2, unit_price:  25 },
  { order_id: "O5", product_id: "P1", product_name: "Laptop",    status: "COMPLETED", quantity: 1, unit_price: 600 },
  { order_id: "O6", product_id: "P6", product_name: "Backpack",  status: "COMPLETED", quantity: 2, unit_price: 100 },
  { order_id: "O7", product_id: "P2", product_name: "Mouse",     status: "CANCELLED", quantity: 1, unit_price:  40 }
]);

// Pipeline 1: Month-wise sales
const monthlySales = db.orders.aggregate([
  { $match: { status: { $ne: "CANCELLED" } } },
  {
    $group: {
      _id: { year: { $year: "$order_date" }, month: { $month: "$order_date" } },
      orders_count: { $sum: 1 },
      monthly_revenue: { $sum: "$total_amount" }
    }
  },
  { $sort: { "_id.year": 1, "_id.month": 1 } }
]).toArray();

// Pipeline 2: Top 5 products by revenue
const topProducts = db.order_items.aggregate([
  { $match: { status: { $ne: "CANCELLED" } } },
  {
    $group: {
      _id: { product_id: "$product_id", product_name: "$product_name" },
      total_revenue: { $sum: { $multiply: ["$quantity", "$unit_price"] } }
    }
  },
  { $sort: { total_revenue: -1 } },
  { $limit: 5 }
]).toArray();

// Pipeline 3: Average basket value per city
const avgBasketByCity = db.orders.aggregate([
  { $match: { status: { $ne: "CANCELLED" } } },
  {
    $group: {
      _id: "$city",
      avg_basket_value: { $avg: "$total_amount" }
    }
  },
  { $sort: { avg_basket_value: -1 } }
]).toArray();

printjson({ monthlySales, topProducts, avgBasketByCity });
