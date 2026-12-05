/**
 * @screen
 * 화면 : 실사대상 > 실사관리
 * 메뉴 : MENU_03_03
 * 레거시 URL : /target/user/list.do
 * 파일 : frontend/src/views/TargetUserMngView.jsx
 */

import React, { useState, useEffect } from 'react';
import axios from 'axios';
import '../styles/target-user.css';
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
  const [branchOptions, setBranchOptions] = useState([]);
  const [codes, setCodes] = useState({ trty: [], custKind: [], nwPrx: [], amt: [], cplt: [], clsn: [], rsl: [] });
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

      // 할당지점 (DB: CZ035C00)
      try {
        const resBrch = await axios.post(
          '/re/api/data/branchList.do',
          new URLSearchParams(),
          { headers: { 'Content-Type': 'application/x-www-form-urlencoded' } }
        );
        setBranchOptions(resBrch.data && resBrch.data.list ? resBrch.data.list : []);
      } catch (err) {
        console.log('branch load failed', err);
      }

      // 필터 코드값 (하드코딩 제거, DB CZ016C00)
      const groups = [
        ['trty', 'GD_M_DDLG.RPT_TRTY_DSCD'],
        ['custKind', 'CUST_KND'],
        ['nwPrx', '707'],
        ['amt', 'GD_M_DDLG.ACT_AMT_DSCD'],
        ['cplt', 'GD_M_DDLG.DDLG_CPLT_YN'],
        ['clsn', 'GD_M_DDLG.CLSN_YN'],
        ['rsl', 'GD_M_DDLG.DDLG_RSL_DSCD'],
      ];
      const loaded = {};
      for (const [key, group] of groups) {
        try {
          const res = await axios.post(
            '/re/api/data/codeList.do',
            new URLSearchParams({ upperCd: group }),
            { headers: { 'Content-Type': 'application/x-www-form-urlencoded' } }
          );
          loaded[key] = res.data && res.data.list ? res.data.list : [];
        } catch (err) {
          loaded[key] = [];
        }
      }
      setCodes(loaded);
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

  // 헤더 체크박스: 전체 선택 / 전체 해제
  const toggleAll = (checked) => {
    if (checked) {
      setCheckedCustNos(targetList.map((it) => it.custNo));
    } else {
      setCheckedCustNos([]);
    }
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
        ddlgObjDscd: sDdlgObjYn,
        nwPrxYn: sNwPrxYn,
        actAmtDscd: sActAmtDscd,
        ddlgRslDscd: sDdlgRslDscd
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
    <div className="tu-page">
      {/* 검색 영역 */}
      <div className="tu-search">
        <table className="tu-search-table">
          <tbody>
            {/* 1행: 보고년월 | 보고조약구분 | 대상국가 */}
            <tr>
              <td className="tu-label w1">보고년월</td>
              <td className="tu-cell w1">
                <select className="tu-select" value={sRptYm} onChange={e => setSRptYm(e.target.value)}>
                  <option value="">:: 선택 ::</option>
                  {rptYmOptions.map((item, idx) => (
                    <option key={idx} value={item.rpt_ym || item.rptYm}>
                      {item.rpt_ym_nm || item.rpt_ym || item.rptYm}
                    </option>
                  ))}
                </select>
              </td>

              <td className="tu-label w2">보고조약구분</td>
              <td className="tu-cell w1">
                <select className="tu-select" value={sRptTrtyDscd} onChange={e => setSRptTrtyDscd(e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {codes.trty.map((c, i) => (
                    <option key={i} value={c.code}>{c.code}: {c.cdName}</option>
                  ))}
                </select>
              </td>

              <td className="tu-label w1">대상국가</td>
              <td className="tu-cell w1">
                <div className="tu-inline">
                  <input type="text" className="tu-input code" value={sCntryCd} readOnly />
                  <input type="text" className="tu-input country" value={sCntryNm} onChange={e => setSCntryNm(e.target.value)} />
                  <button type="button" className="tu-btn-mini" onClick={() => setIsModalOpen(true)}>🔍</button>
                  <button type="button" className="tu-btn-mini wide" onClick={clearCntrySearch}>삭제</button>
                </div>
              </td>
            </tr>

            {/* 2행: 할당지점 | 고객구분 | 고객조회 */}
            <tr>
              <td className="tu-label">할당지점</td>
              <td className="tu-cell">
                <select className="tu-select" value={sDdlgBrchCd} onChange={e => setSDdlgBrchCd(e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {branchOptions.map((b, i) => (
                    <option key={i} value={b.brchCd}>{b.brchNm}</option>
                  ))}
                </select>
              </td>

              <td className="tu-label">고객구분</td>
              <td className="tu-cell">
                <select className="tu-select" value={sCustKind} onChange={e => setSCustKind(e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {codes.custKind.map((c, i) => (
                    <option key={i} value={c.code}>{c.cdName}</option>
                  ))}
                </select>
              </td>

              <td className="tu-label">고객조회</td>
              <td className="tu-cell">
                <div className="tu-inline">
                  <input type="text" className="tu-input cust" value={sCustNm} onChange={e => setSCustNm(e.target.value)} placeholder="고객명/번호" />
                  <button type="button" className="tu-btn-mini" onClick={handleSearch}>🔍</button>
                  <button type="button" className="tu-btn-mini wide" onClick={clearCustSearch}>삭제</button>
                </div>
              </td>
            </tr>

            {/* 3행: 신규여부 | 금액구분 | 실사완료여부 */}
            <tr>
              <td className="tu-label">신규여부</td>
              <td className="tu-cell">
                <select className="tu-select" value={sNwPrxYn} onChange={e => setSNwPrxYn(e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {codes.nwPrx.map((c, i) => (
                    <option key={i} value={c.code}>{c.cdName}</option>
                  ))}
                </select>
              </td>

              <td className="tu-label">금액구분</td>
              <td className="tu-cell">
                <select className="tu-select" value={sActAmtDscd} onChange={e => setSActAmtDscd(e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {codes.amt.map((c, i) => (
                    <option key={i} value={c.code}>{c.cdName}</option>
                  ))}
                </select>
              </td>

              <td className="tu-label">실사완료여부</td>
              <td className="tu-cell">
                <select className="tu-select" value={sDdlgCpltYn} onChange={e => setSDdlgCpltYn(e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {codes.cplt.map((c, i) => (
                    <option key={i} value={c.code}>{c.cdName}</option>
                  ))}
                </select>
              </td>
            </tr>

            {/* 4행: 마감여부 | 실사대상 | 실사결과 */}
            <tr>
              <td className="tu-label">마감여부</td>
              <td className="tu-cell">
                <select className="tu-select" value={sClsnYn} onChange={e => setSClsnYn(e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {codes.clsn.map((c, i) => (
                    <option key={i} value={c.code}>{c.cdName}</option>
                  ))}
                </select>
              </td>

              <td className="tu-label">실사대상</td>
              <td className="tu-cell">
                <select className="tu-select" value={sDdlgObjYn} onChange={e => setSDdlgObjYn(e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {objOptions.map((c, i) => (
                    <option key={i} value={c.code}>{c.code}: {c.cdName}</option>
                  ))}
                </select>
              </td>

              <td className="tu-label">실사결과</td>
              <td className="tu-cell">
                <select className="tu-select" value={sDdlgRslDscd} onChange={e => setSDdlgRslDscd(e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {codes.rsl.map((c, i) => (
                    <option key={i} value={c.code}>{c.cdName}</option>
                  ))}
                </select>
              </td>
            </tr>

            {/* 5행: 계좌번호조회 */}
            <tr>
              <td className="tu-label">계좌번호조회</td>
              <td className="tu-cell" colSpan={5}>
                <input type="text" className="tu-input acct" value={sAcNo} onChange={e => setSAcNo(e.target.value)} placeholder="계좌번호" />
              </td>
            </tr>
          </tbody>
        </table>

        <div className="tu-search-actions">
          <button type="button" className="tu-btn-search" onClick={handleSearch}>검색</button>
        </div>
      </div>

      {/* 버튼 툴바 */}
      <div className="tu-toolbar">
        <div className="tu-toolbar-group">
          <button type="button" className="tu-btn green">SMS발송</button>
          <button type="button" className="tu-btn green">고객접촉내역등록</button>
          <button type="button" className="tu-btn green">엑셀다운로드</button>
        </div>

        <div className="tu-toolbar-group">
          <button type="button" className="tu-btn blue">실사제외신청</button>
          <button type="button" className="tu-btn blue">실사제외취소</button>
          <button type="button" className="tu-btn dark">마감</button>
          <button type="button" className="tu-btn red">마감해제</button>
        </div>
      </div>

      {/* 그리드 */}
      <div className="tu-grid-wrap">
        <table className="tu-grid">
          <thead>
            <tr>
              <th className="check">
                <input
                  type="checkbox"
                  title="전체 선택"
                  checked={targetList.length > 0 && checkedCustNos.length === targetList.length}
                  onChange={(e) => toggleAll(e.target.checked)}
                />
              </th>
              <th>순번</th>
              <th>보고조약</th>
              <th>마감</th>
              <th>실사제외</th>
              <th>할당지점</th>
              <th>담당자명</th>
              <th>국가</th>
              <th>고객구분</th>
              <th>신규/기존</th>
              <th>금액(원화)</th>
              <th>계좌번호</th>
              <th>고객명</th>
              <th>핸드폰번호</th>
              <th>전화번호</th>
              <th>우편번호</th>
              <th>이메일주소</th>
            </tr>
          </thead>
          <tbody>
            {targetList.length > 0 ? (
              targetList.map((item, idx) => (
                <tr key={idx}>
                  <td className="c">
                    <input type="checkbox" checked={checkedCustNos.includes(item.custNo)} onChange={() => toggleCust(item.custNo)} />
                  </td>
                  <td className="c">{idx + 1}</td>
                  <td className="c">{item.trtyNm}</td>
                  <td className="c">{item.clsnYn}</td>
                  <td className="c">{item.xcnYn}</td>
                  <td className="l">{item.brchNm}</td>
                  <td className="l">{item.empNm}</td>
                  <td className="c">{item.cntryNm}</td>
                  <td className="c">{item.custKindNm}</td>
                  <td className="c">{item.nwPrxYnNm}</td>
                  <td className="r">{formatAmt(item.balAmt)}</td>
                  <td className="c">{item.acNo}</td>
                  <td className="l b">{item.custNm}</td>
                  <td className="c">{item.mblNo}</td>
                  <td className="c">{item.telNo}</td>
                  <td className="c">{item.post}</td>
                  <td className="l">{item.email}</td>
                </tr>
              ))
            ) : (
              <tr>
                <td className="empty" colSpan={17}>해당 데이터가 없습니다.</td>
              </tr>
            )}
          </tbody>
        </table>
      </div>

      {/* 국가 선택 모달 */}
      {isModalOpen && (
        <div className="tu-modal-overlay">
          <div className="tu-modal">
            <div className="tu-modal-head">
              <span>대상 국가 선택 (MariaDB)</span>
              <button className="tu-modal-close" onClick={() => setIsModalOpen(false)}>
                <X size={18} />
              </button>
            </div>

            <div className="tu-modal-search">
              <input
                type="text"
                className="form-control"
                placeholder="국가명 또는 코드 입력 (예: 미국, KR...)"
                value={modalKeyword}
                onChange={e => setModalKeyword(e.target.value)}
                autoFocus
              />
            </div>

            <div className="tu-modal-body">
              {filteredCountries.length > 0 ? (
                filteredCountries.map((c, idx) => (
                  <div key={idx} className="tu-modal-item" onClick={() => selectCountryFromModal(c)}>
                    <span>{c.nm || c.cntry_cd_nm}</span>
                    <span className="code">{c.cd || c.cntry_cd}</span>
                  </div>
                ))
              ) : (
                <div className="tu-modal-empty">검색 결과가 없습니다.</div>
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
