// Day 7 - Set 2: Bank Loan Portfolio (MongoDB 8.0)
use("bankLoanDB");

// Pipeline 1: Loans joined with customer details
db.loans.aggregate([
  {
    $lookup: {
      from: "customers",
      localField: "customer_id",
      foreignField: "customer_id",
      as: "customer"
    }
  },
  { $unwind: { path: "$customer", preserveNullAndEmptyArrays: true } }
]);

// Pipeline 2: Loans joined with all repayments
db.loans.aggregate([
  {
    $lookup: {
      from: "repayments",
      localField: "loan_id",
      foreignField: "loan_id",
      as: "repayments"
    }
  }
]);

// Pipeline 3: Loans with ONLY the last repayment (correlated $lookup pipeline)
db.loans.aggregate([
  {
    $lookup: {
      from: "repayments",
      let: { lid: "$loan_id" },
      pipeline: [
        { $match: { $expr: { $eq: ["$loan_id", "$$lid"] } } },
        { $sort: { repayment_date: -1 } },
        { $limit: 1 }
      ],
      as: "lastRepayment"
    }
  },
  { $unwind: { path: "$lastRepayment", preserveNullAndEmptyArrays: true } }
]);