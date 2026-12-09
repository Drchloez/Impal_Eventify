<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="model.Event" %>
<%@ include file="/WEB-INF/jspf/helpers.jspf" %>
<%!
    /** Bangun URL /events dengan parameter yang tidak kosong saja. */
    private static String eventsUrl(String ctx, String kw, String cat, String city) {
        return listUrl(ctx + "/events", kw, cat, city);
    }
%>
<%
    if (session == null || session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    String       userName   = (String)       session.getAttribute("userName");
    List<Event>  allEvents  = (List<Event>)  request.getAttribute("events");
    List<String> categories = (List<String>) request.getAttribute("categories");
    String       keyword    = (String)       request.getAttribute("keyword");
    String       selCat     = (String)       request.getAttribute("category");
    String       selCity    = request.getParameter("city");
    if (keyword == null) keyword = "";
    if (selCat  == null) selCat  = "";
    if (selCity == null) selCity = "";
    selCity = selCity.trim();
    if (allEvents == null) allEvents = new ArrayList<Event>();
    String ctx = request.getContextPath();
    boolean filtered = !keyword.isEmpty() || !selCat.isEmpty() || !selCity.isEmpty();
    String navActive = "events";

    // Filter kota (dilakukan di sini karena servlet hanya memfilter keyword & kategori)
    List<Event> events = new ArrayList<Event>();
    for (Event ev : allEvents) if (inCity(ev, selCity)) events.add(ev);

    // Event terdekat yang akan datang untuk sorotan di hero
    Event nextEvent = null;
    int upcomingCount = 0;
    for (Event ev : events) {
        if (!isPast(ev.date)) {
            upcomingCount++;
            if (nextEvent == null) nextEvent = ev; // list sudah urut tanggal ASC dari servlet
        }
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Jelajahi Event - Eventify</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="css/theme.css?v=6">
    <link rel="stylesheet" href="css/dashboard.css?v=8">
</head>
<body>

<%@ include file="/WEB-INF/jspf/navbar.jspf" %>

<!-- Hero: kiri pencarian, kanan sorotan event terdekat -->
<section class="dash-hero">
    <div class="dash-hero-inner <%= nextEvent == null ? "no-feature" : "" %>">
        <div class="dash-hero-text">
            <p class="dash-greet">Halo, <%= esc(userName) %> &#128075;</p>
            <h1 class="dash-title">Temukan event seru di sekitarmu</h1>
            <p class="dash-sub">Konser, pertandingan, workshop, sampai festival kuliner &mdash; pesan tiketnya dalam hitungan menit.</p>

            <form method="get" action="<%= ctx %>/events" class="dash-search" role="search">
                <i class="bi bi-search"></i>
                <input type="text" name="keyword" value="<%= esc(keyword) %>" placeholder="Cari nama event..." aria-label="Cari nama event">
                <% if (!selCat.isEmpty()) { %><input type="hidden" name="category" value="<%= esc(selCat) %>"><% } %>
                <% if (!selCity.isEmpty()) { %><input type="hidden" name="city" value="<%= esc(selCity) %>"><% } %>
                <button type="submit" class="ev-btn ev-btn-primary">Cari</button>
            </form>
        </div>

        <% if (nextEvent != null) {
               String nImg = (nextEvent.imageUrl != null && !nextEvent.imageUrl.isEmpty()) ? nextEvent.imageUrl : "images/event1.jpg"; %>
        <a href="event-detail?id=<%= nextEvent.id %>" class="dash-feature">
            <div class="dash-feature-img">
                <img src="<%= esc(nImg) %>" alt="<%= esc(nextEvent.title) %>" onerror="this.src='images/event1.jpg'">
                <span class="dash-feature-tag"><i class="bi bi-lightning-charge-fill"></i> Event terdekat</span>
            </div>
            <div class="dash-feature-body">
                <p class="dash-feature-title"><%= esc(nextEvent.title) %></p>
                <p class="dash-feature-meta"><i class="bi bi-calendar3"></i> <%= fmtDate(nextEvent.date) %> &bull; <%= esc(nextEvent.time) %> WIB</p>
                <p class="dash-feature-meta"><i class="bi bi-geo-alt"></i> <%= esc(nextEvent.location) %></p>
                <div class="dash-feature-foot">
                    <span><small>Mulai dari</small> <span class="ev-price"><%= nextEvent.minPrice > 0 ? fmtRp(nextEvent.minPrice) : "Gratis" %></span></span>
                    <span class="ev-btn ev-btn-primary ev-btn-sm">Pesan <i class="bi bi-arrow-right"></i></span>
                </div>
            </div>
        </a>
        <% } %>
    </div>
</section>

<main class="ev-page">

    <!-- Filter: kategori (kiri) & kota (kanan) -->
    <div class="dash-filterbar">
        <div class="dash-filter-group" aria-label="Filter kategori">
            <span class="dash-filter-label"><i class="bi bi-grid"></i> Kategori</span>
            <a href="<%= eventsUrl(ctx, keyword, "", selCity) %>" class="dash-chip <%= selCat.isEmpty() ? "active" : "" %>">Semua</a>
            <% if (categories != null) {
                   for (String cat : categories) { %>
            <a href="<%= eventsUrl(ctx, keyword, cat, selCity) %>" class="dash-chip <%= cat.equals(selCat) ? "active" : "" %>"><%= esc(cat) %></a>
            <%     }
               } %>
        </div>
        <div class="dash-filter-group" aria-label="Filter kota">
            <span class="dash-filter-label"><i class="bi bi-geo-alt"></i> Kota</span>
            <a href="<%= eventsUrl(ctx, keyword, selCat, "") %>" class="dash-chip <%= selCity.isEmpty() ? "active" : "" %>">Semua</a>
            <% for (String c : CITY_NAMES) { %>
            <a href="<%= eventsUrl(ctx, keyword, selCat, c) %>" class="dash-chip <%= c.equalsIgnoreCase(selCity) ? "active" : "" %>"><%= c %></a>
            <% } %>
        </div>
    </div>

    <div class="dash-result-bar">
        <p class="mb-0">
            <strong><%= events.size() %></strong> event ditemukan
            <% if (!keyword.isEmpty()) { %> untuk &ldquo;<strong><%= esc(keyword) %></strong>&rdquo;<% } %>
            <% if (!selCat.isEmpty()) { %> &middot; kategori <strong><%= esc(selCat) %></strong><% } %>
            <% if (!selCity.isEmpty()) { %> &middot; di <strong><%= esc(selCity) %></strong><% } %>
        </p>
        <% if (filtered) { %>
        <a href="<%= ctx %>/events" class="ev-btn ev-btn-light ev-btn-sm"><i class="bi bi-x-lg"></i> Hapus filter</a>
        <% } %>
    </div>


    <% if (events == null || events.isEmpty()) { %>
    <div class="ev-card ev-empty">
        <div class="ev-empty-icon"><i class="bi bi-calendar-x"></i></div>
        <% if (filtered) { %>
        <h3>Event tidak ditemukan</h3>
        <p>Coba kata kunci lain atau pilih kategori yang berbeda.</p>
        <a href="<%= ctx %>/events" class="ev-btn ev-btn-primary">Lihat semua event</a>
        <% } else { %>
        <h3>Belum ada event</h3>
        <p>Event baru akan muncul di sini. Cek lagi nanti, ya!</p>
        <% } %>
    </div>
    <% } else {
           java.util.List<Event> upcoming = new java.util.ArrayList<Event>();
           java.util.List<Event> past     = new java.util.ArrayList<Event>();
           for (Event e0 : events) { if (isPast(e0.date)) past.add(e0); else upcoming.add(e0); }
           java.util.Collections.reverse(past); // yang baru saja berakhir tampil lebih dulu
           for (int sec = 0; sec < 2; sec++) {
               java.util.List<Event> list = sec == 0 ? upcoming : past;
               boolean pastSec = sec == 1;
               if (sec == 0 && list.isEmpty()) { %>
    <div class="ev-card dash-empty-inline mb-4">
        <div class="ev-meta-icon"><i class="bi bi-calendar-event"></i></div>
        <div>
            <p class="fw-bold mb-0">Belum ada event yang akan datang</p>
            <p class="text-muted small mb-0">Semua event di bawah ini sudah berakhir. Nantikan event berikutnya!</p>
        </div>
    </div>
    <%         continue;
               }
               if (list.isEmpty()) continue; %>
    <div class="dash-section-head">
        <h2><%= pastSec ? "Sudah Berakhir" : "Akan Datang" %></h2>
        <span class="ev-badge <%= pastSec ? "ev-badge-muted" : "" %>"><%= list.size() %> event</span>
    </div>
    <div class="event-grid <%= pastSec ? "mb-0" : "mb-5" %>">
        <% for (Event ev : list) {
               String img = (ev.imageUrl != null && !ev.imageUrl.isEmpty()) ? ev.imageUrl : "images/event1.jpg"; %>
        <a class="event-card <%= pastSec ? "is-past" : "" %>" href="event-detail?id=<%= ev.id %>">
            <div class="event-card-img">
                <img src="<%= esc(img) %>" alt="<%= esc(ev.title) %>" loading="lazy" onerror="this.src='images/event1.jpg'">
                <% if (ev.category != null && !ev.category.isEmpty()) { %>
                <span class="event-card-cat"><%= esc(ev.category) %></span>
                <% } %>
                <% if (pastSec) { %>
                <span class="event-card-ended"><i class="bi bi-clock-history"></i> Selesai</span>
                <% } %>
                <div class="event-card-date">
                    <% String fd = fmtDate(ev.date); String[] parts = fd.split(" "); %>
                    <% if (parts.length == 3) { %>
                    <span class="d"><%= parts[0] %></span><span class="m"><%= parts[1] %></span>
                    <% } else { %>
                    <span class="m"><%= fd %></span>
                    <% } %>
                </div>
            </div>
            <div class="event-card-body">
                <h3 class="event-card-title"><%= esc(ev.title) %></h3>
                <p class="event-card-meta"><i class="bi bi-calendar3"></i> <%= fmtDate(ev.date) %><%= ev.time != null ? " &bull; " + esc(ev.time) + " WIB" : "" %></p>
                <p class="event-card-meta"><i class="bi bi-geo-alt"></i> <%= esc(ev.location) %></p>
                <div class="event-card-foot">
                    <div>
                        <span class="from">Mulai dari</span>
                        <span class="ev-price"><%= ev.minPrice > 0 ? fmtRp(ev.minPrice) : "Gratis" %></span>
                    </div>
                    <span class="event-card-cta"><%= pastSec ? "Lihat" : "Detail" %> <i class="bi bi-arrow-right"></i></span>
                </div>
            </div>
        </a>
        <% } %>
    </div>
    <%     }
       } %>
</main>

</body>
</html>
