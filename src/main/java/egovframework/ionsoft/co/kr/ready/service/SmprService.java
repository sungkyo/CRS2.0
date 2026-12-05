package egovframework.ionsoft.co.kr.ready.service;

import java.util.ArrayList;

import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.ready.service
 * 파일명 : SmprService.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :동일고객 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface SmprService {



	
	/**
	 * 동일인 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectSmpr(RMap rmap) throws Exception;

	/**
	 * 동일인목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectSmprList(RMap rmap) throws Exception;
	
	
	/**
	 * 동일인 추정목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectSmprAsmList(RMap rmap) throws Exception;
	
	
	/**
	 * 동일인 추가가능 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectSmprTargetList(RMap rmap) throws Exception;
	
	
	/**
	 * 동일인 등록
	 * @param vo
	 */
	public ResultCodeUtilVO insertSmpr(RMap rmap) throws Exception;


	/**
	 * 승인상태 수정
	 * @param vo
	 */
	public ResultCodeUtilVO updateSmpr(RMap rmap) throws Exception;


	/**
	 * 대표고객번호 수정
	 * @param vo
	 */
	public ResultCodeUtilVO updateSmprBsCustNo(RMap rmap) throws Exception;
}
