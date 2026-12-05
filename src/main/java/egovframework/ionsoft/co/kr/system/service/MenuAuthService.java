package egovframework.ionsoft.co.kr.system.service;

import java.util.List;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : MenuAuthService.java
 * 작성날짜 : 2016. 6. 1.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface MenuAuthService {
	
	/**
	 * 메뉴권한관리 목록
	 * @param 
	 * @return
	 */
	List<MenuAuthVO> selectMenuAuthList(MenuAuthVO setVo)throws Exception;
	
	/**
	 * 메뉴권한관리 수정
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO updateMenuAuth(MenuAuthVO vo)throws Exception;
	
}
