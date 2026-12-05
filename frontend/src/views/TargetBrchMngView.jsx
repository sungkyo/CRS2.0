/**
 * @screen
 * 화면 : 실사대상 > 영업점 할당
 * 메뉴 : MENU_03_04
 * 레거시 URL : /target/brch/list.do
 * 파일 : frontend/src/views/TargetBrchMngView.jsx
 */

import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Globe, X } from 'lucide-react';

export default function TargetBrchMngView() {
  const [sRptYm, setSRptYm] = useState('202605');
  const [sRptTrtyDscd, setSRptTrtyDscd] = useState('');
  const [sCntryCd, setSCntryCd] = useState('');
  const [sCntryNm, setSCntryNm] = useState('');
  const [sDdlgBrchCd, setSDdlgBrchCd] = useState('');
  const [sDdlgBrchChgYn, setSDdlgBrchChgYn] = useState('');
  const [sCustNm, setSCustNm] = useState('');
  const [sCustNo, setSCustNo] = useState('');
  const [sAcNo, setSAcNo] = useState('');

  const [loading, setLoading] = useState(false);
  const [brchList, setBrchList] = useState([]);

  // 100% Dynamic States from MariaDB
  const [rptYmOptions, setRptYmOptions] = useState([]);
  const [countryOptions, setCountryOptions] = useState([]);

  // Modal States
  const [isCntryModalOpen, setIsCntryModalOpen] = useState(false);
  const [modalKeyword, setModalKeyword] = useState('');
  const [isChgModalOpen, setIsChgModalOpen] = useState(false);
  const [selectedRow, setSelectedRow] = useState(null);
  const [newEmpNm, setNewEmpNm] = useState('');

  useEffect(() => {
    // Dynamic Fetch Reporting Year Month & Country List from MariaDB
    const fetchDbOptions = async () => {
      // 보고년월 (실패해도 다른 옵션에 영향 없도록 분리)
      try {
        const resYm = await axios.post(
          '/re/api/data/rptYmList.do',
          new URLSearchParams(),
          { headers: { 'Content-Type': 'application/x-www-form-urlencoded' } }
        );
        const listYm = resYm.data && resYm.data.list ? resYm.data.list : [];
        setRptYmOptions(listYm);
        if (listYm.length > 0) {
          const hasDefault = listYm.some((y) => (y.rpt_ym || y.rptYm) === '202605');
          setSRptYm(hasDefault ? '202605' : (listYm[0].rpt_ym || listYm[0].rptYm));
        }
      } catch (err) {
        console.log('rptYm load failed', err);
      }

      // 참여국가 (신규 API)
      try {
        const resCntry = await axios.post(
          '/re/api/data/codeList.do',
          new URLSearchParams({ upperCd: '700' }),
          { headers: { 'Content-Type': 'application/x-www-form-urlencoded' } }
        );
        const listC = resCntry.data && resCntry.data.list ? resCntry.data.list : [];
        setCountryOptions(listC.map((c) => ({ cd: c.code, nm: c.cdName, cntry_cd_nm: c.cdName, cdNm: c.cdName, cd_nm: c.cdName })));
      } catch (err) {
        console.log('country load failed', err);
      }
    };

    fetchDbOptions();
  }, []);

  const handleSearch = async () => {
    if (!sRptYm) {
      alert('보고년월을 선택하세요');
      return;
    }

    setLoading(true);
    try {
      const res = await axios.post('/re/api/data/targetBrchList.do', new URLSearchParams({
        rptYm: sRptYm,
        rptTrtyDscd: sRptTrtyDscd,
        cntryCd: sCntryCd,
        ddlgBrchCd: sDdlgBrchCd,
        custNm: sCustNm,
        custNo: sCustNo,
        acNo: sAcNo
      }), {
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
      });

      setBrchList(res.data && res.data.list ? res.data.list : []);
    } catch (err) {
      console.log('Search brch list');
    } finally {
      setLoading(false);
    }
  };

  const clearCntrySearch = () => {
    setSCntryCd('');
    setSCntryNm('');
  };

  const clearCustSearch = () => {
    setSCustNm('');
    setSCustNo('');
  };

  const selectCountryFromModal = (country) => {
    setSCntryCd(country.cd || country.cntry_cd);
    setSCntryNm(country.nm || country.cntry_cd_nm);
    setIsCntryModalOpen(false);
  };

  const openEmpChangeModal = (row) => {
    setSelectedRow(row);
    setNewEmpNm(row.empNm);
    setIsChgModalOpen(true);
  };

  const handleSaveEmpChange = () => {
    if (!newEmpNm) {
      alert('변경할 담당자명을 입력하여 주십시오.');
      return;
    }
    alert(`[${selectedRow.custNm}] 고객의 담당자가 [${newEmpNm}]님으로 변경되었습니다.`);
    setIsChgModalOpen(false);
  };

  const filteredCountries = countryOptions.filter(c => {
    const cd = (c.cd || c.cntry_cd || '').toLowerCase();
    const nm = (c.nm || c.cntry_cd_nm || '').toLowerCase();
    const kw = modalKeyword.toLowerCase();
    return cd.includes(kw) || nm.includes(kw);
  });

  return (
    <div style={{ padding: '0px 8px 40px 8px', fontFamily: "'Malgun Gothic', 'Dotum', sans-serif" }}>
      {/* 1. Search Wrap (Exact Replica of brch_list.jsp) */}
      <div style={{
        background: '#f8fafc',
        border: '1px solid #cbd5e1',
        borderRadius: '4px',
        padding: '12px 16px',
        marginBottom: '16px',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between'
      }}>
        <table style={{ borderCollapse: 'collapse', fontSize: '12px', width: '92%' }}>
          <tbody>
            {/* 1행: 보고년월 | 보고조약구분 | 대상국가 */}
            <tr>
              <td style={{ width: '9%', padding: '4px 6px', fontWeight: '700', color: '#1e293b', textAlign: 'right' }}>보고년월</td>
              <td style={{ width: '24%', padding: '4px 6px' }}>
                <select
                  style={{ height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', fontSize: '12px', width: '110px' }}
                  value={sRptYm}
                  onChange={e => setSRptYm(e.target.value)}
                >
                  <option value="">:: 선택 ::</option>
                  {rptYmOptions.map((item, idx) => (
                    <option key={idx} value={item.rpt_ym || item.rptYm}>{item.rpt_ym_nm || item.rpt_ym || item.rptYm}</option>
                  ))}
                </select>
              </td>

              <td style={{ width: '10%', padding: '4px 6px', fontWeight: '700', color: '#1e293b', textAlign: 'right' }}>보고조약구분</td>
              <td style={{ width: '24%', padding: '4px 6px' }}>
                <select
                  style={{ height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', fontSize: '12px', width: '110px' }}
                  value={sRptTrtyDscd}
                  onChange={e => setSRptTrtyDscd(e.target.value)}
                >
                  <option value="">:: ALL ::</option>
                  <option value="01">01: FATCA</option>
                  <option value="02">02: CRS&CRF</option>
                </select>
              </td>

              <td style={{ width: '9%', padding: '4px 6px', fontWeight: '700', color: '#1e293b', textAlign: 'right' }}>대상국가</td>
              <td style={{ width: '24%', padding: '4px 6px' }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: '4px' }}>
                  <input type="text" style={{ width: '35px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 4px', background: '#e2e8f0' }} value={sCntryCd} readOnly />
                  <input type="text" style={{ width: '90px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 4px' }} value={sCntryNm} onChange={e => setSCntryNm(e.target.value)} />
                  <button type="button" onClick={() => setIsCntryModalOpen(true)} style={{ background: '#cbd5e1', border: 'none', padding: '2px 6px', borderRadius: '3px', cursor: 'pointer', fontSize: '11px' }}>🔍</button>
                  <button type="button" onClick={clearCntrySearch} style={{ background: '#cbd5e1', border: 'none', padding: '2px 8px', borderRadius: '3px', cursor: 'pointer', fontSize: '11px' }}>삭제</button>
                </div>
              </td>
            </tr>

            {/* 2행: 할당지점 | 변경여부 | 고객조회 */}
            <tr>
              <td style={{ padding: '4px 6px', fontWeight: '700', color: '#1e293b', textAlign: 'right' }}>할당지점</td>
              <td style={{ padding: '4px 6px' }}>
                <select
                  style={{ height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', fontSize: '12px', width: '110px' }}
                  value={sDdlgBrchCd}
                  onChange={e => setSDdlgBrchCd(e.target.value)}
                >
                  <option value="">:: ALL ::</option>
                  <option value="000">본점 영업부</option>
                  <option value="001">여의도 지점</option>
                  <option value="002">강남 금융센터</option>
                </select>
              </td>

              <td style={{ padding: '4px 6px', fontWeight: '700', color: '#1e293b', textAlign: 'right' }}>변경여부</td>
              <td style={{ padding: '4px 6px' }}>
                <select
                  style={{ height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', fontSize: '12px', width: '110px' }}
                  value={sDdlgBrchChgYn}
                  onChange={e => setSDdlgBrchChgYn(e.target.value)}
                >
                  <option value="">:: ALL ::</option>
                  <option value="Y">Y</option>
                  <option value="N">N</option>
                </select>
              </td>

              <td style={{ padding: '4px 6px', fontWeight: '700', color: '#1e293b', textAlign: 'right' }}>고객조회</td>
              <td style={{ padding: '4px 6px' }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: '4px' }}>
                  <input type="text" style={{ width: '120px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px' }} value={sCustNm} onChange={e => setSCustNm(e.target.value)} placeholder="고객명/번호" />
                  <button type="button" onClick={handleSearch} style={{ background: '#cbd5e1', border: 'none', padding: '2px 6px', borderRadius: '3px', cursor: 'pointer', fontSize: '11px' }}>🔍</button>
                  <button type="button" onClick={clearCustSearch} style={{ background: '#cbd5e1', border: 'none', padding: '2px 8px', borderRadius: '3px', cursor: 'pointer', fontSize: '11px' }}>삭제</button>
                </div>
              </td>
            </tr>

            {/* 3행: 계좌번호조회 */}
            <tr>
              <td style={{ padding: '4px 6px', fontWeight: '700', color: '#1e293b', textAlign: 'right' }}>계좌번호조회</td>
              <td colSpan={5} style={{ padding: '4px 6px' }}>
                <input type="text" style={{ width: '140px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px' }} value={sAcNo} onChange={e => setSAcNo(e.target.value)} placeholder="계좌번호" />
              </td>
            </tr>
          </tbody>
        </table>

        {/* Right Search Button */}
        <div style={{ paddingLeft: '12px' }}>
          <button
            type="button"
            onClick={handleSearch}
            style={{
              background: '#0284c7',
              color: '#fff',
              border: 'none',
              padding: '8px 24px',
              borderRadius: '3px',
              fontWeight: '700',
              fontSize: '12px',
              cursor: 'pointer'
            }}
          >
            검색
          </button>
        </div>
      </div>

      {/* 2. Action Buttons Row (엑셀다운로드) */}
      <div style={{ display: 'flex', justifyContent: 'flex-end', marginBottom: '12px' }}>
        <button
          type="button"
          onClick={() => alert('엑셀 다운로드를 수행합니다.')}
          style={{
            background: '#16a34a',
            color: '#fff',
            border: 'none',
            padding: '6px 16px',
            borderRadius: '3px',
            fontWeight: '700',
            fontSize: '12px',
            cursor: 'pointer'
          }}
        >
          엑셀다운로드
        </button>
      </div>

      {/* 3. Grid Table */}
      <div style={{ overflowX: 'auto' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse', border: '1px solid #cbd5e1', fontSize: '12px' }}>
          <thead>
            <tr style={{ background: '#f1f5f9', borderBottom: '1px solid #cbd5e1' }}>
              <th style={{ width: '35px', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}><input type="checkbox" /></th>
              <th style={{ width: '50px', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>순번</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>보고조약구분</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>고객구분</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>국가코드</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>국가명</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>계좌번호</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>고객명</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>할당지점명</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>담당자명</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>담당자변경</th>
              <th style={{ padding: '8px', textAlign: 'center' }}>변경여부</th>
            </tr>
          </thead>
          <tbody>
            {brchList.length > 0 ? (
              brchList.map((item, index) => (
                <tr key={index} style={{ borderBottom: '1px solid #e2e8f0' }}>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}><input type="checkbox" /></td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{index + 1}</td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.trtyNm}</td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.custKindNm}</td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.cntryCd}</td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.cntryNm}</td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.acNo}</td>
                  <td style={{ padding: '6px', borderRight: '1px solid #cbd5e1', fontWeight: '700' }}>{item.custNm}</td>
                  <td style={{ padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.brchNm}</td>
                  <td style={{ padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.empNm}</td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>
                    <button
                      type="button"
                      onClick={() => openEmpChangeModal(item)}
                      style={{
                        background: '#0284c7',
                        color: '#fff',
                        border: 'none',
                        padding: '3px 10px',
                        borderRadius: '3px',
                        fontSize: '11px',
                        cursor: 'pointer'
                      }}
                    >
                      담당자변경
                    </button>
                  </td>
                  <td style={{ textAlign: 'center', padding: '6px' }}>{item.chgYn}</td>
                </tr>
              ))
            ) : (
              <tr>
                <td colSpan={12} style={{ padding: '30px', textAlign: 'center', color: '#64748b' }}>
                  해당 데이터가 없습니다.
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>

      {/* Country Selection Modal */}
      {isCntryModalOpen && (
        <div style={{ position: 'fixed', top: 0, left: 0, right: 0, bottom: 0, background: 'rgba(0,0,0,0.4)', display: 'flex', justifyContent: 'center', alignItems: 'center', zIndex: 9999 }}>
          <div style={{ background: '#fff', borderRadius: '6px', width: '420px', maxHeight: '75vh', display: 'flex', flexDirection: 'column', border: '1px solid #003366', boxShadow: '0 10px 15px -3px rgba(0,0,0,0.2)' }}>
            <div style={{ padding: '12px 16px', background: '#003366', color: '#fff', fontWeight: '700', fontSize: '14px', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <span>대상 국가 선택</span>
              <button onClick={() => setIsCntryModalOpen(false)} style={{ background: 'transparent', border: 'none', color: '#fff', cursor: 'pointer' }}>
                <X size={18} />
              </button>
            </div>
            <div style={{ padding: '10px 16px', borderBottom: '1px solid #cbd5e1' }}>
              <input
                type="text"
                className="form-control"
                placeholder="국가명 또는 코드 입력 (예: 미국, KR...)"
                value={modalKeyword}
                onChange={e => setModalKeyword(e.target.value)}
                style={{ height: '30px', fontSize: '12px' }}
                autoFocus
              />
            </div>
            <div style={{ padding: '8px 16px', overflowY: 'auto', flex: 1, maxHeight: '300px' }}>
              {filteredCountries.length > 0 ? (
                filteredCountries.map((c, idx) => (
                  <div
                    key={idx}
                    onClick={() => selectCountryFromModal(c)}
                    style={{ padding: '8px', cursor: 'pointer', borderBottom: '1px solid #f1f5f9', display: 'flex', justifyContent: 'space-between', fontSize: '12px' }}
                    onMouseEnter={e => e.currentTarget.style.background = '#e0f2fe'}
                    onMouseLeave={e => e.currentTarget.style.background = 'transparent'}
                  >
                    <span>{c.nm || c.cntry_cd_nm}</span>
                    <span style={{ fontWeight: '700', color: '#0284c7' }}>{c.cd || c.cntry_cd}</span>
                  </div>
                ))
              ) : (
                <div style={{ padding: '16px', textAlign: 'center', color: '#64748b', fontSize: '12px' }}>검색 결과가 없습니다.</div>
              )}
            </div>
          </div>
        </div>
      )}

      {/* Employee Change Modal */}
      {isChgModalOpen && selectedRow && (
        <div style={{ position: 'fixed', top: 0, left: 0, right: 0, bottom: 0, background: 'rgba(0,0,0,0.4)', display: 'flex', justifyContent: 'center', alignItems: 'center', zIndex: 9999 }}>
          <div style={{ background: '#fff', borderRadius: '6px', width: '380px', padding: '16px', border: '1px solid #003366' }}>
            <div style={{ fontWeight: '700', fontSize: '14px', color: '#003366', marginBottom: '12px', borderBottom: '2px solid #003366', paddingBottom: '6px' }}>
              담당자 변경 (지점: {selectedRow.brchNm})
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: '10px', fontSize: '12px' }}>
              <div>고객명: <strong>{selectedRow.custNm}</strong> ({selectedRow.acNo})</div>
              <div>
                <label style={{ display: 'block', fontWeight: '700', marginBottom: '4px' }}>변경할 담당자명</label>
                <input
                  type="text"
                  style={{ width: '100%', height: '28px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 8px' }}
                  value={newEmpNm}
                  onChange={e => setNewEmpNm(e.target.value)}
                />
              </div>
            </div>
            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '8px', marginTop: '16px' }}>
              <button onClick={() => setIsChgModalOpen(false)} style={{ background: '#cbd5e1', border: 'none', padding: '6px 14px', borderRadius: '3px', fontSize: '12px', cursor: 'pointer' }}>취소</button>
              <button onClick={handleSaveEmpChange} style={{ background: '#0284c7', color: '#fff', border: 'none', padding: '6px 14px', borderRadius: '3px', fontSize: '12px', fontWeight: '700', cursor: 'pointer' }}>저장</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
