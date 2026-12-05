package egovframework.ionsoft.co.kr.system.service;

import java.util.HashMap;
import java.util.List;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : QueryManagerService.java
 * 작성날짜 : 2016. 9. 2.
 * 처리업무 : 
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.    
 */
public interface QueryManagerService {
	
	/**
	 * 조회쿼리 - Header
	 * @param 
	 * @return
	 */					
	public List<HashMap<String, String>> selectHeaderQuery(String querySelect) throws Exception;
	
	/**
	 * 조회쿼리
	 * @param 
	 * @return
	 */					
	public List<HashMap<String, String>> selectQuery(HashMap<String, String> queryMap) throws Exception;
	
	/**
	 *  저장 or 수정 or 삭제 쿼리
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO updateQuery(HashMap<String, String> queryMap)throws Exception;
	
	/**
	 *  프로시저 실행 쿼리
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO callQuery(HashMap<String, String> queryMap)throws Exception;
}