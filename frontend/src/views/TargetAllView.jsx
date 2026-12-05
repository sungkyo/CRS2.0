/**
 * @screen
 * 화면 : 실사대상 > 실사대상조회
 * 메뉴 : MENU_03_08
 * 레거시 URL : /target/all/list.do
 * 파일 : frontend/src/views/TargetAllView.jsx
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
  width: '90px'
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

export default function TargetAllView({ onOpenTarget }) {
  const [form, setForm] = useState({ rptYm: '202605', rptTrtyDscd: '', custKind: '', custNm: '', acNo: '' });
  const [years, setYears] = useState([]);
  const [trtyOpts, setTrtyOpts] = useState([]);
  const [rows, setRows] = useState([]);
  const [loading, setLoading] = useState(false);
  const [searched, setSearched] = useState(false);

  useEffect(() => {
    (async () => {
      try {
        const [ym, tr] = await Promise.all([
          axios.post('/re/api/data/rptYmList.do', toForm({}), FORM),
          axios.post('/re/api/data/codeList.do', toForm({ upperCd: 'GD_M_DDLG.RPT_TRTY_DSCD' }), FORM)
        ]);
        setYears(ym.data && ym.data.list ? ym.data.list : []);
        setTrtyOpts(tr.data && tr.data.list ? tr.data.list : []);
      } catch (err) {
        console.log('option load failed', err);
      }
      runSearch();
    })();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const setField = (key, value) => setForm((prev) => ({ ...prev, [key]: value }));

  const runSearch = async () => {
    setLoading(true);
    try {
      const res = await axios.post(
        '/re/api/data/targetAllList.do',
        toForm({
          rptYm: form.rptYm,
          rptTrtyDscd: form.rptTrtyDscd,
          custKind: form.custKind,
          custNm: form.custNm,
          acNo: form.acNo
        }),
        FORM
      );
      setRows(res.data && res.data.list ? res.data.list : []);
    } catch (err) {
      console.log('targetAllList failed', err);
      setRows([]);
    } finally {
      setLoading(false);
      setSearched(true);
    }
  };

  const openTarget = (row) => {
    const isPerson = pick(row, 'cust_kind_nm') === '개인';
    const payload = { custNo: pick(row, 'cust_no'), custNm: pick(row, 'cust_nm'), acNo: pick(row, 'acno'), rptYm: pick(row, 'rpt_ym') };
    try {
      sessionStorage.setItem('targetOpen', JSON.stringify(payload));
    } catch (e) {
      // 저장 실패 무시
    }
    if (onOpenTarget) {
      onOpenTarget(isPerson ? 'MENU_03_01' : 'MENU_03_02', payload);
    }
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
                <select style={{ ...CTRL, width: '100px' }} value={form.rptTrtyDscd} onChange={(e) => setField('rptTrtyDscd', e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {trtyOpts.map((c, i) => (
                    <option key={i} value={pick(c, 'code')}>{pick(c, 'cdName', 'cd_name')}</option>
                  ))}
                </select>
              </td>
              <th style={TH_LABEL}>고객구분</th>
              <td style={{ padding: '2px 10px 2px 0' }}>
                <select style={{ ...CTRL, width: '80px' }} value={form.custKind} onChange={(e) => setField('custKind', e.target.value)}>
                  <option value="">:: ALL ::</option>
                  <option value="1">개인</option>
                  <option value="2">법인</option>
                </select>
              </td>
              <th style={TH_LABEL}>고객명</th>
              <td style={{ padding: '2px 10px 2px 0' }}>
                <input style={{ ...CTRL, width: '110px' }} value={form.custNm}
                  onChange={(e) => setField('custNm', e.target.value)}
                  onKeyDown={(e) => { if (e.key === 'Enter') runSearch(); }} />
              </td>
              <th style={TH_LABEL}>계좌번호</th>
              <td style={{ padding: '2px 10px 2px 0' }}>
                <input style={{ ...CTRL, width: '130px' }} value={form.acNo}
                  onChange={(e) => setField('acNo', e.target.value)}
                  onKeyDown={(e) => { if (e.key === 'Enter') runSearch(); }} />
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

      {/* 통합 그리드 */}
      <div style={{ overflowX: 'auto', maxHeight: '620px', overflowY: 'auto', border: '1px solid #cbd5e1' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px' }}>
          <thead>
            <tr>
              <th style={{ ...G_TH, width: '50px' }}>순번</th>
              <th style={{ ...G_TH, width: '70px' }}>구분</th>
              <th style={{ ...G_TH, width: '110px' }}>고객번호</th>
              <th style={{ ...G_TH, width: '140px' }}>고객명</th>
              <th style={{ ...G_TH, width: '140px' }}>계좌번호</th>
              <th style={{ ...G_TH, width: '80px' }}>국적</th>
              <th style={{ ...G_TH, width: '90px' }}>보고년월</th>
              <th style={{ ...G_TH, width: '90px' }}>보고조약</th>
              <th style={{ ...G_TH, width: '100px' }}>잔액기준일</th>
              <th style={{ ...G_TH, width: '110px' }}>실사지점</th>
              <th style={{ ...G_TH, width: '80px' }}>실사완료</th>
              <th style={{ ...G_TH, width: '80px' }}>보고여부</th>
            </tr>
          </thead>
          <tbody>
            {rows.length === 0 ? (
              <tr>
                <td colSpan={12} style={{ padding: '30px', textAlign: 'center', color: '#94a3b8' }}>
                  {searched ? '해당 데이터가 없습니다.' : '검색 조건을 입력하고 검색하세요.'}
                </td>
              </tr>
            ) : (
              rows.map((row, index) => {
                const isPerson = pick(row, 'cust_kind_nm') === '개인';
                return (
                  <tr
                    key={index}
                    onClick={() => openTarget(row)}
                    style={{ cursor: 'pointer', background: index % 2 === 1 ? '#fafcff' : '#fff' }}
                  >
                    <td style={G_TD}>{pick(row, 'tno')}</td>
                    <td style={G_TD}>
                      <span style={{
                        display: 'inline-block', padding: '2px 8px', borderRadius: '3px', fontSize: '11px', fontWeight: '700',
                        color: isPerson ? '#1e3a8a' : '#92400e',
                        background: isPerson ? '#dbeafe' : '#fef3c7'
                      }}>{pick(row, 'cust_kind_nm')}</span>
                    </td>
                    <td style={{ ...G_TD, color: '#1d4f8c', fontWeight: '700' }}>{pick(row, 'cust_no')}</td>
                    <td style={G_TD}>{pick(row, 'cust_nm')}</td>
                    <td style={G_TD}>{pick(row, 'acno')}</td>
                    <td style={G_TD}>{pick(row, 'cntry_cd_nm')}</td>
                    <td style={G_TD}>{pick(row, 'rpt_ym')}</td>
                    <td style={G_TD}>{pick(row, 'rpt_trty_dscd_nm')}</td>
                    <td style={G_TD}>{pick(row, 'rmnd_bs_dt_nm')}</td>
                    <td style={G_TD}>{pick(row, 'ddlg_brch_nm')}</td>
                    <td style={G_TD}>{pick(row, 'ddlg_cplt_yn')}</td>
                    <td style={G_TD}>{pick(row, 'rpt_obj_yn')}</td>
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
