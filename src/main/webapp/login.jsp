<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>FATCA &amp; CRS 종합관리 시스템 - 로그인 (CRS2.0)</title>
    <style>
        :root {
            --primary-color: #0F2C59;
            --accent-color: #3172B7;
            --bg-gradient: linear-gradient(135deg, #0F2C59 0%, #1E3A8A 50%, #0284C7 100%);
            --card-bg: rgba(255, 255, 255, 0.96);
            --text-dark: #1E293B;
            --text-muted: #64748B;
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
            font-family: 'Pretendard', 'Malgun Gothic', '맑은 고딕', sans-serif;
        }

        body {
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 24px 16px;
            background: var(--bg-gradient);
            color: var(--text-dark);
        }

        .login-page {
            width: 100%;
            max-width: 440px;
        }

        .login-card {
            width: 100%;
            background: var(--card-bg);
            padding: 45px 40px;
            border-radius: 16px;
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.25);
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.2);
            text-align: center;
            animation: fadeIn 0.6s ease-out;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .logo-area {
            margin-bottom: 25px;
        }

        .logo-area h1 {
            font-size: 22px;
            font-weight: 800;
            color: var(--primary-color);
            letter-spacing: -0.5px;
            margin-bottom: 6px;
        }

        .logo-area p {
            font-size: 13px;
            color: var(--text-muted);
            font-weight: 500;
        }

        .badge-tag {
            display: inline-block;
            background-color: #E0F2FE;
            color: #0369A1;
            font-size: 11px;
            font-weight: bold;
            padding: 3px 10px;
            border-radius: 12px;
            margin-bottom: 12px;
        }

        .form-group {
            margin-bottom: 18px;
            text-align: left;
        }

        .form-group label {
            display: block;
            font-size: 12px;
            font-weight: 700;
            color: #334155;
            margin-bottom: 6px;
        }

        .input-box {
            width: 100%;
            height: 46px;
            padding: 0 14px;
            border: 1.5px solid #CBD5E1;
            border-radius: 8px;
            font-size: 14px;
            outline: none;
            transition: all 0.2s;
            background: #FFFFFF;
        }

        .input-box:focus {
            border-color: var(--accent-color);
            box-shadow: 0 0 0 3px rgba(49, 114, 183, 0.15);
        }

        .btn-login {
            width: 100%;
            height: 48px;
            background-color: var(--primary-color);
            color: #FFFFFF;
            font-size: 15px;
            font-weight: bold;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            transition: background 0.2s, transform 0.1s;
            margin-top: 10px;
            box-shadow: 0 4px 12px rgba(15, 44, 89, 0.3);
        }

        .btn-login:hover {
            background-color: #1E3A8A;
        }

        .btn-login:focus-visible {
            outline: 3px solid #60A5FA;
            outline-offset: 3px;
        }

        .btn-login:active {
            transform: scale(0.99);
        }

        .login-desc {
            margin-top: 25px;
            padding: 12px 15px;
            border-top: 1px solid #E2E8F0;
            border-radius: 8px;
            background-color: #F8FAFC;
            font-size: 12px;
            color: #64748B;
            line-height: 1.6;
            text-align: left;
        }

        .login-desc ul {
            list-style: none;
        }

        .login-desc li {
            position: relative;
            padding-left: 14px;
        }

        .login-desc li::before {
            content: "•";
            position: absolute;
            left: 0;
            color: var(--accent-color);
            font-weight: bold;
        }

        .login-error {
            margin-bottom: 18px;
            padding: 10px 12px;
            border: 1px solid #FECACA;
            border-radius: 8px;
            background: #FEF2F2;
            color: #B91C1C;
            font-size: 13px;
            text-align: left;
        }

        .copyright {
            margin-top: 20px;
            font-size: 11px;
            color: rgba(255, 255, 255, 0.7);
            text-align: center;
        }

        @media (max-width: 480px) {
            .login-card {
                padding: 36px 24px;
            }
        }
    </style>
    <script src="https://unpkg.com/react@18.3.1/umd/react.production.min.js" crossorigin></script>
    <script src="https://unpkg.com/react-dom@18.3.1/umd/react-dom.production.min.js" crossorigin></script>
    <script src="https://unpkg.com/@babel/standalone@7.26.10/babel.min.js" crossorigin></script>
</head>
<body>
<div
    id="root"
    data-login-action="<c:out value='${pageContext.request.contextPath}'/>/login.do"
    data-login-message="<c:out value='${message}'/>"
></div>
<script type="text/babel">
    const { useState } = React;
    const rootElement = document.getElementById('root');

    function LoginPage() {
        const [empNo, setEmpNo] = useState('');
        const [loginPwd, setLoginPwd] = useState('');
        const message = rootElement.dataset.loginMessage;

        return (
            <main className="login-page">
                <section className="login-card" aria-labelledby="login-title">
                    <div className="badge-tag">전자정부 프레임워크 기반 | CRS2.0</div>
                    <header className="logo-area">
                        <h1 id="login-title">FATCA &amp; CRS 종합관리 시스템</h1>
                        <p>금융정보 자동교환 본점/영업점 관리자 로그인</p>
                    </header>

                    {message && <p className="login-error" role="alert">{message}</p>}

                    <form action={rootElement.dataset.loginAction} method="post">
                        <div className="form-group">
                            <label htmlFor="empNo">사원번호 (아이디)</label>
                            <input
                                type="text"
                                name="empNo"
                                id="empNo"
                                className="input-box"
                                value={empNo}
                                onChange={(event) => setEmpNo(event.target.value)}
                                placeholder="사원번호를 입력하세요"
                                autoComplete="username"
                                required
                            />
                        </div>

                        <div className="form-group">
                            <label htmlFor="loginPwd">비밀번호</label>
                            <input
                                type="password"
                                name="loginPwd"
                                id="loginPwd"
                                className="input-box"
                                value={loginPwd}
                                onChange={(event) => setLoginPwd(event.target.value)}
                                placeholder="비밀번호를 입력하세요"
                                autoComplete="current-password"
                                required
                            />
                        </div>

                        <button type="submit" className="btn-login">시스템 로그인 (Sign In)</button>
                    </form>

                    <aside className="login-desc">
                        <ul>
                            <li>아이디: 부여된 사원번호 (예: 0402603)</li>
                            <li>최초 로그인시 비밀번호 변경 안내가 표시됩니다.</li>
                            <li>비밀번호 5회 연속 오류시 계정이 잠금 처리됩니다.</li>
                        </ul>
                    </aside>
                </section>

                <footer className="copyright">
                    Copyright(C) HMC INVESTMENT SECURITIES Co.,Ltd. All Rights Reserved.
                </footer>
            </main>
        );
    }

    ReactDOM.createRoot(rootElement).render(<LoginPage />);
</script>
</body>
</html>
