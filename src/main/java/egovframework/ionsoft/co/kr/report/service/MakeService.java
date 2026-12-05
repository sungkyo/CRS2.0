package egovframework.ionsoft.co.kr.report.service;


import java.util.ArrayList;

import javax.servlet.http.HttpServletResponse;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.report.service
 * 파일명 : MakeService.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고서 제출 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface MakeService {
	
	/**
	 * 보고서 마감 여부 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectRprtClsnYn(RMap rmap) throws Exception;
	
	/**
	 *  보고서 마감, 마감해제 수정 실행
	 * @param rmap
	 * @throws Exception
	 */
	public ResultCodeUtilVO updateRprtClsnYnData(RMap rmap) throws Exception;

	/**
	 * 보고서 제출 데이타 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectMakeList(RMap rmap) throws Exception;
	
	/**
	 * 보고서 데이터 생성
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ResultCodeUtilVO insertCreateRportData(RMap rmap) throws Exception;
	
	/**
	 * 보고서 다운
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ResultCodeUtilVO makeReport(RMap rmap, HttpServletResponse response) throws Exception;
}