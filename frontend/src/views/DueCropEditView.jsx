/**
 * @screen
 * 화면 : 고객 실사 > 법인 본인확인서
 * 메뉴 : MENU_01_02
 * 레거시 URL : /due/duecrop/list.do
 * 파일 : frontend/src/views/DueCropEditView.jsx
 */

import React, { useState, useRef } from 'react';
import axios from 'axios';

const FORM = { headers: { 'Content-Type': 'application/x-www-form-urlencoded' } };

const toForm = (obj) => {
  const params = new URLSearchParams();
  Object.keys(obj).forEach((k) => {
    if (obj[k] !== undefined && obj[k] !== null) params.append(k, obj[k]);
  });
  return params;
};

const CTRL = {
  height: '26px',
  border: '1px solid #cbd5e1',
  borderRadius: '2px',
  padding: '0 8px',
  fontSize: '12px',
  background: '#fff',
  outline: 'none'
};

const TH = {
  padding: '7px 10px',
  background: '#f5f7fa',
  border: '1px solid #d8dee8',
  textAlign: 'left',
  fontWeight: 'bold',
  fontSize: '12px',
  color: '#333',
  whiteSpace: 'nowrap',
  width: '140px'
};

const TD = {
  padding: '6px 10px',
  border: '1px solid #d8dee8',
  fontSize: '12px'
};

const EMPTY_REP = {
  rlCustNm: '', rlCustEngNm: '', custFsNm: '', custLsNm: '',
  rlBirthDt: '', birthCntry: '', rlCntryCd: '', rlTinNo: '',
  baseAddr: '', dtlAddr: '', cntryCd: '', dueSts: '01'
};

const EMPTY = {
  custNo: '', accNo: '', custNm: '', custEngNm: '', bzrNo: '', cprNo: '',
  cntryCd: '', cntryNm: '', baseAddr: '', dtlAddr: '', post: '', telNo: '',
  dueSts: '01', mngBigo: '', exists: false,
  fatcaCrpKnd: '', crsCrpKnd: '', irsGiinNo: '', irsRgsYn: 'N', fatcaAccHold: 'N', crsAccHold: 'N',
  resUsYn: 'N', resFinKnd: '', psvUnfinYn: 'N', atvUnfinYn: 'N', atvUnfinKnd: '', coFinYn: 'N', intnFtcYn: 'N',
  rptUnsubYn: 'N', rptUnsubKnd: '', fatcaIrsUnrptYn: 'N', fatcaIrsUnrptCd: '', crsIrsUnrptYn: 'N', crsIrsUnrptCd: '',
  resReprsRptKnd: '', resReprsRptYn: 'N', rlRlrYn: 'N', rnmNo: '', regBigo: '', dueMngEmp: '', procsBrch: ''
};

export default function DueCropEditView() {
  const [searchNo, setSearchNo] = useState('');
  const [searchAcc, setSearchAcc] = useState('');
  const [form, setForm] = useState(EMPTY);
  const [reps, setReps] = useState([]);
  const [loading, setLoading] = useState(false);
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState('');
  const dtlAddrRef = useRef(null);

  const setField = (key, value) => setForm((prev) => ({ ...prev, [key]: value }));

  const load = async () => {
    if (!searchNo.trim() && !searchAcc.trim()) {
      alert('고객번호 또는 계좌번호를 입력하세요.');
      return;
    }
    setLoading(true);
    setMessage('');
    try {
      const res = await axios.post(
        '/re/api/data/dueCropLoad.do',
        toForm({ custNo: searchNo.trim(), accNo: searchAcc.trim() }),
        FORM
      );
      const data = res.data || {};
      const list = data.list || [];
      if (list.length === 0) {
        setForm(EMPTY);
        setReps([]);
        setMessage(data.message || '조회 결과가 없습니다.');
        return;
      }
      setForm({ ...EMPTY, ...list[0] });
      setReps((data.reps || []).map((r) => ({ ...EMPTY_REP, ...r })));
      if (!list[0].exists) {
        setMessage('본인확인서가 없습니다. 내용을 입력하고 저장하세요. (신규 등록)');
      }
    } catch (err) {
      setMessage('조회 중 오류가 발생했습니다.');
    } finally {
      setLoading(false);
    }
  };

  const addRep = () => setReps((prev) => [...prev, { ...EMPTY_REP }]);
  const removeRep = (index) => setReps((prev) => prev.filter((_, i) => i !== index));
  const setRepField = (index, key, value) =>
    setReps((prev) => prev.map((r, i) => (i === index ? { ...r, [key]: value } : r)));

  // 국가/우편번호 조회 모달
  const [cntryOpen, setCntryOpen] = useState(false);
  const [cntryQ, setCntryQ] = useState('');
  const [cntryList, setCntryList] = useState([]);
  const [zipOpen, setZipOpen] = useState(false);
  const [zipQ, setZipQ] = useState('');
  const [zipList, setZipList] = useState([]);

  const searchCntry = async (q) => {
    try {
      const res = await axios.post('/re/api/data/cntrySearch.do', toForm({ q }), FORM);
      setCntryList(res.data && res.data.list ? res.data.list : []);
    } catch (err) {
      setCntryList([]);
    }
  };

  const openCntry = async () => {
    setCntryOpen(true);
    setCntryQ('');
    await searchCntry('');
  };

  const pickCntry = (c) => {
    setForm((prev) => ({ ...prev, cntryCd: c.cd, cntryNm: c.cd_nm }));
    setCntryOpen(false);
  };

  const searchZip = async (q) => {
    try {
      const res = await axios.post('/re/api/data/zipSearch.do', toForm({ q }), FORM);
      setZipList(res.data && res.data.list ? res.data.list : []);
    } catch (err) {
      setZipList([]);
    }
  };

  const openZip = async () => {
    setZipOpen(true);
    setZipQ(form.post || '');
    if (form.post) {
      await searchZip(form.post);
    } else {
      setZipList([]);
    }
  };

  const pickZip = (z) => {
    setForm((prev) => ({
      ...prev,
      post: z.zip,
      baseAddr: z.road_addr || z.kr_road_nm || prev.baseAddr
    }));
    setZipOpen(false);
    alert('상세주소를 입력해주세요.');
    setMessage('상세주소를 입력해주세요.');
    window.setTimeout(() => {
      if (dtlAddrRef.current) {
        dtlAddrRef.current.focus();
        dtlAddrRef.current.select();
      }
    }, 50);
  };
  const save = async () => {
    if (!form.custNo) {
      alert('먼저 고객번호로 조회하세요.');
      return;
    }
    if (!form.custNm) {
      alert('법인명을 입력하세요.');
      return;
    }
    setSaving(true);
    try {
      const payload = { ...form, repSize: reps.length };
      reps.forEach((r, i) => {
        Object.keys(r).forEach((k) => {
          payload[`rep_${i}_${k}`] = r[k];
        });
      });
      const res = await axios.post('/re/api/data/dueCropSave.do', toForm(payload), FORM);
      const data = res.data || {};
      if (data.resultCode === 'true') {
        alert(data.resultMsg || '저장되었습니다.');
        load();
      } else {
        alert(data.resultMsg || '저장에 실패했습니다.');
      }
    } catch (err) {
      alert('저장 중 오류가 발생했습니다.');
    } finally {
      setSaving(false);
    }
  };

  const REP_TH = {
    padding: '6px',
    background: '#f5f7fa',
    border: '1px solid #d8dee8',
    fontSize: '12px',
    fontWeight: 'bold',
    color: '#333',
    textAlign: 'center',
    whiteSpace: 'nowrap'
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
        justifyContent: 'space-between'
      }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px', fontSize: '12px' }}>
          <span style={{ fontWeight: 'bold', color: '#555' }}>고객번호</span>
          <input
            style={{ ...CTRL, width: '150px' }}
            value={searchNo}
            onChange={(e) => setSearchNo(e.target.value.replace(/[^0-9]/g, ''))}
            onKeyDown={(e) => { if (e.key === 'Enter') load(); }}
            placeholder="예: 202602001"
          />
          <span style={{ fontWeight: 'bold', color: '#555', marginLeft: '6px' }}>계좌번호</span>
          <input
            style={{ ...CTRL, width: '190px' }}
            value={searchAcc}
            onChange={(e) => setSearchAcc(e.target.value)}
            onKeyDown={(e) => { if (e.key === 'Enter') load(); }}
            placeholder="예: 00001000106"
          />
          <button
            type="button"
            onClick={load}
            disabled={loading}
            style={{ background: '#1d4f8c', color: '#fff', border: 'none', padding: '7px 20px', borderRadius: '2px', fontWeight: '700', fontSize: '12px', cursor: 'pointer' }}
          >
            {loading ? '조회중...' : '조회'}
          </button>
        </div>
        <div style={{ fontSize: '12px', color: '#b45309' }}>{message}</div>
      </div>

      {/* 레거시 안내문 */}
      <div style={{ border: '1px solid #cbd5e1', background: '#f8fafc', padding: '10px 14px', fontSize: '12px', color: '#334155', lineHeight: '1.8', marginBottom: '10px' }}>
        <div>▶ 본 확인서는 상호주의에 따른 정기적인 금융정보의 교환을 위한 조세조약의 이행과 관련하여 「국제조세조정에 관한 법률」 제31조 및 같은 법 시행령 제47조에 의거한 「정기 금융정보 자동교환을 위한 조세조약 이행규정」에 의하여 작성이 요구되는 필수서식입니다.</div>
        <div style={{ color: '#64748b', marginTop: '4px' }}>※ 한국이 아닌 경우 주소를 영어로 작성해 주시기 바랍니다.</div>
      </div>

      {/* 법인 본인확인서 */}
      <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px', marginBottom: '14px' }}>
        <tbody>
          <tr>
            <th style={TH}>고객번호</th>
            <td style={TD}><input style={{ ...CTRL, width: '160px', background: '#f8fafc' }} value={form.custNo} readOnly /></td>
            <th style={TH}>법인명 <span style={{ color: 'red' }}>*</span></th>
            <td style={TD}><input style={{ ...CTRL, width: '240px' }} value={form.custNm} onChange={(e) => setField('custNm', e.target.value)} /></td>
          </tr>
          <tr>
            <th style={TH}>법인명(영문)</th>
            <td style={TD}><input style={{ ...CTRL, width: '260px' }} value={form.custEngNm} onChange={(e) => setField('custEngNm', e.target.value)} /></td>
            <th style={TH}>사업자등록번호</th>
            <td style={TD}><input style={{ ...CTRL, width: '180px' }} value={form.bzrNo} onChange={(e) => setField('bzrNo', e.target.value)} /></td>
          </tr>
          <tr>
            <th style={TH}>법인등록번호</th>
            <td style={TD}><input style={{ ...CTRL, width: '180px' }} value={form.cprNo} onChange={(e) => setField('cprNo', e.target.value)} /></td>
            <th style={TH}>전화번호</th>
            <td style={TD}><input style={{ ...CTRL, width: '180px' }} value={form.telNo} onChange={(e) => setField('telNo', e.target.value)} /></td>
          </tr>
          <tr>
            <th style={TH}>거주지국</th>
            <td style={TD}>
              <input style={{ ...CTRL, width: '60px' }} maxLength={3} value={form.cntryCd}
                onChange={(e) => setField('cntryCd', e.target.value.toUpperCase())} />
              <input style={{ ...CTRL, width: '110px', marginLeft: '4px', background: '#f8fafc' }} value={form.cntryNm || ''} readOnly />
              <button type="button" onClick={openCntry}
                style={{ marginLeft: '4px', padding: '2px 8px', fontSize: '11px', border: '1px solid #b8c1cc', background: '#e9edf3', color: '#334155', cursor: 'pointer' }}>
                조회
              </button>
            </td>
            <th style={TH}>우편번호</th>
            <td style={TD}>
              <input style={{ ...CTRL, width: '90px' }} value={form.post} onChange={(e) => setField('post', e.target.value)} />
              <button type="button" onClick={openZip}
                style={{ marginLeft: '4px', padding: '2px 8px', fontSize: '11px', border: '1px solid #b8c1cc', background: '#e9edf3', color: '#334155', cursor: 'pointer' }}>
                조회
              </button>
            </td>
          </tr>
          <tr>
            <th style={TH}>주소</th>
            <td style={TD} colSpan={3}><input style={{ ...CTRL, width: '92%' }} value={form.baseAddr} onChange={(e) => setField('baseAddr', e.target.value)} /></td>
          </tr>
          <tr>
            <th style={TH}>상세주소</th>
            <td style={TD} colSpan={3}><input ref={dtlAddrRef} style={{ ...CTRL, width: '92%' }} value={form.dtlAddr} onChange={(e) => setField('dtlAddr', e.target.value)} placeholder="상세주소를 입력해주세요." /></td>
          </tr>
          <tr>
            <th style={TH}>진행상태</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '140px' }} value={form.dueSts} onChange={(e) => setField('dueSts', e.target.value)}>
                <option value="01">1차 승인 대기</option>
                <option value="02">승인 완료</option>
                <option value="09">반려</option>
              </select>
            </td>
            <th style={TH}>비고</th>
            <td style={TD}><input style={{ ...CTRL, width: '92%' }} value={form.mngBigo} onChange={(e) => setField('mngBigo', e.target.value)} /></td>
          </tr>
        </tbody>
      </table>

      {/* FATCA / CRS 정보 */}
      <div style={{ fontSize: '12px', fontWeight: 'bold', color: '#334155', margin: '0 0 6px 2px' }}>FATCA / CRS 정보</div>
      <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px', marginBottom: '14px' }}>
        <tbody>
          <tr>
            <th style={TH}>FATCA 법인구분</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '160px' }} value={form.fatcaCrpKnd} onChange={(e) => setField('fatcaCrpKnd', e.target.value)}>
                <option value="">:: 선택 ::</option>
                <option value="1">미국인(US Person)</option>
                <option value="2">비미국인</option>
                <option value="3">미국 금융기관</option>
              </select>
            </td>
            <th style={TH}>CRS 법인구분</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '160px' }} value={form.crsCrpKnd} onChange={(e) => setField('crsCrpKnd', e.target.value)}>
                <option value="">:: 선택 ::</option>
                <option value="1">금융기관</option>
                <option value="2">비금융기관</option>
                <option value="3">수동적 비금융기관</option>
              </select>
            </td>
          </tr>
          <tr>
            <th style={TH}>IRS GIIN 번호</th>
            <td style={TD}><input style={{ ...CTRL, width: '240px' }} value={form.irsGiinNo} onChange={(e) => setField('irsGiinNo', e.target.value)} placeholder="예: ABC123.45678.ME.789" /></td>
            <th style={TH}>IRS 등록여부</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '90px' }} value={form.irsRgsYn} onChange={(e) => setField('irsRgsYn', e.target.value)}>
                <option value="N">N</option>
                <option value="Y">Y</option>
              </select>
            </td>
          </tr>
          <tr>
            <th style={TH}>FATCA 보고계좌 보유</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '90px' }} value={form.fatcaAccHold} onChange={(e) => setField('fatcaAccHold', e.target.value)}>
                <option value="N">N</option>
                <option value="Y">Y</option>
              </select>
            </td>
            <th style={TH}>CRS 보고계좌 보유</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '90px' }} value={form.crsAccHold} onChange={(e) => setField('crsAccHold', e.target.value)}>
                <option value="N">N</option>
                <option value="Y">Y</option>
              </select>
            </td>
          </tr>
          <tr>
            <th style={TH}>미국 거주 여부</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '90px' }} value={form.resUsYn} onChange={(e) => setField('resUsYn', e.target.value)}>
                <option value="N">N</option>
                <option value="Y">Y</option>
              </select>
            </td>
            <th style={TH}>금융기관 구분</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '160px' }} value={form.resFinKnd} onChange={(e) => setField('resFinKnd', e.target.value)}>
                <option value="">:: 선택 ::</option>
                <option value="1">금융기관</option>
                <option value="2">비금융기관</option>
              </select>
            </td>
          </tr>
          <tr>
            <th style={TH}>수동적 비금융기관</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '90px' }} value={form.psvUnfinYn} onChange={(e) => setField('psvUnfinYn', e.target.value)}>
                <option value="N">N</option>
                <option value="Y">Y</option>
              </select>
            </td>
            <th style={TH}>활동성 비금융기관</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '90px', marginRight: '6px' }} value={form.atvUnfinYn} onChange={(e) => setField('atvUnfinYn', e.target.value)}>
                <option value="N">N</option>
                <option value="Y">Y</option>
              </select>
              <input style={{ ...CTRL, width: '90px' }} value={form.atvUnfinKnd} onChange={(e) => setField('atvUnfinKnd', e.target.value)} placeholder="구분코드" />
            </td>
          </tr>
          <tr>
            <th style={TH}>상장법인 여부</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '90px' }} value={form.coFinYn} onChange={(e) => setField('coFinYn', e.target.value)}>
                <option value="N">N</option>
                <option value="Y">Y</option>
              </select>
            </td>
            <th style={TH}>국제금융거래 여부</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '90px' }} value={form.intnFtcYn} onChange={(e) => setField('intnFtcYn', e.target.value)}>
                <option value="N">N</option>
                <option value="Y">Y</option>
              </select>
            </td>
          </tr>
          <tr>
            <th style={TH}>보고 제외 여부</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '90px', marginRight: '6px' }} value={form.rptUnsubYn} onChange={(e) => setField('rptUnsubYn', e.target.value)}>
                <option value="N">N</option>
                <option value="Y">Y</option>
              </select>
              <input style={{ ...CTRL, width: '140px' }} value={form.rptUnsubKnd} onChange={(e) => setField('rptUnsubKnd', e.target.value)} placeholder="제외 사유코드" />
            </td>
            <th style={TH}>등록번호</th>
            <td style={TD}><input style={{ ...CTRL, width: '180px' }} value={form.rnmNo} onChange={(e) => setField('rnmNo', e.target.value)} /></td>
          </tr>
          <tr>
            <th style={TH}>FATCA IRS 미제출</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '90px', marginRight: '6px' }} value={form.fatcaIrsUnrptYn} onChange={(e) => setField('fatcaIrsUnrptYn', e.target.value)}>
                <option value="N">N</option>
                <option value="Y">Y</option>
              </select>
              <input style={{ ...CTRL, width: '140px' }} value={form.fatcaIrsUnrptCd} onChange={(e) => setField('fatcaIrsUnrptCd', e.target.value)} placeholder="사유코드" />
            </td>
            <th style={TH}>CRS IRS 미제출</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '90px', marginRight: '6px' }} value={form.crsIrsUnrptYn} onChange={(e) => setField('crsIrsUnrptYn', e.target.value)}>
                <option value="N">N</option>
                <option value="Y">Y</option>
              </select>
              <input style={{ ...CTRL, width: '140px' }} value={form.crsIrsUnrptCd} onChange={(e) => setField('crsIrsUnrptCd', e.target.value)} placeholder="사유코드" />
            </td>
          </tr>
          <tr>
            <th style={TH}>대표자 보고 구분</th>
            <td style={TD}><input style={{ ...CTRL, width: '140px' }} value={form.resReprsRptKnd} onChange={(e) => setField('resReprsRptKnd', e.target.value)} /></td>
            <th style={TH}>대표자 보고 여부</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '90px' }} value={form.resReprsRptYn} onChange={(e) => setField('resReprsRptYn', e.target.value)}>
                <option value="N">N</option>
                <option value="Y">Y</option>
              </select>
            </td>
          </tr>
          <tr>
            <th style={TH}>실소유자 여부</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '90px' }} value={form.rlRlrYn} onChange={(e) => setField('rlRlrYn', e.target.value)}>
                <option value="N">N</option>
                <option value="Y">Y</option>
              </select>
            </td>
            <th style={TH}>관리자 / 처리지점</th>
            <td style={TD}>
              <input style={{ ...CTRL, width: '110px', marginRight: '6px' }} value={form.dueMngEmp} onChange={(e) => setField('dueMngEmp', e.target.value)} placeholder="관리자" />
              <input style={{ ...CTRL, width: '110px' }} value={form.procsBrch} onChange={(e) => setField('procsBrch', e.target.value)} placeholder="지점코드" />
            </td>
          </tr>
          <tr>
            <th style={TH}>등록비고</th>
            <td style={TD} colSpan={3}><input style={{ ...CTRL, width: '92%' }} value={form.regBigo} onChange={(e) => setField('regBigo', e.target.value)} /></td>
          </tr>
        </tbody>
      </table>
      {/* 대표자(실소유자) */}
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', margin: '0 0 6px 2px' }}>
        <div style={{ fontSize: '12px', fontWeight: 'bold', color: '#334155' }}>대표자 / 실소유자</div>
        <button
          type="button"
          onClick={addRep}
          style={{ background: '#e9edf3', color: '#334155', border: '1px solid #b8c1cc', padding: '3px 12px', borderRadius: '2px', fontSize: '11px', cursor: 'pointer' }}
        >
          + 대표자 추가
        </button>
      </div>

      <div style={{ overflowX: 'auto', border: '1px solid #cbd5e1', marginBottom: '14px' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px' }}>
          <thead>
            <tr>
              <th style={{ ...REP_TH, width: '50px' }}>순번</th>
              <th style={{ ...REP_TH, minWidth: '110px' }}>성명</th>
              <th style={{ ...REP_TH, minWidth: '110px' }}>영문명</th>
              <th style={{ ...REP_TH, minWidth: '90px' }}>First Name</th>
              <th style={{ ...REP_TH, minWidth: '90px' }}>Last Name</th>
              <th style={{ ...REP_TH, minWidth: '90px' }}>생년월일</th>
              <th style={{ ...REP_TH, minWidth: '80px' }}>출생국가</th>
              <th style={{ ...REP_TH, minWidth: '80px' }}>거주국가</th>
              <th style={{ ...REP_TH, minWidth: '110px' }}>납세자번호(TIN)</th>
              <th style={{ ...REP_TH, minWidth: '130px' }}>주소</th>
              <th style={{ ...REP_TH, minWidth: '120px' }}>상세주소</th>
              <th style={{ ...REP_TH, width: '60px' }}>삭제</th>
            </tr>
          </thead>
          <tbody>
            {reps.length === 0 ? (
              <tr>
                <td colSpan={12} style={{ padding: '18px', textAlign: 'center', color: '#94a3b8' }}>
                  등록된 대표자가 없습니다. “대표자 추가”로 입력하세요.
                </td>
              </tr>
            ) : (
              reps.map((r, i) => (
                <tr key={i}>
                  <td style={{ ...TD, textAlign: 'center' }}>{i + 1}</td>
                  <td style={TD}><input style={{ ...CTRL, width: '100%' }} value={r.rlCustNm} onChange={(e) => setRepField(i, 'rlCustNm', e.target.value)} /></td>
                  <td style={TD}><input style={{ ...CTRL, width: '100%' }} value={r.rlCustEngNm} onChange={(e) => setRepField(i, 'rlCustEngNm', e.target.value)} /></td>
                  <td style={TD}><input style={{ ...CTRL, width: '100%' }} value={r.custFsNm} onChange={(e) => setRepField(i, 'custFsNm', e.target.value)} /></td>
                  <td style={TD}><input style={{ ...CTRL, width: '100%' }} value={r.custLsNm} onChange={(e) => setRepField(i, 'custLsNm', e.target.value)} /></td>
                  <td style={TD}><input style={{ ...CTRL, width: '100%' }} maxLength={8} value={r.rlBirthDt} onChange={(e) => setRepField(i, 'rlBirthDt', e.target.value.replace(/[^0-9]/g, ''))} /></td>
                  <td style={TD}><input style={{ ...CTRL, width: '100%' }} maxLength={3} value={r.birthCntry} onChange={(e) => setRepField(i, 'birthCntry', e.target.value.toUpperCase())} /></td>
                  <td style={TD}><input style={{ ...CTRL, width: '100%' }} maxLength={3} value={r.rlCntryCd} onChange={(e) => setRepField(i, 'rlCntryCd', e.target.value.toUpperCase())} /></td>
                  <td style={TD}><input style={{ ...CTRL, width: '100%' }} value={r.rlTinNo} onChange={(e) => setRepField(i, 'rlTinNo', e.target.value)} /></td>
                  <td style={TD}><input style={{ ...CTRL, width: '100%' }} value={r.baseAddr} onChange={(e) => setRepField(i, 'baseAddr', e.target.value)} /></td>
                  <td style={TD}><input style={{ ...CTRL, width: '100%' }} value={r.dtlAddr} onChange={(e) => setRepField(i, 'dtlAddr', e.target.value)} /></td>
                  <td style={{ ...TD, textAlign: 'center' }}>
                    <button
                      type="button"
                      onClick={() => removeRep(i)}
                      style={{ background: '#fee2e2', color: '#b91c1c', border: '1px solid #fecaca', padding: '2px 8px', borderRadius: '2px', fontSize: '11px', cursor: 'pointer' }}
                    >
                      삭제
                    </button>
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>

      {/* 레거시 확인사항 안내 */}
      <div style={{ border: '1px solid #cbd5e1', background: '#fff', padding: '10px 14px', fontSize: '12px', color: '#475569', lineHeight: '1.8', marginBottom: '14px' }}>
        <div style={{ fontWeight: '700', color: '#334155' }}>다. 확인사항</div>
        <div>■ 아래 질문 ①~④ 질문에 순차적으로 답변해 주시기 바랍니다.</div>
        <div>■ 용어 설명 및 상세한 작성방법은 [본인확인서(법인용)설명서]를 참조하시기 바랍니다.</div>
        <div style={{ marginTop: '8px' }}>▶ 수동적 수입이란 이자, 배당, 임대료, 수동적 자산 매각이익 등에서 발생한 수입을 의미하며, 적극적인 영업활동에 의한 임대료는 제외한다.</div>
        <div>▶ "수동적 비금융법인" 이란 직전 연도 총 수입의 50% 이상이 수동적 수입에 해당하고, 직전 연도의 보유 자산 중 50% 이상이 수동적 수입을 창출하거나 수동적 수입의 창출을 위하여 보유되는 법인을 의미합니다.</div>
        <div style={{ marginTop: '8px' }}>▶ 금융지주회사 및 여신전문 금융회사(신용카드회사, 캐피탈 등)는 금융회사로 분류하지 않습니다.</div>
        <div style={{ fontWeight: '700', color: '#334155', marginTop: '10px' }}>라. 본인확인</div>
        <div>추가 확인 사항의 답변을 기재한 후 본인 확인란을 작성하셔서 당사에 제출해 주시기 바랍니다.</div>
      </div>

      <div style={{ textAlign: 'center' }}>
        <button
          type="button"
          onClick={save}
          disabled={saving}
          style={{ background: '#1d6fb8', color: '#fff', border: 'none', padding: '8px 30px', borderRadius: '2px', fontWeight: '700', fontSize: '12px', cursor: 'pointer' }}
        >
          {saving ? '저장중...' : (form.exists ? '수정 저장' : '신규 저장')}
        </button>
      </div>
      {/* 국가 조회 모달 */}
      {cntryOpen && (
        <div style={{ position: 'fixed', inset: 0, background: 'rgba(15,23,42,0.35)', zIndex: 1000, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <div style={{ width: '520px', background: '#fff', border: '1px solid #94a3b8', borderRadius: '3px' }}>
            <div style={{ background: '#1d4f8c', color: '#fff', padding: '8px 12px', fontSize: '13px', fontWeight: '700' }}>국가 조회</div>
            <div style={{ padding: '10px 12px' }}>
              <div style={{ display: 'flex', gap: '6px', marginBottom: '8px' }}>
                <input style={{ ...CTRL, flex: 1 }} value={cntryQ} placeholder="국가코드 또는 국가명"
                  onChange={(e) => setCntryQ(e.target.value)}
                  onKeyDown={(e) => { if (e.key === 'Enter') searchCntry(cntryQ); }} />
                <button type="button" onClick={() => searchCntry(cntryQ)}
                  style={{ background: '#1d4f8c', color: '#fff', border: 'none', padding: '5px 14px', borderRadius: '2px', fontSize: '12px', fontWeight: '700', cursor: 'pointer' }}>검색</button>
              </div>
              <div style={{ maxHeight: '330px', overflowY: 'auto', border: '1px solid #cbd5e1' }}>
                <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px' }}>
                  <thead>
                    <tr>
                      <th style={{ ...TH, width: '90px', textAlign: 'center', border: '1px solid #d8dee8' }}>국가코드</th>
                      <th style={{ ...TH, textAlign: 'center', border: '1px solid #d8dee8' }}>국가명</th>
                    </tr>
                  </thead>
                  <tbody>
                    {cntryList.length === 0 ? (
                      <tr><td colSpan={2} style={{ ...TD, textAlign: 'center', color: '#94a3b8' }}>조회 결과가 없습니다.</td></tr>
                    ) : cntryList.map((c, i) => (
                      <tr key={i} onClick={() => pickCntry(c)} style={{ cursor: 'pointer', background: i % 2 ? '#fafcff' : '#fff' }}>
                        <td style={{ ...TD, textAlign: 'center' }}>{c.cd}</td>
                        <td style={TD}>{c.cd_nm}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
              <div style={{ textAlign: 'right', marginTop: '8px' }}>
                <button type="button" onClick={() => setCntryOpen(false)}
                  style={{ background: '#e2e8f0', color: '#334155', border: '1px solid #cbd5e1', padding: '6px 18px', borderRadius: '2px', fontSize: '12px', fontWeight: '700', cursor: 'pointer' }}>닫기</button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* 우편번호 조회 모달 */}
      {zipOpen && (
        <div style={{ position: 'fixed', inset: 0, background: 'rgba(15,23,42,0.35)', zIndex: 1000, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <div style={{ width: '720px', background: '#fff', border: '1px solid #94a3b8', borderRadius: '3px' }}>
            <div style={{ background: '#1d4f8c', color: '#fff', padding: '8px 12px', fontSize: '13px', fontWeight: '700' }}>우편번호 / 도로명 조회</div>
            <div style={{ padding: '10px 12px' }}>
              <div style={{ display: 'flex', gap: '6px', marginBottom: '8px' }}>
                <input style={{ ...CTRL, flex: 1 }} value={zipQ} placeholder="우편번호 또는 도로명"
                  onChange={(e) => setZipQ(e.target.value)}
                  onKeyDown={(e) => { if (e.key === 'Enter') searchZip(zipQ); }} />
                <button type="button" onClick={() => searchZip(zipQ)}
                  style={{ background: '#1d4f8c', color: '#fff', border: 'none', padding: '5px 14px', borderRadius: '2px', fontSize: '12px', fontWeight: '700', cursor: 'pointer' }}>검색</button>
              </div>
              <div style={{ fontSize: '12px', fontWeight: '700', color: '#334155', margin: '0 0 4px 2px' }}>검색결과 {zipList.length}건</div>
              <div style={{ maxHeight: '340px', overflowY: 'auto', border: '1px solid #cbd5e1' }}>
                <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px' }}>
                  <thead>
                    <tr>
                      <th style={{ ...TH, width: '90px', textAlign: 'center', border: '1px solid #d8dee8' }}>우편번호</th>
                      <th style={{ ...TH, border: '1px solid #d8dee8' }}>주소</th>
                    </tr>
                  </thead>
                  <tbody>
                    {zipList.length === 0 ? (
                      <tr><td colSpan={2} style={{ ...TD, textAlign: 'center', color: '#94a3b8' }}>우편번호 또는 도로명을 입력하고 검색하세요.</td></tr>
                    ) : zipList.map((z, i) => (
                      <tr key={i} onClick={() => pickZip(z)} style={{ cursor: 'pointer', background: i % 2 ? '#fafcff' : '#fff' }}>
                        <td style={{ ...TD, textAlign: 'center', verticalAlign: 'top', paddingTop: '8px' }}>{z.zip}</td>
                        <td style={{ ...TD, textAlign: 'left', paddingTop: '8px' }}>
                          <div style={{ color: '#1f2937' }}>{z.road_addr || z.kr_road_nm}</div>
                          <div style={{ color: '#6b7280', marginTop: '4px' }}>{z.jibun_addr || ''}</div>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
              <div style={{ textAlign: 'right', marginTop: '8px' }}>
                <button type="button" onClick={() => setZipOpen(false)}
                  style={{ background: '#e2e8f0', color: '#334155', border: '1px solid #cbd5e1', padding: '6px 18px', borderRadius: '2px', fontSize: '12px', fontWeight: '700', cursor: 'pointer' }}>닫기</button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
