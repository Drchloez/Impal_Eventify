<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%
    String error = (String) request.getAttribute("error");
    String registered = request.getParameter("registered");
    String logout = request.getParameter("logout");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Eventify</title>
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
    </style>
</head>
<body>

    <div class="container">
        <div class="top-logo">
            <img src="images/logo.png" class="small-logo" alt="Eventify">
        </div>

        <div class="form-wrapper">
            <h1 class="title">Log in</h1>

            <% if (error != null) { %>
                <div style="color:#f43f5e; text-align:center; margin-bottom:12px; font-size:12px; font-weight:600;">
                    <%= error %>
                </div>
            <% } %>
            <% if ("1".equals(registered)) { %>
                <div style="color:#10b981; text-align:center; margin-bottom:12px; font-size:12px; font-weight:600;">
                    Akun berhasil dibuat! Silakan login.
                </div>
            <% } %>
            <% if ("1".equals(logout)) { %>
                <div style="color:#64748b; text-align:center; margin-bottom:12px; font-size:12px;">
                    Kamu berhasil logout.
                </div>
            <% } %>

            <form id="login-form" action="<%= request.getContextPath() %>/LoginServlet" method="post" novalidate>
                <div class="form-group">
                    <input type="email" id="email" name="email" placeholder="Email" required autocomplete="email">
                    <div class="field-error" id="email-error"></div>
                </div>
                <div class="form-group">
                    <div class="password-wrap">
                        <input type="password" id="password" name="password" placeholder="Password" required autocomplete="current-password">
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
                </div>
                <button class="btn" type="submit">Log in</button>
            </form>

            <div class="link">
                <a href="<%= request.getContextPath() %>/register.jsp">or Sign up</a>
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
                EventifyValidation.attachLoginForm(document.getElementById("login-form"));
            };
            document.head.appendChild(s);
        } else {
            EventifyValidation.attachLoginForm(document.getElementById("login-form"));
        }
    </script>
</body>
</html>
