/**
 * @screen
 * 화면 : 공통 — 상단 GNB 컴포넌트
 * 파일 : frontend/src/components/Navbar.jsx
 */

import React from 'react';
import { Shield, LogOut, User, Menu, X } from 'lucide-react';

export default function Navbar({ user, gnbList, activeGnb, onGnbClick, sidebarOpen, onToggleSidebar, onLogout }) {
  return (
    <header className="top-navbar">
      <div style={{ display: 'flex', alignItems: 'center', gap: '16px' }}>
        <button
          className="btn-sidebar-toggle"
          onClick={onToggleSidebar}
          title={sidebarOpen ? "좌측 메뉴 닫기" : "좌측 메뉴 열기"}
        >
          {sidebarOpen ? <X size={20} /> : <Menu size={20} />}
        </button>

        <div className="brand-title" onClick={() => onGnbClick('DASHBOARD')} style={{ cursor: 'pointer' }} title="통합 대시보드로 이동">
          <Shield size={24} color="#38bdf8" />
          <span>FATCA & CRS 통합관리</span>
        </div>
      </div>

      <nav>
        <ul className="gnb-list">
          {gnbList.map((item) => {
            const Icon = item.icon;
            return (
              <li
                key={item.id}
                className={`gnb-item ${activeGnb === item.id ? 'active' : ''}`}
                onClick={() => onGnbClick(item.id)}
              >
                <span style={{ display: 'inline-flex', alignItems: 'center', gap: '6px' }}>
                  <Icon size={16} />
                  {item.name}
                </span>
              </li>
            );
          })}
        </ul>
      </nav>

      <div className="user-controls">
        <div className="user-info">
          <User size={16} />
          <span><strong>{user.empNm}</strong> ({user.empNo})님</span>
          <span className="badge badge-info">{user.authrCd}</span>
        </div>
        <button className="btn-logout" onClick={onLogout}>
          <LogOut size={14} style={{ marginRight: '4px' }} /> 로그아웃
        </button>
      </div>
    </header>
  );
}
