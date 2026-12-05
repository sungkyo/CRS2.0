package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.List;

import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.cmm.util.*;
import egovframework.ionsoft.co.kr.core.EgovMybatisAbstractDAO;
import egovframework.ionsoft.co.kr.system.service.UserVO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service.impl
 * 파일명 : UserDAO.java
 * 작성날짜 : 2016. 8. 11.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class UserDAO extends EgovMybatisAbstractDAO{
	/**
	 * 사용자등록관리 목록
	 * @param vo
	 * @return
	 */
	@SuppressWarnings("unchecked")
	List<UserVO> selectUserListData(UserVO setVo) throws Exception{
		
		List<UserVO> list = selectList("system.selectUserListData", setVo);
		
		for (int i=0; i<list.size(); i++) {
			EncryptUtil.decrypt(list.get(i));
		}
		
		return list;
	}

	/**
	 * 사용자등록관리 등록페이지 목록
	 * @param vo
	 * @return
	 */
	@SuppressWarnings("unchecked")
	List<UserVO> selectEmpData(UserVO setVo) throws Exception{
		List<UserVO> list = selectList("system.selectEmpData", setVo);
		
		for (int i=0; i<list.size(); i++) {
			EncryptUtil.decrypt(list.get(i));
		}
		
		return list;
	}
	
	/**
	 * 사용자등록관리 등록여부
	 * @param vo
	 */
	public int selectEmpnoCnt(UserVO vo) throws Exception{		
		return selectOne("system.selectEmpnoCnt", vo);
	}
	
	/**
	 * 사용자등록관리 등록
	 * @param vo
	 */
	public void insertUser(UserVO vo) throws Exception{
		EncryptUtil.encrypt(vo);
		insert("system.insertUser", vo);
	}
	
	/**
	 * 사용자등록관리 삭제
	 * @param vo
	 */
	public void deleteUser(UserVO vo) throws Exception{		
		delete("system.deleteUser", vo);
	}
	
	/**
	 * 사용자등록관리 - 사용자권한 삭제
	 * @param vo
	 */
	public void deleteUserAuthAll(UserVO vo) throws Exception{		
		delete("system.deleteUserAuthAll", vo);
	}
	
	/**
	 * 사용자등록관리 수정 데이터
	 * @param vo
	 * @return
	 */
	public UserVO selectUserData(UserVO setVo) throws Exception{
		UserVO vo = selectOne("system.selectUserData", setVo);
		EncryptUtil.decrypt(vo);
		return vo;
	}
	
	/**
	 * 사용자등록관리 수정
	 * @param vo
	 */
	public void updateUser(UserVO vo) throws Exception{
		EncryptUtil.encrypt(vo);
		insert("system.updateUser", vo);
	}
}