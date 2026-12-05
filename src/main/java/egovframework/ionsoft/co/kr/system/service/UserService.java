package egovframework.ionsoft.co.kr.system.service;

import java.util.List;

import org.json.simple.*;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : UserService.java
 * 작성날짜 : 2016. 8. 11.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface UserService {
	
	/**
	 * 사용자 등록 관리 목록
	 * @param 
	 * @return
	 */
	List<UserVO> selectUserListData(UserVO setVo)throws Exception;
	
	/**
	 * 사용자 등록 관리 사원 조회
	 * @param 
	 * @return
	 */
	List<UserVO> selectEmpData(UserVO setVo)throws Exception;

	/**
	 * 사용자 등록 관리 등록
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO insertUser(UserVO vo)throws Exception;

	/**
	 * 사용자 등록 관리 삭제
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO deleteUser(UserVO vo)throws Exception;
	
	/**
	 * 사용자등록관리 수정 데이터
	 * @param 
	 * @return
	 */			
	public JSONObject selectUserData(UserVO vo) throws Exception;	
	
	/**
	 * 사용자 등록 관리 수정
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO updateUser(UserVO vo)throws Exception;
	
}
