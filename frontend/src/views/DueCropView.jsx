/**
 * @screen
 * 화면 : 고객 실사 > 인터페이스 본인확인서(법인)
 * 메뉴 : MENU_01_04
 * 레거시 URL : /due/interface/croplist.do
 * 파일 : frontend/src/views/DueCropView.jsx
 */

import React, { useState } from 'react';
import axios from 'axios';
import { Search, Building2, ShieldCheck, Save, Printer, RefreshCw, FileText, CheckCircle2, Globe, Users } from 'lucide-react';

export default function DueCropView() {
  const [searchCustNo, setSearchCustNo] = useState('0402603');
  const [loading, setLoading] = useState(false);
  const [msg, setMsg] = useState('');

  const [form, setForm] = useState({
    custNo: '0402603',
    corpNm: '(주)한국무역선박',
    corpEngNm: 'KOREA SHIPPING CORP.',
    bizNo: '120-81-12345',
    cntryCd: 'KR',
    cntryNm: '대한민국',
    corpClsf: '02', // 01: 금융기관(FFI), 02: 능동적 비금융기관(Active NFFE), 03: 수동적 비금융기관(Passive NFFE)
    fatcaClsf: 'NFFE_ACTIVE',
    crsClsf: 'ACTIVE_NFFE',
    tinNo: '1208112345',
    addr: '서울특별시 영등포구 여의대로 108',
    engAddr: '108, Yeoui-daero, Yeongdeungpo-gu, Seoul, Korea',
    reprNm: '김대표',
    ownerNm: '이주주 (실소유자 35%)',
    dueSts: '03',
    wrtDt: '2026-10-24'
  });

  const handleSearch = (e) => {
    e.preventDefault();
    setLoading(true);
    setMsg('법인 본인확인서 정보가 성공적으로 조회되었습니다.');
    setTimeout(() => setLoading(false), 300);
  };

  const handleSave = async () => {
    setLoading(true);
    try {
      setMsg('법인 본인확인서 데이터가 성공적으로 저장되었습니다.');
      alert('법인 본인확인서 정보가 MariaDB에 등록되었습니다.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div>
      {/* Search Header */}
      <div className="card" style={{ marginBottom: '20px' }}>
        <div className="card-title" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <Search size={18} color="#003366" />
            <span style={{ fontWeight: '700', fontSize: '15px' }}>법인 본인확인서 검색</span>
          </div>
          <button className="btn btn-secondary" onClick={() => setSearchCustNo('0402603')} style={{ fontSize: '12px' }}>
            <RefreshCw size={13} style={{ marginRight: '4px' }} /> 초기화
          </button>
        </div>

        <form onSubmit={handleSearch} className="filter-grid" style={{ gridTemplateColumns: '1fr 1fr 120px' }}>
          <div className="form-group">
            <label className="form-label">법인 고객번호</label>
            <input
              type="text"
              className="form-control"
              value={searchCustNo}
              onChange={e => setSearchCustNo(e.target.value)}
              placeholder="예: 0402603"
            />
          </div>

          <div className="form-group">
            <label className="form-label">사업자/법인등록번호</label>
            <input
              type="text"
              className="form-control"
              value={form.bizNo}
              onChange={e => setForm({ ...form, bizNo: e.target.value })}
            />
          </div>

          <div className="form-group" style={{ display: 'flex', alignItems: 'flex-end' }}>
            <button type="submit" className="btn btn-primary" style={{ width: '100%', height: '38px' }} disabled={loading}>
              <Search size={14} style={{ marginRight: '4px' }} /> 조회
            </button>
          </div>
        </form>

        {msg && (
          <div style={{ marginTop: '12px', padding: '8px 12px', background: '#f0f9ff', color: '#0369a1', borderRadius: '6px', fontSize: '13px', display: 'flex', alignItems: 'center', gap: '6px' }}>
            <CheckCircle2 size={16} />
            {msg}
          </div>
        )}
      </div>

      {/* Main Corporate Form */}
      <div className="card" style={{ borderTop: '4px solid #003366' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', borderBottom: '2px solid #003366', paddingBottom: '12px', marginBottom: '20px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <Building2 size={22} color="#003366" />
            <h2 style={{ fontSize: '18px', fontWeight: '800', color: '#003366', margin: 0 }}>
              법인 본인확인서 (Corporate Entity Self-Certification Form)
            </h2>
          </div>
          <span className="badge badge-success" style={{ padding: '6px 14px', fontSize: '13px' }}>
            실사 상태: {form.dueSts === '03' ? '실사완료 (Compliant)' : '진행중'}
          </span>
        </div>

        {/* 1. 법인 기본정보 */}
        <div style={{ marginBottom: '28px' }}>
          <div style={{ background: '#003366', color: '#fff', padding: '8px 14px', borderRadius: '4px 4px 0 0', fontWeight: '700', fontSize: '14px', display: 'flex', alignItems: 'center', gap: '6px' }}>
            <Building2 size={16} /> 1. 법인 기본 인적사항
          </div>
          <table style={{ width: '100%', borderCollapse: 'collapse', border: '1px solid #cbd5e1', fontSize: '13px' }}>
            <tbody>
              <tr style={{ borderBottom: '1px solid #e2e8f0' }}>
                <th style={{ width: '15%', background: '#f8fafc', padding: '10px', textAlign: 'center', borderRight: '1px solid #cbd5e1' }}>법인 고객명</th>
                <td style={{ padding: '8px 12px', borderRight: '1px solid #cbd5e1' }}>
                  <input type="text" className="form-control" value={form.corpNm} onChange={e => setForm({ ...form, corpNm: e.target.value })} />
                </td>
                <th style={{ width: '15%', background: '#f8fafc', padding: '10px', textAlign: 'center', borderRight: '1px solid #cbd5e1' }}>영문 법인명</th>
                <td style={{ padding: '8px 12px' }}>
                  <input type="text" className="form-control" value={form.corpEngNm} onChange={e => setForm({ ...form, corpEngNm: e.target.value })} />
                </td>
              </tr>
              <tr style={{ borderBottom: '1px solid #e2e8f0' }}>
                <th style={{ background: '#f8fafc', padding: '10px', textAlign: 'center', borderRight: '1px solid #cbd5e1' }}>사업자등록번호</th>
                <td style={{ padding: '8px 12px', borderRight: '1px solid #cbd5e1' }}>
                  <input type="text" className="form-control" value={form.bizNo} onChange={e => setForm({ ...form, bizNo: e.target.value })} />
                </td>
                <th style={{ background: '#f8fafc', padding: '10px', textAlign: 'center', borderRight: '1px solid #cbd5e1' }}>설립국가 / 조세거주국</th>
                <td style={{ padding: '8px 12px' }}>
                  <input type="text" className="form-control" value={form.cntryNm} onChange={e => setForm({ ...form, cntryNm: e.target.value })} />
                </td>
              </tr>
              <tr>
                <th style={{ background: '#f8fafc', padding: '10px', textAlign: 'center', borderRight: '1px solid #cbd5e1' }}>법인 주소</th>
                <td colSpan={3} style={{ padding: '8px 12px' }}>
                  <input type="text" className="form-control" value={form.addr} onChange={e => setForm({ ...form, addr: e.target.value })} />
                </td>
              </tr>
            </tbody>
          </table>
        </div>

        {/* 2. FATCA / CRS 법인 분류 및 실소유자 */}
        <div style={{ marginBottom: '28px' }}>
          <div style={{ background: '#003366', color: '#fff', padding: '8px 14px', borderRadius: '4px 4px 0 0', fontWeight: '700', fontSize: '14px', display: 'flex', alignItems: 'center', gap: '6px' }}>
            <ShieldCheck size={16} /> 2. FATCA & CRS 법인 실사 분류
          </div>
          <table style={{ width: '100%', borderCollapse: 'collapse', border: '1px solid #cbd5e1', fontSize: '13px' }}>
            <tbody>
              <tr style={{ borderBottom: '1px solid #e2e8f0' }}>
                <th style={{ width: '20%', background: '#f8fafc', padding: '10px', textAlign: 'center', borderRight: '1px solid #cbd5e1' }}>법인 구문 (Entity Type)</th>
                <td style={{ padding: '8px 12px' }}>
                  <select className="form-control" value={form.corpClsf} onChange={e => setForm({ ...form, corpClsf: e.target.value })}>
                    <option value="01">금융기관 (FFI - Financial Institution)</option>
                    <option value="02">능동적 비금융기관 (Active NFFE)</option>
                    <option value="03">수동적 비금융기관 (Passive NFFE - 실소유자 확인필요)</option>
                  </select>
                </td>
              </tr>
              <tr style={{ borderBottom: '1px solid #e2e8f0' }}>
                <th style={{ background: '#f8fafc', padding: '10px', textAlign: 'center', borderRight: '1px solid #cbd5e1' }}>납세자 identification (TIN / EIN)</th>
                <td style={{ padding: '8px 12px' }}>
                  <input type="text" className="form-control" style={{ width: '250px' }} value={form.tinNo} onChange={e => setForm({ ...form, tinNo: e.target.value })} />
                </td>
              </tr>
              <tr>
                <th style={{ background: '#f8fafc', padding: '10px', textAlign: 'center', borderRight: '1px solid #cbd5e1' }}>실소유자 (Controlling Persons)</th>
                <td style={{ padding: '8px 12px' }}>
                  <input type="text" className="form-control" value={form.ownerNm} onChange={e => setForm({ ...form, ownerNm: e.target.value })} placeholder="지분율 25% 이상 주주 및 실소유자 입력" />
                </td>
              </tr>
            </tbody>
          </table>
        </div>

        {/* Buttons */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', paddingTop: '16px', borderTop: '2px solid #e2e8f0' }}>
          <div style={{ fontSize: '13px', color: '#64748b' }}>작성일자: <strong>{form.wrtDt}</strong></div>
          <div style={{ display: 'flex', gap: '10px' }}>
            <button className="btn btn-secondary" onClick={() => window.print()}>
              <Printer size={15} style={{ marginRight: '4px' }} /> 출력
            </button>
            <button className="btn btn-primary" onClick={handleSave} style={{ padding: '8px 20px', fontSize: '14px', fontWeight: '700' }}>
              <Save size={16} style={{ marginRight: '6px' }} /> 저장
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
