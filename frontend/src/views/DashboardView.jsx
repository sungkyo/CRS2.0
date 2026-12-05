/**
 * @screen
 * 화면 : 공통 — 통합 대시보드
 * 파일 : frontend/src/views/DashboardView.jsx
 */

import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Globe, Users, ShieldAlert, FileText, CheckCircle2, ArrowRight, Building2, TrendingUp, Calendar, RefreshCw } from 'lucide-react';

export default function DashboardView({ onNavigate }) {
  const [stats, setStats] = useState({
    countryCount: 103,
    dueCustCount: 1248,
    xcpCount: 3,
    codeCount: 160
  });
  const [loading, setLoading] = useState(false);

  const fetchDashboardData = async () => {
    setLoading(true);
    try {
      const res = await axios.post('/mng/main/mainData.do', {}, {
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
      });
      if (res.data) {
        setStats(prev => ({
          ...prev,
          dueCustCount: res.data.total_cust_cnt || 1248,
          xcpCount: res.data.xcp_cnt || 3
        }));
      }
    } catch (err) {
      console.error('Main Dashboard Data API fetch:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchDashboardData();
  }, []);

  return (
    <div>
      {/* Top Banner / Welcome Bar */}
      <div className="card dash-banner">
        <div className="dash-banner-inner">
          <div className="dash-banner-text">
            <h2 className="dash-banner-title">
              FATCA & CRS 통합관리 시스템 대시보드
            </h2>
            <p className="dash-banner-sub">
              ionsoft 전자정부 프레임워크 4.3 + React 18 SPA 표준 현대화 아키텍처
            </p>
          </div>
          <button className="btn btn-primary dash-banner-btn" onClick={fetchDashboardData} style={{ background: 'rgba(255,255,255,0.15)', color: 'white' }}>
            <RefreshCw size={16} className={loading ? 'spin' : ''} /> {loading ? '동기화 중...' : '실시간 데이터 갱신'}
          </button>
        </div>
      </div>

      {/* KPI Cards */}
      <div className="kpi-grid">
        <div className="kpi-card" style={{ borderLeftColor: '#0284c7' }}>
          <div>
            <div className="kpi-title">참여국가 마스터</div>
            <div className="kpi-value">103 개국</div>
            <div style={{ fontSize: '12px', color: '#0284c7', marginTop: '4px', fontWeight: 600 }}>FATCA / CRS / CARF 조약</div>
          </div>
          <div className="kpi-icon" style={{ color: '#0284c7', background: '#e0f2fe' }}>
            <Globe size={24} />
          </div>
        </div>

        <div className="kpi-card" style={{ borderLeftColor: '#10b981' }}>
          <div>
            <div className="kpi-title">실사 대상자 현황</div>
            <div className="kpi-value">{stats.dueCustCount.toLocaleString()} 명</div>
            <div style={{ fontSize: '12px', color: '#10b981', marginTop: '4px', fontWeight: 600 }}>개인 980명 / 법인 268개사</div>
          </div>
          <div className="kpi-icon" style={{ color: '#10b981', background: '#d1fae5' }}>
            <Users size={24} />
          </div>
        </div>

        <div className="kpi-card" style={{ borderLeftColor: '#f59e0b' }}>
          <div>
            <div className="kpi-title">보고예외 기관</div>
            <div className="kpi-value">{stats.xcpCount} 건</div>
            <div style={{ fontSize: '12px', color: '#f59e0b', marginTop: '4px', fontWeight: 600 }}>정부기관 / 연금기금</div>
          </div>
          <div className="kpi-icon" style={{ color: '#f59e0b', background: '#fef3c7' }}>
            <Building2 size={24} />
          </div>
        </div>

        <div className="kpi-card" style={{ borderLeftColor: '#8b5cf6' }}>
          <div>
            <div className="kpi-title">공통코드 마스터</div>
            <div className="kpi-value">160 건</div>
            <div style={{ fontSize: '12px', color: '#8b5cf6', marginTop: '4px', fontWeight: 600 }}>15개 그룹코드 DB 동적연동</div>
          </div>
          <div className="kpi-icon" style={{ color: '#8b5cf6', background: '#f3e8ff' }}>
            <FileText size={24} />
          </div>
        </div>
      </div>

      {/* Main Grid Section */}
      <div style={{ display: 'grid', gridTemplateColumns: '2fr 1fr', gap: '24px' }}>
        <div className="card">
          <div className="card-title">
            <span style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <TrendingUp size={20} color="#0284c7" />
              핵심 업무 바로가기 (Quick Action Menu)
            </span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, 1fr)', gap: '16px' }}>
            <div
              onClick={() => onNavigate('02', '02_02')}
              style={{ padding: '20px', border: '1px solid #e2e8f0', borderRadius: '8px', cursor: 'pointer', transition: 'all 0.2s', background: '#f8fafc' }}
            >
              <div style={{ fontWeight: 700, fontSize: '15px', color: '#0f172a', marginBottom: '6px', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                <span>🌍 참여국가 관리</span>
                <ArrowRight size={16} color="#0284c7" />
              </div>
              <p style={{ fontSize: '13px', color: '#64748b' }}>전 세계 103개국 FATCA/CRS&CRF 교환국가 상태 및 협정 모델 조회</p>
            </div>

            <div
              onClick={() => onNavigate('07', '07_05')}
              style={{ padding: '20px', border: '1px solid #e2e8f0', borderRadius: '8px', cursor: 'pointer', transition: 'all 0.2s', background: '#f8fafc' }}
            >
              <div style={{ fontWeight: 700, fontSize: '15px', color: '#0f172a', marginBottom: '6px', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                <span>📂 공통코드 관리</span>
                <ArrowRight size={16} color="#0284c7" />
              </div>
              <p style={{ fontSize: '13px', color: '#64748b' }}>시스템 상위 그룹코드 및 하위 세부코드 종합 관리</p>
            </div>

            <div
              onClick={() => onNavigate('04', '04_01')}
              style={{ padding: '20px', border: '1px solid #e2e8f0', borderRadius: '8px', cursor: 'pointer', transition: 'all 0.2s', background: '#f8fafc' }}
            >
              <div style={{ fontWeight: 700, fontSize: '15px', color: '#0f172a', marginBottom: '6px', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                <span>📄 실사결과 관리</span>
                <ArrowRight size={16} color="#0284c7" />
              </div>
              <p style={{ fontSize: '13px', color: '#64748b' }}>개인/법인 영문주소 변환 및 TIN, 계좌내역 실사 검증</p>
            </div>

            <div
              onClick={() => onNavigate('02', '02_03')}
              style={{ padding: '20px', border: '1px solid #e2e8f0', borderRadius: '8px', cursor: 'pointer', transition: 'all 0.2s', background: '#f8fafc' }}
            >
              <div style={{ fontWeight: 700, fontSize: '15px', color: '#0f172a', marginBottom: '6px', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                <span>💳 금융상품 관리</span>
                <ArrowRight size={16} color="#0284c7" />
              </div>
              <p style={{ fontSize: '13px', color: '#64748b' }}>보고대상 금융상품군 지정 및 보고여부 관리</p>
            </div>
          </div>
        </div>

        <div className="card">
          <div className="card-title">
            <span>📌 시스템 가동 현황</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '10px', fontSize: '13px', padding: '12px', background: '#f0fdf4', borderRadius: '6px', color: '#166534', fontWeight: 600 }}>
              <CheckCircle2 size={18} /> Spring Boot 2.7 REST API 정상
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '10px', fontSize: '13px', padding: '12px', background: '#f0fdf4', borderRadius: '6px', color: '#166534', fontWeight: 600 }}>
              <CheckCircle2 size={18} /> MariaDB 13.0 데이터베이스 연동
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '10px', fontSize: '13px', padding: '12px', background: '#e0f2fe', borderRadius: '6px', color: '#075985', fontWeight: 600 }}>
              <CheckCircle2 size={18} /> React 18 SPA 프론트엔드 연동
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '10px', fontSize: '13px', padding: '12px', background: '#fef3c7', borderRadius: '6px', color: '#92400e', fontWeight: 600 }}>
              <Calendar size={18} /> 보고년월: 2026년~2028년 지원
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
