package egovframework.ionsoft.co.kr.system.service;

import java.util.List;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : MenuService.java
 * 작성날짜 : 2016. 6. 1.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface MenuService {
	
	/**
	 * 메뉴 목록
	 * @param 
	 * @return
	 */
	List<MenuVO> selectMenuList(MenuVO setVo)throws Exception;
	
	/**
	 * 메뉴관리 수정
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO updateMenu(MenuVO vo)throws Exception;
	
}
