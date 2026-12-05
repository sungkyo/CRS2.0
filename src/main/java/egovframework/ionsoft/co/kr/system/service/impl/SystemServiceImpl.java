package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.List;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;

import net.sf.ehcache.Cache;
import net.sf.ehcache.CacheManager;

import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.cache.annotation.EnableCaching;
import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.LoginUtil;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.core.Constants;
import egovframework.ionsoft.co.kr.system.service.ConnectionLogVO;
import egovframework.ionsoft.co.kr.system.service.CustLogVO;
import egovframework.ionsoft.co.kr.system.service.MenuAutrVO;
import egovframework.ionsoft.co.kr.system.service.SystemService;
import egovframework.ionsoft.co.kr.system.service.UserVO;
import egovframework.rte.fdl.cmmn.AbstractServiceImpl;

/********************************************************
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service.impl
 * 파일명 : SystemServiceImpl.java
 * 작성날짜 : 2016. 6. 1.
 * 처리업무 :
 * 수정내용 :
 ********************************************************
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service("SystemService")
@EnableCaching
public class SystemServiceImpl extends AbstractServiceImpl implements SystemService {
	@Autowired
	private SystemDAO systemDAO;
	
	@Autowired
	private CacheManager cacheManager;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	/* (non-Javadoc)
	 * @see egovframework.ionsoft.co.kr.system.service.SystemService#selectUsrAuthList()
	 */
	@Override
	public List<UserVO> selectUsrAuthList() throws Exception {
		return systemDAO.selectUsrAuthList();
	}

	/* (non-Javadoc)
	 * @see egovframework.ionsoft.co.kr.system.service.SystemService#selectUser(egovframework.ionsoft.co.kr.system.service.UserVO)
	 */
	@Override
	public UserVO selectUser(UserVO userVO) throws Exception {
		return systemDAO.selectUser(userVO);
	}
	
	/* (non-Javadoc)
	 * @see egovframework.ionsoft.co.kr.system.service.SystemService#selectUser(egovframework.ionsoft.co.kr.system.service.UserVO)
	 */
	@Override
	public UserVO selectUser(UserVO userVO, CustLogVO custLogVO) throws Exception {
		return systemDAO.selectUser(userVO, custLogVO);
	}
	
	/**
	 * 권한그룹별 메뉴 권한 정보
	 * @param 
	 * @return List<UserVO>
	 */
	@Override
	@Cacheable("auth")
	public List<MenuAutrVO> selectUsrAuthListAll() throws Exception {
		return systemDAO.selectUsrAuthListAll();
	}
	
	/**
	 * 접속 로그 저장
	 * @param 
	 * @return ConnectionLogVO
	 */
	public int insertConnectionLog(ConnectionLogVO connectionLogVO) throws Exception {
		return systemDAO.insertConnectionLog(connectionLogVO);
	}

	/**
	 * SSO 처리
	 * @param 
	 * @return
	 */					
	public UserVO loginSSO(HttpServletRequest request, String userId) throws Exception{
		UserVO userVO = new UserVO();
		userVO.setEmpNo(userId);
		
		UserVO userVO1 = systemDAO.selectUserById(userVO);
		
		return userVO1;
	}
	
	/**
	 * 메뉴 여부 체크
	 * @param 
	 * @return ConnectionLogVO
	 */
	public String selectMenuCheck(MenuAutrVO vo) throws Exception {
		return systemDAO.selectMenuCheck(vo);
	}
	
	/**
	 * 메뉴 권한 체크
	 * @param 
	 * @return ConnectionLogVO
	 */
	public String selectMenuAuthCheck(MenuAutrVO vo) throws Exception {
		return systemDAO.selectMenuAuthCheck(vo);
	}
	
	/**
	 * 메인 데이터
	 */
	@Override
	public DMap selectMainData(RMap rmap) throws Exception {
		
		return systemDAO.selectMainData(rmap);
		
	}
	/**
	 * 삭제로직 분리 2020.11.11
	 */	
	@Override
	public int deleteMainData(RMap rmap) throws Exception {
		 
		return systemDAO.deleteTB_BATCH_MAIN_DT(rmap); 
	}
	/**
	 * INSERT로직 2020.11.11
	 */
	@Override
	public int insertMainData(RMap rmap) throws Exception {
		 
		return systemDAO.insertTB_BATCH_MAIN_DT(rmap); 
	}

	@Override
	public List<DMap> selectLoginLogList(RMap rmap) throws Exception {
		return systemDAO.selectLoginLogList(rmap);
	}

	@Override
	public List<DMap> selectLoginLogDetailList(RMap rmap) throws Exception {
		return systemDAO.selectLoginLogDetailList(rmap);
	}
}
