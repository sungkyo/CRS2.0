package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;

import javax.annotation.Resource;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.system.service.QueryManagerService;
import egovframework.rte.fdl.cmmn.AbstractServiceImpl;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.system.service.impl
 * 파일명 : QueryManagerServiceImpl.java
 * 작성날짜 : 2016. 9. 2.
 * 처리업무 : 
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class QueryManagerServiceImpl extends AbstractServiceImpl implements QueryManagerService {

	@Autowired
	private QueryManagerDAO queryManagerDAO;

	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	
	/**
	 * 조회쿼리 - Header
	 */
	public List<HashMap<String, String>> selectHeaderQuery(String querySelect) throws Exception{
		
		if ( !"".equals(querySelect) ) {
			querySelect = querySelect.toUpperCase().toUpperCase();
		}
		
		if ( querySelect.indexOf("*") > 0 ) {
			HashMap<String, String> queryMap = new HashMap<String, String>();
			
			if (querySelect.indexOf("WHERE") > 0) {
				querySelect = querySelect.substring(0, querySelect.indexOf("WHERE"));
			}
			
			querySelect = querySelect.substring(querySelect.indexOf("FROM"));
			
			queryMap.put("tableName", querySelect.replace("FROM", "").trim());
			return queryManagerDAO.selectHeaderQuery(queryMap);
		} else {
			if (querySelect.indexOf("WHERE") > 0) {
				querySelect = querySelect.substring(0, querySelect.indexOf("WHERE"));
			}
			
			querySelect = querySelect.substring(0, querySelect.indexOf("FROM"));
			querySelect = querySelect.replaceAll("SELECT", "").trim();
			
			String[] headers = querySelect.split(",");
			
			List<HashMap<String,String>> headerList = new ArrayList<HashMap<String,String>>();
			for ( int i=0,len=headers.length; i<len; i++ ) {
				HashMap<String,String> dMap = new HashMap<String,String>();
				
				String headersNm = headers[i];
				String[] headersAs = headersNm.split("\\.");
				
				if ( headersAs.length > 1 ) {
					headersNm = headersAs[1];
				}
				
				dMap.put("COLUMN_NAME", headersNm);
				
				headerList.add(dMap);
			}
			
			return headerList;
		}
	}
	
	/**
	 * 조회쿼리
	 */
	public List<HashMap<String, String>> selectQuery(HashMap<String, String> queryMap) throws Exception{
		if ( null != queryMap.get("queryselect") ) {
			String querySelect = queryMap.get("queryselect").toString();
			
			querySelect = querySelect.replaceAll("&apos;", "'");
			querySelect = querySelect.replaceAll(";", "");
			querySelect = querySelect.replaceAll("&lt", "<");
			querySelect = querySelect.replaceAll("&gt", ">");
			
			queryMap.put("queryselect", querySelect);
		}
		return queryManagerDAO.selectQuery(queryMap);
	}
	
	
	/**
	 * 저장 or 수정 or 삭제 쿼리
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO updateQuery(HashMap<String, String> queryMap)throws Exception{
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");
		
		if ( null != queryMap.get("commitquery") ) {
			String commitQuery = queryMap.get("commitquery").toString();
			
			commitQuery = commitQuery.replaceAll("&apos;", "'");
			commitQuery = commitQuery.replaceAll(";", "");
			
			if ( commitQuery.toUpperCase().startsWith("SELECT") ) {
				resultVo.setResultCode("false");
				resultVo.setResultMsg("조회쿼리는 실행 할 수 없습니다.");
				
				return resultVo;
			}
			
			queryMap.put("commitquery", commitQuery);
		}
		
		queryManagerDAO.updateQuery(queryMap);
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.insert"));

		return resultVo;
	}
	
	/**
	 * 프로시저 실행 쿼리
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO callQuery(HashMap<String, String> queryMap)throws Exception{
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");
		
		if ( null != queryMap.get("queryCall") ) {
			String queryCall = queryMap.get("queryCall").toString();
			
			queryCall = queryCall.replaceAll("&apos;", "'");
			queryCall = queryCall.replaceAll(";", "");
			
			if ( queryCall.toUpperCase().startsWith("SELECT") ) {
				resultVo.setResultCode("false");
				resultVo.setResultMsg("조회쿼리는 실행 할 수 없습니다.");
				
				return resultVo;
			}else if ( queryCall.toUpperCase().startsWith("INSERT") || queryCall.toUpperCase().startsWith("UPDATE") ||queryCall.toUpperCase().startsWith("DELETE") ) {
				resultVo.setResultCode("false");
				resultVo.setResultMsg("INSERT & UPDATE & DELETE쿼리는 실행 할 수 없습니다.");
				
				return resultVo;
			}
			
			queryMap.put("queryCall", queryCall);
		}
		
		queryManagerDAO.callQuery(queryMap);
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg("프로시져가 성공적으로 실행되었습니다.");

		return resultVo;
	}
}