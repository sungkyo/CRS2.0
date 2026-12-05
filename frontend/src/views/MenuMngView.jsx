/**
 * @screen
 * 화면 : 시스템 > 메뉴 권한
 * 메뉴 : MENU_07_04
 * 레거시 URL : /system/listMenuAuth/list.do
 * 파일 : frontend/src/views/MenuMngView.jsx
 */

import React, { useState } from 'react';
import { FolderTree, Plus, Save, Trash2, CheckCircle2, Shield } from 'lucide-react';

export default function MenuMngView({ mode = 'MENU' }) {
  const [menuList, setMenuList] = useState([
    { menuCd: 'MENU_01', upperCd: 'ROOT', menuNm: '고객 실사', menuLvl: '1', menuUrl: '/menu/due.do', isuse: 'Y', menuNo: 1 },
    { menuCd: 'MENU_01_01', upperCd: 'MENU_01', menuNm: '개인 본인확인서 관리', menuLvl: '2', menuUrl: '/due/duepsnr/list.do', isuse: 'Y', menuNo: 1 },
    { menuCd: 'MENU_01_02', upperCd: 'MENU_01', menuNm: '법인 본인확인서 관리', menuLvl: '2', menuUrl: '/due/duecrop/list.do', isuse: 'Y', menuNo: 2 },
    { menuCd: 'MENU_02', upperCd: 'ROOT', menuNm: '실사준비 관리', menuLvl: '1', menuUrl: '/menu/ready.do', isuse: 'Y', menuNo: 2 },
    { menuCd: 'MENU_02_01', upperCd: 'MENU_02', menuNm: '실사 기본설정', menuLvl: '2', menuUrl: '/ready/base/list.do', isuse: 'Y', menuNo: 1 },
    { menuCd: 'MENU_07', upperCd: 'ROOT', menuNm: '시스템 관리', menuLvl: '1', menuUrl: '/menu/system.do', isuse: 'Y', menuNo: 7 },
    { menuCd: 'MENU_07_05', upperCd: 'MENU_07', menuNm: '공통코드 관리', menuLvl: '2', menuUrl: '/system/listCode/list.do', isuse: 'Y', menuNo: 5 },
    { menuCd: 'MENU_07_07', upperCd: 'MENU_07', menuNm: '배치 실행 로그', menuLvl: '2', menuUrl: '/listBatch/list.do', isuse: 'Y', menuNo: 7 }
  ]);

  const [selectedMenu, setSelectedMenu] = useState(menuList[0]);

  return (
    <div>
      <div className="card" style={{ marginBottom: '20px' }}>
        <div className="card-title" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <span style={{ fontWeight: '700', fontSize: '15px' }}>
            {mode === 'AUTH' ? '메뉴 접근 권한 설정 (TB_COAC_MENU_AUTR)' : '시스템 동적 메뉴 구성 관리 (TB_COAC_MENU_NEW)'}
          </span>
          <button className="btn btn-primary" style={{ fontSize: '12px' }}>
            <Plus size={14} style={{ marginRight: '4px' }} /> 신규 메뉴 추가
          </button>
        </div>
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: '1.2fr 0.8fr', gap: '20px' }}>
        {/* Left: Menu List Table */}
        <div className="card">
          <div className="card-title" style={{ borderBottom: '2px solid #003366', paddingBottom: '10px', marginBottom: '16px' }}>
            <span style={{ fontWeight: '700' }}>등록 메뉴 구조 ({menuList.length}건)</span>
          </div>

          <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px', border: '1px solid #cbd5e1' }}>
            <thead>
              <tr style={{ background: '#f1f5f9', borderBottom: '1px solid #cbd5e1' }}>
                <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1' }}>메뉴코드</th>
                <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1' }}>메뉴명</th>
                <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1' }}>레벨</th>
                <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1' }}>URL</th>
                <th style={{ padding: '8px' }}>사용</th>
              </tr>
            </thead>
            <tbody>
              {menuList.map(m => (
                <tr
                  key={m.menuCd}
                  onClick={() => setSelectedMenu(m)}
                  style={{
                    borderBottom: '1px solid #e2e8f0',
                    cursor: 'pointer',
                    background: selectedMenu?.menuCd === m.menuCd ? '#eff6ff' : 'transparent'
                  }}
                >
                  <td style={{ padding: '8px', textAlign: 'center', fontWeight: '700', borderRight: '1px solid #cbd5e1' }}>{m.menuCd}</td>
                  <td style={{ padding: '8px', paddingLeft: m.menuLvl === '2' ? '24px' : '8px', borderRight: '1px solid #cbd5e1', fontWeight: m.menuLvl === '1' ? '700' : 'normal' }}>
                    {m.menuLvl === '2' ? '└ ' : ''}{m.menuNm}
                  </td>
                  <td style={{ padding: '8px', textAlign: 'center', borderRight: '1px solid #cbd5e1' }}>{m.menuLvl}단계</td>
                  <td style={{ padding: '8px', borderRight: '1px solid #cbd5e1', color: '#0284c7' }}>{m.menuUrl}</td>
                  <td style={{ padding: '8px', textAlign: 'center' }}>
                    <span className="badge badge-success">{m.isuse}</span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        {/* Right: Menu Detail & Auth Setting */}
        {selectedMenu && (
          <div className="card" style={{ borderTop: '4px solid #003366' }}>
            <div className="card-title" style={{ borderBottom: '2px solid #003366', paddingBottom: '10px', marginBottom: '16px' }}>
              <span style={{ fontWeight: '700' }}>메뉴 상세정보 및 접근권한 설정</span>
            </div>

            <div style={{ display: 'flex', flexDirection: 'column', gap: '12px', fontSize: '13px' }}>
              <div>
                <label className="form-label">메뉴 코드 (MENU_CD)</label>
                <input type="text" className="form-control" value={selectedMenu.menuCd} readOnly style={{ background: '#f1f5f9' }} />
              </div>

              <div>
                <label className="form-label">상위 메뉴 코드 (UPPER_CD)</label>
                <input type="text" className="form-control" value={selectedMenu.upperCd} onChange={e => setSelectedMenu({ ...selectedMenu, upperCd: e.target.value })} />
              </div>

              <div>
                <label className="form-label">메뉴명 (MENU_NM)</label>
                <input type="text" className="form-control" value={selectedMenu.menuNm} onChange={e => setSelectedMenu({ ...selectedMenu, menuNm: e.target.value })} />
              </div>

              <div>
                <label className="form-label">메뉴 URL (MENU_URL)</label>
                <input type="text" className="form-control" value={selectedMenu.menuUrl} onChange={e => setSelectedMenu({ ...selectedMenu, menuUrl: e.target.value })} />
              </div>

              <div style={{ background: '#f8fafc', padding: '12px', borderRadius: '6px', border: '1px solid #e2e8f0', marginTop: '8px' }}>
                <label className="form-label" style={{ fontWeight: '700', color: '#003366' }}>그룹별 접근 권한 (Authorization)</label>
                <div style={{ display: 'flex', flexDirection: 'column', gap: '6px', marginTop: '6px' }}>
                  <label style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                    <input type="checkbox" defaultChecked /> ADMIN (최고관리자 - 조율/수정 가능)
                  </label>
                  <label style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                    <input type="checkbox" defaultChecked /> MANAGER (실사 담당자)
                  </label>
                  <label style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                    <input type="checkbox" defaultChecked /> BRANCH (영업점 담당자)
                  </label>
                </div>
              </div>

              <div style={{ marginTop: '16px', paddingTop: '12px', borderTop: '1px solid #e2e8f0' }}>
                <button className="btn btn-primary" style={{ width: '100%' }} onClick={() => alert('메뉴 설정이 성공적으로 저장되었습니다.')}>
                  <Save size={14} style={{ marginRight: '4px' }} /> 메뉴 및 권한 저장
                </button>
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
