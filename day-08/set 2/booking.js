const db = db.getSiblingDB("airlineBookingDB");
const session = db.getMongo().startSession();

function bookSeat(flightId, seatNo, passengerName, fare) {
  session.withTransaction(() => {
    const seats = session.getDatabase("airlineBookingDB").seats;
    const bookings = session.getDatabase("airlineBookingDB").bookings;

    const seat = seats.findOneAndUpdate(
      { flight_id: flightId, seat_no: seatNo, status: "AVAILABLE" },
      { $set: { status: "BOOKED" } },
      { returnDocument: "after" }
    );

    if (!seat) {
      throw new Error(`Seat ${seatNo} on flight ${flightId} is unavailable.`);
    }

    bookings.insertOne({
      flight_id: flightId,
      seat_id: seat._id,
      passenger_name: passengerName,
      fare,
      booked_at: new Date()
    });
  });
}

try {
  bookSeat(1, "12A", "Passenger A", 7400);
  printjson({ status: "BOOKED" });
} finally {
  session.endSession();
}