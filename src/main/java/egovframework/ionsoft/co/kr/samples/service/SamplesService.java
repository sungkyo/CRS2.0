package egovframework.ionsoft.co.kr.samples.service;

import java.util.ArrayList;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.samples.service
 * 파일명 : SamplesService.java
 * 작성날짜 : 2017. 10. 26.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface SamplesService {
	

	/**
	 * 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectList(RMap rmap) throws Exception;

	
	/**
	 * 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectData(RMap rmap) throws Exception;


	/**
	 * 등록
	 * @param vo
	 */
	public ResultCodeUtilVO insertData(RMap rmap) throws Exception;
	

	/**
	 * 수정
	 * @param rmap
	 * @throws Exception
	 */
	public ResultCodeUtilVO updateData(RMap rmap) throws Exception;
	

	/**
	 * 삭제
	 * @param rmap
	 * @throws Exception
	 */
	public ResultCodeUtilVO deleteData(RMap rmap) throws Exception;
	
}
