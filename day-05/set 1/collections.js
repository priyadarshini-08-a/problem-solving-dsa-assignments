use RetailReviewsDB;

// 1. Create 'reviews' collection with $jsonSchema validator
db.createCollection("reviews", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["sku", "customerName", "rating", "comment", "createdAt"],
      properties: {
        sku: {
          bsonType: "string",
          description: "Product SKU reference is required and must be a string"
        },
        customerName: {
          bsonType: "string",
          description: "Customer name is required"
        },
        rating: {
          bsonType: "int",
          minimum: 1,
          maximum: 5,
          description: "Rating must be an integer between 1 and 5"
        },
        comment: {
          bsonType: "string",
          description: "Free-text review comment is required"
        },
        verifiedPurchase: {
          bsonType: "bool"
        },
        tags: {
          bsonType: "array",
          items: { bsonType: "string" }
        },
        createdAt: {
          bsonType: "date"
        }
      }
    }
  }
});

// 2. insertMany: Insert sample reviews
db.reviews.insertMany([
  {
    sku: "SKU-101",
    customerName: "Ananya R.",
    rating: NumberInt(5),
    comment: "Smooth tracking and great battery life.",
    verifiedPurchase: true,
    tags: ["ergonomic", "value"],
    createdAt: new Date("2026-12-15T10:30:00Z")
  },
  {
    sku: "SKU-101",
    customerName: "Karthik M.",
    rating: NumberInt(3),
    comment: "Scroll wheel feels slightly loose after a week.",
    verifiedPurchase: true,
    tags: ["build-quality"],
    createdAt: new Date("2026-12-18T14:15:00Z")
  },
  {
    sku: "SKU-102",
    customerName: "Priya S.",
    rating: NumberInt(4),
    comment: "Fresh grains and cooks evenly.",
    verifiedPurchase: false,
    createdAt: new Date("2026-12-20T09:00:00Z")
  }
]);

// 3. find: Query reviews for SKU-101 with rating >= 4
db.reviews.find(
  { sku: "SKU-101", rating: { $gte: 4 } },
  { _id: 0, customerName: 1, rating: 1, comment: 1 }
);

// 4. updateOne: Update Karthik M.'s review
db.reviews.updateOne(
  { sku: "SKU-101", customerName: "Karthik M." },
  {
    $set: { rating: NumberInt(4), comment: "Updated: Replacement unit works smoothly." },
    $push: { tags: "good-support" }
  }
);

// 5. deleteOne: Delete unverified review for SKU-102
db.reviews.deleteOne({ sku: "SKU-102", verifiedPurchase: false });
