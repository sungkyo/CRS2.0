package egovframework.ionsoft.co.kr.cmm.exception.handler;

import org.apache.commons.logging.Log;
import org.apache.commons.logging.LogFactory;

import egovframework.rte.fdl.cmmn.exception.handler.ExceptionHandler;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.cmm.exception.handler
 * 파일명 : EgovComExcepHndlr.java
 * 작성날짜 : 2015. 7. 1.
 * 처리업무 : 공통서비스의 exception 처리 클래스
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public class EgovComExcepHndlr implements ExceptionHandler{

	protected Log log = LogFactory.getLog(this.getClass());
	
	@Override
	public void occur(Exception ex, String packageName) {
		log.debug(" EgovServiceExceptionHandler run...............");
		try{
//			mailSender.send(ex, packageName);
//		    log.debug(" sending a alert mail  is completed ");
		    log.error(packageName, ex);
		}catch (Exception e){
//			e.printStackTrace();
			log.fatal(packageName, ex);// 2011.10.10 보안점검 후속조치
//		    throw new RuntimeException(ex);	
		}
	}
}
