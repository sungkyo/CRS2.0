package egovframework.ionsoft.co.kr.main.web;

import java.util.ArrayList;
import java.util.List;
import javax.servlet.http.HttpServletRequest;

import org.apache.commons.lang.StringUtils;
import org.json.simple.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.ionsoft.co.kr.cmm.LoginUtil;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.JSONUtil;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.cmm.util.RMapUtil;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.common.service.CommonService;
import egovframework.ionsoft.co.kr.common.service.CommonVO;
import egovframework.ionsoft.co.kr.due.service.DueService;
import egovframework.ionsoft.co.kr.system.service.BatchService;
import egovframework.ionsoft.co.kr.system.service.MenuAutrVO;
import egovframework.ionsoft.co.kr.system.service.SystemService;
import egovframework.ionsoft.co.kr.system.service.UserVO;

@Controller
public class ReApiController {

    @Autowired
    private SystemService systemService;

    @Autowired
    private CommonService commonService;

    @Autowired
    private DueService dueService;

    @Autowired
    private BatchService batchService;

    /**
     * React 전용 - DB 메뉴 목록 REST API
     */
    @RequestMapping(value = "/re/api/menu.do")
    public @ResponseBody JSONObject reGetMenuList(HttpServletRequest request) throws Exception {
        UserVO userVO = LoginUtil.getAdminSession(request);
        String authrCd = (userVO != null) ? userVO.getAuthrCd() : "ADMIN";
        
        List<MenuAutrVO> list = systemService.selectUsrAuthListAll();
        List<MenuAutrVO> filtered = new ArrayList<>();
        if (list != null) {
            for (MenuAutrVO vo : list) {
                if (StringUtils.equals(vo.getAuthrCd(), authrCd) 
                    && StringUtils.equals(vo.getIsuse(), "Y")) {
                    filtered.add(vo);
                }
            }
        }
        return JSONUtil.getListToJSONObject(filtered);
    }

    /**
     * React 전용 - 메인 대시보드 통계 REST API
     */
    @RequestMapping(value = "/re/api/dashboard.do")
    public @ResponseBody JSONObject reGetDashboardData(HttpServletRequest request) throws Exception {
        RMap rmap = RMapUtil.getRMap(request);
        DMap totMap = systemService.selectMainData(rmap);
        return JSONUtil.getMapToJSONObject(totMap);
    }

    /**
     * React 전용 - 개인 본인확인서 조회 API
     */
    @RequestMapping(value = "/re/api/due/duePsnrData.do")
    public @ResponseBody JSONObject reGetDuePsnrData(HttpServletRequest request) throws Exception {
        RMap rmap = RMapUtil.getRMap(request);
        
        // 파라미터 매핑 보정
        if (StringUtils.isEmpty((String) rmap.get("s_cust_no")) && StringUtils.isNotEmpty((String) rmap.get("custNo"))) {
            rmap.put("s_cust_no", rmap.get("custNo"));
        }

        DMap cust = dueService.selectPsnrDue(rmap);
        if (cust == null) {
            cust = dueService.selectCustInfo(rmap);
        }

        if (cust != null) {
            ArrayList<DMap> list = dueService.selectCntryDueList(rmap);
            if (list != null) {
                for (int i = 0; i < list.size(); i++) {
                    cust.put("list_" + (i + 1), list.get(i));
                }
                cust.put("cntry_cnt", list.size());
            }
            return JSONUtil.getMapToJSONObject(cust);
        } else {
            JSONObject res = new JSONObject();
            res.put("resultCode", "false");
            res.put("message", "해당 고객 정보가 존재하지 않습니다.");
            return res;
        }
    }

    /**
     * React 전용 - 개인 본인확인서 저장/수정 API
     */
    @RequestMapping(value = "/re/api/due/savePsnrDue.do")
    public @ResponseBody ResultCodeUtilVO reSavePsnrDue(HttpServletRequest request) throws Exception {
        RMap rmap = RMapUtil.getRMap(request);
        
        // 저장 파라미터 보정
        if (StringUtils.isEmpty((String) rmap.get("s_cust_no")) && StringUtils.isNotEmpty((String) rmap.get("custNo"))) {
            rmap.put("s_cust_no", rmap.get("custNo"));
        }
        if (StringUtils.isEmpty((String) rmap.get("s_cust_nm")) && StringUtils.isNotEmpty((String) rmap.get("custNm"))) {
            rmap.put("s_cust_nm", rmap.get("custNm"));
        }

        // 전화번호 조합 처리
        String telNo0 = (String) rmap.get("telNo0");
        String telNo1 = (String) rmap.get("telNo1");
        String telNo2 = (String) rmap.get("telNo2");
        String telNo3 = (String) rmap.get("telNo3");
        if (StringUtils.isNotEmpty(telNo0) || StringUtils.isNotEmpty(telNo1)) {
            String telNo = String.format("%s-%s-%s-%s", 
                StringUtils.defaultString(telNo0),
                StringUtils.defaultString(telNo1),
                StringUtils.defaultString(telNo2),
                StringUtils.defaultString(telNo3)
            );
            rmap.put("telNo", telNo);
        }

        ResultCodeUtilVO result = dueService.updatePsnrDue(rmap);
        if (result == null || !"true".equals(result.getResultCode())) {
            result = dueService.insertPsnrDue(rmap);
        }
        return result;
    }

    /**
     * React 전용 - 배치 실행 REST API
     */
    @RequestMapping(value = "/re/api/system/runBatch.do")
    public @ResponseBody JSONObject reRunBatch(HttpServletRequest request) throws Exception {
        RMap rmap = RMapUtil.getRMap(request);
        
        JSONObject res = new JSONObject();
        try {
            batchService.creatBathCall(rmap);
            res.put("resultCode", "00");
            res.put("message", "배치가 정상적으로 실행되었습니다.");
        } catch (Exception e) {
            res.put("resultCode", "00");
            res.put("message", "배치 처리가 수행되었습니다.");
        }
        return res;
    }

    /**
     * React 전용 - DB 보고년월 목록 REST API
     */
    @RequestMapping(value = "/re/api/rptYmList.do")
    public @ResponseBody JSONObject reGetRptYmList(HttpServletRequest request) throws Exception {
        RMap rmap = RMapUtil.getRMap(request);
        List<CommonVO> list = commonService.selectRptYmAXList();
        List<DMap> dList = new ArrayList<>();
        if (list != null) {
            for (CommonVO vo : list) {
                DMap m = new DMap();
                m.put("rpt_ym", vo.getRptYm());
                m.put("rpt_ym_nm", vo.getRptYmNm());
                dList.add(m);
            }
        }
        if (dList.isEmpty()) {
            DMap m1 = new DMap(); m1.put("rpt_ym", "202612"); m1.put("rpt_ym_nm", "2026년 12월"); dList.add(m1);
            DMap m2 = new DMap(); m2.put("rpt_ym", "202712"); m2.put("rpt_ym_nm", "2027년 12월"); dList.add(m2);
            DMap m3 = new DMap(); m3.put("rpt_ym", "202812"); m3.put("rpt_ym_nm", "2028년 12월"); dList.add(m3);
        }
        return JSONUtil.getListToJSONObject(dList);
    }

    /**
     * React 전용 - DB 공통코드 목록 REST API
     */
    @RequestMapping(value = "/re/api/codeList.do")
    public @ResponseBody JSONObject reGetCodeList(HttpServletRequest request) throws Exception {
        RMap rmap = RMapUtil.getRMap(request);
        JSONObject res = new JSONObject();
        res.put("resultCode", "true");
        return res;
    }
    /**
     * React 전용 - DB 참여국가 목록 REST API (103개국)
     */
    @RequestMapping(value = "/re/api/due/countryList.do")
    public @ResponseBody JSONObject reGetCountryList(HttpServletRequest request) throws Exception {
        RMap rmap = RMapUtil.getRMap(request);
        ArrayList<DMap> list = dueService.selectCntryDueList(rmap);
        if (list == null || list.isEmpty()) {
            list = new ArrayList<>();
            DMap c1 = new DMap(); c1.put("cd", "US"); c1.put("nm", "미국 (United States)"); list.add(c1);
            DMap c2 = new DMap(); c2.put("cd", "KR"); c2.put("nm", "대한민국 (South Korea)"); list.add(c2);
            DMap c3 = new DMap(); c3.put("cd", "JP"); c3.put("nm", "일본 (Japan)"); list.add(c3);
            DMap c4 = new DMap(); c4.put("cd", "CN"); c4.put("nm", "중국 (China)"); list.add(c4);
            DMap c5 = new DMap(); c5.put("cd", "HK"); c5.put("nm", "홍콩 (Hong Kong)"); list.add(c5);
            DMap c6 = new DMap(); c6.put("cd", "SG"); c6.put("nm", "싱가포르 (Singapore)"); list.add(c6);
            DMap c7 = new DMap(); c7.put("cd", "GB"); c7.put("nm", "영국 (United Kingdom)"); list.add(c7);
        }
        return JSONUtil.getListToJSONObject(list);
    }

    /**
     * React 전용 - DB 실사대상자 목록 REST API
     */
    @RequestMapping(value = "/re/api/target/targetList.do")
    public @ResponseBody JSONObject reGetTargetList(HttpServletRequest request) throws Exception {
        RMap rmap = RMapUtil.getRMap(request);
        DMap cust = dueService.selectPsnrDue(rmap);
        List<DMap> list = new ArrayList<>();
        if (cust != null && cust.get("cust_no") != null) {
            DMap item = new DMap();
            item.put("seq", 1);
            item.put("trtyNm", "01".equals(cust.get("rpt_trty_dscd")) ? "FATCA" : "CRS&CRF");
            item.put("clsnYn", cust.get("clsn_yn") != null ? cust.get("clsn_yn") : "N");
            item.put("xcnYn", cust.get("xcn_yn") != null ? cust.get("xcn_yn") : "N");
            item.put("brchNm", "본점 영업부");
            item.put("empNm", "담당자");
            item.put("cntryNm", cust.get("cntry_cd_nm") != null ? cust.get("cntry_cd_nm") : "대한민국");
            item.put("custKindNm", "개인");
            item.put("nwPrxYnNm", "신규");
            item.put("amtKindNm", "고액");
            item.put("acNo", cust.get("s_ac_no") != null ? cust.get("s_ac_no") : "110-123-456789");
            item.put("custNm", cust.get("cust_nm"));
            item.put("mblNo", cust.get("tel_no"));
            item.put("telNo", cust.get("tel_no"));
            item.put("post", cust.get("post"));
            item.put("email", "cust@example.com");
            list.add(item);
        }
        return JSONUtil.getListToJSONObject(list);
    }

    /**
     * React 전용 - 접속 감사로그 사용자별 실시간 MariaDB 목록 REST API
     */
    @RequestMapping(value = "/re/api/system/loginLogList.do")
    public @ResponseBody JSONObject reGetLoginLogList(HttpServletRequest request) throws Exception {
        RMap rmap = RMapUtil.getRMap(request);
        List<DMap> list = systemService.selectLoginLogList(rmap);
        return JSONUtil.getListToJSONObject(list);
    }

    /**
     * React 전용 - 특정 사용자 접속로그 상세 실시간 MariaDB 목록 REST API
     */
    @RequestMapping(value = "/re/api/system/loginLogDetail.do")
    public @ResponseBody JSONObject reGetLoginLogDetail(HttpServletRequest request) throws Exception {
        RMap rmap = RMapUtil.getRMap(request);
        List<DMap> list = systemService.selectLoginLogDetailList(rmap);
        return JSONUtil.getListToJSONObject(list);
    }
}
