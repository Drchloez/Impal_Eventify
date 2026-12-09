<%@ page contentType="text/html; charset=UTF-8" isErrorPage="true" %>
<%
    String ctx = request.getContextPath();
    Object role = session == null ? null : session.getAttribute("userRole");
    String homeUrl, homeLabel;
    if ("admin".equals(role))      { homeUrl = ctx + "/admin/events"; homeLabel = "Kembali ke Kelola Event"; }
    else if (role != null)         { homeUrl = ctx + "/events";       homeLabel = "Kembali ke Jelajahi Event"; }
    else                           { homeUrl = ctx + "/login.jsp";    homeLabel = "Ke Halaman Login"; }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Server Error - Eventify</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/theme.css?v=6">
    <style>
        body { min-height: 100vh; display: flex; align-items: center; justify-content: center; padding: 24px; }
        .err-card { max-width: 440px; width: 100%; text-align: center; padding: 40px 32px; }
        .err-logo { height: 46px; margin-bottom: 24px; }
        .err-code { font-size: 84px; font-weight: 800; line-height: 1; color: var(--ev-primary); letter-spacing: -2px; }
        .err-card h1 { font-size: 22px; font-weight: 800; margin: 14px 0 8px; color: var(--ev-ink); }
        .err-card p { color: var(--ev-muted); margin-bottom: 24px; }
        .err-actions { display: flex; gap: 10px; justify-content: center; flex-wrap: wrap; }
    </style>
</head>
<body>
<div class="ev-card err-card">
    <img src="<%= ctx %>/images/logoclear_cropped.png" alt="Eventify" class="err-logo">
    <div class="err-code">500</div>
    <h1>Terjadi Kesalahan Server</h1>
    <p>Maaf, ada kesalahan di server kami. Silakan coba lagi beberapa saat lagi.</p>
    <div class="err-actions">
        <a href="javascript:history.back()" class="ev-btn ev-btn-light"><i class="bi bi-arrow-left"></i> Kembali</a>
        <a href="<%= homeUrl %>" class="ev-btn ev-btn-primary"><i class="bi bi-house"></i> <%= homeLabel %></a>
    </div>
</div>
</body>
</html>
