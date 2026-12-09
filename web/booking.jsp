<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Event" %>
<%@ page import="model.TicketType" %>
<%@ include file="/WEB-INF/jspf/helpers.jspf" %>
<%
    if (session == null || session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    Event event = (Event) request.getAttribute("event");
    List<TicketType> ticketTypes = (List<TicketType>) request.getAttribute("ticketTypes");
    String error = (String) request.getAttribute("error");
    if (event == null) {
        response.sendRedirect(request.getContextPath() + "/events");
        return;
    }
    if (isPast(event.date)) {
        // Event sudah lewat: pemesanan ditutup, kembalikan ke halaman detail
        response.sendRedirect(request.getContextPath() + "/event-detail?id=" + event.id);
        return;
    }
    String evImage = (event.imageUrl != null && !event.imageUrl.isEmpty()) ? event.imageUrl : "images/event1.jpg";
    String ctx = request.getContextPath();
    String navActive = "events";
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pesan Tiket - <%= esc(event.title) %></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="css/theme.css?v=6">
    <link rel="stylesheet" href="css/booking.css?v=2">
</head>
<body>

<%@ include file="/WEB-INF/jspf/navbar.jspf" %>

<main class="ev-page">
    <a href="<%= ctx %>/event-detail?id=<%= event.id %>" class="ev-breadcrumb"><i class="bi bi-arrow-left"></i> Kembali ke detail event</a>

    <ol class="ev-steps">
        <li class="ev-step current"><span class="num">1</span><span class="label">Pilih Tiket</span></li>
        <li class="ev-step-line"></li>
        <li class="ev-step"><span class="num">2</span><span class="label">Pembayaran</span></li>
        <li class="ev-step-line"></li>
        <li class="ev-step"><span class="num">3</span><span class="label">E-Ticket</span></li>
    </ol>

    <% if (error != null) { %>
    <div class="ev-alert ev-alert-danger"><i class="bi bi-exclamation-triangle"></i> <%= esc(error) %></div>
    <% } %>

    <div class="booking-layout">
        <div>
            <!-- 1. Jenis tiket -->
            <section class="ev-card">
                <h2 class="ev-card-title"><span class="sec-num">1</span> Pilih jenis tiket</h2>
                <% if (ticketTypes == null || ticketTypes.isEmpty()) { %>
                <p class="text-muted mb-0">Belum ada tiket untuk event ini.</p>
                <% } else {
                       for (TicketType tt : ticketTypes) {
                           boolean soldOut = tt.getAvailable() <= 0; %>
                <label class="opt-card <%= soldOut ? "disabled" : "" %>" for="tt-<%= tt.getId() %>">
                    <input type="radio" name="selectedType" id="tt-<%= tt.getId() %>" value="<%= tt.getId() %>"
                           data-price="<%= tt.getPrice() %>" data-name="<%= esc(tt.getTypeName()) %>"
                           data-available="<%= tt.getAvailable() %>" <%= soldOut ? "disabled" : "" %>>
                    <span class="opt-radio"></span>
                    <span class="opt-body">
                        <span class="opt-title"><%= esc(tt.getTypeName()) %></span>
                        <span class="opt-sub">
                            <% if (soldOut) { %>Habis terjual<% } else { %>Tersedia <%= String.format("%,d", tt.getAvailable()) %> tiket<% } %>
                        </span>
                    </span>
                    <span class="ev-price opt-price"><%= fmtRp(tt.getPrice()) %></span>
                </label>
                <%     }
                   } %>

                <div class="qty-row">
                    <div>
                        <p class="mb-0 fw-semibold">Jumlah tiket</p>
                        <small class="text-muted" id="qty-hint">Maksimal 10 tiket per pesanan</small>
                    </div>
                    <div class="qty-control">
                        <button type="button" class="qty-btn" id="btn-minus" onclick="changeQty(-1)" disabled aria-label="Kurangi"><i class="bi bi-dash-lg"></i></button>
                        <span id="qty-display" class="qty-value">1</span>
                        <button type="button" class="qty-btn" id="btn-plus" onclick="changeQty(1)" aria-label="Tambah"><i class="bi bi-plus-lg"></i></button>
                    </div>
                </div>
            </section>

            <!-- 2. Metode pembayaran -->
            <section class="ev-card">
                <h2 class="ev-card-title"><span class="sec-num">2</span> Pilih metode pembayaran</h2>
                <div class="pay-grid">
                    <label class="opt-card">
                        <input type="radio" name="pay-method" value="qris">
                        <span class="pay-icon"><i class="bi bi-qr-code-scan"></i></span>
                        <span class="opt-body">
                            <span class="opt-title">QRIS</span>
                            <span class="opt-sub">Scan pakai GoPay, OVO, DANA, ShopeePay, m-banking</span>
                        </span>
                    </label>
                    <label class="opt-card">
                        <input type="radio" name="pay-method" value="e_wallet">
                        <span class="pay-icon"><i class="bi bi-wallet2"></i></span>
                        <span class="opt-body">
                            <span class="opt-title">E-Wallet</span>
                            <span class="opt-sub">GoPay, OVO, DANA, ShopeePay, LinkAja</span>
                        </span>
                    </label>
                    <label class="opt-card">
                        <input type="radio" name="pay-method" value="bank_transfer">
                        <span class="pay-icon"><i class="bi bi-bank"></i></span>
                        <span class="opt-body">
                            <span class="opt-title">Transfer Bank</span>
                            <span class="opt-sub">Virtual Account BCA, Mandiri, BNI, BRI</span>
                        </span>
                    </label>
                    <label class="opt-card">
                        <input type="radio" name="pay-method" value="credit_card">
                        <span class="pay-icon"><i class="bi bi-credit-card"></i></span>
                        <span class="opt-body">
                            <span class="opt-title">Kartu Debit / Kredit</span>
                            <span class="opt-sub">Visa, Mastercard, JCB, GPN</span>
                        </span>
                    </label>
                </div>
            </section>
        </div>

        <!-- Ringkasan pesanan -->
        <aside>
            <div class="ev-card ev-sticky">
                <div class="sum-event">
                    <img src="<%= esc(evImage) %>" alt="" onerror="this.src='images/event1.jpg'">
                    <div>
                        <p class="sum-title"><%= esc(event.title) %></p>
                        <p class="sum-meta"><i class="bi bi-calendar3"></i> <%= fmtDate(event.date) %> &bull; <%= esc(event.time) %> WIB</p>
                        <p class="sum-meta"><i class="bi bi-geo-alt"></i> <%= esc(event.location) %></p>
                    </div>
                </div>

                <div class="sum-lines">
                    <div class="ev-summary-row"><span class="k">Jenis tiket</span><span class="v" id="sum-type">&ndash;</span></div>
                    <div class="ev-summary-row"><span class="k">Harga satuan</span><span class="v" id="sum-price">&ndash;</span></div>
                    <div class="ev-summary-row"><span class="k">Jumlah</span><span class="v" id="sum-qty">1 tiket</span></div>
                    <div class="ev-summary-row"><span class="k">Pembayaran</span><span class="v" id="sum-method">&ndash;</span></div>
                </div>

                <div class="sum-total">
                    <span>Total bayar</span>
                    <span class="ev-price" id="total-value">Rp 0</span>
                </div>

                <button type="button" class="ev-btn ev-btn-primary ev-btn-block ev-btn-lg" id="btn-pay" disabled onclick="confirmPay()">
                    Lanjut ke Pembayaran <i class="bi bi-arrow-right"></i>
                </button>
                <p class="text-muted small text-center mt-2 mb-0" id="pay-hint">Pilih jenis tiket dan metode pembayaran dulu.</p>
            </div>
        </aside>
    </div>

    <!-- Form yang dikirim ke BookingServlet -->
    <form id="booking-form" action="<%= ctx %>/booking" method="post" style="display:none;">
        <input type="hidden" name="eventId" value="<%= event.id %>">
        <input type="hidden" name="ticketTypeId" id="form-ticket-type-id">
        <input type="hidden" name="quantity" id="form-quantity">
        <input type="hidden" name="totalPrice" id="form-total-price">
        <input type="hidden" name="paymentMethod" id="form-payment-method">
    </form>
</main>

<script>
    var qty = 1;
    var MAX_PER_ORDER = 10;
    var METHOD_LABEL = { qris: 'QRIS', e_wallet: 'E-Wallet', bank_transfer: 'Transfer Bank', credit_card: 'Kartu Kredit/Debit' };

    function rupiah(n) { return 'Rp ' + Math.round(n).toLocaleString('id-ID'); }
    function selectedType() { return document.querySelector('input[name="selectedType"]:checked'); }
    function selectedMethod() { return document.querySelector('input[name="pay-method"]:checked'); }

    function maxQty() {
        var t = selectedType();
        if (!t) return MAX_PER_ORDER;
        return Math.max(1, Math.min(MAX_PER_ORDER, parseInt(t.dataset.available, 10) || 1));
    }

    function changeQty(delta) {
        qty = Math.min(maxQty(), Math.max(1, qty + delta));
        render();
    }

    function render() {
        var t = selectedType();
        var m = selectedMethod();
        if (qty > maxQty()) qty = maxQty();

        document.getElementById('qty-display').textContent = qty;
        document.getElementById('btn-minus').disabled = qty <= 1;
        document.getElementById('btn-plus').disabled = qty >= maxQty();
        document.getElementById('qty-hint').textContent = 'Maksimal ' + maxQty() + ' tiket per pesanan';
        document.getElementById('sum-qty').textContent = qty + ' tiket';

        if (t) {
            var price = parseFloat(t.dataset.price);
            document.getElementById('sum-type').textContent = t.dataset.name;
            document.getElementById('sum-price').textContent = rupiah(price);
            document.getElementById('total-value').textContent = rupiah(price * qty);
        }
        document.getElementById('sum-method').textContent = m ? METHOD_LABEL[m.value] : '–';

        var ready = !!(t && m);
        document.getElementById('btn-pay').disabled = !ready;
        var hint = document.getElementById('pay-hint');
        if (!t) hint.textContent = 'Pilih jenis tiket dulu.';
        else if (!m) hint.textContent = 'Pilih metode pembayaran dulu.';
        else hint.textContent = 'Kamu akan diarahkan ke halaman pembayaran.';
    }

    document.querySelectorAll('input[name="selectedType"], input[name="pay-method"]').forEach(function (el) {
        el.addEventListener('change', render);
    });

    function confirmPay() {
        var t = selectedType();
        var m = selectedMethod();
        if (!t || !m) return;
        document.getElementById('form-ticket-type-id').value = t.value;
        document.getElementById('form-quantity').value = qty;
        document.getElementById('form-total-price').value = parseFloat(t.dataset.price) * qty;
        document.getElementById('form-payment-method').value = m.value;
        var btn = document.getElementById('btn-pay');
        btn.disabled = true;
        btn.innerHTML = '<span class="spinner-border spinner-border-sm"></span> Memproses...';
        document.getElementById('booking-form').submit();
    }

    // Pilih otomatis jika hanya ada satu jenis tiket yang tersedia
    (function () {
        var avail = document.querySelectorAll('input[name="selectedType"]:not(:disabled)');
        if (avail.length === 1) avail[0].checked = true;
        render();
    })();
</script>
</body>
</html>
