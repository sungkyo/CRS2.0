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
import egovframework.ionsoft.co.kr.ready.service.SmprService;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.ready.web
 * 파일명 : SmprController.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :동일고객 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Controller
public class SmprController {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	/**자원연결*/
	@Autowired
	private SmprService smprService;
	
	
	/**
	 * 목록
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/smpr/list.do")
	public String list(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);

		//탭이 지정되지 않은 경우 개인 탭으로 기본 설정
		if(rmap.getString("s_tab_cust_knd").equals("")){
			rmap.put("s_tab_cust_knd", "PERSON");
		}
		
		//Param전달
		model.addAttribute("rmap", rmap);
		return "ready/smpr/smpr_list";
	}

	
	
	/**
	 * 데이타 조회(동일고객목록)
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/smpr/listData.do")
	@ResponseBody  
	public JSONObject listData(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//데이타 조회
		ArrayList<DMap> list = smprService.selectSmprList(rmap);
		//Paging Json형태로 반환
		return JSONUtil.toPagingObject(list);
	}

	
	/**
	 * 데이타 조회(추정목록)
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/smpr/asm/listData.do")
	@ResponseBody  
	public JSONObject asmListData(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//데이타 조회
		ArrayList<DMap> list = smprService.selectSmprAsmList(rmap);
		//Paging Json형태로 반환
		return JSONUtil.toPagingObject(list);
	}
	
	
	/**
	 * 동일인 등록
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/smpr/insert.do")
	public String insert(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//Param전달
		model.addAttribute("rmap", rmap);
		return "ready/smpr/smpr_insert";
	}
	
	/**
	 * 데이타 조회(동일고객목록)
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/smpr/target/listData.do")
	@ResponseBody  
	public JSONObject targetListData(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//데이타 조회
		ArrayList<DMap> list = smprService.selectSmprTargetList(rmap);
		//Paging Json형태로 반환
		return JSONUtil.toPagingObject(list);
	}
	
	
	/**
	 * 동일인 등록
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/smpr/insertExecute.do")
	@ResponseBody
	public ResultCodeUtilVO insertExecute(HttpServletRequest request) throws Exception {
		
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//등록
		ResultCodeUtilVO entity = smprService.insertSmpr(rmap);
		return entity;	
	}
	
	
	/**
	 * 승인상태 수정
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/smpr/updateExecute.do")
	@ResponseBody
	public ResultCodeUtilVO updateExecute(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);

		//수정
		ResultCodeUtilVO entity = smprService.updateSmpr(rmap);
		return entity;	
	}
	
	
	/**
	 * 대표고객번수 수정 화면
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/smpr/bscust/update.do")
	public String update(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);

		//조회
		DMap dmap = smprService.selectSmpr(rmap);
		
		//Param전달
		model.addAttribute("dmap", dmap);
		model.addAttribute("rmap", rmap);
		return "ready/smpr/smpr_bscust_update";
	}
	
	
	/**
	 * 동일인고객기본 목록
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/smpr/bscust/list.do")
	public String bscustList(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		
		//Param전달
		model.addAttribute("rmap", rmap);
		return "ready/smpr/smpr_bscust_list";
	}
	
	
	/**
	 * 대표고객번호 수정
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/smpr/bscust/updateExecute.do")
	@ResponseBody
	public ResultCodeUtilVO bsCustUpdateExecute(HttpServletRequest request) throws Exception {
		
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//수정
		ResultCodeUtilVO entity = smprService.updateSmprBsCustNo(rmap);
		return entity;	
	}
}
