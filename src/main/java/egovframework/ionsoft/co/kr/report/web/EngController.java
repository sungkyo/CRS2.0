package egovframework.ionsoft.co.kr.report.web;

import java.util.ArrayList;
import java.util.List;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.apache.log4j.Logger;
import org.json.simple.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.ConvertEngUtill;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.JSONUtil;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.cmm.util.RMapUtil;
import egovframework.ionsoft.co.kr.core.Constants;
import egovframework.ionsoft.co.kr.core.Pagination;
import egovframework.ionsoft.co.kr.report.service.EngService;
import egovframework.ionsoft.co.kr.system.service.UserVO;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.report.web
 * 파일명 : EngController.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고고객 영문정보 입력 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Controller
public class EngController {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	/**자원연결*/
	@Autowired
	private EngService engService;
	
	
	/**
	 * 목록
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/eng/list.do")
	public String list(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//Param전달
		model.addAttribute("rmap", rmap);
		return "report/eng/eng_list";
	}		
	
	/**
	 * 보고(개인) 영문 데이타 조회
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/eng/psnrList.do")
	@ResponseBody  
	public JSONObject psnrListData(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);		
		
		//데이타 조회
		UserVO loginVo = (UserVO)request.getSession().getAttribute(Constants.ADMIN_SESSION_KEY);
		String s_authrcd =  loginVo.getAuthrCd();
		String s_brchcd =  loginVo.getBrchCd();
		
		if("STF_BR".equals(s_authrcd) || "MNG_BR".equals(s_authrcd) || "STF_CM".equals(s_authrcd)){
			rmap.put("s_brch_cd", s_brchcd);
		}
		
		ArrayList<DMap> list = engService.selectEngPsnrList(rmap);
		
		//Paging Json형태로 반환
		return JSONUtil.toPagingObject(list);
	}	
	
	/**
	 * 보고(법인) 영문 데이타 조회
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/eng/corpList.do")
	@ResponseBody  
	public JSONObject corpList(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);		
		
		//데이타 조회
		UserVO loginVo = (UserVO)request.getSession().getAttribute(Constants.ADMIN_SESSION_KEY);
		String s_authrcd =  loginVo.getAuthrCd();
		String s_brchcd =  loginVo.getBrchCd();
		
		if("STF_BR".equals(s_authrcd) || "MNG_BR".equals(s_authrcd) || "STF_CM".equals(s_authrcd)){
			rmap.put("s_brch_cd", s_brchcd);
		}
		ArrayList<DMap> list = engService.selectEngCorpList(rmap);
		
		//Paging Json형태로 반환
		return JSONUtil.toPagingObject(list);
	}
	
	/**
	 * 보고(개인) 영문 수정화면
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/eng/psnrUpdate.do")
	public String psnrUpdate(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//조회
		DMap dmap = engService.selectEngPsnr(rmap);

		System.out.println("dmap="+dmap);
		//Param전달
		model.addAttribute("dmap", dmap);
		model.addAttribute("rmap", rmap);
		return "report/eng/eng_psnr_update";
	}
	
	/**
	 * 보고(법인) 영문 수정화면
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/eng/corpUpdate.do")
	public String corpUpdate(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//조회
		DMap dmap = engService.selectEngCorp(rmap);

		//Param전달
		model.addAttribute("dmap", dmap);
		model.addAttribute("rmap", rmap);
		return "report/eng/eng_corp_update";
	}

	/**
	 * 보고(개인) 영문 수정 실행
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/eng/psnrUpdateExecute.do")
	@ResponseBody
	public ResultCodeUtilVO psnrUpdateExecute(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//수정
		ResultCodeUtilVO entity = engService.updateEngPsnrData(rmap);
		return entity;	
	}
	
	/**
	 * 보고(법인) 영문 수정 실행
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/eng/corpUpdateExecute.do")
	@ResponseBody
	public ResultCodeUtilVO corpUpdateExecute(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//수정
		ResultCodeUtilVO entity = engService.updateEngCorpData(rmap);
		return entity;	
	}
    
    @RequestMapping(value="/report/eng/psnrList_edata.do")
    public String selectPsnrListExcel(ModelMap model, HttpServletRequest request) throws Exception {      
        /**Request 파라미터 맵 생성*/
        RMap rmap = RMapUtil.getRMap(request);
        
		UserVO loginVo = (UserVO)request.getSession().getAttribute(Constants.ADMIN_SESSION_KEY);
		String s_authrcd =  loginVo.getAuthrCd();
		String s_brchcd =  loginVo.getBrchCd();
		
		if("STF_BR".equals(s_authrcd) || "MNG_BR".equals(s_authrcd) || "STF_CM".equals(s_authrcd)){
			rmap.put("s_brch_cd", s_brchcd);
		}
        List<DMap> list = engService.selectEngPsnrList(rmap);  
        
        model.addAttribute("resultList", list);
        return "report/eng/eng_psnr_list_E";
    }
    
    @RequestMapping(value="/report/eng/corpList_edata.do")
    public String selectCorpListExcel(ModelMap model, HttpServletRequest request) throws Exception {      
        /**Request 파라미터 맵 생성*/
        RMap rmap = RMapUtil.getRMap(request);
        
		UserVO loginVo = (UserVO)request.getSession().getAttribute(Constants.ADMIN_SESSION_KEY);
		String s_authrcd =  loginVo.getAuthrCd();
		String s_brchcd =  loginVo.getBrchCd();
		
		if("STF_BR".equals(s_authrcd) || "MNG_BR".equals(s_authrcd) || "STF_CM".equals(s_authrcd)){
			rmap.put("s_brch_cd", s_brchcd);
		}
		
        List<DMap> list = engService.selectEngCorpList(rmap);  
        
        model.addAttribute("resultList", list);
        return "report/eng/eng_corp_list_E";
    }
 
}
