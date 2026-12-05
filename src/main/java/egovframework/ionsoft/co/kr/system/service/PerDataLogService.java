package egovframework.ionsoft.co.kr.system.service;

import java.util.List;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : .PerDataLogService.java
 * 작성날짜 : 2016. 6. 7.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface PerDataLogService {
	
	/**
	 * 개인정보조회이력관리 목록
	 * @param 
	 * @return
	 */
	List<PerDataLogVO> selectPerDataLogList(PerDataLogVO setVo)throws Exception;


		
}
