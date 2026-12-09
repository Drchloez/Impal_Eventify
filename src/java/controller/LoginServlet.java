package controller;

import database.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email    = request.getParameter("email");
        String password = request.getParameter("password");

        if (email == null || email.trim().isEmpty()
         || password == null || password.trim().isEmpty()) {
            request.setAttribute("error", "Email dan password wajib diisi.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        Connection conn = null;
        int userId = -1;
        String userName = null;
        String userEmail = null;
        String userPhone = null;
        String userRole = null;

        try {
            conn = DBConnection.getConnection();
            if (conn == null) {
                request.setAttribute("error", "Koneksi database gagal! Pastikan MySQL di XAMPP sudah dinyalakan (Start).");
                request.getRequestDispatcher("login.jsp").forward(request, response);
                return;
            }

            boolean hasPhoneCol = DBConnection.hasColumn(conn, "users", "phone");
            String sql = hasPhoneCol
                    ? "SELECT id, name, email, phone, role FROM users WHERE email = ? AND password = MD5(?) LIMIT 1"
                    : "SELECT id, name, email, role FROM users WHERE email = ? AND password = MD5(?) LIMIT 1";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, email.trim());
                ps.setString(2, password.trim());

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        userId    = rs.getInt("id");
                        userName  = rs.getString("name");
                        userEmail = rs.getString("email");
                        if (hasPhoneCol) {
                            userPhone = rs.getString("phone");
                        }
                        userRole  = rs.getString("role");
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Terjadi kesalahan koneksi: " + e.getMessage());
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        } finally {
            if (conn != null) {
                try { conn.close(); } catch (SQLException ignored) {}
            }
        }

        if (userId == -1) {
            request.setAttribute("error", "Email atau password salah.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        // Simpan sesi login
        HttpSession session = request.getSession(true);
        session.setAttribute("userId",    userId);
        session.setAttribute("userName",  userName);
        session.setAttribute("userEmail", userEmail);
        session.setAttribute("userPhone", userPhone);
        session.setAttribute("userRole",  userRole);
        session.setMaxInactiveInterval(60 * 60);

        // Arahkan ke dashboard sesuai role
        if ("admin".equals(userRole)) {
            response.sendRedirect(request.getContextPath() + "/admin/events");
        } else {
            response.sendRedirect(request.getContextPath() + "/events");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("login.jsp");
    }
}
