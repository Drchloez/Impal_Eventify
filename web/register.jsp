<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%
    String error = (String) request.getAttribute("error");
    String oldName  = request.getAttribute("oldName")  != null ? (String) request.getAttribute("oldName")  : "";
    String oldEmail = request.getAttribute("oldEmail") != null ? (String) request.getAttribute("oldEmail") : "";
    String oldPhone = request.getAttribute("oldPhone") != null ? (String) request.getAttribute("oldPhone") : "";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign Up - Eventify</title>
    <link rel="stylesheet" href="css/style.css?v=8">
    <style>
        .container {
            width: 820px !important;
            max-width: 94% !important;
            background: #ffffff !important;
            border-radius: 32px !important;
            padding: 42px 55px 38px 55px !important;
            box-shadow: 0 20px 50px rgba(255, 95, 162, 0.14), 0 4px 15px rgba(0, 0, 0, 0.02) !important;
            margin: auto !important;
            box-sizing: border-box !important;
            position: relative;
        }
        .form-wrapper {
            max-width: 660px;
            margin: 0 auto;
            width: 100%;
        }
        .top-logo {
            display: flex;
            align-items: center;
            margin-bottom: 12px;
        }
        .small-logo {
            width: 200px;
            height: auto;
            display: block;
        }
        .password-wrap {
            position: relative;
            width: 100%;
            display: flex;
            align-items: center;
        }
        .password-wrap input {
            padding-right: 56px !important;
        }
        .btn-toggle-pw {
            position: absolute;
            right: 18px;
            background: transparent;
            border: none;
            cursor: pointer;
            color: #94a3b8;
            padding: 6px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 50%;
            transition: color 0.2s ease, transform 0.1s ease;
            outline: none;
            z-index: 3;
        }
        .btn-toggle-pw:hover {
            color: #ff4785;
        }
        .btn-toggle-pw.active {
            color: #ff4785;
        }
        .pw-rules {
            list-style: none !important;
            list-style-type: none !important;
            display: flex !important;
            flex-direction: row !important;
            align-items: center !important;
            flex-wrap: nowrap !important;
            gap: 18px !important;
            margin: 8px 0 6px 18px !important;
            padding: 0 !important;
            font-size: 12px !important;
            color: #94a3b8 !important;
            white-space: nowrap !important;
        }
        .pw-rules li {
            list-style: none !important;
            list-style-type: none !important;
            display: inline-flex !important;
            align-items: center !important;
            gap: 5px !important;
            color: #94a3b8 !important;
            font-size: 12px !important;
            margin: 0 !important;
            padding: 0 !important;
            transition: color 0.15s ease !important;
        }
        .pw-rules li .icon {
            font-size: 14px !important;
            line-height: 1 !important;
            color: #94a3b8;
            display: inline-block !important;
        }
        .pw-rules li.ok,
        .pw-rules li.ok .icon,
        .pw-rules li.ok .label {
            color: #10b981 !important;
            font-weight: 600 !important;
        }
    </style>
</head>
<body>

<div class="container">
    <div class="top-logo">
        <img src="images/logo.png" class="small-logo" alt="Eventify">
    </div>

    <div class="form-wrapper">
        <h1 class="title">Sign up</h1>

        <% if (error != null) { %>
            <div style="color:#f43f5e; text-align:center; margin-bottom:12px; font-size:12px; font-weight:600;"><%= error.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;") %></div>
        <% } %>

        <%-- novalidate: pesan error ditangani validation.js (Regular Expression) --%>
        <form id="register-form" action="<%= request.getContextPath() %>/RegisterServlet" method="post" novalidate>
            <div class="form-group">
                <input type="text" id="name" name="name" placeholder="Full Name"
                       value="<%= oldName.replace("\"", "&quot;").replace("<", "&lt;") %>" autocomplete="name" maxlength="100">
                <div class="field-error" id="name-error"></div>
            </div>
            <div class="form-group">
                <input type="email" id="email" name="email" placeholder="Email Address"
                       value="<%= oldEmail.replace("\"", "&quot;").replace("<", "&lt;") %>" autocomplete="email" maxlength="100">
                <div class="field-error" id="email-error"></div>
            </div>
            <div class="form-group">
                <input type="tel" id="phone" name="phone" placeholder="Phone Number (opsional)"
                       value="<%= oldPhone.replace("\"", "&quot;").replace("<", "&lt;") %>" autocomplete="tel" maxlength="20">
                <div class="field-error" id="phone-error"></div>
            </div>
            <div class="form-group">
                <div class="password-wrap">
                    <input type="password" id="password" name="password" placeholder="Password" autocomplete="new-password" maxlength="64">
                    <button type="button" class="btn-toggle-pw" onclick="togglePasswordVisibility('password', this)" aria-label="Lihat password">
                        <svg class="eye-open" viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                            <circle cx="12" cy="12" r="3"></circle>
                        </svg>
                        <svg class="eye-closed" style="display:none;" viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"></path>
                            <line x1="1" y1="1" x2="23" y2="23"></line>
                        </svg>
                    </button>
                </div>
                <div class="field-error" id="password-error"></div>
                <ul class="pw-rules" id="pw-rules">
                    <li id="rule-len"><span class="icon">×</span> <span class="label">Minimal 6 karakter</span></li>
                    <li id="rule-upper"><span class="icon">×</span> <span class="label">Huruf besar</span></li>
                </ul>
            </div>
            <div class="form-group">
                <div class="password-wrap">
                    <input type="password" id="confirmPassword" name="confirmPassword" placeholder="Confirm Password" autocomplete="new-password" maxlength="64">
                    <button type="button" class="btn-toggle-pw" onclick="togglePasswordVisibility('confirmPassword', this)" aria-label="Lihat konfirmasi password">
                        <svg class="eye-open" viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                            <circle cx="12" cy="12" r="3"></circle>
                        </svg>
                        <svg class="eye-closed" style="display:none;" viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"></path>
                            <line x1="1" y1="1" x2="23" y2="23"></line>
                        </svg>
                    </button>
                </div>
                <div class="field-error" id="confirmPassword-error"></div>
            </div>
            <button class="btn" type="submit">Create Account</button>
            <div class="form-success" id="form-success"></div>
        </form>
        <div class="link">
            <a href="<%= request.getContextPath() %>/login.jsp">or Log in</a>
        </div>
    </div>
</div>

<script src="js/validation.js"></script>
<script>
    function togglePasswordVisibility(inputId, btn) {
        var input = document.getElementById(inputId);
        if (!input) return;
        var eyeOpen = btn.querySelector(".eye-open");
        var eyeClosed = btn.querySelector(".eye-closed");

        if (input.type === "password") {
            input.type = "text";
            if (eyeOpen) eyeOpen.style.display = "none";
            if (eyeClosed) eyeClosed.style.display = "inline-block";
            btn.classList.add("active");
        } else {
            input.type = "password";
            if (eyeOpen) eyeOpen.style.display = "inline-block";
            if (eyeClosed) eyeClosed.style.display = "none";
            btn.classList.remove("active");
        }
    }

    if (typeof EventifyValidation === "undefined") {
        var s = document.createElement("script");
        s.src = "jss/validation.js";
        s.onload = function () {
            EventifyValidation.attachRegisterForm(document.getElementById("register-form"));
        };
        document.head.appendChild(s);
    } else {
        EventifyValidation.attachRegisterForm(document.getElementById("register-form"));
    }
</script>
</body>
</html>
