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
import util.InputValidator;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String name            = request.getParameter("name");
        String email           = request.getParameter("email");
        String phone           = request.getParameter("phone");
        String password        = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        // ---- 1. Validasi sisi server (Regular Expression) ----
        String error = null;
        if (name == null || name.trim().isEmpty()
         || email == null || email.trim().isEmpty()
         || password == null || password.isEmpty()) {
            error = "Semua field wajib diisi.";
        } else if (!InputValidator.isValidName(name)) {
            error = "Nama 3-100 karakter, hanya huruf (boleh spasi, titik, apostrof, strip).";
        } else if (!InputValidator.isValidEmail(email)) {
            error = "Format email tidak valid.";
        } else if (phone != null && !phone.trim().isEmpty() && !InputValidator.isValidPhone(phone)) {
            error = "Format nomor telepon tidak valid. Contoh: 081234567890 (10-14 digit angka).";
        } else if (!InputValidator.isValidPassword(password)) {
            error = "Password minimal 6 karakter dan harus mengandung minimal 1 huruf besar.";
        } else if (!password.equals(confirmPassword)) {
            error = "Konfirmasi password tidak sama dengan password.";
        }

        if (error != null) {
            request.setAttribute("error", error);
            request.setAttribute("oldName", name);
            request.setAttribute("oldEmail", email);
            request.setAttribute("oldPhone", phone);
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        name  = InputValidator.normalizeName(name);
        email = email.trim();
        phone = phone != null ? InputValidator.normalizePhone(phone) : "";

        // ---- 2. Koneksi ke Database ----
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) {
                // MySQL di XAMPP belum aktif
                request.setAttribute("error", "Koneksi database gagal! Pastikan MySQL di XAMPP sudah dinyalakan (Start) dan database 'eventify_database' sudah diimpor.");
                request.setAttribute("oldName", name);
                request.setAttribute("oldEmail", email);
                request.setAttribute("oldPhone", phone);
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }

            boolean emailExists = false;
            String checkSql = "SELECT id FROM users WHERE email = ? LIMIT 1";
            try (PreparedStatement psCheck = conn.prepareStatement(checkSql)) {
                psCheck.setString(1, email);
                try (ResultSet rs = psCheck.executeQuery()) {
                    if (rs.next()) {
                        emailExists = true;
                    }
                }
            }

            if (emailExists) {
                request.setAttribute("error", "Email sudah terdaftar. Silakan login.");
                request.setAttribute("oldName", name);
                request.setAttribute("oldPhone", phone);
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }

            // Simpan akun baru (otomatis cek apakah kolom phone ada di database)
            boolean hasPhoneCol = DBConnection.hasColumn(conn, "users", "phone");

            String insertSql = (hasPhoneCol && phone != null && !phone.isEmpty())
                    ? "INSERT INTO users (name, email, phone, password, role) VALUES (?, ?, ?, MD5(?), 'participant')"
                    : "INSERT INTO users (name, email, password, role) VALUES (?, ?, MD5(?), 'participant')";

            boolean success = false;
            try (PreparedStatement psInsert = conn.prepareStatement(insertSql)) {
                psInsert.setString(1, name);
                psInsert.setString(2, email);
                if (hasPhoneCol && phone != null && !phone.isEmpty()) {
                    psInsert.setString(3, phone);
                    psInsert.setString(4, password);
                } else {
                    psInsert.setString(3, password);
                }
                psInsert.executeUpdate();
                success = true;
            }

            if (!success) {
                request.setAttribute("error", "Terjadi kesalahan saat pendaftaran. Silakan coba lagi.");
                request.setAttribute("oldName", name);
                request.setAttribute("oldEmail", email);
                request.setAttribute("oldPhone", phone);
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }

            // ---- 3. Sukses: Balik ke halaman login dengan pesan sukses ----
            response.sendRedirect("login.jsp?registered=1");

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Terjadi kesalahan sistem: " + e.getMessage() + ". Pastikan MySQL XAMPP aktif.");
            request.setAttribute("oldName", name);
            request.setAttribute("oldEmail", email);
            request.setAttribute("oldPhone", phone);
            request.getRequestDispatcher("register.jsp").forward(request, response);
        } finally {
            if (conn != null) {
                try { conn.close(); } catch (SQLException ignored) {}
            }
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("register.jsp");
    }
}
