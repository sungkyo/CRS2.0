/**
 * @screen
 * 화면 : 실사준비 > 참여국가
 * 메뉴 : MENU_02_02
 * 레거시 URL : /ready/cntry/list.do
 * 파일 : frontend/src/views/CountryView.jsx
 */

import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Globe, Search, Filter } from 'lucide-react';

export default function CountryView() {
  const [countries, setCountries] = useState([]);
  const [loading, setLoading] = useState(false);
  const [rptTrtyDscd, setRptTrtyDscd] = useState('01');
  const [searchCntryNm, setSearchCntryNm] = useState('');

  const fetchCountries = async () => {
    setLoading(true);
    try {
      const params = new URLSearchParams();
      if (rptTrtyDscd) params.append('s_rpt_trty_dscd', rptTrtyDscd);
      if (searchCntryNm) params.append('s_cntry_nm', searchCntryNm);

      const res = await axios.post('/ready/cntry/listData.do', params, {
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
      });

      if (res.data && res.data.list) {
        setCountries(res.data.list);
      } else {
        setCountries([]);
      }
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchCountries();
  }, [rptTrtyDscd]);

  const handleSearch = (e) => {
    e.preventDefault();
    fetchCountries();
  };

  return (
    <div className="card">
      <div className="card-title">
        <span style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
          <Globe size={20} color="#0284c7" />
          전 세계 FATCA / CRS&CRF 참여국가 관리 (103개국)
        </span>
        <span className="badge badge-info">총 {countries.length} 개국 등록됨</span>
      </div>

      <form onSubmit={handleSearch} className="filter-grid">
        <div className="form-group">
          <label>보고조약 구분 (Treaty Classification)</label>
          <select
            className="form-control"
            value={rptTrtyDscd}
            onChange={(e) => setRptTrtyDscd(e.target.value)}
          >
            <option value="01">FATCA (미국 해외계좌세법이행법)</option>
            <option value="02">CRS&CRF (다자간 금융정보/가상자산 자동교환)</option>
          </select>
        </div>

        <div className="form-group">
          <label>국가명 검색 (Country Name)</label>
          <input
            type="text"
            className="form-control"
            value={searchCntryNm}
            onChange={(e) => setSearchCntryNm(e.target.value)}
            placeholder="예: 대한민국, 미국, 일본, 그리스"
          />
        </div>

        <div className="btn-group">
          <button type="submit" className="btn btn-primary" disabled={loading}>
            <Search size={16} /> {loading ? '조회 중...' : '검색'}
          </button>
        </div>
      </form>

      <table className="data-table">
        <thead>
          <tr>
            <th style={{ width: '60px' }}>순번</th>
            <th style={{ width: '100px' }}>국가코드</th>
            <th style={{ width: '180px' }}>국가명 (한글)</th>
            <th style={{ width: '140px' }}>보고조약 구분</th>
            <th style={{ width: '100px' }}>참여상태</th>
            <th>비고 및 협정 상세내용</th>
          </tr>
        </thead>
        <tbody>
          {countries.length === 0 ? (
            <tr>
              <td colSpan="6" style={{ textAlign: 'center', padding: '32px', color: '#94a3b8' }}>
                조회된 국가 데이터가 없습니다.
              </td>
            </tr>
          ) : (
            countries.map((item, index) => (
              <tr key={index}>
                <td>{index + 1}</td>
                <td style={{ fontWeight: 800, color: '#0f172a' }}>
                  <code style={{ background: '#f1f5f9', padding: '2px 6px', borderRadius: '4px' }}>
                    {item.cntry_cd}
                  </code>
                </td>
                <td style={{ fontWeight: 700 }}>{item.cntry_nm}</td>
                <td>
                  <span className={`badge ${item.rpt_trty_dscd === '01' ? 'badge-primary' : 'badge-warning'}`}>
                    {item.rpt_trty_dscd_nm || (item.rpt_trty_dscd === '01' ? 'FATCA' : 'CRS&CRF')}
                  </span>
                </td>
                <td>
                  <span className="badge badge-success">참여/교환</span>
                </td>
                <td style={{ color: '#475569', fontSize: '13px' }}>{item.rmk || '정기 정보교환 참여국가'}</td>
              </tr>
            ))
          )}
        </tbody>
      </table>
    </div>
  );
}
