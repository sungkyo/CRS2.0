package egovframework.ionsoft.co.kr.ready.service;

import java.util.ArrayList;

import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.ready.service
 * 파일명 : BaseService.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :실사 기본정보 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface BaseService {
	

	/**
	 * 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectBaseList(RMap rmap) throws Exception;

	
	/**
	 * 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectBase(RMap rmap) throws Exception;


	/**
	 * 등록
	 * @param vo
	 */
	public ResultCodeUtilVO insertBase(RMap rmap) throws Exception;
	

	/**
	 * 수정
	 * @param rmap
	 * @throws Exception
	 */
	public ResultCodeUtilVO updateBase(RMap rmap) throws Exception;
	

	/**
	 * 삭제
	 * @param rmap
	 * @throws Exception
	 */
	public ResultCodeUtilVO deleteBase(RMap rmap) throws Exception;
	
	
	/**
	 * 기준금액 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectBaseAmtList(RMap rmap) throws Exception;

}
