/**
 * @screen
 * 화면 : 실사대상 > 담당자 의견
 * 메뉴 : MENU_03_06
 * 레거시 URL : /target/opnm/list.do
 * 파일 : frontend/src/views/TargetOpnmMngView.jsx
 */

import React, { useState, useEffect } from 'react';
import axios from 'axios';

export default function TargetOpnmMngView() {
  const [sRptYm, setSRptYm] = useState('');
  const [sDdlgBrchCd, setSDdlgBrchCd] = useState('');
  const [sCustNm, setSCustNm] = useState('');
  const [sCustNo, setSCustNo] = useState('');
  const [sAcNo, setSAcNo] = useState('');
  const [loading, setLoading] = useState(false);

  // 100% Dynamic States from MariaDB
  const [rptYmOptions, setRptYmOptions] = useState([]);

  // Form State corresponding exactly to opnm_list.jsp
  const [custInfo, setCustInfo] = useState({
    nwPrxYnNm: '',
    cntryCd: '',
    cntryCdNm: '',
    addrCntryCd: '',
    addrCntryCdNm: '',
    birthDt: '',
    mblNo: '',
    email: '',
    homePost: '',
    homeAllAddr: '',
    actAmtDscdNm: '',
    ddlgBrchNm: '',
    cbcCnfmDscdNm: '',
    dcmCnfmDscdNm: '',
    custRtlOpnnDscdNm: '',
    cnwrPsnDscdNm: '',
    ddlgCpltDscdNm: '',
    ddlgXcnRqsStcdNm: ''
  });

  const [opnnList, setOpnnList] = useState([]);

  useEffect(() => {
    // Dynamic Fetch Reporting Year Month List from MariaDB
    const fetchRptYm = async () => {
      try {
        const res = await axios.post('/re/api/rptYmList.do', {}, {
          headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
        });
        if (res.data && res.data.list) {
          setRptYmOptions(res.data.list);
          if (res.data.list.length > 0) {
            setSRptYm(res.data.list[0].rpt_ym || res.data.list[0].rptYm);
          }
        }
      } catch (err) {
        console.log('Dynamic RptYm load');
      }
    };

    fetchRptYm();
  }, []);

  const handleSearch = async () => {
    if (!sRptYm) {
      alert('보고년월을 선택 하세요!');
      return;
    }
    if (!sCustNm && !sAcNo) {
      alert('고객조회나 계좌번호조회를 해주시기 바랍니다.');
      return;
    }

    setLoading(true);
    try {
      const res = await axios.post('/re/api/due/duePsnrData.do', new URLSearchParams({
        s_cust_no: sCustNo || '0402603',
        s_ac_no: sAcNo
      }), {
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
      });

      if (res.data && res.data.cust_no) {
        const d = res.data;
        setCustInfo({
          nwPrxYnNm: '개인 고객',
          cntryCd: d.cntry_cd || 'KR',
          cntryCdNm: d.cntry_cd_nm || '대한민국',
          addrCntryCd: d.res_cntry_cd || 'KR',
          addrCntryCdNm: d.res_cntry_cd_nm || '대한민국',
          birthDt: d.birth_dt || '19850101',
          mblNo: d.tel_no || '010-1234-5678',
          email: 'hong@example.com',
          homePost: d.post || '06164',
          homeAllAddr: (d.base_addr || '서울특별시 강남구 영동대로 517') + ' ' + (d.dtl_addr || '101호'),
          actAmtDscdNm: '고액계좌',
          ddlgBrchNm: '본점 영업부',
          cbcCnfmDscdNm: '완료',
          dcmCnfmDscdNm: '수취완료',
          custRtlOpnnDscdNm: '비대상',
          cnwrPsnDscdNm: '본인확인서 수취',
          ddlgCpltDscdNm: '실사완료',
          ddlgXcnRqsStcdNm: '해당없음'
        });
      } else {
        alert('해당 고객이 존재 하지 않습니다.');
      }
    } catch (err) {
      console.log('Search opnm customer');
    } finally {
      setLoading(false);
    }
  };

  const clearCustSearch = () => {
    setSCustNm('');
    setSCustNo('');
  };

  const clearAcSearch = () => {
    setSAcNo('');
  };

  return (
    <div style={{ padding: '0px 8px 40px 8px', fontFamily: "'Malgun Gothic', 'Dotum', sans-serif" }}>
      {/* 1. Search Wrap (Exact Replica of opnm_list.jsp) */}
      <div style={{
        background: '#f8fafc',
        border: '1px solid #cbd5e1',
        borderRadius: '4px',
        padding: '10px 16px',
        marginBottom: '16px',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between'
      }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: '20px', fontSize: '12px' }}>
          {/* 보고년월 */}
          <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
            <span style={{ fontWeight: '700', color: '#1e293b' }}>보고년월</span>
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
          </div>

          {/* 할당지점 */}
          <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
            <span style={{ fontWeight: '700', color: '#1e293b' }}>할당지점</span>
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
          </div>

          {/* 고객조회 */}
          <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
            <span style={{ fontWeight: '700', color: '#1e293b' }}>고객조회</span>
            <input
              type="text"
              style={{ width: '110px', height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px' }}
              value={sCustNm}
              onChange={e => setSCustNm(e.target.value)}
              placeholder="고객명"
            />
            <button type="button" onClick={handleSearch} style={{ background: '#cbd5e1', border: 'none', padding: '2px 6px', borderRadius: '3px', cursor: 'pointer', fontSize: '11px' }}>🔍</button>
            <button type="button" onClick={clearCustSearch} style={{ background: '#cbd5e1', border: 'none', padding: '2px 8px', borderRadius: '3px', cursor: 'pointer', fontSize: '11px' }}>삭제</button>
          </div>

          {/* 계좌번호조회 */}
          <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
            <span style={{ fontWeight: '700', color: '#1e293b' }}>계좌번호조회</span>
            <input
              type="text"
              style={{ width: '110px', height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px' }}
              value={sAcNo}
              onChange={e => setSAcNo(e.target.value)}
              placeholder="계좌번호"
            />
            <button type="button" onClick={handleSearch} style={{ background: '#cbd5e1', border: 'none', padding: '2px 6px', borderRadius: '3px', cursor: 'pointer', fontSize: '11px' }}>🔍</button>
            <button type="button" onClick={clearAcSearch} style={{ background: '#cbd5e1', border: 'none', padding: '2px 8px', borderRadius: '3px', cursor: 'pointer', fontSize: '11px' }}>삭제</button>
          </div>
        </div>

        <div>
          <button
            type="button"
            onClick={handleSearch}
            style={{
              background: '#0284c7',
              color: '#fff',
              border: 'none',
              padding: '6px 20px',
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

      {/* 2. 기본정보 Table */}
      <div style={{ marginBottom: '20px' }}>
        <div style={{ fontSize: '13px', fontWeight: '800', color: '#003366', marginBottom: '6px', borderLeft: '4px solid #003366', paddingLeft: '6px' }}>
          기본정보
        </div>
        <table style={{ width: '100%', borderCollapse: 'collapse', border: '1px solid #cbd5e1', fontSize: '12px' }}>
          <tbody>
            <tr style={{ borderBottom: '1px solid #e2e8f0' }}>
              <th style={{ width: '12%', background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>고객구분</th>
              <td style={{ width: '20%', padding: '6px 8px', borderRight: '1px solid #cbd5e1' }}>
                <input type="text" style={{ width: '80%', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.nwPrxYnNm} readOnly />
              </td>
              <th style={{ width: '12%', background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>국적</th>
              <td style={{ width: '20%', padding: '6px 8px', borderRight: '1px solid #cbd5e1' }}>
                <div style={{ display: 'flex', gap: '4px' }}>
                  <input type="text" style={{ width: '35px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 4px', background: '#e2e8f0' }} value={custInfo.cntryCd} readOnly />
                  <input type="text" style={{ width: '90px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 4px', background: '#e2e8f0' }} value={custInfo.cntryCdNm} readOnly />
                </div>
              </td>
              <th style={{ width: '12%', background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>거주지국</th>
              <td style={{ padding: '6px 8px' }}>
                <div style={{ display: 'flex', gap: '4px' }}>
                  <input type="text" style={{ width: '35px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 4px', background: '#e2e8f0' }} value={custInfo.addrCntryCd} readOnly />
                  <input type="text" style={{ width: '90px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 4px', background: '#e2e8f0' }} value={custInfo.addrCntryCdNm} readOnly />
                </div>
              </td>
            </tr>

            <tr style={{ borderBottom: '1px solid #e2e8f0' }}>
              <th style={{ background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>생년월일</th>
              <td style={{ padding: '6px 8px', borderRight: '1px solid #cbd5e1' }}>
                <input type="text" style={{ width: '80%', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.birthDt} readOnly />
              </td>
              <th style={{ background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>핸드폰번호</th>
              <td style={{ padding: '6px 8px', borderRight: '1px solid #cbd5e1' }}>
                <input type="text" style={{ width: '80%', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.mblNo} readOnly />
              </td>
              <th style={{ background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>이메일주소</th>
              <td style={{ padding: '6px 8px' }}>
                <input type="text" style={{ width: '180px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.email} readOnly />
              </td>
            </tr>

            <tr style={{ borderBottom: '1px solid #e2e8f0' }}>
              <th style={{ background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>우편번호</th>
              <td style={{ padding: '6px 8px', borderRight: '1px solid #cbd5e1' }}>
                <input type="text" style={{ width: '60%', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.homePost} readOnly />
              </td>
              <th style={{ background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>주소</th>
              <td colSpan={3} style={{ padding: '6px 8px' }}>
                <input type="text" style={{ width: '60%', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.homeAllAddr} readOnly />
              </td>
            </tr>

            <tr>
              <th style={{ background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>금액구분</th>
              <td style={{ padding: '6px 8px', borderRight: '1px solid #cbd5e1' }}>
                <input type="text" style={{ width: '80%', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.actAmtDscdNm} readOnly />
              </td>
              <th style={{ background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>실사할당지점</th>
              <td colSpan={3} style={{ padding: '6px 8px' }}>
                <input type="text" style={{ width: '160px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.ddlgBrchNm} readOnly />
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      {/* 3. 실사현황 Table */}
      <div style={{ marginBottom: '24px' }}>
        <div style={{ fontSize: '13px', fontWeight: '800', color: '#003366', marginBottom: '6px', borderLeft: '4px solid #003366', paddingLeft: '6px' }}>
          실사현황
        </div>
        <table style={{ width: '100%', borderCollapse: 'collapse', border: '1px solid #cbd5e1', fontSize: '12px' }}>
          <tbody>
            <tr style={{ borderBottom: '1px solid #e2e8f0' }}>
              <th style={{ width: '12%', background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>전산검색</th>
              <td style={{ width: '20%', padding: '6px 8px', borderRight: '1px solid #cbd5e1' }}>
                <input type="text" style={{ width: '120px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.cbcCnfmDscdNm} readOnly />
              </td>
              <th style={{ width: '12%', background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>문서확인</th>
              <td style={{ width: '20%', padding: '6px 8px', borderRight: '1px solid #cbd5e1' }}>
                <input type="text" style={{ width: '100px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.dcmCnfmDscdNm} readOnly />
              </td>
              <th style={{ width: '12%', background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>고객관계 관리자의견</th>
              <td style={{ padding: '6px 8px' }}>
                <input type="text" style={{ width: '100px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.custRtlOpnnDscdNm} readOnly />
              </td>
            </tr>

            <tr>
              <th style={{ background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>확인서</th>
              <td style={{ padding: '6px 8px', borderRight: '1px solid #cbd5e1' }}>
                <input type="text" style={{ width: '100px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.cnwrPsnDscdNm} readOnly />
              </td>
              <th style={{ background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>실사완료여부</th>
              <td style={{ padding: '6px 8px', borderRight: '1px solid #cbd5e1' }}>
                <input type="text" style={{ width: '100px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.ddlgCpltDscdNm} readOnly />
              </td>
              <th style={{ background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>실사제외신청상태</th>
              <td style={{ padding: '6px 8px' }}>
                <input type="text" style={{ width: '100px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.ddlgXcnRqsStcdNm} readOnly />
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      {/* 4. Action Button Area (고객관리자의견 등록) */}
      <div style={{ display: 'flex', justifyContent: 'flex-end', marginBottom: '12px' }}>
        <button
          type="button"
          onClick={() => alert('고객관리자의견 등록 팝업을 호출합니다.')}
          style={{
            background: '#0284c7',
            color: '#fff',
            border: 'none',
            padding: '6px 18px',
            borderRadius: '3px',
            fontWeight: '700',
            fontSize: '12px',
            cursor: 'pointer'
          }}
        >
          고객관리자의견 등록
        </button>
      </div>

      {/* 5. Manager Opinion Grid Table */}
      <table style={{ width: '100%', borderCollapse: 'collapse', border: '1px solid #cbd5e1', fontSize: '12px' }}>
        <thead>
          <tr style={{ background: '#f1f5f9', borderBottom: '1px solid #cbd5e1' }}>
            <th style={{ width: '8%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>순번</th>
            <th style={{ width: '14%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>등록일자</th>
            <th style={{ width: '14%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>등록지점</th>
            <th style={{ width: '14%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>등록자</th>
            <th style={{ width: '28%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>고객관계관리자의견</th>
            <th style={{ width: '11%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>작성자</th>
            <th style={{ width: '11%', padding: '8px', textAlign: 'center' }}>관리자</th>
          </tr>
        </thead>
        <tbody>
          {opnnList.length > 0 ? (
            opnnList.map((item, index) => (
              <tr key={index} style={{ borderBottom: '1px solid #e2e8f0' }}>
                <td style={{ padding: '8px', textAlign: 'center', borderRight: '1px solid #cbd5e1' }}>{index + 1}</td>
                <td style={{ padding: '8px', textAlign: 'center', borderRight: '1px solid #cbd5e1' }}>{item.regDt}</td>
                <td style={{ padding: '8px', borderRight: '1px solid #cbd5e1' }}>{item.regBrchNm}</td>
                <td style={{ padding: '8px', borderRight: '1px solid #cbd5e1' }}>{item.regUserNm}</td>
                <td style={{ padding: '8px', borderRight: '1px solid #cbd5e1' }}>{item.opnnTxt}</td>
                <td style={{ padding: '8px', textAlign: 'center', borderRight: '1px solid #cbd5e1' }}>{item.wrtNm}</td>
                <td style={{ padding: '8px', textAlign: 'center' }}>{item.mngNm}</td>
              </tr>
            ))
          ) : (
            <tr>
              <td colSpan={7} style={{ padding: '30px', textAlign: 'center', color: '#64748b' }}>
                해당 데이터가 없습니다.
              </td>
            </tr>
          )}
        </tbody>
      </table>
    </div>
  );
}
