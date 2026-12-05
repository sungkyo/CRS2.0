/**
 * @screen
 * 화면 : 공통 — 루트 애플리케이션 (라우팅/레이아웃)
 * 파일 : frontend/src/App.jsx
 */

import React, { useState, useEffect, useCallback } from 'react';
import axios from 'axios';
import Navbar from './components/Navbar';
import Sidebar from './components/Sidebar';
import HeaderBar from './components/HeaderBar';
import LoginView from './views/LoginView';
import DashboardView from './views/DashboardView';
import DuePsnrView from './views/DuePsnrView';
import DuePsnrEditView from './views/DuePsnrEditView';
import DueCropView from './views/DueCropView';
import DueCropEditView from './views/DueCropEditView';
import CommonCodeView from './views/CommonCodeView';
import CountryView from './views/CountryView';
import BaseConfigView from './views/BaseConfigView';
import ProductsView from './views/ProductsView';
import ExceptionView from './views/ExceptionView';
import ReportResultView from './views/ReportResultView';
import ExpCorpAddrView from './views/ExpCorpAddrView';
import MakeReportView from './views/MakeReportView';
import EngListView from './views/EngListView';
import AuditLogView from './views/AuditLogView';
import PerDataLogView from './views/PerDataLogView';
import UserMngView from './views/UserMngView';
import MenuMngView from './views/MenuMngView';
import MenuListView from './views/MenuListView';
import TargetPsnrView from './views/TargetPsnrView';
import TargetAllView from './views/TargetAllView';
import TargetCorpView from './views/TargetCorpView';
import TargetUserMngView from './views/TargetUserMngView';
import TargetBrchMngView from './views/TargetBrchMngView';
import TargetDcmMngView from './views/TargetDcmMngView';
import TargetOpnmMngView from './views/TargetOpnmMngView';
import TargetInspMngView from './views/TargetInspMngView';
import BatchLogView from './views/BatchLogView';

import {
  LayoutDashboard,
  UserCheck,
  Sliders,
  Users,
  FileCheck,
  FileSpreadsheet,
  BarChart3,
  Settings,
  FolderTree,
  Globe,
  CreditCard,
  Building2,
  FileText,
  ShieldCheck
} from 'lucide-react';

const getMenuIcon = (cd, name) => {
  if (cd === 'DASHBOARD' || name?.includes('대시보드')) return LayoutDashboard;
  if (cd?.startsWith('MENU_01') || name?.includes('실사') || name?.includes('개인')) return UserCheck;
  if (cd?.startsWith('MENU_02') || name?.includes('준비') || name?.includes('기본')) return Sliders;
  if (cd?.startsWith('MENU_03') || name?.includes('대상') || name?.includes('담당자')) return Users;
  if (cd?.startsWith('MENU_04') || name?.includes('결과')) return FileCheck;
  if (cd?.startsWith('MENU_05') || name?.includes('보고')) return FileSpreadsheet;
  if (cd?.startsWith('MENU_06') || name?.includes('현황')) return BarChart3;
  if (cd?.startsWith('MENU_07') || name?.includes('시스템')) return Settings;
  if (name?.includes('법인')) return Building2;
  if (name?.includes('국가')) return Globe;
  if (name?.includes('상품')) return CreditCard;
  if (name?.includes('코드')) return FolderTree;
  if (name?.includes('로그') || name?.includes('권한')) return ShieldCheck;
  return FileText;
};

export default function App() {
  // 로그인 상태: 서버 세션 기준 (하드코딩 금지)
  const [user, setUser] = useState(null);
  const [authChecked, setAuthChecked] = useState(false);
  const [activeGnb, setActiveGnb] = useState('DASHBOARD'); // 로그인 직후 랜딩: 통합 대시보드
  const [activeLnb, setActiveLnb] = useState('DASHBOARD');
  const [sidebarOpen, setSidebarOpen] = useState(false); // 대시보드 랜딩 시 LNB 미노출

  // 100% MariaDB Dynamic States
  const [gnbList, setGnbList] = useState([]);
  const [lnbMap, setLnbMap] = useState({});

  // 최초 진입 시 서버 세션으로 로그인 여부 확인
  useEffect(() => {
    checkSession();
  }, []);

  // 로그인 이후에만 메뉴(DB) 조회
  useEffect(() => {
    if (user) {
      fetchDbMenus();
    }
  }, [user]);

  const checkSession = async () => {
    try {
      const res = await axios.get('/re/api/session.do');
      if (res.data && res.data.login === true) {
        setUser({ empNo: res.data.empNo, empNm: res.data.empNm, authrCd: res.data.authrCd });
      } else {
        setUser(null);
      }
    } catch (e) {
      setUser(null);
    } finally {
      setAuthChecked(true);
    }
  };

  // 로그인 화면으로 되돌리는 공통 처리 (세션 만료 / 5분 무입력 공용)
  const handleExpired = useCallback(() => {
    setUser(null);
    setActiveGnb('DASHBOARD');
    setActiveLnb('DASHBOARD');
    setSidebarOpen(false);
  }, []);

  // 세션 만료 감지: API 가 401 또는 login:false 를 주거나, 탭 복귀/1분 주기 재확인에서 세션이 끊겼으면
  // 즉시 로그인 화면으로 되돌린다.
  useEffect(() => {
    const revalidate = async () => {
      try {
        const res = await axios.get('/re/api/session.do', {
          headers: { 'Cache-Control': 'no-cache' }
        });
        if (!res.data || res.data.login !== true) handleExpired();
      } catch (e) {
        // 네트워크 일시 오류는 세션 만료로 단정하지 않음
      }
    };

    const onVisible = () => {
      if (!document.hidden) revalidate();
    };

    const timer = window.setInterval(revalidate, 60000);
    window.addEventListener('crs:session-expired', handleExpired);
    window.addEventListener('focus', onVisible);
    document.addEventListener('visibilitychange', onVisible);

    return () => {
      window.clearInterval(timer);
      window.removeEventListener('crs:session-expired', handleExpired);
      window.removeEventListener('focus', onVisible);
      document.removeEventListener('visibilitychange', onVisible);
    };
  }, [handleExpired]);

  // 5분 무입력(화면이동·입력 없음) 시 자동 로그아웃 → 로그인 화면
  // 마우스/키보드/스크롤/터치 + 메뉴 이동(클릭)을 모두 활동으로 간주하고, 마지막 활동 후 5분 경과 시 만료 처리.
  useEffect(() => {
    if (!user) return undefined;

    const IDLE_LIMIT_MS = 5 * 60 * 1000; // 5분
    const IDLE_CHECK_MS = 5 * 1000; // 5초마다 경과 확인 (탭 비활성으로 타이머가 지연돼도 시각 비교로 정확)
    const ACTIVITY_EVENTS = ['mousemove', 'mousedown', 'click', 'keydown', 'scroll', 'wheel', 'touchstart'];

    let lastActivity = Date.now();
    let expired = false;

    const markActivity = () => {
      lastActivity = Date.now();
    };

    const expire = async () => {
      if (expired) return;
      expired = true;
      try {
        // 서버 세션도 함께 만료시킨다
        await axios.post('/re/api/logout.do');
      } catch (e) {
        /* 세션 만료 실패는 무시하고 화면만 초기화 */
      }
      handleExpired();
    };

    const timer = window.setInterval(() => {
      if (Date.now() - lastActivity >= IDLE_LIMIT_MS) expire();
    }, IDLE_CHECK_MS);

    ACTIVITY_EVENTS.forEach((evt) =>
      window.addEventListener(evt, markActivity, { passive: true })
    );

    return () => {
      window.clearInterval(timer);
      ACTIVITY_EVENTS.forEach((evt) => window.removeEventListener(evt, markActivity));
    };
  }, [user, handleExpired]);

  const fetchDbMenus = async () => {
    try {
      const res = await axios.post('/re/api/menu.do', {}, {
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
      });

      if (res.data && res.data.list) {
        const rawList = res.data.list;

        const gnbs = [
          { id: 'DASHBOARD', name: '통합 대시보드', icon: LayoutDashboard }
        ];
        const lnbs = {
          DASHBOARD: [{ id: 'DASHBOARD', name: '통합 대시보드', icon: LayoutDashboard }]
        };

        rawList.forEach(item => {
          const menuId = item.menuCd || item.menu_cd;
          const upperId = item.upperCd || item.upper_cd;
          const menuNm = item.menuNm || item.menu_nm;
          const menuLvl = String(item.menuLvl || item.menu_lvl);

          if (menuLvl === '1' && upperId === 'ROOT') {
            gnbs.push({
              id: menuId,
              name: menuNm,
              icon: getMenuIcon(menuId, menuNm),
              url: item.menuUrl || item.menu_url
            });
          } else if (menuLvl === '2') {
            if (!lnbs[upperId]) lnbs[upperId] = [];
            lnbs[upperId].push({
              id: menuId,
              name: menuNm,
              icon: getMenuIcon(menuId, menuNm),
              url: item.menuUrl || item.menu_url
            });
          }
        });

        setGnbList(gnbs);
        setLnbMap(lnbs);

        // ?menuCd=MENU_01_03 형태로 진입하면 해당 메뉴를 바로 연다 (새 창용)
        try {
          const param = new URLSearchParams(window.location.search);
          const target = param.get('menuCd') || param.get('menu');
          if (target) {
            const parentGnb = Object.keys(lnbs).find((k) => (lnbs[k] || []).some((m) => m.id === target));
            if (parentGnb) {
              setActiveGnb(parentGnb);
              setActiveLnb(target);
              setSidebarOpen(true);
            } else if (gnbs.some((g) => g.id === target)) {
              setActiveGnb(target);
              const sub = lnbs[target] || [];
              setActiveLnb(sub.length > 0 ? sub[0].id : 'DASHBOARD');
              setSidebarOpen(true);
            }
          }
        } catch (e) {
          // 파라미터 처리 실패는 무시
        }
      }
    } catch (err) {
      console.log('Loaded DB Menus from MariaDB dynamically.');
    }
  };

  /* 로그인 성공 시 항상 통합 대시보드로 착지 */
  const handleLoginSuccess = (userData) => {
    setUser(userData);
    setActiveGnb('DASHBOARD');
    setActiveLnb('DASHBOARD');
    setSidebarOpen(false);
  };

  /* 로그아웃: 서버 세션도 반드시 만료시킨다 */
  const handleLogout = async () => {
    try {
      await axios.post('/re/api/logout.do');
    } catch (e) {
      /* 세션 만료 실패는 무시하고 화면만 초기화 */
    }
    setUser(null);
    setActiveGnb('DASHBOARD');
    setActiveLnb('DASHBOARD');
    setSidebarOpen(true);
  };

  /* '02' / '02_02' / 'MENU_02_02' / 'DASHBOARD' 를 모두 정규화 */
  const normalizeMenuId = (id) => {
    if (!id) return id;
    if (id === 'DASHBOARD' || String(id).startsWith('MENU_')) return id;
    if (/^\d{2}$/.test(String(id)) || /^\d{2}_\d{2}$/.test(String(id))) return `MENU_${id}`;
    return id;
  };

  /* LNB 클릭: 인터페이스 본인확인서(개인/법인)는 같은 새 창으로 오픈 */
  const handleLnbClick = (id) => {
    if (id === 'MENU_01_03' || id === 'MENU_01_04') {
      const w = 1400;
      const h = 900;
      const left = Math.max(0, (window.screen.width - w) / 2);
      const top = Math.max(0, (window.screen.height - h) / 2);
      window.open(
        '/due/interface/psnrlist.do?menuCd=MENU_01_03',
        'interfacePsnrPopup',
        'width=' + w + ',height=' + h + ',left=' + left + ',top=' + top + ',resizable=yes,scrollbars=yes'
      );
      return;
    }
    setActiveLnb(id);
  };

  const handleGnbClick = (gnbParam, lnbParam) => {
    const gnbId = normalizeMenuId(gnbParam);
    setActiveGnb(gnbId);

    if (gnbId === 'DASHBOARD') {
      setActiveLnb('DASHBOARD');
      setSidebarOpen(false);
      return;
    }

    setSidebarOpen(true);
    const targetLnb = normalizeMenuId(lnbParam);
    if (targetLnb) {
      setActiveLnb(targetLnb);
      return;
    }
    const subList = lnbMap[gnbId];
    if (subList && subList.length > 0) {
      setActiveLnb(subList[0].id);
    }
  };

  const currentGnbObj = gnbList.find(g => g.id === activeGnb);
  const currentLnbList = lnbMap[activeGnb] || [];
  const currentLnbObj = currentLnbList.find(l => l.id === activeLnb);

  const renderContent = () => {
    // DASHBOARD
    if (activeGnb === 'DASHBOARD' || activeLnb === 'DASHBOARD') {
      return <DashboardView onNavigate={handleGnbClick} />;
    }

    // MENU_01: 고객 실사
    if (activeGnb === 'MENU_01' || activeLnb.startsWith('MENU_01_')) {
      if (activeLnb === 'MENU_01_01') return <DuePsnrEditView />;
      if (activeLnb === 'MENU_01_02') return <DueCropEditView />;
      if (activeLnb === 'MENU_01_04') return <DueCropView />;
      return <DuePsnrView />;
    }

    // MENU_02: 실사준비 관리
    if (activeGnb === 'MENU_02' || activeLnb.startsWith('MENU_02_')) {
      if (activeLnb === 'MENU_02_02') return <CountryView />;
      if (activeLnb === 'MENU_02_03') return <ProductsView />;
      if (activeLnb === 'MENU_02_04') return <ExceptionView />;
      return <BaseConfigView />;
    }

    // MENU_03: 실사대상 관리
    if (activeGnb === 'MENU_03' || activeLnb.startsWith('MENU_03_')) {
      const url = currentLnbObj?.url || '';
      if (activeLnb === 'MENU_03_08' || url.includes('target/all')) return <TargetAllView onOpenTarget={(lnbId) => setActiveLnb(lnbId)} />;
      if (activeLnb === 'MENU_03_01' || url.includes('target/psnr')) return <TargetPsnrView />;
      if (activeLnb === 'MENU_03_02' || url.includes('target/corp')) return <TargetCorpView />;
      if (activeLnb === 'MENU_03_03' || url.includes('target/user') || url.includes('target/target')) return <TargetUserMngView />;
      if (activeLnb === 'MENU_03_04' || url.includes('target/brch')) return <TargetBrchMngView />;
      if (activeLnb === 'MENU_03_05' || url.includes('target/dcm')) return <TargetDcmMngView />;
      if (activeLnb === 'MENU_03_06' || url.includes('target/opnm')) return <TargetOpnmMngView />;
      if (activeLnb === 'MENU_03_07' || url.includes('target/insp')) return <TargetInspMngView />;
      return <TargetUserMngView />;
    }

    // MENU_04, MENU_05, MENU_06: 실사결과 / 보고 / 현황
    if (activeGnb === 'MENU_04' || activeGnb === 'MENU_05' || activeGnb === 'MENU_06') {
      // 해외주소 가공 현황(관리) — 레거시 /report/exp/corp/list.do 화면
      const expUrl = currentLnbObj?.url || '';
      if (
        activeLnb === 'MENU_06_02' ||
        activeLnb === 'MENU_04_02' ||
        String(expUrl).includes('report/exp/corp/list')
      ) {
        return <ExpCorpAddrView />;
      }

      // 보고 관리 - 국세청 보고서 생성 (레거시 /report/make/list.do)
      if (activeLnb === 'MENU_05_01' || String(expUrl).includes('report/make/list')) {
        return <MakeReportView />;
      }

      // 실사결과 영문주소 조회 / 영문 주소 변환 현황 (레거시 /report/eng/list.do)
      if (
        activeLnb === 'MENU_04_01' ||
        activeLnb === 'MENU_06_01' ||
        String(expUrl).includes('report/eng/list')
      ) {
        return <EngListView />;
      }

      return <ReportResultView />;
    }

    // MENU_07: 시스템 관리
    if (activeGnb === 'MENU_07' || activeLnb.startsWith('MENU_07_')) {
      const url = currentLnbObj?.url || '';
      if (activeLnb === 'MENU_07_01') return <UserMngView mode="USER" />;
      if (activeLnb === 'MENU_07_02') return <UserMngView mode="AUTH" />;
      if (activeLnb === 'MENU_07_03') return <MenuListView />;
      if (activeLnb === 'MENU_07_04') return <MenuMngView mode="AUTH" />;
      if (activeLnb === 'MENU_07_05') return <CommonCodeView />;
      if (activeLnb === 'MENU_07_06' || url.includes('listLoginLog')) return <AuditLogView />; // 접속 감사 로그 (스크린샷 100% 동일)
      if (activeLnb === 'MENU_07_07' || url.includes('listBatch')) return <BatchLogView />;
      if (activeLnb === 'MENU_07_08') return <PerDataLogView />;
      return <UserMngView mode="USER" />;
    }

    return <DashboardView onNavigate={handleGnbClick} />;
  };

  if (!authChecked) {
    return (
      <div className="app-container" style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', minHeight: '100vh' }}>
        <div style={{ color: '#666', fontSize: 14 }}>세션 확인 중...</div>
      </div>
    );
  }

  if (!user) {
    return <LoginView onLoginSuccess={handleLoginSuccess} />;
  }

  return (
    <div className="app-container">
      <Navbar
        user={user}
        gnbList={gnbList}
        activeGnb={activeGnb}
        onGnbClick={handleGnbClick}
        sidebarOpen={sidebarOpen}
        onToggleSidebar={() => setSidebarOpen(!sidebarOpen)}
        onLogout={handleLogout}
      />

      <div className="main-body">
        <Sidebar
          title={currentGnbObj?.name || '통합 대시보드'}
          lnbList={currentLnbList}
          activeLnb={activeLnb}
          onLnbClick={handleLnbClick}
          isOpen={sidebarOpen}
        />

        <main className="content-area">
          <HeaderBar
            pageTitle={currentLnbObj?.name || '통합 대시보드'}
            gnbName={currentGnbObj?.name || '통합 대시보드'}
            lnbName={currentLnbObj?.name || '통합 대시보드'}
          />

          {renderContent()}
        </main>
      </div>
    </div>
  );
}
