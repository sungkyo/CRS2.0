package egovframework.ionsoft.co.kr.common.web;

import java.util.ArrayList;
import java.util.Enumeration;
import java.util.List;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.apache.log4j.Logger;
import org.json.simple.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.LoginUtil;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.ConvertEngUtill;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.EncryptUtil;
import egovframework.ionsoft.co.kr.cmm.util.JSONUtil;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.cmm.util.RMapUtil;
import egovframework.ionsoft.co.kr.common.service.CommonService;
import egovframework.ionsoft.co.kr.common.service.CommonVO;
import egovframework.ionsoft.co.kr.core.EgovNumberUtil;
import egovframework.ionsoft.co.kr.core.EgovProperties;
import egovframework.ionsoft.co.kr.core.Pagination;
import egovframework.ionsoft.co.kr.system.service.UserVO;

/**
* 프로젝트명 : hmc_crs
* 패키지명 : egovframework.ionsoft.co.kr.common.web
* 파일명 : CommonController.java
* 작성날짜 : 2016. 5. 30.
* 처리업무 : 공통컨트롤러 Common Controller
* 수정내용 :
 
* Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.    
*/
@Controller
@RequestMapping("/mng/common/")
public class CommonController {
	
	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());

	@Autowired
	private CommonService commonService;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;

	/**
	 * 공통코드
	 */
	@RequestMapping(value="commonCodeList.do")
	public String commonCodeList(@RequestParam(required=false)String codeVal,ModelMap model) throws Exception {
		return "common/common_code_list";
	}
	
	/**
	 * 공통코드
	 */
	@RequestMapping(value="commonCodeListData.do")
	public @ResponseBody JSONObject commonCodeListData(@ModelAttribute("CommonVO") CommonVO vo,ModelMap model) throws Exception {
		return JSONUtil.getListToJSONObject(commonService.selectComCodeList(vo)); 
	}
	
	/**
	 * 공통코드
	 */
	
	@RequestMapping(value="commonCode_list.do")
	public @ResponseBody JSONObject selectDms0500mList(@ModelAttribute("CommonVO") CommonVO vo, ModelMap model) throws Exception {
		String pVal = vo.getpVal();
		List<CommonVO> list = null;
		if(pVal.equals("auth")){
			list = commonService.selectAuthAXList(); 		//권한목록
		}else if(pVal.equals("brch")){
			list = commonService.selectBrchAXList(); 		//지점목록
		}
		return JSONUtil.getListToJSONObject(list); 
	}
	

	
	/**
	 * 국가코드 검색 팝업
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="search_nation_page.do")
	public String searchNationPage(@ModelAttribute("CommonVO") CommonVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		return "common/search_nation";
	}
	
	/**
	 * 국가코드 검색
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="search_nation_data.do")
	public @ResponseBody JSONObject searchNationData(@ModelAttribute("CommonVO") CommonVO vo, Pagination pagination, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {		
		int scale = EgovNumberUtil.getInt(EgovProperties.getPathProperty("page.10.scale"));
		vo.setScale(scale);
		
		List<CommonVO> list = commonService.selectNationList(vo);		
		return JSONUtil.toPagingObject(list);
	}
	

	
	/**
	 * 실사대상 고객 팝업
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="search_cust_page.do")
	public String searchTargetCustPage(ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);

		//Param전달
		model.addAttribute("rmap", rmap);
		return "common/search_target_cust";
	}

	
	/**
	 * 고객조회
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="searchCustlistData.do")
	@ResponseBody  
	public JSONObject searchCustlistData(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//데이타 조회
		ArrayList<DMap> list = commonService.selectCustList(rmap);
		
		//Paging Json형태로 반환
		return JSONUtil.toPagingObject(list);
	}
	
	/**
	 * 동명이인 조회
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="searchNm.do")
	@ResponseBody  
	public int searchNm(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//데이타 조회
		int result = commonService.searchNm(rmap);
		
		return result;
	}
	
	/**
	 * 직원 팝업
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="search_emp_page.do")
	public String searchTargetEmpPage(ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//Param전달
		model.addAttribute("rmap", rmap);
		return "common/search_target_emp";
	}
	
	
	/**
	 * 직원조회
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="searchEmplistData.do")
	@ResponseBody  
	public JSONObject searchEmplistData(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//데이타 조회
		ArrayList<DMap> list = commonService.selectEmpList(rmap);
		
		//Paging Json형태로 반환
		return JSONUtil.toPagingObject(list);
	}

	
	/**
	 * 국가번호 검색 팝업
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="search_nationnum_page.do")
	public String searchNationNumPage(@ModelAttribute("CommonVO") CommonVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		return "common/search_nationnum";
	}
	
	/**
	 * 국가번호 검색
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="search_nationnum_data.do")
	public @ResponseBody JSONObject searchNationNumData(@ModelAttribute("CommonVO") CommonVO vo, Pagination pagination, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {		
		int scale = EgovNumberUtil.getInt(EgovProperties.getPathProperty("page.10.scale"));
		vo.setScale(scale);
		
		List<CommonVO> list = commonService.selectNationNumList(vo);		
		return JSONUtil.toPagingObject(list);
	}

	
	/**
	 * 우편번호 검색 팝업
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="search_post_page.do")
	public String searchPostPage(@ModelAttribute("CommonVO") CommonVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		return "common/search_post";
	}

	/**
	 * 우편번호 시도 검색
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="search_post_sido_data.do")
	public @ResponseBody JSONObject searchPostSidoData(@ModelAttribute("CommonVO") CommonVO vo, Pagination pagination, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {		
		
		return commonService.searchPostSidoData(vo);
	}
	
	
	/**
	 * 우편번호 시도 검색
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="search_post_data.do")
	public @ResponseBody JSONObject searchPostData(@ModelAttribute("CommonVO") CommonVO vo, Pagination pagination, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {		
		
		return commonService.searchPostData(vo);
	}
	
	/**
	 * 한글을 영어로 변환
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="convert_hangultoeng.do")
	public @ResponseBody JSONObject convertEnglish(Pagination pagination, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {		
		
		JSONObject resultJson = new JSONObject();
		Enumeration<String> names = request.getParameterNames();
		if(names != null){
			String key = "";
			String[] values = null;
			while(names.hasMoreElements()){
				key = names.nextElement();
				if(key != null && key.indexOf("_eng_") == 0){
					values = request.getParameterValues(key);
					System.out.println("values[0]="+values);
					if(values.length == 1){
						resultJson.put(key, ConvertEngUtill.toEng(values[0]));
					}
				}
			}
		}
		return resultJson;
	}
    
    /**
     * SMS 발송대상자 팝업
     * @param 
     * @param model
     * @return
     * @throws Exception
     */
    @RequestMapping(value="comm_sms.do")
    public String smsSendPage(@ModelAttribute("CommonVO") CommonVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
        /**Request 파라미터 맵 생성*/
        RMap rmap = RMapUtil.getRMap(request);
        

        //Param전달
        model.addAttribute("rmap", rmap);
        return "common/comm_sms";
    }
    
    /**
     * SMS or EMAL 발송대상자 리스트
     */
    @RequestMapping(value="comm_sm_data.do")
    public @ResponseBody JSONObject smSendListData(@ModelAttribute("CommonVO") CommonVO vo,ModelMap model) throws Exception {
        return JSONUtil.getListToJSONObject(commonService.selectSMSendList(vo)); 
    }
    
    /** 
     * SMS 발송 및 로그 저장
     * @param 
     * @param model
     * @return
     * @throws Exception
     */
    @RequestMapping(value="comm_sms_send.do")
    public @ResponseBody ResultCodeUtilVO smsSend(@ModelAttribute("CommonVO") CommonVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
        
        ResultCodeUtilVO entity = new ResultCodeUtilVO();
        
        try{
            /**Request 파라미터 맵 생성*/
            RMap rmap = RMapUtil.getRMap(request);
            
            vo.setFstEmpno(rmap.getString("in_all_empno"));
            vo.setMgEmpNm(rmap.getString("in_all_empnm"));
            entity = commonService.smsSend(vo);
            
        }catch(Exception e){
            entity.setResultMsg(egovMessageSource.getMessage("fail.common.msg"));
            e.printStackTrace();
        }       

        return entity;  
    }
    
    /**
     * Email 발송대상자 팝업
     * @param vo
     * @param model
     * @return
     * @throws Exception
     */
    @RequestMapping(value="comm_email.do")
    public String emailSendPage(@ModelAttribute("CommonVO") CommonVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
        /**Request 파라미터 맵 생성*/
        RMap rmap = RMapUtil.getRMap(request);
        

        //Param전달
        model.addAttribute("rmap", rmap);
        return "common/comm_email";
    }
    
    /** 
     * EMAIL 발송
     * @param 
     * @param model
     * @return
     * @throws Exception
     */
    @RequestMapping(value="comm_mail_send.do")
    public @ResponseBody ResultCodeUtilVO emailSend(@ModelAttribute("CommonVO") CommonVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
        
        ResultCodeUtilVO entity = new ResultCodeUtilVO();
        
        try{
            /**Request 파라미터 맵 생성*/
            RMap rmap = RMapUtil.getRMap(request);
            
            vo.setFstEmpno(rmap.getString("in_all_empno"));
            vo.setMgEmpNm(rmap.getString("in_all_empnm"));
            entity = commonService.mailSend(vo);
            
        }catch(Exception e){
            entity.setResultMsg(egovMessageSource.getMessage("fail.common.msg"));
            e.printStackTrace();
        }       

        return entity;  
    }
    
    /**
     * SMS 발송이력 리스트
     */
    @RequestMapping(value="sms_history_data.do")
    public @ResponseBody JSONObject smsHistoryListData(@ModelAttribute("CommonVO") CommonVO vo,ModelMap model) throws Exception {
        return JSONUtil.getListToJSONObject(commonService.smsHistoryListData(vo)); 
    }
    
    /**
     * 메일 발송이력 팝업
     * @param vo
     * @param model
     * @return
     * @throws Exception
     */
    @RequestMapping(value="mail_history.do")
    public String mailHistoryPage(@ModelAttribute("CommonVO") CommonVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
        return "common/mail_history";
    }
    
    /**
     * 메일 발송이력 리스트
     */
    @RequestMapping(value="mail_history_data.do")
    public @ResponseBody JSONObject mailHistoryListData(@ModelAttribute("CommonVO") CommonVO vo,ModelMap model) throws Exception {
        return JSONUtil.getListToJSONObject(commonService.mailHistoryListData(vo)); 
    }
}