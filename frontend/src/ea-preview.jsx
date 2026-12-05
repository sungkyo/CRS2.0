/**
 * @screen
 * 화면 : 공통 — EA 화면 미리보기
 * 파일 : frontend/src/ea-preview.jsx
 */

import React from 'react';
import { createRoot } from 'react-dom/client';
import axios from 'axios';
import ExpCorpAddrView from './views/ExpCorpAddrView';

const psnrRows = [
  {
    rn: 1,
    ddlg_brch_nm: '본점',
    ddlg_mg_emp_nm: '홍길동',
    cust_no: 'CUST0001',
    cust_nm: '김철수',
    acc_no: '123-456-789012',
    rpt_trty_dscd_nm: '미국',
    cntry_nm: '미국',
    mbl_no: '010-1234-5678',
    home_post: '10001',
    home_addr: '350 5th Ave, New York, NY',
    email: 'chulsoo@example.com',
    rpt_xcn_yn: 'N',
    rmk: '',
    rpt_ym: '202612',
    lt_dt: '20261031',
    lt_id_nm: '관리자',
  },
  {
    rn: 2,
    ddlg_brch_nm: '강남지점',
    ddlg_mg_emp_nm: '이영희',
    cust_no: 'CUST0002',
    cust_nm: '박민수',
    acc_no: '987-654-321098',
    rpt_trty_dscd_nm: '일본',
    cntry_nm: '일본',
    mbl_no: '010-9876-5432',
    home_post: '100-0001',
    home_addr: '1-1 Chiyoda, Tokyo',
    email: 'minsoo@example.com',
    rpt_xcn_yn: 'Y',
    rmk: '주소 확인 필요',
    rpt_ym: '202612',
    lt_dt: '20261031',
    lt_id_nm: '관리자',
  },
];

const countries = [
  { cntry_cd: 'US', cntry_nm: '미국' },
  { cntry_cd: 'JP', cntry_nm: '일본' },
  { cntry_cd: 'CN', cntry_nm: '중국' },
];

/* 레이아웃(LNB 240px) 폭을 흉내내기 위한 목업 어댑터 */
axios.defaults.adapter = async (config) => {
  const url = config.url || '';
  let data = { list: [], totalCount: 0 };
  if (url.includes('psnrList')) data = { list: psnrRows, totalCount: psnrRows.length };
  else if (url.includes('corpList')) data = { list: [], totalCount: 0 };
  else if (url.includes('cntry/listData')) data = { list: countries, totalCount: countries.length };
  return {
    data,
    status: 200,
    statusText: 'OK',
    headers: {},
    config,
    request: {},
  };
};

function Shell() {
  return (
    <div className="preview-shell">
      <div className="preview-lnb" />
      <div className="preview-content">
        <ExpCorpAddrView />
      </div>
    </div>
  );
}

createRoot(document.getElementById('root')).render(<Shell />);

setTimeout(() => {
  const btn = document.querySelector('.ea-search-actions button');
  if (btn) btn.click();
}, 400);
