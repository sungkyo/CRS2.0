package egovframework.ionsoft.co.kr.system.service;

import java.util.List;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : CodeService.java
 * 작성날짜 : 2016. 3. 15.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface CodeService {
	
	/**
	 * 코드관리 목록
	 * @param 
	 * @return
	 */
	List<CodeVO> selectCodeList(CodeVO setVo)throws Exception;
	
	/**
	 * 코드관리 저장
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO insertCode(CodeVO vo)throws Exception;
	
	/**
	 * 코드관리 상세정보
	 * @param 
	 * @return
	 */
	CodeVO selectCodeData(CodeVO vo)throws Exception;
	
	/**
	 * 코드관리 수정
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO updateCode(CodeVO vo)throws Exception;
	
	/**
	 * 코드관리 삭제
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO deleteCode(CodeVO vo)throws Exception;
	
	/**
	 * 하위 코드관리 목록
	 * @param 
	 * @return
	 */
	List<CodeVO> selectSubCodeList(CodeVO setVo)throws Exception;
	
	/**
	 * 상위코드 정보
	 * @param 
	 * @return
	 */
	CodeVO selectUpper_cdInfo(CodeVO vo)throws Exception;
	
	/**
	 * 하위코드관리 저장
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO insertSubCode(CodeVO vo)throws Exception;
	
	/**
	 * 하위코드관리 수정
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO updateSubCode(CodeVO vo)throws Exception;
	
}
