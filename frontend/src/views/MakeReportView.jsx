/**
 * @screen
 * 화면 : 보고 > 국세청 보고서 생성
 * 메뉴 : MENU_05_01
 * 레거시 URL : /report/make/list.do
 * 파일 : frontend/src/views/MakeReportView.jsx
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

const TD_CELL = {
  padding: '2px 10px 2px 0',
  border: 'none',
  fontSize: '12px'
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

const ACT_BTN = (bg) => ({
  background: bg,
  color: '#fff',
  border: 'none',
  padding: '6px 14px',
  borderRadius: '2px',
  fontWeight: '700',
  fontSize: '12px',
  cursor: 'pointer',
  marginLeft: '4px'
});

export default function MakeReportView() {
  const [form, setForm] = useState({ rptYm: '202605', rptTrtyDscd: '', cntryCd: '', cntryNm: '', trtyDscd: '' });
  const [years, setYears] = useState([]);
  const [trtyOpts, setTrtyOpts] = useState([]);
  const [reportTrtyOpts, setReportTrtyOpts] = useState([]);
  const [rows, setRows] = useState([]);
  const [checked, setChecked] = useState([]);
  const [loading, setLoading] = useState(false);
  const [searched, setSearched] = useState(false);

  useEffect(() => {
    loadOptions();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const loadOptions = async () => {
    try {
      const [ymRes, trtyRes, rtrtyRes] = await Promise.all([
        axios.post('/re/api/data/rptYmList.do', toForm({}), FORM),
        axios.post('/re/api/data/codeList.do', toForm({ upperCd: 'GD_M_DDLG.RPT_TRTY_DSCD' }), FORM),
        axios.post('/re/api/data/codeList.do', toForm({ upperCd: 'GD_M_RPT_RSL.TRTY_DSCD' }), FORM)
      ]);
      setYears(ymRes.data && ymRes.data.list ? ymRes.data.list : []);
      setTrtyOpts(trtyRes.data && trtyRes.data.list ? trtyRes.data.list : []);
      setReportTrtyOpts(rtrtyRes.data && rtrtyRes.data.list ? rtrtyRes.data.list : []);
    } catch (err) {
      console.log('option load failed', err);
    }
  };

  const setField = (key, value) => setForm((prev) => ({ ...prev, [key]: value }));

  const runSearch = async () => {
    if (!form.rptYm) {
      alert('보고년월을 선택하세요!');
      return;
    }
    setLoading(true);
    try {
      const res = await axios.post(
        '/re/api/data/makeList.do',
        toForm({
          rpt_Ym: form.rptYm,
          s_rpt_trty_dscd: form.rptTrtyDscd,
          s_cntry_cd: form.cntryCd,
          s_cntry_nm: form.cntryNm,
          trty_dscd: form.trtyDscd
        }),
        FORM
      );
      setRows(res.data && res.data.list ? res.data.list : []);
      setChecked([]);
    } catch (err) {
      console.log('makeList failed', err);
      setRows([]);
    } finally {
      setLoading(false);
      setSearched(true);
    }
  };

  const toggleCheck = (index) => {
    setChecked((prev) => (prev.includes(index) ? prev.filter((i) => i !== index) : [...prev, index]));
  };

  const changeClose = async (closeYn) => {
    if (!form.rptYm || !form.rptTrtyDscd) {
      alert('보고년월과 보고조약구분을 선택하세요!');
      return;
    }
    const label = closeYn === 'Y' ? '마감' : '마감해제';
    if (!window.confirm(`보고서 ${label}를 하시겠습니까?`)) return;
    try {
      const res = await axios.post(
        '/report/make/rprtClsnYnUpdateExecute.do',
        toForm({ rpt_Ym: form.rptYm, s_rpt_trty_dscd: form.rptTrtyDscd, rprtClsnYn: closeYn }),
        FORM
      );
      alert((res.data && res.data.resultMsg) || `${label} 처리되었습니다.`);
      runSearch();
    } catch (err) {
      alert(`${label} 처리 중 오류가 발생했습니다.`);
    }
  };

  const notYet = (name) => alert(`${name} 기능은 아직 연결되지 않았습니다.`);

  return (
    <div style={{ padding: '0px 8px 40px 8px', fontFamily: "'Malgun Gothic', 'Dotum', sans-serif" }}>

      {/* 검색영역 (레거시 searchWrap) */}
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
              <td style={TD_CELL}>
                <select style={{ ...CTRL, width: '110px' }} value={form.rptYm} onChange={(e) => setField('rptYm', e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {years.map((y, i) => (
                    <option key={i} value={pick(y, 'rpt_ym', 'rptYm')}>{pick(y, 'rpt_ym_nm', 'rptYmNm') || pick(y, 'rpt_ym', 'rptYm')}</option>
                  ))}
                </select>
              </td>
              <th style={TH_LABEL}>보고조약구분</th>
              <td style={TD_CELL}>
                <select style={{ ...CTRL, width: '110px' }} value={form.rptTrtyDscd} onChange={(e) => setField('rptTrtyDscd', e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {trtyOpts.map((c, i) => (
                    <option key={i} value={pick(c, 'code')}>{pick(c, 'cdName', 'cd_name')}</option>
                  ))}
                </select>
              </td>
              <th style={TH_LABEL}>대상국가</th>
              <td style={TD_CELL}>
                <input style={{ ...CTRL, width: '60px', background: '#f8fafc' }} value={form.cntryCd}
                  onChange={(e) => setField('cntryCd', e.target.value)} placeholder="코드" />
                <input style={{ ...CTRL, width: '110px', marginLeft: '4px' }} value={form.cntryNm}
                  onChange={(e) => setField('cntryNm', e.target.value)} placeholder="국가명" />
                <button type="button" onClick={() => setForm((p) => ({ ...p, cntryCd: '', cntryNm: '' }))}
                  style={{ marginLeft: '4px', padding: '2px 8px', fontSize: '11px', border: '1px solid #b8c1cc', background: '#e9edf3', color: '#444', cursor: 'pointer' }}>삭제</button>
              </td>
            </tr>
            <tr>
              <th style={TH_LABEL}>보고구분</th>
              <td style={TD_CELL}>
                <select style={{ ...CTRL, width: '110px' }} value={form.trtyDscd} onChange={(e) => setField('trtyDscd', e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {reportTrtyOpts.map((c, i) => (
                    <option key={i} value={pick(c, 'code')}>{pick(c, 'cdName', 'cd_name')}</option>
                  ))}
                </select>
              </td>
              <th style={TH_LABEL}>&nbsp;</th>
              <td style={TD_CELL}>&nbsp;</td>
              <th style={TH_LABEL}>&nbsp;</th>
              <td style={TD_CELL}>&nbsp;</td>
            </tr>
          </tbody>
        </table>

        <div style={{ whiteSpace: 'nowrap' }}>
          <button
            type="button"
            onClick={runSearch}
            disabled={loading}
            style={{ background: '#1d4f8c', color: '#fff', border: 'none', padding: '7px 20px', borderRadius: '2px', fontWeight: '700', fontSize: '12px', cursor: 'pointer' }}
          >
            {loading ? '조회중...' : '검색'}
          </button>
        </div>
      </div>

      {/* 버튼영역 */}
      <div style={{ display: 'flex', justifyContent: 'flex-end', marginBottom: '8px' }}>
        <button type="button" onClick={() => changeClose('Y')} style={ACT_BTN('#16a34a')}>마감</button>
        <button type="button" onClick={() => changeClose('N')} style={ACT_BTN('#dc2626')}>마감해제</button>
        <button type="button" onClick={() => notYet('보고서 생성')} style={ACT_BTN('#0ea5e9')}>보고서 생성</button>
        <button type="button" onClick={() => notYet('보고완료')} style={ACT_BTN('#0ea5e9')}>보고완료</button>
      </div>

      {/* 그리드 (2단 헤더) */}
      <div style={{ overflowX: 'auto', maxHeight: '600px', overflowY: 'auto', border: '1px solid #cbd5e1' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px' }}>
          <thead>
            <tr>
              <th style={{ ...G_TH, width: '36px' }} rowSpan={2}>&nbsp;</th>
              <th style={{ ...G_TH, width: '80px' }} rowSpan={2}>보고년월</th>
              <th style={{ ...G_TH, width: '90px' }} rowSpan={2}>보고조약<br />구분</th>
              <th style={{ ...G_TH, width: '80px' }} rowSpan={2}>국가코드</th>
              <th style={{ ...G_TH, width: '90px' }} rowSpan={2}>국가명</th>
              <th style={{ ...G_TH, width: '90px' }} rowSpan={2}>보고서</th>
              <th style={{ ...G_TH, width: '60px' }} rowSpan={2}>마감<br />여부</th>
              <th style={{ ...G_TH, width: '70px' }} rowSpan={2}>보고서<br />생성여부</th>
              <th style={{ ...G_TH, width: '70px' }} rowSpan={2}>보고완료</th>
              <th style={{ ...G_TH, background: '#e0f2fe', color: '#075985' }} colSpan={3}>개인</th>
              <th style={{ ...G_TH, background: '#fef3c7', color: '#92400e' }} colSpan={3}>법인</th>
            </tr>
            <tr>
              <th style={{ ...G_TH, background: '#f0f9ff' }}>고객수</th>
              <th style={{ ...G_TH, background: '#f0f9ff' }}>보고계좌수</th>
              <th style={{ ...G_TH, background: '#f0f9ff' }}>오류고객수</th>
              <th style={{ ...G_TH, background: '#fffbeb' }}>고객수</th>
              <th style={{ ...G_TH, background: '#fffbeb' }}>보고계좌수</th>
              <th style={{ ...G_TH, background: '#fffbeb' }}>오류고객수</th>
            </tr>
          </thead>
          <tbody>
            {rows.length === 0 ? (
              <tr>
                <td colSpan={15} style={{ padding: '30px', textAlign: 'center', color: '#94a3b8' }}>
                  {searched ? '해당 데이터가 없습니다.' : '검색 조건을 입력하고 검색하세요.'}
                </td>
              </tr>
            ) : (
              rows.map((row, index) => {
                const isTotal = pick(row, 'rpt_trty_dscd_nm') === '합계';
                const closed = pick(row, 'cls_yn') === 'N';
                return (
                  <tr key={index} style={{
                    background: isTotal ? '#eef2f7' : (index % 2 === 1 ? '#fafcff' : '#fff'),
                    fontWeight: isTotal ? '700' : '400'
                  }}>
                    <td style={G_TD}>
                      {!isTotal && (
                        <input type="checkbox" checked={checked.includes(index)} onChange={() => toggleCheck(index)} />
                      )}
                    </td>
                    <td style={G_TD}>{pick(row, 'rpt_ym')}</td>
                    <td style={G_TD}>{pick(row, 'rpt_trty_dscd_nm')}</td>
                    <td style={G_TD}>{pick(row, 'cntry_cd')}</td>
                    <td style={G_TD}>{pick(row, 'cntry_nm')}</td>
                    <td style={G_TD}>
                      {pick(row, 'act') === '-' ? '-' : (
                        <button
                          type="button"
                          onClick={() => notYet('보고서다운')}
                          style={{
                            background: closed ? '#e2e8f0' : '#7dd3fc',
                            color: closed ? '#94a3b8' : '#075985',
                            border: '1px solid #bae6fd',
                            padding: '2px 8px',
                            borderRadius: '2px',
                            fontSize: '11px',
                            cursor: 'pointer'
                          }}
                        >
                          보고서다운
                        </button>
                      )}
                    </td>
                    <td style={G_TD}>{pick(row, 'cls_yn')}</td>
                    <td style={G_TD}>{pick(row, 'rpt_crt_yn')}</td>
                    <td style={G_TD}>{pick(row, 'rpt_yn')}</td>
                    <td style={G_TD}>{pick(row, 'pnum1')}</td>
                    <td style={G_TD}>{pick(row, 'pnum2')}</td>
                    <td style={G_TD}>{pick(row, 'pnum3')}</td>
                    <td style={G_TD}>{pick(row, 'cnum1')}</td>
                    <td style={G_TD}>{pick(row, 'cnum2')}</td>
                    <td style={G_TD}>{pick(row, 'cnum3')}</td>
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
