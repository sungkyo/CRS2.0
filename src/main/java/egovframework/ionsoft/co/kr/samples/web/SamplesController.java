package egovframework.ionsoft.co.kr.samples.web;

import java.util.ArrayList;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.apache.log4j.Logger;
import org.json.simple.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.ionsoft.co.kr.cmm.LoginUtil;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.JSONUtil;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.cmm.util.RMapUtil;
import egovframework.ionsoft.co.kr.system.service.CodeVO;
import egovframework.ionsoft.co.kr.system.service.UserVO;
import egovframework.ionsoft.co.kr.samples.service.SamplesService;

/**
 * 프로젝트명 : hmc fatca/crs
 * 패키지명 : egovframework.ionsoft.co.kr.samples.web
 * 파일명 : SamplesController.java
 * 작성날짜 : 2016. 5. 27.
 * 처리업무 : Sample Controller
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.  
 */
@Controller
public class SamplesController {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	/**자원연결*/
	@Autowired
	private SamplesService samplesService;
	
	
	/**
	 * 목록
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/samples/list.do")
	public String list(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//View로 파라미터 전달 방법


		//Param전달
		model.addAttribute("rmap", rmap);
		return "samples/sample_list";
	}
	
	/**
	 * 데이타 조회
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/samples/listData.do")
	@ResponseBody  
	public JSONObject listData(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//데이타 조회
		ArrayList<DMap> list = samplesService.selectList(rmap);
		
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
	@RequestMapping(value="/samples/insert.do")
	public String insert(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//Param전달
		model.addAttribute("rmap", rmap);
		return "samples/sample_insert";
	}
	
	
	/**
	 * 등록
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/samples/insertExecute.do")
	@ResponseBody
	public ResultCodeUtilVO insertExecute(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//등록
		ResultCodeUtilVO entity = samplesService.insertData(rmap);
		return entity;	
	}
	

	/**
	 * 수정화면
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/samples/update.do")
	public String update(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//조회
		DMap dmap = samplesService.selectData(rmap);

		//Param전달
		model.addAttribute("dmap", dmap);
		model.addAttribute("rmap", rmap);
		return "samples/sample_update";
	}
	
	
	/**
	 * 수정
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/samples/updateExecute.do")
	@ResponseBody
	public ResultCodeUtilVO updateExecute(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//수정
		ResultCodeUtilVO entity = samplesService.updateData(rmap);
		return entity;	
	}
	
	
	/**
	 * 삭제
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/samples/deleteExecute.do")
	@ResponseBody
	public ResultCodeUtilVO deleteExecute(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//삭제
		ResultCodeUtilVO entity = samplesService.deleteData(rmap);
		return entity;	
	}
	
	
}
