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
import egovframework.ionsoft.co.kr.system.service.UserVO;
import egovframework.ionsoft.co.kr.system.service.MenuService;
import egovframework.ionsoft.co.kr.system.service.MenuVO;


/**
* 프로젝트명 : capital_aml
* 패키지명 : egovframework.ionsoft.co.kr.sys.web
* 파일명 : MenuController.java
* 작성날짜 : 2016. 6. 1.
* 처리업무 : System > 메뉴관리 Controller
* 수정내용 :
 
* Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.    
*/

@Controller
@RequestMapping("/system/listMenu/")
public class MenuController {

	private Logger log = Logger.getLogger(this.getClass());
	
	@Autowired
	private MenuService menuService;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
		
	/**
	 * 메뉴관리 목록
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list.do")
	public String selectMenuListPage(@ModelAttribute("MenuVO") MenuVO vo, ModelMap model) throws Exception {
		model.addAttribute("serchVo",vo);
		return "system/listMenu/listmenu_list";
	}
	
	/**
	 * 메뉴관리 Ajax 호출 리턴 Json
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list_data.do")
	public @ResponseBody JSONObject selectlMenuListData(@ModelAttribute("MenuVO") MenuVO vo, ModelMap model) throws Exception {
		
		MenuVO setVo = new MenuVO();		
		
		List<MenuVO> list = menuService.selectMenuList(setVo);
		return JSONUtil.getListToJSONObject(list); 
	}
	
	/** 메뉴관리 수정
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="update.do")
	public @ResponseBody ResultCodeUtilVO menu_update(@ModelAttribute("MenuVO") MenuVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		ResultCodeUtilVO entity = new ResultCodeUtilVO();
		
		try{	
			
			UserVO userVO = LoginUtil.getAdminSession(request);
			if(userVO == null){
				userVO = new UserVO();
			}
			
			entity.setResultCode("true");
			
			vo.setLtId(userVO.getEmpNo());
			
			entity = menuService.updateMenu(vo);
			
		}catch(Exception e){
			entity.setResultMsg(egovMessageSource.getMessage("fail.common.msg"));
    		e.printStackTrace();
    	}		

		return entity;	
	}
	
}
