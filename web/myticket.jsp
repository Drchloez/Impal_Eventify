<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Booking" %>
<%@ include file="/WEB-INF/jspf/helpers.jspf" %>
<%
    if (session == null || session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    List<Booking> tickets = (List<Booking>) request.getAttribute("tickets");
    String navActive = "tickets";
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tiket Saya - Eventify</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="css/theme.css?v=6">
    <link rel="stylesheet" href="css/myticket.css?v=2">
</head>
<body>

<!-- QR Modal -->
<div class="modal-overlay" id="qrModal" onclick="closeModal(event)">
    <div class="modal-card" onclick="event.stopPropagation()" role="dialog" aria-modal="true" aria-labelledby="qrTitle">
        <h3 class="fw-bold mb-1 fs-4" id="qrTitle">E-Ticket Kamu</h3>
        <p class="text-muted mb-3" id="modalEventTitle">-</p>
        <div class="qr-box">
            <div class="qr-inner">
                <div id="qrCodeContainer" class="d-flex justify-content-center align-items-center"></div>
            </div>
        </div>
        <div class="mb-3">
            <p class="text-muted small mb-1">Kode Tiket (scan di gate masuk)</p>
            <p class="fw-bold font-monospace fs-5 mb-0" id="modalTicketNumber">-</p>
        </div>
        <div class="d-flex gap-2">
            <button type="button" class="ev-btn ev-btn-light w-50" onclick="downloadQRCode()">
                <i class="bi bi-download"></i> Simpan QR
            </button>
            <button type="button" class="ev-btn ev-btn-primary w-50" onclick="hideModal()">
                Tutup
            </button>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/jspf/navbar.jspf" %>

<main class="ev-page ev-page-narrow">
    <div class="ev-page-head">
        <h1 class="ev-page-title">Tiket Saya</h1>
        <p class="ev-page-sub">Semua tiket yang sudah kamu pesan. Tunjukkan QR code di gate masuk event.</p>
    </div>

    <% if (tickets == null || tickets.isEmpty()) { %>
    <div class="ev-card ev-empty">
        <div class="ev-empty-icon"><i class="bi bi-ticket-perforated"></i></div>
        <h3>Belum ada tiket</h3>
        <p>Yuk cari event menarik dan pesan tiket pertamamu!</p>
        <a href="<%= request.getContextPath() %>/events" class="ev-btn ev-btn-primary"><i class="bi bi-compass"></i> Jelajahi Event</a>
    </div>
    <% } else {
        for (Booking t : tickets) {
            boolean isPending = "pending".equalsIgnoreCase(t.paymentStatus);
            boolean isActive  = "active".equalsIgnoreCase(t.ticketStatus); %>

    <div class="ticket-card">
        <div class="ticket-inner">
            <div class="ticket-image-wrap">
                <img src="<%= t.eventImageUrl != null && !t.eventImageUrl.isEmpty() ? esc(t.eventImageUrl) : "images/event1.jpg" %>"
                     alt="<%= esc(t.eventTitle) %>" class="ticket-image"
                     onerror="this.src='images/event1.jpg'">
            </div>
            <div class="ticket-body">
                <div class="d-flex align-items-start justify-content-between mb-2 flex-wrap gap-2">
                    <div>
                        <h3 class="ticket-title"><%= esc(t.eventTitle) %></h3>
                        <span class="badge-type"><%= esc(t.typeName) %> &times; <%= t.quantity %></span>
                    </div>
                    <% if (isPending) { %>
                    <span class="ev-badge ev-badge-warning"><i class="bi bi-clock-history"></i> Menunggu Pembayaran</span>
                    <% } else if (isActive) { %>
                    <span class="ev-badge ev-badge-success"><i class="bi bi-check-circle"></i> Aktif</span>
                    <% } else { %>
                    <span class="ev-badge ev-badge-muted"><%= esc(t.ticketStatus) %></span>
                    <% } %>
                </div>

                <div class="ticket-meta">
                    <div><i class="bi bi-calendar3"></i> <%= fmtDate(t.eventDate) %> &bull; <%= esc(t.eventTime) %> WIB</div>
                    <div><i class="bi bi-geo-alt"></i> <%= esc(t.eventLocation) %></div>
                    <% if (isPending) { %>
                    <div><i class="bi bi-receipt"></i> <span class="font-monospace">Kode Bayar: <%= esc(t.paymentCode != null ? t.paymentCode : ("PAY-" + t.id)) %></span></div>
                    <% } else { %>
                    <div><i class="bi bi-upc-scan"></i> <span class="font-monospace"><%= esc(t.ticketCode) %></span></div>
                    <% } %>
                </div>

                <div class="ticket-actions">
                    <% if (isPending) { %>
                    <a href="<%= request.getContextPath() %>/payment?bookingId=<%= t.id %>" class="ev-btn ev-btn-primary ev-btn-sm">
                        <i class="bi bi-wallet2"></i> Lanjutkan Pembayaran
                    </a>
                    <% } else { %>
                    <button type="button" class="ev-btn ev-btn-primary ev-btn-sm"
                            data-title="<%= esc(t.eventTitle) %>" data-code="<%= esc(t.ticketCode) %>"
                            onclick="showQR(this.dataset.title, this.dataset.code)">
                        <i class="bi bi-qr-code"></i> Tampilkan QR
                    </button>
                    <% } %>
                </div>
            </div>
        </div>
    </div>

    <%  }
    } %>

</main>

<script src="https://cdnjs.cloudflare.com/ajax/libs/qrcodejs/1.0.0/qrcode.min.js"></script>
<script>
var currentTicketCode = "";

function showQR(eventTitle, ticketNumber) {
    currentTicketCode = ticketNumber || "EVENTIFY-TICKET";
    document.getElementById('modalEventTitle').textContent = eventTitle;
    document.getElementById('modalTicketNumber').textContent = ticketNumber;

    var container = document.getElementById('qrCodeContainer');
    container.innerHTML = "";

    if (typeof QRCode !== "undefined") {
        new QRCode(container, {
            text: ticketNumber,
            width: 170,
            height: 170,
            colorDark: "#1e293b",
            colorLight: "#ffffff",
            correctLevel: QRCode.CorrectLevel.H
        });
    } else {
        var img = document.createElement("img");
        img.src = "https://api.qrserver.com/v1/create-qr-code/?size=170x170&data=" + encodeURIComponent(ticketNumber);
        img.alt = "QR Code " + ticketNumber;
        img.style.width = "170px";
        img.style.height = "170px";
        container.appendChild(img);
    }

    document.getElementById('qrModal').classList.add('show');
}

function hideModal() {
    document.getElementById('qrModal').classList.remove('show');
}

function downloadQRCode() {
    var container = document.getElementById('qrCodeContainer');
    var canvas = container.querySelector('canvas');
    var img = container.querySelector('img');
    var dataUrl = canvas ? canvas.toDataURL("image/png") : (img && img.src ? img.src : "");
    if (!dataUrl) return;
    var a = document.createElement('a');
    a.href = dataUrl;
    a.download = 'Tiket-' + (currentTicketCode || 'QR') + '.png';
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
}

function closeModal(e) {
    if (e.target === document.getElementById('qrModal')) hideModal();
}
document.addEventListener('keydown', function (e) { if (e.key === 'Escape') hideModal(); });
</script>
</body>
</html>
