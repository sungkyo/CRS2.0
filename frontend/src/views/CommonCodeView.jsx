/**
 * @screen
 * 화면 : 시스템 > 공통코드
 * 메뉴 : MENU_07_05
 * 레거시 URL : /system/listCode/list.do
 * 파일 : frontend/src/views/CommonCodeView.jsx
 */

import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Search, RefreshCw, FolderTree, ChevronRight } from 'lucide-react';

const INPUT_STYLE = {
  height: '26px',
  border: '1px solid #cbd5e1',
  borderRadius: '3px',
  padding: '0 8px',
  fontSize: '12px',
  background: '#fff',
  outline: 'none'
};

const BTN_PRIMARY = {
  background: '#0284c7',
  color: '#fff',
  border: 'none',
  padding: '6px 18px',
  borderRadius: '3px',
  fontWeight: '700',
  fontSize: '12px',
  cursor: 'pointer',
  display: 'inline-flex',
  alignItems: 'center',
  gap: '6px'
};

const BTN_SECONDARY = {
  background: '#fff',
  color: '#1e293b',
  border: '1px solid #cbd5e1',
  padding: '6px 14px',
  borderRadius: '3px',
  fontWeight: '600',
  fontSize: '12px',
  cursor: 'pointer',
  display: 'inline-flex',
  alignItems: 'center',
  gap: '6px'
};

const TH = {
  padding: '8px',
  borderRight: '1px solid #cbd5e1',
  borderBottom: '1px solid #cbd5e1',
  textAlign: 'center',
  fontWeight: '700',
  color: '#1e293b',
  background: '#f1f5f9',
  whiteSpace: 'nowrap'
};

const TD = {
  padding: '8px',
  borderRight: '1px solid #cbd5e1',
  borderBottom: '1px solid #e2e8f0',
  textAlign: 'center'
};

const BADGE = {
  display: 'inline-block',
  padding: '2px 8px',
  borderRadius: '10px',
  fontSize: '11px',
  fontWeight: '700',
  lineHeight: '16px'
};

export default function CommonCodeView() {
  const [list, setList] = useState([]);
  const [loading, setLoading] = useState(false);
  const [upperCd, setUpperCd] = useState('ROOT');
  const [cdLvl, setCdLvl] = useState('1');
  const [cdName, setCdName] = useState('');
  const [selectedGroup, setSelectedGroup] = useState(null);

  const fetchCodes = async (groupCode = 'ROOT', level = '1') => {
    setLoading(true);
    try {
      const params = new URLSearchParams();
      params.append('upperCd', groupCode);
      params.append('cdLvl', level);
      if (cdName) params.append('cdName', cdName);

      const res = await axios.post('/system/listCode/list_data.do', params, {
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
      });

      if (res.data && res.data.list) {
        setList(res.data.list);
      } else {
        setList([]);
      }
    } catch (err) {
      console.error(err);
      setList([]);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchCodes('ROOT', '1');
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const handleSearch = (e) => {
    e.preventDefault();
    fetchCodes(upperCd, cdLvl);
  };

  const handleSelectGroup = (item) => {
    setSelectedGroup(item);
    setUpperCd(item.code);
    setCdLvl('2');
    fetchCodes(item.code, '2');
  };

  const handleReset = () => {
    setSelectedGroup(null);
    setUpperCd('ROOT');
    setCdLvl('1');
    setCdName('');
    fetchCodes('ROOT', '1');
  };

  const isUsed = (item) => String(item.isuse || item.ISUSE || 'Y').toUpperCase() === 'Y';

  return (
    <div style={{ padding: '0px 8px 40px 8px', fontFamily: "'Malgun Gothic', 'Dotum', sans-serif" }}>

      {/* 타이틀 + 현재 위치 */}
      <div style={{
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between',
        marginBottom: '12px',
        fontSize: '12px',
        color: '#64748b'
      }}>
        <span style={{ display: 'inline-flex', alignItems: 'center', gap: '6px', fontWeight: '700', color: '#1e293b', fontSize: '13px' }}>
          <FolderTree size={16} color="#0284c7" />
          공통코드 관리
        </span>
        <span style={{ display: 'inline-flex', alignItems: 'center', gap: '4px' }}>
          시스템 관리
          <ChevronRight size={12} />
          공통코드 관리
          {selectedGroup && (
            <>
              <ChevronRight size={12} />
              <strong style={{ color: '#0284c7' }}>{selectedGroup.cdName}</strong>
            </>
          )}
        </span>
      </div>

      {/* 검색 조건 */}
      <form onSubmit={handleSearch} style={{
        background: '#f8fafc',
        border: '1px solid #cbd5e1',
        borderRadius: '4px',
        padding: '12px 16px',
        marginBottom: '16px',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between',
        gap: '16px',
        flexWrap: 'wrap'
      }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: '10px', fontSize: '12px', flexWrap: 'wrap' }}>
          <span style={{ fontWeight: '700', color: '#1e293b' }}>상위코드</span>
          <input
            type="text"
            value={upperCd}
            onChange={(e) => setUpperCd(e.target.value)}
            placeholder="예) ROOT"
            style={{ ...INPUT_STYLE, width: '150px' }}
          />

          <span style={{ fontWeight: '700', color: '#1e293b', marginLeft: '8px' }}>레벨</span>
          <select
            value={cdLvl}
            onChange={(e) => setCdLvl(e.target.value)}
            style={{ ...INPUT_STYLE, width: '170px' }}
          >
            <option value="1">1Depth (그룹코드)</option>
            <option value="2">2Depth (세부코드)</option>
          </select>

          <span style={{ fontWeight: '700', color: '#1e293b', marginLeft: '8px' }}>코드명</span>
          <input
            type="text"
            value={cdName}
            onChange={(e) => setCdName(e.target.value)}
            placeholder="코드명 키워드"
            style={{ ...INPUT_STYLE, width: '190px' }}
          />
        </div>

        <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
          <span style={{ fontSize: '12px', color: '#475569' }}>
            총 <strong style={{ color: '#0284c7' }}>{list.length}</strong>건
          </span>
          <button type="submit" style={BTN_PRIMARY} disabled={loading}>
            <Search size={14} />
            {loading ? '조회 중...' : '검색'}
          </button>
          <button type="button" style={BTN_SECONDARY} onClick={handleReset}>
            <RefreshCw size={14} /> 초기화
          </button>
        </div>
      </form>

      {/* 선택된 그룹 표시 */}
      {selectedGroup && (
        <div style={{
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          background: '#eff6ff',
          border: '1px solid #bfdbfe',
          color: '#1d4ed8',
          padding: '8px 14px',
          borderRadius: '4px',
          marginBottom: '12px',
          fontSize: '12px',
          fontWeight: '700'
        }}>
          <span>📂 {selectedGroup.cdName} <span style={{ color: '#3b82f6', fontWeight: '600' }}>({selectedGroup.code})</span> 의 세부코드</span>
          <button type="button" onClick={handleReset} style={{ ...BTN_SECONDARY, padding: '4px 10px' }}>
            상위 그룹 목록으로
          </button>
        </div>
      )}

      {/* 코드 목록 */}
      <div style={{ overflowX: 'auto' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse', border: '1px solid #cbd5e1', fontSize: '12px' }}>
          <thead>
            <tr>
              <th style={{ ...TH, width: '64px' }}>순번</th>
              <th style={{ ...TH, width: '200px' }}>코드값</th>
              <th style={{ ...TH, width: '150px' }}>상위코드</th>
              <th style={{ ...TH, textAlign: 'left' }}>코드명</th>
              <th style={{ ...TH, width: '120px' }}>레벨</th>
              <th style={{ ...TH, width: '90px' }}>사용여부</th>
              <th style={{ ...TH, width: '120px' }}>작업</th>
            </tr>
          </thead>
          <tbody>
            {list.length === 0 ? (
              <tr>
                <td colSpan="7" style={{ padding: '32px', textAlign: 'center', color: '#94a3b8' }}>
                  조회된 공통코드 데이터가 없습니다.
                </td>
              </tr>
            ) : (
              list.map((item, index) => (
                <tr key={index} style={{ background: index % 2 === 1 ? '#fafcff' : '#fff' }}>
                  <td style={{ ...TD, color: '#64748b' }}>{index + 1}</td>
                  <td style={{ ...TD, fontWeight: '700', color: '#0284c7', fontFamily: 'monospace' }}>{item.code}</td>
                  <td style={TD}>
                    <span style={{ ...BADGE, background: '#e0f2fe', color: '#075985' }}>{item.upperCd || '-'}</span>
                  </td>
                  <td style={{ ...TD, textAlign: 'left', fontWeight: '600', color: '#1e293b' }}>{item.cdName}</td>
                  <td style={TD}>
                    <span style={{
                      ...BADGE,
                      background: item.cdLvl === '1' ? '#dbeafe' : '#fef3c7',
                      color: item.cdLvl === '1' ? '#1d4ed8' : '#92400e'
                    }}>
                      {item.cdLvl === '1' ? '1Depth 그룹' : '2Depth 세부'}
                    </span>
                  </td>
                  <td style={TD}>
                    <span style={{
                      ...BADGE,
                      background: isUsed(item) ? '#dcfce7' : '#fee2e2',
                      color: isUsed(item) ? '#166534' : '#991b1b'
                    }}>
                      {isUsed(item) ? '사용중' : '미사용'}
                    </span>
                  </td>
                  <td style={TD}>
                    {item.cdLvl === '1' ? (
                      <button
                        type="button"
                        onClick={() => handleSelectGroup(item)}
                        style={{ ...BTN_SECONDARY, padding: '3px 10px', fontSize: '11px' }}
                      >
                        하위코드 보기
                      </button>
                    ) : (
                      <span style={{ fontSize: '11px', color: '#94a3b8' }}>-</span>
                    )}
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
}
