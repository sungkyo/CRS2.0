/**
 * @screen
 * 화면 : 보고 > 보고대상 계좌내역
 * 메뉴 : MENU_05_02
 * 레거시 URL : /report/acno/acnoList.do
 * 파일 : frontend/src/views/ReportResultView.jsx
 */

import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { FileText, Search, UserCheck, Building } from 'lucide-react';

export default function ReportResultView() {
  const [tab, setTab] = useState('PSNR'); // PSNR or CORP
  const [list, setList] = useState([]);
  const [loading, setLoading] = useState(false);
  const [rptYm, setRptYm] = useState('202610');
  const [custNm, setCustNm] = useState('');

  const fetchReportResults = async () => {
    setLoading(true);
    try {
      const url = tab === 'PSNR' ? '/report/eng/psnrList.do' : '/report/eng/corpList.do';
      const params = new URLSearchParams();
      params.append('rpt_Ym', rptYm);
      if (custNm) params.append('s_cust_nm', custNm);

      const res = await axios.post(url, params, {
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
      });

      if (res.data && res.data.list) {
        setList(res.data.list);
      } else {
        setList([]);
      }
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchReportResults();
  }, [tab, rptYm]);

  return (
    <div className="card">
      <div className="card-title">
        <span style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
          <FileText size={20} color="#0284c7" />
          실사결과 영문주소 및 TIN/계좌 검증
        </span>
        <div style={{ display: 'flex', gap: '8px' }}>
          <button
            className={`btn ${tab === 'PSNR' ? 'btn-primary' : 'btn-secondary'}`}
            onClick={() => setTab('PSNR')}
          >
            <UserCheck size={16} /> 개인 실사결과
          </button>
          <button
            className={`btn ${tab === 'CORP' ? 'btn-primary' : 'btn-secondary'}`}
            onClick={() => setTab('CORP')}
          >
            <Building size={16} /> 법인 실사결과
          </button>
        </div>
      </div>

      <div className="filter-grid">
        <div className="form-group">
          <label>보고년월 선택</label>
          <select className="form-control" value={rptYm} onChange={(e) => setRptYm(e.target.value)}>
            <option value="202812">2028-12</option>
            <option value="202712">2027-12</option>
            <option value="202610">2026-10</option>
          </select>
        </div>

        <div className="form-group">
          <label>고객명 검색</label>
          <input
            type="text"
            className="form-control"
            value={custNm}
            onChange={(e) => setCustNm(e.target.value)}
            placeholder="홍길동, 이순신, (주)글로벌무역"
          />
        </div>

        <div className="btn-group">
          <button className="btn btn-primary" onClick={fetchReportResults} disabled={loading}>
            <Search size={16} /> {loading ? '조회 중...' : '검색'}
          </button>
        </div>
      </div>

      <table className="data-table">
        <thead>
          <tr>
            <th>순번</th>
            <th>보고년월</th>
            <th>고객번호</th>
            <th>고객명 (한글)</th>
            <th>고객명 (영문)</th>
            <th>조세거주국</th>
            <th>납세자번호 (TIN)</th>
            <th>대표 금융계좌</th>
            <th>해외주소</th>
          </tr>
        </thead>
        <tbody>
          {list.length === 0 ? (
            <tr>
              <td colSpan="9" style={{ textAlign: 'center', padding: '32px', color: '#94a3b8' }}>
                조회된 실사결과 데이터가 없습니다.
              </td>
            </tr>
          ) : (
            list.map((item, idx) => (
              <tr key={idx}>
                <td>{idx + 1}</td>
                <td>{item.rpt_ym_nm || item.rpt_ym}</td>
                <td style={{ fontWeight: 700, color: '#0284c7' }}>{item.cust_no}</td>
                <td style={{ fontWeight: 700 }}>{item.cust_nm}</td>
                <td style={{ fontWeight: 600, color: '#075985' }}>{item.cust_eng_nm || item.cust_nm}</td>
                <td>
                  <span className="badge badge-info">{item.cntry_nm || item.cntry_cd || 'US'}</span>
                </td>
                <td>
                  <code style={{ background: '#f1f5f9', padding: '2px 6px', borderRadius: '4px' }}>
                    {item.tin_no || '123456789'}
                  </code>
                </td>
                <td style={{ fontWeight: 600 }}>{item.acc_no || '110-123-456789'}</td>
                <td style={{ fontSize: '12px', color: '#475569' }}>{item.osa_adr || 'New York, USA'}</td>
              </tr>
            ))
          )}
        </tbody>
      </table>
    </div>
  );
}
