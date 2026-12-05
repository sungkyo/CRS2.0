package egovframework.ionsoft.co.kr.ready.service;

import java.util.ArrayList;

import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.ready.service
 * 파일명 : CntryService.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고조약별 국가 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface CntryService {
	

	/**
	 * 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectCntryList(RMap rmap) throws Exception;

	
	/**
	 * 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectCntry(RMap rmap) throws Exception;


	/**
	 * 등록
	 * @param vo
	 */
	public ResultCodeUtilVO insertCntry(RMap rmap) throws Exception;
	

	/**
	 * 수정
	 * @param rmap
	 * @throws Exception
	 */
	public ResultCodeUtilVO updateCntry(RMap rmap) throws Exception;
	

	/**
	 * 삭제
	 * @param rmap
	 * @throws Exception
	 */
	public ResultCodeUtilVO deleteCntry(RMap rmap) throws Exception;
}
