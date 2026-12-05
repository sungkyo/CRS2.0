package egovframework.ionsoft.co.kr.report.web;

import java.util.ArrayList;
import java.util.List;

import javax.servlet.http.HttpServletRequest;

import org.apache.log4j.Logger;
import org.json.simple.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.JSONUtil;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.cmm.util.RMapUtil;
import egovframework.ionsoft.co.kr.core.Constants;
import egovframework.ionsoft.co.kr.report.service.ExpCorpService;
import egovframework.ionsoft.co.kr.system.service.UserVO;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.report.web
 * 파일명 : ExpCorpController.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고예외법인 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Controller
public class ExpCorpController {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	/**자원연결*/
	@Autowired
	private ExpCorpService expCorpService;
	
	
	/**
	 * 목록
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/exp/corp/list.do")
	public String list(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//Param전달
		model.addAttribute("rmap", rmap);
		return "report/exp/exp_copr_list";
	}
	
	/**
	 * 보고(개인) 데이타 조회
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/exp/corp/psnrList.do")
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
		ArrayList<DMap> list = expCorpService.selectPsnrList(rmap);
		
		//Paging Json형태로 반환
		return JSONUtil.toPagingObject(list);
	}
	
	/**
	 * 보고(법인) 데이타 조회
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/exp/corp/corpList.do")
	@ResponseBody  
	public JSONObject corpListData(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//데이타 조회
		UserVO loginVo = (UserVO)request.getSession().getAttribute(Constants.ADMIN_SESSION_KEY);
		String s_authrcd =  loginVo.getAuthrCd();
		String s_brchcd =  loginVo.getBrchCd();
		
		if("STF_BR".equals(s_authrcd) || "MNG_BR".equals(s_authrcd) || "STF_CM".equals(s_authrcd)){
			rmap.put("s_brch_cd", s_brchcd);
		}
		ArrayList<DMap> list = expCorpService.selectCorpList(rmap);
		
		//Paging Json형태로 반환
		return JSONUtil.toPagingObject(list);
	}
	
	/**
	 * 보고(개인) 데이타 조회(엑셀)
	 * @param request
	 * @return
	 * @throws Exception
	 */
    @RequestMapping(value="/report/exp/psnrList_edata.do")
    public String selectPsnrListExcel(ModelMap model, HttpServletRequest request) throws Exception {      
        /**Request 파라미터 맵 생성*/
        RMap rmap = RMapUtil.getRMap(request);
        
		UserVO loginVo = (UserVO)request.getSession().getAttribute(Constants.ADMIN_SESSION_KEY);
		String s_authrcd =  loginVo.getAuthrCd();
		String s_brchcd =  loginVo.getBrchCd();
		
		if("STF_BR".equals(s_authrcd) || "MNG_BR".equals(s_authrcd) || "STF_CM".equals(s_authrcd)){
			rmap.put("s_brch_cd", s_brchcd);
		}
        List<DMap> list = expCorpService.selectPsnrList(rmap);
        
        model.addAttribute("resultList", list);
        return "report/exp/exp_psnr_list_E";
    }
    
    /**
	 * 보고(법인) 데이타 조회(엑셀)
	 * @param request
	 * @return
	 * @throws Exception
	 */					   
    @RequestMapping(value="/report/exp/corpList_edata.do")
    public String selectCorpListExcel(ModelMap model, HttpServletRequest request) throws Exception {      
        /**Request 파라미터 맵 생성*/
        RMap rmap = RMapUtil.getRMap(request);
        
		UserVO loginVo = (UserVO)request.getSession().getAttribute(Constants.ADMIN_SESSION_KEY);
		String s_authrcd =  loginVo.getAuthrCd();
		String s_brchcd =  loginVo.getBrchCd();
		
		if("STF_BR".equals(s_authrcd) || "MNG_BR".equals(s_authrcd) || "STF_CM".equals(s_authrcd)){
			rmap.put("s_brch_cd", s_brchcd);
		}
		
        List<DMap> list = expCorpService.selectCorpList(rmap);
        
        model.addAttribute("resultList", list);
        return "report/exp/exp_corp_list_E";
    }
	
	
	/**
	 * 보고(개인) 제외여부 수정
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/exp/corp/psnrUpdate.do")
	@ResponseBody
	public ResultCodeUtilVO psnrUpdate(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//수정
		ResultCodeUtilVO entity = expCorpService.updatePsnrData(rmap);
		
		return entity;	
	}
	
	/**
	 * 보고(법인) 제외여부 수정
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/exp/corp/corpUpdate.do")
	@ResponseBody
	public ResultCodeUtilVO corpUpdate(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//수정
		ResultCodeUtilVO entity = expCorpService.updateCorpData(rmap);
		
		return entity;	
	}
	
	

}
