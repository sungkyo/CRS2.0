package egovframework.ionsoft.co.kr.system.web;

import java.util.List;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.simple.JSONArray;
import org.json.simple.JSONObject;
import org.json.simple.parser.JSONParser;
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
import egovframework.ionsoft.co.kr.cmm.util.JSONUtil;
import egovframework.ionsoft.co.kr.core.EgovNumberUtil;
import egovframework.ionsoft.co.kr.core.EgovProperties;
import egovframework.ionsoft.co.kr.core.Pagination;
import egovframework.ionsoft.co.kr.system.service.UserAuthService;
import egovframework.ionsoft.co.kr.system.service.UserAuthVO;
import egovframework.ionsoft.co.kr.system.service.UserVO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.web
 * 파일명 : UserAuthController.java
 * 작성날짜 : 2016. 6. 7.
 * 처리업무 : 사용자권한관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Controller
@RequestMapping("/system/listUsrAuth/")
public class UserAuthController {
	//private Logger log = Logger.getLogger(this.getClass());
	
	@Autowired
	private UserAuthService userAuthService;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	/**
	 * main
	 */
	@RequestMapping(value="main.do")
	public String main(@RequestParam(required=false)String codeVal, ModelMap model) throws Exception {
		return "system/listUsrAuth/listusrauth_list";
	}
	
	/**
	 * 사용자권한관리 목록
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list.do")
	public String selectUserAuthListPage(@ModelAttribute("UserAuthVO") UserAuthVO vo, ModelMap model) throws Exception {
		model.addAttribute("serchVo",vo);
		return "system/listUsrAuth/listusrauth_list";
	}
	
	/**
	 * 사용자권한관리 Ajax 호출 리턴 Json
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list_data.do")
	public @ResponseBody JSONObject selectUserAuthListData(@ModelAttribute("UserAuthVO") UserAuthVO vo, Pagination pagination, ModelMap model) throws Exception {
		
		int scale		= EgovNumberUtil.getInt(EgovProperties.getPathProperty("page.20.scale"));		
		long page = 0;
		long rownum = 0;
		long totalPages = 0;
		
		pagination.setPageSize(scale);
		
		UserAuthVO setVo = new UserAuthVO();	
		setVo.setAuthrCd(vo.getAuthrCd());
		setVo.setBrchCd(vo.getBrchCd());
		setVo.setEmpNo(vo.getEmpNo());
		setVo.setEmpNm(vo.getEmpNm());
		setVo.setPagination(pagination);
		
		List<UserAuthVO> list = userAuthService.selectUserAuthList(setVo);
		
		if(list != null && list.size() > 0){
			UserAuthVO entity = list.get(0);
			page = EgovNumberUtil.getLong(vo.getPageNo());
			rownum = EgovNumberUtil.getLong(entity.getRowcount());
			totalPages = EgovNumberUtil.getLong(entity.getTotalPages());
		}
		
		JSONObject resultMap = JSONUtil.getListToJSONObject(list);
		JSONObject jsonObj = new JSONObject();
		jsonObj.put("pageNo", page);
		jsonObj.put("pageCount", totalPages);
		jsonObj.put("listCount", rownum);
		resultMap.put("page", jsonObj);
		model.addAttribute("pageNo", page);		
		
		return resultMap;			
	}
	
	/** 사용자권한관리 입력화면
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="insert_page.do")
	public String userauth_insert_page(@ModelAttribute("UserAuthVO") UserAuthVO vo, ModelMap model) throws Exception {
		
		model.addAttribute("serchVo",vo);

		return "system/listUsrAuth/listusrauth_insert_page";
	}
	
	/** 사용자권한관리 조회
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="insert_page_data.do")
	public @ResponseBody JSONObject userauth_insert_page_data(@ModelAttribute("UserAuthVO") UserAuthVO vo, ModelMap model) throws Exception {		
		
		UserAuthVO setVo = new UserAuthVO();		
		setVo.setEmpNo(vo.getEmpNo());
		setVo.setEmpNm(vo.getEmpNm());
		setVo.setBrchCd(vo.getBrchCd());
		
		List<UserAuthVO> list = userAuthService.insertUserAuthList(setVo);
		return JSONUtil.getListToJSONObject(list); 		
	}
	
	/** 사용자권한관리 등록
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="insert.do")
	public @ResponseBody ResultCodeUtilVO userauth_insert(@ModelAttribute("UserAuthVO") UserAuthVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		ResultCodeUtilVO entity = new ResultCodeUtilVO();
		JSONParser parser = new JSONParser();
		try{	
			
			UserVO userVO = LoginUtil.getAdminSession(request);
			if(userVO == null){
				userVO = new UserVO();
			}
			
			entity.setResultCode("true");
			
			Object objAll = parser.parse(vo.getUpdate_data().replaceAll("&quot;", "\""));
			
			JSONArray objList = (JSONArray) objAll;			
			
			String obj = (String) null;
			JSONObject objResult = null;		
			
			String insertyn = "N";			
			String authrCd = vo.getAuthrCd();
			
			for(int i=0; i<objList.size(); i++){				
				
				obj = (String) objList.get(i).toString();
				objResult = (JSONObject)new JSONParser().parse(obj);
				
				//System.out.println("cd_name ["+i+"]= "+ (String)objResult.get("cd_name"));
				
				insertyn = "N";
				
				JSONObject checkeOjb = (JSONObject) objResult.get("___checked");
				
				if(checkeOjb != null){					
					if(checkeOjb.get("0")!=null){
						if(checkeOjb.get("0").equals(true)){
							insertyn = "Y";
						}					
					}	
				} 
				
				if("Y".equals(insertyn)){
					UserAuthVO vo2 = new UserAuthVO();
					vo2.setEmpNo((String)objResult.get("empNo"));										
					vo2.setAuthrCd(authrCd);									
					vo2.setFstId(userVO.getEmpNo());
					vo2.setLtId(userVO.getEmpNo());
					
					entity = userAuthService.insertUserAuth(vo2);
				}
			
			}	 
			
		}catch(Exception e){
			entity.setResultMsg(egovMessageSource.getMessage("fail.common.msg"));
    		e.printStackTrace();
    	}		

		return entity;	
	}
	
	/** 사용자권한관리 삭제
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="delete.do")
	public @ResponseBody ResultCodeUtilVO userauth_delete(@ModelAttribute("UserAuthVO") UserAuthVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		ResultCodeUtilVO entity = new ResultCodeUtilVO();
		
		try{	
			
			entity.setResultCode("true");
			
			entity = userAuthService.deleteUserAuth(vo);
			
		}catch(Exception e){
			entity.setResultMsg(egovMessageSource.getMessage("fail.common.msg"));
    		e.printStackTrace();
    	}		

		return entity;	
	}
	
}
