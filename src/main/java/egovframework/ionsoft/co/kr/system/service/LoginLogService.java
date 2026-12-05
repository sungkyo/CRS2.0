package egovframework.ionsoft.co.kr.system.service;

import java.util.List;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : .LoginLogService.java
 * 작성날짜 : 2016. 6. 7.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface LoginLogService {
	
	/**
	 * 로그인로그관리 목록
	 * @param 
	 * @return
	 */
	List<LoginLogVO> selectLoginLogList(LoginLogVO setVo)throws Exception;
	
	/**
	 * 로그인로그관리 상세 목록
	 * @param 
	 * @return
	 */
	List<LoginLogVO> selectLoginLogDetailList(LoginLogVO setVo)throws Exception;
		
}
