// Day 8 - Set 1: MongoDB 8.0 Multi-Document Funds Transfer
const db = db.getSiblingDB("bankTransferDB");
const session = db.getMongo().startSession();

function transferFunds(fromId, toId, amount) {
  session.withTransaction(() => {
    const accounts = session.getDatabase("bankTransferDB").accounts;
    const txns = session.getDatabase("bankTransferDB").transactions;

    const sender = accounts.findOne({ _id: fromId, status: "ACTIVE" });
    if (!sender || sender.balance < amount) {
      throw new Error("Invalid sender or insufficient balance");
    }

    const receiver = accounts.findOne({ _id: toId, status: "ACTIVE" });
    if (!receiver) {
      throw new Error("Destination account inactive or missing");
    }

    accounts.updateOne({ _id: fromId }, { $inc: { balance: -amount } });
    accounts.updateOne({ _id: toId }, { $inc: { balance: amount } });

    txns.insertMany([
      { from: fromId, to: toId, type: "DEBIT", amount: -amount, at: new Date() },
      { from: fromId, to: toId, type: "CREDIT", amount: amount, at: new Date() }
    ]);
  });
}

try {
  transferFunds(101, 102, 2000);
  printjson({ status: "COMMITTED" });
} finally {
  session.endSession();
}