package egovframework.ionsoft.co.kr.system.web;

import java.io.*;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.simple.JSONArray;
import org.json.simple.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.ionsoft.co.kr.core.MessageUtil;
import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.system.service.CodeService;
import egovframework.ionsoft.co.kr.system.service.QueryManagerService;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.system.web
 * 파일명 : QueryManagerController.java
 * 작성날짜 : 2016. 9. 2.
 * 처리업무 : System > 쿼리관리 Controller
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.    
 */

@Controller
@RequestMapping("/system/listQuery/")
public class QueryManagerController {

//	private Logger log = Logger.getLogger(this.getClass());
	
	@Autowired
	private CodeService codeService;
	
	@Autowired
	private QueryManagerService queryManagerService;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;	
	
	/**
	 * 쿼리관리 화면
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list.do")
	public String selectQueyrManagePage(ModelMap model) throws Exception {
		return "system/listQuery/listquery_list";
	}
	
	/**
	 * 조회쿼리
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@SuppressWarnings("unchecked")
	@RequestMapping(value="querySearch.do")
	public String querySelect(ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		JSONObject returnObj = new JSONObject();
		
		String querySelect = null == request.getParameter("querySelect") ? "" : request.getParameter("querySelect");
		String qeuryType = request.getParameter("sqlType");
		String colSetting = request.getParameter("colSetting");
		
		List<HashMap<String, String>> list = null;
		
		try {
			HashMap<String, String> queryMap = new HashMap<String, String>();
			
			if ( !"".equals(querySelect) ) {
				queryMap.put("queryselect", querySelect);
			}
			
			list = queryManagerService.selectQuery(queryMap);
			
			returnObj = getListToJSONObjectByMap(list);
			
			if ( !"M".equals(qeuryType) ) {
				List<HashMap<String, String>> headList = queryManagerService.selectHeaderQuery(querySelect);
				
				returnObj = getListToJSONObjectByMap(headList, list);
			}
			
		} catch (Exception e) {
			returnObj.put("error", e.toString());
		}
		
		//return returnObj;
		
		model.addAttribute("colSetting", colSetting);
		model.addAttribute("qeuryType", qeuryType);
		model.addAttribute("result", returnObj);
		return "system/listQuery/listquery_resultlist";
	}
	
	/**
	 * List를 JSONObject 형태로 리턴한다.
	 * @return JSONObject
	 * @throws IOException 테스트기준일 설정 파일을 읽지 못한 경우 예외가 발생한다.
	 */
	@SuppressWarnings("unchecked")
	public static JSONObject getListToJSONObjectByMap(List<HashMap<String, String>> list) {
		JSONObject resultMap = new JSONObject();
		JSONArray jsonArray = new JSONArray();
		JSONObject jsonObj 	= null;
		
		try{
			if ( null != list && list.size() > 0 ) {
				for ( HashMap<String, String> temp : list ) {
					jsonObj = new JSONObject();
					Iterator<String> it = temp.keySet().iterator();
					while (it.hasNext()){
						String name = (String)it.next();
						Object value = temp.get(name);
						
						jsonObj.put(name, value);
					}
					
					jsonArray.add(jsonObj);
					jsonObj = null;
				}
			}

			resultMap.put("list", jsonArray);
		}catch(Exception e){
			//System.out.println(e.toString());
		}
		
		return resultMap;
	}
	
	/**
	 * List를 JSONObject 형태로 리턴한다.
	 * @return JSONObject
	 * @throws IOException 테스트기준일 설정 파일을 읽지 못한 경우 예외가 발생한다.
	 */
	@SuppressWarnings("unchecked")
	public static JSONObject getListToJSONObjectByMap(List<HashMap<String, String>> headList, List<HashMap<String, String>> list) {
		JSONObject resultMap = new JSONObject();
		JSONArray jsonArray = new JSONArray();
		JSONArray jsonHeaderArray = new JSONArray();
		JSONObject jsonObj 	= null;
		
		try{
			
			if ( null != headList && headList.size() > 0 ) {
				for ( HashMap<String, String> temp : headList ) {
					jsonObj = new JSONObject();
					Iterator<String> it = temp.keySet().iterator();
					while (it.hasNext()){
						String name = (String)it.next();
						Object value = temp.get(name);
						
						jsonObj.put(name, value);
					}
					
					jsonHeaderArray.add(jsonObj);
					jsonObj = null;
				}
			}

			resultMap.put("header", jsonHeaderArray);
			
			if ( null != list && list.size() > 0 ) {
				for ( HashMap<String, String> temp : list ) {
					jsonObj = new JSONObject();
					Iterator<String> it = temp.keySet().iterator();
					while (it.hasNext()){
						String name = (String)it.next();
						Object value = temp.get(name);
						
						jsonObj.put(name, value);
					}
					
					jsonArray.add(jsonObj);
					jsonObj = null;
				}
			}

			resultMap.put("list", jsonArray);
		}catch(Exception e){
			//System.out.println(e.toString());
		}
		
		return resultMap;
	}
	
	/** 저장 or 수정 or 삭제 쿼리
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="queryCommit.do")
	public void queryCommit(ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		ResultCodeUtilVO entity = new ResultCodeUtilVO();
		
		String commitQuery = null == request.getParameter("queryCommit") ? "" : request.getParameter("queryCommit");
		
		HashMap<String, String> queryMap = new HashMap<String, String>();
		
		if ( !"".equals(commitQuery) ) {
			queryMap.put("commitquery", commitQuery);
		}
		
		try{
			entity = queryManagerService.updateQuery(queryMap);
		}catch(Exception e){
			//entity.setResultMsg(egovMessageSource.getMessage("fail.common.msg"));
			entity.setResultMsg(e.toString());
    		e.printStackTrace();
    	}		

		//return entity;	
		response.setContentType("text/html;charset=euc-kr");
		PrintWriter printWriter = response.getWriter();
		String v_url = "/system/listQuery/list.do";
		String v_msg = entity.getResultMsg();
		
		MessageUtil.alertOkMessage(request, printWriter, v_msg, v_url);
	}
	
	/** 프로시저 실행 쿼리
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="queryCall.do")
	public void queryCall(ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		ResultCodeUtilVO entity = new ResultCodeUtilVO();
		
		String queryCall = null == request.getParameter("queryCall") ? "" : request.getParameter("queryCall");
		
		HashMap<String, String> queryMap = new HashMap<String, String>();
		
		if ( !"".equals(queryCall) ) {
			queryMap.put("queryCall", queryCall);
		}
		
		try{
			entity = queryManagerService.callQuery(queryMap);
		}catch(Exception e){
			//entity.setResultMsg(egovMessageSource.getMessage("fail.common.msg"));
			entity.setResultMsg(e.toString());
    		e.printStackTrace();
    	}		

		response.setContentType("text/html;charset=euc-kr");
		PrintWriter printWriter = response.getWriter();
		String v_url = "/system/listQuery/list.do";
		String v_msg = entity.getResultMsg();
		
		MessageUtil.alertOkMessage(request, printWriter, v_msg, v_url);	
	}
}