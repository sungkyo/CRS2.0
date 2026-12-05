package egovframework.ionsoft.co.kr.ready.service;

import java.util.ArrayList;

import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.ready.service
 * 파일명 : PrdService.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고조약별 상품 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface PrdService {



	/**
	 * 보고조약별 상품목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectPrdList(RMap rmap) throws Exception;
	

	/**
	 * 수정
	 * @param rmap
	 * @throws Exception
	 */
	public ResultCodeUtilVO updatePrdRprtYn(RMap rmap) throws Exception;
}
