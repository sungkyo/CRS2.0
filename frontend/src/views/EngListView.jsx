/**
 * @screen
 * 화면 : 실사결과 > 실사결과 영문주소 조회
 * 메뉴 : MENU_04_01
 * 레거시 URL : /report/eng/list.do
 * 공유 메뉴 : MENU_06_01(현황 > 영문 주소 변환 현황)
 * 파일 : frontend/src/views/EngListView.jsx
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
  padding: '7px 6px',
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
  padding: '7px 6px',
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

/* 수정 팝업 스타일 */
const EDIT_TH = {
  padding: '7px 8px',
  textAlign: 'left',
  fontWeight: '700',
  fontSize: '12px',
  color: '#333',
  background: '#f5f7fa',
  border: '1px solid #d8dee8',
  whiteSpace: 'nowrap'
};

const EDIT_TD = {
  padding: '6px 8px',
  border: '1px solid #d8dee8',
  fontSize: '12px'
};

const EDIT_INPUT = {
  height: '24px',
  width: '80%',
  border: '1px solid #cbd5e1',
  borderRadius: '2px',
  padding: '0 6px',
  fontSize: '12px',
  outline: 'none'
};

const EDIT_SUB_BTN = {
  marginLeft: '4px',
  padding: '2px 8px',
  fontSize: '11px',
  border: '1px solid #b8c1cc',
  background: '#e9edf3',
  color: '#333',
  cursor: 'pointer',
  verticalAlign: 'middle'
};

export default function EngListView() {
  const [tab, setTab] = useState('psnr'); // psnr = 개인, corp = 법인
  const [form, setForm] = useState({
    rptYm: '',
    rptTrtyDscd: '',
    cntryCd: '',
    cntryNm: '',
    brchCd: '',
    custNo: '',
    custNm: ''
  });

  const [years, setYears] = useState([]);
  const [trtyOpts, setTrtyOpts] = useState([]);
  const [brchOpts, setBrchOpts] = useState([]);

  const [rows, setRows] = useState({ psnr: [], corp: [] });
  const [checked, setChecked] = useState({ psnr: [], corp: [] });
  const [loading, setLoading] = useState(false);
  const [searched, setSearched] = useState(false);
  const [edit, setEdit] = useState({ open: false, kind: 'psnr' });
  const [validYn, setValidYn] = useState(false);
  const [cntryPopup, setCntryPopup] = useState(false);

  // 레거시 국가검색 팝업(/mng/common/search_nation_page.do)이 호출하는 콜백
  useEffect(() => {
    window.goSelectNation = (item) => {
      const cd = item && (item.cntryCd || item.CNTRY_CD || item.code || item.CODE);
      const nm = item && (item.cntryCdNm || item.CNTRY_CD_NM || item.cdName || item.CD_NAME);

      setEdit((prev) => (prev.open ? { ...prev, adrCntryCd: cd || '', adrCntryNm: nm || '' } : prev));
      setForm((prev) => ({ ...prev, cntryCd: cd || '', cntryNm: nm || '' }));
      setCntryPopup(false);
    };
    return () => { delete window.goSelectNation; };
  }, []);

  useEffect(() => {
    if (!cntryPopup) return;
    const f = document.createElement('form');
    f.method = 'POST';
    f.action = '/mng/common/search_nation_page.do';
    f.target = 'cntrySearchFrame';
    const input = document.createElement('input');
    input.type = 'hidden';
    input.name = 'modal_name';
    input.value = 'comCntryModal';
    f.appendChild(input);
    document.body.appendChild(f);
    f.submit();
    document.body.removeChild(f);
  }, [cntryPopup]);

  useEffect(() => {
    loadOptions();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const loadOptions = async () => {
    try {
      const [ymRes, trtyRes, brchRes] = await Promise.all([
        axios.post('/re/api/data/rptYmList.do', toForm({}), FORM),
        axios.post('/re/api/data/codeList.do', toForm({ upperCd: 'GD_M_DDLG.RPT_TRTY_DSCD' }), FORM),
        axios.post('/re/api/data/branchList.do', toForm({}), FORM)
      ]);
      setYears(ymRes.data && ymRes.data.list ? ymRes.data.list : []);
      setTrtyOpts(trtyRes.data && trtyRes.data.list ? trtyRes.data.list : []);
      setBrchOpts(brchRes.data && brchRes.data.list ? brchRes.data.list : []);
    } catch (err) {
      console.log('option load failed', err);
    }
  };

  const setField = (key, value) => setForm((prev) => ({ ...prev, [key]: value }));

  const buildParams = () => ({
    rpt_Ym: form.rptYm,
    s_rpt_trty_dscd: form.rptTrtyDscd,
    s_cntry_cd: form.cntryCd,
    s_cntry_nm: form.cntryNm,
    s_brch_cd: form.brchCd,
    s_cust_no: form.custNo,
    s_cust_nm: form.custNm,
    chkValidYn: validYn ? 'Y' : '',
    pageNum: 1
  });

  const runSearch = async () => {
    setLoading(true);
    try {
      const [psnrRes, corpRes] = await Promise.all([
        axios.post('/report/eng/psnrList.do', toForm({ ...buildParams(), custKnd: '01' }), FORM),
        axios.post('/report/eng/corpList.do', toForm({ ...buildParams(), custKnd: '02' }), FORM)
      ]);
      setRows({
        psnr: psnrRes.data && psnrRes.data.list ? psnrRes.data.list : [],
        corp: corpRes.data && corpRes.data.list ? corpRes.data.list : []
      });
      setChecked({ psnr: [], corp: [] });
    } catch (err) {
      console.log('engList failed', err);
      setRows({ psnr: [], corp: [] });
    } finally {
      setLoading(false);
      setSearched(true);
    }
  };

  const currentRows = rows[tab] || [];
  const currentChecked = checked[tab] || [];

  const toggleCheck = (index) => {
    setChecked((prev) => {
      const list = prev[tab] || [];
      return {
        ...prev,
        [tab]: list.includes(index) ? list.filter((i) => i !== index) : [...list, index]
      };
    });
  };

  // 헤더 체크박스: 전체 선택 / 전체 해제
  const toggleAllCheck = (on) => {
    setChecked((prev) => ({
      ...prev,
      [tab]: on ? currentRows.map((_, i) => i) : []
    }));
  };

  // 영문주소 변환 / 정렬 변환
  const convertEng = async (act) => {
    const target = currentChecked.map((i) => currentRows[i]).filter(Boolean);
    if (target.length < 1) {
      alert('선택 대상이 없습니다!');
      return;
    }
    if (!window.confirm(act === 'convert' ? '선택한 건의 영문주소를 변환하시겠습니까?' : '선택한 건을 정렬 변환하시겠습니까?')) return;

    try {
      const res = await axios.post(
        '/report/acno/convertEngArry.do',
        toForm({ ...buildParams(), act, update_data: JSON.stringify(target) }),
        FORM
      );
      if (res.data && res.data.resultCode === 'true') {
        alert('처리되었습니다.');
        runSearch();
      } else {
        alert(res.data && res.data.resultMsg ? res.data.resultMsg : '처리에 실패했습니다.');
      }
    } catch (err) {
      alert('처리 중 오류가 발생했습니다.');
    }
  };

  // 엑셀 다운로드
  const downloadExcel = () => {
    if (currentRows.length < 1) {
      alert('데이터가 없습니다!');
      return;
    }
    const f = document.createElement('form');
    f.method = 'POST';
    f.action = tab === 'psnr' ? '/report/eng/psnrList_edata.do' : '/report/eng/corpList_edata.do';
    const data = { ...buildParams(), rptYm: form.rptYm, custKnd: tab === 'psnr' ? '01' : '02' };
    Object.keys(data).forEach((k) => {
      const input = document.createElement('input');
      input.type = 'hidden';
      input.name = k;
      input.value = data[k] == null ? '' : data[k];
      f.appendChild(input);
    });
    document.body.appendChild(f);
    f.submit();
    document.body.removeChild(f);
  };

  // 고객번호/계좌번호 클릭 → 수정 팝업(React)
  const openUpdate = async (row) => {
    const isCorp = ['02','2'].includes(String(pick(row, 'cust_knd'))) || tab === 'corp';
    const base = {
      open: true,
      kind: isCorp ? 'corp' : 'psnr',
      custNo: pick(row, 'cust_no'),
      accNo: pick(row, 'ac_no', 'acc_no'),
      custNm: pick(row, 'cust_nm'),
      custFsNm: pick(row, 'cust_fs_nm'),
      custLsNm: pick(row, 'cust_ls_nm'),
      custEngNm: pick(row, 'cust_eng_nm'),
      osaAdr: pick(row, 'osa_adr'),
      adrCntryCd: pick(row, 'osa_adr_cntry_cd'),
      adrCntryNm: pick(row, 'osa_adr_cntry_nm'),
      birthDt: pick(row, 'birth_dt'),
      tinNo: pick(row, 'tin_no'),
      rptYm: pick(row, 'rpt_ym'),
      rptTrtyDscd: pick(row, 'rpt_trty_dscd'),
      cntryCd: pick(row, 'cntry_cd')
    };

    // React 전용 API 에서 팝업 데이터를 조회한다. 없으면 안내만 하고 열지 않는다.
    try {
      const res = await axios.post(
        '/re/api/data/engPopup.do',
        toForm({
          rptYm: base.rptYm,
          rptTrtyDscd: base.rptTrtyDscd,
          cntryCd: base.cntryCd,
          custNo: base.custNo,
          custKnd: isCorp ? '02' : '01'
        }),
        FORM
      );
      const list = res.data && res.data.list ? res.data.list : [];
      if (list.length === 0) {
        alert((res.data && res.data.message) || '해당 고객의 실사결과 정보를 찾을 수 없습니다.');
        return;
      }
      const d = list[0];
      setEdit({
        ...base,
        custNm: d.custNm || base.custNm,
        custFsNm: d.custFsNm || base.custFsNm,
        custLsNm: d.custLsNm || base.custLsNm,
        custEngNm: d.custEngNm || base.custEngNm,
        osaAdr: d.osaAdr || base.osaAdr,
        adrCntryCd: d.osaAdrCntryCd || base.adrCntryCd,
        birthDt: d.birthDt || base.birthDt,
        tinNo: d.tinNo || base.tinNo
      });
    } catch (err) {
      alert('팝업 데이터를 조회하지 못했습니다.');
    }
  };

  const setEditField = (key, value) => setEdit((prev) => ({ ...prev, [key]: value }));

  // 영문변환 (한글 → 영문) : 레거시 convert_hangultoeng.do
  const convertHangul = async (field) => {
    const value = edit[field];
    if (!value) {
      alert('변환할 내용을 입력하세요.');
      return;
    }
    try {
      const res = await axios.post(
        '/mng/common/convert_hangultoeng.do',
        toForm({ [`_eng_${field}`]: value }),
        FORM
      );
      const data = res.data || {};
      const converted = data[`_eng_${field}`];
      if (converted) {
        setEditField(field, converted);
      } else {
        alert('변환 결과가 없습니다.');
      }
    } catch (err) {
      alert('서버접속이 원활 하지 않습니다!');
    }
  };

  // 저장
  const saveEdit = async () => {
    if (edit.kind === 'psnr') {
      if (!edit.custFsNm) { alert('영문이름(FirstName)을 입력하세요!'); return; }
      if (!edit.custLsNm) { alert('영문이름(LastName)을 입력하세요!'); return; }
    } else {
      if (!edit.custNm) { alert('법인명을 입력하세요!'); return; }
      if (!edit.custEngNm) { alert('영문법인명을 입력하세요!'); return; }
    }
    if (!edit.adrCntryCd) { alert('영문주소국가를 선택하세요!'); return; }
    if (!edit.osaAdr) { alert('영문주소를 입력하세요!'); return; }
    if (edit.kind === 'psnr' && !edit.birthDt) { alert('생년월일을 입력하세요!'); return; }

    const payload = {
      pageNum: 1,
      rptYm: edit.rptYm,
      rptTrtyDscd: edit.rptTrtyDscd,
      cntryCd: edit.cntryCd,
      custNo: edit.custNo,
      accNo: edit.accNo,
      acc_no: edit.accNo,
      s_cntry_cd: edit.adrCntryCd,
      s_cntry_nm: edit.adrCntryNm,
      s_cntry_nm1: edit.adrCntryNm,
      osaAdr: edit.osaAdr,
      tinNO: edit.tinNo
    };
    if (edit.kind === 'psnr') {
      payload.custFsNm = edit.custFsNm;
      payload.custLsNm = edit.custLsNm;
      payload.birthDt = edit.birthDt;
    } else {
      payload.custNm = edit.custNm;
      payload.custEngNm = edit.custEngNm;
    }

    const url = edit.kind === 'psnr' ? '/report/eng/psnrUpdateExecute.do' : '/report/eng/corpUpdateExecute.do';
    try {
      const res = await axios.post(url, toForm(payload), FORM);
      if (res.data && res.data.resultCode === 'true') {
        alert(res.data.resultMsg || '저장되었습니다.');
        setEdit({ open: false, kind: 'psnr' });
        runSearch();
      } else {
        alert((res.data && res.data.resultMsg) || '저장에 실패했습니다.');
      }
    } catch (err) {
      alert('저장 중 오류가 발생했습니다.');
    }
  };

  // 순번: 서버 rn 값이 항상 1로 내려와 화면에서 순차 번호를 매긴다
  const numCell = (row, index) => index + 1;
  const clickable = (text, row) => (
    <button
      type="button"
      onClick={() => openUpdate(row)}
      style={{ background: 'none', border: 'none', padding: 0, color: '#1d4ed8', fontSize: '12px', textDecoration: 'underline', cursor: 'pointer' }}
    >
      {text}
    </button>
  );

  return (
    <div style={{ padding: '0px 8px 40px 8px', fontFamily: "'Malgun Gothic', 'Dotum', sans-serif" }}>

      {/* 검색영역 (레거시 div.searchWrap 스타일) */}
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
        <div>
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
                <th style={TH_LABEL}>국가</th>
                <td style={TD_CELL}>
                  <input style={{ ...CTRL, width: '70px', background: '#f8fafc' }} value={form.cntryCd} readOnly />
                  <input style={{ ...CTRL, width: '130px', marginLeft: '4px' }} value={form.cntryNm} onChange={(e) => setField('cntryNm', e.target.value)} />
                  <img
                    src="/images/common/btn_search.gif"
                    alt="국가검색"
                    onClick={() => setCntryPopup(true)}
                    style={{ marginLeft: '4px', verticalAlign: 'middle', cursor: 'pointer' }}
                  />
                  <button type="button" onClick={() => setForm((p) => ({ ...p, cntryCd: '', cntryNm: '' }))}
                    style={{ marginLeft: '4px', padding: '2px 8px', fontSize: '11px', border: '1px solid #b8c1cc', background: '#e9edf3', color: '#444', cursor: 'pointer', verticalAlign: 'middle' }}>삭제</button>
                </td>
                <th style={TH_LABEL}>유효값 체크</th>
                <td style={TD_CELL}>
                  <input
                    type="checkbox"
                    checked={validYn}
                    onChange={(e) => {
                      const on = e.target.checked;
                      setValidYn(on);
                      if (on) {
                        alert('유효값은 \n이름 2글자 이하 또는 공백(개인 FirstName LastName 포함)'
                          + ' \n영문주소 10글자 이하 와 주소첫글자 숫자'
                          + ' \n납세번호 4글자 이하 '
                          + ' \n한글(이름,주소)포함 고객 데이타만을 찾습니다');
                      }
                    }}
                  />
                </td>
              </tr>
              <tr>
                <th style={TH_LABEL}>관리지점</th>
                <td style={TD_CELL}>
                  <select style={{ ...CTRL, width: '130px' }} value={form.brchCd} onChange={(e) => setField('brchCd', e.target.value)}>
                    <option value="">:: ALL ::</option>
                    {brchOpts.map((b, i) => (
                      <option key={i} value={pick(b, 'brchCd', 'brch_cd')}>{pick(b, 'brchNm', 'brch_nm')}</option>
                    ))}
                  </select>
                </td>
                <th style={TH_LABEL}>고객번호</th>
                <td style={TD_CELL}>
                  <input
                    style={{ ...CTRL, width: '110px' }}
                    value={form.custNo}
                    onChange={(e) => setField('custNo', e.target.value.replace(/[^0-9]/g, ''))}
                  />
                </td>
                <th style={TH_LABEL}>고객명</th>
                <td style={{ ...TD_CELL, borderRight: 'none' }}>
                  <input style={{ ...CTRL, width: '130px' }} value={form.custNm} onChange={(e) => setField('custNm', e.target.value)}
                    onKeyDown={(e) => { if (e.key === 'Enter') runSearch(); }} />
                </td>
              </tr>
            </tbody>
          </table>
        </div>

        {/* 검색 버튼 (레거시: box 우측 세로중앙) */}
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
        <button type="button" onClick={() => convertEng('convert')} style={ACT_BTN('#0ea5e9')}>영문주소 변환</button>
        <button type="button" onClick={() => convertEng('sort')} style={ACT_BTN('#64748b')}>정렬 변환</button>
        <button type="button" onClick={downloadExcel} style={ACT_BTN('#16a34a')}>엑셀다운로드</button>
      </div>

      {/* 탭 (레거시 .tabMenu 스타일) */}
      <div style={{ display: 'flex', width: '100%', borderBottom: '1px solid #b8c6cc' }}>
        {[{ id: 'psnr', label: '개인' }, { id: 'corp', label: '기업' }].map((t) => (
          <button
            key={t.id}
            type="button"
            onClick={() => setTab(t.id)}
            style={{
              minWidth: '80px',
              height: '29px',
              padding: '0 15px 2px 15px',
              border: tab === t.id ? '1px solid #5AA0D6' : '1px solid #b8c6cc',
              marginRight: '-1px',
              background: tab === t.id ? '#5AA0D6' : '#EBEEF5',
              color: tab === t.id ? '#fff' : '#4D4D4D',
              fontWeight: 'bold',
              fontSize: '12px',
              cursor: 'pointer',
              textAlign: 'center'
            }}
          >
            {t.label}
          </button>
        ))}
      </div>

      {/* 그리드 */}
      <div style={{ overflow: 'auto', maxHeight: '600px', border: '1px solid #cbd5e1', borderTop: 'none' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px' }}>
          <thead>
            <tr>
              <th style={{ ...G_TH, width: '40px', position: 'sticky', top: 0, zIndex: 2 }}>
                <input
                  type="checkbox"
                  title="전체 선택"
                  checked={currentRows.length > 0 && currentChecked.length === currentRows.length}
                  onChange={(e) => toggleAllCheck(e.target.checked)}
                />
              </th>
              <th style={{ ...G_TH, width: '50px' }}>순번</th>
              <th style={{ ...G_TH, width: '110px' }}>고객번호</th>
              <th style={{ ...G_TH, width: '120px' }}>계좌번호</th>
              <th style={{ ...G_TH, width: '80px' }}>국가명</th>
              {tab === 'psnr' ? (
                <>
                  <th style={{ ...G_TH, width: '110px' }}>고객명</th>
                  <th style={{ ...G_TH, width: '130px' }}>영문이름(FirstName)</th>
                  <th style={{ ...G_TH, width: '130px' }}>영문이름(lastName)</th>
                  <th style={{ ...G_TH, width: '110px' }}>영문주소국가</th>
                  <th style={{ ...G_TH, width: '240px' }}>영문주소</th>
                  <th style={{ ...G_TH, width: '110px' }}>납세자번호</th>
                  <th style={{ ...G_TH, width: '100px' }}>생년월일</th>
                </>
              ) : (
                <>
                  <th style={{ ...G_TH, width: '140px' }}>법인명</th>
                  <th style={{ ...G_TH, width: '100px' }}>실사결과구분</th>
                  <th style={{ ...G_TH, width: '160px' }}>영문법인명</th>
                  <th style={{ ...G_TH, width: '110px' }}>영문주소국가</th>
                  <th style={{ ...G_TH, width: '240px' }}>영문주소</th>
                  <th style={{ ...G_TH, width: '110px' }}>납세자번호</th>
                </>
              )}
            </tr>
          </thead>
          <tbody>
            {currentRows.length === 0 ? (
              <tr>
                <td colSpan={tab === 'psnr' ? 12 : 11} style={{ padding: '30px', textAlign: 'center', color: '#94a3b8' }}>
                  {searched ? '해당 데이터가 없습니다.' : '검색 조건을 입력하고 검색하세요.'}
                </td>
              </tr>
            ) : (
              currentRows.map((row, index) => (
                <tr key={index} style={{ background: index % 2 === 1 ? '#fafcff' : '#fff' }}>
                  <td style={G_TD}>
                    {tab === 'psnr' ? (
                      <input type="checkbox" checked={currentChecked.includes(index)} onChange={() => toggleCheck(index)} />
                    ) : (
                      pick(row, 'status')
                    )}
                  </td>
                  <td style={G_TD}>{numCell(row, index)}</td>
                  <td style={G_TD}>{clickable(pick(row, 'cust_no'), row)}</td>
                  <td style={G_TD}>{clickable(pick(row, 'ac_no', 'acc_no'), row)}</td>
                  <td style={G_TD}>{pick(row, 'cntry_nm')}</td>
                  {tab === 'psnr' ? (
                    <>
                      <td style={{ ...G_TD, fontWeight: '600' }}>{pick(row, 'cust_nm')}</td>
                      <td style={G_TD}>{pick(row, 'cust_fs_nm')}</td>
                      <td style={G_TD}>{pick(row, 'cust_ls_nm')}</td>
                      <td style={G_TD}>{pick(row, 'osa_adr_cntry_nm')}</td>
                      <td style={{ ...G_TD, textAlign: 'left' }}>{pick(row, 'osa_adr')}</td>
                      <td style={G_TD}>{pick(row, 'tin_no')}</td>
                      <td style={G_TD}>{pick(row, 'birth_dt')}</td>
                    </>
                  ) : (
                    <>
                      <td style={{ ...G_TD, fontWeight: '600' }}>{pick(row, 'cust_nm')}</td>
                      <td style={G_TD}>{pick(row, 'rpt_obj_nm')}</td>
                      <td style={G_TD}>{pick(row, 'cust_eng_nm')}</td>
                      <td style={G_TD}>{pick(row, 'osa_adr_cntry_nm')}</td>
                      <td style={{ ...G_TD, textAlign: 'left' }}>{pick(row, 'osa_adr')}</td>
                      <td style={G_TD}>{pick(row, 'tin_no')}</td>
                    </>
                  )}
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>

      {/* 국가검색 팝업 (레거시 search_nation.jsp) */}
      {cntryPopup && (
        <div
          onClick={() => setCntryPopup(false)}
          style={{ position: 'fixed', top: 0, left: 0, right: 0, bottom: 0, background: 'rgba(0,0,0,0.4)', display: 'flex', justifyContent: 'center', alignItems: 'center', zIndex: 9999 }}
        >
          <div
            onClick={(e) => e.stopPropagation()}
            style={{ background: '#fff', width: '720px', maxHeight: '80vh', display: 'flex', flexDirection: 'column', border: '1px solid #1e3a8a', borderRadius: '3px' }}
          >
            <div style={{ padding: '10px 14px', background: '#1e3a8a', color: '#fff', fontWeight: '700', fontSize: '13px', display: 'flex', justifyContent: 'space-between' }}>
              <span>국가 검색</span>
              <button type="button" onClick={() => setCntryPopup(false)} style={{ background: 'transparent', border: 'none', color: '#fff', fontSize: '16px', cursor: 'pointer' }}>✕</button>
            </div>
            <iframe name="cntrySearchFrame" title="nationSearch" style={{ width: '100%', height: '520px', border: 'none' }} />
            <div style={{ padding: '8px 14px', borderTop: '1px solid #cbd5e1', textAlign: 'right', background: '#f8fafc' }}>
              <button type="button" onClick={() => setCntryPopup(false)} style={{ background: '#64748b', color: '#fff', border: 'none', padding: '6px 16px', borderRadius: '2px', fontSize: '12px', cursor: 'pointer' }}>닫기</button>
            </div>
          </div>
        </div>
      )}

      {/* 수정 팝업 (레거시 eng_psnr_update.jsp / eng_corp_update.jsp) */}
      {edit.open && (
        <div
          style={{ position: 'fixed', top: 0, left: 0, right: 0, bottom: 0, background: 'rgba(0,0,0,0.4)', display: 'flex', justifyContent: 'center', alignItems: 'center', zIndex: 9999 }}
        >
          <div
            style={{ background: '#fff', width: '620px', border: '1px solid #1e3a8a', borderRadius: '3px' }}
          >
            <div style={{ padding: '10px 14px', background: '#1e3a8a', color: '#fff', fontWeight: '700', fontSize: '13px', display: 'flex', justifyContent: 'space-between' }}>
              <span>수정화면</span>
              <button type="button" onClick={() => setEdit({ open: false, kind: 'psnr' })} style={{ background: 'transparent', border: 'none', color: '#fff', fontSize: '16px', cursor: 'pointer' }}>✕</button>
            </div>

            <div style={{ padding: '14px' }}>
              <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px' }}>
                <colgroup>
                  <col width="28%" /><col />
                </colgroup>
                <tbody>
                  <tr>
                    <th style={EDIT_TH}>고객번호<span style={{ color: 'red' }}>*</span></th>
                    <td style={EDIT_TD}>
                      <input style={EDIT_INPUT} value={edit.custNo || ''} readOnly />
                    </td>
                  </tr>
                  <tr>
                    <th style={EDIT_TH}>계좌번호</th>
                    <td style={EDIT_TD}>
                      <input style={EDIT_INPUT} value={edit.accNo || ''} readOnly />
                    </td>
                  </tr>

                  {edit.kind === 'psnr' ? (
                    <>
                      <tr>
                        <th style={EDIT_TH}>영문이름(FirstName)<span style={{ color: 'red' }}>*</span></th>
                        <td style={EDIT_TD}>
                          <input style={EDIT_INPUT} value={edit.custFsNm || ''} maxLength={20}
                            onChange={(e) => setEditField('custFsNm', e.target.value)} />
                          <button type="button" style={EDIT_SUB_BTN} onClick={() => convertHangul('custFsNm')}>영문변환</button>
                        </td>
                      </tr>
                      <tr>
                        <th style={EDIT_TH}>영문이름(LastName)<span style={{ color: 'red' }}>*</span></th>
                        <td style={EDIT_TD}>
                          <input style={EDIT_INPUT} value={edit.custLsNm || ''} maxLength={20}
                            onChange={(e) => setEditField('custLsNm', e.target.value)} />
                          <button type="button" style={EDIT_SUB_BTN} onClick={() => convertHangul('custLsNm')}>영문변환</button>
                        </td>
                      </tr>
                    </>
                  ) : (
                    <>
                      <tr>
                        <th style={EDIT_TH}>법인명<span style={{ color: 'red' }}>*</span></th>
                        <td style={EDIT_TD}>
                          <input style={EDIT_INPUT} value={edit.custNm || ''} maxLength={20}
                            onChange={(e) => setEditField('custNm', e.target.value)} />
                        </td>
                      </tr>
                      <tr>
                        <th style={EDIT_TH}>영문법인명<span style={{ color: 'red' }}>*</span></th>
                        <td style={EDIT_TD}>
                          <input style={EDIT_INPUT} value={edit.custEngNm || ''} maxLength={20}
                            onChange={(e) => setEditField('custEngNm', e.target.value)} />
                          <button type="button" style={EDIT_SUB_BTN} onClick={() => convertHangul('custEngNm')}>영문변환</button>
                        </td>
                      </tr>
                    </>
                  )}

                  <tr>
                    <th style={EDIT_TH}>영문주소국가<span style={{ color: 'red' }}>*</span></th>
                    <td style={EDIT_TD}>
                      <input style={{ ...EDIT_INPUT, width: '70px', background: '#f8fafc' }} value={edit.adrCntryCd || ''} readOnly />
                      <input style={{ ...EDIT_INPUT, width: '110px', marginLeft: '4px' }} value={edit.adrCntryNm || ''}
                        onChange={(e) => setEditField('adrCntryNm', e.target.value)} />
                      <img
                        src="/images/common/btn_search.gif"
                        alt="국가검색"
                        onClick={() => setCntryPopup(true)}
                        style={{ marginLeft: '4px', verticalAlign: 'middle', cursor: 'pointer' }}
                      />
                    </td>
                  </tr>

                  <tr>
                    <th style={EDIT_TH}>영문주소<span style={{ color: 'red' }}>*</span></th>
                    <td style={EDIT_TD}>
                      <input style={EDIT_INPUT} value={edit.osaAdr || ''} maxLength={170}
                        onChange={(e) => setEditField('osaAdr', e.target.value)} />
                      <button type="button" style={EDIT_SUB_BTN} onClick={() => convertHangul('osaAdr')}>영문변환</button>
                    </td>
                  </tr>

                  {edit.kind === 'psnr' && (
                    <tr>
                      <th style={EDIT_TH}>생년월일<span style={{ color: 'red' }}>*</span></th>
                      <td style={EDIT_TD}>
                        <input style={{ ...EDIT_INPUT, width: '110px' }} value={edit.birthDt || ''} maxLength={8}
                          onChange={(e) => setEditField('birthDt', e.target.value.replace(/[^0-9]/g, ''))} />
                      </td>
                    </tr>
                  )}

                  <tr>
                    <th style={EDIT_TH}>납세자번호</th>
                    <td style={EDIT_TD}>
                      <input style={{ ...EDIT_INPUT, width: '160px' }} value={edit.tinNo || ''} maxLength={8}
                        onChange={(e) => setEditField('tinNo', e.target.value)} />
                    </td>
                  </tr>
                </tbody>
              </table>

              <div style={{ marginTop: '16px', textAlign: 'center' }}>
                <button type="button" onClick={saveEdit}
                  style={{ background: '#1d6fb8', color: '#fff', border: 'none', padding: '7px 26px', borderRadius: '2px', fontWeight: '700', fontSize: '12px', cursor: 'pointer', marginRight: '6px' }}>저장</button>
                <button type="button" onClick={() => setEdit({ open: false, kind: 'psnr' })}
                  style={{ background: '#9aa4b2', color: '#fff', border: 'none', padding: '7px 26px', borderRadius: '2px', fontWeight: '700', fontSize: '12px', cursor: 'pointer' }}>닫기</button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
