/**
 * @screen
 * 화면 : 시스템 > 접속 감사 로그
 * 메뉴 : MENU_07_06
 * 레거시 URL : /system/listLoginLog/list.do
 * 파일 : frontend/src/views/AuditLogView.jsx
 */

import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Search, Shield, X, FileText } from 'lucide-react';

export default function AuditLogView() {
  const [sUserNm, setSUserNm] = useState('');
  const [userLogList, setUserLogList] = useState([]);
  const [loading, setLoading] = useState(false);

  // Modal States for 로그인로그 관리
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [selectedUser, setSelectedUser] = useState(null);
  const [detailLogs, setDetailLogs] = useState([]);

  useEffect(() => {
    fetchUserLogList();
  }, []);

  // Real-time MariaDB Query via MyBatis
  const fetchUserLogList = async () => {
    setLoading(true);
    try {
      const res = await axios.post('/re/api/data/loginLogList.do', new URLSearchParams({
        s_user_nm: sUserNm
      }), {
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
      });

      if (res.data && res.data.list) {
        setUserLogList(res.data.list);
      } else {
        setUserLogList([]);
      }
    } catch (err) {
      console.log('Error fetching MariaDB login logs:', err);
    } finally {
      setLoading(false);
    }
  };

  // Real-time MariaDB Detail Query
  const openLogDetailModal = async (userRow) => {
    setSelectedUser(userRow);
    setIsModalOpen(true);
    try {
      const res = await axios.post('/re/api/data/loginLogDetail.do', new URLSearchParams({
        empNo: userRow.empNo || userRow.emp_no
      }), {
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
      });

      if (res.data && res.data.list) {
        setDetailLogs(res.data.list);
      } else {
        setDetailLogs([]);
      }
    } catch (err) {
      console.log('Error fetching log details:', err);
    }
  };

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
          <span style={{ fontWeight: '700', color: '#1e293b' }}>이름</span>
          <input
            type="text"
            style={{ width: '180px', height: '26px', border: '1px solid #cbd5e1', borderRadius: '3px', padding: '0 8px', fontSize: '12px' }}
            value={sUserNm}
            onChange={e => setSUserNm(e.target.value)}
            onKeyDown={e => { if (e.key === 'Enter') fetchUserLogList(); }}
            placeholder="사용자명 또는 사번 입력"
          />
        </div>

        <div>
          <button
            type="button"
            onClick={fetchUserLogList}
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

      {/* Real-Time MariaDB User Access Summary Table */}
      <div style={{ overflowX: 'auto' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse', border: '1px solid #cbd5e1', fontSize: '12px' }}>
          <thead>
            <tr style={{ background: '#f1f5f9', borderBottom: '1px solid #cbd5e1' }}>
              <th style={{ width: '6%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>번호</th>
              <th style={{ width: '10%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>사번</th>
              <th style={{ width: '10%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>이름</th>
              <th style={{ width: '12%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>지점</th>
              <th style={{ width: '12%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>핸드폰</th>
              <th style={{ width: '22%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>이메일</th>
              <th style={{ width: '12%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>가입일</th>
              <th style={{ width: '10%', padding: '8px', textAlign: 'center' }}>이력보기</th>
            </tr>
          </thead>
          <tbody>
            {userLogList.length > 0 ? (
              userLogList.map((item, idx) => (
                <tr key={idx} style={{ borderBottom: '1px solid #e2e8f0' }}>
                  <td style={{ textAlign: 'center', padding: '8px', borderRight: '1px solid #cbd5e1' }}>{item.dispnum || item.DISPNUM || item.disp_num || (idx + 1)}</td>
                  <td style={{ textAlign: 'center', padding: '8px', borderRight: '1px solid #cbd5e1', fontWeight: '700' }}>{item.empNo || item.EMP_NO || item.emp_no}</td>
                  <td style={{ padding: '8px', borderRight: '1px solid #cbd5e1', fontWeight: '700' }}>{item.empNm || item.EMP_NM || item.emp_nm}</td>
                  <td style={{ textAlign: 'center', padding: '8px', borderRight: '1px solid #cbd5e1' }}>{item.brchNm || item.BRCH_NM || item.brch_nm || '-'}</td>
                  <td style={{ textAlign: 'center', padding: '8px', borderRight: '1px solid #cbd5e1' }}>{item.hdpNo || item.HDP_NO || item.hdp_no || '-'}</td>
                  <td style={{ padding: '8px', borderRight: '1px solid #cbd5e1' }}>{item.email || item.EMAIL || '-'}</td>
                  <td style={{ textAlign: 'center', padding: '8px', borderRight: '1px solid #cbd5e1' }}>{item.fstDt || item.FST_DT || item.fst_dt || item.regDt || item.REG_DT || item.reg_dt}</td>
                  <td style={{ textAlign: 'center', padding: '8px' }}>
                    <button
                      type="button"
                      onClick={() => openLogDetailModal(item)}
                      style={{
                        background: '#e2e8f0',
                        color: '#1e293b',
                        border: '1px solid #cbd5e1',
                        padding: '3px 12px',
                        borderRadius: '3px',
                        fontSize: '11px',
                        fontWeight: '700',
                        cursor: 'pointer'
                      }}
                    >
                      {item.logcnt || item.LOGCNT || item.logCnt || item.LOG_CNT || item.log_cnt || 0}건
                    </button>
                  </td>
                </tr>
              ))
            ) : (
              <tr>
                <td colSpan={8} style={{ padding: '30px', textAlign: 'center', color: '#64748b' }}>
                  해당 데이터가 없습니다.
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>

      {/* 로그인로그 관리 Modal Popup */}
      {isModalOpen && selectedUser && (
        <div style={{ position: 'fixed', top: 0, left: 0, right: 0, bottom: 0, background: 'rgba(0,0,0,0.4)', display: 'flex', justifyContent: 'center', alignItems: 'center', zIndex: 9999 }}>
          <div style={{ background: '#fff', borderRadius: '4px', width: '620px', maxHeight: '80vh', display: 'flex', flexDirection: 'column', border: '1px solid #1e3a8a', boxShadow: '0 20px 25px -5px rgba(0,0,0,0.3)' }}>
            
            {/* Modal Header */}
            <div style={{ padding: '12px 16px', background: '#1e3a8a', color: '#fff', fontWeight: '700', fontSize: '14px', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <span>로그인로그 관리 - 사번: {selectedUser.empNo || selectedUser.EMP_NO || selectedUser.emp_no}</span>
              <button onClick={() => setIsModalOpen(false)} style={{ background: 'transparent', border: 'none', color: '#fff', cursor: 'pointer' }}>
                <X size={18} />
              </button>
            </div>

            {/* Modal Body Table */}
            <div style={{ padding: '16px', overflowY: 'auto', flex: 1, maxHeight: '450px' }}>
              <table style={{ width: '100%', borderCollapse: 'collapse', border: '1px solid #cbd5e1', fontSize: '12px' }}>
                <thead>
                  <tr style={{ background: '#f1f5f9', borderBottom: '1px solid #cbd5e1' }}>
                    <th style={{ width: '10%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>번호</th>
                    <th style={{ width: '18%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>사번</th>
                    <th style={{ width: '18%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>이름</th>
                    <th style={{ width: '24%', padding: '8px', borderRight: '1px solid #cbd5e1', textAlign: 'center' }}>로그인IP</th>
                    <th style={{ width: '30%', padding: '8px', textAlign: 'center' }}>로그인시간</th>
                  </tr>
                </thead>
                <tbody>
                  {detailLogs.length > 0 ? (
                    detailLogs.map((log, index) => (
                      <tr key={index} style={{ borderBottom: '1px solid #e2e8f0' }}>
                        <td style={{ padding: '8px', textAlign: 'center', borderRight: '1px solid #cbd5e1' }}>{log.dispnum || log.DISPNUM || (index + 1)}</td>
                        <td style={{ padding: '8px', textAlign: 'center', borderRight: '1px solid #cbd5e1' }}>{log.empNo || log.EMP_NO || selectedUser.empNo}</td>
                        <td style={{ padding: '8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontWeight: '700' }}>{log.empNm || log.EMP_NM || selectedUser.empNm}</td>
                        <td style={{ padding: '8px', textAlign: 'center', borderRight: '1px solid #cbd5e1', fontFamily: 'monospace' }}>{log.loginIpAddr || log.LOGIN_IP_ADDR || '127.0.0.1'}</td>
                        <td style={{ padding: '8px', textAlign: 'center', color: '#1e293b' }}>{log.fstDt || log.FST_DT}</td>
                      </tr>
                    ))
                  ) : (
                    <tr>
                      <td colSpan={5} style={{ padding: '20px', textAlign: 'center', color: '#64748b' }}>
                        상세 접속 로그가 없습니다.
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            </div>

            {/* Modal Footer */}
            <div style={{ padding: '10px 16px', borderTop: '1px solid #cbd5e1', textAlign: 'right', background: '#f8fafc' }}>
              <button
                type="button"
                onClick={() => setIsModalOpen(false)}
                style={{
                  background: '#64748b',
                  color: '#fff',
                  border: 'none',
                  padding: '6px 16px',
                  borderRadius: '3px',
                  fontSize: '12px',
                  cursor: 'pointer'
                }}
              >
                닫기
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
