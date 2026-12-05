package egovframework.ionsoft.co.kr.system.web;

import java.util.List;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.apache.log4j.Logger;
import org.json.simple.*;
import org.json.simple.parser.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.*;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.LoginUtil;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.JSONUtil;
import egovframework.ionsoft.co.kr.system.service.*;


/**
* 프로젝트명 : capital_aml
* 패키지명 : egovframework.ionsoft.co.kr.sys.web
* 파일명 : MenuAuthController.java
* 작성날짜 : 2016. 6. 3.
* 처리업무 : System > 메뉴권한관리 Controller
* 수정내용 :
 
* Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.    
*/

@Controller
@RequestMapping("/system/listMenuAuth/")
public class MenuAuthController {

	private Logger log = Logger.getLogger(this.getClass());
	
	@Autowired
	private MenuAuthService menuAuthService;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
		
	/**
	 * 메뉴권한관리 목록
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list.do")
	public String selectMenuAuthListPage(@ModelAttribute("MenuAuthVO") MenuAuthVO vo, ModelMap model) throws Exception {
		model.addAttribute("serchVo",vo);
		return "system/listMenuAuth/listmenuauth_list";
	}
	
	/**
	 * 메뉴권한관리 Ajax 호출 리턴 Json
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list_data.do")
	public @ResponseBody JSONObject selectlMenuAuthListData(@ModelAttribute("MenuAuthVO") MenuAuthVO vo, ModelMap model) throws Exception {
		
		MenuAuthVO setVo = new MenuAuthVO();		
		setVo.setAuthrCd(vo.getAuthrCd());
		
		List<MenuAuthVO> list = menuAuthService.selectMenuAuthList(setVo);
		return JSONUtil.getListToJSONObject(list); 
	}
	
	/** 메뉴권한관리 수정
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="update.do")
	public @ResponseBody ResultCodeUtilVO menuAuth_update(@ModelAttribute("MenuAuthVO") MenuAuthVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		ResultCodeUtilVO entity = new ResultCodeUtilVO();
	
		try{	
			
			UserVO userVO = LoginUtil.getAdminSession(request);
			if(userVO == null){
				userVO = new UserVO();
			}
			
			entity.setResultCode("true");
			
			vo.setFstId(userVO.getEmpNo());
			vo.setLtId(userVO.getEmpNo());
			
			entity = menuAuthService.updateMenuAuth(vo);
			
		}catch(Exception e){
			entity.setResultMsg(egovMessageSource.getMessage("fail.common.msg"));
    		e.printStackTrace();
    	}		

		return entity;	
	}
	
}
