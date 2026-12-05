/**
 * @screen
 * 화면 : 공통 — 좌측 LNB 컴포넌트
 * 파일 : frontend/src/components/Sidebar.jsx
 */

import React from 'react';

export default function Sidebar({ title, lnbList, activeLnb, onLnbClick, isOpen }) {
  if (!isOpen) return null;

  return (
    <aside className={`sidebar ${isOpen ? '' : 'closed'}`}>
      <div className="sidebar-title">{title}</div>
      <ul className="lnb-list">
        {lnbList.map((item) => {
          const Icon = item.icon;
          return (
            <li
              key={item.id}
              className={`lnb-item ${activeLnb === item.id ? 'active' : ''}`}
              onClick={() => onLnbClick(item.id)}
            >
              <Icon size={18} />
              <span>{item.name}</span>
            </li>
          );
        })}
      </ul>
    </aside>
  );
}
