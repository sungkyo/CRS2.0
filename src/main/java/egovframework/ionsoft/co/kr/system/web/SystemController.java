package egovframework.ionsoft.co.kr.system.web;

import org.apache.log4j.Logger;
import org.json.simple.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.ionsoft.co.kr.cmm.util.JSONUtil;
import egovframework.ionsoft.co.kr.system.service.SystemService;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.web
 * 파일명 : SystemController.java
 * 작성날짜 : 2016. 6. 1.
 * 처리업무 : 시스템관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Controller
@RequestMapping("/system/")
public class SystemController {
	private Logger log = Logger.getLogger(this.getClass());
	
	@Autowired
	private SystemService systemService;
	
	/**
	 * 공통코드
	 */
	@RequestMapping(value="listCode/main.do")
	public String main(@RequestParam(required=false)String codeVal, ModelMap model) throws Exception {
		log.debug("comCode List : " + codeVal);
		return "system/main";
	}

}
