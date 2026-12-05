package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.ArrayList;
import java.util.List;

import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.core.EgovMybatisAbstractDAO;
import egovframework.ionsoft.co.kr.system.service.ConnectionLogVO;
import egovframework.ionsoft.co.kr.system.service.CustLogVO;
import egovframework.ionsoft.co.kr.system.service.MenuAutrVO;
import egovframework.ionsoft.co.kr.system.service.UserVO;

/**********************************************************
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.common.service.impl
 * 파일명 : SystemDAO.java
 * 작성날짜 : 2016. 6. 1.
 * 처리업무 :
 * 수정내용 :
 **********************************************************
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.
 */
@Repository
@SuppressWarnings("unchecked")
public class SystemDAO extends EgovMybatisAbstractDAO {
	
	
	/**
	 * 사용자 조회
	 * @param 
	 * @return
	 */					
	public UserVO selectUser(UserVO userVO) throws Exception{
		return (UserVO)selectOne("system.selectUser", userVO);
	}
	
	/**
	 * 사용자 조회
	 * @param 
	 * @return
	 */					
	public UserVO selectUser(UserVO userVO, CustLogVO custLogVO) throws Exception{
		return (UserVO)selectOne("system.selectUser", userVO, true, custLogVO);
	}
	
	/**
	 * 사용자 권한 목록
	 * @param 
	 * @return List<UserVO>
	 */
	public List<UserVO> selectUsrAuthList() throws Exception{
		return selectList("system.selectselectUsrAuthList");
	}
	
	/**
	 * 권한그룹별 메뉴 권한 정보
	 * @param 
	 * @return List<UserVO>
	 */
//	@Transactional(readOnly = true)
	public List<MenuAutrVO> selectUsrAuthListAll() throws Exception{
//		return selectList("system.selectUsrAuthListAll");
		List<MenuAutrVO> auth = selectList("system.selectUsrAuthListAll");
		return auth;
	}
	
	/**
	 * 접속 로그 저장
	 * @param 
	 * @return ConnectionLogVO
	 */
	public int insertConnectionLog(ConnectionLogVO connectionLogVO) throws Exception{
		return insert("system.insertConnectionLog", connectionLogVO);
	}
	
	/**
	 * 사용자 조회
	 * @param 
	 * @return
	 */					
	public UserVO selectUserById(UserVO userVO) throws Exception{
		return (UserVO)selectOne("system.selectUserById", userVO);
	}
	
	/**
	 * 메뉴 여부 체크
	 * @param 
	 * @return
	 */					
	public String selectMenuCheck(MenuAutrVO vo) throws Exception{
		return selectOne("system.selectMenuCheck", vo);
	}
	
	/**
	 * 메뉴 권한 체크
	 * @param 
	 * @return
	 */					
	public String selectMenuAuthCheck(MenuAutrVO vo) throws Exception{
		return selectOne("system.selectMenuAuthCheck", vo);
	}
	
	/**
	 * 메뉴 권한 체크
	 * @param 
	 * @return
	 */					
	public DMap selectMainData(RMap rmap) throws Exception{ 
		return selectOne("system.selectMainData", rmap);
	}
	
	
	/**
	 * 메인데이타 3달전 데이타 삭제
	 * @param 
	 * @return ConnectionLogVO
	 */		
	public int deleteTB_BATCH_MAIN_DT(RMap rmap) throws Exception{ 
		return delete("system.deleteTB_BATCH_MAIN_DT", rmap); 
	}	
	public int delete30TB_BATCH_MAIN_DT(RMap rmap) throws Exception{ 
		return delete("system.delete30TB_BATCH_MAIN_DT", rmap); 
	}	
	public int insertTB_BATCH_MAIN_DT(RMap rmap) throws Exception{ 
		return insert("system.insertTB_BATCH_MAIN_DT", rmap); 
	}	

	@SuppressWarnings("unchecked")
	public List<DMap> selectLoginLogList(RMap rmap) throws Exception {
		return selectList("system.selectLoginLogListMap", rmap);
	}

	@SuppressWarnings("unchecked")
	public List<DMap> selectLoginLogDetailList(RMap rmap) throws Exception {
		return selectList("system.selectLoginLogDetailListMap", rmap);
	}
}
