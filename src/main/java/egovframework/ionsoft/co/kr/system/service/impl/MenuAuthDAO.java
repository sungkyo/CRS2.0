package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.List;

import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.core.EgovMybatisAbstractDAO;
import egovframework.ionsoft.co.kr.system.service.MenuAuthVO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service.impl
 * 파일명 : MenuAuthDAO.java
 * 작성날짜 : 2016. 5. 27.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class MenuAuthDAO extends EgovMybatisAbstractDAO{
	/**
	 * 메뉴권한관리 목록
	 * @param vo
	 * @return
	 */
	List<MenuAuthVO> selectMenuAuthList(MenuAuthVO setVo) throws Exception{
		return selectList("system.selectMenuAuthList", setVo);
	}

	/**
	 * 메뉴권한관리 수정
	 * @param vo
	 */
	public void updateMenuAuth(MenuAuthVO vo) throws Exception{
		update("system.updateMenuAuth", vo);
	}
	
}
