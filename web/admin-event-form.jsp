<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Event" %>
<%@ page import="model.TicketType" %>
<%@ include file="/WEB-INF/jspf/helpers.jspf" %>
<%
    if (session == null || !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    Event            event       = (Event)            request.getAttribute("event");
    List<TicketType> ticketTypes = (List<TicketType>) request.getAttribute("ticketTypes");
    String           error       = (String)           request.getAttribute("error");
    boolean isEdit      = (event != null);
    String  formAction  = isEdit ? "update" : "create";
    String[] catOptions = {"Music","Technology","Food","Sport","Art","Education","Other"};
    String ctx = request.getContextPath();
    String navActive = "admin";
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= isEdit ? "Edit Event" : "Tambah Event" %> - Eventify Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/theme.css?v=6">
    <link rel="stylesheet" href="<%= ctx %>/css/dashboard.css?v=8">
    <style>
        .adm-form-layout { display: grid; grid-template-columns: minmax(0, 1fr) 340px; gap: 24px; align-items: start; }
        .adm-preview-label { font-size: 12.5px; font-weight: 700; color: var(--ev-muted); text-transform: uppercase; letter-spacing: .4px; margin: 0 0 10px; }
        .adm-preview .event-card { pointer-events: none; margin-bottom: 16px; }
        .adm-preview .event-card:hover { transform: none; }
        .adm-side-actions { display: grid; gap: 8px; }
        @media (max-width: 900px) {
            .adm-form-layout { grid-template-columns: 1fr; }
            .adm-preview.ev-sticky { position: static; }
        }
        .form-label { font-weight: 600; font-size: 14px; color: var(--ev-ink); }
        .form-control, .form-select { border-radius: 12px; border: 1.5px solid var(--ev-border); padding: 10px 14px; }
        .req { color: var(--ev-primary); }
        .img-preview {
            width: 100%; height: 160px; border-radius: 12px; object-fit: cover;
            background: var(--ev-primary-softer); border: 1.5px dashed var(--ev-border); display: block;
        }
        .tt-row {
            display: grid;
            grid-template-columns: auto minmax(0, 1.4fr) minmax(0, 1fr) minmax(0, .8fr) auto;
            gap: 10px;
            align-items: center;
            padding: 12px;
            border: 1.5px solid var(--ev-border);
            border-radius: 12px;
            margin-bottom: 10px;
            background: #fff;
        }
        .tt-row .form-control { padding: 8px 12px; }
        .tt-tag { font-size: 11px; font-weight: 700; padding: 3px 9px; border-radius: 999px; white-space: nowrap; width: 76px; text-align: center; }
        .tt-tag.existing { background: #eef0ff; color: #4338ca; }
        .tt-tag.new { background: var(--ev-success-soft); color: var(--ev-success); }
        .tt-sold { grid-column: 2 / -1; font-size: 12px; color: var(--ev-muted); margin-top: -4px; }
        .tt-head { display: grid; grid-template-columns: auto minmax(0, 1.4fr) minmax(0, 1fr) minmax(0, .8fr) auto; gap: 10px; padding: 0 12px 6px; font-size: 12px; font-weight: 700; color: var(--ev-muted); text-transform: uppercase; letter-spacing: .3px; }
        .tt-head span:first-child { width: 76px; }
        .tt-head span:last-child { width: 36px; }
        .form-actions {
            position: sticky; bottom: 0; z-index: 5;
            background: rgba(253, 246, 249, .95); backdrop-filter: blur(6px);
            padding: 14px 0; margin-top: 8px; border-top: 1px solid var(--ev-border);
            display: flex; gap: 10px; justify-content: flex-end;
        }
        @media (max-width: 640px) {
            .tt-head { display: none; }
            .tt-row { grid-template-columns: 1fr 1fr; }
            .tt-row .tt-tag { grid-column: 1 / -1; justify-self: start; }
            .tt-row .tt-name { grid-column: 1 / -1; }
            .tt-sold { grid-column: 1 / -1; }
        }
    </style>
</head>
<body>

<%@ include file="/WEB-INF/jspf/navbar.jspf" %>

<main class="ev-page">
    <a href="<%= ctx %>/admin/events" class="ev-breadcrumb"><i class="bi bi-arrow-left"></i> Kembali ke Kelola Event</a>
    <div class="ev-page-head">
        <h1 class="ev-page-title"><%= isEdit ? "Edit Event" : "Tambah Event Baru" %></h1>
        <p class="ev-page-sub">Kolom bertanda <span class="req">*</span> wajib diisi.</p>
    </div>

    <% if (error != null) { %>
    <div class="ev-alert ev-alert-danger"><i class="bi bi-exclamation-triangle"></i> <%= esc(error) %></div>
    <% } %>

    <form action="<%= ctx %>/admin/events" method="post">
        <input type="hidden" name="action" value="<%= formAction %>">
        <% if (isEdit) { %>
        <input type="hidden" name="id" value="<%= event.id %>">
        <% } %>

        <div class="adm-form-layout">
        <div>

        <!-- Informasi dasar -->
        <section class="ev-card">
            <h2 class="ev-card-title"><i class="bi bi-info-circle"></i> Informasi Event</h2>

            <div class="mb-3">
                <label class="form-label" for="f-title">Judul Event <span class="req">*</span></label>
                <input type="text" id="f-title" name="title" class="form-control" placeholder="mis. Java Music Festival 2026"
                       value="<%= isEdit ? esc(event.title) : "" %>" required>
            </div>

            <div class="mb-3">
                <label class="form-label" for="f-desc">Deskripsi</label>
                <textarea id="f-desc" name="description" class="form-control" rows="4"
                          placeholder="Ceritakan tentang event ini..."><%= isEdit && event.description != null ? esc(event.description) : "" %></textarea>
            </div>

            <div class="row g-3">
                <div class="col-sm-6">
                    <label class="form-label" for="f-cat">Kategori</label>
                    <select id="f-cat" name="category" class="form-select">
                        <% for (String c : catOptions) { %>
                        <option value="<%= c %>" <%= (isEdit && c.equals(event.category)) ? "selected" : "" %>><%= c %></option>
                        <% } %>
                    </select>
                </div>
                <div class="col-sm-6">
                    <label class="form-label" for="f-cap">Kapasitas <span class="req">*</span></label>
                    <div class="input-group">
                        <input type="number" id="f-cap" name="capacity" class="form-control"
                               value="<%= isEdit ? event.capacity : 100 %>" min="1" required>
                        <span class="input-group-text" style="border-radius:0 12px 12px 0;">orang</span>
                    </div>
                </div>
            </div>
        </section>

        <!-- Waktu & tempat -->
        <section class="ev-card">
            <h2 class="ev-card-title"><i class="bi bi-calendar-event"></i> Waktu &amp; Tempat</h2>
            <div class="row g-3">
                <div class="col-sm-6">
                    <label class="form-label" for="f-date">Tanggal <span class="req">*</span></label>
                    <input type="date" id="f-date" name="date" class="form-control" value="<%= isEdit ? esc(event.date) : "" %>" required>
                </div>
                <div class="col-sm-6">
                    <label class="form-label" for="f-time">Jam Mulai <span class="req">*</span></label>
                    <input type="time" id="f-time" name="time" class="form-control" value="<%= isEdit ? esc(event.time) : "" %>" required>
                </div>
                <div class="col-12">
                    <label class="form-label" for="f-loc">Lokasi <span class="req">*</span></label>
                    <input type="text" id="f-loc" name="location" class="form-control" placeholder="Nama tempat, kota"
                           value="<%= isEdit ? esc(event.location) : "" %>" required>
                </div>
            </div>
        </section>

        <!-- Gambar -->
        <section class="ev-card">
            <h2 class="ev-card-title"><i class="bi bi-image"></i> Gambar Banner</h2>
            <label class="form-label" for="f-img">URL Gambar (opsional)</label>
            <input type="url" id="f-img" name="imageUrl" class="form-control" placeholder="https://..."
                   value="<%= isEdit && event.imageUrl != null ? esc(event.imageUrl) : "" %>">
            <small class="text-muted">Kosongkan untuk memakai gambar default. Hasilnya terlihat di pratinjau kartu.</small>
        </section>

        <!-- Jenis tiket -->
        <section class="ev-card">
            <div class="d-flex justify-content-between align-items-start flex-wrap gap-2 mb-3">
                <h2 class="ev-card-title mb-0"><i class="bi bi-ticket-perforated"></i> Jenis Tiket</h2>
                <% if (isEdit) { %>
                <small class="text-muted" style="max-width:340px;">Tiket yang sudah terjual tidak bisa dihapus &mdash; kuotanya tidak boleh di bawah jumlah terjual.</small>
                <% } %>
            </div>

            <div class="tt-head"><span></span><span>Nama</span><span>Harga (Rp)</span><span>Kuota</span><span></span></div>

            <div id="ticket-types">
                <% if (isEdit && ticketTypes != null && !ticketTypes.isEmpty()) {
                       for (TicketType tt : ticketTypes) { %>
                <div class="tt-row">
                    <span class="tt-tag existing">Tersimpan</span>
                    <input type="hidden" name="ticketTypeId" value="<%= tt.id %>">
                    <input type="text" name="ticketTypeName" class="form-control tt-name" value="<%= esc(tt.typeName) %>" placeholder="Nama" required>
                    <input type="number" name="ticketTypePrice" class="form-control" value="<%= (long) tt.price %>" placeholder="Harga" min="0" required>
                    <input type="number" name="ticketTypeQuota" class="form-control" value="<%= tt.quota %>" placeholder="Kuota" min="<%= Math.max(1, tt.sold) %>" required>
                    <% if (tt.sold == 0) { %>
                    <button type="button" class="icon-btn-x" onclick="removeRow(this)" title="Hapus jenis tiket"><i class="bi bi-x-lg"></i></button>
                    <% } else { %>
                    <span style="width:36px;"></span>
                    <% } %>
                    <div class="tt-sold"><i class="bi bi-bag-check"></i> Terjual <%= tt.sold %> tiket</div>
                </div>
                <%     }
                   } %>

                <div class="tt-row">
                    <span class="tt-tag new">Baru</span>
                    <input type="hidden" name="ticketTypeId" value="new">
                    <input type="text" name="ticketTypeName" class="form-control tt-name" placeholder="mis. Regular" <%= !isEdit ? "required" : "" %>>
                    <input type="number" name="ticketTypePrice" class="form-control" placeholder="Harga" min="0" <%= !isEdit ? "required" : "" %>>
                    <input type="number" name="ticketTypeQuota" class="form-control" placeholder="Kuota" min="1" <%= !isEdit ? "required" : "" %>>
                    <% if (isEdit) { %>
                    <button type="button" class="icon-btn-x" onclick="removeRow(this)" title="Hapus baris"><i class="bi bi-x-lg"></i></button>
                    <% } else { %>
                    <span style="width:36px;"></span>
                    <% } %>
                </div>
            </div>

            <button type="button" class="ev-btn ev-btn-ghost ev-btn-sm mt-1" onclick="addNewTicketRow()">
                <i class="bi bi-plus-lg"></i> Tambah Jenis Tiket
            </button>
        </section>

        </div>

        <!-- Kolom kanan: pratinjau kartu (seperti yang dilihat peserta) + tombol simpan -->
        <aside class="adm-preview ev-sticky">
            <p class="adm-preview-label"><i class="bi bi-eye"></i> Pratinjau di halaman peserta</p>
            <div class="event-card">
                <div class="event-card-img">
                    <img id="imgPreview" alt="Pratinjau gambar"
                         src="<%= esc(eventImg(ctx, isEdit ? event.imageUrl : null)) %>"
                         onerror="this.src='<%= ctx %>/images/event1.jpg'">
                    <span class="event-card-cat" id="pvCat"><%= isEdit && event.category != null ? esc(event.category) : catOptions[0] %></span>
                    <div class="event-card-date"><span class="d" id="pvDay">--</span><span class="m" id="pvMon">---</span></div>
                </div>
                <div class="event-card-body">
                    <h3 class="event-card-title" id="pvTitle"><%= isEdit ? esc(event.title) : "Judul event" %></h3>
                    <p class="event-card-meta"><i class="bi bi-calendar3"></i> <span id="pvDate">Tanggal &amp; jam</span></p>
                    <p class="event-card-meta"><i class="bi bi-geo-alt"></i> <span id="pvLoc"><%= isEdit ? esc(event.location) : "Lokasi" %></span></p>
                    <div class="event-card-foot">
                        <div><span class="from">Mulai dari</span><span class="ev-price" id="pvPrice">Rp 0</span></div>
                        <span class="event-card-cta">Detail <i class="bi bi-arrow-right"></i></span>
                    </div>
                </div>
            </div>

            <div class="adm-side-actions">
                <button type="submit" class="ev-btn ev-btn-primary ev-btn-lg ev-btn-block">
                    <i class="bi bi-check2"></i> <%= isEdit ? "Simpan Perubahan" : "Buat Event" %>
                </button>
                <a href="<%= ctx %>/admin/events" class="ev-btn ev-btn-light ev-btn-block">Batal</a>
                <% if (isEdit) { %>
                <a href="<%= ctx %>/event-detail?id=<%= event.id %>" class="ev-btn ev-btn-ghost ev-btn-block" target="_blank" rel="noopener">
                    <i class="bi bi-box-arrow-up-right"></i> Buka halaman event
                </a>
                <% } %>
            </div>
        </aside>
        </div>
    </form>
</main>

<style>
    .icon-btn-x {
        width: 36px; height: 36px; border-radius: 10px; border: 1.5px solid var(--ev-border);
        background: #fff; color: var(--ev-muted); display: inline-flex; align-items: center; justify-content: center; cursor: pointer;
    }
    .icon-btn-x:hover { background: var(--ev-danger); border-color: var(--ev-danger); color: #fff; }
</style>

<script>
function addNewTicketRow() {
    var container = document.getElementById('ticket-types');
    var row = document.createElement('div');
    row.className = 'tt-row';
    row.innerHTML =
        '<span class="tt-tag new">Baru</span>' +
        '<input type="hidden" name="ticketTypeId" value="new">' +
        '<input type="text" name="ticketTypeName" class="form-control tt-name" placeholder="Nama">' +
        '<input type="number" name="ticketTypePrice" class="form-control" placeholder="Harga" min="0">' +
        '<input type="number" name="ticketTypeQuota" class="form-control" placeholder="Kuota" min="1">' +
        '<button type="button" class="icon-btn-x" onclick="removeRow(this)" title="Hapus baris"><i class="bi bi-x-lg"></i></button>';
    container.appendChild(row);
    row.querySelector('.tt-name').focus();
}

function removeRow(btn) {
    btn.closest('.tt-row').remove();
    updatePreview();
}

// Pratinjau kartu event: ikut berubah saat form diisi
var MONTHS = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];
var FALLBACK_IMG = '<%= ctx %>/images/event1.jpg';

function val(id) { var el = document.getElementById(id); return el ? el.value.trim() : ''; }

function updatePreview() {
    document.getElementById('pvTitle').textContent = val('f-title') || 'Judul event';
    document.getElementById('pvLoc').textContent   = val('f-loc')   || 'Lokasi';
    document.getElementById('pvCat').textContent   = val('f-cat');

    var d = val('f-date'), t = val('f-time');
    if (/^\d{4}-\d{2}-\d{2}$/.test(d)) {
        var p = d.split('-');
        var day = parseInt(p[2], 10), mon = MONTHS[parseInt(p[1], 10) - 1];
        document.getElementById('pvDay').textContent = day;
        document.getElementById('pvMon').textContent = mon;
        document.getElementById('pvDate').textContent = day + ' ' + mon + ' ' + p[0] + (t ? ' • ' + t + ' WIB' : '');
    } else {
        document.getElementById('pvDay').textContent = '--';
        document.getElementById('pvMon').textContent = '---';
        document.getElementById('pvDate').textContent = 'Tanggal & jam';
    }

    var min = null;
    document.querySelectorAll('input[name="ticketTypePrice"]').forEach(function (el) {
        var v = parseFloat(el.value);
        if (!isNaN(v) && (min === null || v < min)) min = v;
    });
    document.getElementById('pvPrice').textContent =
        min === null ? 'Rp 0' : (min === 0 ? 'Gratis' : 'Rp ' + Math.round(min).toLocaleString('id-ID'));
}

(function () {
    var img = document.getElementById('imgPreview');
    document.getElementById('f-img').addEventListener('input', function () {
        img.src = this.value.trim() || FALLBACK_IMG;
    });
    // satu listener untuk semua input (termasuk baris tiket yang ditambah belakangan)
    document.querySelector('form').addEventListener('input', updatePreview);
    document.querySelector('form').addEventListener('change', updatePreview);
    updatePreview();
})();
</script>
</body>
</html>
