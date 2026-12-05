package egovframework.ionsoft.co.kr.report.service;


import java.util.ArrayList;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.report.service
 * 파일명 : ExpCorpService.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고예외법인 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface ExpCorpService {

	
	/**
	 * 보고(개인) 데이타 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectPsnrList(RMap rmap) throws Exception;
	
	/**
	 * 보고(법인) 데이타 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectCorpList(RMap rmap) throws Exception;
	
	/**
	 * 보고(개인) 제외여부 수정
	 * @param rmap
	 * @throws Exception
	 */
	public ResultCodeUtilVO updatePsnrData(RMap rmap) throws Exception;
	
	/**
	 * 보고(법인) 제외여부 수정
	 * @param rmap
	 * @throws Exception
	 */
	public ResultCodeUtilVO updateCorpData(RMap rmap) throws Exception;
}