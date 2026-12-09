package controller;

import database.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.UUID;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.BankTransferPayment;
import model.Booking;
import model.CreditCardPayment;
import model.EWalletPayment;
import model.PaymentMethod;
import model.QRISPayment;

/**
 * Menangani halaman kode & QR pembayaran (GET /payment?bookingId=X)
 * serta konfirmasi / pembatalan pembayaran (POST /payment).
 */
@WebServlet("/payment")
public class PaymentServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int userId = (int) session.getAttribute("userId");
        int bookingId = parseInt(request.getParameter("bookingId"), -1);
        if (bookingId <= 0) {
            response.sendRedirect(request.getContextPath() + "/events");
            return;
        }

        Booking booking = getBookingById(bookingId);
        if (booking == null || booking.userId != userId) {
            response.sendRedirect(request.getContextPath() + "/events");
            return;
        }

        if ("paid".equalsIgnoreCase(booking.paymentStatus)) {
            response.sendRedirect(request.getContextPath() + "/booking-success?bookingId=" + bookingId);
            return;
        }

        if ("cancelled".equalsIgnoreCase(booking.paymentStatus)) {
            response.sendRedirect(request.getContextPath() + "/events");
            return;
        }

        if (booking.paymentCode == null || booking.paymentCode.isEmpty()) {
            booking.paymentCode = "PAY-" + String.format("%06d", booking.id);
        }

        String qrPayload = "EVENTIFY|PAY|CODE=" + booking.paymentCode
                + "|BOOKING=" + booking.id
                + "|AMOUNT=" + Math.round(booking.totalPrice)
                + "|METHOD=" + booking.paymentMethod;

        request.setAttribute("booking", booking);
        request.setAttribute("qrPayload", qrPayload);
        request.getRequestDispatcher("/payment.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int userId = (int) session.getAttribute("userId");
        int bookingId = parseInt(request.getParameter("bookingId"), -1);
        String action = request.getParameter("action");

        if (bookingId <= 0) {
            response.sendRedirect(request.getContextPath() + "/events");
            return;
        }

        if ("cancel".equals(action)) {
            cancelBooking(bookingId, userId);
            response.sendRedirect(request.getContextPath() + "/events");
            return;
        }

        // Default action: confirm payment
        int result = confirmPayment(bookingId, userId);
        if (result == 1) {
            response.sendRedirect(request.getContextPath() + "/booking-success?bookingId=" + bookingId);
        } else if (result == 0) {
            response.sendRedirect(request.getContextPath() + "/events");
        } else {
            request.setAttribute("error", "Gagal mengkonfirmasi pembayaran. Silakan coba lagi.");
            doGet(request, response);
        }
    }

    private Booking getBookingById(int bookingId) {
        String sql =
            "SELECT b.*, "
          + "  e.title AS event_title, e.date AS event_date, "
          + "  e.time AS event_time,   e.location AS event_location, "
          + "  e.image_url AS event_image_url, "
          + "  tt.type_name, "
          + "  NULL AS ticket_code, "
          + "  NULL AS ticket_status "
          + "FROM bookings b "
          + "JOIN events       e  ON e.id  = b.event_id "
          + "JOIN ticket_types tt ON tt.id = b.ticket_type_id "
          + "WHERE b.id = ? LIMIT 1";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return Booking.fromResultSet(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    private void cancelBooking(int bookingId, int userId) {
        String sql = "UPDATE bookings SET payment_status = 'cancelled' "
                   + "WHERE id = ? AND user_id = ? AND payment_status = 'pending'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            ps.setInt(2, userId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    /**
     * Mengkonfirmasi pembayaran pending menjadi paid dan membuat tiket.
     * @return 1 jika berhasil / sudah paid, 0 jika booking tidak valid, -1 jika error DB.
     */
    private int confirmPayment(int bookingId, int userId) {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) return -1;
            conn.setAutoCommit(false);

            String status = null;
            String method = null;
            int quantity = 0;

            String lockSql = "SELECT payment_status, payment_method, quantity "
                           + "FROM bookings WHERE id = ? AND user_id = ? FOR UPDATE";
            try (PreparedStatement ps = conn.prepareStatement(lockSql)) {
                ps.setInt(1, bookingId);
                ps.setInt(2, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        status = rs.getString("payment_status");
                        method = rs.getString("payment_method");
                        quantity = rs.getInt("quantity");
                    }
                }
            }

            if (status == null) {
                conn.rollback();
                return 0;
            }
            if ("paid".equalsIgnoreCase(status)) {
                conn.commit();
                return 1;
            }
            if (!"pending".equalsIgnoreCase(status)) {
                conn.rollback();
                return 0;
            }

            resolvePaymentProcessor(method).processPayment();

            String updateSql = "UPDATE bookings SET payment_status = 'paid' WHERE id = ?";
            try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                ps.setInt(1, bookingId);
                ps.executeUpdate();
            }

            int existingTickets = 0;
            try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM tickets WHERE booking_id = ?")) {
                ps.setInt(1, bookingId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) existingTickets = rs.getInt(1);
                }
            }

            if (existingTickets == 0 && quantity > 0) {
                String sqlTicket = "INSERT INTO tickets (booking_id, ticket_code) VALUES (?,?)";
                try (PreparedStatement ps = conn.prepareStatement(sqlTicket)) {
                    for (int i = 0; i < quantity; i++) {
                        ps.setInt(1, bookingId);
                        ps.setString(2, generateTicketCode());
                        ps.addBatch();
                    }
                    ps.executeBatch();
                }
            }

            conn.commit();
            return 1;

        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ignored) {}
            }
            return -1;
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); } catch (SQLException ignored) {}
                try { conn.close(); } catch (SQLException ignored) {}
            }
        }
    }

    private PaymentMethod resolvePaymentProcessor(String method) {
        if ("e_wallet".equals(method)) return new EWalletPayment();
        if ("bank_transfer".equals(method)) return new BankTransferPayment();
        if ("credit_card".equals(method)) return new CreditCardPayment();
        return new QRISPayment();
    }

    private String generateTicketCode() {
        String uuid = UUID.randomUUID().toString().replace("-", "").toUpperCase();
        return "EVT-" + uuid.substring(0, 4) + "-" + uuid.substring(4, 8);
    }

    private int parseInt(String value, int fallback) {
        if (value == null || value.trim().isEmpty()) return fallback;
        try { return Integer.parseInt(value.trim()); }
        catch (NumberFormatException e) { return fallback; }
    }
}
