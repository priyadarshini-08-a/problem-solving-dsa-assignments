use BankActivityDB;

// 1. Create a Capped Collection (max 1MB size, max 5000 documents)
db.createCollection("customer_activity_logs", {
  capped: true,
  size: 1048576,
  max: 5000
});

// 2. Insert 20 activity log documents
db.customer_activity_logs.insertMany([
  { customerId: 1000, eventType: "LOGIN", ip: "103.21.44.10", device: "Mobile-Android", timestamp: new Date("2026-12-10T08:00:00Z") },
  { customerId: 1000, eventType: "VIEW_STATEMENT", ip: "103.21.44.10", device: "Mobile-Android", timestamp: new Date("2026-12-10T08:02:00Z") },
  { customerId: 1001, eventType: "LOGIN", ip: "49.36.112.5", device: "Web-Chrome", timestamp: new Date("2026-12-11T09:15:00Z") },
  { customerId: 1000, eventType: "LOGIN", ip: "103.21.44.12", device: "Web-Edge", timestamp: new Date("2026-12-12T10:00:00Z") },
  { customerId: 1002, eventType: "FUND_TRANSFER", ip: "14.139.82.1", device: "Mobile-iOS", timestamp: new Date("2026-12-12T11:30:00Z") },
  { customerId: 1000, eventType: "FUND_TRANSFER", ip: "103.21.44.12", device: "Web-Edge", timestamp: new Date("2026-12-12T11:45:00Z") },
  { customerId: 1000, eventType: "LOGIN", ip: "103.21.44.15", device: "Mobile-Android", timestamp: new Date("2026-12-14T14:20:00Z") },
  { customerId: 1003, eventType: "LOGIN", ip: "117.200.12.9", device: "Web-Safari", timestamp: new Date("2026-12-15T16:00:00Z") },
  { customerId: 1000, eventType: "LOGIN", ip: "103.21.44.18", device: "Mobile-Android", timestamp: new Date("2026-12-16T07:45:00Z") },
  { customerId: 1001, eventType: "LOGOUT", ip: "49.36.112.5", device: "Web-Chrome", timestamp: new Date("2026-12-16T08:10:00Z") },
  { customerId: 1000, eventType: "PASSWORD_CHANGE", ip: "103.21.44.18", device: "Mobile-Android", timestamp: new Date("2026-12-16T08:15:00Z") },
  { customerId: 1000, eventType: "LOGIN", ip: "103.21.44.20", device: "Web-Chrome", timestamp: new Date("2026-12-18T12:00:00Z") },
  { customerId: 1002, eventType: "LOGIN", ip: "14.139.82.4", device: "Mobile-iOS", timestamp: new Date("2026-12-18T13:10:00Z") },
  { customerId: 1000, eventType: "VIEW_BALANCE", ip: "103.21.44.20", device: "Web-Chrome", timestamp: new Date("2026-12-18T13:15:00Z") },
  { customerId: 1004, eventType: "LOGIN", ip: "182.74.99.2", device: "Web-Firefox", timestamp: new Date("2026-12-19T15:00:00Z") },
  { customerId: 1000, eventType: "LOGIN", ip: "103.21.44.22", device: "Mobile-Android", timestamp: new Date("2026-12-20T09:30:00Z") },
  { customerId: 1001, eventType: "LOGIN", ip: "49.36.112.9", device: "Web-Chrome", timestamp: new Date("2026-12-20T10:00:00Z") },
  { customerId: 1003, eventType: "FUND_TRANSFER", ip: "117.200.12.9", device: "Web-Safari", timestamp: new Date("2026-12-20T11:00:00Z") },
  { customerId: 1000, eventType: "LOGOUT", ip: "103.21.44.22", device: "Mobile-Android", timestamp: new Date("2026-12-20T11:20:00Z") },
  { customerId: 1002, eventType: "LOGOUT", ip: "14.139.82.4", device: "Mobile-iOS", timestamp: new Date("2026-12-20T12:00:00Z") }
]);

// 3. Query the last 5 LOGIN events for customerId 1000
db.customer_activity_logs.find(
  { customerId: 1000, eventType: "LOGIN" },
  { _id: 0, customerId: 1, eventType: 1, ip: 1, device: 1, timestamp: 1 }
).sort({ $natural: -1 }).limit(5);
