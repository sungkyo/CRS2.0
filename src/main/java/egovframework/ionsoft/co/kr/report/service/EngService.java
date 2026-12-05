package egovframework.ionsoft.co.kr.report.service;


import java.util.ArrayList;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.report.service
 * 파일명 : EngService.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고고객 영문정보 입력 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface EngService {



	/**
	 * 보고(개인) 영문 데이타 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectEngPsnrList(RMap rmap) throws Exception;
	
	/**
	 * 보고(법인) 영문 데이타 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectEngCorpList(RMap rmap) throws Exception;
	
	/**
	 * 보고(개인) 영문 데이타 수정 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectEngPsnr(RMap rmap) throws Exception;
	
	/**
	 * 보고(법인) 영문 데이타 수정 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectEngCorp(RMap rmap) throws Exception;
	
	/**
	 * 보고(개인) 영문 데이타 수정 실행
	 * @param rmap
	 * @throws Exception
	 */
	public ResultCodeUtilVO updateEngPsnrData(RMap rmap) throws Exception;
	
	/**
	 * 보고(법인) 영문 데이타 수정 실행
	 * @param rmap
	 * @throws Exception
	 */
	public ResultCodeUtilVO updateEngCorpData(RMap rmap) throws Exception;

	/**
	 * 보고현황(계좌) 2020.06.15
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectRptSts(RMap rmap) throws Exception;
	/**
	 * 보고(개인/법인) 영문 주소 수정 실행  2020.06.15
	 * @param rmap
	 * @throws Exception
	 */
	public ResultCodeUtilVO updateOSA_ADR(RMap rmap) throws Exception;
	/**
	 * 보고서번호 저장  2020.06.15
	 * @param rmap
	 * @throws Exception
	 */
	public ResultCodeUtilVO updateMSG_NO(RMap rmap) throws Exception;
	/**
	 * 보고번호, 보고 문서번호, 계좌식별번호, 수정계좌식별번호
	 * @param rmap
	 * @returnselectXMLValidationCheck
	 * @throws Exception
	 */
	public DMap selectXmlDoc(RMap rmap) throws Exception;
	/**
	 * 보고번호, 보고 문서번호, 계좌식별번호, 수정계좌식별번호
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectXMLValidationCheck(RMap rmap) throws Exception;
}