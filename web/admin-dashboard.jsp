<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.TreeSet" %>
<%@ page import="model.Event" %>
<%@ include file="/WEB-INF/jspf/helpers.jspf" %>
<%!
    /** Selisih hari dari hari ini ke tanggal event (negatif = sudah lewat). */
    private static long daysUntil(String raw) {
        try {
            return java.time.temporal.ChronoUnit.DAYS.between(java.time.LocalDate.now(),
                    java.time.LocalDate.parse(raw.substring(0, 10)));
        } catch (Exception e) {
            return 0;
        }
    }

    /** URL daftar admin dengan filter lengkap (keyword, kategori, kota, status). */
    private static String admUrl(String base, String kw, String cat, String city, String status) {
        String u = listUrl(base, kw, cat, city);
        if (status != null && !status.isEmpty()) u += (u.contains("?") ? "&amp;" : "?") + "status=" + status;
        return u;
    }
%>
<%
    if (session == null || !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    List<Event> allEvents = (List<Event>) request.getAttribute("events");
    if (allEvents == null) allEvents = new ArrayList<Event>();
    String created = request.getParameter("created");
    String updated = request.getParameter("updated");
    String deleted = request.getParameter("deleted");
    String ctx  = request.getContextPath();
    String base = ctx + "/admin/events";
    String navActive = "admin";

    // Parameter filter (servlet admin mengirim semua event, penyaringan dilakukan di sini)
    String keyword = request.getParameter("keyword");
    String selCat  = request.getParameter("category");
    String selCity = request.getParameter("city");
    String status  = request.getParameter("status");   // "", "upcoming", "past"
    keyword = keyword == null ? "" : keyword.trim();
    selCat  = selCat  == null ? "" : selCat.trim();
    selCity = selCity == null ? "" : selCity.trim();
    status  = ("upcoming".equals(status) || "past".equals(status)) ? status : "";
    boolean filtered = !keyword.isEmpty() || !selCat.isEmpty() || !selCity.isEmpty() || !status.isEmpty();

    // Ringkasan (dari semua event, tidak terpengaruh filter)
    TreeSet<String> categories = new TreeSet<String>();
    int totalUpcoming = 0, totalPast = 0;
    long upcomingCapacity = 0;
    for (Event ev : allEvents) {
        if (ev.category != null && !ev.category.isEmpty()) categories.add(ev.category);
        if (isPast(ev.date)) totalPast++; else { totalUpcoming++; upcomingCapacity += ev.capacity; }
    }

    // Terapkan filter. Urutan: yang akan datang (terdekat dulu), lalu yang sudah lewat (terbaru dulu)
    List<Event> upcoming = new ArrayList<Event>();
    List<Event> past     = new ArrayList<Event>();
    String kwLower = keyword.toLowerCase();
    for (Event ev : allEvents) {
        if (!kwLower.isEmpty()) {
            String hay = ((ev.title == null ? "" : ev.title) + " " + (ev.location == null ? "" : ev.location)).toLowerCase();
            if (!hay.contains(kwLower)) continue;
        }
        if (!selCat.isEmpty() && !selCat.equals(ev.category)) continue;
        if (!inCity(ev, selCity)) continue;
        boolean p = isPast(ev.date);
        if ("upcoming".equals(status) && p) continue;
        if ("past".equals(status) && !p) continue;
        if (p) past.add(ev); else upcoming.add(ev);
    }
    java.util.Collections.reverse(past);
    List<Event> rows = new ArrayList<Event>(upcoming);
    rows.addAll(past);
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Kelola Event - Eventify Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/theme.css?v=6">
    <link rel="stylesheet" href="<%= ctx %>/css/admin.css?v=1">
</head>
<body>

<%@ include file="/WEB-INF/jspf/navbar.jspf" %>

<main class="ev-page">

    <!-- Judul halaman + aksi utama -->
    <div class="adm-head">
        <div>
            <h1 class="ev-page-title">Kelola Event</h1>
            <p class="ev-page-sub">Data seluruh event yang terdaftar di Eventify.</p>
        </div>
        <a href="<%= base %>?action=new" class="ev-btn ev-btn-primary"><i class="bi bi-plus-lg"></i> Tambah Event</a>
    </div>

    <% if ("1".equals(created)) { %>
    <div class="ev-alert ev-alert-success"><i class="bi bi-check-circle"></i> Event berhasil dibuat!</div>
    <% } %>
    <% if ("1".equals(updated)) { %>
    <div class="ev-alert ev-alert-success"><i class="bi bi-check-circle"></i> Event berhasil diperbarui!</div>
    <% } %>
    <% if ("1".equals(deleted)) { %>
    <div class="ev-alert ev-alert-warning"><i class="bi bi-trash"></i> Event berhasil dihapus.</div>
    <% } %>

    <!-- Ringkasan angka -->
    <div class="adm-stats">
        <a href="<%= admUrl(base, keyword, selCat, selCity, "") %>" class="adm-stat <%= status.isEmpty() ? "active" : "" %>">
            <span class="adm-stat-icon"><i class="bi bi-calendar2-week"></i></span>
            <span><strong><%= allEvents.size() %></strong><small>Total event</small></span>
        </a>
        <a href="<%= admUrl(base, keyword, selCat, selCity, "upcoming") %>" class="adm-stat <%= "upcoming".equals(status) ? "active" : "" %>">
            <span class="adm-stat-icon ok"><i class="bi bi-calendar-check"></i></span>
            <span><strong><%= totalUpcoming %></strong><small>Akan datang</small></span>
        </a>
        <a href="<%= admUrl(base, keyword, selCat, selCity, "past") %>" class="adm-stat <%= "past".equals(status) ? "active" : "" %>">
            <span class="adm-stat-icon muted"><i class="bi bi-clock-history"></i></span>
            <span><strong><%= totalPast %></strong><small>Sudah berakhir</small></span>
        </a>
        <div class="adm-stat">
            <span class="adm-stat-icon"><i class="bi bi-people"></i></span>
            <span><strong><%= String.format("%,d", upcomingCapacity) %></strong><small>Kapasitas event mendatang</small></span>
        </div>
    </div>

    <!-- Toolbar: cari + filter -->
    <form method="get" action="<%= base %>" class="adm-toolbar">
        <div class="adm-search">
            <i class="bi bi-search"></i>
            <input type="search" name="keyword" value="<%= esc(keyword) %>" class="ev-input" placeholder="Cari judul atau lokasi..." aria-label="Cari event">
        </div>
        <select name="category" class="ev-select" aria-label="Kategori" onchange="this.form.submit()">
            <option value="">Semua kategori</option>
            <% for (String cat : categories) { %>
            <option value="<%= esc(cat) %>" <%= cat.equals(selCat) ? "selected" : "" %>><%= esc(cat) %></option>
            <% } %>
        </select>
        <select name="city" class="ev-select" aria-label="Kota" onchange="this.form.submit()">
            <option value="">Semua kota</option>
            <% for (String c : CITY_NAMES) { %>
            <option value="<%= c %>" <%= c.equalsIgnoreCase(selCity) ? "selected" : "" %>><%= c %></option>
            <% } %>
        </select>
        <select name="status" class="ev-select" aria-label="Status" onchange="this.form.submit()">
            <option value="">Semua status</option>
            <option value="upcoming" <%= "upcoming".equals(status) ? "selected" : "" %>>Akan datang</option>
            <option value="past" <%= "past".equals(status) ? "selected" : "" %>>Sudah berakhir</option>
        </select>
        <button type="submit" class="ev-btn ev-btn-primary">Terapkan</button>
        <% if (filtered) { %>
        <a href="<%= base %>" class="ev-btn ev-btn-light"><i class="bi bi-x-lg"></i> Reset</a>
        <% } %>
    </form>

    <!-- Tabel data -->
    <div class="ev-card adm-table-card">
        <div class="table-responsive">
            <table class="adm-table">
                <thead>
                    <tr>
                        <th style="width:56px;">ID</th>
                        <th>Event</th>
                        <th>Kategori</th>
                        <th>Jadwal</th>
                        <th>Lokasi</th>
                        <th class="text-end">Kapasitas</th>
                        <th class="text-end">Harga mulai</th>
                        <th>Status</th>
                        <th class="text-end" style="width:132px;">Aksi</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (rows.isEmpty()) { %>
                    <tr>
                        <td colspan="9" class="adm-empty">
                            <i class="bi bi-calendar-x"></i>
                            <% if (filtered) { %>Tidak ada event yang cocok dengan filter. <a href="<%= base %>">Reset filter</a><% }
                               else { %>Belum ada event. <a href="<%= base %>?action=new">Tambah event pertama</a><% } %>
                        </td>
                    </tr>
                    <% } %>
                    <% for (Event ev : rows) {
                           boolean p = isPast(ev.date);
                           long days = daysUntil(ev.date); %>
                    <tr class="<%= p ? "is-past" : "" %>">
                        <td class="text-muted">#<%= ev.id %></td>
                        <td>
                            <a href="<%= base %>?action=edit&amp;id=<%= ev.id %>" class="adm-title"><%= esc(ev.title) %></a>
                        </td>
                        <td><span class="ev-badge <%= p ? "ev-badge-muted" : "" %>"><%= esc(ev.category) %></span></td>
                        <td class="text-nowrap">
                            <%= fmtDate(ev.date) %>
                            <small class="d-block text-muted"><%= esc(ev.time) %> WIB</small>
                        </td>
                        <td class="adm-loc"><%= esc(ev.location) %></td>
                        <td class="text-end"><%= String.format("%,d", ev.capacity) %></td>
                        <td class="text-end text-nowrap"><%= ev.minPrice > 0 ? fmtRp(ev.minPrice) : "&ndash;" %></td>
                        <td class="text-nowrap">
                            <% if (p) { %>
                            <span class="adm-status past"><i class="bi bi-clock-history"></i> Selesai</span>
                            <% } else if (days == 0) { %>
                            <span class="adm-status soon"><i class="bi bi-lightning-charge"></i> Hari ini</span>
                            <% } else if (days <= 14) { %>
                            <span class="adm-status soon"><i class="bi bi-hourglass-split"></i> <%= days %> hari lagi</span>
                            <% } else { %>
                            <span class="adm-status ok"><i class="bi bi-calendar-check"></i> Akan datang</span>
                            <% } %>
                        </td>
                        <td>
                            <div class="adm-actions">
                                <a href="<%= base %>?action=edit&amp;id=<%= ev.id %>" class="icon-btn" title="Edit event"><i class="bi bi-pencil"></i></a>
                                <a href="<%= ctx %>/event-detail?id=<%= ev.id %>" class="icon-btn" title="Lihat halaman event" target="_blank" rel="noopener"><i class="bi bi-eye"></i></a>
                                <form action="<%= base %>" method="post" class="d-inline" data-title="<%= esc(ev.title) %>"
                                      onsubmit="return confirm('Hapus event “' + this.dataset.title + '”? Semua tiket & pesanan terkait ikut terhapus.')">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="id" value="<%= ev.id %>">
                                    <button type="submit" class="icon-btn danger" title="Hapus event"><i class="bi bi-trash"></i></button>
                                </form>
                            </div>
                        </td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
        <div class="adm-table-foot">
            Menampilkan <strong><%= rows.size() %></strong> dari <%= allEvents.size() %> event
        </div>
    </div>
</main>

</body>
</html>
