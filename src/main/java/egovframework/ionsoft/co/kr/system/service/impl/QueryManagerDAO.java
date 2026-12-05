package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.HashMap;
import java.util.List;

import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.core.EgovMybatisAbstractDAO;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.system.service.impl
 * 파일명 : QueryManagerDAO.java
 * 작성날짜 : 2017. 7. 8.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class QueryManagerDAO extends EgovMybatisAbstractDAO{
	
	/**
	 * 조회쿼리 - header
	 * @param 
	 * @return
	 */					
	@SuppressWarnings("unchecked")
	public List<HashMap<String, String>> selectHeaderQuery(HashMap<String, String> queryMap) throws Exception{
		return selectList("system.selectHeaderQuery", queryMap);
	}
	
	/**
	 * 조회쿼리
	 * @param 
	 * @return
	 */					
	@SuppressWarnings("unchecked")
	public List<HashMap<String, String>> selectQuery(HashMap<String, String> queryMap) throws Exception{
		return selectList("system.selectQuery", queryMap);
	}
	
	/**
	 * 저장 or 수정 쿼리
	 * @param vo
	 */
	public void updateQuery(HashMap<String, String> queryMap) throws Exception{
		update("system.updateQuery", queryMap);
	}
	
	/**
	 * 프로시저 실행 쿼리
	 * @param vo
	 */	
	public void callQuery(HashMap<String, String> queryMap){
		insert("system.callQuery", queryMap);
	}
}