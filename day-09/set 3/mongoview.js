const telecomDb = db.getSiblingDB("telecomFollowUpDB");

telecomDb.createView(
  "vw_unread_notifications_per_subscriber",
  "notification_log",
  [
    { $match: { read: false } },
    { $group: { _id: "$subscriber_id", unreadCount: { $sum: 1 } } },
    { $sort: { unreadCount: -1 } }
  ]
);

printjson(telecomDb.vw_unread_notifications_per_subscriber.find().toArray());