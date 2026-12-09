<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Eventify - Event Management & Ticketing System</title>
    <link rel="stylesheet" href="css/style.css?v=8">
    <style>
        /* Penyesuaian khusus halaman awal: desain tetap, Enter di tengah, bayangan lebih halus */
        .container-landing {
            box-shadow:
                0 2px 6px rgba(255, 95, 162, 0.06),
                0 24px 60px rgba(255, 95, 162, 0.16) !important;
            border: 1px solid rgba(255, 95, 162, 0.08);
        }
        .landing {
            align-items: center;
        }
        .logo-img {
            margin: 10px auto 30px auto;
        }
        .enter-btn {
            margin: 0 auto;
            padding: 13px 56px;
            font-size: 15px;
            box-shadow: 0 6px 18px rgba(233, 75, 144, 0.30);
            transition: background 0.2s, transform 0.15s, box-shadow 0.2s;
        }
        .enter-btn:hover {
            box-shadow: 0 10px 24px rgba(233, 75, 144, 0.38);
        }
        .enter-btn:active {
            transform: translateY(0);
            box-shadow: 0 4px 12px rgba(233, 75, 144, 0.30);
        }
    </style>
</head>
<body>

<div class="container container-landing">
    <div class="landing">
        <img src="images/logo.png" class="logo-img" alt="Eventify">
        <a href="login.jsp" class="enter-btn">
            Enter
        </a>
    </div>
</div>

</body>
</html>
