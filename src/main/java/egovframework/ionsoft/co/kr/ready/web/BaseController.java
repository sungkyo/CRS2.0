package egovframework.ionsoft.co.kr.ready.web;

import java.util.ArrayList;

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
import egovframework.ionsoft.co.kr.ready.service.BaseService;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.ready.web
 * 파일명 : BaseController.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :실사 기본정보 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Controller
public class BaseController {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	/**자원연결*/
	@Autowired
	private BaseService baseService;
	
	
	/**
	 * 목록
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/base/list.do")
	public String list(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		

		//Param전달
		model.addAttribute("rmap", rmap);
		return "ready/base/base_list";
	}
	
	/**
	 * 데이타 조회
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/base/listData.do")
	@ResponseBody  
	public JSONObject listData(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//데이타 조회
		ArrayList<DMap> list = baseService.selectBaseList(rmap);
		
		//Paging Json형태로 반환
		return JSONUtil.toPagingObject(list);
	}
	

	/**
	 * 등록화면
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/base/insert.do")
	public String insert(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//Param전달
		model.addAttribute("rmap", rmap);
		return "ready/base/base_insert";
	}
	
	
	/**
	 * 등록
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/base/insertExecute.do")
	@ResponseBody
	public ResultCodeUtilVO insertExecute(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//등록
		ResultCodeUtilVO entity = baseService.insertBase(rmap);
		return entity;	
	}
	

	/**
	 * 수정화면
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/base/update.do")
	public String update(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//조회
		DMap dmap = baseService.selectBase(rmap);
		
		//기준금액 조회
		ArrayList<DMap> list = baseService.selectBaseAmtList(rmap);

		//Param전달
		model.addAttribute("dmap", dmap);
		model.addAttribute("list", list);
		model.addAttribute("rmap", rmap);
		return "ready/base/base_update";
	}
	
	
	/**
	 * 수정
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/base/updateExecute.do")
	@ResponseBody
	public ResultCodeUtilVO updateExecute(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//수정
		ResultCodeUtilVO entity = baseService.updateBase(rmap);
		return entity;	
	}
	
	
	/**
	 * 삭제
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/base/deleteExecute.do")
	@ResponseBody
	public ResultCodeUtilVO deleteExecute(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//삭제
		ResultCodeUtilVO entity = baseService.deleteBase(rmap);
		return entity;	
	}

}
