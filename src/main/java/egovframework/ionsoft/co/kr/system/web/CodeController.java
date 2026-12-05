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
import egovframework.ionsoft.co.kr.system.service.CodeService;
import egovframework.ionsoft.co.kr.system.service.CodeVO;


/**
* 프로젝트명 : capital_aml
* 패키지명 : egovframework.ionsoft.co.kr.system.web
* 파일명 : CodeController.java
* 작성날짜 : 2016. 5. 27.
* 처리업무 : System > 코드관리 Controller
* 수정내용 :
 
* Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.    
*/

@Controller
@RequestMapping("/system/listCode/")
public class CodeController {

	private Logger log = Logger.getLogger(this.getClass());
	
	@Autowired
	private CodeService codeService;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
		
	/**
	 * 코드관리 목록
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list.do")
	public String selectCodeListPage(@ModelAttribute("CodeVO") CodeVO vo, ModelMap model) throws Exception {
		model.addAttribute("serchVo",vo);
		return "system/listCode/listcode_list";
	}
	
	/**
	 * 코드관리 Ajax 호출 리턴 Json
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list_data.do")
	public @ResponseBody JSONObject selectlCodeListData(@ModelAttribute("CodeVO") CodeVO vo, ModelMap model) throws Exception {
		
		CodeVO setVo = new CodeVO();		
		setVo.setUpperCd(vo.getUpperCd());
		setVo.setCdLvl(vo.getCdLvl());
		setVo.setCdName(vo.getCdName());
		
		List<CodeVO> list = codeService.selectCodeList(setVo);
		return JSONUtil.getListToJSONObject(list); 
	}
	
	/** 코드관리 입력화면
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="insert_page.do")
	public String sys101_insert_page(@ModelAttribute("CodeVO") CodeVO vo, ModelMap model) throws Exception {
		
		model.addAttribute("serchVo",vo);

		return "system/listCode/listcode_insert_page";
	}
	
	/** 코드관리 저장
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="insert.do")
	public @ResponseBody ResultCodeUtilVO sys101_insert(@ModelAttribute("CodeVO") CodeVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		ResultCodeUtilVO entity = new ResultCodeUtilVO();
		
		try{
				UserVO userVO = LoginUtil.getAdminSession(request);
				if(userVO == null){
					userVO = new UserVO();
				}
				 
				vo.setFstId(userVO.getEmpNo());
				vo.setLtId(userVO.getEmpNo());
				
				if("Y".equals(vo.getIsuse())){
					vo.setIsuse("Y");
				}else{
					vo.setIsuse("N");
				}
			entity = codeService.insertCode(vo);
	    	
		}catch(Exception e){
			entity.setResultMsg(egovMessageSource.getMessage("fail.common.msg"));
    		e.printStackTrace();
    	}		

		return entity;	
	}
	
	/** 코드관리 수정화면
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="update_page.do")
	public String sys101_update_page(@ModelAttribute("CodeVO") CodeVO vo, ModelMap model) throws Exception {
		
		model.addAttribute("serchVo",vo);
		model.addAttribute("resultView",codeService.selectCodeData(vo));
		
		return "system/listCode/listcode_update_page";
	}
	
	/**코드관리 삭제
	 * @param vo
	 * @param model
	 * @param request
	 * @param response
	 * @throws Exception
	 */
	@RequestMapping(value="delete.do")
	public @ResponseBody ResultCodeUtilVO deleteCode(@ModelAttribute("CodeVO") CodeVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {

		ResultCodeUtilVO entity = new ResultCodeUtilVO();
		
		try{			
			entity = codeService.deleteCode(vo);
			
			if("true".equals(entity.getResultCode())){
				entity.setResultMsg(egovMessageSource.getMessage("success.common.delete"));
			}else{
				entity.setResultMsg(egovMessageSource.getMessage("fail.common.delete.upperMenuExist"));
			}
	    	
		}catch(Exception e){
			entity.setResultMsg(egovMessageSource.getMessage("fail.common.delete"));
    		e.printStackTrace();
    	}
		
		return entity;	
	}
	
	/** 코드관리 수정
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="update.do")
	public @ResponseBody ResultCodeUtilVO sys101_update(@ModelAttribute("CodeVO") CodeVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		ResultCodeUtilVO entity = new ResultCodeUtilVO();
		
		try{	
			
			UserVO userVO = LoginUtil.getAdminSession(request);
			if(userVO == null){
				userVO = new UserVO();
			}
			
			entity.setResultCode("true");
			
			vo.setLtId(userVO.getEmpNo());
			
			if("Y".equals(vo.getIsuse())){
				vo.setIsuse("Y");
			}else{
				vo.setIsuse("N");
			}
			
			entity = codeService.updateCode(vo);
			
		}catch(Exception e){
			entity.setResultMsg(egovMessageSource.getMessage("fail.common.msg"));
    		e.printStackTrace();
    	}		

		return entity;	
	}
	
	/**
	 * 하위코드관리 목록
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="sub_list.do")
	public String selectCode2ListPage(@ModelAttribute("CodeVO") CodeVO vo, ModelMap model) throws Exception {
		model.addAttribute("serchVo",vo);
		return "system/listCode/listcode_sub_list";
	}
	
	/**
	 * 하위 코드관리 Ajax 호출 리턴 Json
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="sub_list_data.do")
	public @ResponseBody JSONObject selectlCode2ListData(@ModelAttribute("CodeVO") CodeVO vo, ModelMap model) throws Exception {		
		
		CodeVO setVo = new CodeVO();		
		setVo.setUpperCd(vo.getUpperCd());
		setVo.setCdLvl(vo.getCdLvl());
		setVo.setCdName(vo.getCdName());
		
		List<CodeVO> list = codeService.selectSubCodeList(setVo);
		return JSONUtil.getListToJSONObject(list); 
	}
	
	/** 코드관리 입력화면
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="sub_insert_page.do")
	public String sys102_insert_page(@ModelAttribute("CodeVO") CodeVO vo, ModelMap model) throws Exception {		
		model.addAttribute("resultView",codeService.selectUpper_cdInfo(vo));
		return "system/listCode/listcode_sub_insert_page";
	}
	
	/** 코드관리 저장
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="sub_insert.do")
	public @ResponseBody ResultCodeUtilVO sys102_insert(@ModelAttribute("CodeVO") CodeVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		ResultCodeUtilVO entity = new ResultCodeUtilVO();
		
		try{	
				UserVO userVO = LoginUtil.getAdminSession(request);
				if(userVO == null){
					userVO = new UserVO();
				}
				 
				vo.setFstId(userVO.getEmpNo());
				vo.setLtId(userVO.getEmpNo());
			
				if("Y".equals(vo.getIsuse())){
					vo.setIsuse("Y");
				}else{
					vo.setIsuse("N");
				}
			entity = codeService.insertSubCode(vo);
	    	
		}catch(Exception e){
			entity.setResultMsg(egovMessageSource.getMessage("fail.common.msg"));
    		e.printStackTrace();
    	}		

		return entity;	
	}
	
	/**하위 코드관리 수정화면
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="sub_update_page.do")
	public String sys101_update_page2(@ModelAttribute("CodeVO") CodeVO vo, ModelMap model) throws Exception {
		
		model.addAttribute("serchVo",vo);
		model.addAttribute("resultView",codeService.selectCodeData(vo));
		
		return "system/listCode/listcode_sub_update_page";
	}
	
	/** 하위 코드관리 삭제
	 * @param vo
	 * @param model
	 * @param request
	 * @param response
	 * @throws Exception
	 */
	@RequestMapping(value="sub_delete.do")
	public @ResponseBody ResultCodeUtilVO deleteCode2(@ModelAttribute("CodeVO") CodeVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {

		ResultCodeUtilVO entity = new ResultCodeUtilVO();
		
		try{			
			entity = codeService.deleteCode(vo);
			
			if("true".equals(entity.getResultCode())){
				entity.setResultMsg(egovMessageSource.getMessage("success.common.delete"));
			}else{
				entity.setResultMsg(egovMessageSource.getMessage("fail.common.delete.upperMenuExist"));
			}
	    	
		}catch(Exception e){
			entity.setResultMsg(egovMessageSource.getMessage("fail.common.delete"));
    		e.printStackTrace();
    	}
		
		return entity;	
	}
	
	/** 하위 코드관리 수정
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="sub_update.do")
	public @ResponseBody ResultCodeUtilVO sys102_update(@ModelAttribute("CodeVO") CodeVO vo, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {		
		ResultCodeUtilVO entity = new ResultCodeUtilVO();
		JSONParser parser = new JSONParser();
		try{				
			UserVO userVO = LoginUtil.getAdminSession(request);
			if(userVO == null){
				userVO = new UserVO();
			}
			
			entity.setResultCode("true");
			
			vo.setLtId(userVO.getEmpNo());
			
			if("Y".equals(vo.getIsuse())){
				vo.setIsuse("Y");
			}else{
				vo.setIsuse("N");
			}
			
			entity = codeService.updateSubCode(vo);
			
		}catch(Exception e){
			entity.setResultMsg(egovMessageSource.getMessage("fail.common.msg"));
    		e.printStackTrace();
    	}		

		return entity;	
	}
	
}
