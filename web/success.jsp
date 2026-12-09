<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.Booking" %>
<%@ include file="/WEB-INF/jspf/helpers.jspf" %>
<%
    /* Logic query sudah dipindah ke SuccessServlet.
       JSP ini hanya merender data yang sudah disiapkan servlet. */
    if (session == null || session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    Booking booking = (Booking) request.getAttribute("booking");
    if (booking == null) {
        response.sendRedirect(request.getContextPath() + "/events");
        return;
    }
    String ctx = request.getContextPath();
    String method = booking.paymentMethod != null ? booking.paymentMethod.replace("_", " ").toUpperCase() : "-";
    String navActive = "tickets";
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pembayaran Berhasil - Eventify</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="css/theme.css?v=6">
    <style>
        .success-wrap { max-width: 560px; margin: 0 auto; }
        .success-head { text-align: center; padding: 8px 0 18px; }
        .success-icon {
            width: 78px; height: 78px; border-radius: 50%;
            background: var(--ev-success-soft); color: var(--ev-success);
            display: flex; align-items: center; justify-content: center;
            margin: 0 auto 16px; font-size: 38px;
            animation: pop .45s ease-out;
        }
        @keyframes pop { 0% { transform: scale(.5); opacity: 0; } 80% { transform: scale(1.08); } 100% { transform: scale(1); opacity: 1; } }
        .ticket-code-box {
            text-align: center;
            background: var(--ev-primary-softer);
            border: 2px dashed #ffbcd3;
            border-radius: 14px;
            padding: 14px;
            margin-top: 16px;
        }
        .ticket-code { font-family: monospace; font-size: 20px; font-weight: 800; color: var(--ev-primary-dark); letter-spacing: 1px; }
    </style>
</head>
<body>

<%@ include file="/WEB-INF/jspf/navbar.jspf" %>

<main class="ev-page">
    <div class="success-wrap">
        <ol class="ev-steps">
            <li class="ev-step done"><span class="num"><i class="bi bi-check-lg"></i></span><span class="label">Pilih Tiket</span></li>
            <li class="ev-step-line done"></li>
            <li class="ev-step done"><span class="num"><i class="bi bi-check-lg"></i></span><span class="label">Pembayaran</span></li>
            <li class="ev-step-line done"></li>
            <li class="ev-step done"><span class="num"><i class="bi bi-check-lg"></i></span><span class="label">E-Ticket</span></li>
        </ol>

        <div class="ev-card">
            <div class="success-head">
                <div class="success-icon"><i class="bi bi-check-lg"></i></div>
                <h1 class="ev-page-title">Pembayaran Berhasil!</h1>
                <p class="ev-page-sub">E-ticket kamu sudah terbit dan tersimpan di <strong>Tiket Saya</strong>.</p>
            </div>

            <div class="ev-summary-row"><span class="k">Event</span><span class="v"><%= esc(booking.eventTitle) %></span></div>
            <div class="ev-summary-row"><span class="k">Tanggal</span><span class="v"><%= fmtDate(booking.eventDate) %> &bull; <%= esc(booking.eventTime) %> WIB</span></div>
            <div class="ev-summary-row"><span class="k">Lokasi</span><span class="v"><%= esc(booking.eventLocation) %></span></div>
            <div class="ev-summary-row"><span class="k">Jenis tiket</span><span class="v"><%= esc(booking.typeName) %> &times; <%= booking.quantity %></span></div>
            <div class="ev-summary-row"><span class="k">Metode</span><span class="v"><span class="ev-badge"><%= esc(method) %></span></span></div>
            <% if (booking.paymentCode != null && !booking.paymentCode.isEmpty()) { %>
            <div class="ev-summary-row"><span class="k">Kode pembayaran</span><span class="v font-monospace"><%= esc(booking.paymentCode) %></span></div>
            <% } %>
            <div class="ev-summary-row"><span class="k">Total bayar</span><span class="v ev-price"><%= fmtRp(booking.totalPrice) %></span></div>

            <div class="ticket-code-box">
                <small class="text-muted d-block mb-1">Kode Tiket &mdash; tunjukkan di gate masuk</small>
                <span class="ticket-code"><%= esc(booking.ticketCode) %></span>
            </div>

            <div class="d-flex gap-2 mt-4 flex-wrap">
                <a href="<%= ctx %>/my-tickets" class="ev-btn ev-btn-primary flex-fill"><i class="bi bi-ticket-perforated"></i> Lihat Tiket Saya</a>
                <a href="<%= ctx %>/events" class="ev-btn ev-btn-light flex-fill"><i class="bi bi-compass"></i> Jelajahi Event Lain</a>
            </div>
        </div>
    </div>
</main>

</body>
</html>
