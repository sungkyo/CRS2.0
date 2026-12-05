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
import egovframework.ionsoft.co.kr.cmm.util.DateUtil;
import egovframework.ionsoft.co.kr.core.*;
import egovframework.ionsoft.co.kr.system.service.*;


/**
* 프로젝트명 : capital_aml
* 패키지명 : egovframework.ionsoft.co.kr.system.web
* 파일명 : PerDataController.java
* 작성날짜 : 2016. 5. 27.
* 처리업무 : System > 개인정보조회이력관리 Controller
* 수정내용 :
 
* Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.    
*/

@Controller
@RequestMapping("/system/listPerDataLog/")
public class PerDataLogController {

	private Logger log = Logger.getLogger(this.getClass());
	
	@Autowired
	private PerDataLogService perdatalogService;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
		
	/**
	 * 개인정보조회이력관리 목록
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list.do")
	public String selectPerDataLogListPage(@ModelAttribute("PerDataLogVO") PerDataLogVO vo, ModelMap model) throws Exception {
		String fromDt = DateUtil.getDate(0);
		String toDt   = DateUtil.getDate(0);
		
		vo.setFromDt(fromDt);
		vo.setToDt(toDt);
		
		model.addAttribute("serchVo",vo);		
		return "system/listPerDataLog/listperdatalog_list";
	}
	
	/**
	 * 개인정보조회이력관리 Ajax 호출 리턴 Json
	 * @param vo
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="list_data.do")
	public @ResponseBody JSONObject selectPerDataLogListData(@ModelAttribute("PerDataLogVO") PerDataLogVO vo, Pagination pagination, ModelMap model) throws Exception {
		
		int scale		= EgovNumberUtil.getInt(EgovProperties.getPathProperty("page.20.scale"));
		long page = 0;
		long rownum = 0;
		long totalPages = 0;
		
		pagination.setPageSize(scale);
		
		PerDataLogVO setVo = new PerDataLogVO();		
		setVo.setFromDt(EgovStringUtil.replace(vo.getFromDt(), "-", ""));
		setVo.setToDt(EgovStringUtil.replace(vo.getToDt(), "-", ""));
		setVo.setEmpNm(vo.getEmpNm());
		setVo.setPagination(pagination);
		
		List<PerDataLogVO> list = perdatalogService.selectPerDataLogList(setVo);
		
		if(list != null && list.size() > 0){
			PerDataLogVO entity = list.get(0);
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
