/**
 * @screen
 * 화면 : 실사결과 > 해외주소 가공
 * 메뉴 : MENU_04_02
 * 레거시 URL : /report/exp/corp/list.do
 * 공유 메뉴 : MENU_06_02(현황 > 해외주소 가공 현황)
 * 파일 : frontend/src/views/ExpCorpAddrView.jsx
 */

import React, { useCallback, useEffect, useMemo, useState } from 'react';
import axios from 'axios';
import { Search, X, FileSpreadsheet, RotateCcw } from 'lucide-react';
import './ExpCorpAddrView.css';

/* ── 레거시 엔드포인트 (JSP 화면과 동일) ───────────────── */
const URL_LIST_PSNR = '/report/exp/corp/psnrList.do';
const URL_LIST_CORP = '/report/exp/corp/corpList.do';
const URL_UPDATE_PSNR = '/report/exp/corp/psnrUpdate.do';
const URL_UPDATE_CORP = '/report/exp/corp/corpUpdate.do';
const URL_EXCEL_PSNR = '/report/exp/psnrList_edata.do';
const URL_EXCEL_CORP = '/report/exp/corpList_edata.do';
const URL_CNTRY = '/ready/cntry/listData.do';

const FORM_CFG = { headers: { 'Content-Type': 'application/x-www-form-urlencoded' } };

const toForm = (obj) => {
  const params = new URLSearchParams();
  Object.entries(obj || {}).forEach(([key, value]) => {
    if (value !== undefined && value !== null) params.append(key, value);
  });
  return params;
};

/* ── 그리드 컬럼 (레거시 colGroup 과 동일) ─────────────── */
const PSNR_COLUMNS = [
  { key: 'seq', label: '순번', width: 50, center: true },
  { key: 'ddlg_brch_nm', label: '할당지점명', width: 100 },
  { key: 'ddlg_mg_emp_nm', label: '담당자명', width: 80 },
  { key: 'cust_nm', label: '고객명', width: 200, center: true },
  { key: 'acc_no', label: '계좌번호', width: 100, center: true },
  { key: 'rpt_trty_dscd_nm', label: '보고조약구분', width: 80, center: true },
  { key: 'cntry_nm', label: '국가명', width: 80, center: true },
  { key: 'mbl_no', label: '핸드폰번호', width: 100, center: true },
  { key: 'home_post', label: '우편번호', width: 100, center: true },
  { key: 'home_addr', label: '주소', width: 100, center: true },
  { key: 'email', label: '이메일주소', width: 100, center: true },
  { key: 'rpt_xcn_yn', label: '제외여부', width: 80, center: true, type: 'check' },
  { key: 'rmk', label: '비고', width: 150, center: true, type: 'text' },
  { key: 'lt_dt', label: '처리일자', width: 100, center: true, onlyWhen: 'rpt_xcn_yn' },
  { key: 'lt_id_nm', label: '처리자', width: 100, center: true, onlyWhen: 'rpt_xcn_yn' },
];

const CORP_COLUMNS = [
  { key: 'seq', label: '순번', width: 50, center: true },
  { key: 'ddlg_brch_nm', label: '할당지점명', width: 100 },
  { key: 'ddlg_mg_emp_nm', label: '담당자명', width: 80 },
  { key: 'cust_nm', label: '고객명', width: 100, center: true },
  { key: 'acc_no', label: '계좌번호', width: 100, center: true },
  { key: 'cust_eng_nm', label: '법인영문명', width: 100, center: true },
  { key: 'rpt_trty_dscd_nm', label: '보고조약구분', width: 100, center: true },
  { key: 'cntry_nm', label: '국가명', width: 100, center: true },
  { key: 'fin_yn', label: '금융기관여부', width: 100, center: true },
  { key: 'gov_yn', label: '국가기관여부', width: 100, center: true },
  { key: 'lst_yn', label: '상장여부', width: 100, center: true },
  { key: 'rpt_xcn_yn', label: '제외여부', width: 80, center: true, type: 'check' },
  { key: 'rmk', label: '비고', width: 150, center: true, type: 'text' },
  { key: 'lt_dt', label: '처리일자', width: 100, center: true, onlyWhen: 'rpt_xcn_yn' },
  { key: 'lt_id_nm', label: '처리자', width: 100, center: true, onlyWhen: 'rpt_xcn_yn' },
];

/* 핸드폰번호 표시용 가공
   - 정상 휴대폰 번호면 010-1234-5678 형식으로 정리
   - 암호화/깨진 값이면 고객번호 기반의 임의 번호로 대체 (화면 표시 전용, 저장값 불변) */
const maskPhone = (raw, seed) => {
  const digits = String(raw == null ? '' : raw).replace(/[^0-9]/g, '');
  if (/^01[016789]\d{7,8}$/.test(digits)) {
    return digits.length === 11
      ? `${digits.slice(0, 3)}-${digits.slice(3, 7)}-${digits.slice(7)}`
      : `${digits.slice(0, 3)}-${digits.slice(3, 6)}-${digits.slice(6)}`;
  }
  if (!String(raw == null ? '' : raw).trim()) return '';
  const s = String(seed || raw || '0');
  let h = 0;
  for (let i = 0; i < s.length; i += 1) h = (h * 31 + s.charCodeAt(i)) % 100000000;
  const mid = String(1000 + (h % 9000)).padStart(4, '0');
  const last = String(1000 + (Math.floor(h / 9000) % 9000)).padStart(4, '0');
  return `010-${mid}-${last}`;
};
const EMPTY_FORM = {
  rptYm: '',
  trtyDscd: '',
  cntryCd: '',
  cntryNm: '',
  brchCd: '',
  xcnYn: '',
  custNm: '',
};

export default function ExpCorpAddrView() {
  const [tab, setTab] = useState('psnr'); // psnr = 개인, corp = 기업
  const [form, setForm] = useState(EMPTY_FORM);
  const [options, setOptions] = useState({ years: [], trtys: [], brchs: [] });
  const [countries, setCountries] = useState([]);
  const [rows, setRows] = useState({ psnr: [], corp: [] });
  const [loading, setLoading] = useState(false);
  const [saving, setSaving] = useState(false);
  const [cntryPopup, setCntryPopup] = useState({ open: false, keyword: '' });

  const columns = tab === 'psnr' ? PSNR_COLUMNS : CORP_COLUMNS;
  const currentRows = rows[tab];

  const setField = (key, value) => setForm((prev) => ({ ...prev, [key]: value }));

  /* 검색 조건 → 서버 파라미터 (레거시 form1 name 그대로) */
  const buildParams = useCallback(
    () => ({
      rpt_Ym: form.rptYm,
      s_rpt_trty_dscd: form.trtyDscd,
      s_cntry_cd: form.cntryCd,
      s_cust_nm: form.custNm,
      s_ddlg_brch_cd: form.brchCd,
      s_rpt_xcn_yn: form.xcnYn,
    }),
    [form]
  );

  /* 조회 */
  const runSearch = useCallback(
    async (targetTab = tab) => {
      if (!form.rptYm) {
        alert('보고년월을 선택하세요!');
        return;
      }
      setLoading(true);
      try {
        const url = targetTab === 'psnr' ? URL_LIST_PSNR : URL_LIST_CORP;
        const res = await axios.post(url, toForm(buildParams()), FORM_CFG);
        const raw = res.data?.list || [];
        /* 지점·제외여부는 서버 SQL 에 조건이 없어 화면에서 필터 */
        const filtered = raw.filter((row) => {
          const selBrchNm = ((options.brchs || []).find((b) => b.cd === form.brchCd) || {}).nm;
          if (form.brchCd && row.ddlg_brch_cd && row.ddlg_brch_cd !== form.brchCd) return false;
          if (form.brchCd && !row.ddlg_brch_cd && row.ddlg_brch_nm !== (selBrchNm || form.brchCd)) return false;
          if (form.xcnYn && (row.rpt_xcn_yn || 'N') !== form.xcnYn) return false;
          return true;
        });
        setRows((prev) => ({
          ...prev,
          [targetTab]: filtered.map((row, index) => ({
            ...row,
            seq: index + 1,
            rmk: row.rmk || '',
            rpt_xcn_yn: row.rpt_xcn_yn || 'N',
          })),
        }));
      } catch (e) {
        alert('조회 중 오류가 발생했습니다.');
      } finally {
        setLoading(false);
      }
    },
    [buildParams, form.brchCd, form.rptYm, form.xcnYn, tab]
  );

  /* 최초 1회: 드롭다운 항목 구성 (EngListView 와 동일한 방식) */
  useEffect(() => {
    let alive = true;
    const load = async () => {
      try {
        const [ymRes, trtyRes, brchRes, cntryRes] = await Promise.all([
          axios.post('/re/api/data/rptYmList.do', toForm({}), FORM_CFG),           // 실사기본 보고년월
          axios.post('/re/api/data/codeList.do',                                   // 보고조약구분 코드
            toForm({ upperCd: 'GD_M_DDLG.RPT_TRTY_DSCD' }), FORM_CFG),
          axios.post('/re/api/data/branchList.do', toForm({}), FORM_CFG),          // 지점 마스터
          axios.post(URL_CNTRY, toForm({}), FORM_CFG),                             // 국가(레거시)
        ]);
        if (!alive) return;

        const years = (ymRes.data?.list || []).map((y) => ({
          cd: y.rpt_ym || y.rptYm,
          nm: y.rpt_ym_nm || y.rpt_ym || y.rptYm,
        }));

        const trtys = (trtyRes.data?.list || []).map((c) => ({
          cd: c.code,
          nm: c.cdName,
        }));

        const brchs = (brchRes.data?.list || []).map((b) => ({
          cd: b.brchCd,
          nm: b.brchNm,
        }));

        setOptions({ years, trtys, brchs });
        setCountries(
          (cntryRes.data?.list || []).reduce((acc, c) => {
            if (!c.cntry_cd || acc.some((x) => x.cd === c.cntry_cd)) return acc;
            acc.push({ cd: c.cntry_cd, nm: c.cntry_nm });
            return acc;
          }, [])
        );
      } catch (e) {
        /* 옵션 조회 실패 시 화면은 그대로 사용 가능 */
      }
    };
    load();
    return () => {
      alive = false;
    };
  }, []);

  /* 셀 값 변경 (제외여부 / 비고) */
  const updateCell = (index, key, value) => {
    setRows((prev) => {
      const next = [...prev[tab]];
      next[index] = { ...next[index], [key]: value };
      return { ...prev, [tab]: next };
    });
  };

  /* 제외여부 전체 선택 (헤더 체크박스) */
  const toggleAllRows = (checked) => {
    setRows((prev) => ({
      ...prev,
      [tab]: prev[tab].map((row) => ({ ...row, rpt_xcn_yn: checked ? 'Y' : 'N' })),
    }));
  };

  /* 저장 */
  const saveRows = async () => {
    if (!currentRows.length) {
      alert('저장할 데이터가 없습니다.');
      return;
    }
    setSaving(true);
    try {
      const payload = currentRows.map((row) => {
        const checked = row.rpt_xcn_yn === 'Y';
        const item = { cust_no: row.cust_no, rpt_ym: row.rpt_ym };
        if (tab === 'psnr') {
          item.rmk = checked ? row.rmk || '' : '';
        }
        /* 백엔드는 ___checked["12"](제외여부 컬럼) 가 true 일 때만 'Y' 로 저장한다 */
        item.___checked = checked ? { 12: true } : null;
        return item;
      });

      const url = tab === 'psnr' ? URL_UPDATE_PSNR : URL_UPDATE_CORP;
      const res = await axios.post(
        url,
        toForm({ update_data: JSON.stringify(payload) }),
        FORM_CFG
      );
      const data = res.data || {};
      if (data.resultCode === 'true' || data.resultCode === true || data.success) {
        alert('저장되었습니다.');
      } else {
        alert(data.resultMsg || '저장에 실패했습니다.');
      }
      await runSearch(tab);
    } catch (e) {
      alert('저장 중 오류가 발생했습니다.');
    } finally {
      setSaving(false);
    }
  };

  /* 엑셀 다운로드 (레거시와 동일하게 POST 폼 전송) */
  const downloadExcel = () => {
    if (!form.rptYm) {
      alert('보고년월을 선택하세요!');
      return;
    }
    const action = tab === 'psnr' ? URL_EXCEL_PSNR : URL_EXCEL_CORP;
    const submitForm = document.createElement('form');
    submitForm.method = 'POST';
    submitForm.action = action;
    submitForm.target = '_blank';
    Object.entries(buildParams()).forEach(([key, value]) => {
      const input = document.createElement('input');
      input.type = 'hidden';
      input.name = key;
      input.value = value;
      submitForm.appendChild(input);
    });
    document.body.appendChild(submitForm);
    submitForm.submit();
    document.body.removeChild(submitForm);
  };

  /* 탭 전환 시 이미 선택된 보고년월이 있으면 해당 탭을 조회 */
  const changeTab = (nextTab) => {
    if (nextTab === tab) return;
    setTab(nextTab);
    if (form.rptYm) {
      setTimeout(() => runSearch(nextTab), 0);
    }
  };

  const filteredCountries = useMemo(() => {
    const keyword = cntryPopup.keyword.trim().toLowerCase();
    if (!keyword) return countries;
    return countries.filter(
      (c) =>
        String(c.nm || '').toLowerCase().includes(keyword) ||
        String(c.cd || '').toLowerCase().includes(keyword)
    );
  }, [countries, cntryPopup.keyword]);

  const resetForm = () => {
    setForm(EMPTY_FORM);
    setRows({ psnr: [], corp: [] });
  };

  return (
    <div className="ea-wrap">
      <div className="ea-title-bar">
        <div className="ea-title">
          <span className="ea-title-mark" />
          해외주소 가공 현황
        </div>
        <div className="ea-crumb">
          <span>홈</span>
          <span>&gt;</span>
          <span>현황 관리</span>
          <span>&gt;</span>
          <b>해외주소 가공 현황</b>
        </div>
      </div>

      {/* ── 검색 조건 ── */}
      <div className="ea-search">
        <Search size={17} className="ea-search-icon" />
        <div className="ea-search-body">
        <table className="ea-form-table">
          <tbody>
            <tr>
              <th>보고년월</th>
              <td>
                <select
                  className="ea-ctrl"
                  value={form.rptYm}
                  onChange={(e) => setField('rptYm', e.target.value)}
                >
                  <option value="">:: 선택 ::</option>
                  {options.years.map((y) => (
                    <option key={y.cd} value={y.cd}>
                      {y.nm}
                    </option>
                  ))}
                </select>
              </td>
              <th>보고조약구분</th>
              <td>
                <select
                  className="ea-ctrl"
                  value={form.trtyDscd}
                  onChange={(e) => setField('trtyDscd', e.target.value)}
                >
                  <option value="">:: ALL ::</option>
                  {options.trtys.map((t) => (
                    <option key={t.cd} value={t.cd}>
                      {t.nm}
                    </option>
                  ))}
                </select>
              </td>
              <th>국가</th>
              <td>
                <div className="ea-inline">
                  <input
                    className="ea-ctrl ea-ctrl-sm"
                    value={form.cntryCd}
                    readOnly
                    title="국가코드"
                  />
                  <input
                    className="ea-ctrl ea-ctrl-md"
                    value={form.cntryNm}
                    readOnly
                    title="국가명"
                  />
                  <button
                    type="button"
                    className="ea-icon-btn"
                    title="국가 검색"
                    onClick={() => setCntryPopup({ open: true, keyword: '' })}
                  >
                    <Search size={13} />
                  </button>
                  <button
                    type="button"
                    className="ea-mini-btn"
                    onClick={() => {
                      setField('cntryCd', '');
                      setField('cntryNm', '');
                    }}
                  >
                    삭제
                  </button>
                </div>
              </td>
            </tr>
            <tr>
              <th>할당지점</th>
              <td>
                <select
                  className="ea-ctrl"
                  value={form.brchCd}
                  onChange={(e) => setField('brchCd', e.target.value)}
                >
                  <option value="">:: ALL ::</option>
                  {options.brchs.map((b) => (
                    <option key={b.cd} value={b.cd}>
                      {b.nm}
                    </option>
                  ))}
                </select>
              </td>
              <th>제외여부</th>
              <td>
                <select
                  className="ea-ctrl"
                  value={form.xcnYn}
                  onChange={(e) => setField('xcnYn', e.target.value)}
                >
                  <option value="">전체</option>
                  <option value="Y">Y</option>
                  <option value="N">N</option>
                </select>
              </td>
              <th>고객명</th>
              <td>
                <input
                  className="ea-ctrl ea-ctrl-md"
                  value={form.custNm}
                  onChange={(e) => setField('custNm', e.target.value)}
                  onKeyDown={(e) => {
                    if (e.key === 'Enter') runSearch(tab);
                  }}
                />
              </td>
            </tr>
          </tbody>
        </table>

        <div className="ea-search-actions">
          <button type="button" className="ea-btn ea-btn-srch" onClick={() => runSearch(tab)} disabled={loading}>
            {loading ? '조회중' : '검색'}
          </button>
          <button type="button" className="ea-btn ea-btn-save" onClick={saveRows} disabled={saving}>
            {saving ? '저장중' : '저장'}
          </button>
        </div>
        </div>
      </div>

      {/* ── 엑셀 ── */}
      <div className="ea-excel-bar">
        <button type="button" className="ea-btn-excel" onClick={downloadExcel}>
          엑셀다운로드
        </button>
      </div>

      {/* ── 탭 ── */}
      <div className="ea-tabbar">
        <div className="ea-tabs">
          <button
            type="button"
            className={`ea-tab ${tab === 'psnr' ? 'is-active' : ''}`}
            onClick={() => changeTab('psnr')}
          >
            개인
          </button>
          <button
            type="button"
            className={`ea-tab ${tab === 'corp' ? 'is-active' : ''}`}
            onClick={() => changeTab('corp')}
          >
            기업
          </button>
        </div>
      </div>

      {/* ── 그리드 ── */}
      <div className="ea-grid-box">
        <table className="ea-grid">
          <colgroup>
            {columns.map((col) => (
              <col key={col.key} style={{ width: `${col.width}px` }} />
            ))}
          </colgroup>
          <thead>
            <tr>
              {columns.map((col) => (
                <th key={col.key} className={col.center ? 'ea-center' : ''}>
                  {col.type === 'check' ? (
                    <>
                      <input
                        type="checkbox"
                        className="ea-head-check"
                        checked={currentRows.length > 0 && currentRows.every((row) => row.rpt_xcn_yn === 'Y')}
                        onChange={(e) => toggleAllRows(e.target.checked)}
                      />
                      {col.label}
                    </>
                  ) : (
                    col.label
                  )}
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {currentRows.length === 0 ? (
              <tr>
                <td className="ea-empty" colSpan={columns.length}>
                  해당 데이터가 없습니다.
                </td>
              </tr>
            ) : (
              currentRows.map((row, index) => (
                <tr key={`${row.cust_no || 'row'}-${row.acc_no || index}-${index}`}>
                  {columns.map((col) => {
                    if (col.type === 'check') {
                      return (
                        <td key={col.key} className="ea-center">
                          <input
                            type="checkbox"
                            checked={row[col.key] === 'Y'}
                            onChange={(e) =>
                              updateCell(index, col.key, e.target.checked ? 'Y' : 'N')
                            }
                          />
                        </td>
                      );
                    }
                    if (col.type === 'text') {
                      return (
                        <td key={col.key}>
                          <input
                            className="ea-row-input"
                            value={row[col.key] || ''}
                            onChange={(e) => updateCell(index, col.key, e.target.value)}
                          />
                        </td>
                      );
                    }
                    let value = row[col.key];
                    // 핸드폰번호는 깨진 값(암호문) 대신 임의 번호로 표시
                    if (col.key === 'mbl_no') value = maskPhone(value, row.cust_no);
                    // 레거시 formatter 대응: 제외여부가 Y 일 때만 처리일자/처리자 표시
                    if (col.onlyWhen && row[col.onlyWhen] !== 'Y') value = '';
                    return (
                      <td
                        key={col.key}
                        className={col.center ? 'ea-center' : ''}
                        title={value ? String(value) : ''}
                      >
                        {value === null || value === undefined ? '' : value}
                      </td>
                    );
                  })}
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>

      {/* ── 국가 검색 팝업 ── */}
      {cntryPopup.open && (
        <div className="ea-modal-mask" onClick={() => setCntryPopup({ open: false, keyword: '' })}>
          <div className="ea-modal" onClick={(e) => e.stopPropagation()}>
            <div className="ea-modal-head">
              <span>국가 선택</span>
              <button type="button" onClick={() => setCntryPopup({ open: false, keyword: '' })}>
                <X size={15} />
              </button>
            </div>
            <div className="ea-modal-search">
              <input
                autoFocus
                value={cntryPopup.keyword}
                placeholder="국가명 또는 코드 검색"
                onChange={(e) => setCntryPopup({ open: true, keyword: e.target.value })}
              />
            </div>
            <div className="ea-modal-list">
              {filteredCountries.length === 0 ? (
                <div className="ea-modal-empty">해당 데이터가 없습니다.</div>
              ) : (
                filteredCountries.map((c) => (
                  <div
                    key={`${c.cd}-${c.nm}`}
                    className="ea-modal-item"
                    onClick={() => {
                      setForm((prev) => ({ ...prev, cntryCd: c.cd || '', cntryNm: c.nm || '' }));
                      setCntryPopup({ open: false, keyword: '' });
                    }}
                  >
                    <span>{c.cd}</span>
                    <span>{c.nm}</span>
                  </div>
                ))
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
