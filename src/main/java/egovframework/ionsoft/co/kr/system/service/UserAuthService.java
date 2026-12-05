package egovframework.ionsoft.co.kr.system.service;

import java.util.List;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : UserAuthService.java
 * 작성날짜 : 2016. 6. 13.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface UserAuthService {
	
	/**
	 * 사용자 권한 관리 목록
	 * @param 
	 * @return
	 */
	List<UserAuthVO> selectUserAuthList(UserAuthVO setVo)throws Exception;
	
	/**
	 * 사용자 권한 관리 등록페이지 목록
	 * @param 
	 * @return
	 */
	List<UserAuthVO> insertUserAuthList(UserAuthVO setVo)throws Exception;

	/**
	 * 사용자 권한 관리 등록
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO insertUserAuth(UserAuthVO vo)throws Exception;
	
	/**
	 * 사용자 권한 관리 삭제
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO deleteUserAuth(UserAuthVO vo)throws Exception;
}
