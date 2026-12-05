/**
 * @screen
 * 화면 : 시스템 > 개인정보 조회 감사로그
 * 메뉴 : MENU_07_08
 * 레거시 URL : /system/listPerDataLog/list.do
 * 파일 : frontend/src/views/PerDataLogView.jsx
 */

import React, { useState, useEffect } from 'react';
import axios from 'axios';

const pad = (n) => String(n).padStart(2, '0');

const toInputDate = (date) =>
  `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;

const getDefaultRange = () => {
  const today = new Date();
  const from = new Date();
  from.setMonth(from.getMonth() - 1);
  return { from: toInputDate(from), to: toInputDate(today) };
};

export default function PerDataLogView() {
  const initial = getDefaultRange();

  const [fromDt, setFromDt] = useState(initial.from);
  const [toDt, setToDt] = useState(initial.to);
  const [sEmpNm, setSEmpNm] = useState('');

  const [logList, setLogList] = useState([]);
  const [loading, setLoading] = useState(false);
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(0);
  const [totalCount, setTotalCount] = useState(0);
  const [totalPages, setTotalPages] = useState(1);

  useEffect(() => {
    fetchPerDataLogList(1);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // 개인정보 조회 감사로그 (TB_FTCL_CUSTLOG) 조회
  //  - 페이지 건수는 서버가 내려준 값을 그대로 사용한다. 없으면 0 → 페이징 없음
  const fetchPerDataLogList = async (targetPage) => {
    const requestPage = targetPage && targetPage > 0 ? targetPage : 1;
    setLoading(true);
    try {
      const res = await axios.post(
        '/re/api/data/perDataLogList.do',
        new URLSearchParams({
          fromDt,
          toDt,
          empNm: sEmpNm,
          page: String(requestPage)
        }),
        { headers: { 'Content-Type': 'application/x-www-form-urlencoded' } }
      );

      const data = res.data || {};
      setLogList(Array.isArray(data.list) ? data.list : []);

      const pageInfo = data.page || {};
      setPage(Number(pageInfo.page) > 0 ? Number(pageInfo.page) : requestPage);
      setPageSize(Number(pageInfo.pageSize) > 0 ? Number(pageInfo.pageSize) : 0);
      setTotalCount(pageInfo.totalCount != null ? Number(pageInfo.totalCount) : 0);
      setTotalPages(pageInfo.totalPages > 0 ? Number(pageInfo.totalPages) : 1);
    } catch (err) {
      console.log('Error fetching MariaDB personal data logs:', err);
      setLogList([]);
      setPageSize(0);
      setTotalCount(0);
      setTotalPages(1);
      setPage(1);
    } finally {
      setLoading(false);
    }
  };

  const goPage = (p) => {
    if (p < 1 || p > totalPages || p === page || loading) return;
    fetchPerDataLogList(p);
  };

  const resetAndSearch = () => fetchPerDataLogList(1);

  const startIdx = pageSize > 0 ? (page - 1) * pageSize : 0;

  // 페이지 번호 버튼 (최대 10개 노출)
  const pageWindow = 10;
  const windowStart = Math.floor((page - 1) / pageWindow) * pageWindow + 1;
  const windowEnd = Math.min(windowStart + pageWindow - 1, totalPages);
  const pageNumbers = [];
  for (let i = windowStart; i <= windowEnd; i += 1) pageNumbers.push(i);

  const cell = { padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' };

  const pagerBtn = (disabled) => ({
    minWidth: '28px',
    height: '26px',
    padding: '0 8px',
    border: '1px solid #cbd5e1',
    borderRadius: '3px',
    background: disabled ? '#f1f5f9' : '#fff',
    color: disabled ? '#94a3b8' : '#1e293b',
    fontSize: '12px',
    cursor: disabled ? 'default' : 'pointer'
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
        <div style={{ display: 'flex', alignItems: 'center', gap: '12px', fontSize: '12px' }}>
          <span style={{ fontWeight: '700', color: '#1e293b' }}>조회일자</span>
          <input
            type="date"
            value={fromDt}
            onChange={e => setFromDt(e.target.value)}
            style={{ width: '140px', height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', fontSize: '12px' }}
          />
          <span style={{ color: '#64748b' }}>~</span>
          <input
            type="date"
            value={toDt}
            onChange={e => setToDt(e.target.value)}
            style={{ width: '140px', height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 6px', fontSize: '12px' }}
          />

          <span style={{ fontWeight: '700', color: '#1e293b', marginLeft: '12px' }}>이름</span>
          <input
            type="text"
            style={{ width: '180px', height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 8px', fontSize: '12px' }}
            value={sEmpNm}
            onChange={e => setSEmpNm(e.target.value)}
            onKeyDown={e => { if (e.key === 'Enter') resetAndSearch(); }}
            placeholder="사용자명 입력"
          />
        </div>

        <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
          <span style={{ fontSize: '12px', color: '#475569' }}>
            총 <strong style={{ color: '#0284c7' }}>{totalCount}</strong>건
          </span>
          <button
            type="button"
            onClick={resetAndSearch}
            disabled={loading}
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
            {loading ? '조회중...' : '검색'}
          </button>
        </div>
      </div>

      {/* 개인정보 조회 이력 그리드 (서버 페이징: 50건) */}
      <div style={{ overflowX: 'auto' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse', border: '1px solid #cbd5e1', fontSize: '12px' }}>
          <thead>
            <tr style={{ background: '#f1f5f9', borderBottom: '1px solid #cbd5e1' }}>
              <th style={{ width: '6%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>번호</th>
              <th style={{ width: '10%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>사번</th>
              <th style={{ width: '10%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>이름</th>
              <th style={{ width: '16%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>메뉴이름</th>
              <th style={{ width: '36%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>조회파라미터</th>
              <th style={{ width: '8%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>조회건수</th>
              <th style={{ width: '14%', padding: '8px', textAlign: 'center' }}>조회시간</th>
            </tr>
          </thead>
          <tbody>
            {logList.length > 0 ? (
              logList.map((item, idx) => {
                const queryParam = item.queryParam || item.QUERY_PARAM || '';
                return (
                  <tr key={idx} style={{ borderBottom: '1px solid #e2e8f0' }}>
                    <td style={cell}>{item.dispnum || item.DISPNUM || (startIdx + idx + 1)}</td>
                    <td style={{ ...cell, fontWeight: '700' }}>{item.empNo || item.EMP_NO || item.emp_no}</td>
                    <td style={cell}>{item.empNm || item.EMP_NM || item.emp_nm}</td>
                    <td style={cell}>{item.menuNm || item.MENU_NM || item.menuUrl || item.MENU_URL}</td>
                    <td style={{ padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'left', fontFamily: 'monospace', color: '#475569' }}>
                      <span title={queryParam} style={{
                        display: 'inline-block',
                        maxWidth: '520px',
                        overflow: 'hidden',
                        textOverflow: 'ellipsis',
                        whiteSpace: 'nowrap',
                        verticalAlign: 'middle'
                      }}>
                        {queryParam || '-'}
                      </span>
                    </td>
                    <td style={cell}>{item.recordCnt || item.RECORD_CNT || item.record_cnt || 0}</td>
                    <td style={cell}>{item.custDt || item.CUST_DT || item.cust_dt}</td>
                  </tr>
                );
              })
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

      {/* 페이징 — 건수는 서버 응답값 사용. 값이 없으면 페이저 미노출 */}
      <div style={{
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        gap: '4px',
        marginTop: '14px',
        fontSize: '12px'
      }}>
        {totalPages > 1 && (
          <>
        <button type="button" style={pagerBtn(page === 1)} disabled={page === 1} onClick={() => goPage(1)}>«</button>
        <button type="button" style={pagerBtn(page === 1)} disabled={page === 1} onClick={() => goPage(page - 1)}>‹</button>

        {pageNumbers.map(n => (
          <button
            key={n}
            type="button"
            onClick={() => goPage(n)}
            style={{
              minWidth: '28px',
              height: '26px',
              padding: '0 8px',
              border: n === page ? '1px solid #0284c7' : '1px solid #cbd5e1',
              borderRadius: '3px',
              background: n === page ? '#0284c7' : '#fff',
              color: n === page ? '#fff' : '#1e293b',
              fontWeight: n === page ? '700' : '400',
              cursor: 'pointer'
            }}
          >
            {n}
          </button>
        ))}

        <button type="button" style={pagerBtn(page === totalPages)} disabled={page === totalPages} onClick={() => goPage(page + 1)}>›</button>
        <button type="button" style={pagerBtn(page === totalPages)} disabled={page === totalPages} onClick={() => goPage(totalPages)}>»</button>
          </>
        )}

        <span style={{ marginLeft: '12px', color: '#475569' }}>
          {totalCount > 0
            ? (pageSize > 0
              ? `${startIdx + 1}~${Math.min(startIdx + pageSize, totalCount)} / 총 ${totalCount}건`
              : `총 ${totalCount}건`)
            : '0건'}
        </span>
      </div>
    </div>
  );
}
