/**
 * @screen
 * 화면 : 시스템 > 사용자/관리자
 * 메뉴 : MENU_07_01
 * 레거시 URL : /system/listUsr/list.do
 * 공유 메뉴 : MENU_07_02(시스템 > 사용자 권한)
 * 파일 : frontend/src/views/UserMngView.jsx
 */

import React, { useEffect, useState } from 'react';
import axios from 'axios';

const FORM = { headers: { 'Content-Type': 'application/x-www-form-urlencoded' } };

const toForm = (obj) => {
  const params = new URLSearchParams();
  Object.keys(obj).forEach((k) => {
    if (obj[k] !== undefined && obj[k] !== null) params.append(k, obj[k]);
  });
  return params;
};

const CTRL = {
  height: '24px',
  border: '1px solid #cbd5e1',
  borderRadius: '2px',
  padding: '0 6px',
  fontSize: '12px',
  background: '#fff',
  outline: 'none'
};

const TH_LABEL = {
  padding: '4px 10px',
  background: 'transparent',
  border: 'none',
  textAlign: 'left',
  fontWeight: 'bold',
  fontSize: '12px',
  color: '#555',
  whiteSpace: 'nowrap',
  width: '70px'
};

const G_TH = {
  padding: '6px',
  borderRight: '1px solid #cbd5e1',
  borderBottom: '1px solid #cbd5e1',
  textAlign: 'center',
  fontWeight: '700',
  color: '#1e293b',
  background: '#f7f7f7',
  whiteSpace: 'nowrap',
  fontSize: '12px'
};

const G_TD = {
  padding: '6px',
  borderRight: '1px solid #cbd5e1',
  borderBottom: '1px solid #e2e8f0',
  textAlign: 'center',
  whiteSpace: 'nowrap',
  fontSize: '12px'
};

const F_TH = {
  padding: '6px 8px',
  background: '#f5f7fa',
  border: '1px solid #d8dee8',
  textAlign: 'left',
  fontWeight: 'bold',
  fontSize: '12px',
  width: '30%'
};

const F_TD = { padding: '5px 8px', border: '1px solid #d8dee8', fontSize: '12px' };

const EMPTY_FORM = {
  empNo: '', empNm: '', loginPwd: '', authrCd: '', brchCd: '', empStat: '01', hdpNo: '', email: ''
};

export default function UserMngView({ mode = 'USER' }) {
  const [brchOpts, setBrchOpts] = useState([]);
  const [statOpts, setStatOpts] = useState([]);
  const [authrOpts, setAuthrOpts] = useState([]);
  const [rows, setRows] = useState([]);
  const [checked, setChecked] = useState([]);
  const [loading, setLoading] = useState(false);
  const [searched, setSearched] = useState(false);
  const [form, setForm] = useState({ brchCd: '', empNo: '', empNm: '', empStat: '' });
  const [modal, setModal] = useState(null); // { mode:'insert'|'update', data }
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    (async () => {
      try {
        const [b, s, a] = await Promise.all([
          axios.post('/re/api/data/branchList.do', toForm({}), FORM),
          axios.post('/re/api/data/codeList.do', toForm({ upperCd: '747' }), FORM),
          axios.post('/re/api/data/codeList.do', toForm({ upperCd: 'AUTHR_CD' }), FORM)
        ]);
        setBrchOpts(b.data && b.data.list ? b.data.list : []);
        setStatOpts(s.data && s.data.list ? s.data.list : []);
        setAuthrOpts(a.data && a.data.list ? a.data.list : []);
      } catch (err) {
        console.log('option load failed', err);
      }
      runSearch();
    })();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const setField = (key, value) => setForm((prev) => ({ ...prev, [key]: value }));

  const runSearch = async () => {
    setLoading(true);
    try {
      const res = await axios.post(
        '/re/api/data/userList.do',
        toForm({ brchCd: form.brchCd, empNo: form.empNo, empNm: form.empNm, empStat: form.empStat }),
        FORM
      );
      setRows(res.data && res.data.list ? res.data.list : []);
      setChecked([]);
    } catch (err) {
      console.log('userList failed', err);
      setRows([]);
    } finally {
      setLoading(false);
      setSearched(true);
    }
  };

  const toggle = (empNo) =>
    setChecked((prev) => (prev.includes(empNo) ? prev.filter((x) => x !== empNo) : [...prev, empNo]));

  const openInsert = () => setModal({ mode: 'insert', data: { ...EMPTY_FORM } });
  const openUpdate = (row) =>
    setModal({
      mode: 'update',
      data: {
        empNo: row.emp_no,
        empNm: row.emp_nm,
        loginPwd: '',
        authrCd: row.authr_cd,
        brchCd: row.brch_cd,
        empStat: row.emp_stat || '01',
        hdpNo: row.hdp_no,
        email: row.email
      }
    });

  const setModalField = (key, value) => setModal((prev) => ({ ...prev, data: { ...prev.data, [key]: value } }));

  const saveModal = async () => {
    if (!modal) return;
    const d = modal.data;
    if (!d.empNo || !d.empNm) {
      alert('사원번호와 사원명을 입력하세요.');
      return;
    }
    if (modal.mode === 'insert' && !d.loginPwd) {
      alert('패스워드를 입력하세요.');
      return;
    }
    setSaving(true);
    try {
      const res = await axios.post('/re/api/data/userSave.do', toForm(d), FORM);
      const data = res.data || {};
      alert(data.resultMsg || '처리되었습니다.');
      if (data.resultCode === 'true') {
        setModal(null);
        runSearch();
      }
    } catch (err) {
      alert('저장 중 오류가 발생했습니다.');
    } finally {
      setSaving(false);
    }
  };

  const deleteSelected = async () => {
    if (checked.length === 0) {
      alert('대상을 선택하세요');
      return;
    }
    if (!window.confirm('선택한 사용자를 삭제하시겠습니까?')) return;
    try {
      const res = await axios.post('/re/api/data/userDelete.do', toForm({ empNos: checked.join(',') }), FORM);
      const data = res.data || {};
      alert(data.resultMsg || '처리되었습니다.');
      if (data.resultCode === 'true') runSearch();
    } catch (err) {
      alert('삭제 중 오류가 발생했습니다.');
    }
  };

  return (
    <div style={{ padding: '0px 8px 40px 8px', fontFamily: "'Malgun Gothic', 'Dotum', sans-serif" }}>

      {/* 검색영역 (레거시 searchWrap) */}
      <div style={{
        border: '1px solid #b8c1cc',
        background: "#f5f7fa url('/images/common/ico_search.gif') no-repeat 17px 50%",
        padding: '8px 10px 8px 60px',
        marginBottom: '10px',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between',
        gap: '10px'
      }}>
        <table style={{ borderCollapse: 'collapse' }}>
          <tbody>
            <tr>
              <th style={TH_LABEL}>지점</th>
              <td style={{ padding: '2px 10px 2px 0' }}>
                <select style={{ ...CTRL, width: '110px' }} value={form.brchCd} onChange={(e) => setField('brchCd', e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {brchOpts.map((b, i) => (
                    <option key={i} value={b.brchCd}>{b.brchNm}</option>
                  ))}
                </select>
              </td>
              <th style={TH_LABEL}>사원번호</th>
              <td style={{ padding: '2px 10px 2px 0' }}>
                <input style={{ ...CTRL, width: '100px' }} value={form.empNo}
                  onChange={(e) => setField('empNo', e.target.value)}
                  onKeyDown={(e) => { if (e.key === 'Enter') runSearch(); }} />
              </td>
              <th style={TH_LABEL}>사원명</th>
              <td style={{ padding: '2px 10px 2px 0' }}>
                <input style={{ ...CTRL, width: '100px' }} value={form.empNm}
                  onChange={(e) => setField('empNm', e.target.value)}
                  onKeyDown={(e) => { if (e.key === 'Enter') runSearch(); }} />
              </td>
              <th style={TH_LABEL}>재직구분</th>
              <td style={{ padding: '2px 10px 2px 0' }}>
                <select style={{ ...CTRL, width: '80px' }} value={form.empStat} onChange={(e) => setField('empStat', e.target.value)}>
                  <option value="">:: ALL ::</option>
                  {statOpts.map((c, i) => (
                    <option key={i} value={c.code}>{c.cdName}</option>
                  ))}
                </select>
              </td>
            </tr>
          </tbody>
        </table>

        <div style={{ whiteSpace: 'nowrap' }}>
          <button type="button" onClick={runSearch} disabled={loading}
            style={{ background: '#1d4f8c', color: '#fff', border: 'none', padding: '7px 18px', borderRadius: '2px', fontWeight: '700', fontSize: '12px', cursor: 'pointer' }}>
            {loading ? '조회중...' : '검색'}
          </button>
          <button type="button" onClick={openInsert}
            style={{ background: '#1d4f8c', color: '#fff', border: 'none', padding: '7px 18px', borderRadius: '2px', fontWeight: '700', fontSize: '12px', cursor: 'pointer', marginLeft: '4px' }}>
            등록
          </button>
          <button type="button" onClick={deleteSelected}
            style={{ background: '#e9edf3', color: '#334155', border: '1px solid #b8c1cc', padding: '7px 18px', borderRadius: '2px', fontWeight: '700', fontSize: '12px', cursor: 'pointer', marginLeft: '4px' }}>
            삭제
          </button>
        </div>
      </div>

      {/* 그리드 */}
      <div style={{ overflowX: 'auto', maxHeight: '600px', overflowY: 'auto', border: '1px solid #cbd5e1' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12px' }}>
          <thead>
            <tr>
              <th style={{ ...G_TH, width: '40px' }}>&nbsp;</th>
              <th style={{ ...G_TH, width: '60px' }}>no</th>
              <th style={{ ...G_TH, width: '110px' }}>사원번호</th>
              <th style={{ ...G_TH, width: '120px' }}>사원명</th>
              <th style={{ ...G_TH, width: '120px' }}>지점명</th>
              <th style={{ ...G_TH, width: '150px' }}>재직구분</th>
              <th style={{ ...G_TH, width: '130px' }}>핸드폰번호</th>
              <th style={{ ...G_TH }}>이메일</th>
            </tr>
          </thead>
          <tbody>
            {rows.length === 0 ? (
              <tr>
                <td colSpan={8} style={{ padding: '30px', textAlign: 'center', color: '#94a3b8' }}>
                  {searched ? '해당 데이터가 없습니다.' : '검색 조건을 입력하고 검색하세요.'}
                </td>
              </tr>
            ) : (
              rows.map((row, index) => (
                <tr key={index} style={{ background: index % 2 === 1 ? '#fafcff' : '#fff', cursor: 'pointer' }}>
                  <td style={G_TD}>
                    <input type="checkbox" checked={checked.includes(row.emp_no)} onChange={() => toggle(row.emp_no)} />
                  </td>
                  <td style={G_TD}>{row.no}</td>
                  <td style={{ ...G_TD, color: '#1d4f8c', fontWeight: '700' }}
                    onClick={() => openUpdate(row)}>{row.emp_no}</td>
                  <td style={G_TD} onClick={() => openUpdate(row)}>{row.emp_nm}</td>
                  <td style={G_TD} onClick={() => openUpdate(row)}>{row.brch_nm}</td>
                  <td style={G_TD} onClick={() => openUpdate(row)}>{row.emp_stat_nm}</td>
                  <td style={G_TD} onClick={() => openUpdate(row)}>{row.hdp_no}</td>
                  <td style={{ ...G_TD, textAlign: 'left', paddingLeft: '10px' }} onClick={() => openUpdate(row)}>{row.email}</td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>

      {/* 등록/수정 모달 */}
      {modal && (
        <div style={{
          position: 'fixed', inset: 0, background: 'rgba(15,23,42,0.35)', zIndex: 1000,
          display: 'flex', alignItems: 'center', justifyContent: 'center'
        }}>
          <div style={{ width: '520px', background: '#fff', border: '1px solid #94a3b8', borderRadius: '3px', boxShadow: '0 10px 30px rgba(0,0,0,0.25)' }}>
            <div style={{ background: '#1d4f8c', color: '#fff', padding: '8px 12px', fontSize: '13px', fontWeight: '700' }}>
              {modal.mode === 'insert' ? '사용자 등록' : '사용자 수정'}
            </div>
            <div style={{ padding: '12px' }}>
              <table style={{ width: '100%', borderCollapse: 'collapse' }}>
                <tbody>
                  <tr>
                    <th style={F_TH}>사원번호<span style={{ color: 'red' }}>*</span></th>
                    <td style={F_TD}>
                      <input style={{ ...CTRL, width: '150px', background: modal.mode === 'update' ? '#f1f5f9' : '#fff' }}
                        value={modal.data.empNo} readOnly={modal.mode === 'update'}
                        onChange={(e) => setModalField('empNo', e.target.value)} />
                    </td>
                  </tr>
                  <tr>
                    <th style={F_TH}>사원명<span style={{ color: 'red' }}>*</span></th>
                    <td style={F_TD}>
                      <input style={{ ...CTRL, width: '150px' }} value={modal.data.empNm}
                        onChange={(e) => setModalField('empNm', e.target.value)} />
                    </td>
                  </tr>
                  <tr>
                    <th style={F_TH}>패스워드{modal.mode === 'insert' && <span style={{ color: 'red' }}>*</span>}</th>
                    <td style={F_TD}>
                      <input type="password" style={{ ...CTRL, width: '150px' }} value={modal.data.loginPwd}
                        placeholder={modal.mode === 'update' ? '변경 시에만 입력' : ''}
                        onChange={(e) => setModalField('loginPwd', e.target.value)} />
                    </td>
                  </tr>
                  <tr>
                    <th style={F_TH}>권한<span style={{ color: 'red' }}>*</span></th>
                    <td style={F_TD}>
                      <select style={{ ...CTRL, width: '220px' }} value={modal.data.authrCd}
                        onChange={(e) => setModalField('authrCd', e.target.value)}>
                        <option value="">:: 선택 ::</option>
                        {authrOpts.map((c, i) => (
                          <option key={i} value={c.code}>{c.cdName}</option>
                        ))}
                      </select>
                    </td>
                  </tr>
                  <tr>
                    <th style={F_TH}>지점</th>
                    <td style={F_TD}>
                      <select style={{ ...CTRL, width: '150px' }} value={modal.data.brchCd}
                        onChange={(e) => setModalField('brchCd', e.target.value)}>
                        <option value="">:: 선택 ::</option>
                        {brchOpts.map((b, i) => (
                          <option key={i} value={b.brchCd}>{b.brchNm}</option>
                        ))}
                      </select>
                    </td>
                  </tr>
                  <tr>
                    <th style={F_TH}>재직구분</th>
                    <td style={F_TD}>
                      <select style={{ ...CTRL, width: '180px' }} value={modal.data.empStat}
                        onChange={(e) => setModalField('empStat', e.target.value)}>
                        {statOpts.map((c, i) => (
                          <option key={i} value={c.code}>{c.cdName}</option>
                        ))}
                      </select>
                    </td>
                  </tr>
                  <tr>
                    <th style={F_TH}>핸드폰번호</th>
                    <td style={F_TD}>
                      <input style={{ ...CTRL, width: '180px' }} value={modal.data.hdpNo}
                        onChange={(e) => setModalField('hdpNo', e.target.value)} />
                    </td>
                  </tr>
                  <tr>
                    <th style={F_TH}>이메일<span style={{ color: 'red' }}>*</span></th>
                    <td style={F_TD}>
                      <input style={{ ...CTRL, width: '240px' }} value={modal.data.email}
                        onChange={(e) => setModalField('email', e.target.value)} />
                    </td>
                  </tr>
                </tbody>
              </table>

              <div style={{ textAlign: 'center', marginTop: '14px' }}>
                <button type="button" onClick={saveModal} disabled={saving}
                  style={{ background: '#1d6fb8', color: '#fff', border: 'none', padding: '7px 24px', borderRadius: '2px', fontWeight: '700', fontSize: '12px', cursor: 'pointer', marginRight: '6px' }}>
                  {saving ? '저장중...' : '저장'}
                </button>
                <button type="button" onClick={() => setModal(null)}
                  style={{ background: '#e2e8f0', color: '#334155', border: '1px solid #cbd5e1', padding: '7px 24px', borderRadius: '2px', fontWeight: '700', fontSize: '12px', cursor: 'pointer' }}>
                  닫기
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
