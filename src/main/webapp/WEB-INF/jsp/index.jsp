<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>CRS2.0</title>
    <style>
        :root {
            color-scheme: light;
            font-family: "Segoe UI", "Malgun Gothic", sans-serif;
            background: #f3f6fb;
            color: #172b4d;
        }
        * { box-sizing: border-box; }
        body {
            min-height: 100vh;
            margin: 0;
            display: grid;
            place-items: center;
            background: radial-gradient(circle at top right, #e0ebff, transparent 42%), #f3f6fb;
        }
        main {
            width: min(90vw, 680px);
            padding: 72px 32px;
            text-align: center;
            background: #fff;
            border: 1px solid #e5eaf2;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgb(23 43 77 / 9%);
        }
        .label {
            display: inline-block;
            margin-bottom: 18px;
            padding: 7px 12px;
            border-radius: 999px;
            background: #edf3ff;
            color: #315fba;
            font-size: 13px;
            font-weight: 700;
            letter-spacing: .08em;
        }
        h1 { margin: 0; font-size: clamp(42px, 8vw, 64px); letter-spacing: -.04em; }
        p { margin: 16px 0 0; color: #66758b; font-size: 16px; }
        .login-button {
            display: inline-block;
            margin-top: 32px;
            padding: 13px 32px;
            border-radius: 8px;
            background: #1f3e77;
            color: #fff;
            font-size: 16px;
            font-weight: 700;
            text-decoration: none;
        }
        .login-button:hover { background: #315fba; }
    </style>
</head>
<body>
    <main>
        <span class="label">E-GOVERNMENT PLATFORM</span>
        <h1>CRS2.0</h1>
        <p>전자정부 프레임워크 기반 서비스</p>
        <a class="login-button" href="/login_page.do">로그인</a>
    </main>
</body>
</html>
