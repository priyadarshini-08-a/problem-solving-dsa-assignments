// Day 7 - Set 3: Retail Returns & Refunds (MongoDB 8.0)
use("retailReturnsDB");

// Pipeline 1: Returns joined with customer feedback
db.returns.aggregate([
  {
    $lookup: {
      from: "returnsFeedback",
      localField: "return_id",
      foreignField: "return_id",
      as: "feedback"
    }
  }
]);

// Pipeline 2: Feedback enriched with product info and rating filter
db.returnsFeedback.aggregate([
  { $match: { rating: { $lte: 2 } } },
  {
    $lookup: {
      from: "returns",
      localField: "return_id",
      foreignField: "return_id",
      as: "return_doc"
    }
  },
  { $unwind: "$return_doc" }
]);

// Pipeline 3: Store-level average feedback rating on returned items
db.returns.aggregate([
  {
    $lookup: {
      from: "returnsFeedback",
      localField: "return_id",
      foreignField: "return_id",
      as: "fb"
    }
  },
  { $unwind: "$fb" },
  {
    $group: {
      _id: "$store_id",
      avgRating: { $avg: "$fb.rating" },
      feedbackCount: { $sum: 1 }
    }
  },
  { $sort: { avgRating: 1 } }
]);