/**
 * @screen
 * 화면 : 실사준비 > 보고예외 기관
 * 메뉴 : MENU_02_04
 * 레거시 URL : /ready/xcp/list.do
 * 파일 : frontend/src/views/ExceptionView.jsx
 */

import React, { useState, useEffect } from 'react';
import axios from 'axios';

const FORM = { headers: { 'Content-Type': 'application/x-www-form-urlencoded' } };

const toForm = (obj) => {
  const params = new URLSearchParams();
  Object.keys(obj).forEach((k) => {
    if (obj[k] !== undefined && obj[k] !== null) params.append(k, obj[k]);
  });
  return params;
};

const pick = (row, ...keys) => {
  for (const k of keys) {
    if (row[k] !== undefined && row[k] !== null && row[k] !== '') return row[k];
  }
  return '';
};

const CTRL = {
  height: '24px',
  border: '1px solid #cbd5e1',
  borderRadius: '2px',
  padding: '0 6px',
  fontSize: '12px',
  background: '#fff',
  outline: 'none'
};

const TH_LABEL = {
  padding: '4px 10px',
  background: 'transparent',
  border: 'none',
  textAlign: 'left',
  fontWeight: 'bold',
  fontSize: '12px',
  color: '#555',
  whiteSpace: 'nowrap',
  width: '100px'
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

const BADGE = (color, bg) => ({
  display: 'inline-block',
  padding: '2px 8px',
  borderRadius: '3px',
  fontSize: '11px',
  fontWeight: '700',
  color,
  background: bg
});

export default function ExceptionView() {
  const [form, setForm] = useState({ rptYm: '202605', rptTrtyDscd: '' });
  const [years, setYears] = useState([]);
  const [trtyOpts, setTrtyOpts] = useState([]);
  const [rows, setRows] = useState([]);
  const [loading, setLoading] = useState(false);
  const [searched, setSearched] = useState(false);

  useEffect(() => {
    loadOptions();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const loadOptions = async () => {
    try {
      const [ymRes, trtyRes] = await Promise.all([
        axios.post('/re/api/data/rptYmList.do', toForm({}), FORM),
        axios.post('/re/api/data/codeList.do', toForm({ upperCd: 'GD_M_DDLG.RPT_TRTY_DSCD' }), FORM)
      ]);
      setYears(ymRes.data && ymRes.data.list ? ymRes.data.list : []);
      setTrtyOpts(trtyRes.data && trtyRes.data.list ? trtyRes.data.list : []);
    } catch (err) {
      console.log('option load failed', err);
    }
  };

  const setField = (key, value) => setForm((prev) => ({ ...prev, [key]: value }));

  const runSearch = async () => {
    setLoading(true);
    try {
      const res = await axios.post(
        '/re/api/data/xcpList.do',
        toForm({ rptYm: form.rptYm, rptTrtyDscd: form.rptTrtyDscd }),
        FORM
      );
      setRows(res.data && res.data.list ? res.data.list : []);
    } catch (err) {
      console.log('xcpList failed', err);
      setRows([]);
    } finally {
      setLoading(false);
      setSearched(true);
    }
  };

  const kindOf = (row) => {
    const reason = pick(row, 'rpt_reason');
    if (reason.indexOf('연금') >= 0) return { label: '연금기금', ...{ color: '#92400e', background: '#fef3c7' } };
    if (reason.indexOf('국제기구') >= 0) return { label: '국제기구', ...{ color: '#1e3a8a', background: '#dbeafe' } };
    if (reason.indexOf('정부') >= 0) return { label: '정부기관', ...{ color: '#166534', background: '#dcfce7' } };
    return { label: '기타', ...{ color: '#475569', background: '#e2e8f0' } };
  };

  return (
    <div style={{ padding: '0px 8px 40px 8px', fontFamily: "'Malgun Gothic', 'Dotum', sans-serif" }}>

      {/* 검색 */}
      <div style={{
        border: '1px solid #b8c1cc',
        background: "#f5f7fa url('/images/common/ico_search.gif') no-repeat 17px 50%",
        padding: '8px 10px 8px 60px',
        marginBottom: '10px',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between',
        gap: '10px'
      }}>
        <table style={{ borderCollapse: 'collapse' }}>
          <tbody>
            <tr>
              <th style={TH_LABEL}>보고년월</th>
              <td style={{ padding: '2px 10px 2px 0' }}>
                <select style={{ ...CTRL, width: '110px' }} value={form.rptYm} onChange={(e) => setField('rptYm', e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {years.map((y, i) => (
                    <option key={i} value={pick(y, 'rpt_ym')}>{pick(y, 'rpt_ym_nm') || pick(y, 'rpt_ym')}</option>
                  ))}
                </select>
              </td>
              <th style={TH_LABEL}>보고조약구분</th>
              <td style={{ padding: '2px 10px 2px 0' }}>
                <select style={{ ...CTRL, width: '110px' }} value={form.rptTrtyDscd} onChange={(e) => setField('rptTrtyDscd', e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {trtyOpts.map((c, i) => (
                    <option key={i} value={pick(c, 'code')}>{pick(c, 'cdName', 'cd_name')}</option>
                  ))}
                </select>
              </td>
            </tr>
          </tbody>
        </table>

        <button
          type="button"
          onClick={runSearch}
          disabled={loading}
          style={{ background: '#1d4f8c', color: '#fff', border: 'none', padding: '7px 20px', borderRadius: '2px', fontWeight: '700', fontSize: '12px', cursor: 'pointer' }}
        >
          {loading ? '조회중...' : '검색'}
        </button>
      </div>

      {/* 그리드 */}
      <div style={{ overflowX: 'auto', maxHeight: '600px', overflowY: 'auto', border: '1px solid #cbd5e1' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px' }}>
          <thead>
            <tr>
              <th style={{ ...G_TH, width: '50px' }}>순번</th>
              <th style={{ ...G_TH, width: '90px' }}>보고조약구분</th>
              <th style={{ ...G_TH, width: '90px' }}>보고년월</th>
              <th style={{ ...G_TH, width: '110px' }}>기관 식별번호</th>
              <th style={{ ...G_TH }}>기관/법인명</th>
              <th style={{ ...G_TH, width: '100px' }}>기관 유형</th>
              <th style={{ ...G_TH, width: '80px' }}>국가</th>
              <th style={{ ...G_TH, minWidth: '150px' }}>예외 사유</th>
              <th style={{ ...G_TH, width: '90px' }}>관리 지점</th>
              <th style={{ ...G_TH, width: '90px' }}>상태</th>
            </tr>
          </thead>
          <tbody>
            {rows.length === 0 ? (
              <tr>
                <td colSpan={10} style={{ padding: '30px', textAlign: 'center', color: '#94a3b8' }}>
                  {searched ? '해당 데이터가 없습니다.' : '검색 조건을 입력하고 검색하세요.'}
                </td>
              </tr>
            ) : (
              rows.map((row, index) => {
                const kind = kindOf(row);
                return (
                  <tr key={index} style={{ background: index % 2 === 1 ? '#fafcff' : '#fff' }}>
                    <td style={G_TD}>{index + 1}</td>
                    <td style={G_TD}>{pick(row, 'rpt_trty_dscd_nm')}</td>
                    <td style={G_TD}>{pick(row, 'rpt_ym_nm')}</td>
                    <td style={G_TD}>{pick(row, 'cust_no')}</td>
                    <td style={{ ...G_TD, textAlign: 'left', paddingLeft: '10px' }}>{pick(row, 'cust_nm')}</td>
                    <td style={G_TD}><span style={BADGE(kind.color, kind.background)}>{kind.label}</span></td>
                    <td style={G_TD}>{pick(row, 'cntry_cd')}</td>
                    <td style={{ ...G_TD, textAlign: 'left', paddingLeft: '10px' }}>{pick(row, 'rpt_reason')}</td>
                    <td style={G_TD}>{pick(row, 'ddlg_brch_cd')}</td>
                    <td style={G_TD}>{pick(row, 'dfn_yn') === 'Y' ? '확정' : '미확정'}</td>
                  </tr>
                );
              })
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
}
