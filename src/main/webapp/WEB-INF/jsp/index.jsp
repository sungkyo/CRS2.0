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
            padding: 32px 16px;
            background: radial-gradient(circle at top right, #e0ebff, transparent 42%), #f3f6fb;
        }
        main {
            width: min(94vw, 860px);
            padding: 56px 40px 48px;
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
        h1 { margin: 0; font-size: clamp(38px, 7vw, 58px); letter-spacing: -.04em; }
        p.sub { margin: 14px 0 0; color: #66758b; font-size: 15px; }

        .choices {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 18px;
            margin-top: 36px;
        }
        @media (max-width: 620px) {
            .choices { grid-template-columns: 1fr; }
        }
        .choice {
            display: flex;
            flex-direction: column;
            gap: 8px;
            padding: 26px 22px;
            text-align: left;
            text-decoration: none;
            color: inherit;
            border: 1px solid #dfe6f2;
            border-radius: 14px;
            background: #fbfcff;
            transition: transform .12s ease, box-shadow .12s ease, border-color .12s ease;
        }
        .choice:hover {
            transform: translateY(-2px);
            border-color: #9dbbf0;
            box-shadow: 0 12px 30px rgb(31 62 119 / 12%);
        }
        .choice .kind {
            font-size: 12px;
            font-weight: 700;
            letter-spacing: .08em;
            color: #315fba;
        }
        .choice .name {
            font-size: 22px;
            font-weight: 800;
            letter-spacing: -.02em;
            color: #1f3e77;
        }
        .choice .desc {
            font-size: 13px;
            color: #6b7a90;
            line-height: 1.55;
        }
        .choice .go {
            margin-top: 6px;
            font-size: 13px;
            font-weight: 700;
            color: #1f3e77;
        }
        .choice .go::after { content: "  →"; }

        .choice.react { border-left: 4px solid #1f3e77; }
        .choice.legacy { border-left: 4px solid #7b8ba6; }
        .choice.legacy .kind { color: #64748b; }
        .choice.legacy .name { color: #334155; }
        .choice.legacy .go { color: #334155; }

        footer {
            margin-top: 34px;
            font-size: 12px;
            color: #98a3b5;
        }
    </style>
</head>
<body>
    <main>
        <span class="label">E-GOVERNMENT PLATFORM</span>
        <h1>CRS2.0</h1>
        <p class="sub">로그인할 시스템을 선택하세요.</p>

        <div class="choices">
            <a class="choice react" href="/re_login.do">
                <span class="kind">NEW · REACT</span>
                <span class="name">CRS2.0</span>
                <span class="desc">React 기반 신규 화면<br>실사대상 통합조회 · 대시보드</span>
                <span class="go">React 로그인</span>
            </a>

            <a class="choice legacy" href="/login_page.do">
                <span class="kind">LEGACY · JSP</span>
                <span class="name">레거시</span>
                <span class="desc">기존 JSP 화면 그대로<br>전자정부 프레임워크 표준</span>
                <span class="go">레거시 로그인</span>
            </a>
        </div>

        <footer>FATCA &amp; CRS 통합관리 시스템</footer>
    </main>
</body>
</html>
