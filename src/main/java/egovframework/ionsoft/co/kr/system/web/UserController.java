package egovframework.ionsoft.co.kr.system.web;

import java.util.List;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.simple.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.LoginUtil;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.EncryptUtil;
import egovframework.ionsoft.co.kr.cmm.util.JSONUtil;
import egovframework.ionsoft.co.kr.common.service.CommonService;
import egovframework.ionsoft.co.kr.system.service.UserService;
import egovframework.ionsoft.co.kr.system.service.UserVO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.web
 * 파일명 : UserController.java
 * 작성날짜 : 2016. 8. 11.
 * 처리업무 : 사용자등록관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Controller
@RequestMapping("/system/listUsr/")
public class UserController {
	//private Logger log = Logger.getLogger(this.getClass());
	
	@Autowired
	private UserService userService;
	
	@Autowired
	private CommonService commonService;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	/**
	 * 사용자권한관리 목록
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list.do")
	public String selectUserListPage(@ModelAttribute("UserVO") UserVO vo, ModelMap model) throws Exception {
		model.addAttribute("serchVo",vo);
		return "system/listUsr/listusr_list";
	}
	
	/**
	 * 사용자등록관리 Ajax 호출 리턴 Json
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list_data.do")
	public @ResponseBody JSONObject selectUserListData(@ModelAttribute("UserVO") UserVO vo, ModelMap model) throws Exception {
		
		List<UserVO> list = userService.selectUserListData(vo);
		return JSONUtil.getListToJSONObject(list);		
	}
	
	/** 사용자등록관리 입력화면
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="insert_page.do")
	public String user_insert_page(@ModelAttribute("UserVO") UserVO vo, ModelMap model) throws Exception {
		
		model.addAttribute("serchVo",vo);

		return "system/listUsr/listusr_insert_page";
	}
	
	/** 사용자등록관리 사원검색
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="search_emp.do")
	public String user_search_emp(@ModelAttribute("UserVO") UserVO vo, ModelMap model) throws Exception {
		
		model.addAttribute("serchVo",vo);
		return "system/listUsr/listusr_search_emp";
	}
	
	/** 사용자등록관리 사원검색
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="search_emp_data.do")
	public @ResponseBody JSONObject user_search_emp_data(@ModelAttribute("UserVO") UserVO vo, ModelMap model) throws Exception {		
		
		UserVO setVo = new UserVO();		
		setVo.setEmpNo(vo.getEmpNo());
		setVo.setEmpNm(vo.getEmpNm());
		setVo.setBrchCd(vo.getBrchCd());
		
		List<UserVO> list = userService.selectEmpData(setVo);
		return JSONUtil.getListToJSONObject(list); 		
	}
	
	/** 사용자등록관리 등록
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="insert.do")
	public @ResponseBody ResultCodeUtilVO user_insert(@ModelAttribute("UserVO") UserVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		ResultCodeUtilVO entity = new ResultCodeUtilVO();
		
		try{
				UserVO userVO = LoginUtil.getAdminSession(request);
				if(userVO == null){
					userVO = new UserVO();
				}
				 
				vo.setFstId(userVO.getEmpNo());
				vo.setLtId(userVO.getEmpNo());
				
				vo.setLoginPwd(EncryptUtil.encryptHmc(vo.getLoginPwd()));
				
				entity = userService.insertUser(vo);
	    	
		}catch(Exception e){
			entity.setResultMsg(egovMessageSource.getMessage("fail.common.msg"));
    		e.printStackTrace();
    	}		
		return entity;	
	}
	
	/** 사용자등록관리 삭제
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="delete.do")
	public @ResponseBody ResultCodeUtilVO user_delete(@ModelAttribute("UserVO") UserVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		ResultCodeUtilVO entity = new ResultCodeUtilVO();
		
		try{	
			
			entity.setResultCode("true");
			
			entity = userService.deleteUser(vo);
			
		}catch(Exception e){
			entity.setResultMsg(egovMessageSource.getMessage("fail.common.msg"));
    		e.printStackTrace();
    	}		

		return entity;	
	}
	
	/** 사용자등록관리 수정 페이지
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="update_page.do")
	public String user_update_page(@ModelAttribute("UserVO") UserVO vo, ModelMap model) throws Exception {
		
		model.addAttribute("serchVo",vo);

		model.addAttribute("brchResultList",commonService.selectBrchAXList());
		
		return "system/listUsr/listusr_update_page";
	}
	
	/**
	 * 사용자등록관리 수정 데이터
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="update_data.do")
	public @ResponseBody JSONObject user_update_data(@ModelAttribute("UserVO") UserVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {		
		return userService.selectUserData(vo);
	}
	
	/** 사용자등록관리 수정
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="update.do")
	public @ResponseBody ResultCodeUtilVO user_update(@ModelAttribute("UserVO") UserVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		ResultCodeUtilVO entity = new ResultCodeUtilVO();
		
		try{
				UserVO userVO = LoginUtil.getAdminSession(request);
				if(userVO == null){
					userVO = new UserVO();
				}
				
				vo.setFstId(userVO.getEmpNo());
				vo.setLtId(userVO.getEmpNo());
				
				vo.setLoginPwd(EncryptUtil.encryptHmc(vo.getLoginPwd()));
				
				entity = userService.updateUser(vo);
	    	
		}catch(Exception e){
			entity.setResultMsg(egovMessageSource.getMessage("fail.common.msg"));
    		e.printStackTrace();
    	}		
		return entity;	
	}
	
}
