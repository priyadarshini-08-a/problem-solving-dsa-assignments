// ============================================================================
// Set 3 - Telecom Usage and Billing Reporting (MongoDB 8.0 - mongosh)
// Task 5: Three Aggregation Pipelines on usage_events collection
// ============================================================================
use("telecom_db");

db.usage_events.drop();

db.usage_events.insertMany([
  { event_id: "E1", tower_id: "TWR-CHN-01", event_time: ISODate("2026-11-15T10:15:00Z"), session_minutes: 12, data_mb: 150 },
  { event_id: "E2", tower_id: "TWR-CHN-01", event_time: ISODate("2026-11-15T10:42:00Z"), session_minutes: 18, data_mb: 250 },
  { event_id: "E3", tower_id: "TWR-BLR-02", event_time: ISODate("2026-11-15T11:05:00Z"), session_minutes: 30, data_mb: 500 },
  { event_id: "E4", tower_id: "TWR-CHN-01", event_time: ISODate("2026-11-15T18:20:00Z"), session_minutes: 25, data_mb: 400 },
  { event_id: "E5", tower_id: "TWR-DEL-03", event_time: ISODate("2026-11-15T18:55:00Z"), session_minutes: 15, data_mb: 200 },
  { event_id: "E6", tower_id: "TWR-BLR-02", event_time: ISODate("2026-11-15T19:10:00Z"), session_minutes: 20, data_mb: 300 }
]);

// Pipeline 1 (Q5.1): Hourly usage
const hourlyUsage = db.usage_events.aggregate([
  {
    $group: {
      _id: { $hour: "$event_time" },
      event_count: { $sum: 1 },
      total_data_mb: { $sum: "$data_mb" }
    }
  },
  { $sort: { _id: 1 } }
]).toArray();

// Pipeline 2 (Q5.2): Average session length (minutes)
const avgSessionLength = db.usage_events.aggregate([
  {
    $group: {
      _id: null,
      total_sessions: { $sum: 1 },
      avg_session_minutes: { $avg: "$session_minutes" }
    }
  }
]).toArray();

// Pipeline 3 (Q5.3): Busiest cell tower
const busiestCellTower = db.usage_events.aggregate([
  {
    $group: {
      _id: "$tower_id",
      event_count: { $sum: 1 },
      total_data_mb: { $sum: "$data_mb" }
    }
  },
  { $sort: { event_count: -1, total_data_mb: -1 } },
  { $limit: 1 }
]).toArray();

printjson({
  hourlyUsage,
  avgSessionLength,
  busiestCellTower
});
