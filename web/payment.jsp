<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.Booking" %>
<%@ include file="/WEB-INF/jspf/helpers.jspf" %>
<%
    if (session == null || session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    Booking booking = (Booking) request.getAttribute("booking");
    String qrPayload = (String) request.getAttribute("qrPayload");
    String error = (String) request.getAttribute("error");

    if (booking == null) {
        response.sendRedirect(request.getContextPath() + "/events");
        return;
    }

    String method = booking.paymentMethod != null ? booking.paymentMethod : "qris";
    boolean isQris   = "qris".equals(method);
    boolean isWallet = "e_wallet".equals(method);
    boolean isCard   = "credit_card".equals(method);
    String userPhone = (String) session.getAttribute("userPhone");
    if (userPhone == null) userPhone = "";
    String methodLabel;
    String codeLabel;
    String guideText;
    if ("bank_transfer".equals(method)) {
        methodLabel = "Transfer Bank (Virtual Account)";
        codeLabel = "Nomor Virtual Account";
        guideText = "Transfer sesuai nominal ke nomor Virtual Account di bawah melalui ATM, Internet Banking, atau Mobile Banking.";
    } else if (isWallet) {
        methodLabel = "E-Wallet";
        codeLabel = "Kode Pembayaran";
        guideText = "Pilih e-wallet yang kamu pakai, masukkan nomor HP yang terdaftar, lalu konfirmasi pembayaran di aplikasinya.";
    } else if (isCard) {
        methodLabel = "Kartu Debit / Kredit";
        codeLabel = "Kode Otorisasi Pembayaran";
        guideText = "Masukkan data kartu debit atau kredit kamu. Kami menerima Visa, Mastercard, JCB, dan GPN.";
    } else {
        methodLabel = "QRIS (QR Pembayaran)";
        codeLabel = "Kode Referensi QRIS";
        guideText = "Scan QR Code di bawah menggunakan GoPay, OVO, DANA, ShopeePay, atau aplikasi Mobile Banking mana saja.";
    }

    String payCode = booking.paymentCode != null ? booking.paymentCode : ("PAY-" + booking.id);
    String navActive = "tickets";
    if (qrPayload == null || qrPayload.isEmpty()) {
        qrPayload = payCode;
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pembayaran - Eventify</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="css/theme.css?v=6">
    <link rel="stylesheet" href="css/payment.css?v=2">
    <style>
        .status-pill {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 14px;
            border-radius: 999px;
            background: #fff3cd;
            color: #997404;
            font-size: 13px;
            font-weight: 600;
        }
        .timer-pill {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 14px;
            border-radius: 999px;
            background: #ffe0ec;
            color: #d63384;
            font-size: 13px;
            font-weight: 700;
            font-family: monospace;
        }
        .qr-pay-box {
            background: #fff5f9;
            border: 2px dashed #ffc4dd;
            border-radius: 20px;
            padding: 24px 16px;
            text-align: center;
        }
        .qr-pay-inner {
            background: #ffffff;
            width: 214px;
            height: 214px;
            margin: 0 auto 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 16px;
            padding: 12px;
            box-shadow: 0 6px 20px rgba(255, 95, 162, 0.14);
        }
        #paymentQrContainer canvas,
        #paymentQrContainer img {
            display: block;
            margin: auto;
            border-radius: 8px;
        }
        .pay-code-box {
            background: #ffffff;
            border: 2px solid #ffe0ec;
            border-radius: 14px;
            padding: 12px 16px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            flex-wrap: wrap;
        }
        .pay-code-value {
            font-family: monospace;
            font-size: 20px;
            font-weight: 700;
            color: #ff3d8b;
            letter-spacing: 0.6px;
            word-break: break-all;
        }
        .btn-copy-code {
            background: #ffe0ec;
            color: #d63384;
            border: none;
            border-radius: 20px;
            padding: 7px 14px;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            transition: .2s;
        }
        .btn-copy-code:hover {
            background: #ff5fa2;
            color: #ffffff;
        }
        .amount-highlight {
            color: #ff5fa2;
            font-size: 26px;
            font-weight: 800;
        }
        .btn-cancel-pay {
            width: 100%;
            background: #ffffff;
            color: #6c757d;
            border: 2px solid #e9ecef;
            padding: 12px;
            border-radius: 30px;
            font-size: 14px;
            font-weight: 600;
            transition: .2s;
        }
        .btn-cancel-pay:hover {
            border-color: #dc3545;
            color: #dc3545;
            background: #fff5f5;
        }

        /* ===== E-Wallet ===== */
        .wallet-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(120px, 1fr)); gap: 10px; }
        .wallet-opt {
            position: relative;
            display: flex; flex-direction: column; align-items: center; gap: 8px;
            padding: 16px 10px 12px;
            border: 1.5px solid var(--ev-border); border-radius: 14px;
            background: #fff; cursor: pointer; transition: .15s;
        }
        .wallet-opt:hover { border-color: #ffc2d7; }
        .wallet-opt input { position: absolute; opacity: 0; pointer-events: none; }
        .wallet-opt:has(input:checked) { border-color: var(--ev-primary); box-shadow: 0 0 0 3px var(--ev-primary-soft); }
        .wallet-opt:has(input:focus-visible) { outline: 2px solid var(--ev-primary); outline-offset: 2px; }
        .wallet-logo {
            width: 100%; height: 40px;
            display: flex; align-items: center; justify-content: center;
        }
        .wallet-logo img { max-width: 92px; max-height: 32px; object-fit: contain; }
        .wallet-name { font-size: 13.5px; font-weight: 700; color: var(--ev-ink); }
        .wallet-check { position: absolute; top: 8px; right: 8px; color: var(--ev-primary); display: none; }
        .wallet-opt:has(input:checked) .wallet-check { display: block; }
        .wallet-detail { margin-top: 18px; padding-top: 18px; border-top: 1px dashed var(--ev-border); }
        .wallet-steps { background: var(--ev-primary-softer); border-radius: 12px; padding: 12px 14px; margin-top: 14px; }
        .wallet-steps ol { padding-left: 18px; }
        .wallet-steps li + li { margin-top: 4px; }

        /* ===== Kartu ===== */
        .pay-input-group .input-group-text { background: #fff; border-color: var(--ev-border); color: var(--ev-muted); }
        .card-section .form-control { border-color: var(--ev-border); border-radius: 10px; padding: 10px 12px; }
        .pay-input-group .form-control { border-top-left-radius: 0; border-bottom-left-radius: 0; }
        .card-section .form-control:focus { border-color: var(--ev-primary); box-shadow: 0 0 0 3px var(--ev-primary-soft); }
        .form-control.is-bad { border-color: var(--ev-danger) !important; }
        .field-error { color: var(--ev-danger); font-size: 12.5px; min-height: 0; margin-top: 4px; }
        .field-error:empty { display: none; }
        .card-preview {
            max-width: 360px; aspect-ratio: 1.586; margin: 0 auto 20px;
            border-radius: 16px; padding: 18px 20px;
            display: flex; flex-direction: column; justify-content: space-between;
            color: #fff;
            background: linear-gradient(135deg, #ff5fa2 0%, #c2185b 55%, #6a1b4d 100%);
            box-shadow: 0 14px 30px rgba(194, 24, 91, .28);
            transition: background .3s;
        }
        .card-preview.visa       { background: linear-gradient(135deg, #1a1f71 0%, #3a4bb3 100%); }
        .card-preview.mastercard { background: linear-gradient(135deg, #2b2b2b 0%, #5c5c5c 100%); }
        .card-preview.jcb        { background: linear-gradient(135deg, #0b6b3a 0%, #1f9e5a 100%); }
        .card-preview.amex       { background: linear-gradient(135deg, #0a6fb8 0%, #2a9be0 100%); }
        .card-preview.gpn        { background: linear-gradient(135deg, #b71c1c 0%, #e53935 100%); }
        .card-chip { font-size: 30px; opacity: .85; }
        .card-brand { background: #fff; border-radius: 8px; padding: 4px 8px; display: inline-flex; align-items: center; box-shadow: 0 2px 6px rgba(0,0,0,.15); }
        .card-brand img { height: 22px; max-width: 64px; object-fit: contain; display: block; }
        .brand-row { display: flex; gap: 6px; align-items: center; }
        .brand-row img {
            height: 26px; width: 42px; object-fit: contain;
            background: #fff; border: 1px solid var(--ev-border); border-radius: 6px; padding: 3px 4px;
            transition: opacity .2s, filter .2s, border-color .2s;
        }
        .brand-row.has-brand img { opacity: .3; filter: grayscale(1); }
        .brand-row.has-brand img.on { opacity: 1; filter: none; border-color: var(--ev-primary); }
        .cc-brand-slot { min-width: 58px; justify-content: center; border-left: 0; }
        .cc-brand-slot img { height: 20px; max-width: 44px; object-fit: contain; }
        .pay-input-group #ccNumber { border-right: 0; border-top-right-radius: 0; border-bottom-right-radius: 0; }
        .card-number { font-family: monospace; font-size: clamp(16px, 4.2vw, 21px); letter-spacing: 2px; }
        .card-preview small { display: block; font-size: 10px; opacity: .75; text-transform: uppercase; letter-spacing: .5px; }
        .card-preview span#pvName, .card-preview span#pvExp { font-size: 13.5px; font-weight: 600; text-transform: uppercase; }
        .secure-note { font-size: 12.5px; color: var(--ev-muted); margin: 16px 0 0; display: flex; gap: 6px; align-items: flex-start; }
        .secure-note i { color: var(--ev-success); }

        /* ===== Overlay proses ===== */
        .pay-overlay {
            position: fixed; inset: 0; z-index: 2000;
            background: rgba(43, 33, 64, .45); backdrop-filter: blur(3px);
            display: none; align-items: center; justify-content: center; padding: 20px;
        }
        .pay-overlay.show { display: flex; }
        .pay-overlay-box { background: #fff; border-radius: 18px; padding: 28px 26px; max-width: 340px; width: 100%; text-align: center; }
        .pay-overlay-box .spinner-border { color: var(--ev-primary); width: 2.6rem; height: 2.6rem; }
        .pay-overlay-box h3 { font-size: 17px; font-weight: 800; margin: 16px 0 6px; }
        .pay-overlay-box p { font-size: 13.5px; color: var(--ev-muted); margin: 0; }
    </style>
</head>
<body>

<%@ include file="/WEB-INF/jspf/navbar.jspf" %>

<main class="ev-page ev-page-narrow">
    <a href="<%= request.getContextPath() %>/my-tickets" class="ev-breadcrumb"><i class="bi bi-arrow-left"></i> Ke Tiket Saya</a>

    <ol class="ev-steps">
        <li class="ev-step done"><span class="num"><i class="bi bi-check-lg"></i></span><span class="label">Pilih Tiket</span></li>
        <li class="ev-step-line done"></li>
        <li class="ev-step current"><span class="num">2</span><span class="label">Pembayaran</span></li>
        <li class="ev-step-line"></li>
        <li class="ev-step"><span class="num">3</span><span class="label">E-Ticket</span></li>
    </ol>

    <div class="d-flex align-items-end justify-content-between flex-wrap gap-2 ev-page-head">
        <div>
            <h1 class="ev-page-title">Selesaikan Pembayaran</h1>
            <p class="ev-page-sub">Order #<%= booking.id %> &bull; <%= esc(booking.eventTitle) %></p>
        </div>
    </div>

    <% if (error != null) { %>
    <div class="ev-alert ev-alert-danger"><i class="bi bi-exclamation-triangle"></i> <%= esc(error) %></div>
    <% } %>

    <!-- Status & Total -->
    <div class="card-section">
        <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
            <span class="status-pill">
                <i class="bi bi-clock-history"></i> Menunggu Pembayaran
            </span>
            <span class="timer-pill" id="countdown-badge">
                <i class="bi bi-hourglass-split"></i> <span id="countdown-timer">15:00</span>
            </span>
        </div>

        <p class="text-muted small mb-1">Total Tagihan (<%= methodLabel %>)</p>
        <div class="amount-highlight mb-2"><%= fmtRp(booking.totalPrice) %></div>
        <p class="text-muted small mb-0"><%= guideText %></p>
    </div>

    <% if (isWallet) { %>
    <!-- ===== E-Wallet: pilih aplikasi + nomor HP ===== -->
    <div class="card-section">
        <h2 class="fs-5 fw-bold mb-3"><i class="bi bi-wallet2 me-2"></i>Pilih E-Wallet</h2>
        <div class="wallet-grid" role="radiogroup" aria-label="Pilih e-wallet">
            <%  String[][] wallets = {
                    {"gopay",     "GoPay"},
                    {"ovo",       "OVO"},
                    {"dana",      "DANA"},
                    {"shopeepay", "ShopeePay"},
                    {"linkaja",   "LinkAja"}
                };
                for (String[] w : wallets) { %>
            <label class="wallet-opt">
                <input type="radio" name="wallet" value="<%= w[0] %>" data-name="<%= w[1] %>">
                <span class="wallet-logo"><img src="images/payment/<%= w[0] %>.svg" alt="Logo <%= w[1] %>"></span>
                <span class="wallet-name"><%= w[1] %></span>
                <i class="bi bi-check-circle-fill wallet-check"></i>
            </label>
            <% } %>
        </div>

        <div class="wallet-detail" id="walletDetail" hidden>
            <label class="form-label small fw-semibold" for="walletPhone">Nomor HP terdaftar di <span class="js-wallet-name">e-wallet</span></label>
            <div class="input-group pay-input-group">
                <span class="input-group-text"><i class="bi bi-phone"></i></span>
                <input type="tel" id="walletPhone" class="form-control" inputmode="numeric" maxlength="15"
                       placeholder="08xxxxxxxxxx" value="<%= esc(userPhone) %>" autocomplete="off">
            </div>
            <div class="field-error" id="walletPhoneErr"></div>

            <div class="wallet-steps">
                <p class="fw-semibold small mb-2">Cara bayar:</p>
                <ol class="small text-muted mb-0">
                    <li>Klik <strong>Bayar dengan <span class="js-wallet-name">e-wallet</span></strong> di bawah.</li>
                    <li>Notifikasi pembayaran dikirim ke aplikasi <span class="js-wallet-name">e-wallet</span> di nomor HP kamu.</li>
                    <li>Buka aplikasinya, periksa nominal <strong><%= fmtRp(booking.totalPrice) %></strong>, lalu konfirmasi dengan PIN.</li>
                </ol>
            </div>

            <label class="small fw-semibold text-muted d-block mt-3 mb-2"><%= codeLabel %></label>
            <div class="pay-code-box">
                <span class="pay-code-value" id="paymentCodeText"><%= esc(payCode) %></span>
                <button type="button" class="btn-copy-code" id="btnCopyCode" onclick="copyPaymentCode()">
                    <i class="bi bi-clipboard me-1"></i> Salin Kode
                </button>
            </div>
        </div>
    </div>

    <% } else if (isCard) { %>
    <!-- ===== Kartu debit / kredit ===== -->
    <div class="card-section">
        <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
            <h2 class="fs-5 fw-bold mb-0"><i class="bi bi-credit-card me-2"></i>Data Kartu</h2>
            <div class="brand-row" id="brandRow" aria-label="Kartu yang diterima">
                <% for (String b : new String[]{"visa", "mastercard", "jcb", "amex", "gpn"}) { %>
                <img src="images/payment/<%= b %>.svg" alt="<%= b %>" data-brand="<%= b %>">
                <% } %>
            </div>
        </div>

        <div class="card-preview" id="cardPreview">
            <div class="d-flex justify-content-between align-items-start">
                <i class="bi bi-cpu card-chip"></i>
                <span class="card-brand" id="cardBrand" hidden><img id="cardBrandImg" src="" alt=""></span>
            </div>
            <div class="card-number" id="pvNumber">&bull;&bull;&bull;&bull; &bull;&bull;&bull;&bull; &bull;&bull;&bull;&bull; &bull;&bull;&bull;&bull;</div>
            <div class="d-flex justify-content-between">
                <div><small>Nama</small><span id="pvName">NAMA DI KARTU</span></div>
                <div class="text-end"><small>Berlaku</small><span id="pvExp">MM/YY</span></div>
            </div>
        </div>

        <%-- Input kartu sengaja TANPA atribut name: data kartu tidak pernah dikirim ke server. --%>
        <div class="row g-3">
            <div class="col-12">
                <label class="form-label small fw-semibold" for="ccNumber">Nomor Kartu</label>
                <div class="input-group pay-input-group">
                    <span class="input-group-text"><i class="bi bi-credit-card-2-front"></i></span>
                    <input type="text" id="ccNumber" class="form-control" inputmode="numeric" maxlength="23"
                           placeholder="1234 5678 9012 3456" autocomplete="off">
                    <span class="input-group-text cc-brand-slot"><img id="ccBrandImg" src="" alt="" hidden></span>
                </div>
                <div class="field-error" id="ccNumberErr"></div>
            </div>
            <div class="col-12">
                <label class="form-label small fw-semibold" for="ccName">Nama di Kartu</label>
                <input type="text" id="ccName" class="form-control" maxlength="40" placeholder="Sesuai yang tertera di kartu" autocomplete="off">
                <div class="field-error" id="ccNameErr"></div>
            </div>
            <div class="col-6">
                <label class="form-label small fw-semibold" for="ccExp">Masa Berlaku</label>
                <input type="text" id="ccExp" class="form-control" inputmode="numeric" maxlength="5" placeholder="MM/YY" autocomplete="off">
                <div class="field-error" id="ccExpErr"></div>
            </div>
            <div class="col-6">
                <label class="form-label small fw-semibold" for="ccCvv">CVV <i class="bi bi-question-circle text-muted" title="3 digit di belakang kartu (4 digit di depan untuk American Express)"></i></label>
                <input type="password" id="ccCvv" class="form-control" inputmode="numeric" maxlength="4" placeholder="&bull;&bull;&bull;" autocomplete="off">
                <div class="field-error" id="ccCvvErr"></div>
            </div>
        </div>

        <p class="secure-note"><i class="bi bi-shield-lock"></i> Mode simulasi: data kartu hanya dicek di browser, tidak dikirim maupun disimpan di server.</p>
    </div>

    <% } else { %>
    <!-- QR Code (khusus QRIS) & Kode Pembayaran -->
    <div class="card-section">
        <% if (isQris) { %>
        <h2 class="fs-5 fw-bold mb-3"><i class="bi bi-qr-code-scan me-2"></i>QR Pembayaran (QRIS)</h2>

        <div class="qr-pay-box mb-3">
            <div class="qr-pay-inner">
                <div id="paymentQrContainer" class="d-flex justify-content-center align-items-center"></div>
            </div>
            <p class="small text-muted mb-2">Scan QR Code di atas untuk membayar secara instan</p>
            <button type="button" class="btn-copy-code" onclick="downloadPaymentQR()">
                <i class="bi bi-download me-1"></i> Simpan QR Pembayaran
            </button>
        </div>
        <% } else { %>
        <h2 class="fs-5 fw-bold mb-3"><i class="bi bi-receipt me-2"></i>Kode Pembayaran</h2>
        <% } %>

        <label class="small fw-semibold text-muted d-block mb-2"><%= codeLabel %></label>
        <div class="pay-code-box">
            <span class="pay-code-value" id="paymentCodeText"><%= esc(payCode) %></span>
            <button type="button" class="btn-copy-code" id="btnCopyCode" onclick="copyPaymentCode()">
                <i class="bi bi-clipboard me-1"></i> Salin Kode
            </button>
        </div>
    </div>
    <% } %>

    <!-- Ringkasan Pesanan -->
    <div class="card-section">
        <h2 class="fs-6 fw-bold mb-3">Ringkasan Pesanan</h2>
        <div class="d-flex justify-content-between py-2 border-bottom">
            <span class="text-muted">Event</span>
            <strong class="text-end"><%= esc(booking.eventTitle) %></strong>
        </div>
        <div class="d-flex justify-content-between py-2 border-bottom">
            <span class="text-muted">Tanggal &amp; Waktu</span>
            <span class="text-end"><%= fmtDate(booking.eventDate) %> &bull; <%= esc(booking.eventTime) %> WIB</span>
        </div>
        <div class="d-flex justify-content-between py-2 border-bottom">
            <span class="text-muted">Lokasi</span>
            <span class="text-end"><%= esc(booking.eventLocation) %></span>
        </div>
        <div class="d-flex justify-content-between py-2 border-bottom">
            <span class="text-muted">Jenis Tiket</span>
            <span class="text-end"><%= esc(booking.typeName) %> (&times;<%= booking.quantity %>)</span>
        </div>
        <div class="d-flex justify-content-between pt-2">
            <span class="text-muted">Metode</span>
            <span class="fw-semibold"><%= methodLabel %><span id="sumMethodExtra"></span></span>
        </div>
    </div>

    <!-- Action Buttons -->
    <div class="card-section">
        <form action="<%= request.getContextPath() %>/payment" method="post" class="mb-2" id="confirmForm">
            <input type="hidden" name="bookingId" value="<%= booking.id %>">
            <input type="hidden" name="action" value="confirm">
            <% if (isWallet) { %>
            <button type="submit" class="btn-pay" id="btnPay" disabled>
                <i class="bi bi-wallet2 me-2"></i> <span id="btnPayText">Pilih e-wallet dulu</span>
            </button>
            <% } else if (isCard) { %>
            <button type="submit" class="btn-pay" id="btnPay">
                <i class="bi bi-lock-fill me-2"></i> Bayar <%= fmtRp(booking.totalPrice) %>
            </button>
            <% } else { %>
            <button type="submit" class="btn-pay">
                <i class="bi bi-check2-circle me-2"></i> Saya Sudah Bayar
            </button>
            <% } %>
        </form>

        <form action="<%= request.getContextPath() %>/payment" method="post"
              onsubmit="return confirm('Batalkan pesanan ini? Kuota tiket akan dikembalikan.');">
            <input type="hidden" name="bookingId" value="<%= booking.id %>">
            <input type="hidden" name="action" value="cancel">
            <button type="submit" class="btn-cancel-pay">
                <i class="bi bi-x-circle me-1"></i> Batalkan Pesanan
            </button>
        </form>
    </div>

</main>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/qrcodejs/1.0.0/qrcode.min.js"></script>
<script>
    var paymentPayload = "<%= qrPayload.replace("\\", "\\\\").replace("\"", "\\\"") %>";
    var paymentCode = "<%= payCode.replace("\\", "\\\\").replace("\"", "\\\"") %>";

    (function renderPaymentQR() {
        var container = document.getElementById("paymentQrContainer");
        if (!container) return;
        container.innerHTML = "";
        if (typeof QRCode !== "undefined") {
            new QRCode(container, {
                text: paymentPayload,
                width: 184,
                height: 184,
                colorDark: "#1e293b",
                colorLight: "#ffffff",
                correctLevel: QRCode.CorrectLevel.M
            });
        } else {
            var img = document.createElement("img");
            img.src = "https://api.qrserver.com/v1/create-qr-code/?size=184x184&data=" + encodeURIComponent(paymentPayload);
            img.alt = "QR Pembayaran " + paymentCode;
            img.style.width = "184px";
            img.style.height = "184px";
            container.appendChild(img);
        }
    })();

    function copyPaymentCode() {
        var btn = document.getElementById("btnCopyCode");
        if (navigator.clipboard && navigator.clipboard.writeText) {
            navigator.clipboard.writeText(paymentCode).then(function () {
                btn.innerHTML = '<i class="bi bi-check2 me-1"></i> Tersalin!';
                setTimeout(function () {
                    btn.innerHTML = '<i class="bi bi-clipboard me-1"></i> Salin Kode';
                }, 1800);
            });
        } else {
            var temp = document.createElement("input");
            temp.value = paymentCode;
            document.body.appendChild(temp);
            temp.select();
            document.execCommand("copy");
            document.body.removeChild(temp);
            btn.innerHTML = '<i class="bi bi-check2 me-1"></i> Tersalin!';
            setTimeout(function () {
                btn.innerHTML = '<i class="bi bi-clipboard me-1"></i> Salin Kode';
            }, 1800);
        }
    }

    function downloadPaymentQR() {
        var container = document.getElementById("paymentQrContainer");
        var canvas = container.querySelector("canvas");
        var img = container.querySelector("img");
        var dataUrl = canvas ? canvas.toDataURL("image/png") : (img ? img.src : "");
        if (!dataUrl) return;
        var a = document.createElement("a");
        a.href = dataUrl;
        a.download = "Pembayaran-" + paymentCode + ".png";
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
    }

    // Countdown 15 menit
    (function startTimer() {
        var remaining = 15 * 60;
        var el = document.getElementById("countdown-timer");
        if (!el) return;
        setInterval(function () {
            if (remaining <= 0) {
                el.textContent = "00:00";
                return;
            }
            remaining--;
            var m = Math.floor(remaining / 60);
            var s = remaining % 60;
            el.textContent = (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s;
        }, 1000);
    })();
</script>

<% if (isWallet || isCard) { %>
<!-- Overlay "sedang memproses" (simulasi) -->
<div class="pay-overlay" id="payOverlay" role="dialog" aria-live="polite">
    <div class="pay-overlay-box">
        <div class="spinner-border" role="status"></div>
        <h3 id="overlayTitle">Memproses pembayaran...</h3>
        <p id="overlayText">Mohon jangan menutup halaman ini.</p>
    </div>
</div>
<script>
    function showOverlay(title, text) {
        document.getElementById('overlayTitle').textContent = title;
        document.getElementById('overlayText').textContent = text;
        document.getElementById('payOverlay').classList.add('show');
    }
    function setErr(input, errId, msg) {
        document.getElementById(errId).textContent = msg || '';
        input.classList.toggle('is-bad', !!msg);
        return !msg;
    }
</script>
<% } %>

<% if (isWallet) { %>
<script>
(function () {
    var radios  = document.querySelectorAll('input[name="wallet"]');
    var detail  = document.getElementById('walletDetail');
    var phone   = document.getElementById('walletPhone');
    var btn     = document.getElementById('btnPay');
    var btnText = document.getElementById('btnPayText');
    var form    = document.getElementById('confirmForm');
    var chosen  = null;

    radios.forEach(function (r) {
        r.addEventListener('change', function () {
            chosen = r.dataset.name;
            detail.hidden = false;
            document.querySelectorAll('.js-wallet-name').forEach(function (el) { el.textContent = chosen; });
            document.getElementById('sumMethodExtra').textContent = ' – ' + chosen;
            btnText.textContent = 'Bayar dengan ' + chosen;
            btn.disabled = false;
            phone.focus();
        });
    });

    phone.addEventListener('input', function () {
        phone.value = phone.value.replace(/[^\d]/g, '');
        setErr(phone, 'walletPhoneErr', '');
    });

    form.addEventListener('submit', function (e) {
        e.preventDefault();
        if (!chosen) return;
        var p = phone.value.replace(/[^\d]/g, '');
        if (!/^08\d{8,11}$/.test(p)) {
            setErr(phone, 'walletPhoneErr', 'Masukkan nomor HP yang valid, diawali 08 (10–13 digit).');
            phone.focus();
            return;
        }
        var masked = p.slice(0, 4) + '****' + p.slice(-3);
        showOverlay('Menunggu konfirmasi ' + chosen,
                    'Notifikasi pembayaran dikirim ke ' + chosen + ' (' + masked + '). Konfirmasi di aplikasi kamu...');
        setTimeout(function () { form.submit(); }, 2500);
    });
})();
</script>
<% } %>

<% if (isCard) { %>
<script>
(function () {
    var num  = document.getElementById('ccNumber');
    var name = document.getElementById('ccName');
    var exp  = document.getElementById('ccExp');
    var cvv  = document.getElementById('ccCvv');
    var form = document.getElementById('confirmForm');
    var pv   = document.getElementById('cardPreview');
    var BRAND_LABEL = { visa: 'VISA', mastercard: 'Mastercard', jcb: 'JCB', amex: 'AMEX', gpn: 'GPN' };

    function digits(v) { return v.replace(/\D/g, ''); }

    // Tampilkan logo jenis kartu sesuai nomor yang diketik
    function showBrand(b) {
        var src = b ? 'images/payment/' + b + '.svg' : '';
        var badge = document.getElementById('cardBrand');
        var img = document.getElementById('cardBrandImg');
        var slot = document.getElementById('ccBrandImg');
        badge.hidden = !b; img.src = src; img.alt = BRAND_LABEL[b] || '';
        slot.hidden = !b; slot.src = src; slot.alt = BRAND_LABEL[b] || '';
        var row = document.getElementById('brandRow');
        row.classList.toggle('has-brand', !!b);
        row.querySelectorAll('img').forEach(function (i) { i.classList.toggle('on', i.dataset.brand === b); });
    }

    function brandOf(d) {
        if (/^4/.test(d)) return 'visa';
        if (/^(5[1-5]|2(2[2-9]|[3-6]\d|7[01]|720))/.test(d)) return 'mastercard';
        if (/^35(2[89]|[3-8])/.test(d)) return 'jcb';
        if (/^3[47]/.test(d)) return 'amex';
        if (/^(60|9)/.test(d)) return 'gpn';
        return '';
    }

    // Algoritma Luhn: cek digit nomor kartu
    function luhn(d) {
        var sum = 0, alt = false;
        for (var i = d.length - 1; i >= 0; i--) {
            var n = parseInt(d.charAt(i), 10);
            if (alt) { n *= 2; if (n > 9) n -= 9; }
            sum += n; alt = !alt;
        }
        return sum % 10 === 0;
    }

    num.addEventListener('input', function () {
        var d = digits(num.value).slice(0, 19);
        var b = brandOf(d);
        num.value = b === 'amex'
            ? d.replace(/^(\d{0,4})(\d{0,6})(\d{0,5}).*/, function (m, a, b2, c) { return [a, b2, c].filter(Boolean).join(' '); })
            : d.replace(/(\d{4})(?=\d)/g, '$1 ');
        pv.className = 'card-preview' + (b ? ' ' + b : '');
        showBrand(b);
        cvv.maxLength = b === 'amex' ? 4 : 3;
        var shown = (d + '••••••••••••••••').slice(0, 16);
        document.getElementById('pvNumber').textContent = shown.replace(/(.{4})(?=.)/g, '$1 ');
        setErr(num, 'ccNumberErr', '');
    });

    name.addEventListener('input', function () {
        name.value = name.value.replace(/[^a-zA-Z .'-]/g, '');
        document.getElementById('pvName').textContent = name.value.trim() || 'NAMA DI KARTU';
        setErr(name, 'ccNameErr', '');
    });

    exp.addEventListener('input', function (e) {
        var d = digits(exp.value).slice(0, 4);
        if (d.length === 1 && d > '1') d = '0' + d;           // "4" -> "04"
        exp.value = d.length > 2 ? d.slice(0, 2) + '/' + d.slice(2) : d;
        if (d.length === 2 && e.inputType !== 'deleteContentBackward') exp.value = d + '/';
        document.getElementById('pvExp').textContent = exp.value || 'MM/YY';
        setErr(exp, 'ccExpErr', '');
    });

    cvv.addEventListener('input', function () {
        cvv.value = digits(cvv.value).slice(0, cvv.maxLength);
        setErr(cvv, 'ccCvvErr', '');
    });

    form.addEventListener('submit', function (e) {
        e.preventDefault();
        var d = digits(num.value), b = brandOf(d), ok = true;

        if (d.length < 13 || !luhn(d))       ok = setErr(num, 'ccNumberErr', 'Nomor kartu tidak valid.') && ok;
        else if (!b)                          ok = setErr(num, 'ccNumberErr', 'Jenis kartu tidak didukung (Visa, Mastercard, JCB, AMEX, GPN).') && ok;

        if (name.value.trim().length < 3)     ok = setErr(name, 'ccNameErr', 'Isi nama sesuai yang tertera di kartu.') && ok;

        var m = /^(\d{2})\/(\d{2})$/.exec(exp.value);
        if (!m || +m[1] < 1 || +m[1] > 12) {
            ok = setErr(exp, 'ccExpErr', 'Format MM/YY.') && ok;
        } else {
            var now = new Date(), y = 2000 + +m[2], mo = +m[1];
            if (y < now.getFullYear() || (y === now.getFullYear() && mo < now.getMonth() + 1))
                ok = setErr(exp, 'ccExpErr', 'Kartu sudah kedaluwarsa.') && ok;
        }

        var needCvv = b === 'amex' ? 4 : 3;
        if (digits(cvv.value).length !== needCvv) ok = setErr(cvv, 'ccCvvErr', 'CVV harus ' + needCvv + ' digit.') && ok;

        if (!ok) { var bad = document.querySelector('.is-bad'); if (bad) bad.focus(); return; }

        document.getElementById('sumMethodExtra').textContent = ' – ' + (BRAND_LABEL[b] || 'Kartu') + ' •••• ' + d.slice(-4);
        // Bersihkan data kartu dari halaman sebelum melanjutkan
        num.value = ''; cvv.value = ''; exp.value = ''; name.value = '';
        showOverlay('Memverifikasi kartu...', 'Menghubungi bank penerbit ' + (BRAND_LABEL[b] || '') + ' •••• ' + d.slice(-4) + '.');
        setTimeout(function () { form.submit(); }, 2200);
    });
})();
</script>
<% } %>
</body>
</html>
