/**
 * @screen
 * 화면 : 공통 — 로그인 화면 (React)
 * 파일 : frontend/src/views/LoginView.jsx
 */

import React, { useState, useRef, useEffect } from 'react';
import axios from 'axios';
import {
  Shield,
  User,
  Lock,
  Eye,
  EyeOff,
  ArrowRight,
  CheckCircle2,
  AlertCircle,
} from 'lucide-react';
import '../styles/login.css';

/* 데모 계정 — 화면에서 클릭하면 자동 입력됩니다. */
const DEMO_ACCOUNTS = [
  { role: '관리자', empNo: 'admin', loginPwd: 'a1234' },
  { role: '담당자', empNo: '0402603', loginPwd: 'a1234' },
];

const HIGHLIGHTS = [
  '전자적 확인 · 신고서 자동 생성',
  '국가별 제출 현황 실시간 관리',
  '이력 · 증빙자료 일괄 보관',
];

export default function LoginView({ onLoginSuccess }) {
  const [empNo, setEmpNo] = useState('admin');
  const [loginPwd, setLoginPwd] = useState('a1234');
  const [loading, setLoading] = useState(false);
  const [errorMsg, setErrorMsg] = useState('');
  const [showPwd, setShowPwd] = useState(false);
  const [capsOn, setCapsOn] = useState(false);

  const empNoRef = useRef(null);

  useEffect(() => {
    empNoRef.current?.focus();
  }, []);

  /* 입력을 다시 시작하면 이전 오류 문구는 지웁니다. */
  useEffect(() => {
    if (errorMsg) setErrorMsg('');
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [empNo, loginPwd]);

  const handleCapsCheck = (e) => {
    try {
      setCapsOn(!!(e.getModifierState && e.getModifierState('CapsLock')));
    } catch (err) {
      /* 브라우저 미지원 시 무시 */
    }
  };

  const fillDemo = (account) => {
    setEmpNo(account.empNo);
    setLoginPwd(account.loginPwd);
    setErrorMsg('');
    empNoRef.current?.focus();
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (loading) return;

    const id = empNo.trim();
    if (!id || !loginPwd) {
      setErrorMsg('사번과 비밀번호를 모두 입력해 주세요.');
      return;
    }

    setLoading(true);
    setErrorMsg('');

    try {
      /* [CRS2.0] 서버 세션을 실제로 생성하는 인증 API */
      const res = await axios.post(
        '/re/api/login.do',
        { empNo: id, loginPwd },
        { validateStatus: () => true }
      );

      if (!res.data || res.data.success !== true) {
        setErrorMsg((res.data && res.data.message) || '사번 또는 비밀번호가 올바르지 않습니다.');
        return;
      }

      onLoginSuccess({
        empNo: res.data.empNo || id,
        empNm: res.data.empNm || id,
        authrCd: res.data.authrCd || 'USER',
      });
    } catch (err) {
      /* 인증 실패 시에는 절대 통과시키지 않는다. */
      setErrorMsg('로그인 서버와 통신할 수 없습니다. 잠시 후 다시 시도해 주세요.');
      return;
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="login-wrapper">
      <div className="login-box">
        {/* ---------- 브랜드 패널 ---------- */}
        <aside className="lg-brand">
          <div className="lg-brand-top">
            <div className="lg-logo">
              <Shield size={24} strokeWidth={2.2} />
            </div>
            <span className="lg-brand-mark">IONSOFT</span>
          </div>

          <div className="lg-brand-main">
            <h1 className="lg-title">
              <span className="lg-title-en">FATCA &amp; CRS</span>
              <span className="lg-title-ko">통합관리 시스템</span>
            </h1>
            <p className="lg-desc">
              해외금융계좌 신고업무를 한 곳에서.
              <br />
              ionsoft 통합 업무 시스템
            </p>
          </div>

          <ul className="lg-points">
            {HIGHLIGHTS.map((text) => (
              <li key={text}>
                <CheckCircle2 size={15} className="lg-point-ico" />
                <span>{text}</span>
              </li>
            ))}
          </ul>

          <div className="lg-brand-foot">© 2026 IONSOFT. ALL RIGHTS RESERVED.</div>
        </aside>

        {/* ---------- 로그인 폼 ---------- */}
        <section className="lg-panel">
          <header className="lg-head">
            <h2>로그인</h2>
            <p>사번과 비밀번호를 입력해 주세요.</p>
          </header>

          {errorMsg && (
            <div className="lg-alert" role="alert">
              <AlertCircle size={16} />
              <span>{errorMsg}</span>
            </div>
          )}

          <form onSubmit={handleSubmit} noValidate>
            <div className="lg-field">
              <label className="lg-label" htmlFor="lg-empno">
                사번 (아이디)
              </label>
              <div className="lg-input-wrap">
                <User className="lg-ico" size={17} />
                <input
                  id="lg-empno"
                  ref={empNoRef}
                  className="lg-input"
                  type="text"
                  value={empNo}
                  onChange={(e) => setEmpNo(e.target.value)}
                  placeholder="사번을 입력하세요"
                  autoComplete="username"
                  spellCheck={false}
                />
              </div>
            </div>

            <div className="lg-field">
              <label className="lg-label" htmlFor="lg-pwd">
                비밀번호
              </label>
              <div className="lg-input-wrap">
                <Lock className="lg-ico" size={17} />
                <input
                  id="lg-pwd"
                  className="lg-input lg-input-pwd"
                  type={showPwd ? 'text' : 'password'}
                  value={loginPwd}
                  onChange={(e) => setLoginPwd(e.target.value)}
                  onKeyUp={handleCapsCheck}
                  onKeyDown={handleCapsCheck}
                  placeholder="비밀번호를 입력하세요"
                  autoComplete="current-password"
                />
                <button
                  type="button"
                  className="lg-eye"
                  onClick={() => setShowPwd((v) => !v)}
                  aria-label={showPwd ? '비밀번호 숨기기' : '비밀번호 표시'}
                  title={showPwd ? '비밀번호 숨기기' : '비밀번호 표시'}
                >
                  {showPwd ? <EyeOff size={17} /> : <Eye size={17} />}
                </button>
              </div>
              {capsOn && <p className="lg-caps">Caps Lock 이 켜져 있습니다.</p>}
            </div>

            <button type="submit" className="lg-submit" disabled={loading}>
              {loading ? (
                <>
                  <span className="lg-spinner" aria-hidden="true" />
                  확인 중…
                </>
              ) : (
                <>
                  로그인
                  <ArrowRight size={17} />
                </>
              )}
            </button>
          </form>

          <div className="lg-demo">
            <div className="lg-demo-title">
              데모 계정 <span>클릭하면 자동 입력됩니다</span>
            </div>
            <div className="lg-demo-list">
              {DEMO_ACCOUNTS.map((account) => (
                <button
                  key={account.empNo}
                  type="button"
                  className="lg-demo-chip"
                  onClick={() => fillDemo(account)}
                >
                  <span className="lg-chip-role">{account.role}</span>
                  <span className="lg-chip-id">
                    {account.empNo} / {account.loginPwd}
                  </span>
                </button>
              ))}
            </div>
          </div>
        </section>
      </div>
    </div>
  );
}
