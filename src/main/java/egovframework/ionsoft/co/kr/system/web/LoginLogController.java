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
import egovframework.ionsoft.co.kr.core.EgovNumberUtil;
import egovframework.ionsoft.co.kr.core.EgovProperties;
import egovframework.ionsoft.co.kr.core.Pagination;
import egovframework.ionsoft.co.kr.cmm.LoginUtil;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.JSONUtil;
import egovframework.ionsoft.co.kr.system.service.UserVO;
import egovframework.ionsoft.co.kr.system.service.LoginLogService;
import egovframework.ionsoft.co.kr.system.service.LoginLogVO;


/**
* 프로젝트명 : capital_aml
* 패키지명 : egovframework.ionsoft.co.kr.system.web
* 파일명 : LoginLogController.java
* 작성날짜 : 2016. 6. 7.
* 처리업무 : System > 로그인로그관리 Controller
* 수정내용 :
 
* Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.    
*/

@Controller
@RequestMapping("/system/listLoginLog/")
public class LoginLogController {

	private Logger log = Logger.getLogger(this.getClass());
	
	@Autowired
	private LoginLogService loginlogService;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
		
	/**
	 * 로그인로그관리 목록
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list.do")
	public String selectLoginLogListPage(@ModelAttribute("LoginLogVO") LoginLogVO vo, ModelMap model) throws Exception {
		model.addAttribute("serchVo",vo);
		return "system/listLoginLog/listloginlog_list";		
	}
	
	/**
	 * 로그인로그관리 Ajax 호출 리턴 Json
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list_data.do")
	public @ResponseBody JSONObject selectLoginLogListData(@ModelAttribute("LoginLogVO") LoginLogVO vo, Pagination pagination, ModelMap model) throws Exception {
		
		int scale		= EgovNumberUtil.getInt(EgovProperties.getPathProperty("page.20.scale"));
		long page = 0;
		long rownum = 0;
		long totalPages = 0;
		
		pagination.setPageSize(scale);
		
		
		LoginLogVO setVo = new LoginLogVO();				
		setVo.setEmpNm(vo.getEmpNm());
		setVo.setPagination(pagination);
		
		List<LoginLogVO> list = loginlogService.selectLoginLogList(setVo);
		
		if(list != null && list.size() > 0){
			LoginLogVO entity = list.get(0);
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
	
	/**
	 * 로그인로그관리 상세 목록
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list_detail.do")
	public String selectLoginLogDetailListPage(@ModelAttribute("LoginLogVO") LoginLogVO vo, ModelMap model) throws Exception {
		model.addAttribute("serchVo",vo);
		return "system/listLoginLog/listloginlog_list_detail";
	}
	
	/**
	 * 로그인로그관리 상세 Ajax 호출 리턴 Json
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list_detail_data.do")
	public @ResponseBody JSONObject selectLoginLogDetailListData(@ModelAttribute("LoginLogVO") LoginLogVO vo, Pagination pagination, ModelMap model) throws Exception {		
		
		int scale		= EgovNumberUtil.getInt(EgovProperties.getPathProperty("page.default.scale"));
		long page = 0;
		long rownum = 0;
		long totalPages = 0;
		
		pagination.setPageSize(scale);
		
		LoginLogVO setVo = new LoginLogVO();	
		setVo.setEmpNo(vo.getEmpNo());
		setVo.setPagination(pagination);
		
		List<LoginLogVO> list = loginlogService.selectLoginLogDetailList(setVo);
		
		if(list != null && list.size() > 0){
			LoginLogVO entity = list.get(0);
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
	
}
