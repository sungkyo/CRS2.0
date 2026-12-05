package egovframework.crs.web;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;

import org.json.simple.JSONArray;
import org.json.simple.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.ionsoft.co.kr.cmm.LoginUtil;
import egovframework.ionsoft.co.kr.system.service.UserVO;
import egovframework.ionsoft.co.kr.common.service.CommonService;
import egovframework.ionsoft.co.kr.common.service.CommonVO;
import egovframework.ionsoft.co.kr.system.service.LoginLogService;
import egovframework.ionsoft.co.kr.system.service.LoginLogVO;
import egovframework.ionsoft.co.kr.system.service.PerDataLogService;
import egovframework.ionsoft.co.kr.system.service.PerDataLogVO;

/**
 * [CRS2.0] React SPA 전용 조회 API.
 *
 * 레거시(ionsoft) 소스는 수정하지 않고, 기존 레거시 서비스(CommonService/LoginLogService/PerDataLogService)를
 * 그대로 호출해서 JSON 으로 변환한다.
 * (레거시 JSONUtil 은 리플렉션으로 static logger 까지 직렬화하므로 여기서는 사용하지 않는다)
 */
@Controller
@RequestMapping("/re/api/data")
public class ReDataApiController {

    @Autowired
    private CommonService commonService;

    @Autowired
    private LoginLogService loginLogService;

    @Autowired
    private PerDataLogService perDataLogService;

    @Autowired
    private JdbcTemplate jdbcTemplate;

    /** 보고년월 목록 (TB_GD_M_DDLG_BS 의 RPT_YM) */
    @RequestMapping(value = "/rptYmList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject rptYmList(HttpServletRequest request) throws Exception {
        JSONArray array = new JSONArray();
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT DISTINCT RPT_YM FROM TB_GD_M_DDLG_BS WHERE RPT_YM IS NOT NULL AND RPT_YM <> '' ORDER BY RPT_YM DESC");
        for (Map<String, Object> row : rows) {
            String ym = str(row.get("RPT_YM"));
            if (ym.isEmpty()) {
                continue;
            }
            Map<String, Object> item = new LinkedHashMap<String, Object>();
            item.put("rpt_ym", ym);
            item.put("rpt_ym_nm", ym.length() >= 6 ? ym.substring(0, 4) + "-" + ym.substring(4, 6) : ym);
            array.add(item);
        }
        return wrap(array);
    }
    /** 공통코드 목록 (upperCd 기준) */
    @RequestMapping(value = "/codeList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject codeList(HttpServletRequest request) throws Exception {
        CommonVO param = new CommonVO();
        String upperCd = request.getParameter("upperCd");
        param.setUpperCd(upperCd == null ? "" : upperCd.trim());

        JSONArray array = new JSONArray();

        // 1차: 공통코드 테이블(CZ016C00) 직접 조회
        try {
            List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                    "SELECT CD, CD_NM FROM CZ016C00 WHERE CLASS_CD = ? ORDER BY CD", param.getUpperCd());
            for (Map<String, Object> row : rows) {
                Map<String, Object> item = new LinkedHashMap<String, Object>();
                item.put("code", str(row.get("CD")));
                item.put("cdName", str(row.get("CD_NM")));
                item.put("upperCd", param.getUpperCd());
                array.add(item);
            }
        } catch (Exception e) {
            // CZ016C00 조회 실패 시 레거시 공통코드로 대체
        }

        // 2차: 위에서 없으면 레거시 TB_COAC_CODE 조회
        if (array.isEmpty()) {
            List<CommonVO> list = commonService.selectComCodeList(param);
            if (list != null) {
                for (CommonVO vo : list) {
                    Map<String, Object> row = new LinkedHashMap<String, Object>();
                    row.put("code", vo.getCode());
                    row.put("cdName", vo.getCdName());
                    row.put("upperCd", vo.getUpperCd());
                    array.add(row);
                }
            }
        }
        return wrap(array);
    }

    /** 지점 목록 */
    @RequestMapping(value = "/branchList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject branchList(HttpServletRequest request) throws Exception {
        JSONArray array = new JSONArray();
        List<CommonVO> list = commonService.selectBrchAXList();
        if (list != null) {
            for (CommonVO vo : list) {
                Map<String, Object> row = new LinkedHashMap<String, Object>();
                row.put("brchCd", vo.getBrchCd());
                row.put("brchNm", vo.getBrchNm());
                array.add(row);
            }
        }
        return wrap(array);
    }

    /** 접속 감사로그 (사용자별 요약) */
    @RequestMapping(value = "/loginLogList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject loginLogList(HttpServletRequest request) throws Exception {
        LoginLogVO param = new LoginLogVO();
        String empNm = request.getParameter("empNm");
        if (empNm == null) {
            empNm = request.getParameter("s_user_nm");
        }
        param.setEmpNm(empNm == null ? "" : empNm.trim());

        JSONArray array = new JSONArray();
        List<LoginLogVO> list = loginLogService.selectLoginLogList(param);
        if (list != null) {
            for (LoginLogVO vo : list) {
                Map<String, Object> row = new LinkedHashMap<String, Object>();
                row.put("dispnum", vo.getDispnum());
                row.put("empNo", vo.getEmpNo());
                row.put("empNm", vo.getEmpNm());
                row.put("brchCd", vo.getBrchCd());
                row.put("brchNm", vo.getBrchNm());
                row.put("hdpNo", vo.getHdpNo());
                row.put("email", vo.getEmail());
                row.put("fstDt", vo.getFstDt());
                row.put("logcnt", vo.getLogcnt());
                array.add(row);
            }
        }
        return wrap(array);
    }

    /** 접속 감사로그 상세 */
    @RequestMapping(value = "/loginLogDetail.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject loginLogDetail(HttpServletRequest request) throws Exception {
        LoginLogVO param = new LoginLogVO();
        String empNo = request.getParameter("empNo");
        if (empNo == null) {
            empNo = request.getParameter("emp_no");
        }
        param.setEmpNo(empNo == null ? "" : empNo.trim());

        JSONArray array = new JSONArray();
        List<LoginLogVO> list = loginLogService.selectLoginLogDetailList(param);
        if (list != null) {
            for (LoginLogVO vo : list) {
                Map<String, Object> row = new LinkedHashMap<String, Object>();
                row.put("dispnum", vo.getDispnum());
                row.put("empNo", vo.getEmpNo());
                row.put("empNm", vo.getEmpNm());
                row.put("loginIpAddr", vo.getLoginIpAddr());
                row.put("fstDt", vo.getFstDt());
                array.add(row);
            }
        }
        return wrap(array);
    }

    /**
     * 개인정보 조회 감사로그.
     * 페이지 건수는 공통코드(PAGE / PAGE_SIZE 의 ETC1)에서 읽는다. 없으면 페이징 없이 전체 반환.
     */
    @RequestMapping(value = "/perDataLogList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject perDataLogList(HttpServletRequest request) throws Exception {
        PerDataLogVO param = new PerDataLogVO();
        param.setFromDt(normalizeDate(request.getParameter("fromDt")));
        param.setToDt(normalizeDate(request.getParameter("toDt")));

        String empNm = request.getParameter("empNm");
        param.setEmpNm(empNm == null ? "" : empNm.trim());

        List<PerDataLogVO> all = perDataLogService.selectPerDataLogList(param);
        if (all == null) {
            all = new ArrayList<PerDataLogVO>();
        }

        int pageNo = parseInt(request.getParameter("page"), 1);
        if (pageNo < 1) {
            pageNo = 1;
        }
        int pageSize = readPageSize();

        int totalCount = all.size();
        int fromIndex = 0;
        int toIndex = totalCount;
        if (pageSize > 0) {
            fromIndex = (pageNo - 1) * pageSize;
            if (fromIndex > totalCount) {
                fromIndex = totalCount;
            }
            toIndex = Math.min(fromIndex + pageSize, totalCount);
        }

        JSONArray array = new JSONArray();
        for (int i = fromIndex; i < toIndex; i++) {
            PerDataLogVO vo = all.get(i);
            Map<String, Object> row = new LinkedHashMap<String, Object>();
            row.put("dispnum", vo.getDispnum());
            row.put("empNo", vo.getEmpNo());
            row.put("empNm", vo.getEmpNm());
            row.put("menuNm", vo.getMenuNm());
            row.put("menuUrl", vo.getMenuUrl());
            row.put("queryParam", vo.getQueryParam());
            row.put("recordCnt", vo.getRecordCnt());
            row.put("custDt", vo.getCustDt());
            array.add(row);
        }

        JSONObject result = wrap(array);
        Map<String, Object> pageInfo = new LinkedHashMap<String, Object>();
        pageInfo.put("page", pageNo);
        pageInfo.put("pageSize", pageSize);
        pageInfo.put("totalCount", totalCount);
        pageInfo.put("totalPages", pageSize > 0 ? (int) Math.ceil((double) totalCount / pageSize) : (totalCount > 0 ? 1 : 0));
        result.put("page", pageInfo);
        return result;
    }

    /**
     * 실사결과 영문주소 수정 팝업 데이터 (React 전용).
     * 레거시 팝업 쿼리(selectEngPsnr)를 대체한다. 데이터가 없으면 message 를 반환한다.
     */
    @RequestMapping(value = "/engPopup.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject engPopup(HttpServletRequest request) throws Exception {
        String rptYm = trim(request.getParameter("rptYm"));
        String rptTrtyDscd = trim(request.getParameter("rptTrtyDscd"));
        String cntryCd = trim(request.getParameter("cntryCd"));
        String custNo = trim(request.getParameter("custNo"));
        String custKnd = trim(request.getParameter("custKnd"));

        JSONObject result = new JSONObject();
        result.put("success", true);

        if (custNo.isEmpty()) {
            result.put("message", "고객번호가 없습니다.");
            result.put("list", new JSONArray());
            return result;
        }

        boolean isCorp = "02".equals(custKnd) || "2".equals(custKnd);
        String table = isCorp ? "TB_GD_M_RPT_CRP" : "TB_GD_M_RPT_PRV";

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT CUST_NO, CUST_NM, OSA_ADR, OSA_ADR_CNTRY_CD, BIRTH_DT, TIN_NO, ");
        sql.append(isCorp ? "CUST_ENG_NM, '' AS CUST_FS_NM, '' AS CUST_LS_NM "
                          : "CUST_FS_NM, CUST_LS_NM, '' AS CUST_ENG_NM ");
        sql.append("FROM ").append(table).append(" ");
        sql.append("WHERE CUST_NO = ?");
        List<Object> args = new ArrayList<Object>();
        args.add(custNo);
        if (!rptYm.isEmpty()) {
            sql.append(" AND RPT_YM = ?");
            args.add(rptYm);
        }
        if (!rptTrtyDscd.isEmpty()) {
            sql.append(" AND RPT_TRTY_DSCD = ?");
            args.add(rptTrtyDscd);
        }
        if (!cntryCd.isEmpty()) {
            sql.append(" AND CNTRY_CD = ?");
            args.add(cntryCd);
        }
        sql.append(" LIMIT 1");

        List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), args.toArray());
        if (rows == null || rows.isEmpty()) {
            result.put("message", "해당 고객의 실사결과 정보를 찾을 수 없습니다. (고객번호: " + custNo + ")");
            result.put("list", new JSONArray());
            return result;
        }

        Map<String, Object> row = rows.get(0);
        JSONArray array = new JSONArray();
        Map<String, Object> item = new LinkedHashMap<String, Object>();
        item.put("custNo", value(row, "CUST_NO"));
        item.put("custNm", value(row, "CUST_NM"));
        item.put("custFsNm", value(row, "CUST_FS_NM"));
        item.put("custLsNm", value(row, "CUST_LS_NM"));
        item.put("custEngNm", value(row, "CUST_ENG_NM"));
        item.put("osaAdr", decryptSafe(value(row, "OSA_ADR")));
        item.put("osaAdrCntryCd", value(row, "OSA_ADR_CNTRY_CD"));
        item.put("birthDt", value(row, "BIRTH_DT"));
        item.put("tinNo", value(row, "TIN_NO"));
        array.add(item);

        result.put("list", array);
        return result;
    }

    /**
     * 개인 본인확인서 조회 (React 전용).
     * 레거시 due.selectPsnrDue 를 대체한다. (레거시 소스 무수정)
     */
    @RequestMapping(value = "/duePsnrLoad.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject duePsnrLoad(HttpServletRequest request) throws Exception {
        String custNo = trim(request.getParameter("custNo"));
        String accNo = trim(request.getParameter("accNo"));
        JSONObject result = new JSONObject();
        result.put("success", true);
        result.put("list", new JSONArray());

        // 계좌번호로 조회하는 경우 고객번호를 먼저 찾는다. (계좌마스터 → 보고계좌)
        if (custNo.isEmpty() && !accNo.isEmpty()) {
            custNo = resolveCustNoByAccount(accNo);
        }

        if (custNo.isEmpty()) {
            result.put("message", "고객번호를 입력하세요.");
            return result;
        }

        // 영업점 직원은 소속 지점 고객만 조회 가능
        String psnrScope = branchScope(request);
        if (!psnrScope.isEmpty()) {
            try {
                String targetBrch = str(jdbcTemplate.queryForObject(
                        "SELECT DDLG_BRCH_CD FROM TB_GD_M_DDLG WHERE RPT_YM = '202605' AND CUST_NO = ? LIMIT 1",
                        String.class, custNo));
                if (!psnrScope.equals(targetBrch)) {
                    result.put("message", "소속 지점 고객만 조회할 수 있습니다.");
                    return result;
                }
            } catch (Exception e) {
                result.put("message", "소속 지점 고객만 조회할 수 있습니다.");
                return result;
            }
        }

        List<Map<String, Object>> custRows = jdbcTemplate.queryForList(
                "SELECT CUST_NO, CUST_NM, CUST_KND, MBL_NO, EMAIL, HOME_POST, HOME_ADDR, HOME_DTL_ADDR "
              + "FROM TB_GD_M_CUST WHERE CUST_NO = ? LIMIT 1", custNo);

        if (custRows.isEmpty()) {
            result.put("message", "존재하지 않는 고객번호입니다. (고객번호: " + custNo + ")");
            return result;
        }

        Map<String, Object> cust = custRows.get(0);
        boolean isPerson = egovframework.ionsoft.co.kr.core.CustKnd.isPerson(str(cust.get("CUST_KND")));
        if (!isPerson) {
            result.put("message", "개인 고객이 아닙니다. (고객구분: " + str(cust.get("CUST_KND")) + ")");
            return result;
        }

        List<Map<String, Object>> dueRows = jdbcTemplate.queryForList(
                "SELECT CUST_NO, CUST_NM, CUST_ENG_NM, CUST_FS_NM, CUST_LS_NM, BIRTH_DT, CNTRY_CD, HOME_POST, HOME_ADDR, HOME_DTL_ADDR, "
              + "ENG_ADRS, TEL_NO, FORGEIN_YN, US_LIVE_KND, OTHER_LIVE_YN, NOT_LIVE_YN, DUE_STS, WRITE_DT, POST, BASE_ADDR, DTL_ADDR, "
              + "DUE_MNG_EMP, MNG_BIGO, REG_BIGO, RPT_YM "
              + "FROM TB_MAT_CUST_DUE WHERE CUST_NO = ? LIMIT 1", custNo);

        Map<String, Object> item = new LinkedHashMap<String, Object>();
        item.put("custNo", str(cust.get("CUST_NO")));
        item.put("accNo", accNo);
        item.put("custNm", str(cust.get("CUST_NM")));
        item.put("custEngNm", str(cust.get("CUST_ENG_NM")));
        item.put("birthDt", str(cust.get("BIRTH_DT")));
        item.put("cntryCd", str(cust.get("CNTRY_CD")));
        item.put("telNo", str(cust.get("TEL_NO")));
        item.put("post", str(cust.get("HOME_POST")));
        item.put("baseAddr", str(cust.get("HOME_ADDR")));
        item.put("dtlAddr", str(cust.get("HOME_DTL_ADDR")));
        item.put("exists", false);

        if (!dueRows.isEmpty()) {
            Map<String, Object> due = dueRows.get(0);
            item.put("exists", true);
            item.put("custNm", str(due.get("CUST_NM")));
            item.put("custEngNm", str(due.get("CUST_ENG_NM")));
            item.put("custFsNm", str(due.get("CUST_FS_NM")));
            item.put("custLsNm", str(due.get("CUST_LS_NM")));
            item.put("birthDt", str(due.get("BIRTH_DT")));
            item.put("cntryCd", str(due.get("CNTRY_CD")));
            item.put("post", str(due.get("POST")));
            item.put("baseAddr", decryptSafe(str(due.get("BASE_ADDR"))));
            item.put("dtlAddr", decryptSafe(str(due.get("DTL_ADDR"))));
            item.put("telNo", decryptSafe(str(due.get("TEL_NO"))));
            item.put("engAdrs", decryptSafe(str(due.get("ENG_ADRS"))));
            item.put("forgeinYn", str(due.get("FORGEIN_YN")));
            item.put("usLiveKnd", str(due.get("US_LIVE_KND")));
            item.put("otherLiveYn", str(due.get("OTHER_LIVE_YN")));
            item.put("notLiveYn", str(due.get("NOT_LIVE_YN")));
            item.put("dueSts", str(due.get("DUE_STS")));
            item.put("writeDt", str(due.get("WRITE_DT")));
            item.put("dueMngEmp", str(due.get("DUE_MNG_EMP")));
            item.put("mngBigo", str(due.get("MNG_BIGO")));
        }

        JSONArray array = new JSONArray();
        array.add(item);
        result.put("list", array);

        JSONArray countries = new JSONArray();
        List<Map<String, Object>> cntryRows = jdbcTemplate.queryForList(
                "SELECT CNTRY_SEQ, CNTRY_CD, TIN_NO, RPT_STS FROM TB_MAT_CNTRY_DUE WHERE CUST_NO = ? ORDER BY CNTRY_SEQ", custNo);
        for (Map<String, Object> row : cntryRows) {
            Map<String, Object> c = new LinkedHashMap<String, Object>();
            c.put("cntrySeq", str(row.get("CNTRY_SEQ")));
            c.put("cntryCd", str(row.get("CNTRY_CD")));
            c.put("tinNo", str(row.get("TIN_NO")));
            c.put("rptSts", str(row.get("RPT_STS")));
            countries.add(c);
        }
        result.put("countries", countries);
        return result;
    }

    /** 개인 본인확인서 저장 (신규/수정) */
    @RequestMapping(value = "/duePsnrSave.do", method = { RequestMethod.POST })
    public @ResponseBody JSONObject duePsnrSave(HttpServletRequest request) throws Exception {
        request.setCharacterEncoding("UTF-8");

        String custNo = trim(request.getParameter("custNo"));
        JSONObject result = new JSONObject();

        if (custNo.isEmpty()) {
            result.put("resultCode", "false");
            result.put("resultMsg", "고객번호가 없습니다.");
            return result;
        }

        String custNm = trim(request.getParameter("custNm"));
        String custEngNm = trim(request.getParameter("custEngNm"));
        String custFsNm = trim(request.getParameter("custFsNm"));
        String custLsNm = trim(request.getParameter("custLsNm"));
        String birthDt = trim(request.getParameter("birthDt"));
        String cntryCd = trim(request.getParameter("cntryCd"));
        String post = trim(request.getParameter("post"));
        String baseAddr = trim(request.getParameter("baseAddr"));
        String dtlAddr = trim(request.getParameter("dtlAddr"));
        String engAdrs = trim(request.getParameter("engAdrs"));
        String telNo = trim(request.getParameter("telNo"));
        String forgeinYn = trim(request.getParameter("forgeinYn"));
        String usLiveKnd = trim(request.getParameter("usLiveKnd"));
        String otherLiveYn = trim(request.getParameter("otherLiveYn"));
        String notLiveYn = trim(request.getParameter("notLiveYn"));
        String dueSts = trim(request.getParameter("dueSts"));
        String writeDt = trim(request.getParameter("writeDt"));
        String mngBigo = trim(request.getParameter("mngBigo"));

        if (custNm.isEmpty()) {
            result.put("resultCode", "false");
            result.put("resultMsg", "고객명을 입력하세요.");
            return result;
        }

        String baseAddrEnc = encryptSafe(baseAddr);
        String dtlAddrEnc = encryptSafe(dtlAddr);
        String telNoEnc = encryptSafe(telNo);
        String engAdrsEnc = encryptSafe(engAdrs);
        String now = new java.text.SimpleDateFormat("yyyyMMddHHmmss").format(new java.util.Date());

        try {
            Integer cnt = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM TB_MAT_CUST_DUE WHERE CUST_NO = ?", Integer.class, custNo);

            if (cnt == null || cnt == 0) {
                jdbcTemplate.update(
                        "INSERT INTO TB_MAT_CUST_DUE (CUST_NO, CUST_NM, CUST_ENG_NM, CUST_FS_NM, CUST_LS_NM, BIRTH_DT, CNTRY_CD, "
                      + "HOME_POST, HOME_ADDR, HOME_DTL_ADDR, POST, BASE_ADDR, DTL_ADDR, ENG_ADRS, TEL_NO, FORGEIN_YN, US_LIVE_KND, "
                      + "OTHER_LIVE_YN, NOT_LIVE_YN, DUE_STS, WRITE_DT, MNG_BIGO, RPT_YM, FST_DT, FST_EMPNO) "
                      + "VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
                        custNo, custNm, custEngNm, custFsNm, custLsNm, birthDt, cntryCd,
                        post, baseAddrEnc, dtlAddrEnc, post, baseAddrEnc, dtlAddrEnc, engAdrsEnc, telNoEnc, forgeinYn, usLiveKnd,
                        otherLiveYn, notLiveYn, dueSts, writeDt, mngBigo, "000000", now, "admin");
            } else {
                int acpSeq = 1;
                try {
                    Integer maxSeq = jdbcTemplate.queryForObject(
                            "SELECT IFNULL(MAX(ACP_SEQ),0) FROM TB_MAT_CUST_DUE_LOG WHERE CUST_NO = ? AND RPT_YM = '000000'",
                            Integer.class, custNo);
                    acpSeq = (maxSeq == null ? 0 : maxSeq) + 1;
                } catch (Exception e) {
                    acpSeq = 1;
                }

                jdbcTemplate.update(
                        "INSERT INTO TB_MAT_CUST_DUE_LOG (CUST_NO, RPT_YM, ACP_SEQ, ACP_DT, CUST_NM, BIRTH_DT, POST, BASE_ADDR, DTL_ADDR, "
                      + "TEL_NO, US_LIVE_KND, OTHER_LIVE_YN, NOT_LIVE_YN, CUST_ENG_NM, CUST_FS_NM, CUST_MD_NM, CUST_LS_NM, RES_CNTRY_CD, "
                      + "RES_BASE_ADDR, RES_DTL_ADDR, REPRSNT_NM, REPRSNT_ENG_NM, REPRSNT_FS_NM, REPRSNT_MD_NM, REPRSNT_LS_NM, REG_BIGO, "
                      + "MNG_BIGO, DUE_STS, DUE_MNG_EMP, PROCS_BRCH, FST_SYS, FST_EMPNO, LST_SYS, LST_EMPNO, FST_DT, LST_DT, BATCH_YN) "
                      + "SELECT CUST_NO, RPT_YM, ?, '000000', CUST_NM, BIRTH_DT, POST, BASE_ADDR, DTL_ADDR, "
                      + "TEL_NO, US_LIVE_KND, OTHER_LIVE_YN, NOT_LIVE_YN, CUST_ENG_NM, CUST_FS_NM, CUST_MD_NM, CUST_LS_NM, RES_CNTRY_CD, "
                      + "RES_BASE_ADDR, RES_DTL_ADDR, REPRSNT_NM, REPRSNT_ENG_NM, REPRSNT_FS_NM, REPRSNT_MD_NM, REPRSNT_LS_NM, REG_BIGO, "
                      + "MNG_BIGO, DUE_STS, DUE_MNG_EMP, PROCS_BRCH, FST_SYS, FST_EMPNO, LST_SYS, LST_EMPNO, FST_DT, LST_DT, BATCH_YN "
                      + "FROM TB_MAT_CUST_DUE WHERE CUST_NO = ?",
                        acpSeq, custNo);

                try {
                    jdbcTemplate.update(
                            "INSERT INTO TB_MAT_CNTRY_DUE_LOG (CUST_NO, RPT_YM, ACP_SEQ, RL_SEQ, TAX_CNTRY_CD, TAX_KND, TIN_NO, UNRPT_KND, "
                          + "UNRPT_RSN, ORDER_NUM, RPT_STS, FST_SYS, FST_EMPNO, LST_SYS, LST_EMPNO, FST_DT, LST_DT) "
                          + "SELECT CUST_NO, RPT_YM, ?, RL_SEQ, TAX_CNTRY_CD, TAX_KND, TIN_NO, UNRPT_KND, "
                          + "UNRPT_RSN, ORDER_NUM, RPT_STS, FST_SYS, FST_EMPNO, LST_SYS, LST_EMPNO, FST_DT, LST_DT "
                          + "FROM TB_MAT_CNTRY_DUE WHERE CUST_NO = ?",
                            acpSeq, custNo);
                } catch (Exception e) {
                    // 국가별 이력 실패는 저장에 영향 없음
                }

                jdbcTemplate.update(
                        "UPDATE TB_MAT_CUST_DUE SET CUST_NM=?, CUST_ENG_NM=?, CUST_FS_NM=?, CUST_LS_NM=?, BIRTH_DT=?, CNTRY_CD=?, "
                      + "HOME_POST=?, HOME_ADDR=?, HOME_DTL_ADDR=?, POST=?, BASE_ADDR=?, DTL_ADDR=?, ENG_ADRS=?, TEL_NO=?, FORGEIN_YN=?, "
                      + "US_LIVE_KND=?, OTHER_LIVE_YN=?, NOT_LIVE_YN=?, DUE_STS=?, WRITE_DT=?, MNG_BIGO=?, LST_DT=?, LST_EMPNO=? "
                      + "WHERE CUST_NO = ?",
                        custNm, custEngNm, custFsNm, custLsNm, birthDt, cntryCd,
                        post, baseAddrEnc, dtlAddrEnc, post, baseAddrEnc, dtlAddrEnc, engAdrsEnc, telNoEnc, forgeinYn,
                        usLiveKnd, otherLiveYn, notLiveYn, dueSts, writeDt, mngBigo, now, "admin", custNo);
            }

            result.put("resultCode", "true");
            result.put("resultMsg", (cnt == null || cnt == 0) ? "정상적으로 등록되었습니다." : "정상적으로 수정되었습니다.");
        } catch (Exception e) {
            result.put("resultCode", "false");
            result.put("resultMsg", "저장 중 오류가 발생했습니다: " + e.getMessage());
        }
        return result;
    }

    /** 법인 본인확인서 조회 (React 전용) */
    @RequestMapping(value = "/dueCropLoad.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject dueCropLoad(HttpServletRequest request) throws Exception {
        String custNo = trim(request.getParameter("custNo"));
        String accNo = trim(request.getParameter("accNo"));

        JSONObject result = new JSONObject();
        result.put("success", true);
        result.put("list", new JSONArray());

        if (custNo.isEmpty() && !accNo.isEmpty()) {
            custNo = resolveCustNoByAccount(accNo);
        }
        if (custNo.isEmpty()) {
            result.put("message", "고객번호 또는 계좌번호를 입력하세요.");
            return result;
        }

        List<Map<String, Object>> custRows = jdbcTemplate.queryForList(
                "SELECT CUST_NO, CUST_NM, CUST_KND FROM TB_GD_M_CUST WHERE CUST_NO = ? LIMIT 1", custNo);
        if (custRows.isEmpty()) {
            result.put("message", "존재하지 않는 고객번호입니다. (고객번호: " + custNo + ")");
            return result;
        }
        Map<String, Object> cust = custRows.get(0);
        if (!egovframework.ionsoft.co.kr.core.CustKnd.isCorp(str(cust.get("CUST_KND")))) {
            result.put("message", "법인 고객이 아닙니다. (고객구분: " + str(cust.get("CUST_KND")) + ")");
            return result;
        }

        List<Map<String, Object>> dueRows = jdbcTemplate.queryForList(
                "SELECT CUST_NO, CUST_NM, CUST_ENG_NM, BZR_NO, CPR_NO, CNTRY_CD, BASE_ADDR, DTL_ADDR, POST, TEL_NO, "
              + "DUE_STS, MNG_BIGO, RPT_YM, FATCA_CRP_KND, CRS_CRP_KND, IRS_GIIN_NO, IRS_RGS_YN, FATCA_ACC_HOLD, CRS_ACC_HOLD, "
              + "RES_US_YN, RES_FIN_KND, PSV_UNFIN_YN, ATV_UNFIN_YN, ATV_UNFIN_KND, CO_FIN_YN, INTN_FTC_YN, RPT_UNSUB_YN, RPT_UNSUB_KND, "
              + "FATCA_IRS_UNRPT_YN, FATCA_IRS_UNRPT_CD, CRS_IRS_UNRPT_YN, CRS_IRS_UNRPT_CD, RES_REPRS_RPT_KND, RES_REPRS_RPT_YN, "
              + "RL_RLR_YN, RNM_NO, REG_BIGO, DUE_MNG_EMP, PROCS_BRCH "
              + "FROM TB_MAT_REPRS_DUE WHERE CUST_NO = ? LIMIT 1", custNo);

        Map<String, Object> item = new LinkedHashMap<String, Object>();
        item.put("custNo", custNo);
        item.put("accNo", accNo);
        item.put("custNm", str(cust.get("CUST_NM")));
        item.put("exists", false);

        if (!dueRows.isEmpty()) {
            Map<String, Object> due = dueRows.get(0);
            item.put("exists", true);
            item.put("custNm", str(due.get("CUST_NM")));
            item.put("custEngNm", str(due.get("CUST_ENG_NM")));
            item.put("bzrNo", str(due.get("BZR_NO")));
            item.put("cprNo", str(due.get("CPR_NO")));
            item.put("cntryCd", str(due.get("CNTRY_CD")));
            item.put("baseAddr", decryptSafe(str(due.get("BASE_ADDR"))));
            item.put("dtlAddr", decryptSafe(str(due.get("DTL_ADDR"))));
            item.put("post", str(due.get("POST")));
            item.put("telNo", decryptSafe(str(due.get("TEL_NO"))));
            item.put("dueSts", str(due.get("DUE_STS")));
            item.put("mngBigo", str(due.get("MNG_BIGO")));
            item.put("fatcaCrpKnd", str(due.get("FATCA_CRP_KND")));
            item.put("crsCrpKnd", str(due.get("CRS_CRP_KND")));
            item.put("irsGiinNo", str(due.get("IRS_GIIN_NO")));
            item.put("irsRgsYn", str(due.get("IRS_RGS_YN")));
            item.put("fatcaAccHold", str(due.get("FATCA_ACC_HOLD")));
            item.put("crsAccHold", str(due.get("CRS_ACC_HOLD")));
            item.put("resUsYn", str(due.get("RES_US_YN")));
            item.put("resFinKnd", str(due.get("RES_FIN_KND")));
            item.put("psvUnfinYn", str(due.get("PSV_UNFIN_YN")));
            item.put("atvUnfinYn", str(due.get("ATV_UNFIN_YN")));
            item.put("atvUnfinKnd", str(due.get("ATV_UNFIN_KND")));
            item.put("coFinYn", str(due.get("CO_FIN_YN")));
            item.put("intnFtcYn", str(due.get("INTN_FTC_YN")));
            item.put("rptUnsubYn", str(due.get("RPT_UNSUB_YN")));
            item.put("rptUnsubKnd", str(due.get("RPT_UNSUB_KND")));
            item.put("fatcaIrsUnrptYn", str(due.get("FATCA_IRS_UNRPT_YN")));
            item.put("fatcaIrsUnrptCd", str(due.get("FATCA_IRS_UNRPT_CD")));
            item.put("crsIrsUnrptYn", str(due.get("CRS_IRS_UNRPT_YN")));
            item.put("crsIrsUnrptCd", str(due.get("CRS_IRS_UNRPT_CD")));
            item.put("resReprsRptKnd", str(due.get("RES_REPRS_RPT_KND")));
            item.put("resReprsRptYn", str(due.get("RES_REPRS_RPT_YN")));
            item.put("rlRlrYn", str(due.get("RL_RLR_YN")));
            item.put("rnmNo", str(due.get("RNM_NO")));
            item.put("regBigo", str(due.get("REG_BIGO")));
            item.put("dueMngEmp", str(due.get("DUE_MNG_EMP")));
            item.put("procsBrch", str(due.get("PROCS_BRCH")));
        }

        JSONArray array = new JSONArray();
        array.add(item);
        result.put("list", array);

        JSONArray reps = new JSONArray();
        List<Map<String, Object>> repRows = jdbcTemplate.queryForList(
                "SELECT RL_SEQ, RL_CUST_NM, RL_CUST_ENG_NM, CUST_FS_NM, CUST_LS_NM, RL_BIRTH_DT, BIRTH_CNTRY, "
              + "RL_CNTRY_CD, RL_TIN_NO, BASE_ADDR, DTL_ADDR, CNTRY_CD, DUE_STS "
              + "FROM TB_MAT_REPRS_RL_DUE WHERE CUST_NO = ? ORDER BY RL_SEQ", custNo);
        for (Map<String, Object> row : repRows) {
            Map<String, Object> r = new LinkedHashMap<String, Object>();
            r.put("rlSeq", str(row.get("RL_SEQ")));
            r.put("rlCustNm", str(row.get("RL_CUST_NM")));
            r.put("rlCustEngNm", str(row.get("RL_CUST_ENG_NM")));
            r.put("custFsNm", str(row.get("CUST_FS_NM")));
            r.put("custLsNm", str(row.get("CUST_LS_NM")));
            r.put("rlBirthDt", str(row.get("RL_BIRTH_DT")));
            r.put("birthCntry", str(row.get("BIRTH_CNTRY")));
            r.put("rlCntryCd", str(row.get("RL_CNTRY_CD")));
            r.put("rlTinNo", str(row.get("RL_TIN_NO")));
            r.put("baseAddr", decryptSafe(str(row.get("BASE_ADDR"))));
            r.put("dtlAddr", decryptSafe(str(row.get("DTL_ADDR"))));
            r.put("cntryCd", str(row.get("CNTRY_CD")));
            r.put("dueSts", str(row.get("DUE_STS")));
            reps.add(r);
        }
        result.put("reps", reps);
        return result;
    }
    /** 법인 본인확인서 저장 (신규/수정 + 대표자 목록) */
    @RequestMapping(value = "/dueCropSave.do", method = { RequestMethod.POST })
    public @ResponseBody JSONObject dueCropSave(HttpServletRequest request) throws Exception {
        request.setCharacterEncoding("UTF-8");

        String custNo = trim(request.getParameter("custNo"));
        JSONObject result = new JSONObject();

        if (custNo.isEmpty()) {
            result.put("resultCode", "false");
            result.put("resultMsg", "고객번호가 없습니다.");
            return result;
        }

        String custNm = trim(request.getParameter("custNm"));
        String custEngNm = trim(request.getParameter("custEngNm"));
        String bzrNo = trim(request.getParameter("bzrNo"));
        String cprNo = trim(request.getParameter("cprNo"));
        String cntryCd = trim(request.getParameter("cntryCd"));
        String baseAddr = trim(request.getParameter("baseAddr"));
        String dtlAddr = trim(request.getParameter("dtlAddr"));
        String post = trim(request.getParameter("post"));
        String telNo = trim(request.getParameter("telNo"));
        String dueSts = trim(request.getParameter("dueSts"));
        String mngBigo = trim(request.getParameter("mngBigo"));

        if (custNm.isEmpty()) {
            result.put("resultCode", "false");
            result.put("resultMsg", "법인명을 입력하세요.");
            return result;
        }

        String baseAddrEnc = encryptSafe(baseAddr);
        String dtlAddrEnc = encryptSafe(dtlAddr);
        String telNoEnc = encryptSafe(telNo);
        String now = new java.text.SimpleDateFormat("yyyyMMddHHmmss").format(new java.util.Date());

        try {
            Integer cnt = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM TB_MAT_REPRS_DUE WHERE CUST_NO = ?", Integer.class, custNo);

            Map<String, Object> values = new LinkedHashMap<String, Object>();
            values.put("CUST_NM", custNm);
            values.put("CUST_ENG_NM", custEngNm);
            values.put("BZR_NO", bzrNo);
            values.put("CPR_NO", cprNo);
            values.put("CNTRY_CD", cntryCd);
            values.put("BASE_ADDR", baseAddrEnc);
            values.put("DTL_ADDR", dtlAddrEnc);
            values.put("POST", post);
            values.put("TEL_NO", telNoEnc);
            values.put("DUE_STS", dueSts);
            values.put("MNG_BIGO", mngBigo);
            values.put("FATCA_CRP_KND", trim(request.getParameter("fatcaCrpKnd")));
            values.put("CRS_CRP_KND", trim(request.getParameter("crsCrpKnd")));
            values.put("IRS_GIIN_NO", trim(request.getParameter("irsGiinNo")));
            values.put("IRS_RGS_YN", trim(request.getParameter("irsRgsYn")));
            values.put("FATCA_ACC_HOLD", trim(request.getParameter("fatcaAccHold")));
            values.put("CRS_ACC_HOLD", trim(request.getParameter("crsAccHold")));
            values.put("RES_US_YN", trim(request.getParameter("resUsYn")));
            values.put("RES_FIN_KND", trim(request.getParameter("resFinKnd")));
            values.put("PSV_UNFIN_YN", trim(request.getParameter("psvUnfinYn")));
            values.put("ATV_UNFIN_YN", trim(request.getParameter("atvUnfinYn")));
            values.put("ATV_UNFIN_KND", trim(request.getParameter("atvUnfinKnd")));
            values.put("CO_FIN_YN", trim(request.getParameter("coFinYn")));
            values.put("INTN_FTC_YN", trim(request.getParameter("intnFtcYn")));
            values.put("RPT_UNSUB_YN", trim(request.getParameter("rptUnsubYn")));
            values.put("RPT_UNSUB_KND", trim(request.getParameter("rptUnsubKnd")));
            values.put("FATCA_IRS_UNRPT_YN", trim(request.getParameter("fatcaIrsUnrptYn")));
            values.put("FATCA_IRS_UNRPT_CD", trim(request.getParameter("fatcaIrsUnrptCd")));
            values.put("CRS_IRS_UNRPT_YN", trim(request.getParameter("crsIrsUnrptYn")));
            values.put("CRS_IRS_UNRPT_CD", trim(request.getParameter("crsIrsUnrptCd")));
            values.put("RES_REPRS_RPT_KND", trim(request.getParameter("resReprsRptKnd")));
            values.put("RES_REPRS_RPT_YN", trim(request.getParameter("resReprsRptYn")));
            values.put("RL_RLR_YN", trim(request.getParameter("rlRlrYn")));
            values.put("RNM_NO", trim(request.getParameter("rnmNo")));
            values.put("REG_BIGO", trim(request.getParameter("regBigo")));
            values.put("DUE_MNG_EMP", trim(request.getParameter("dueMngEmp")));
            values.put("PROCS_BRCH", trim(request.getParameter("procsBrch")));

            if (cnt == null || cnt == 0) {
                StringBuilder cols = new StringBuilder("CUST_NO, CUST_KND, RPT_YM, FST_DT, FST_EMPNO");
                StringBuilder marks = new StringBuilder("?, ?, ?, ?, ?");
                List<Object> args = new ArrayList<Object>();
                args.add(custNo);
                args.add("2");
                args.add("000000");
                args.add(now);
                args.add("admin");
                for (Map.Entry<String, Object> e : values.entrySet()) {
                    cols.append(", ").append(e.getKey());
                    marks.append(", ?");
                    args.add(e.getValue());
                }
                jdbcTemplate.update("INSERT INTO TB_MAT_REPRS_DUE (" + cols + ") VALUES (" + marks + ")", args.toArray());
            } else {
                StringBuilder setSql = new StringBuilder();
                List<Object> args = new ArrayList<Object>();
                for (Map.Entry<String, Object> e : values.entrySet()) {
                    if (setSql.length() > 0) {
                        setSql.append(", ");
                    }
                    setSql.append(e.getKey()).append(" = ?");
                    args.add(e.getValue());
                }
                setSql.append(", LST_DT = ?, LST_EMPNO = ?");
                args.add(now);
                args.add("admin");
                args.add(custNo);
                jdbcTemplate.update("UPDATE TB_MAT_REPRS_DUE SET " + setSql + " WHERE CUST_NO = ?", args.toArray());
            }

            int repSize = parseInt(trim(request.getParameter("repSize")), 0);
            jdbcTemplate.update("DELETE FROM TB_MAT_REPRS_RL_DUE WHERE CUST_NO = ?", custNo);
            for (int i = 0; i < repSize; i++) {
                String pre = "rep_" + i + "_";
                jdbcTemplate.update(
                        "INSERT INTO TB_MAT_REPRS_RL_DUE (CUST_NO, RL_SEQ, RL_CUST_NM, RL_CUST_ENG_NM, CUST_FS_NM, CUST_LS_NM, "
                      + "RL_BIRTH_DT, BIRTH_CNTRY, RL_CNTRY_CD, RL_TIN_NO, CUST_KND, BASE_ADDR, DTL_ADDR, CNTRY_CD, RPT_YM, DUE_STS, FST_DT, FST_EMPNO) "
                      + "VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
                        custNo, i + 1,
                        trim(request.getParameter(pre + "rlCustNm")),
                        trim(request.getParameter(pre + "rlCustEngNm")),
                        trim(request.getParameter(pre + "custFsNm")),
                        trim(request.getParameter(pre + "custLsNm")),
                        trim(request.getParameter(pre + "rlBirthDt")),
                        trim(request.getParameter(pre + "birthCntry")),
                        trim(request.getParameter(pre + "rlCntryCd")),
                        trim(request.getParameter(pre + "rlTinNo")),
                        "1",
                        encryptSafe(trim(request.getParameter(pre + "baseAddr"))),
                        encryptSafe(trim(request.getParameter(pre + "dtlAddr"))),
                        trim(request.getParameter(pre + "cntryCd")),
                        "000000", "01", now, "admin");
            }

            result.put("resultCode", "true");
            result.put("resultMsg", (cnt == null || cnt == 0) ? "정상적으로 등록되었습니다." : "정상적으로 수정되었습니다.");
        } catch (Exception e) {
            result.put("resultCode", "false");
            result.put("resultMsg", "저장 중 오류가 발생했습니다: " + e.getMessage());
        }
        return result;
    }
    /** 실사기본 목록 (React 전용) */
    @RequestMapping(value = "/baseList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject baseList(HttpServletRequest request) throws Exception {
        String rptYm = trim(request.getParameter("rptYm"));
        String trtyDscd = trim(request.getParameter("rptTrtyDscd"));

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT RPT_YM, RPT_TRTY_DSCD, RMND_BS_DT, RPT_CPLT_DT, DDLG_ST_DT, DDLG_ND_DT, CRCD, BS_EXRT, "
                 + "RPRT_CLSN_YN, BNDL_DDLG_YN, VER_NO FROM TB_GD_M_DDLG_BS WHERE 1=1 ");
        List<Object> args = new ArrayList<Object>();
        if (!rptYm.isEmpty()) {
            sql.append("AND RPT_YM = ? ");
            args.add(rptYm);
        }
        if (!trtyDscd.isEmpty()) {
            sql.append("AND RPT_TRTY_DSCD = ? ");
            args.add(trtyDscd);
        }
        sql.append("ORDER BY RPT_YM, RPT_TRTY_DSCD");

        List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), args.toArray());
        Map<String, String> trtyNames = codeNames("GD_M_DDLG.RPT_TRTY_DSCD");

        JSONArray array = new JSONArray();
        for (Map<String, Object> row : rows) {
            String ym = str(row.get("RPT_YM"));
            String td = str(row.get("RPT_TRTY_DSCD"));
            Map<String, Object> item = new LinkedHashMap<String, Object>();
            item.put("rpt_ym", ym);
            item.put("rpt_ym_nm", ym.length() >= 6 ? ym.substring(0, 4) + "-" + ym.substring(4, 6) : ym);
            item.put("rpt_trty_dscd", td);
            item.put("rpt_trty_dscd_nm", trtyNames.containsKey(td) ? trtyNames.get(td) : td);
            item.put("rmnd_bs_dt_nm", dateNm(str(row.get("RMND_BS_DT"))));
            item.put("rpt_cplt_dt_nm", dateNm(str(row.get("RPT_CPLT_DT"))));
            item.put("ddlg_st_dt_nm", dateNm(str(row.get("DDLG_ST_DT"))));
            item.put("ddlg_nd_dt_nm", dateNm(str(row.get("DDLG_ND_DT"))));
            item.put("crcd", str(row.get("CRCD")));
            item.put("bs_exrt_nm", str(row.get("BS_EXRT")));
            item.put("rprt_clsn_yn", str(row.get("RPRT_CLSN_YN")));
            item.put("bndl_ddlg_yn", str(row.get("BNDL_DDLG_YN")));
            item.put("ver_no", str(row.get("VER_NO")));
            array.add(item);
        }
        return wrap(array);
    }

    /** yyyyMMdd → yyyy-MM-dd */
    private static String dateNm(String value) {
        if (value == null || value.length() < 8) {
            return value == null ? "" : value;
        }
        return value.substring(0, 4) + "-" + value.substring(4, 6) + "-" + value.substring(6, 8);
    }
    /** 금융상품 관리 목록 (React 전용) */
    @RequestMapping(value = "/prdList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject prdList(HttpServletRequest request) throws Exception {
        String rptYm = trim(request.getParameter("rptYm"));
        String trtyDscd = trim(request.getParameter("rptTrtyDscd"));

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT RPT_YM, RPT_TRTY_DSCD, LGRTP_CD, LGRTP_NM, ACT_DSCD, RPT_YN, GD_NAM "
                 + "FROM TB_GD_MAT_PRD WHERE PRD_DSCD = '01' ");
        List<Object> args = new ArrayList<Object>();
        if (!rptYm.isEmpty()) {
            sql.append("AND RPT_YM = ? ");
            args.add(rptYm);
        }
        if (!trtyDscd.isEmpty()) {
            sql.append("AND RPT_TRTY_DSCD = ? ");
            args.add(trtyDscd);
        }
        sql.append("GROUP BY RPT_YM, RPT_TRTY_DSCD, LGRTP_CD, LGRTP_NM, ACT_DSCD, RPT_YN, GD_NAM "
                 + "ORDER BY RPT_YM, RPT_TRTY_DSCD, LGRTP_CD");

        List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), args.toArray());
        Map<String, String> trtyNames = codeNames("GD_M_DDLG.RPT_TRTY_DSCD");

        JSONArray array = new JSONArray();
        for (Map<String, Object> row : rows) {
            String ym = str(row.get("RPT_YM"));
            String td = str(row.get("RPT_TRTY_DSCD"));
            Map<String, Object> item = new LinkedHashMap<String, Object>();
            item.put("rpt_ym", ym);
            item.put("rpt_ym_nm", ym.length() >= 6 ? ym.substring(0, 4) + "-" + ym.substring(4, 6) : ym);
            item.put("rpt_trty_dscd", td);
            item.put("rpt_trty_dscd_nm", trtyNames.containsKey(td) ? trtyNames.get(td) : td);
            item.put("lgrtp_cd", str(row.get("LGRTP_CD")));
            item.put("lgrtp_nm", str(row.get("LGRTP_NM")));
            item.put("gd_nam", str(row.get("GD_NAM")));
            item.put("act_dscd", str(row.get("ACT_DSCD")));
            item.put("rpt_yn", str(row.get("RPT_YN")));
            array.add(item);
        }
        return wrap(array);
    }
    /** 보고예외 기관관리 목록 (React 전용) */
    @RequestMapping(value = "/xcpList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject xcpList(HttpServletRequest request) throws Exception {
        String rptYm = trim(request.getParameter("rptYm"));
        String trtyDscd = trim(request.getParameter("rptTrtyDscd"));

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT RPT_YM, RPT_TRTY_DSCD, CUST_NO, CUST_NM, CNTRY_CD, FIN_YN, GOV_YN, LST_YN, RPT_YN, "
                 + "RPT_REASON, PRC_BRCH_CD, DDLG_BRCH_CD, DFN_YN FROM TB_GD_M_XCP_CRP WHERE 1=1 ");
        List<Object> args = new ArrayList<Object>();
        if (!rptYm.isEmpty()) {
            sql.append("AND RPT_YM = ? ");
            args.add(rptYm);
        }
        if (!trtyDscd.isEmpty()) {
            sql.append("AND RPT_TRTY_DSCD = ? ");
            args.add(trtyDscd);
        }
        sql.append("ORDER BY RPT_YM, RPT_TRTY_DSCD, CUST_NO");

        List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), args.toArray());
        Map<String, String> trtyNames = codeNames("GD_M_DDLG.RPT_TRTY_DSCD");

        JSONArray array = new JSONArray();
        for (Map<String, Object> row : rows) {
            String ym = str(row.get("RPT_YM"));
            String td = str(row.get("RPT_TRTY_DSCD"));
            Map<String, Object> item = new LinkedHashMap<String, Object>();
            item.put("rpt_ym", ym);
            item.put("rpt_ym_nm", ym.length() >= 6 ? ym.substring(0, 4) + "-" + ym.substring(4, 6) : ym);
            item.put("rpt_trty_dscd", td);
            item.put("rpt_trty_dscd_nm", trtyNames.containsKey(td) ? trtyNames.get(td) : td);
            item.put("cust_no", str(row.get("CUST_NO")));
            item.put("cust_nm", str(row.get("CUST_NM")));
            item.put("cntry_cd", str(row.get("CNTRY_CD")));
            item.put("fin_yn", str(row.get("FIN_YN")));
            item.put("gov_yn", str(row.get("GOV_YN")));
            item.put("lst_yn", str(row.get("LST_YN")));
            item.put("rpt_yn", str(row.get("RPT_YN")));
            item.put("rpt_reason", str(row.get("RPT_REASON")));
            item.put("prc_brch_cd", str(row.get("PRC_BRCH_CD")));
            item.put("ddlg_brch_cd", str(row.get("DDLG_BRCH_CD")));
            item.put("dfn_yn", str(row.get("DFN_YN")));
            array.add(item);
        }
        return wrap(array);
    }
    /** 실사대상관리 > 개인대상자 조회 (React 전용) */
    @RequestMapping(value = "/targetPsnrList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject targetPsnrList(HttpServletRequest request) throws Exception {
        String rptYm = trim(request.getParameter("rptYm"));
        String custNo = trim(request.getParameter("custNo"));
        String custNm = trim(request.getParameter("custNm"));
        String acNo = trim(request.getParameter("acNo"));

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT A.TARGET_SEQ, A.CUST_NO, A.ACNO, A.RPT_YM, A.RPT_TRTY_DSCD, A.CNTRY_CD, A.CUST_KIND, ");
        sql.append("A.NW_PRX_YN, A.RMND_BS_DT, A.DDLG_BRCH_CD, A.CLSN_YN, A.DDLG_CPLT_YN, A.DDLG_CPLT_DT, A.DDLG_RSL_DSCD, ");
        sql.append("A.RPT_OBJ_YN, A.CBC_CNFM_DSCD, A.DCM_CNFM_DSCD, A.CUST_RTL_OPNN_DSCD, A.CNWR_PSN_DSCD, ");
        sql.append("A.DDLG_XCN_RQS_STCD, A.DDLG_XCN_RQS_DT, A.DDLG_XCN_PRCS_DT, A.CRCD, A.INT_ERN_FRCR_AMT, ");
        sql.append("A.DVD_ERN_FRCR_AMT, A.ETC_ERN_FRCR_AMT, A.ASST_SLN_RDP_FRCR_AMT, A.ACT_EVL_FRCR_RMND, A.ACT_AMT_DSCD, ");
        sql.append("A.BAL_AMT, B.CUST_NM, B.MBL_NO, B.EMAIL, B.HOME_POST, B.HOME_ADDR, B.HOME_DTL_ADDR, ");
        sql.append("D.BIRTH_DT, D.RES_CNTRY_CD, D.RES_BASE_ADDR, D.RES_DTL_ADDR, D.TEL_NO ");
        sql.append("FROM TB_GD_M_DDLG A ");
        sql.append("INNER JOIN TB_GD_M_CUST B ON B.CUST_NO = A.CUST_NO ");
        sql.append("LEFT OUTER JOIN TB_MAT_CUST_DUE D ON D.CUST_NO = A.CUST_NO ");
        sql.append("WHERE A.CUST_KIND = '1' ");
        List<Object> args = new ArrayList<Object>();
        if (!rptYm.isEmpty()) {
            sql.append("AND A.RPT_YM = ? ");
            args.add(rptYm);
        }
        if (!custNo.isEmpty()) {
            sql.append("AND A.CUST_NO = ? ");
            args.add(custNo);
        }
        if (!custNm.isEmpty()) {
            sql.append("AND B.CUST_NM LIKE ? ");
            args.add("%" + custNm + "%");
        }
        if (!acNo.isEmpty()) {
            sql.append("AND A.ACNO LIKE ? ");
            args.add("%" + acNo + "%");
        }
        String scope = branchScope(request);
        if (!scope.isEmpty()) {
            sql.append("AND A.DDLG_BRCH_CD = ? ");
            args.add(scope);
        }        sql.append("ORDER BY A.RPT_YM, A.TARGET_SEQ");

        List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), args.toArray());
        Map<String, String> cntryNames = codeNames("700");
        Map<String, String> trtyNames = codeNames("GD_M_DDLG.RPT_TRTY_DSCD");
        Map<String, String> prxNames = codeNames("707");
        Map<String, String> actAmtNames = codeNames("GD_M_DDLG.ACT_AMT_DSCD");
        Map<String, String> cbcNames = codeNames("GD_M_DDLG.CBC_CNFM_DSCD");
        Map<String, String> dcmNames = codeNames("GD_M_DDLG.DCM_CNFM_DSCD");
        Map<String, String> opnnNames = codeNames("GD_M_DDLG.CUST_RTL_OPNN_DSCD");
        Map<String, String> cnwrNames = codeNames("GD_M_DDLG.CNWR_PSN_DSCD");
        Map<String, String> cpltNames = codeNames("GD_M_DDLG.DDLG_CPLT_YN");
        Map<String, String> rslNames = codeNames("GD_M_DDLG.DDLG_RSL_DSCD");
        Map<String, String> xcnNames = codeNames("GD_M_DDLG.DDLG_XCN_RQS_STCD");
        Map<String, String> brchNames = new LinkedHashMap<String, String>();
        try {
            for (Map<String, Object> b : jdbcTemplate.queryForList("SELECT DPT_CD, DPT_NM FROM CZ035C00")) {
                brchNames.put(str(b.get("DPT_CD")), str(b.get("DPT_NM")));
            }
        } catch (Exception e) {
            // 지점 테이블 없으면 코드로 표시
        }

        // 법인 이력/계좌/검색/제외신청 (첫 번째 대상자 기준)
        Map<String, String> rprtStNames = codeNames("RPRT_STCD");
        JSONArray reportList = new JSONArray();
        JSONArray acctList = new JSONArray();
        JSONArray searchList = new JSONArray();
        JSONArray xcnList = new JSONArray();
        if (!rows.isEmpty()) {
            String firstCust = str(rows.get(0).get("CUST_NO"));
            try {
                for (Map<String, Object> r : jdbcTemplate.queryForList(
                        "SELECT S.RPRT_YM, S.RPT_TRTY_DSCD, S.RPRT_STCD, S.MSG_NO, S.MSG_DTTM, S.FST_DT "
                      + "FROM TB_GD_M_RPT_RSL_CUST C INNER JOIN TB_GD_M_RPT_RSL S ON S.MSG_REF_ID = C.MSG_REF_ID "
                      + "WHERE C.CUST_NO = ? ORDER BY S.FST_DT DESC", firstCust)) {
                    Map<String, Object> item = new LinkedHashMap<String, Object>();
                    item.put("rptYm", str(r.get("RPRT_YM")));
                    item.put("trtyNm", trtyNames.containsKey(str(r.get("RPT_TRTY_DSCD"))) ? trtyNames.get(str(r.get("RPT_TRTY_DSCD"))) : str(r.get("RPT_TRTY_DSCD")));
                    item.put("rprtStcd", rprtStNames.containsKey(str(r.get("RPRT_STCD"))) ? rprtStNames.get(str(r.get("RPRT_STCD"))) : str(r.get("RPRT_STCD")));
                    item.put("msgNo", str(r.get("MSG_NO")));
                    item.put("msgDttm", str(r.get("MSG_DTTM")));
                    item.put("fstDt", str(r.get("FST_DT")));
                    reportList.add(item);
                }
            } catch (Exception e) {
                // 보고이력 조회 실패 시 빈 목록
            }
            try {
                for (Map<String, Object> r : jdbcTemplate.queryForList(
                        "SELECT RPT_YM, ACC_NO, RPT_TRTY_DSCD, CNTRY_CD FROM TB_GD_M_RPT_ACNO WHERE CUST_NO = ? ORDER BY RPT_YM DESC", firstCust)) {
                    Map<String, Object> item = new LinkedHashMap<String, Object>();
                    item.put("rptYm", str(r.get("RPT_YM")));
                    item.put("accNo", str(r.get("ACC_NO")));
                    item.put("trtyDscd", str(r.get("RPT_TRTY_DSCD")));
                    item.put("trtyNm", trtyNames.containsKey(str(r.get("RPT_TRTY_DSCD"))) ? trtyNames.get(str(r.get("RPT_TRTY_DSCD"))) : str(r.get("RPT_TRTY_DSCD")));
                    item.put("cntryCd", str(r.get("CNTRY_CD")));
                    acctList.add(item);
                }
            } catch (Exception e) {
                // 계좌정보 조회 실패 시 빈 목록
            }
            try {
                for (Map<String, Object> r : jdbcTemplate.queryForList(
                        "SELECT LOG_SEQ, EMP_NO, MENU_CD, RECORD_CNT, ACCESS_DT, QUERY_PARAM FROM TB_FTCL_CUSTLOG WHERE CUST_NO = ? ORDER BY LOG_SEQ DESC", firstCust)) {
                    Map<String, Object> item = new LinkedHashMap<String, Object>();
                    item.put("logSeq", str(r.get("LOG_SEQ")));
                    item.put("empNo", str(r.get("EMP_NO")));
                    item.put("menuCd", str(r.get("MENU_CD")));
                    item.put("recordCnt", str(r.get("RECORD_CNT")));
                    item.put("accessDt", str(r.get("ACCESS_DT")));
                    item.put("queryParam", str(r.get("QUERY_PARAM")));
                    searchList.add(item);
                }
            } catch (Exception e) {
                // 전산검색이력 조회 실패 시 빈 목록
            }
            try {
                for (Map<String, Object> r : jdbcTemplate.queryForList(
                        "SELECT RPT_YM, DDLG_XCN_RQS_RSN, FST_ID, FST_DT, LT_DT FROM TB_GD_M_XCN_RQS WHERE CUST_NO = ? ORDER BY FST_DT DESC", firstCust)) {
                    Map<String, Object> item = new LinkedHashMap<String, Object>();
                    item.put("rptYm", str(r.get("RPT_YM")));
                    item.put("rsn", str(r.get("DDLG_XCN_RQS_RSN")));
                    item.put("fstId", str(r.get("FST_ID")));
                    item.put("fstDt", str(r.get("FST_DT")));
                    item.put("ltDt", str(r.get("LT_DT")));
                    xcnList.add(item);
                }
            } catch (Exception e) {
                // 실사제외신청이력 조회 실패 시 빈 목록
            }
        }

        JSONArray array = new JSONArray();
        int tno = 1;
        for (Map<String, Object> row : rows) {
            String cd = str(row.get("CNTRY_CD"));
            String td = str(row.get("RPT_TRTY_DSCD"));
            String brch = str(row.get("DDLG_BRCH_CD"));
            Map<String, Object> item = new LinkedHashMap<String, Object>();
            item.put("tno", tno++);
            item.put("target_seq", str(row.get("TARGET_SEQ")));
            item.put("cust_no", str(row.get("CUST_NO")));
            item.put("cust_nm", str(row.get("CUST_NM")));
            item.put("acno", str(row.get("ACNO")));
            item.put("rpt_ym", str(row.get("RPT_YM")));
            item.put("rpt_trty_dscd", td);
            item.put("rpt_trty_dscd_nm", trtyNames.containsKey(td) ? trtyNames.get(td) : td);
            item.put("cntry_cd", cd);
            item.put("cntry_cd_nm", cntryNames.containsKey(cd) ? cntryNames.get(cd) : cd);
            item.put("rmnd_bs_dt_nm", dateNm(str(row.get("RMND_BS_DT"))));
            item.put("ddlg_brch_nm", brchNames.containsKey(brch) ? brchNames.get(brch) : brch);
            item.put("clsn_yn", str(row.get("CLSN_YN")));
            item.put("ddlg_cplt_yn", str(row.get("DDLG_CPLT_YN")));
            item.put("ddlg_cplt_dt_nm", dateNm(str(row.get("DDLG_CPLT_DT"))));
            item.put("ddlg_rsl_dscd", str(row.get("DDLG_RSL_DSCD")));
            item.put("rpt_obj_yn", str(row.get("RPT_OBJ_YN")));
            item.put("cbc_cnfm_dscd", str(row.get("CBC_CNFM_DSCD")));
            String prxVal = str(row.get("NW_PRX_YN"));
            item.put("nw_prx_yn_nm", prxNames.containsKey(prxVal) ? prxNames.get(prxVal) : prxVal);
            item.put("act_amt_dscd_nm", actAmtNames.containsKey(str(row.get("ACT_AMT_DSCD"))) ? actAmtNames.get(str(row.get("ACT_AMT_DSCD"))) : str(row.get("ACT_AMT_DSCD")));
            item.put("cbc_cnfm_dscd_nm", cbcNames.containsKey(str(row.get("CBC_CNFM_DSCD"))) ? cbcNames.get(str(row.get("CBC_CNFM_DSCD"))) : str(row.get("CBC_CNFM_DSCD")));
            item.put("dcm_cnfm_dscd_nm", dcmNames.containsKey(str(row.get("DCM_CNFM_DSCD"))) ? dcmNames.get(str(row.get("DCM_CNFM_DSCD"))) : str(row.get("DCM_CNFM_DSCD")));
            item.put("cust_rtl_opnn_dscd_nm", opnnNames.containsKey(str(row.get("CUST_RTL_OPNN_DSCD"))) ? opnnNames.get(str(row.get("CUST_RTL_OPNN_DSCD"))) : str(row.get("CUST_RTL_OPNN_DSCD")));
            item.put("cnwr_psn_dscd_nm", cnwrNames.containsKey(str(row.get("CNWR_PSN_DSCD"))) ? cnwrNames.get(str(row.get("CNWR_PSN_DSCD"))) : str(row.get("CNWR_PSN_DSCD")));
            item.put("ddlg_cplt_yn_nm", cpltNames.containsKey(str(row.get("DDLG_CPLT_YN"))) ? cpltNames.get(str(row.get("DDLG_CPLT_YN"))) : str(row.get("DDLG_CPLT_YN")));
            item.put("ddlg_rsl_dscd_nm", rslNames.containsKey(str(row.get("DDLG_RSL_DSCD"))) ? rslNames.get(str(row.get("DDLG_RSL_DSCD"))) : str(row.get("DDLG_RSL_DSCD")));
            item.put("xcn_rqs_stcd_nm", xcnNames.containsKey(str(row.get("DDLG_XCN_RQS_STCD"))) ? xcnNames.get(str(row.get("DDLG_XCN_RQS_STCD"))) : str(row.get("DDLG_XCN_RQS_STCD")));
            item.put("dcm_cnfm_dscd", str(row.get("DCM_CNFM_DSCD")));
            item.put("cust_rtl_opnn_dscd", str(row.get("CUST_RTL_OPNN_DSCD")));
            item.put("cnwr_psn_dscd", str(row.get("CNWR_PSN_DSCD")));
            item.put("xcn_rqs_stcd", str(row.get("DDLG_XCN_RQS_STCD")));
            item.put("xcn_rqs_dt_nm", dateNm(str(row.get("DDLG_XCN_RQS_DT"))));
            item.put("xcn_prcs_dt_nm", dateNm(str(row.get("DDLG_XCN_PRCS_DT"))));
            item.put("crcd", str(row.get("CRCD")));
            item.put("int_ern_frcr_amt", str(row.get("INT_ERN_FRCR_AMT")));
            item.put("dvd_ern_frcr_amt", str(row.get("DVD_ERN_FRCR_AMT")));
            item.put("etc_ern_frcr_amt", str(row.get("ETC_ERN_FRCR_AMT")));
            item.put("asst_sln_rdp_frcr_amt", str(row.get("ASST_SLN_RDP_FRCR_AMT")));
            item.put("act_evl_frcr_rmnd", str(row.get("ACT_EVL_FRCR_RMND")));
            item.put("act_amt_dscd", str(row.get("ACT_AMT_DSCD")));
            item.put("bal_amt", str(row.get("BAL_AMT")));
            item.put("mbl_no", str(row.get("MBL_NO")));
            item.put("email", str(row.get("EMAIL")));
            item.put("home_post", str(row.get("HOME_POST")));
            item.put("home_addr", str(row.get("HOME_ADDR")) + " " + str(row.get("HOME_DTL_ADDR")));
            item.put("birth_dt", dateNm(str(row.get("BIRTH_DT"))));
            String resCd = str(row.get("RES_CNTRY_CD"));
            item.put("res_cntry_cd", resCd);
            item.put("res_cntry_cd_nm", cntryNames.containsKey(resCd) ? cntryNames.get(resCd) : resCd);
            item.put("res_addr", str(row.get("RES_BASE_ADDR")) + " " + str(row.get("RES_DTL_ADDR")));
            item.put("tel_no", str(row.get("TEL_NO")));
            array.add(item);
        }
        return wrap(array);
    }
    /** 사용자/관리자 관리 목록 (React 전용, 레거시 /system/listUsr/list_data.do 대체) */
    @RequestMapping(value = "/userList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject userList(HttpServletRequest request) throws Exception {
        String brchCd = trim(request.getParameter("brchCd"));
        String empNo = trim(request.getParameter("empNo"));
        String empNm = trim(request.getParameter("empNm"));
        String empStat = trim(request.getParameter("empStat"));

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT U.EMP_NO, U.EMP_NM, U.BRCH_CD, U.EMP_STAT, U.HDP_NO, U.EMAIL, A.AUTHR_CD ");
        sql.append("FROM TB_COAM_USER U LEFT OUTER JOIN TB_COAM_USERAUTHR A ON A.EMP_NO = U.EMP_NO WHERE 1=1 ");
        List<Object> args = new ArrayList<Object>();
        if (!brchCd.isEmpty()) {
            sql.append("AND U.BRCH_CD = ? ");
            args.add(brchCd);
        }
        if (!empNo.isEmpty()) {
            sql.append("AND U.EMP_NO LIKE ? ");
            args.add("%" + empNo + "%");
        }
        if (!empNm.isEmpty()) {
            sql.append("AND U.EMP_NM LIKE ? ");
            args.add("%" + empNm + "%");
        }
        if (!empStat.isEmpty()) {
            sql.append("AND U.EMP_STAT = ? ");
            args.add(empStat);
        }
        sql.append("ORDER BY U.EMP_NO");

        List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), args.toArray());
        Map<String, String> brchNames = new LinkedHashMap<String, String>();
        try {
            for (Map<String, Object> b : jdbcTemplate.queryForList("SELECT DPT_CD, DPT_NM FROM CZ035C00")) {
                brchNames.put(str(b.get("DPT_CD")), str(b.get("DPT_NM")));
            }
        } catch (Exception e) {
            // 지점 테이블 없으면 코드 표시
        }
        Map<String, String> statNames = codeNames("747");
        Map<String, String> authrNames = codeNames("AUTHR_CD");

        JSONArray array = new JSONArray();
        int no = 1;
        for (Map<String, Object> row : rows) {
            String brch = str(row.get("BRCH_CD"));
            String stat = str(row.get("EMP_STAT"));
            String authr = str(row.get("AUTHR_CD"));
            Map<String, Object> item = new LinkedHashMap<String, Object>();
            item.put("no", no++);
            item.put("emp_no", str(row.get("EMP_NO")));
            item.put("emp_nm", str(row.get("EMP_NM")));
            item.put("brch_cd", brch);
            item.put("brch_nm", brchNames.containsKey(brch) ? brchNames.get(brch) : brch);
            item.put("emp_stat", stat);
            item.put("emp_stat_nm", statNames.containsKey(stat) ? statNames.get(stat) : stat);
            item.put("hdp_no", str(row.get("HDP_NO")));
            item.put("email", str(row.get("EMAIL")));
            item.put("authr_cd", authr);
            item.put("authr_nm", authrNames.containsKey(authr) ? authrNames.get(authr) : authr);
            array.add(item);
        }
        return wrap(array);
    }

    /** 사용자 등록/수정 */
    @RequestMapping(value = "/userSave.do", method = { RequestMethod.POST })
    public @ResponseBody JSONObject userSave(HttpServletRequest request) throws Exception {
        request.setCharacterEncoding("UTF-8");

        String empNo = trim(request.getParameter("empNo"));
        String empNm = trim(request.getParameter("empNm"));
        String loginPwd = trim(request.getParameter("loginPwd"));
        String authrCd = trim(request.getParameter("authrCd"));
        String brchCd = trim(request.getParameter("brchCd"));
        String empStat = trim(request.getParameter("empStat"));
        String hdpNo = trim(request.getParameter("hdpNo"));
        String email = trim(request.getParameter("email"));

        JSONObject result = new JSONObject();
        if (empNo.isEmpty() || empNm.isEmpty()) {
            result.put("resultCode", "false");
            result.put("resultMsg", "사원번호와 사원명을 입력하세요.");
            return result;
        }
        if (empStat.isEmpty()) {
            empStat = "01";
        }

        String now = new java.text.SimpleDateFormat("yyyyMMddHHmmss").format(new java.util.Date());

        try {
            Integer cnt = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM TB_COAM_USER WHERE EMP_NO = ?", Integer.class, empNo);

            if (cnt == null || cnt == 0) {
                if (loginPwd.isEmpty()) {
                    result.put("resultCode", "false");
                    result.put("resultMsg", "패스워드를 입력하세요.");
                    return result;
                }
                jdbcTemplate.update(
                        "INSERT INTO TB_COAM_USER (EMP_NO, EMP_NM, LOGIN_PWD, BRCH_CD, EMP_STAT, HDP_NO, EMAIL, LOGIN_CNT, FAIL_CNT, FST_ID, FST_DT) "
                      + "VALUES (?,?,?,?,?,?,?,0,0,?,?)",
                        empNo, empNm, encryptSafe(loginPwd), brchCd, empStat, hdpNo, email, "admin", now);
            } else {
                if (loginPwd.isEmpty()) {
                    jdbcTemplate.update(
                            "UPDATE TB_COAM_USER SET EMP_NM=?, BRCH_CD=?, EMP_STAT=?, HDP_NO=?, EMAIL=?, LT_ID=?, LT_DT=? WHERE EMP_NO=?",
                            empNm, brchCd, empStat, hdpNo, email, "admin", now, empNo);
                } else {
                    jdbcTemplate.update(
                            "UPDATE TB_COAM_USER SET EMP_NM=?, LOGIN_PWD=?, BRCH_CD=?, EMP_STAT=?, HDP_NO=?, EMAIL=?, LT_ID=?, LT_DT=? WHERE EMP_NO=?",
                            empNm, encryptSafe(loginPwd), brchCd, empStat, hdpNo, email, "admin", now, empNo);
                }
            }

            if (!authrCd.isEmpty()) {
                jdbcTemplate.update("DELETE FROM TB_COAM_USERAUTHR WHERE EMP_NO = ?", empNo);
                jdbcTemplate.update("INSERT INTO TB_COAM_USERAUTHR (EMP_NO, AUTHR_CD) VALUES (?,?)", empNo, authrCd);
            }

            result.put("resultCode", "true");
            result.put("resultMsg", (cnt == null || cnt == 0) ? "정상적으로 등록되었습니다." : "정상적으로 수정되었습니다.");
        } catch (Exception e) {
            result.put("resultCode", "false");
            result.put("resultMsg", "저장 중 오류가 발생했습니다: " + e.getMessage());
        }
        return result;
    }

    /** 사용자 삭제 */
    @RequestMapping(value = "/userDelete.do", method = { RequestMethod.POST })
    public @ResponseBody JSONObject userDelete(HttpServletRequest request) throws Exception {
        request.setCharacterEncoding("UTF-8");
        String empNos = trim(request.getParameter("empNos"));

        JSONObject result = new JSONObject();
        if (empNos.isEmpty()) {
            result.put("resultCode", "false");
            result.put("resultMsg", "대상을 선택하세요.");
            return result;
        }

        int deleted = 0;
        try {
            for (String empNo : empNos.split(",")) {
                String no = empNo.trim();
                if (no.isEmpty()) {
                    continue;
                }
                jdbcTemplate.update("DELETE FROM TB_COAM_USERAUTHR WHERE EMP_NO = ?", no);
                deleted += jdbcTemplate.update("DELETE FROM TB_COAM_USER WHERE EMP_NO = ?", no);
            }
            result.put("resultCode", "true");
            result.put("resultMsg", deleted + "건이 삭제되었습니다.");
        } catch (Exception e) {
            result.put("resultCode", "false");
            result.put("resultMsg", "삭제 중 오류가 발생했습니다: " + e.getMessage());
        }
        return result;
    }
    /** 메뉴 관리 목록 (React 전용, 레거시 /system/listMenu/list_data.do 대체) */
    @RequestMapping(value = "/menuList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject menuList(HttpServletRequest request) throws Exception {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT MENU_CD, MENU_LVL, MENU_NM, MENU_URL, ISUSE FROM TB_COAC_MENU_NEW ORDER BY MENU_NO, MENU_CD");

        JSONArray array = new JSONArray();
        for (Map<String, Object> row : rows) {
            String lvl = str(row.get("MENU_LVL"));
            String nm = str(row.get("MENU_NM"));
            Map<String, Object> item = new LinkedHashMap<String, Object>();
            item.put("menu_cd", str(row.get("MENU_CD")));
            item.put("menu_nm", "1".equals(lvl) ? nm : "");
            item.put("menu_nm2", "2".equals(lvl) ? nm : "");
            item.put("menu_nm3", "3".equals(lvl) ? nm : "");
            item.put("menu_url", str(row.get("MENU_URL")));
            item.put("isuse", str(row.get("ISUSE")));
            array.add(item);
        }
        return wrap(array);
    }

    /** 메뉴 사용여부 저장 (레거시 updateMenu 와 동일) */
    @RequestMapping(value = "/menuSave.do", method = { RequestMethod.POST })
    public @ResponseBody JSONObject menuSave(HttpServletRequest request) throws Exception {
        request.setCharacterEncoding("UTF-8");
        String items = trim(request.getParameter("items"));   // "MENU_01:Y,MENU_01_01:N"

        JSONObject result = new JSONObject();
        if (items.isEmpty()) {
            result.put("resultCode", "false");
            result.put("resultMsg", "변경된 내용이 없습니다.");
            return result;
        }

        String now = new java.text.SimpleDateFormat("yyyyMMddHHmmss").format(new java.util.Date());
        int updated = 0;
        try {
            for (String pair : items.split(",")) {
                String[] kv = pair.split(":");
                if (kv.length != 2) {
                    continue;
                }
                updated += jdbcTemplate.update(
                        "UPDATE TB_COAC_MENU_NEW SET ISUSE = ?, LT_ID = ?, LT_DT = ? WHERE MENU_CD = ?",
                        kv[1].trim(), "admin", now, kv[0].trim());
            }
            result.put("resultCode", "true");
            result.put("resultMsg", updated + "건이 저장되었습니다.");
        } catch (Exception e) {
            result.put("resultCode", "false");
            result.put("resultMsg", "저장 중 오류가 발생했습니다: " + e.getMessage());
        }
        return result;
    }
    /** 국가 조회 (레거시 search_nation_page 대체) */
    @RequestMapping(value = "/cntrySearch.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject cntrySearch(HttpServletRequest request) throws Exception {
        request.setCharacterEncoding("UTF-8");
        String q = trim(request.getParameter("q"));

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT CD, CD_NM FROM CZ016C00 WHERE CLASS_CD = '700' ");
        List<Object> args = new ArrayList<Object>();
        if (!q.isEmpty()) {
            sql.append("AND (CD LIKE ? OR CD_NM LIKE ?) ");
            args.add("%" + q + "%");
            args.add("%" + q + "%");
        }
        sql.append("ORDER BY CD LIMIT 300");

        List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), args.toArray());
        JSONArray array = new JSONArray();
        for (Map<String, Object> row : rows) {
            Map<String, Object> item = new LinkedHashMap<String, Object>();
            item.put("cd", str(row.get("CD")));
            item.put("cd_nm", str(row.get("CD_NM")));
            array.add(item);
        }
        return wrap(array);
    }

    /** 우편번호/도로명 조회 (CZ012C00 기반) */
    @RequestMapping(value = "/zipSearch.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject zipSearch(HttpServletRequest request) throws Exception {
        request.setCharacterEncoding("UTF-8");
        String q = trim(request.getParameter("q"));

        JSONObject result = new JSONObject();
        result.put("success", true);
        result.put("list", new JSONArray());

        if (q.isEmpty()) {
            result.put("message", "우편번호 또는 도로명을 입력하세요.");
            return result;
        }

        // TB_ZIP_CODE (건물 단위 우편번호 원본) 조회
        //  - "신내로 127" / "신내로127" / "신내로 127-3" 처럼 도로명 + 번지로도 검색 가능
        StringBuilder sql = new StringBuilder();
        List<Object> args = new ArrayList<Object>();

        java.util.regex.Matcher m = java.util.regex.Pattern
                .compile("^(.*?)\\s*(\\d{1,4})(?:\\s*-\\s*(\\d{1,4}))?$").matcher(q);
        boolean hasBunji = m.matches() && !m.group(1).trim().isEmpty();

        if (q.matches("[0-9]+")) {
            sql.append("SELECT DISTINCT ZIP, ROAD_NM AS KR_ROAD_NM, ROAD_NM_ENG AS ENG_ROAD_NM, ")
               .append("BLD_NO_MAIN, BLD_NO_SUB, BLD_NM, SIDO, SIGUNGU, EUP_MYEON, BJD_NM, JIBUN_MAIN, JIBUN_SUB, DLV_PLC_NM, SIDO_ENG, SIGUNGU_ENG, EUP_MYEON_ENG FROM TB_ZIP_CODE WHERE ZIP LIKE ? ");
            args.add(q + "%");
            sql.append("ORDER BY ROAD_NM, ZIP LIMIT 200");
        } else if (hasBunji) {
            String road = m.group(1).trim();
            String main = m.group(2);
            String sub = m.group(3);
            sql.append("SELECT DISTINCT ZIP, ROAD_NM AS KR_ROAD_NM, ROAD_NM_ENG AS ENG_ROAD_NM, ")
               .append("BLD_NO_MAIN, BLD_NO_SUB, BLD_NM, SIDO, SIGUNGU, EUP_MYEON, BJD_NM, JIBUN_MAIN, JIBUN_SUB, DLV_PLC_NM, SIDO_ENG, SIGUNGU_ENG, EUP_MYEON_ENG FROM TB_ZIP_CODE ")
               .append("WHERE ROAD_NM LIKE ? AND BLD_NO_MAIN = ? ");
            args.add(road + "%");
            args.add(main);
            if (sub != null) {
                sql.append("AND BLD_NO_SUB = ? ");
                args.add(sub);
            }
            sql.append("ORDER BY ZIP, ROAD_NM LIMIT 200");
        } else {
            sql.append("SELECT DISTINCT ZIP, ROAD_NM AS KR_ROAD_NM, ROAD_NM_ENG AS ENG_ROAD_NM, ")
               .append("BLD_NO_MAIN, BLD_NO_SUB, BLD_NM, SIDO, SIGUNGU, EUP_MYEON, BJD_NM, JIBUN_MAIN, JIBUN_SUB, DLV_PLC_NM, SIDO_ENG, SIGUNGU_ENG, EUP_MYEON_ENG FROM TB_ZIP_CODE ")
               .append("WHERE (ROAD_NM LIKE ? OR ROAD_NM_ENG LIKE ?) ");
            args.add(q + "%");
            args.add(q + "%");
            sql.append("ORDER BY ROAD_NM, ZIP LIMIT 200");
        }

        List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), args.toArray());

        JSONArray array = new JSONArray();
        for (Map<String, Object> row : rows) {
            Map<String, Object> item = new LinkedHashMap<String, Object>();
            item.put("zip", str(row.get("ZIP")));
            item.put("kr_road_nm", str(row.get("KR_ROAD_NM")));
            item.put("eng_road_nm", str(row.get("ENG_ROAD_NM")));
            String bldMain = str(row.get("BLD_NO_MAIN"));
            String bldSub = str(row.get("BLD_NO_SUB"));
            String bldNm = str(row.get("BLD_NM"));
            String sido = str(row.get("SIDO"));
            String sigungu = str(row.get("SIGUNGU"));
            String eupmyeon = str(row.get("EUP_MYEON"));
            String bjdNm = str(row.get("BJD_NM"));
            String jibunMain = str(row.get("JIBUN_MAIN"));
            String jibunSub = str(row.get("JIBUN_SUB"));
            String dlv = str(row.get("DLV_PLC_NM"));

            String bunji = bldMain + ("0".equals(bldSub) || bldSub.isEmpty() ? "" : "-" + bldSub);
            StringBuilder roadAddr = new StringBuilder();
            roadAddr.append(sido).append(' ').append(sigungu).append(' ');
            if (!eupmyeon.isEmpty()) {
                roadAddr.append(eupmyeon).append(' ');
            }
            roadAddr.append(str(row.get("KR_ROAD_NM"))).append(' ').append(bunji);
            StringBuilder tail = new StringBuilder();
            if (!bjdNm.isEmpty()) {
                tail.append(bjdNm);
            }
            if (!bldNm.isEmpty()) {
                tail.append(tail.length() > 0 ? ", " : "").append(bldNm);
            }
            if (tail.length() > 0) {
                roadAddr.append(" (").append(tail).append(")");
            }
            if (!dlv.isEmpty()) {
                roadAddr.append(' ').append(dlv);
            }

            String jibunBunji = jibunMain + ("0".equals(jibunSub) || jibunSub.isEmpty() ? "" : "-" + jibunSub);
            StringBuilder jibunAddr = new StringBuilder();
            jibunAddr.append(sido).append(' ').append(sigungu).append(' ');
            if (!bjdNm.isEmpty()) {
                jibunAddr.append(bjdNm).append(' ');
            }
            jibunAddr.append(jibunBunji);
            if (!bldNm.isEmpty()) {
                jibunAddr.append(" (").append(bldNm).append(')');
            }

            item.put("bld_no_main", bldMain);
            item.put("bld_no_sub", bldSub);
            item.put("bld_nm", bldNm);
            StringBuilder engAddr = new StringBuilder();
            engAddr.append(bunji).append(", ").append(str(row.get("ENG_ROAD_NM")));
            if (!str(row.get("SIGUNGU_ENG")).isEmpty()) {
                engAddr.append(", ").append(str(row.get("SIGUNGU_ENG")));
            }
            if (!str(row.get("SIDO_ENG")).isEmpty()) {
                engAddr.append(", ").append(str(row.get("SIDO_ENG")));
            }
            engAddr.append(", ").append(str(row.get("ZIP"))).append(", Rep. of KOREA");

            item.put("eng_addr", engAddr.toString().replaceAll("\\s+", " ").trim());
            item.put("road_addr", roadAddr.toString().replaceAll("\\s+", " ").trim());
            item.put("jibun_addr", jibunAddr.toString().replaceAll("\\s+", " ").trim());
            array.add(item);
        }
        result.put("list", array);
        if (rows.isEmpty()) {
            result.put("message", "조회 결과가 없습니다.");
        }
        return result;
    }
    /** 실사대상 통합 조회 (개인 + 법인) */
    @RequestMapping(value = "/targetAllList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject targetAllList(HttpServletRequest request) throws Exception {
        String rptYm = trim(request.getParameter("rptYm"));
        String trtyDscd = trim(request.getParameter("rptTrtyDscd"));
        String custKind = trim(request.getParameter("custKind"));
        String custNm = trim(request.getParameter("custNm"));
        String acNo = trim(request.getParameter("acNo"));

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT A.TARGET_SEQ, A.CUST_NO, A.ACNO, A.RPT_YM, A.RPT_TRTY_DSCD, A.CNTRY_CD, A.CUST_KIND, ");
        sql.append("A.RMND_BS_DT, A.DDLG_BRCH_CD, A.DDLG_CPLT_YN, A.RPT_OBJ_YN, A.CRCD, A.ACT_EVL_FRCR_RMND, B.CUST_NM ");
        sql.append("FROM TB_GD_M_DDLG A INNER JOIN TB_GD_M_CUST B ON B.CUST_NO = A.CUST_NO WHERE 1=1 ");
        List<Object> args = new ArrayList<Object>();
        if (!rptYm.isEmpty()) {
            sql.append("AND A.RPT_YM = ? ");
            args.add(rptYm);
        }
        if (!trtyDscd.isEmpty()) {
            sql.append("AND A.RPT_TRTY_DSCD = ? ");
            args.add(trtyDscd);
        }
        if (!custKind.isEmpty()) {
            sql.append("AND A.CUST_KIND = ? ");
            args.add(custKind);
        }
        if (!custNm.isEmpty()) {
            sql.append("AND B.CUST_NM LIKE ? ");
            args.add("%" + custNm + "%");
        }
        if (!acNo.isEmpty()) {
            sql.append("AND A.ACNO LIKE ? ");
            args.add("%" + acNo + "%");
        }
        String scope = branchScope(request);
        if (!scope.isEmpty()) {
            sql.append("AND A.DDLG_BRCH_CD = ? ");
            args.add(scope);
        }        sql.append("ORDER BY A.RPT_YM, A.CUST_KIND, A.TARGET_SEQ");

        List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), args.toArray());
        Map<String, String> cntryNames = codeNames("700");
        Map<String, String> trtyNames = codeNames("GD_M_DDLG.RPT_TRTY_DSCD");
        Map<String, String> brchNames = new LinkedHashMap<String, String>();
        try {
            for (Map<String, Object> b : jdbcTemplate.queryForList("SELECT DPT_CD, DPT_NM FROM CZ035C00")) {
                brchNames.put(str(b.get("DPT_CD")), str(b.get("DPT_NM")));
            }
        } catch (Exception e) {
            // 지점 테이블 없으면 코드 표시
        }

        // 법인 이력/계좌/검색/제외신청 (첫 번째 대상자 기준)
        Map<String, String> rprtStNames = codeNames("RPRT_STCD");
        JSONArray reportList = new JSONArray();
        JSONArray acctList = new JSONArray();
        JSONArray searchList = new JSONArray();
        JSONArray xcnList = new JSONArray();
        if (!rows.isEmpty()) {
            String firstCust = str(rows.get(0).get("CUST_NO"));
            try {
                for (Map<String, Object> r : jdbcTemplate.queryForList(
                        "SELECT S.RPRT_YM, S.RPT_TRTY_DSCD, S.RPRT_STCD, S.MSG_NO, S.MSG_DTTM, S.FST_DT "
                      + "FROM TB_GD_M_RPT_RSL_CUST C INNER JOIN TB_GD_M_RPT_RSL S ON S.MSG_REF_ID = C.MSG_REF_ID "
                      + "WHERE C.CUST_NO = ? ORDER BY S.FST_DT DESC", firstCust)) {
                    Map<String, Object> item = new LinkedHashMap<String, Object>();
                    item.put("rptYm", str(r.get("RPRT_YM")));
                    item.put("trtyNm", trtyNames.containsKey(str(r.get("RPT_TRTY_DSCD"))) ? trtyNames.get(str(r.get("RPT_TRTY_DSCD"))) : str(r.get("RPT_TRTY_DSCD")));
                    item.put("rprtStcd", rprtStNames.containsKey(str(r.get("RPRT_STCD"))) ? rprtStNames.get(str(r.get("RPRT_STCD"))) : str(r.get("RPRT_STCD")));
                    item.put("msgNo", str(r.get("MSG_NO")));
                    item.put("msgDttm", str(r.get("MSG_DTTM")));
                    item.put("fstDt", str(r.get("FST_DT")));
                    reportList.add(item);
                }
            } catch (Exception e) {
                // 보고이력 조회 실패 시 빈 목록
            }
            try {
                for (Map<String, Object> r : jdbcTemplate.queryForList(
                        "SELECT RPT_YM, ACC_NO, RPT_TRTY_DSCD, CNTRY_CD FROM TB_GD_M_RPT_ACNO WHERE CUST_NO = ? ORDER BY RPT_YM DESC", firstCust)) {
                    Map<String, Object> item = new LinkedHashMap<String, Object>();
                    item.put("rptYm", str(r.get("RPT_YM")));
                    item.put("accNo", str(r.get("ACC_NO")));
                    item.put("trtyDscd", str(r.get("RPT_TRTY_DSCD")));
                    item.put("trtyNm", trtyNames.containsKey(str(r.get("RPT_TRTY_DSCD"))) ? trtyNames.get(str(r.get("RPT_TRTY_DSCD"))) : str(r.get("RPT_TRTY_DSCD")));
                    item.put("cntryCd", str(r.get("CNTRY_CD")));
                    acctList.add(item);
                }
            } catch (Exception e) {
                // 계좌정보 조회 실패 시 빈 목록
            }
            try {
                for (Map<String, Object> r : jdbcTemplate.queryForList(
                        "SELECT LOG_SEQ, EMP_NO, MENU_CD, RECORD_CNT, ACCESS_DT, QUERY_PARAM FROM TB_FTCL_CUSTLOG WHERE CUST_NO = ? ORDER BY LOG_SEQ DESC", firstCust)) {
                    Map<String, Object> item = new LinkedHashMap<String, Object>();
                    item.put("logSeq", str(r.get("LOG_SEQ")));
                    item.put("empNo", str(r.get("EMP_NO")));
                    item.put("menuCd", str(r.get("MENU_CD")));
                    item.put("recordCnt", str(r.get("RECORD_CNT")));
                    item.put("accessDt", str(r.get("ACCESS_DT")));
                    item.put("queryParam", str(r.get("QUERY_PARAM")));
                    searchList.add(item);
                }
            } catch (Exception e) {
                // 전산검색이력 조회 실패 시 빈 목록
            }
            try {
                for (Map<String, Object> r : jdbcTemplate.queryForList(
                        "SELECT RPT_YM, DDLG_XCN_RQS_RSN, FST_ID, FST_DT, LT_DT FROM TB_GD_M_XCN_RQS WHERE CUST_NO = ? ORDER BY FST_DT DESC", firstCust)) {
                    Map<String, Object> item = new LinkedHashMap<String, Object>();
                    item.put("rptYm", str(r.get("RPT_YM")));
                    item.put("rsn", str(r.get("DDLG_XCN_RQS_RSN")));
                    item.put("fstId", str(r.get("FST_ID")));
                    item.put("fstDt", str(r.get("FST_DT")));
                    item.put("ltDt", str(r.get("LT_DT")));
                    xcnList.add(item);
                }
            } catch (Exception e) {
                // 실사제외신청이력 조회 실패 시 빈 목록
            }
        }

        JSONArray array = new JSONArray();
        int tno = 1;
        for (Map<String, Object> row : rows) {
            String cd = str(row.get("CNTRY_CD"));
            String td = str(row.get("RPT_TRTY_DSCD"));
            String brch = str(row.get("DDLG_BRCH_CD"));
            String kind = str(row.get("CUST_KIND"));
            Map<String, Object> item = new LinkedHashMap<String, Object>();
            item.put("tno", tno++);
            item.put("target_seq", str(row.get("TARGET_SEQ")));
            item.put("cust_no", str(row.get("CUST_NO")));
            item.put("cust_nm", str(row.get("CUST_NM")));
            item.put("acno", str(row.get("ACNO")));
            item.put("rpt_ym", str(row.get("RPT_YM")));
            item.put("rpt_trty_dscd", td);
            item.put("rpt_trty_dscd_nm", trtyNames.containsKey(td) ? trtyNames.get(td) : td);
            item.put("cntry_cd", cd);
            item.put("cntry_cd_nm", cntryNames.containsKey(cd) ? cntryNames.get(cd) : cd);
            item.put("cust_kind", kind);
            item.put("cust_kind_nm", egovframework.ionsoft.co.kr.core.CustKnd.isPerson(kind) ? "개인" : "법인");
            item.put("rmnd_bs_dt_nm", dateNm(str(row.get("RMND_BS_DT"))));
            item.put("ddlg_brch_nm", brchNames.containsKey(brch) ? brchNames.get(brch) : brch);
            item.put("ddlg_cplt_yn", str(row.get("DDLG_CPLT_YN")));
            item.put("rpt_obj_yn", str(row.get("RPT_OBJ_YN")));
            item.put("crcd", str(row.get("CRCD")));
            item.put("act_eval_amt", str(row.get("ACT_EVL_FRCR_RMND")));
            // FATCA: 미국인 + USD 환산 40만달러 이상, 그 외는 CRS/CRF
            double usdAmt = parseDouble(str(row.get("ACT_EVL_FRCR_RMND")));
            boolean isUs = "US".equals(cd);
            double fatcaThreshold = fatcaThreshold();
            boolean fatcaOk = isUs && usdAmt >= fatcaThreshold;
            String ruleNm;
            if ("01".equals(td)) {
                ruleNm = fatcaOk ? "FATCA 대상" : (isUs ? "FATCA 제외(40만달러 미만)" : "FATCA 제외(미국인 아님)");
            } else {
                ruleNm = "CRS/CRF 대상";
            }
            item.put("rule_nm", ruleNm);
            array.add(item);
        }
        return wrap(array);
    }
    /** 법인 대상자 조회 (React 전용) */
    @RequestMapping(value = "/targetCorpList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject targetCorpList(HttpServletRequest request) throws Exception {
        String rptYm = trim(request.getParameter("rptYm"));
        String custNo = trim(request.getParameter("custNo"));
        String custNm = trim(request.getParameter("custNm"));
        String acNo = trim(request.getParameter("acNo"));

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT A.TARGET_SEQ, A.CUST_NO, A.ACNO, A.RPT_YM, A.RPT_TRTY_DSCD, A.CNTRY_CD, A.CUST_KIND, ");
        sql.append("A.RMND_BS_DT, A.DDLG_BRCH_CD, A.DDLG_CPLT_YN, A.RPT_OBJ_YN, A.CBC_CNFM_DSCD, A.DCM_CNFM_DSCD, ");
        sql.append("A.CUST_RTL_OPNN_DSCD, A.CNWR_PSN_DSCD, A.DDLG_XCN_RQS_STCD, A.DDLG_RSL_DSCD, A.DDLG_CPLT_DT, ");
        sql.append("B.CUST_NM, ");
        sql.append("R.BZR_NO, R.CPR_NO, R.CUST_ENG_NM, R.BASE_ADDR, R.DTL_ADDR, R.TEL_NO, R.POST, ");
        sql.append("(SELECT COUNT(*) FROM TB_MAT_REPRS_RL_DUE L WHERE L.CUST_NO = A.CUST_NO) AS REP_CNT ");
        sql.append("FROM TB_GD_M_DDLG A ");
        sql.append("INNER JOIN TB_GD_M_CUST B ON B.CUST_NO = A.CUST_NO ");
        sql.append("LEFT OUTER JOIN TB_MAT_REPRS_DUE R ON R.CUST_NO = A.CUST_NO ");
        sql.append("WHERE A.CUST_KIND = '2' ");
        List<Object> args = new ArrayList<Object>();
        if (!rptYm.isEmpty()) {
            sql.append("AND A.RPT_YM = ? ");
            args.add(rptYm);
        }
        if (!custNo.isEmpty()) {
            sql.append("AND A.CUST_NO = ? ");
            args.add(custNo);
        }
        if (!custNm.isEmpty()) {
            sql.append("AND B.CUST_NM LIKE ? ");
            args.add("%" + custNm + "%");
        }
        if (!acNo.isEmpty()) {
            sql.append("AND A.ACNO LIKE ? ");
            args.add("%" + acNo + "%");
        }
        String scope = branchScope(request);
        if (!scope.isEmpty()) {
            sql.append("AND A.DDLG_BRCH_CD = ? ");
            args.add(scope);
        }        sql.append("ORDER BY A.RPT_YM, A.TARGET_SEQ");

        List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), args.toArray());
        Map<String, String> cntryNames = codeNames("700");
        Map<String, String> trtyNames = codeNames("GD_M_DDLG.RPT_TRTY_DSCD");
        Map<String, String> cbcNames = codeNames("GD_M_DDLG.CBC_CNFM_DSCD");
        Map<String, String> dcmNames = codeNames("GD_M_DDLG.DCM_CNFM_DSCD");
        Map<String, String> opnnNames = codeNames("GD_M_DDLG.CUST_RTL_OPNN_DSCD");
        Map<String, String> cnwrNames = codeNames("GD_M_DDLG.CNWR_PSN_DSCD");
        Map<String, String> cpltNames = codeNames("GD_M_DDLG.DDLG_CPLT_YN");
        Map<String, String> rslNames = codeNames("GD_M_DDLG.DDLG_RSL_DSCD");
        Map<String, String> xcnNames = codeNames("GD_M_DDLG.DDLG_XCN_RQS_STCD");
        Map<String, String> brchNames = new LinkedHashMap<String, String>();
        try {
            for (Map<String, Object> b : jdbcTemplate.queryForList("SELECT DPT_CD, DPT_NM FROM CZ035C00")) {
                brchNames.put(str(b.get("DPT_CD")), str(b.get("DPT_NM")));
            }
        } catch (Exception e) {
            // 지점 테이블 없으면 코드 표시
        }

        // 법인 이력/계좌/검색/제외신청 (첫 번째 대상자 기준)
        Map<String, String> rprtStNames = codeNames("RPRT_STCD");
        JSONArray reportList = new JSONArray();
        JSONArray acctList = new JSONArray();
        JSONArray searchList = new JSONArray();
        JSONArray xcnList = new JSONArray();
        if (!rows.isEmpty()) {
            String firstCust = str(rows.get(0).get("CUST_NO"));
            try {
                for (Map<String, Object> r : jdbcTemplate.queryForList(
                        "SELECT S.RPRT_YM, S.RPT_TRTY_DSCD, S.RPRT_STCD, S.MSG_NO, S.MSG_DTTM, S.FST_DT "
                      + "FROM TB_GD_M_RPT_RSL_CUST C INNER JOIN TB_GD_M_RPT_RSL S ON S.MSG_REF_ID = C.MSG_REF_ID "
                      + "WHERE C.CUST_NO = ? ORDER BY S.FST_DT DESC", firstCust)) {
                    Map<String, Object> item = new LinkedHashMap<String, Object>();
                    item.put("rptYm", str(r.get("RPRT_YM")));
                    item.put("trtyNm", trtyNames.containsKey(str(r.get("RPT_TRTY_DSCD"))) ? trtyNames.get(str(r.get("RPT_TRTY_DSCD"))) : str(r.get("RPT_TRTY_DSCD")));
                    item.put("rprtStcd", rprtStNames.containsKey(str(r.get("RPRT_STCD"))) ? rprtStNames.get(str(r.get("RPRT_STCD"))) : str(r.get("RPRT_STCD")));
                    item.put("msgNo", str(r.get("MSG_NO")));
                    item.put("msgDttm", str(r.get("MSG_DTTM")));
                    item.put("fstDt", str(r.get("FST_DT")));
                    reportList.add(item);
                }
            } catch (Exception e) {
                // 보고이력 조회 실패 시 빈 목록
            }
            try {
                for (Map<String, Object> r : jdbcTemplate.queryForList(
                        "SELECT RPT_YM, ACC_NO, RPT_TRTY_DSCD, CNTRY_CD FROM TB_GD_M_RPT_ACNO WHERE CUST_NO = ? ORDER BY RPT_YM DESC", firstCust)) {
                    Map<String, Object> item = new LinkedHashMap<String, Object>();
                    item.put("rptYm", str(r.get("RPT_YM")));
                    item.put("accNo", str(r.get("ACC_NO")));
                    item.put("trtyDscd", str(r.get("RPT_TRTY_DSCD")));
                    item.put("trtyNm", trtyNames.containsKey(str(r.get("RPT_TRTY_DSCD"))) ? trtyNames.get(str(r.get("RPT_TRTY_DSCD"))) : str(r.get("RPT_TRTY_DSCD")));
                    item.put("cntryCd", str(r.get("CNTRY_CD")));
                    acctList.add(item);
                }
            } catch (Exception e) {
                // 계좌정보 조회 실패 시 빈 목록
            }
            try {
                for (Map<String, Object> r : jdbcTemplate.queryForList(
                        "SELECT LOG_SEQ, EMP_NO, MENU_CD, RECORD_CNT, ACCESS_DT, QUERY_PARAM FROM TB_FTCL_CUSTLOG WHERE CUST_NO = ? ORDER BY LOG_SEQ DESC", firstCust)) {
                    Map<String, Object> item = new LinkedHashMap<String, Object>();
                    item.put("logSeq", str(r.get("LOG_SEQ")));
                    item.put("empNo", str(r.get("EMP_NO")));
                    item.put("menuCd", str(r.get("MENU_CD")));
                    item.put("recordCnt", str(r.get("RECORD_CNT")));
                    item.put("accessDt", str(r.get("ACCESS_DT")));
                    item.put("queryParam", str(r.get("QUERY_PARAM")));
                    searchList.add(item);
                }
            } catch (Exception e) {
                // 전산검색이력 조회 실패 시 빈 목록
            }
            try {
                for (Map<String, Object> r : jdbcTemplate.queryForList(
                        "SELECT RPT_YM, DDLG_XCN_RQS_RSN, FST_ID, FST_DT, LT_DT FROM TB_GD_M_XCN_RQS WHERE CUST_NO = ? ORDER BY FST_DT DESC", firstCust)) {
                    Map<String, Object> item = new LinkedHashMap<String, Object>();
                    item.put("rptYm", str(r.get("RPT_YM")));
                    item.put("rsn", str(r.get("DDLG_XCN_RQS_RSN")));
                    item.put("fstId", str(r.get("FST_ID")));
                    item.put("fstDt", str(r.get("FST_DT")));
                    item.put("ltDt", str(r.get("LT_DT")));
                    xcnList.add(item);
                }
            } catch (Exception e) {
                // 실사제외신청이력 조회 실패 시 빈 목록
            }
        }

        JSONArray array = new JSONArray();
        int tno = 1;
        for (Map<String, Object> row : rows) {
            String cd = str(row.get("CNTRY_CD"));
            String td = str(row.get("RPT_TRTY_DSCD"));
            String brch = str(row.get("DDLG_BRCH_CD"));
            Map<String, Object> item = new LinkedHashMap<String, Object>();
            item.put("tno", tno++);
            item.put("target_seq", str(row.get("TARGET_SEQ")));
            item.put("cust_no", str(row.get("CUST_NO")));
            item.put("cust_nm", str(row.get("CUST_NM")));
            item.put("cust_eng_nm", str(row.get("CUST_ENG_NM")));
            item.put("acno", str(row.get("ACNO")));
            item.put("rpt_ym", str(row.get("RPT_YM")));
            item.put("rpt_trty_dscd", td);
            item.put("rpt_trty_dscd_nm", trtyNames.containsKey(td) ? trtyNames.get(td) : td);
            item.put("cntry_cd", cd);
            item.put("cntry_cd_nm", cntryNames.containsKey(cd) ? cntryNames.get(cd) : cd);
            item.put("bzr_no", str(row.get("BZR_NO")));
            item.put("cpr_no", str(row.get("CPR_NO")));
            item.put("base_addr", decryptSafe(str(row.get("BASE_ADDR"))));
            item.put("dtl_addr", decryptSafe(str(row.get("DTL_ADDR"))));
            item.put("tel_no", decryptSafe(str(row.get("TEL_NO"))));
            item.put("post", str(row.get("POST")));
            item.put("rep_cnt", str(row.get("REP_CNT")));
            item.put("rmnd_bs_dt_nm", dateNm(str(row.get("RMND_BS_DT"))));
            item.put("ddlg_cplt_dt_nm", dateNm(str(row.get("DDLG_CPLT_DT"))));
            item.put("ddlg_brch_nm", brchNames.containsKey(brch) ? brchNames.get(brch) : brch);
            item.put("ddlg_cplt_yn_nm", cpltNames.containsKey(str(row.get("DDLG_CPLT_YN"))) ? cpltNames.get(str(row.get("DDLG_CPLT_YN"))) : str(row.get("DDLG_CPLT_YN")));
            item.put("rpt_obj_yn", str(row.get("RPT_OBJ_YN")));
            item.put("cbc_cnfm_dscd_nm", cbcNames.containsKey(str(row.get("CBC_CNFM_DSCD"))) ? cbcNames.get(str(row.get("CBC_CNFM_DSCD"))) : str(row.get("CBC_CNFM_DSCD")));
            item.put("dcm_cnfm_dscd_nm", dcmNames.containsKey(str(row.get("DCM_CNFM_DSCD"))) ? dcmNames.get(str(row.get("DCM_CNFM_DSCD"))) : str(row.get("DCM_CNFM_DSCD")));
            item.put("cust_rtl_opnn_dscd_nm", opnnNames.containsKey(str(row.get("CUST_RTL_OPNN_DSCD"))) ? opnnNames.get(str(row.get("CUST_RTL_OPNN_DSCD"))) : str(row.get("CUST_RTL_OPNN_DSCD")));
            item.put("cnwr_psn_dscd_nm", cnwrNames.containsKey(str(row.get("CNWR_PSN_DSCD"))) ? cnwrNames.get(str(row.get("CNWR_PSN_DSCD"))) : str(row.get("CNWR_PSN_DSCD")));
            item.put("xcn_rqs_stcd_nm", xcnNames.containsKey(str(row.get("DDLG_XCN_RQS_STCD"))) ? xcnNames.get(str(row.get("DDLG_XCN_RQS_STCD"))) : str(row.get("DDLG_XCN_RQS_STCD")));
            item.put("ddlg_rsl_dscd_nm", rslNames.containsKey(str(row.get("DDLG_RSL_DSCD"))) ? rslNames.get(str(row.get("DDLG_RSL_DSCD"))) : str(row.get("DDLG_RSL_DSCD")));
            array.add(item);
        }
        JSONObject corpOut = wrap(array);
        corpOut.put("reportList", reportList);
        corpOut.put("acctList", acctList);
        corpOut.put("searchList", searchList);
        corpOut.put("xcnList", xcnList);
        return corpOut;
    }

    /** 실사대상 > 담당자 지정 목록 (React 전용) */
    @RequestMapping(value = "/targetUserList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject targetUserList(HttpServletRequest request) throws Exception {
        request.setCharacterEncoding("UTF-8");
        String rptYm = trim(request.getParameter("rptYm"));
        String trtyDscd = trim(request.getParameter("rptTrtyDscd"));
        String custKind = trim(request.getParameter("custKind"));
        String custNm = trim(request.getParameter("custNm"));
        String custNo = trim(request.getParameter("custNo"));
        String acNo = trim(request.getParameter("acNo"));
        String brchCd = trim(request.getParameter("ddlgBrchCd"));
        String clsnYn = trim(request.getParameter("clsnYn"));
        String cpltYn = trim(request.getParameter("ddlgCpltYn"));
        String cntryCd = trim(request.getParameter("cntryCd"));
        String objDscd = trim(request.getParameter("ddlgObjDscd"));
        String nwPrxYn = trim(request.getParameter("nwPrxYn"));
        String actAmtDscd = trim(request.getParameter("actAmtDscd"));
        String rslDscd = trim(request.getParameter("ddlgRslDscd"));

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT A.CUST_NO, A.ACNO, A.RPT_YM, A.RPT_TRTY_DSCD, A.CNTRY_CD, A.CUST_KIND, A.NW_PRX_YN, ");
        sql.append("A.ACT_AMT_DSCD, A.CLSN_YN, A.DDLG_CPLT_YN, A.RPT_OBJ_YN, A.DDLG_BRCH_CD, A.DDLG_XCN_RQS_STCD, A.BAL_AMT, A.ACT_EVL_FRCR_RMND, A.CRCD, ");
        sql.append("A.DDLG_MG_EMP, U.EMP_NM, B.CUST_NM, B.MBL_NO, B.EMAIL, B.HOME_POST, ");
        sql.append("D.TEL_NO, D.RES_CNTRY_CD ");
        sql.append("FROM TB_GD_M_DDLG A ");
        sql.append("INNER JOIN TB_GD_M_CUST B ON B.CUST_NO = A.CUST_NO ");
        sql.append("LEFT OUTER JOIN TB_MAT_CUST_DUE D ON D.CUST_NO = A.CUST_NO ");
        sql.append("LEFT OUTER JOIN TB_COAM_USER U ON U.EMP_NO = A.DDLG_MG_EMP ");
        sql.append("WHERE 1=1 ");
        List<Object> args = new ArrayList<Object>();
        if (!rptYm.isEmpty()) { sql.append("AND A.RPT_YM = ? "); args.add(rptYm); }
        if (!trtyDscd.isEmpty()) { sql.append("AND A.RPT_TRTY_DSCD = ? "); args.add(trtyDscd); }
        if (!custKind.isEmpty()) { sql.append("AND A.CUST_KIND = ? "); args.add(custKind); }
        if (!custNm.isEmpty()) { sql.append("AND B.CUST_NM LIKE ? "); args.add("%" + custNm + "%"); }
        if (!custNo.isEmpty()) { sql.append("AND A.CUST_NO = ? "); args.add(custNo); }
        if (!acNo.isEmpty()) { sql.append("AND A.ACNO LIKE ? "); args.add("%" + acNo + "%"); }
        if (!brchCd.isEmpty()) { sql.append("AND A.DDLG_BRCH_CD = ? "); args.add(brchCd); }
        if (!clsnYn.isEmpty()) { sql.append("AND A.CLSN_YN = ? "); args.add(clsnYn); }
        if (!cpltYn.isEmpty()) { sql.append("AND A.DDLG_CPLT_YN = ? "); args.add(cpltYn); }
        if (!cntryCd.isEmpty()) { sql.append("AND A.CNTRY_CD = ? "); args.add(cntryCd); }
        if (!objDscd.isEmpty()) { sql.append("AND A.DDLG_OBJ_DSCD = ? "); args.add(objDscd); }
        if (!nwPrxYn.isEmpty()) { sql.append("AND A.NW_PRX_YN = ? "); args.add(nwPrxYn); }
        if (!actAmtDscd.isEmpty()) { sql.append("AND A.ACT_AMT_DSCD = ? "); args.add(actAmtDscd); }
        if (!rslDscd.isEmpty()) { sql.append("AND A.DDLG_RSL_DSCD = ? "); args.add(rslDscd); }
        String scope = branchScope(request);
        if (!scope.isEmpty()) {
            sql.append("AND A.DDLG_BRCH_CD = ? ");
            args.add(scope);
        }        sql.append("ORDER BY A.CUST_KIND, A.CUST_NO");

        List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), args.toArray());
        Map<String, String> cntryNames = codeNames("700");
        Map<String, String> trtyNames = codeNames("GD_M_DDLG.RPT_TRTY_DSCD");
        Map<String, String> prxNames = codeNames("707");
        Map<String, String> amtNames = codeNames("GD_M_DDLG.ACT_AMT_DSCD");
        Map<String, String> xcnNames = codeNames("GD_M_DDLG.DDLG_XCN_RQS_STCD");
        Map<String, String> brchNames = new LinkedHashMap<String, String>();
        try {
            for (Map<String, Object> b : jdbcTemplate.queryForList("SELECT DPT_CD, DPT_NM FROM CZ035C00")) {
                brchNames.put(str(b.get("DPT_CD")), str(b.get("DPT_NM")));
            }
        } catch (Exception e) {
            // 지점 테이블 없으면 코드 표시
        }

        JSONArray array = new JSONArray();
        for (Map<String, Object> row : rows) {
            String cd = str(row.get("CNTRY_CD"));
            String td = str(row.get("RPT_TRTY_DSCD"));
            String brch = str(row.get("DDLG_BRCH_CD"));
            String kind = str(row.get("CUST_KIND"));
            String prx = str(row.get("NW_PRX_YN"));
            String amt = str(row.get("ACT_AMT_DSCD"));
            String xcn = str(row.get("DDLG_XCN_RQS_STCD"));
            Map<String, Object> item = new LinkedHashMap<String, Object>();
            item.put("custNo", str(row.get("CUST_NO")));
            item.put("custNm", str(row.get("CUST_NM")));
            item.put("acNo", str(row.get("ACNO")));
            item.put("trtyNm", trtyNames.containsKey(td) ? trtyNames.get(td) : td);
            item.put("clsnYn", str(row.get("CLSN_YN")));
            item.put("xcnYn", xcnNames.containsKey(xcn) ? xcnNames.get(xcn) : xcn);
            item.put("brchNm", brchNames.containsKey(brch) ? brchNames.get(brch) : brch);
            item.put("brchCd", str(row.get("DDLG_BRCH_CD")));
            item.put("brchNm", brchNames.containsKey(str(row.get("DDLG_BRCH_CD"))) ? brchNames.get(str(row.get("DDLG_BRCH_CD"))) : str(row.get("DDLG_BRCH_CD")));
            item.put("empNo", str(row.get("DDLG_MG_EMP")));
            item.put("empNm", str(row.get("EMP_NM")));
            item.put("cntryNm", cntryNames.containsKey(cd) ? cntryNames.get(cd) : cd);
            item.put("custKindNm", egovframework.ionsoft.co.kr.core.CustKnd.isPerson(kind) ? "개인" : "법인");
            item.put("nwPrxYnNm", prxNames.containsKey(prx) ? prxNames.get(prx) : prx);
            item.put("amtKindNm", amtNames.containsKey(amt) ? amtNames.get(amt) : amt);
            item.put("balAmt", str(row.get("BAL_AMT")));
            item.put("actEvalAmt", str(row.get("ACT_EVL_FRCR_RMND")));
            item.put("crcd", str(row.get("CRCD")));
            item.put("cpltYn", str(row.get("DDLG_CPLT_YN")));
            item.put("mblNo", str(row.get("MBL_NO")));
            item.put("telNo", decryptSafe(str(row.get("TEL_NO"))));
            item.put("post", str(row.get("HOME_POST")));
            item.put("email", str(row.get("EMAIL")));
            array.add(item);
        }
        return wrap(array);
    }
    /** 영업점 직원(담당자 후보) 조회 */
    @RequestMapping(value = "/empList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject empList(HttpServletRequest request) throws Exception {
        String brchCd = trim(request.getParameter("brchCd"));

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT U.EMP_NO, U.EMP_NM, U.BRCH_CD, U.EMP_STAT, A.AUTHR_CD ");
        sql.append("FROM TB_COAM_USER U LEFT OUTER JOIN TB_COAM_USERAUTHR A ON A.EMP_NO = U.EMP_NO ");
        sql.append("WHERE U.EMP_STAT = '01' AND U.BRCH_CD IS NOT NULL AND U.BRCH_CD <> '' ");
        List<Object> args = new ArrayList<Object>();
        if (!brchCd.isEmpty()) {
            sql.append("AND U.BRCH_CD = ? ");
            args.add(brchCd);
        }
        sql.append("ORDER BY U.BRCH_CD, U.EMP_NO");

        List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), args.toArray());
        Map<String, String> brchNames = new LinkedHashMap<String, String>();
        try {
            for (Map<String, Object> b : jdbcTemplate.queryForList("SELECT DPT_CD, DPT_NM FROM CZ035C00")) {
                brchNames.put(str(b.get("DPT_CD")), str(b.get("DPT_NM")));
            }
        } catch (Exception e) {
            // 지점 테이블 없으면 코드 표시
        }

        JSONArray array = new JSONArray();
        for (Map<String, Object> row : rows) {
            String brch = str(row.get("BRCH_CD"));
            Map<String, Object> item = new LinkedHashMap<String, Object>();
            item.put("empNo", str(row.get("EMP_NO")));
            item.put("empNm", str(row.get("EMP_NM")));
            item.put("brchCd", brch);
            item.put("brchNm", brchNames.containsKey(brch) ? brchNames.get(brch) : brch);
            item.put("authrCd", str(row.get("AUTHR_CD")));
            array.add(item);
        }
        return wrap(array);
    }

    /** 담당자 지정 (대상자 일괄 배정) */
    @RequestMapping(value = "/assignTarget.do", method = { RequestMethod.POST })
    public @ResponseBody JSONObject assignTarget(HttpServletRequest request) throws Exception {
        request.setCharacterEncoding("UTF-8");
        String custNos = trim(request.getParameter("custNos"));
        String empNo = trim(request.getParameter("empNo"));

        JSONObject result = new JSONObject();
        if (custNos.isEmpty()) {
            result.put("resultCode", "false");
            result.put("resultMsg", "대상을 선택하세요.");
            return result;
        }
        if (empNo.isEmpty()) {
            result.put("resultCode", "false");
            result.put("resultMsg", "담당자를 선택하세요.");
            return result;
        }

        try {
            // 담당자 해제
            if ("__NONE__".equals(empNo)) {
                int cleared = 0;
                for (String custNo : custNos.split(",")) {
                    String no = custNo.trim();
                    if (no.isEmpty()) {
                        continue;
                    }
                    cleared += jdbcTemplate.update(
                            "UPDATE TB_GD_M_DDLG SET DDLG_MG_EMP = NULL WHERE RPT_YM = '202605' AND CUST_NO = ?", no);
                }
                result.put("resultCode", "true");
                result.put("resultMsg", cleared + "건의 담당자를 해제했습니다.");
                return result;
            }

            // 영업점 직원 여부 확인
            Integer cnt = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM TB_COAM_USER WHERE EMP_NO = ? AND EMP_STAT = '01' AND BRCH_CD IS NOT NULL AND BRCH_CD <> ''",
                    Integer.class, empNo);
            if (cnt == null || cnt == 0) {
                result.put("resultCode", "false");
                result.put("resultMsg", "영업점 직원만 담당자로 지정할 수 있습니다.");
                return result;
            }

            // 담당자 소속 지점
            String empBrch = "";
            try {
                empBrch = str(jdbcTemplate.queryForObject(
                        "SELECT BRCH_CD FROM TB_COAM_USER WHERE EMP_NO = ?", String.class, empNo));
            } catch (Exception e) {
                empBrch = "";
            }

            int updated = 0;
            for (String custNo : custNos.split(",")) {
                String no = custNo.trim();
                if (no.isEmpty()) {
                    continue;
                }
                // 할당지점과 담당자 소속지점 일치 검증
                String targetBrch = "";
                try {
                    targetBrch = str(jdbcTemplate.queryForObject(
                            "SELECT DDLG_BRCH_CD FROM TB_GD_M_DDLG WHERE RPT_YM = '202605' AND CUST_NO = ?", String.class, no));
                } catch (Exception e) {
                    targetBrch = "";
                }
                if (!targetBrch.isEmpty() && !empBrch.isEmpty() && !targetBrch.equals(empBrch)) {
                    result.put("resultCode", "false");
                    result.put("resultMsg", "할당지점(" + targetBrch + ") 소속 직원만 담당자로 지정할 수 있습니다.");
                    return result;
                }
                updated += jdbcTemplate.update(
                        "UPDATE TB_GD_M_DDLG SET DDLG_MG_EMP = ? WHERE RPT_YM = '202605' AND CUST_NO = ?", empNo, no);
            }
            result.put("resultCode", "true");
            result.put("resultMsg", updated + "건이 지정되었습니다.");
        } catch (Exception e) {
            result.put("resultCode", "false");
            result.put("resultMsg", "지정 중 오류가 발생했습니다: " + e.getMessage());
        }
        return result;
    }
    /** 영업점 할당 목록 (React 전용) */
    @RequestMapping(value = "/targetBrchList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject targetBrchList(HttpServletRequest request) throws Exception {
        request.setCharacterEncoding("UTF-8");
        String rptYm = trim(request.getParameter("rptYm"));
        String trtyDscd = trim(request.getParameter("rptTrtyDscd"));
        String cntryCd = trim(request.getParameter("cntryCd"));
        String brchCd = trim(request.getParameter("ddlgBrchCd"));
        String custKind = trim(request.getParameter("custKind"));
        String custNm = trim(request.getParameter("custNm"));
        String custNo = trim(request.getParameter("custNo"));
        String acNo = trim(request.getParameter("acNo"));

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT A.CUST_NO, A.ACNO, A.RPT_YM, A.RPT_TRTY_DSCD, A.CNTRY_CD, A.CUST_KIND, ");
        sql.append("A.DDLG_BRCH_CD, A.PRV_DDLG_BRCH_CD, A.DDLG_BRCH_CHG_YN, A.DDLG_MG_EMP, ");
        sql.append("B.CUST_NM, U.EMP_NM ");
        sql.append("FROM TB_GD_M_DDLG A ");
        sql.append("INNER JOIN TB_GD_M_CUST B ON B.CUST_NO = A.CUST_NO ");
        sql.append("LEFT OUTER JOIN TB_COAM_USER U ON U.EMP_NO = A.DDLG_MG_EMP ");
        sql.append("WHERE 1=1 ");
        List<Object> args = new ArrayList<Object>();
        if (!rptYm.isEmpty()) { sql.append("AND A.RPT_YM = ? "); args.add(rptYm); }
        if (!trtyDscd.isEmpty()) { sql.append("AND A.RPT_TRTY_DSCD = ? "); args.add(trtyDscd); }
        if (!cntryCd.isEmpty()) { sql.append("AND A.CNTRY_CD = ? "); args.add(cntryCd); }
        if (!brchCd.isEmpty()) { sql.append("AND A.DDLG_BRCH_CD = ? "); args.add(brchCd); }
        if (!custKind.isEmpty()) { sql.append("AND A.CUST_KIND = ? "); args.add(custKind); }
        if (!custNm.isEmpty()) { sql.append("AND B.CUST_NM LIKE ? "); args.add("%" + custNm + "%"); }
        if (!custNo.isEmpty()) { sql.append("AND A.CUST_NO = ? "); args.add(custNo); }
        if (!acNo.isEmpty()) { sql.append("AND A.ACNO LIKE ? "); args.add("%" + acNo + "%"); }
        String scope = branchScope(request);
        if (!scope.isEmpty()) {
            sql.append("AND A.DDLG_BRCH_CD = ? ");
            args.add(scope);
        }        sql.append("ORDER BY A.DDLG_BRCH_CD, A.CUST_KIND, A.CUST_NO");

        List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), args.toArray());
        Map<String, String> cntryNames = codeNames("700");
        Map<String, String> trtyNames = codeNames("GD_M_DDLG.RPT_TRTY_DSCD");
        Map<String, String> brchNames = new LinkedHashMap<String, String>();
        try {
            for (Map<String, Object> b : jdbcTemplate.queryForList("SELECT DPT_CD, DPT_NM FROM CZ035C00")) {
                brchNames.put(str(b.get("DPT_CD")), str(b.get("DPT_NM")));
            }
        } catch (Exception e) {
            // 지점 테이블 없으면 코드 표시
        }

        JSONArray array = new JSONArray();
        for (Map<String, Object> row : rows) {
            String cd = str(row.get("CNTRY_CD"));
            String td = str(row.get("RPT_TRTY_DSCD"));
            String brch = str(row.get("DDLG_BRCH_CD"));
            String kind = str(row.get("CUST_KIND"));
            Map<String, Object> item = new LinkedHashMap<String, Object>();
            item.put("custNo", str(row.get("CUST_NO")));
            item.put("custNm", str(row.get("CUST_NM")));
            item.put("acNo", str(row.get("ACNO")));
            item.put("trtyNm", trtyNames.containsKey(td) ? trtyNames.get(td) : td);
            item.put("custKindNm", egovframework.ionsoft.co.kr.core.CustKnd.isPerson(kind) ? "개인" : "법인");
            item.put("cntryCd", cd);
            item.put("cntryNm", cntryNames.containsKey(cd) ? cntryNames.get(cd) : cd);
            item.put("brchCd", brch);
            item.put("brchNm", brchNames.containsKey(brch) ? brchNames.get(brch) : brch);
            item.put("brchCd", str(row.get("DDLG_BRCH_CD")));
            item.put("brchNm", brchNames.containsKey(str(row.get("DDLG_BRCH_CD"))) ? brchNames.get(str(row.get("DDLG_BRCH_CD"))) : str(row.get("DDLG_BRCH_CD")));
            item.put("empNo", str(row.get("DDLG_MG_EMP")));
            item.put("empNm", str(row.get("EMP_NM")));
            item.put("changeYn", str(row.get("DDLG_BRCH_CHG_YN")));
            array.add(item);
        }
        return wrap(array);
    }
    /** 안전한 숫자 변환 */
    private static double parseDouble(String value) {
        try {
            if (value == null || value.trim().isEmpty()) {
                return 0d;
            }
            return Double.parseDouble(value.trim());
        } catch (Exception e) {
            return 0d;
        }
    }
    /** FATCA 보고 기준금액(USD) - 공통코드 FATCA_THR */
    private double fatcaThreshold() {
        try {
            Map<String, String> thr = codeNames("FATCA_THR");
            String v = thr.get("USD");
            if (v != null && !v.trim().isEmpty()) {
                return Double.parseDouble(v.trim());
            }
        } catch (Exception e) {
            // 코드 미등록 시 기본값 사용
        }
        return 400000d;
    }
    /** 영업점 직원이면 소속 지점코드 반환, 그 외(본점/관리자)는 "" */
    private String branchScope(HttpServletRequest request) {
        try {
            UserVO vo = LoginUtil.getAdminSession(request);
            if (vo == null) {
                return "";
            }
            String authr = vo.getAuthrCd();
            if ("STF_BR".equals(authr) || "MNG_BR".equals(authr)) {
                String brch = vo.getBrchCd();
                return brch == null ? "" : brch.trim();
            }
        } catch (Exception e) {
            return "";
        }
        return "";
    }
    /**
     * 계좌번호 → 고객번호 조회
     *  - 계좌마스터(BA002M00) 우선
     *  - 없으면 보고계좌(TB_GD_M_RPT_ACNO) 에서 조회 (하이픈 무시)
     */
    private String resolveCustNoByAccount(String accNo) {
        if (accNo == null) {
            return "";
        }
        String raw = accNo.trim();
        if (raw.isEmpty()) {
            return "";
        }
        String digits = raw.replaceAll("[^0-9]", "");

        try {
            List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                    "SELECT CUST_NO FROM BA002M00 WHERE AC_NO = ? OR REPLACE(AC_NO,'-','') = ? LIMIT 1",
                    raw, digits);
            if (!rows.isEmpty()) {
                return str(rows.get(0).get("CUST_NO"));
            }
        } catch (Exception e) {
            // 계좌마스터 조회 실패 시 다음 단계 진행
        }

        try {
            List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                    "SELECT CUST_NO FROM TB_GD_M_RPT_ACNO WHERE ACC_NO = ? OR REPLACE(ACC_NO,'-','') = ? "
                  + "ORDER BY RPT_YM DESC LIMIT 1", raw, digits);
            if (!rows.isEmpty()) {
                return str(rows.get(0).get("CUST_NO"));
            }
        } catch (Exception e) {
            // 보고계좌 조회 실패 시 빈 값 반환
        }
        return "";
    }
    /** 공통코드 PAGE / PAGE_SIZE 값. 없으면 0 */
    private int readPageSize() {
        try {
            List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                    "SELECT ETC1 FROM TB_COAC_CODE WHERE UPPER_CD = 'PAGE' AND CODE = 'PAGE_SIZE' AND ISUSE = 'Y' LIMIT 1");
            if (rows == null || rows.isEmpty()) {
                return 0;
            }
            Object value = rows.get(0).values().iterator().next();
            return value == null ? 0 : parseInt(String.valueOf(value), 0);
        } catch (Exception e) {
            return 0;
        }
    }

    /**
     * 국세청 보고서 생성 목록 (React 전용).
     * 레거시 /report/make/makeList.do 를 대체한다. 보고년월(rptYm) 기준 집계.
     */
    @RequestMapping(value = "/makeList.do", method = { RequestMethod.GET, RequestMethod.POST })
    public @ResponseBody JSONObject makeList(HttpServletRequest request) throws Exception {
        String rptYm = trim(request.getParameter("rpt_Ym"));
        String trtyDscd = trim(request.getParameter("trty_dscd"));
        String rptTrtyDscd = trim(request.getParameter("s_rpt_trty_dscd"));
        String cntryCd = trim(request.getParameter("s_cntry_cd"));
        String cntryNm = trim(request.getParameter("s_cntry_nm"));

        JSONObject result = new JSONObject();
        result.put("success", true);

        if (rptYm.isEmpty()) {
            result.put("list", new JSONArray());
            return result;
        }

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT B.RPT_YM, B.RPT_TRTY_DSCD, B.CNTRY_CD, ");
        sql.append(" (SELECT COUNT(*) FROM TB_GD_M_RPT_PRV P WHERE P.RPT_YM=B.RPT_YM AND P.RPT_TRTY_DSCD=B.RPT_TRTY_DSCD AND P.CNTRY_CD=B.CNTRY_CD AND IFNULL(P.RPT_XCN_YN,'N')='N') AS PNUM1, ");
        sql.append(" (SELECT COUNT(*) FROM TB_GD_M_RPT_ACNO A, TB_GD_M_RPT_PRV P2 WHERE A.RPT_YM=P2.RPT_YM AND A.RPT_TRTY_DSCD=P2.RPT_TRTY_DSCD AND A.CNTRY_CD=P2.CNTRY_CD AND A.CUST_NO=P2.CUST_NO AND A.RPT_YM=B.RPT_YM AND A.RPT_TRTY_DSCD=B.RPT_TRTY_DSCD AND A.CNTRY_CD=B.CNTRY_CD) AS PNUM2, ");
        sql.append(" (SELECT COUNT(*) FROM TB_GD_M_RPT_CRP C WHERE C.RPT_YM=B.RPT_YM AND C.RPT_TRTY_DSCD=B.RPT_TRTY_DSCD AND C.CNTRY_CD=B.CNTRY_CD AND IFNULL(C.RPT_XCN_YN,'N')='N') AS CNUM1, ");
        sql.append(" (SELECT COUNT(*) FROM TB_GD_M_RPT_ACNO A2, TB_GD_M_RPT_CRP C2 WHERE A2.RPT_YM=C2.RPT_YM AND A2.RPT_TRTY_DSCD=C2.RPT_TRTY_DSCD AND A2.CNTRY_CD=C2.CNTRY_CD AND A2.CUST_NO=C2.CUST_NO AND A2.RPT_YM=B.RPT_YM AND A2.RPT_TRTY_DSCD=B.RPT_TRTY_DSCD AND A2.CNTRY_CD=B.CNTRY_CD) AS CNUM2, ");
        sql.append(" (SELECT IFNULL(MAX(D.RPRT_CLSN_YN),'N') FROM TB_GD_M_DDLG_BS D WHERE D.RPT_YM=B.RPT_YM AND D.RPT_TRTY_DSCD=B.RPT_TRTY_DSCD) AS CLS_YN, ");
        sql.append(" (SELECT COUNT(*) FROM TB_GD_M_RPT_RSL R WHERE R.RPT_YM=B.RPT_YM AND R.RPT_TRTY_DSCD=B.RPT_TRTY_DSCD AND R.CNTRY_CD=B.CNTRY_CD AND R.MSG_NO IS NOT NULL) AS MSG_CNT, ");
        sql.append(" (SELECT COUNT(*) FROM TB_GD_M_RPT_RSL R2 WHERE R2.RPT_YM=B.RPT_YM AND R2.RPT_TRTY_DSCD=B.RPT_TRTY_DSCD AND R2.CNTRY_CD=B.CNTRY_CD AND R2.MSG_PRCS_STCD='2') AS DONE_CNT ");
        sql.append("FROM ( ");
        sql.append("  SELECT RPT_YM, RPT_TRTY_DSCD, CNTRY_CD FROM TB_GD_M_RPT_PRV WHERE RPT_YM = ? ");
        sql.append("  UNION ");
        sql.append("  SELECT RPT_YM, RPT_TRTY_DSCD, CNTRY_CD FROM TB_GD_M_RPT_CRP WHERE RPT_YM = ? ");
        sql.append(") B ");

        List<Object> args = new ArrayList<Object>();
        args.add(rptYm);
        args.add(rptYm);

        StringBuilder where = new StringBuilder(" WHERE 1=1 ");
        if (!rptTrtyDscd.isEmpty()) {
            where.append(" AND B.RPT_TRTY_DSCD = ? ");
            args.add(rptTrtyDscd);
        }
        if (!cntryCd.isEmpty()) {
            where.append(" AND B.CNTRY_CD = ? ");
            args.add(cntryCd);
        }
        if (!cntryNm.isEmpty()) {
            where.append(" AND B.CNTRY_CD IN (SELECT CD FROM CZ016C00 WHERE CLASS_CD='700' AND CD_NM LIKE ?) ");
            args.add("%" + cntryNm + "%");
        }
        sql.append(where);
        sql.append(" ORDER BY B.RPT_TRTY_DSCD, B.CNTRY_CD ");

        List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), args.toArray());

        Map<String, String> cntryNames = codeNames("700");
        Map<String, String> trtyNames = codeNames("GD_M_DDLG.RPT_TRTY_DSCD");

        JSONArray array = new JSONArray();
        int sumP1 = 0, sumP2 = 0, sumC1 = 0, sumC2 = 0;

        for (Map<String, Object> row : rows) {
            String cd = str(row.get("CNTRY_CD"));
            String td = str(row.get("RPT_TRTY_DSCD"));
            int p1 = intVal(row.get("PNUM1"));
            int p2 = intVal(row.get("PNUM2"));
            int c1 = intVal(row.get("CNUM1"));
            int c2 = intVal(row.get("CNUM2"));
            String clsYn = str(row.get("CLS_YN"));
            int msgCnt = intVal(row.get("MSG_CNT"));
            int doneCnt = intVal(row.get("DONE_CNT"));

            sumP1 += p1; sumP2 += p2; sumC1 += c1; sumC2 += c2;

            Map<String, Object> item = new LinkedHashMap<String, Object>();
            item.put("rpt_ym", rptYm);
            item.put("rpt_trty_dscd", td);
            item.put("rpt_trty_dscd_nm", trtyNames.containsKey(td) ? trtyNames.get(td) : td);
            item.put("cntry_cd", cd);
            item.put("cntry_nm", cntryNames.containsKey(cd) ? cntryNames.get(cd) : cd);
            item.put("act", "Y");
            item.put("cls_yn", "Y".equals(clsYn) ? "Y" : "N");
            item.put("rpt_crt_yn", msgCnt > 0 ? "Y" : "N");
            item.put("rpt_yn", doneCnt > 0 ? "Y" : "N");
            item.put("pnum1", p1);
            item.put("pnum2", p2);
            item.put("pnum3", 0);
            item.put("cnum1", c1);
            item.put("cnum2", c2);
            item.put("cnum3", 0);
            item.put("msg_no_yn", msgCnt > 0 ? "Y" : "N");
            item.put("trty_dscd", trtyDscd);
            array.add(item);
        }

        if (!rows.isEmpty()) {
            Map<String, Object> total = new LinkedHashMap<String, Object>();
            total.put("rpt_ym", "");
            total.put("rpt_trty_dscd_nm", "합계");
            total.put("cntry_cd", "-");
            total.put("cntry_nm", "-");
            total.put("act", "-");
            total.put("cls_yn", "-");
            total.put("rpt_crt_yn", "-");
            total.put("rpt_yn", "-");
            total.put("pnum1", sumP1);
            total.put("pnum2", sumP2);
            total.put("pnum3", 0);
            total.put("cnum1", sumC1);
            total.put("cnum2", sumC2);
            total.put("cnum3", 0);
            array.add(total);
        }

        result.put("list", array);
        return result;
    }

    /** 코드명 맵 (CLASS_CD 기준 CD -> CD_NM) */
    private Map<String, String> codeNames(String classCd) {
        Map<String, String> map = new LinkedHashMap<String, String>();
        try {
            List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                    "SELECT CD, CD_NM FROM CZ016C00 WHERE CLASS_CD = ?", classCd);
            for (Map<String, Object> row : rows) {
                map.put(str(row.get("CD")), str(row.get("CD_NM")));
            }
        } catch (Exception e) {
            // 코드 테이블이 없거나 조회 실패 시 코드값 그대로 표시
        }
        return map;
    }

    private static String str(Object value) {
        return value == null ? "" : String.valueOf(value);
    }

    private static int intVal(Object value) {
        try {
            return value == null ? 0 : Integer.parseInt(String.valueOf(value));
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    /**
     * 암호화 저장된 값(OSA_ADR)을 복호화한다.
     * 평문이거나 복호화에 실패하면 원본을 그대로 돌려준다.
     */
    private static String decryptSafe(String value) {
        if (value == null || value.isEmpty()) {
            return "";
        }
        // 암호문 형태(Base64, 4의 배수 길이)일 때만 복호화 — 평문은 그대로 반환
        String v = value.trim();
        if (v.length() % 4 != 0 || !v.matches("^[A-Za-z0-9+/]+={0,2}$")) {
            return value;
        }
        try {
            String decrypted = egovframework.ionsoft.co.kr.cmm.util.EncryptUtil.decryptHmc(value);
            if (decrypted == null || decrypted.trim().isEmpty()) {
                return value;
            }
            return decrypted;
        } catch (Exception e) {
            return value;
        }
    }

    /** [레거시 동일] 값이 있으면 암호화, 없으면 그대로 */
    private static String encryptSafe(String value) {
        if (value == null || value.isEmpty()) {
            return value;
        }
        try {
            return egovframework.ionsoft.co.kr.cmm.util.EncryptUtil.encryptHmc(value);
        } catch (Exception e) {
            return value;
        }
    }
    private static String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private static String value(Map<String, Object> row, String key) {
        Object v = row.get(key);
        return v == null ? "" : String.valueOf(v);
    }

    private static String normalizeDate(String value) {
        return value == null ? "" : value.replace("-", "").trim();
    }

    private static int parseInt(String value, int defaultValue) {
        if (value == null || value.trim().isEmpty()) {
            return defaultValue;
        }
        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    private static JSONObject wrap(JSONArray array) {
        JSONObject result = new JSONObject();
        result.put("success", true);
        result.put("list", array);
        return result;
    }
}
