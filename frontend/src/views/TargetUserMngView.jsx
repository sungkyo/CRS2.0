import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Globe, X } from 'lucide-react';

export default function TargetUserMngView() {
  const [sRptYm, setSRptYm] = useState('202605');
  const [sRptTrtyDscd, setSRptTrtyDscd] = useState('');
  const [sCntryCd, setSCntryCd] = useState('');
  const [sCntryNm, setSCntryNm] = useState('');
  const [sDdlgBrchCd, setSDdlgBrchCd] = useState('');
  const [sCustKind, setSCustKind] = useState('');
  const [sCustNm, setSCustNm] = useState('');
  const [sCustNo, setSCustNo] = useState('');
  const [sNwPrxYn, setSNwPrxYn] = useState('');
  const [sActAmtDscd, setSActAmtDscd] = useState('');
  const [sDdlgCpltYn, setSDdlgCpltYn] = useState('');
  const [sClsnYn, setSClsnYn] = useState('');
  const [sDdlgObjYn, setSDdlgObjYn] = useState('');
  const [sDdlgRslDscd, setSDdlgRslDscd] = useState('');
  const [sAcNo, setSAcNo] = useState('');

  const [loading, setLoading] = useState(false);
  const [targetList, setTargetList] = useState([]);

  // 100% Dynamic States from MariaDB
  const [rptYmOptions, setRptYmOptions] = useState([]);
  const [countryOptions, setCountryOptions] = useState([]);
  const [objOptions, setObjOptions] = useState([]);
  const [checkedCustNos, setCheckedCustNos] = useState([]);

  // Country Modal State
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [modalKeyword, setModalKeyword] = useState('');

  useEffect(() => {
    // Dynamic Fetch Reporting Year Month & Participating Country List from MariaDB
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
          if (hasDefault) {
            setSRptYm('202605');
          } else {
            setSRptYm(listYm[0].rpt_ym || listYm[0].rptYm);
          }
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


      // 실사대상 구분 코드 (01 실사대상 / 02 실사비대상 / 03 기타)
      try {
        const resObj = await axios.post(
          '/re/api/data/codeList.do',
          new URLSearchParams({ upperCd: 'GD_M_DDLG.DDLG_OBJ_DSCD' }),
          { headers: { 'Content-Type': 'application/x-www-form-urlencoded' } }
        );
        setObjOptions(resObj.data && resObj.data.list ? resObj.data.list : []);
      } catch (err) {
        console.log('obj load failed', err);
      }
    };

    fetchDbOptions();
  }, []);

  // 금액 숫자 표기 (천단위 콤마)
  const formatAmt = (v) => {
    const num = Number(String(v === null || v === undefined || v === '' ? '0' : v).replace(/[^0-9.-]/g, ''));
    if (Number.isNaN(num) || num < 0) return '0';
    return num.toLocaleString('ko-KR');
  };
  const toggleCust = (custNo) => {
    setCheckedCustNos((prev) => (prev.includes(custNo) ? prev.filter((x) => x !== custNo) : [...prev, custNo]));
  };

  const handleSearch = async () => {
    if (!sRptYm) {
      alert('보고년월을 선택 하세요!');
      return;
    }

    setLoading(true);
    try {
      const res = await axios.post('/re/api/data/targetUserList.do', new URLSearchParams({
        rptYm: sRptYm,
        rptTrtyDscd: sRptTrtyDscd,
        custKind: sCustKind,
        custNm: sCustNm,
        custNo: sCustNo,
        acNo: sAcNo,
        ddlgBrchCd: sDdlgBrchCd,
        clsnYn: sClsnYn,
        ddlgCpltYn: sDdlgCpltYn,
        cntryCd: sCntryCd,
        ddlgObjDscd: sDdlgObjYn
      }), {
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
      });

      if (res.data && res.data.list) {
        setTargetList(res.data.list);
      } else {
        setTargetList([]);
      }
    } catch (err) {
      console.log('Search target user from DB');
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
    setIsModalOpen(false);
  };

  const filteredCountries = countryOptions.filter(c => {
    const cd = (c.cd || c.cntry_cd || '').toLowerCase();
    const nm = (c.nm || c.cntry_cd_nm || '').toLowerCase();
    const kw = modalKeyword.toLowerCase();
    return cd.includes(kw) || nm.includes(kw);
  });

  return (
    <div style={{ padding: '0px 8px 40px 8px', fontFamily: "'Malgun Gothic', 'Dotum', sans-serif" }}>
      {/* Search Header Box */}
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
                  <button type="button" onClick={() => setIsModalOpen(true)} style={{ background: '#cbd5e1', border: 'none', padding: '2px 6px', borderRadius: '3px', cursor: 'pointer', fontSize: '11px' }}>🔍</button>
                  <button type="button" onClick={clearCntrySearch} style={{ background: '#cbd5e1', border: 'none', padding: '2px 8px', borderRadius: '3px', cursor: 'pointer', fontSize: '11px' }}>삭제</button>
                </div>
              </td>
            </tr>

            {/* 2행: 할당지점 | 고객구분 | 고객조회 */}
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

              <td style={{ padding: '4px 6px', fontWeight: '700', color: '#1e293b', textAlign: 'right' }}>고객구분</td>
              <td style={{ padding: '4px 6px' }}>
                <select
                  style={{ height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', fontSize: '12px', width: '110px' }}
                  value={sCustKind}
                  onChange={e => setSCustKind(e.target.value)}
                >
                  <option value="">:: ALL ::</option>
                  <option value="1">개인</option>
                  <option value="2">법인</option>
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

            {/* 3행: 신규여부 | 금액구분 | 실사완료여부 */}
            <tr>
              <td style={{ padding: '4px 6px', fontWeight: '700', color: '#1e293b', textAlign: 'right' }}>신규여부</td>
              <td style={{ padding: '4px 6px' }}>
                <select
                  style={{ height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', fontSize: '12px', width: '110px' }}
                  value={sNwPrxYn}
                  onChange={e => setSNwPrxYn(e.target.value)}
                >
                  <option value="">:: ALL ::</option>
                  <option value="Y">신규</option>
                  <option value="N">기존</option>
                </select>
              </td>

              <td style={{ padding: '4px 6px', fontWeight: '700', color: '#1e293b', textAlign: 'right' }}>금액구분</td>
              <td style={{ padding: '4px 6px' }}>
                <select
                  style={{ height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', fontSize: '12px', width: '110px' }}
                  value={sActAmtDscd}
                  onChange={e => setSActAmtDscd(e.target.value)}
                >
                  <option value="">:: ALL ::</option>
                  <option value="HIGH">고액계좌</option>
                  <option value="LOW">저액계좌</option>
                </select>
              </td>

              <td style={{ padding: '4px 6px', fontWeight: '700', color: '#1e293b', textAlign: 'right' }}>실사완료여부</td>
              <td style={{ padding: '4px 6px' }}>
                <select
                  style={{ height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', fontSize: '12px', width: '110px' }}
                  value={sDdlgCpltYn}
                  onChange={e => setSDdlgCpltYn(e.target.value)}
                >
                  <option value="">:: ALL ::</option>
                  <option value="Y">완료</option>
                  <option value="N">미완료</option>
                </select>
              </td>
            </tr>

            {/* 4행: 마감여부 | 실사대상 | 실사결과 */}
            <tr>
              <td style={{ padding: '4px 6px', fontWeight: '700', color: '#1e293b', textAlign: 'right' }}>마감여부</td>
              <td style={{ padding: '4px 6px' }}>
                <select
                  style={{ height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', fontSize: '12px', width: '110px' }}
                  value={sClsnYn}
                  onChange={e => setSClsnYn(e.target.value)}
                >
                  <option value="">:: ALL ::</option>
                  <option value="Y">마감</option>
                  <option value="N">미마감</option>
                </select>
              </td>

              <td style={{ padding: '4px 6px', fontWeight: '700', color: '#1e293b', textAlign: 'right' }}>실사대상</td>
              <td style={{ padding: '4px 6px' }}>
                <select
                  style={{ height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', fontSize: '12px', width: '110px' }}
                  value={sDdlgObjYn}
                  onChange={e => setSDdlgObjYn(e.target.value)}
                >
                  <option value="">:: ALL ::</option>
                  {objOptions.map((c, i) => (
                    <option key={i} value={c.code}>{c.code}: {c.cdName}</option>
                  ))}
                </select>
              </td>

              <td style={{ padding: '4px 6px', fontWeight: '700', color: '#1e293b', textAlign: 'right' }}>실사결과</td>
              <td style={{ padding: '4px 6px' }}>
                <select
                  style={{ height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', fontSize: '12px', width: '110px' }}
                  value={sDdlgRslDscd}
                  onChange={e => setSDdlgRslDscd(e.target.value)}
                >
                  <option value="">:: ALL ::</option>
                  <option value="PASS">적격</option>
                  <option value="FAIL">부적격</option>
                </select>
              </td>
            </tr>

            {/* 5행: 계좌번호조회 */}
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
              padding: '10px 24px',
              borderRadius: '3px',
              fontWeight: '700',
              fontSize: '13px',
              cursor: 'pointer'
            }}
          >
            검색
          </button>
        </div>
      </div>

      {/* Action Buttons Row */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', margin: '12px 0' }}>
        <div style={{ display: 'flex', gap: '8px', alignItems: 'center' }}>
          <button type="button" style={{ background: '#16a34a', color: '#fff', border: 'none', padding: '6px 14px', borderRadius: '3px', fontWeight: '700', fontSize: '12px', cursor: 'pointer' }}>
            SMS발송
          </button>
          <button type="button" style={{ background: '#16a34a', color: '#fff', border: 'none', padding: '6px 14px', borderRadius: '3px', fontWeight: '700', fontSize: '12px', cursor: 'pointer' }}>
            고객접촉내역등록
          </button>
          <button type="button" style={{ background: '#16a34a', color: '#fff', border: 'none', padding: '6px 14px', borderRadius: '3px', fontWeight: '700', fontSize: '12px', cursor: 'pointer' }}>
            엑셀다운로드
          </button>
        </div>

        <div style={{ display: 'flex', gap: '8px' }}>
          <button type="button" style={{ background: '#0284c7', color: '#fff', border: 'none', padding: '6px 14px', borderRadius: '3px', fontWeight: '700', fontSize: '12px', cursor: 'pointer' }}>
            실사제외신청
          </button>
          <button type="button" style={{ background: '#0284c7', color: '#fff', border: 'none', padding: '6px 14px', borderRadius: '3px', fontWeight: '700', fontSize: '12px', cursor: 'pointer' }}>
            실사제외취소
          </button>
          <button type="button" style={{ background: '#0f172a', color: '#fff', border: 'none', padding: '6px 14px', borderRadius: '3px', fontWeight: '700', fontSize: '12px', cursor: 'pointer' }}>
            마감
          </button>
          <button type="button" style={{ background: '#dc2626', color: '#fff', border: 'none', padding: '6px 14px', borderRadius: '3px', fontWeight: '700', fontSize: '12px', cursor: 'pointer' }}>
            마감해제
          </button>
        </div>
      </div>

      {/* Grid Table */}
      <div style={{ overflowX: 'auto' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse', border: '1px solid #cbd5e1', fontSize: '11px', whiteSpace: 'nowrap' }}>
          <thead>
            <tr style={{ background: '#f1f5f9', borderBottom: '1px solid #cbd5e1' }}>
              <th style={{ width: '30px', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>
                <input type="checkbox" />
              </th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>순번</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>보고조약</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>마감</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>실사제외</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>할당지점</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>담당자명</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>국가</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>고객구분</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>신규/기존</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>금액(원화)</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>계좌번호</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>고객명</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>핸드폰번호</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>전화번호</th>
              <th style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>우편번호</th>
              <th style={{ padding: '8px', textAlign: 'center' }}>이메일주소</th>
            </tr>
          </thead>
          <tbody>
            {targetList.length > 0 ? (
              targetList.map((item, idx) => (
                <tr key={idx} style={{ borderBottom: '1px solid #e2e8f0' }}>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>
                    <input type="checkbox" checked={checkedCustNos.includes(item.custNo)} onChange={() => toggleCust(item.custNo)} />
                  </td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{idx + 1}</td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.trtyNm}</td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.clsnYn}</td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.xcnYn}</td>
                  <td style={{ padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.brchNm}</td>
                  <td style={{ padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.empNm}</td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.cntryNm}</td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.custKindNm}</td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.nwPrxYnNm}</td>
                  <td style={{ textAlign: 'right', padding: '6px 8px', borderRight: '1px solid #cbd5e1', whiteSpace: 'nowrap' }}>{formatAmt(item.balAmt)}</td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.acNo}</td>
                  <td style={{ padding: '6px', borderRight: '1px solid #cbd5e1', fontWeight: '700' }}>{item.custNm}</td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.mblNo}</td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.telNo}</td>
                  <td style={{ textAlign: 'center', padding: '6px', borderRight: '1px solid #cbd5e1' }}>{item.post}</td>
                  <td style={{ padding: '6px' }}>{item.email}</td>
                </tr>
              ))
            ) : (
              <tr>
                <td colSpan={17} style={{ padding: '30px', textAlign: 'center', color: '#64748b' }}>
                  해당 데이터가 없습니다.
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>

      {/* Dynamic Country Modal */}
      {isModalOpen && (
        <div style={{ position: 'fixed', top: 0, left: 0, right: 0, bottom: 0, background: 'rgba(0,0,0,0.4)', display: 'flex', justifyContent: 'center', alignItems: 'center', zIndex: 9999 }}>
          <div style={{ background: '#fff', borderRadius: '6px', width: '420px', maxHeight: '75vh', display: 'flex', flexDirection: 'column', border: '1px solid #003366', boxShadow: '0 10px 15px -3px rgba(0,0,0,0.2)' }}>
            <div style={{ padding: '12px 16px', background: '#003366', color: '#fff', fontWeight: '700', fontSize: '14px', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <span>대상 국가 선택 (MariaDB)</span>
              <button onClick={() => setIsModalOpen(false)} style={{ background: 'transparent', border: 'none', color: '#fff', cursor: 'pointer' }}>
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
    </div>
  );
}
