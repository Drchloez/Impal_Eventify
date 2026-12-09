<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Event" %>
<%@ page import="model.TicketType" %>
<%@ include file="/WEB-INF/jspf/helpers.jspf" %>
<%
    Object userId = session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    Event event = (Event) request.getAttribute("event");
    List<TicketType> ticketTypes = (List<TicketType>) request.getAttribute("ticketTypes");
    if (event == null) { response.sendRedirect(request.getContextPath() + "/events"); return; }

    String evTitle    = event.title    != null ? event.title    : "";
    String evTime     = event.time     != null ? event.time     : "-";
    String evLocation = event.location != null ? event.location : "-";
    String evCategory = event.category != null ? event.category : "";
    String evDesc     = event.description != null ? event.description : "";
    String evImage    = (event.imageUrl != null && !event.imageUrl.isEmpty()) ? event.imageUrl : "images/event1.jpg";
    String ctx = request.getContextPath();

    double minP = event.minPrice;
    int totalAvailable = 0;
    if (ticketTypes != null && !ticketTypes.isEmpty()) {
        minP = ticketTypes.get(0).getPrice();
        for (TicketType tt : ticketTypes) {
            if (tt.getPrice() < minP) minP = tt.getPrice();
            totalAvailable += Math.max(0, tt.getAvailable());
        }
    }
    boolean evPast  = isPast(event.date);
    boolean canBook = !evPast && ticketTypes != null && !ticketTypes.isEmpty() && totalAvailable > 0;
    String navActive = "events";
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= esc(evTitle) %> - Eventify</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="css/theme.css?v=6">
    <link rel="stylesheet" href="css/eventdetail.css?v=3">
</head>
<body>

<%@ include file="/WEB-INF/jspf/navbar.jspf" %>

<!-- Hero -->
<section class="detail-hero">
    <img src="<%= esc(evImage) %>" alt="<%= esc(evTitle) %>" onerror="this.src='images/event1.jpg'">
    <div class="detail-hero-overlay"></div>
    <div class="detail-hero-content">
        <a href="<%= ctx %>/events" class="detail-back"><i class="bi bi-arrow-left"></i> Kembali ke daftar event</a>
        <div>
            <% if (!evCategory.isEmpty()) { %><span class="ev-badge mb-2"><%= esc(evCategory) %></span><% } %>
            <% if (evPast) { %><span class="ev-badge mb-2 ms-1" style="background:rgba(43,33,64,.85);color:#fff;"><i class="bi bi-clock-history"></i> Sudah berakhir</span><% } %>
            <h1 class="detail-title"><%= esc(evTitle) %></h1>
            <p class="detail-hero-meta">
                <span><i class="bi bi-calendar3"></i> <%= fmtDate(event.date) %></span>
                <span><i class="bi bi-geo-alt"></i> <%= esc(evLocation) %></span>
            </p>
        </div>
    </div>
</section>

<main class="ev-page detail-layout">

    <!-- Kolom kiri: informasi -->
    <div class="detail-main">
        <div class="ev-card">
            <h2 class="ev-card-title"><i class="bi bi-info-circle"></i> Detail Event</h2>
            <div class="detail-meta-grid">
                <div class="ev-meta">
                    <div class="ev-meta-icon"><i class="bi bi-calendar3"></i></div>
                    <div><p class="ev-meta-label">Tanggal</p><p class="ev-meta-value"><%= fmtDate(event.date) %></p></div>
                </div>
                <div class="ev-meta">
                    <div class="ev-meta-icon"><i class="bi bi-clock"></i></div>
                    <div><p class="ev-meta-label">Waktu</p><p class="ev-meta-value"><%= esc(evTime) %> WIB</p></div>
                </div>
                <div class="ev-meta">
                    <div class="ev-meta-icon"><i class="bi bi-geo-alt"></i></div>
                    <div><p class="ev-meta-label">Lokasi</p><p class="ev-meta-value"><%= esc(evLocation) %></p></div>
                </div>
                <div class="ev-meta">
                    <div class="ev-meta-icon"><i class="bi bi-people"></i></div>
                    <div><p class="ev-meta-label">Kapasitas</p><p class="ev-meta-value"><%= String.format("%,d", event.capacity) %> orang</p></div>
                </div>
            </div>
        </div>

        <div class="ev-card">
            <h2 class="ev-card-title"><i class="bi bi-card-text"></i> Tentang Event</h2>
            <p class="detail-desc mb-0"><%= evDesc.isEmpty() ? "<span class='text-muted'>Belum ada deskripsi.</span>" : esc(evDesc) %></p>
        </div>

        <div class="ev-card">
            <h2 class="ev-card-title"><i class="bi bi-ticket-perforated"></i> Jenis Tiket</h2>
            <% if (ticketTypes != null && !ticketTypes.isEmpty()) {
                   for (TicketType tt : ticketTypes) {
                       boolean soldOut = tt.getAvailable() <= 0; %>
            <div class="ticket-line <%= soldOut ? "sold-out" : "" %>">
                <div>
                    <p class="ticket-line-name"><%= esc(tt.getTypeName()) %></p>
                    <% if (soldOut) { %>
                    <span class="ev-badge ev-badge-muted">Habis</span>
                    <% } else if (tt.getAvailable() <= 20) { %>
                    <span class="ev-badge ev-badge-warning"><i class="bi bi-fire"></i> Sisa <%= tt.getAvailable() %> tiket</span>
                    <% } else { %>
                    <small class="text-muted">Tersedia <%= String.format("%,d", tt.getAvailable()) %> tiket</small>
                    <% } %>
                </div>
                <span class="ev-price"><%= fmtRp(tt.getPrice()) %></span>
            </div>
            <%     }
               } else { %>
            <p class="text-muted mb-0">Belum ada tiket tersedia untuk event ini.</p>
            <% } %>
        </div>
    </div>

    <!-- Kolom kanan: kartu pemesanan -->
    <aside class="detail-side">
        <div class="ev-card ev-sticky book-card">
            <p class="text-muted small mb-1">Harga mulai dari</p>
            <p class="ev-price book-price"><%= fmtRp(minP) %></p>
            <ul class="book-points">
                <li><i class="bi bi-check2-circle"></i> E-ticket langsung terbit setelah bayar</li>
                <li><i class="bi bi-check2-circle"></i> QRIS, e-wallet, transfer bank, kartu</li>
            </ul>
            <% if (canBook) { %>
            <a href="<%= ctx %>/booking?eventId=<%= event.id %>" class="ev-btn ev-btn-primary ev-btn-block ev-btn-lg">
                <i class="bi bi-cart-check"></i> Pesan Tiket
            </a>
            <% } else if (evPast) { %>
            <div class="ev-alert ev-alert-warning mb-2"><i class="bi bi-clock-history"></i> Event ini sudah berakhir pada <%= fmtDate(event.date) %>.</div>
            <button class="ev-btn ev-btn-light ev-btn-block ev-btn-lg" disabled>Pemesanan Ditutup</button>
            <% } else { %>
            <button class="ev-btn ev-btn-primary ev-btn-block ev-btn-lg" disabled>Tiket Habis</button>
            <% } %>
            <button type="button" class="ev-btn ev-btn-light ev-btn-block mt-2" onclick="shareEvent(this)">
                <i class="bi bi-share"></i> Bagikan Event
            </button>
        </div>
    </aside>
</main>

<script>
function shareEvent(btn) {
    var url = window.location.href;
    if (navigator.share) {
        navigator.share({ title: document.title, url: url }).catch(function () {});
        return;
    }
    if (navigator.clipboard) {
        navigator.clipboard.writeText(url).then(function () {
            var old = btn.innerHTML;
            btn.innerHTML = '<i class="bi bi-check2"></i> Link disalin!';
            setTimeout(function () { btn.innerHTML = old; }, 1800);
        });
    }
}
</script>
</body>
</html>
