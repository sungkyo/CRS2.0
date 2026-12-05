package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.List;

import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.cmm.util.*;
import egovframework.ionsoft.co.kr.core.EgovMybatisAbstractDAO;
import egovframework.ionsoft.co.kr.system.service.LoginLogVO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.sys.service.impl
 * 파일명 : LoginLogDAO.java
 * 작성날짜 : 2016. 6. 7.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class LoginLogDAO extends EgovMybatisAbstractDAO{
	/**
	 * 로그인로그관리 목록
	 * @param vo
	 * @return
	 */
	List<LoginLogVO> selectLoginLogList(LoginLogVO setVo) throws Exception{		
		
		List<LoginLogVO> list = selectList("system.selectLoginLogList", setVo);
		
		for (int i=0; i<list.size(); i++) {
			EncryptUtil.decrypt(list.get(i));
		}
		
		return list;
	}

	/**
	 * 로그인로그관리 상세 목록
	 * @param vo
	 * @return
	 */
	List<LoginLogVO> selectLoginLogDetailList(LoginLogVO setVo) throws Exception{
		return selectList("system.selectLoginLogDetailList", setVo);		
	}
	
}
