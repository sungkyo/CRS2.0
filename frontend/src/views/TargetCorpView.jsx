/**
 * @screen
 * 화면 : 실사대상 > 법인 대상자 조회
 * 메뉴 : MENU_03_02
 * 레거시 URL : /target/corp/list.do
 * 파일 : frontend/src/views/TargetCorpView.jsx
 */

import React, { useState, useEffect } from 'react';
import axios from 'axios';

export default function TargetCorpView() {
  const [sRptYm, setSRptYm] = useState('202605');
  const [sCustNm, setSCustNm] = useState('');
  const [sCustNo, setSCustNo] = useState('');
  const [sAcNo, setSAcNo] = useState('');
  const [activeTab, setActiveTab] = useState('1');
  const [loading, setLoading] = useState(false);

  // 100% DB Dynamic States
  const [rptYmOptions, setRptYmOptions] = useState([]);

  useEffect(() => {
    // Dynamic Fetch Reporting Year Month List from MariaDB
    const fetchRptYm = async () => {
      try {
        const res = await axios.post('/re/api/data/rptYmList.do', {}, {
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

  const [custInfo, setCustInfo] = useState({
    nwPrxYnNm: '법인 고객',
    cpNo: '110111-1234567',
    bzrNo: '120-81-12345',
    cntryCd: 'KR',
    cntryCdNm: '대한민국',
    ddlgBrchNm: '본점 영업부',
    cbcCnfmDscdNm: '완료',
    dcmCnfmDscdNm: '수취완료',
    custRtlOpnnDscdNm: '비대상',
    cnwrPsnDscdNm: '본인확인서 수취',
    ddlgCpltDscdNm: '실사완료',
    ddlgXcnRqsStcdNm: '해당없음'
  });

  const [historyList, setHistoryList] = useState([]);
  const [reportList, setReportList] = useState([]);
  const [acctList, setAcctList] = useState([]);
  const [searchList, setSearchList] = useState([]);
  const [xcnList, setXcnList] = useState([]);

  // 실사대상조회에서 넘어온 값이 있으면 자동 조회
  useEffect(() => {
    try {
      const raw = sessionStorage.getItem('targetOpen');
      if (!raw) return;
      sessionStorage.removeItem('targetOpen');
      const info = JSON.parse(raw);
      if (info.rptYm) setSRptYm(info.rptYm);
      if (info.custNm) setSCustNm(info.custNm);
      if (info.acNo) setSAcNo(info.acNo);
      if (info.custNo) setSCustNo(info.custNo);
      fetchTarget({
        rptYm: info.rptYm || '',
        custNo: info.custNo || '',
        custNm: info.custNm || '',
        acNo: info.acNo || ''
      });
    } catch (e) {
      // 무시
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // 법인 대상자 조회 (신규 API)
  const fetchTarget = async (p) => {
    setLoading(true);
    try {
      const res = await axios.post(
        '/re/api/data/targetCorpList.do',
        new URLSearchParams({
          rptYm: p.rptYm || '',
          custNo: p.custNo || '',
          custNm: p.custNm || '',
          acNo: p.acNo || ''
        }),
        { headers: { 'Content-Type': 'application/x-www-form-urlencoded' } }
      );
      const list = res.data && res.data.list ? res.data.list : [];
      if (list.length === 0) {
        setHistoryList([]);
        alert('해당 법인 고객이 존재 하지 않습니다.');
        return;
      }
      const d = list[0];
      setCustInfo(prev => ({
        ...prev,
        nwPrxYnNm: '법인 고객',
        cpNo: d.cpr_no || '',
        bzrNo: d.bzr_no || '',
        cntryCd: d.cntry_cd || '',
        cntryCdNm: d.cntry_cd_nm || '',
        ddlgBrchNm: d.ddlg_brch_nm || '',
        cbcCnfmDscdNm: d.cbc_cnfm_dscd_nm || '',
        dcmCnfmDscdNm: d.dcm_cnfm_dscd_nm || '',
        custRtlOpnnDscdNm: d.cust_rtl_opnn_dscd_nm || '',
        cnwrPsnDscdNm: d.cnwr_psn_dscd_nm || '',
        ddlgCpltDscdNm: d.ddlg_cplt_yn_nm || '',
        ddlgXcnRqsStcdNm: d.xcn_rqs_stcd_nm || ''
      }));
      // 탭 그리드가 사용하는 camelCase 형태로 매핑
      setReportList(res.data && res.data.reportList ? res.data.reportList : []);
      setAcctList(res.data && res.data.acctList ? res.data.acctList : []);
      setSearchList(res.data && res.data.searchList ? res.data.searchList : []);
      setXcnList(res.data && res.data.xcnList ? res.data.xcnList : []);
      setHistoryList(list.map((it) => ({
        rmndBsDt: it.rmnd_bs_dt_nm || '',
        ddlgCpltDt: it.ddlg_cplt_dt_nm || '',
        ddlgTxt: it.rpt_obj_yn ? ('보고여부 ' + it.rpt_obj_yn) : '',
        ddlgRslDscdNm: it.ddlg_rsl_dscd_nm || '',
        ddlgBrchNm: it.ddlg_brch_nm || ''
      })));
    } catch (err) {
      alert('법인 고객 데이터 조회 중 오류가 발생했습니다.');
    } finally {
      setLoading(false);
    }
  };
  const handleSearch = async () => {
    if (!sRptYm) {
      alert('보고년월을 선택하세요!');
      return;
    }
    if (!sCustNm && !sAcNo) {
      alert('고객조회나 계좌번호조회를 해주시기 바랍니다.');
      return;
    }

    await fetchTarget({ rptYm: sRptYm, custNo: sCustNo, custNm: sCustNm, acNo: sAcNo });
  };

  const clearCustSearch = () => {
    setSCustNm('');
    setSCustNo('');
  };

  const clearAcSearch = () => {
    setSAcNo('');
  };

  // 탭 공통 그리드
  const renderTable = (cols, rows, cellFn) => (
    <table style={{ width: '100%', borderCollapse: 'collapse', border: '1px solid #cbd5e1', fontSize: '12px' }}>
      <thead>
        <tr style={{ background: '#f1f5f9', borderBottom: '1px solid #cbd5e1' }}>
          {cols.map((c, i) => (
            <th key={i} style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>{c}</th>
          ))}
        </tr>
      </thead>
      <tbody>
        {rows.length > 0 ? (
          rows.map((item, index) => (
            <tr key={index} style={{ borderBottom: '1px solid #e2e8f0' }}>
              {cellFn(item, index).map((v, ci) => (
                <td key={ci} style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>{v}</td>
              ))}
            </tr>
          ))
        ) : (
          <tr>
            <td colSpan={cols.length} style={{ padding: '30px', textAlign: 'center', color: '#64748b' }}>해당 데이터가 없습니다.</td>
          </tr>
        )}
      </tbody>
    </table>
  );
  return (
    <div style={{ padding: '0px 8px 40px 8px', fontFamily: "'Malgun Gothic', 'Dotum', sans-serif" }}>
      {/* Search Header Box */}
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
          {/* Dynamic Reporting Year Month */}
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

          {/* 고객명조회 */}
          <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
            <span style={{ fontWeight: '700', color: '#1e293b' }}>고객명조회</span>
            <input
              type="text"
              style={{ width: '110px', height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px' }}
              value={sCustNm}
              onChange={e => setSCustNm(e.target.value)}
              placeholder="법인 고객명"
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

      {/* 기본정보 Table */}
      <div style={{ marginBottom: '20px' }}>
        <div style={{ fontSize: '13px', fontWeight: '800', color: '#003366', marginBottom: '6px', borderLeft: '4px solid #003366', paddingLeft: '6px' }}>
          기본정보
        </div>
        <table style={{ width: '100%', borderCollapse: 'collapse', border: '1px solid #cbd5e1', fontSize: '12px' }}>
          <tbody>
            <tr style={{ borderBottom: '1px solid #e2e8f0' }}>
              <th style={{ width: '12%', background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>고객구분</th>
              <td style={{ width: '21%', padding: '6px 8px', borderRight: '1px solid #cbd5e1' }}>
                <input type="text" style={{ width: '80%', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.nwPrxYnNm} readOnly />
              </td>
              <th style={{ width: '12%', background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>법인등록번호</th>
              <td style={{ width: '21%', padding: '6px 8px', borderRight: '1px solid #cbd5e1' }}>
                <input type="text" style={{ width: '80%', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.cpNo} readOnly />
              </td>
              <th style={{ width: '12%', background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>사업자등록번호</th>
              <td style={{ width: '22%', padding: '6px 8px' }}>
                <input type="text" style={{ width: '80%', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.bzrNo} readOnly />
              </td>
            </tr>

            <tr>
              <th style={{ background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>국가코드</th>
              <td style={{ padding: '6px 8px', borderRight: '1px solid #cbd5e1' }}>
                <div style={{ display: 'flex', gap: '4px' }}>
                  <input type="text" style={{ width: '35px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 4px', background: '#e2e8f0' }} value={custInfo.cntryCd} readOnly />
                  <input type="text" style={{ width: '100px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 4px', background: '#e2e8f0' }} value={custInfo.cntryCdNm} readOnly />
                </div>
              </td>
              <th style={{ background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>실사할당지점</th>
              <td colSpan={3} style={{ padding: '6px 8px' }}>
                <input type="text" style={{ width: '200px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.ddlgBrchNm} readOnly />
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      {/* 실사현황 Table */}
      <div style={{ marginBottom: '24px' }}>
        <div style={{ fontSize: '13px', fontWeight: '800', color: '#003366', marginBottom: '6px', borderLeft: '4px solid #003366', paddingLeft: '6px' }}>
          실사현황
        </div>
        <table style={{ width: '100%', borderCollapse: 'collapse', border: '1px solid #cbd5e1', fontSize: '12px' }}>
          <tbody>
            <tr style={{ borderBottom: '1px solid #e2e8f0' }}>
              <th style={{ width: '12%', background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>전산검색</th>
              <td style={{ width: '21%', padding: '6px 8px', borderRight: '1px solid #cbd5e1' }}>
                <input type="text" style={{ width: '130px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.cbcCnfmDscdNm} readOnly />
              </td>
              <th style={{ width: '12%', background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>문서확인</th>
              <td style={{ width: '21%', padding: '6px 8px', borderRight: '1px solid #cbd5e1' }}>
                <input type="text" style={{ width: '100px', height: '24px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', background: '#f8fafc' }} value={custInfo.dcmCnfmDscdNm} readOnly />
              </td>
              <th style={{ width: '12%', background: '#f1f5f9', padding: '6px 8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700', color: '#334155' }}>고객관계 관리자의견</th>
              <td style={{ width: '22%', padding: '6px 8px' }}>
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

      {/* Sub Tabs Section */}
      <div style={{ borderBottom: '2px solid #0284c7', display: 'flex', gap: '4px', marginBottom: '12px' }}>
        {[
          { id: '1', name: '실사이력' },
          { id: '2', name: '보고이력' },
          { id: '3', name: '전산검색이력' },
          { id: '4', name: '계좌정보' },
          { id: '5', name: '실사제외신청이력' }
        ].map(tab => (
          <button
            key={tab.id}
            onClick={() => setActiveTab(tab.id)}
            style={{
              padding: '6px 16px',
              border: '1px solid #cbd5e1',
              borderBottom: activeTab === tab.id ? '2px solid #0284c7' : 'none',
              background: activeTab === tab.id ? '#0284c7' : '#f1f5f9',
              color: activeTab === tab.id ? '#fff' : '#334155',
              fontWeight: '700',
              fontSize: '12px',
              cursor: 'pointer',
              borderRadius: '4px 4px 0 0'
            }}
          >
            {tab.name}
          </button>
        ))}
      </div>

      {/* History Grid Container */}
      {activeTab === '1' && renderTable(
        ['순번', '잔액기준일', '실사일', '실사내용', '실사결과', '실사지점명'],
        historyList,
        (item, index) => [index + 1, item.rmndBsDt, item.ddlgCpltDt, item.ddlgTxt, item.ddlgRslDscdNm, item.ddlgBrchNm]
      )}

      {activeTab === '2' && renderTable(
        ['순번', '보고년월', '보고조약', '보고상태', '메시지번호', '메시지일시', '등록일시'],
        reportList,
        (item, index) => [index + 1, item.rptYm, item.trtyNm, item.rprtStcd, item.msgNo, item.msgDttm, item.fstDt]
      )}

      {activeTab === '3' && renderTable(
        ['순번', '로그번호', '사용자', '메뉴', '조회건수', '접속일시', '조회조건'],
        searchList,
        (item, index) => [index + 1, item.logSeq, item.empNo, item.menuCd, item.recordCnt, item.accessDt, item.queryParam]
      )}

      {activeTab === '4' && renderTable(
        ['순번', '보고년월', '계좌번호', '보고조약', '국가코드'],
        acctList,
        (item, index) => [index + 1, item.rptYm, item.accNo, item.trtyNm || item.trtyDscd, item.cntryCd]
      )}

      {activeTab === '5' && renderTable(
        ['순번', '보고년월', '제외사유', '등록자', '등록일시', '수정일시'],
        xcnList,
        (item, index) => [index + 1, item.rptYm, item.rsn, item.fstId, item.fstDt, item.ltDt]
      )}
    </div>
  );
}