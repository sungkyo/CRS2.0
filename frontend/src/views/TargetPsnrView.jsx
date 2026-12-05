/**
 * @screen
 * 화면 : 실사대상 > 개인 대상자 조회
 * 메뉴 : MENU_03_01
 * 레거시 URL : /target/psnr/list.do
 * 파일 : frontend/src/views/TargetPsnrView.jsx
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

const RO = { ...CTRL, background: '#f8fafc', color: '#334155' };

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

const H_TH = {
  padding: '7px 10px',
  background: '#f5f7fa',
  border: '1px solid #d8dee8',
  textAlign: 'left',
  fontWeight: 'bold',
  fontSize: '12px',
  color: '#333',
  whiteSpace: 'nowrap',
  width: '12%'
};

const H_TD = {
  padding: '6px 10px',
  border: '1px solid #d8dee8',
  fontSize: '12px',
  width: '20%'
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

const TABS = [
  { id: 'ddlg', name: '실사이력', cols: ['순번', '잔액기준일', '실사일', '실사내용', '실사결과', '실사지점명'], w: [60, 120, 120, 300, 100, 150] },
  { id: 'rpt', name: '보고이력', cols: ['순번', '잔액기준일', '보고일', '보고여부', '비고'], w: [60, 120, 120, 100, 300] },
  { id: 'cbc', name: '전산검색이력', cols: ['순번', '잔액기준일', '고객구분', '전산검색코드', '전산검색내용'], w: [60, 120, 100, 120, 300] },
  { id: 'acc', name: '계좌정보', cols: ['순번', '잔액기준일', '계좌번호', '상품코드', '상품명', '계좌생성일', '통화코드', '이자수익외화금액', '배당수익외화금액', '기타수익외화금액', '자산매각상환외화금액', '계좌외화잔액'], w: [60, 120, 140, 100, 150, 110, 80, 130, 130, 130, 150, 130] },
  { id: 'xcn', name: '실사제외신청이력', cols: ['순번', '잔액기준일', '사유', '신청일자', '승인일자', '상태'], w: [60, 120, 300, 100, 150, 100] }
];

export default function TargetPsnrView() {
  const [form, setForm] = useState({ rptYm: '202605', custNo: '', custNm: '', acNo: '' });
  const [years, setYears] = useState([]);
  const [cust, setCust] = useState(null);
  const [history, setHistory] = useState([]);
  const [tab, setTab] = useState('ddlg');
  const [loading, setLoading] = useState(false);
  const [searched, setSearched] = useState(false);

  useEffect(() => {
    (async () => {
      try {
        const res = await axios.post('/re/api/data/rptYmList.do', toForm({}), FORM);
        setYears(res.data && res.data.list ? res.data.list : []);
      } catch (err) {
        console.log('year load failed', err);
      }
    })();
  }, []);

  const setField = (key, value) => setForm((prev) => ({ ...prev, [key]: value }));

  // 실사대상 통합 조회에서 넘어온 값이 있으면 자동 조회
  useEffect(() => {
    try {
      const raw = sessionStorage.getItem('targetOpen');
      if (!raw) return;
      sessionStorage.removeItem('targetOpen');
      const info = JSON.parse(raw);
      if (info.rptYm) setForm((prev) => ({ ...prev, rptYm: info.rptYm }));
      if (info.custNo) setForm((prev) => ({ ...prev, custNo: info.custNo }));
      if (info.custNm) setForm((prev) => ({ ...prev, custNm: info.custNm }));
      if (info.acNo) setForm((prev) => ({ ...prev, acNo: info.acNo }));
      const payload = { rptYm: info.rptYm || '', custNo: info.custNo || '', custNm: info.custNm || '', acNo: info.acNo || '' };
      axios
        .post('/re/api/data/targetPsnrList.do', toForm(payload), FORM)
        .then((res) => {
          const list = res.data && res.data.list ? res.data.list : [];
          setCust(list.length > 0 ? list[0] : null);
          setHistory(list);
        })
        .catch(() => {})
        .finally(() => setSearched(true));
    } catch (e) {
      // 무시
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const runSearch = async () => {
    if (!form.custNo && !form.custNm && !form.acNo) {
      alert('고객명 또는 계좌번호를 입력해 주세요.');
      return;
    }
    setLoading(true);
    try {
      const res = await axios.post(
        '/re/api/data/targetPsnrList.do',
        toForm({ rptYm: form.rptYm, custNo: form.custNo, custNm: form.custNm, acNo: form.acNo }),
        FORM
      );
      const list = res.data && res.data.list ? res.data.list : [];
      if (list.length === 0) {
        alert('해당 고객이 존재 하지 않습니다.');
        setCust(null);
        setHistory([]);
        return;
      }
      setCust(list[0]);
      setHistory(list);
      setTab('ddlg');
    } catch (err) {
      console.log('targetPsnrList failed', err);
      setCust(null);
      setHistory([]);
    } finally {
      setLoading(false);
      setSearched(true);
    }
  };

  const clearCust = () => setForm((p) => ({ ...p, custNo: '', custNm: '', acNo: '' }));

  const tabRows = () => {
    if (!cust) return [];
    if (tab === 'ddlg') {
      return [[1, pick(cust, 'rmnd_bs_dt_nm'), pick(cust, 'ddlg_cplt_dt_nm'), '', pick(cust, 'ddlg_rsl_dscd_nm', 'ddlg_rsl_dscd'), pick(cust, 'ddlg_brch_nm')]];
    }
    if (tab === 'rpt') {
      return [[1, pick(cust, 'rmnd_bs_dt_nm'), pick(cust, 'rpt_ym'), pick(cust, 'rpt_obj_yn'), '']];
    }
    if (tab === 'cbc') {
      return [[1, pick(cust, 'rmnd_bs_dt_nm'), '개인', pick(cust, 'cbc_cnfm_dscd'), '']];
    }
    if (tab === 'acc') {
      return [[1, pick(cust, 'rmnd_bs_dt_nm'), pick(cust, 'acno'), '', '', '', pick(cust, 'crcd'),
        pick(cust, 'int_ern_frcr_amt'), pick(cust, 'dvd_ern_frcr_amt'), pick(cust, 'etc_ern_frcr_amt'),
        pick(cust, 'asst_sln_rdp_frcr_amt'), pick(cust, 'act_evl_frcr_rmnd')]];
    }
    return [[1, pick(cust, 'rmnd_bs_dt_nm'), '', pick(cust, 'xcn_rqs_dt_nm'), pick(cust, 'xcn_prcs_dt_nm'), pick(cust, 'xcn_rqs_stcd')]];
  };

  const currentTab = TABS.find((t) => t.id === tab) || TABS[0];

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
                <select style={{ ...CTRL, width: '100px' }} value={form.rptYm} onChange={(e) => setField('rptYm', e.target.value)}>
                  <option value="">:: 선택 ::</option>
                  {years.map((y, i) => (
                    <option key={i} value={pick(y, 'rpt_ym')}>{pick(y, 'rpt_ym_nm') || pick(y, 'rpt_ym')}</option>
                  ))}
                </select>
              </td>
              <th style={TH_LABEL}>고객번호</th>
              <td style={{ padding: '2px 10px 2px 0', whiteSpace: 'nowrap' }}>
                <input style={{ ...CTRL, width: '100px' }} value={form.custNo}
                  onChange={(e) => setField('custNo', e.target.value.replace(/[^0-9]/g, ''))}
                  onKeyDown={(e) => { if (e.key === 'Enter') runSearch(); }} title="고객번호" />
              </td>
              <th style={TH_LABEL}>고객명조회</th>
              <td style={{ padding: '2px 10px 2px 0', whiteSpace: 'nowrap' }}>
                <input style={{ ...CTRL, width: '100px' }} value={form.custNm}
                  onChange={(e) => setField('custNm', e.target.value)}
                  onKeyDown={(e) => { if (e.key === 'Enter') runSearch(); }} title="고객명" />
                <button type="button" onClick={runSearch}
                  style={{ background: '#e9edf3', border: '1px solid #b8c1cc', padding: '2px 6px', marginLeft: '4px', cursor: 'pointer' }}>🔍</button>
                <button type="button" onClick={clearCust}
                  style={{ background: '#e9edf3', border: '1px solid #b8c1cc', padding: '2px 8px', marginLeft: '4px', fontSize: '11px', cursor: 'pointer' }}>삭제</button>
              </td>
              <th style={TH_LABEL}>계좌번호조회</th>
              <td style={{ padding: '2px 10px 2px 0', whiteSpace: 'nowrap' }}>
                <input style={{ ...CTRL, width: '120px' }} value={form.acNo}
                  onChange={(e) => setField('acNo', e.target.value)}
                  onKeyDown={(e) => { if (e.key === 'Enter') runSearch(); }} title="계좌번호" />
                <button type="button" onClick={runSearch}
                  style={{ background: '#e9edf3', border: '1px solid #b8c1cc', padding: '2px 6px', marginLeft: '4px', cursor: 'pointer' }}>🔍</button>
                <button type="button" onClick={clearCust}
                  style={{ background: '#e9edf3', border: '1px solid #b8c1cc', padding: '2px 8px', marginLeft: '4px', fontSize: '11px', cursor: 'pointer' }}>삭제</button>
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

      {/* 기본정보 */}
      <div style={{ fontSize: '12px', fontWeight: 'bold', color: '#334155', margin: '0 0 6px 2px' }}>기본정보</div>
      <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px', marginBottom: '14px' }}>
        <tbody>
          <tr>
            <th style={H_TH}>고객구분</th>
            <td style={H_TD}><input style={{ ...RO, width: '100px' }} value={pick(cust || {}, 'nw_prx_yn_nm', 'nw_prx_yn')} readOnly /></td>
            <th style={H_TH}>국적</th>
            <td style={H_TD}>
              <input style={{ ...RO, width: '40px' }} value={pick(cust || {}, 'cntry_cd')} readOnly />
              <input style={{ ...RO, width: '100px', marginLeft: '4px' }} value={pick(cust || {}, 'cntry_cd_nm')} readOnly />
            </td>
            <th style={H_TH}>거주지국</th>
            <td style={H_TD}>
              <input style={{ ...RO, width: '40px' }} value={pick(cust || {}, 'res_cntry_cd')} readOnly />
              <input style={{ ...RO, width: '100px', marginLeft: '4px' }} value={pick(cust || {}, 'res_cntry_cd_nm')} readOnly />
            </td>
          </tr>
          <tr>
            <th style={H_TH}>생년월일</th>
            <td style={H_TD}><input style={{ ...RO, width: '100px' }} value={pick(cust || {}, 'birth_dt')} readOnly /></td>
            <th style={H_TH}>핸드폰번호</th>
            <td style={H_TD}><input style={{ ...RO, width: '120px' }} value={pick(cust || {}, 'mbl_no')} readOnly /></td>
            <th style={H_TH}>이메일주소</th>
            <td style={H_TD}><input style={{ ...RO, width: '180px' }} value={pick(cust || {}, 'email')} readOnly /></td>
          </tr>
          <tr>
            <th style={H_TH}>자택/본점 우편번호</th>
            <td style={H_TD}><input style={{ ...RO, width: '90px' }} value={pick(cust || {}, 'home_post')} readOnly /></td>
            <th style={H_TH}>자택/본점 주소</th>
            <td style={H_TD} colSpan={3}><input style={{ ...RO, width: '60%' }} value={pick(cust || {}, 'home_addr')} readOnly /></td>
          </tr>
          <tr>
            <th style={H_TH}>직장/사업장 우편번호</th>
            <td style={H_TD}><input style={{ ...RO, width: '90px' }} value="" readOnly /></td>
            <th style={H_TH}>직장/사업장 주소</th>
            <td style={H_TD} colSpan={3}><input style={{ ...RO, width: '60%' }} value="" readOnly /></td>
          </tr>
          <tr>
            <th style={H_TH}>금액구분</th>
            <td style={H_TD}><input style={{ ...RO, width: '100px' }} value={pick(cust || {}, 'act_amt_dscd_nm', 'act_amt_dscd')} readOnly /></td>
            <th style={H_TH}>실사할당지점</th>
            <td style={H_TD} colSpan={3}><input style={{ ...RO, width: '100px' }} value={pick(cust || {}, 'ddlg_brch_nm')} readOnly /></td>
          </tr>
        </tbody>
      </table>

      {/* 실사현황 */}
      <div style={{ fontSize: '12px', fontWeight: 'bold', color: '#334155', margin: '0 0 6px 2px' }}>실사현황</div>
      <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px', marginBottom: '18px' }}>
        <tbody>
          <tr>
            <th style={H_TH}>전산검색</th>
            <td style={H_TD}><input style={{ ...RO, width: '130px' }} value={pick(cust || {}, 'cbc_cnfm_dscd_nm', 'cbc_cnfm_dscd')} readOnly /></td>
            <th style={H_TH}>문서확인</th>
            <td style={H_TD}><input style={{ ...RO, width: '100px' }} value={pick(cust || {}, 'dcm_cnfm_dscd_nm', 'dcm_cnfm_dscd')} readOnly /></td>
            <th style={H_TH}>고객관계 관리자의견</th>
            <td style={H_TD}><input style={{ ...RO, width: '100px' }} value={pick(cust || {}, 'cust_rtl_opnn_dscd_nm', 'cust_rtl_opnn_dscd')} readOnly /></td>
          </tr>
          <tr>
            <th style={H_TH}>확인서</th>
            <td style={H_TD}><input style={{ ...RO, width: '100px' }} value={pick(cust || {}, 'cnwr_psn_dscd_nm', 'cnwr_psn_dscd')} readOnly /></td>
            <th style={H_TH}>실사완료여부</th>
            <td style={H_TD}><input style={{ ...RO, width: '100px' }} value={pick(cust || {}, 'ddlg_cplt_yn_nm', 'ddlg_cplt_yn')} readOnly /></td>
            <th style={H_TH}>실사제외신청상태</th>
            <td style={H_TD}><input style={{ ...RO, width: '100px' }} value={pick(cust || {}, 'xcn_rqs_stcd_nm', 'xcn_rqs_stcd')} readOnly /></td>
          </tr>
        </tbody>
      </table>

      {/* 탭 */}
      <div style={{ borderBottom: '2px solid #5AA0D6', display: 'flex', gap: '2px', marginBottom: '8px' }}>
        {TABS.map((t) => (
          <button
            key={t.id}
            type="button"
            onClick={() => setTab(t.id)}
            style={{
              padding: '6px 16px',
              border: '1px solid #cbd5e1',
              borderBottom: 'none',
              background: tab === t.id ? '#5AA0D6' : '#EBEEF5',
              color: tab === t.id ? '#fff' : '#333',
              fontWeight: '700',
              fontSize: '12px',
              cursor: 'pointer'
            }}
          >
            {t.name}
          </button>
        ))}
      </div>

      {/* 탭 그리드 */}
      <div style={{ overflowX: 'auto', border: '1px solid #cbd5e1' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px' }}>
          <thead>
            <tr>
              {currentTab.cols.map((c, i) => (
                <th key={i} style={{ ...G_TH, width: currentTab.w[i] ? currentTab.w[i] + 'px' : undefined }}>{c}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {!cust ? (
              <tr>
                <td colSpan={currentTab.cols.length} style={{ padding: '24px', textAlign: 'center', color: '#94a3b8' }}>
                  {searched ? '해당 데이터가 없습니다.' : '고객명 또는 계좌번호로 조회하세요.'}
                </td>
              </tr>
            ) : (
              tabRows().map((row, ri) => (
                <tr key={ri}>
                  {row.map((v, i) => (
                    <td key={i} style={G_TD}>{v}</td>
                  ))}
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
}
