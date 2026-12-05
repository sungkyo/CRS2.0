package egovframework.ionsoft.co.kr.cmm.exception.handler;

import org.apache.commons.logging.Log;
import org.apache.commons.logging.LogFactory;

import egovframework.rte.fdl.cmmn.exception.handler.ExceptionHandler;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.cmm.exception.handler
 * 파일명 : EgovComOthersExcepHndlr.java
 * 작성날짜 : 2015. 7. 1.
 * 처리업무 : 공통서비스의 exception 처리 클래스
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public class EgovComOthersExcepHndlr implements ExceptionHandler{

	protected Log log = LogFactory.getLog(this.getClass());
	
	@Override
	public void occur(Exception exception, String packageName) {
//    	log.debug(" EgovServiceExceptionHandler run...............");
		log.error(packageName, exception);
    }
}
