/**
 * @screen
 * 화면 : 고객 실사 > 개인 본인확인서
 * 메뉴 : MENU_01_01
 * 레거시 URL : /due/duepsnr/list.do
 * 파일 : frontend/src/views/DuePsnrEditView.jsx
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

const EMPTY = {
  custNo: '', custNm: '', custEngNm: '', custFsNm: '', custLsNm: '',
  birthDt: '', cntryCd: '', post: '', baseAddr: '', dtlAddr: '',
  engAdrs: '', telNo: '', forgeinYn: 'N', usLiveKnd: '', otherLiveYn: 'N', notLiveYn: 'N',
  dueSts: '01', writeDt: '', mngBigo: '', exists: false
};

export default function DuePsnrEditView() {
  const [searchNo, setSearchNo] = useState('');
  const [searchAcc, setSearchAcc] = useState('');
  const [form, setForm] = useState(EMPTY);
  const [countries, setCountries] = useState([]);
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
      const res = await axios.post('/re/api/data/duePsnrLoad.do', toForm({ custNo: searchNo.trim(), accNo: searchAcc.trim() }), FORM);
      const data = res.data || {};
      const list = data.list || [];
      if (list.length === 0) {
        setForm(EMPTY);
        setCountries([]);
        setMessage(data.message || '조회 결과가 없습니다.');
        return;
      }
      const d = list[0];
      setForm({
        ...EMPTY,
        ...d,
        exists: !!d.exists
      });
      setCountries(data.countries || []);
      if (!d.exists) {
        setMessage('본인확인서가 없습니다. 내용을 입력하고 저장하세요. (신규 등록)');
      }
    } catch (err) {
      setMessage('조회 중 오류가 발생했습니다.');
    } finally {
      setLoading(false);
    }
  };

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
      baseAddr: z.road_addr || z.kr_road_nm || prev.baseAddr,
      engAdrs: z.eng_addr || z.eng_road_nm || prev.engAdrs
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
      alert('고객명을 입력하세요.');
      return;
    }
    setSaving(true);
    try {
      const res = await axios.post('/re/api/data/duePsnrSave.do', toForm(form), FORM);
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
            placeholder="예: 202601001"
          />
          <span style={{ fontWeight: 'bold', color: '#555', marginLeft: '6px' }}>계좌번호</span>
          <input
            style={{ ...CTRL, width: '190px' }}
            value={searchAcc}
            onChange={(e) => setSearchAcc(e.target.value)}
            onKeyDown={(e) => { if (e.key === 'Enter') load(); }}
            placeholder="예: 00001000101"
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

      {/* 본인확인서 폼 */}
      <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px', marginBottom: '12px' }}>
        <tbody>
          <tr>
            <th style={TH}>고객번호</th>
            <td style={TD}><input style={{ ...CTRL, width: '160px', background: '#f8fafc' }} value={form.custNo} readOnly /></td>
            <th style={TH}>고객명 <span style={{ color: 'red' }}>*</span></th>
            <td style={TD}><input style={{ ...CTRL, width: '200px' }} value={form.custNm} onChange={(e) => setField('custNm', e.target.value)} /></td>
          </tr>
          <tr>
            <th style={TH}>영문법인명/영문명</th>
            <td style={TD}><input style={{ ...CTRL, width: '240px' }} value={form.custEngNm} onChange={(e) => setField('custEngNm', e.target.value)} /></td>
            <th style={TH}>생년월일</th>
            <td style={TD}><input style={{ ...CTRL, width: '120px' }} maxLength={8} value={form.birthDt} onChange={(e) => setField('birthDt', e.target.value.replace(/[^0-9]/g, ''))} /></td>
          </tr>
          <tr>
            <th style={TH}>영문이름(FirstName)</th>
            <td style={TD}><input style={{ ...CTRL, width: '200px' }} value={form.custFsNm} onChange={(e) => setField('custFsNm', e.target.value)} /></td>
            <th style={TH}>영문이름(LastName)</th>
            <td style={TD}><input style={{ ...CTRL, width: '200px' }} value={form.custLsNm} onChange={(e) => setField('custLsNm', e.target.value)} /></td>
          </tr>
          <tr>
            <th style={TH}>거주국가</th>
            <td style={TD}>
              <input style={{ ...CTRL, width: '60px' }} maxLength={3} value={form.cntryCd}
                onChange={(e) => setField('cntryCd', e.target.value.toUpperCase())} />
              <input style={{ ...CTRL, width: '120px', marginLeft: '4px', background: '#f8fafc' }} value={form.cntryNm || ''} readOnly />
              <button type="button" onClick={openCntry}
                style={{ marginLeft: '4px', padding: '2px 8px', fontSize: '11px', border: '1px solid #b8c1cc', background: '#e9edf3', color: '#334155', cursor: 'pointer' }}>
                조회
              </button>
            </td>
            <th style={TH}>전화번호</th>
            <td style={TD}><input style={{ ...CTRL, width: '160px' }} value={form.telNo} onChange={(e) => setField('telNo', e.target.value)} /></td>
          </tr>
          <tr>
            <th style={TH}>우편번호</th>
            <td style={TD}>
              <input style={{ ...CTRL, width: '90px' }} value={form.post} onChange={(e) => setField('post', e.target.value)} />
              <button type="button" onClick={openZip}
                style={{ marginLeft: '4px', padding: '2px 8px', fontSize: '11px', border: '1px solid #b8c1cc', background: '#e9edf3', color: '#334155', cursor: 'pointer' }}>
                조회
              </button>
            </td>
            <th style={TH}>외국인 여부</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '100px' }} value={form.forgeinYn} onChange={(e) => setField('forgeinYn', e.target.value)}>
                <option value="N">내국인</option>
                <option value="Y">외국인</option>
              </select>
            </td>
          </tr>
          <tr>
            <th style={TH}>기본주소</th>
            <td style={TD} colSpan={3}><input style={{ ...CTRL, width: '92%' }} value={form.baseAddr} onChange={(e) => setField('baseAddr', e.target.value)} /></td>
          </tr>
          <tr>
            <th style={TH}>상세주소</th>
            <td style={TD} colSpan={3}><input ref={dtlAddrRef} style={{ ...CTRL, width: '92%' }} value={form.dtlAddr} onChange={(e) => setField('dtlAddr', e.target.value)} placeholder="상세주소를 입력해주세요." /></td>
          </tr>
          <tr>
            <th style={TH}>영문주소</th>
            <td style={TD} colSpan={3}><input style={{ ...CTRL, width: '92%' }} value={form.engAdrs} onChange={(e) => setField('engAdrs', e.target.value)} /></td>
          </tr>
          <tr>
            <td colSpan={4} style={{ ...TD, textAlign: 'left', color: '#334155', background: '#f8fafc', lineHeight: '1.6' }}>
              가. 다음중 해당란에 체크(√)해 주시기 바랍니다. (①과 ②는 중복 선택이 가능합니다.)
            </td>
          </tr>
          <tr>
            <th style={TH}>미국 거주구분</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '120px' }} value={form.usLiveKnd} onChange={(e) => setField('usLiveKnd', e.target.value)}>
                <option value="">:: 선택 ::</option>
                <option value="01">미국 시민권자/영주권자</option>
                <option value="02">미국 거주자(체류일수)</option>
                <option value="03">미국 출생자</option>
              </select>
            </td>
            <th style={TH}>기타 거주 / 비거주</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '90px', marginRight: '6px' }} value={form.otherLiveYn} onChange={(e) => setField('otherLiveYn', e.target.value)}>
                <option value="N">N</option>
                <option value="Y">Y</option>
              </select>
              <select style={{ ...CTRL, width: '90px' }} value={form.notLiveYn} onChange={(e) => setField('notLiveYn', e.target.value)}>
                <option value="N">N</option>
                <option value="Y">Y</option>
              </select>
            </td>
          </tr>
          <tr>
            <th style={TH}>작성일자</th>
            <td style={TD}><input style={{ ...CTRL, width: '120px' }} maxLength={8} value={form.writeDt} onChange={(e) => setField('writeDt', e.target.value.replace(/[^0-9]/g, ''))} /></td>
            <th style={TH}>진행상태</th>
            <td style={TD}>
              <select style={{ ...CTRL, width: '140px' }} value={form.dueSts} onChange={(e) => setField('dueSts', e.target.value)}>
                <option value="01">1차 승인 대기</option>
                <option value="02">승인 완료</option>
                <option value="09">반려</option>
              </select>
            </td>
          </tr>
          <tr>
            <th style={TH}>비고</th>
            <td style={TD} colSpan={3}><input style={{ ...CTRL, width: '92%' }} value={form.mngBigo} onChange={(e) => setField('mngBigo', e.target.value)} /></td>
          </tr>
        </tbody>
      </table>

      {/* ■ 본인 확인 선언문 (레거시 문구) */}
      <div style={{ border: '1px solid #cbd5e1', background: '#f8fafc', padding: '10px 14px', fontSize: '12px', color: '#334155', lineHeight: '1.8', marginBottom: '12px' }}>
        <div>■ 본인은 본 확인서를 작성함에 있어 기재 내용에 오류 또는 허위가 없을을 확인하며, 기재 내용에 변경이 있을 경우 30일 이내에 귀사에 통지하겠습니다.</div>
        <div>■ 본인은 상황 변경이 있는 경우 본 확인서 작성 요청일로부터 90일 이내에 변경된 내용에 대한 본 확인서를 제출하겠습니다.</div>
        <div>■ 본인은 보고대상 금융계좌에 해당하는 경우 또는 본 서식에 요청된 정보가 제공되지 않을 경우 관련 법에 의해 개인정보 및 계좌(계약)관련 정보가 국세청에 보고되고 거주관할권 등에 제공될 수 있음을 충분히 설명듣고 이해하였습니다.</div>
      </div>

      {/* 작성 안내 (레거시 문구) */}
      <div style={{ border: '1px solid #cbd5e1', background: '#fff', padding: '10px 14px', fontSize: '12px', color: '#475569', lineHeight: '1.8', marginBottom: '16px' }}>
        <div style={{ fontWeight: '700', color: '#334155' }}>1. 고객 인적사항</div>
        <div>고객님의 성명, 생년월일, 거주지 주소, 전화번호를 기입해 주시기 바랍니다.</div>

        <div style={{ fontWeight: '700', color: '#334155', marginTop: '8px' }}>2. 해외 거주자 여부 확인</div>
        <div>(1) 가.에서 ①, ② 중 하나에 표기한 고객님께서는 나.의 영문 성명, 현재 거주지 주소(영문), 조세목적상 거주지 국가명과 납세자번호를 작성해 주시기 바랍니다.</div>
        <div>(2) 납세자번호를 제출하지 못할 경우에는 미제출 사유를 선택하시기 바라며, 미제출 사유가 '미취득'인 경우에는 그 사유를 작성하시기 바랍니다.</div>
        <div>단, 조세목적상 거주지가 미국인 경우에는 반드시 납세자번호(SSN(Social Security Number) 또는 ITIN(Individual Tax Identification Number))를 작성하셔야 합니다.</div>

        <div style={{ fontWeight: '700', color: '#334155', marginTop: '8px' }}>3. 본인 확인</div>
        <div>반드시 본인이 작성일자 및 성명을 기재 후 서명 또는 인감을 날인해 주시기 바랍니다.</div>
      </div>

      <div style={{ textAlign: 'center', marginBottom: '16px' }}>
        <button
          type="button"
          onClick={save}
          disabled={saving}
          style={{ background: '#1d6fb8', color: '#fff', border: 'none', padding: '8px 30px', borderRadius: '2px', fontWeight: '700', fontSize: '12px', cursor: 'pointer' }}
        >
          {saving ? '저장중...' : (form.exists ? '수정 저장' : '신규 저장')}
        </button>
      </div>

      {/* 국가별 실사 */}
      <div style={{ fontSize: '12px', fontWeight: 'bold', color: '#334155', margin: '0 0 6px 2px' }}>국가별 실사</div>
      <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px' }}>
        <thead>
          <tr>
            <th style={{ ...TH, width: '70px', textAlign: 'center' }}>순번</th>
            <th style={{ ...TH, width: '100px', textAlign: 'center' }}>국가코드</th>
            <th style={{ ...TH, width: '200px', textAlign: 'center' }}>납세자번호(TIN)</th>
            <th style={{ ...TH, textAlign: 'center' }}>보고상태</th>
          </tr>
        </thead>
        <tbody>
          {countries.length === 0 ? (
            <tr>
              <td colSpan={4} style={{ ...TD, textAlign: 'center', color: '#94a3b8', padding: '20px' }}>
                등록된 국가별 실사가 없습니다.
              </td>
            </tr>
          ) : (
            countries.map((c, i) => (
              <tr key={i}>
                <td style={{ ...TD, textAlign: 'center' }}>{c.cntrySeq || i + 1}</td>
                <td style={{ ...TD, textAlign: 'center' }}>{c.cntryCd}</td>
                <td style={{ ...TD, textAlign: 'center' }}>{c.tinNo}</td>
                <td style={{ ...TD, textAlign: 'center' }}>{c.rptSts}</td>
              </tr>
            ))
          )}
        </tbody>
      </table>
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
          <div style={{ width: '680px', background: '#fff', border: '1px solid #94a3b8', borderRadius: '3px' }}>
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
