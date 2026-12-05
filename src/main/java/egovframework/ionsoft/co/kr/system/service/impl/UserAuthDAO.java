package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.List;

import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.core.EgovMybatisAbstractDAO;
import egovframework.ionsoft.co.kr.system.service.*;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service.impl
 * 파일명 : UserAuthDAO.java
 * 작성날짜 : 2016. 6. 13.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class UserAuthDAO extends EgovMybatisAbstractDAO{
	/**
	 * 사용자권한관리 목록
	 * @param vo
	 * @return
	 */
	List<UserAuthVO> selectUserAuthList(UserAuthVO setVo) throws Exception{
		return selectList("system.selectUserAuthList", setVo);
	}

	/**
	 * 사용자권한관리 등록페이지 목록
	 * @param vo
	 * @return
	 */
	List<UserAuthVO> insertUserAuthList(UserAuthVO setVo) throws Exception{
		return selectList("system.insertUserAuthList", setVo);
	}
	
	/**
	 * 사용자권한관리 수정
	 * @param vo
	 */
	public void insertUserAuth(UserAuthVO vo) throws Exception{		
		insert("system.insertUserAuth", vo);
	}
	
	/**
	 * 사용자권한관리 삭제
	 * @param vo
	 */
	public void deleteUserAuth(UserAuthVO vo) throws Exception{		
		delete("system.deleteUserAuth", vo);
	}
}
