import axios from 'axios';

const API = axios.create({
  headers: {
    'Content-Type': 'application/x-www-form-urlencoded',
  },
});

// 전역 세션 만료 감지
// 서버가 login:false 또는 401/403 을 돌려주면 로그인 화면으로 되돌린다.
const SESSION_EXPIRED_EVENT = 'crs:session-expired';

const isAuthUrl = (url) => {
  const u = url || '';
  return u.includes('/session.do') || u.includes('login.do') || u.includes('logout.do');
};

axios.interceptors.response.use(
  (res) => {
    const url = res.config && res.config.url;
    if (!isAuthUrl(url) && res.data && res.data.login === false) {
      window.dispatchEvent(new Event(SESSION_EXPIRED_EVENT));
    }
    return res;
  },
  (error) => {
    const status = error.response ? error.response.status : 0;
    const url = error.config && error.config.url;
    if ((status === 401 || status === 403) && !isAuthUrl(url)) {
      window.dispatchEvent(new Event(SESSION_EXPIRED_EVENT));
    }
    return Promise.reject(error);
  }
);

// Helper for x-www-form-urlencoded params
const toFormParams = (obj) => {
  const params = new URLSearchParams();
  for (const key in obj) {
    if (obj[key] !== undefined && obj[key] !== null) {
      params.append(key, obj[key]);
    }
  }
  return params;
};

// Auth API
export class AuthAPI {
  static async login(empNo, loginPwd) {
    return API.post('/login.do', toFormParams({ empNo, loginPwd }));
  }

  static async logout() {
    return API.post('/logout.do');
  }

  static async session() {
    return API.get('/re/api/session.do', { headers: { 'Cache-Control': 'no-cache' } });
  }
}

export { SESSION_EXPIRED_EVENT };

// Dashboard API
export class DashboardAPI {
  static async getMainData() {
    return API.post('/mng/main/mainData.do');
  }
}

// Common Code API
export class CodeAPI {
  static async getCodeList(upperCd = 'ROOT', cdLvl = '1', cdName = '') {
    return API.post('/system/listCode/list_data.do', toFormParams({ upperCd, cdLvl, cdName }));
  }
}

// Country API
export class CountryAPI {
  static async getCountryList(s_rpt_trty_dscd = '01', s_cntry_nm = '') {
    return API.post('/ready/cntry/listData.do', toFormParams({ s_rpt_trty_dscd, s_cntry_nm }));
  }
}

// Base Config API
export class BaseConfigAPI {
  static async getBaseList(s_rpt_ym = '202610') {
    return API.post('/ready/base/listData.do', toFormParams({ s_rpt_ym }));
  }
}

// Products API
export class ProductsAPI {
  static async getProductList(s_rpt_ym = '202610', s_prd_dscd = '01') {
    return API.post('/ready/prd/listData.do', toFormParams({ s_rpt_ym, s_prd_dscd }));
  }
}

// Exception API
export class ExceptionAPI {
  static async getExceptionList(s_rpt_ym = '202610') {
    return API.post('/ready/xcp/listData.do', toFormParams({ s_rpt_ym }));
  }
}

// Report Result API
export class ReportAPI {
  static async getPsnrList(rpt_Ym = '202610', s_cust_nm = '') {
    return API.post('/report/eng/psnrList.do', toFormParams({ rpt_Ym, s_cust_nm }));
  }

  static async getCorpList(rpt_Ym = '202610', s_cust_nm = '') {
    return API.post('/report/eng/corpList.do', toFormParams({ rpt_Ym, s_cust_nm }));
  }
}

// Audit Log API
export class AuditLogAPI {
  static async getLoginLogs() {
    return API.post('/system/listLoginLog/list.do');
  }
}
