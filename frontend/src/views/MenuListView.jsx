/**
 * @screen
 * 화면 : 시스템 > 메뉴
 * 메뉴 : MENU_07_03
 * 레거시 URL : /system/listMenu/list.do
 * 파일 : frontend/src/views/MenuListView.jsx
 */

import React, { useEffect, useState } from 'react';
import axios from 'axios';

const FORM = { headers: { 'Content-Type': 'application/x-www-form-urlencoded' } };

const toForm = (obj) => {
  const params = new URLSearchParams();
  Object.keys(obj).forEach((k) => {
    if (obj[k] !== undefined && obj[k] !== null) params.append(k, obj[k]);
  });
  return params;
};

const G_TH = {
  padding: '6px',
  borderRight: '1px solid #cbd5e1',
  borderBottom: '1px solid #cbd5e1',
  textAlign: 'center',
  fontWeight: '700',
  color: '#1e293b',
  background: '#f7f7f7',
  whiteSpace: 'nowrap',
  fontSize: '12px'
};

const G_TD = {
  padding: '6px',
  borderRight: '1px solid #cbd5e1',
  borderBottom: '1px solid #e2e8f0',
  textAlign: 'center',
  whiteSpace: 'nowrap',
  fontSize: '12px'
};

export default function MenuListView() {
  const [rows, setRows] = useState([]);
  const [edited, setEdited] = useState({}); // menuCd -> isuse
  const [loading, setLoading] = useState(false);
  const [saving, setSaving] = useState(false);

  const load = async () => {
    setLoading(true);
    try {
      const res = await axios.post('/re/api/data/menuList.do', toForm({}), FORM);
      setRows(res.data && res.data.list ? res.data.list : []);
      setEdited({});
    } catch (err) {
      console.log('menuList failed', err);
      setRows([]);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load();
  }, []);

  const toggle = (menuCd, current) => {
    setEdited((prev) => ({ ...prev, [menuCd]: (edited[menuCd] !== undefined ? edited[menuCd] : current) === 'Y' ? 'N' : 'Y' }));
  };

  const valueOf = (row) => (edited[row.menu_cd] !== undefined ? edited[row.menu_cd] : row.isuse);

  const save = async () => {
    const changes = Object.keys(edited);
    if (changes.length === 0) {
      alert('변경된 내용이 없습니다.');
      return;
    }
    setSaving(true);
    try {
      const items = changes.map((cd) => `${cd}:${edited[cd]}`).join(',');
      const res = await axios.post('/re/api/data/menuSave.do', toForm({ items }), FORM);
      const data = res.data || {};
      alert(data.resultMsg || '저장되었습니다.');
      if (data.resultCode === 'true') load();
    } catch (err) {
      alert('저장 중 오류가 발생했습니다.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <div style={{ padding: '0px 8px 40px 8px', fontFamily: "'Malgun Gothic', 'Dotum', sans-serif" }}>

      {/* 버튼영역 (레거시 btnWrap) */}
      <div style={{ display: 'flex', justifyContent: 'flex-end', marginBottom: '8px' }}>
        <button
          type="button"
          onClick={save}
          disabled={saving || loading}
          style={{ background: '#1d4f8c', color: '#fff', border: 'none', padding: '7px 20px', borderRadius: '2px', fontWeight: '700', fontSize: '12px', cursor: 'pointer' }}
        >
          {saving ? '저장중...' : '저장'}
        </button>
      </div>

      {/* 그리드 */}
      <div style={{ overflowX: 'auto', maxHeight: '650px', overflowY: 'auto', border: '1px solid #cbd5e1' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px' }}>
          <thead>
            <tr>
              <th style={{ ...G_TH, width: '90px' }}>메뉴코드</th>
              <th style={{ ...G_TH, width: '160px' }}>대분류</th>
              <th style={{ ...G_TH, width: '200px' }}>중분류</th>
              <th style={{ ...G_TH, width: '200px' }}>소분류</th>
              <th style={{ ...G_TH, width: '260px' }}>메뉴url</th>
              <th style={{ ...G_TH, width: '90px' }}>사용여부</th>
            </tr>
          </thead>
          <tbody>
            {rows.length === 0 ? (
              <tr>
                <td colSpan={6} style={{ padding: '30px', textAlign: 'center', color: '#94a3b8' }}>
                  {loading ? '조회중...' : '해당 데이터가 없습니다.'}
                </td>
              </tr>
            ) : (
              rows.map((row, index) => (
                <tr key={index} style={{ background: index % 2 === 1 ? '#fafcff' : '#fff' }}>
                  <td style={G_TD}>{row.menu_cd}</td>
                  <td style={{ ...G_TD, textAlign: 'left', paddingLeft: '10px' }}>{row.menu_nm}</td>
                  <td style={{ ...G_TD, textAlign: 'left', paddingLeft: '10px' }}>{row.menu_nm2}</td>
                  <td style={{ ...G_TD, textAlign: 'left', paddingLeft: '10px' }}>{row.menu_nm3}</td>
                  <td style={{ ...G_TD, textAlign: 'left', paddingLeft: '10px' }}>{row.menu_url}</td>
                  <td style={G_TD}>
                    <input
                      type="checkbox"
                      checked={valueOf(row) === 'Y'}
                      onChange={() => toggle(row.menu_cd, row.isuse)}
                    />
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
}
