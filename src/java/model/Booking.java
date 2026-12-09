package model;

import java.sql.ResultSet;
import java.sql.SQLException;

public class Booking {
    public int id; // maps to bookingId / id
    public int userId;
    public int eventId;
    public int ticketTypeId;
    public int quantity;
    public double totalPrice;
    public String paymentMethod;
    public String paymentCode;
    public String paymentStatus;
    public String bookedAt;

    // Join fields
    public String eventTitle;
    public String eventDate;
    public String eventTime;
    public String eventLocation;
    public String typeName;
    public String ticketCode;
    public String ticketStatus;
    public String eventImageUrl;

    public Booking() {}

    public Booking(int id, int userId, int eventId, int ticketTypeId,
                   int quantity, double totalPrice,
                   String paymentMethod, String paymentStatus) {
        this.id = id;
        this.userId = userId;
        this.eventId = eventId;
        this.ticketTypeId = ticketTypeId;
        this.quantity = quantity;
        this.totalPrice = totalPrice;
        this.paymentMethod = paymentMethod;
        this.paymentStatus = paymentStatus;
    }

    // Getters for backward compatibility with model methods
    public int getBookingId() { return id; }
    public int getUserId() { return userId; }
    public int getEventId() { return eventId; }
    public int getTicketTypeId() { return ticketTypeId; }
    public int getQuantity() { return quantity; }
    public double getTotalPrice() { return totalPrice; }
    public String getPaymentMethod() { return paymentMethod; }
    public String getPaymentCode() { return paymentCode; }
    public void setPaymentCode(String paymentCode) { this.paymentCode = paymentCode; }
    public String getPaymentStatus() { return paymentStatus; }
    public String getBookedAt() { return bookedAt; }

    public double calculateTotal(double pricePerTicket) {
        return pricePerTicket * quantity;
    }

    /**
     * Memetakan satu baris ResultSet join (bookings + events + ticket_types + tickets) ke Booking.
     */
    public static Booking fromResultSet(ResultSet rs) throws SQLException {
        Booking b = new Booking();
        b.id            = rs.getInt("id");
        b.userId        = rs.getInt("user_id");
        b.eventId       = rs.getInt("event_id");
        b.ticketTypeId  = rs.getInt("ticket_type_id");
        b.quantity      = rs.getInt("quantity");
        b.totalPrice    = rs.getDouble("total_price");
        b.paymentMethod = rs.getString("payment_method");
        try { b.paymentCode = rs.getString("payment_code"); } catch (SQLException ignored) {}
        b.paymentStatus = rs.getString("payment_status");
        b.bookedAt      = rs.getString("booked_at");
        b.eventTitle    = rs.getString("event_title");
        b.eventDate     = rs.getString("event_date");
        b.eventTime     = rs.getString("event_time");
        b.eventLocation = rs.getString("event_location");
        b.eventImageUrl = rs.getString("event_image_url");
        b.typeName      = rs.getString("type_name");
        b.ticketCode    = rs.getString("ticket_code");
        b.ticketStatus  = rs.getString("ticket_status");
        return b;
    }
}
