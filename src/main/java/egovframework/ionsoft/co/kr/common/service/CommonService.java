package egovframework.ionsoft.co.kr.common.service;

import java.util.ArrayList;
import java.util.List;

import org.json.simple.JSONObject;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : winners.com.common.service
 * 파일명 : CommonService.java
 * 작성날짜 : 2016. 5. 30.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface CommonService {
	
	/**공통코드 리스트*/
	public List<CommonVO> selectComCodeList(CommonVO vo) throws Exception;

	/** 권한코드 */
	public List<CommonVO> selectAuthAXList() throws Exception;
	
	/** 지점코드 */
	public List<CommonVO> selectBrchAXList() throws Exception;
	
	/** 보고년월 */
	public List<CommonVO> selectRptYmAXList() throws Exception;

	/** 국가코드 검색 */					
	public List<CommonVO> selectNationList(CommonVO vo) throws Exception;
	
	/** 고객 검색 */					
	public ArrayList<DMap> selectCustList(RMap rmap) throws Exception;
	
	/** 고객 검색 */					
	public ArrayList<DMap> selectEmpList(RMap rmap) throws Exception;
	
	/** 국가번호 조회 */
	public List<CommonVO> selectNationNumList(CommonVO vo) throws Exception;

	/**우편번호 시도 조회*/
	public JSONObject searchPostSidoData(CommonVO vo) throws Exception;
	
	/**우편번호 조회*/
	public JSONObject searchPostData(CommonVO vo) throws Exception;
	/**
	 * 우편번호 조회2 
	 * 우편번호와 상세주소로 우편번호를 찾는다. 2020.06.15
	 * */
	public JSONObject searchPostData2(CommonVO vo) throws Exception;
	

    /** SMS or EMAL 발송대상자 List */
    List<CommonVO> selectSMSendList(CommonVO vo) throws Exception;
    
    /** SMS 발송 */
    public ResultCodeUtilVO smsSend(CommonVO vo)throws Exception;
    
    /** EMAIL 발송 */
    public ResultCodeUtilVO mailSend(CommonVO vo)throws Exception;
    
    /** SMS 발송이력 리스트 */
    List<CommonVO> smsHistoryListData(CommonVO vo) throws Exception;
    
    /** 메일 발송이력 리스트 */
    List<CommonVO> mailHistoryListData(CommonVO vo) throws Exception;
    
    /** 동명이인 조회 */
	public int searchNm(RMap rmap) throws Exception;

}