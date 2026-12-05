package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.List;

import javax.annotation.*;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.*;
import egovframework.ionsoft.co.kr.system.service.*;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.system.service.LoginLogService;
import egovframework.ionsoft.co.kr.system.service.LoginLogVO;
import egovframework.rte.fdl.cmmn.AbstractServiceImpl;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service.impl
 * 파일명 : LoginLogServiceImpl.java
 * 작성날짜 : 2016. 6. 7.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class LoginLogServiceImpl extends AbstractServiceImpl implements LoginLogService {

	@Autowired
	private LoginLogDAO loginlogDAO;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	/**
	 * 로그인로그관리 목록
	 * @param vo(brchcd,athr_cd,bat_yn,usr_nm)
	 * @return
	 */
	public List<LoginLogVO> selectLoginLogList(LoginLogVO setVo)throws Exception{
		return loginlogDAO.selectLoginLogList(setVo);
	}

	/**
	 * 로그인로그관리 상세 목록
	 * @param vo(brchcd,athr_cd,bat_yn,usr_nm)
	 * @return
	 */
	public List<LoginLogVO> selectLoginLogDetailList(LoginLogVO setVo)throws Exception{
		return loginlogDAO.selectLoginLogDetailList(setVo);
	}
		
}
