package egovframework.ionsoft.co.kr.due.service;

import java.util.ArrayList;

import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;

/**************************************************************************************************
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.due.service
 * 파일명 : DueService.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :본인확인서 관리
 * 수정내용 :                                               
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 * ************************************************************************************************
 *  * ************************************************************************************************
 *  * ************************************************************************************************
 *  * ************************************************************************************************
 *  * ************************************************************************************************
 *  * ************************************************************************************************
 *  * ***********************************************************************************************
 *  * ***********************************************************************************************
 *  * ***********************************************************************************************
 *  * ***********************************************************************************************
 *  * ***********************************************************************************************
 *  * ***********************************************************************************************
 *  * ***********************************************************************************************
 *  * ***********************************************************************************************
 *  * ***********************************************************************************************
 *  * ***********************************************************************************************
 *  * ***********************************************************************************************
 *  * ***********************************************************************************************
 *  * ***********************************************************************************************
 *      
 */
@Repository
public interface DueService {
	
	/**
	 * 고객번호(계좌번호를 가지고 조회)
	 * @param rmap
	 * @return                                                       
	 * @throws Exception
	 */
	public DMap selectCustNo(RMap rmap) throws Exception;

	
	/**
	 * 고객 정보(기본 정보)
	 * @param rmap
	 * @return                            
	 * @throws Exception
	 */
	public DMap selectCustInfo(RMap rmap) throws Exception;

	/**
	 * 개인본인확인서 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectPsnrDue(RMap rmap) throws Exception;

	/**
	 * 개인본인 확인서 등록
	 * @param vo
	 */
	public ResultCodeUtilVO insertPsnrDue(RMap rmap) throws Exception;
	
	/**
	 * 개인본인 확인서 수정
	 * @param rmap                        
	 * @throws Exception
	 */
	public ResultCodeUtilVO updatePsnrDue(RMap rmap) throws Exception;
	
	
	/**
	 * 법인본인 확인서 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectCropDue(RMap rmap) throws Exception;

	
	/**
	 * 법인본인확인서 등록
	 * @param vo
	 */
	public ResultCodeUtilVO insertCropDue(RMap rmap) throws Exception;

	/**
	 * 법인본인확인서 수정
	 * @param rmap
	 * @throws Exception
	 */
	public ResultCodeUtilVO updateCropDue(RMap rmap) throws Exception;
	

	/**
	 * 법인 실질적 지배자 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectCropDueList(RMap rmap) throws Exception;


	/**
	 * 조세 목적상 거주지 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectCntryDueList(RMap rmap) throws Exception;
}
