/**
 * 
 */
package egovframework.ionsoft.co.kr.system.service;

import java.util.List;

import javax.servlet.http.HttpServletRequest;

import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : SystemService.java
 * 작성날짜 : 2016. 6. 1.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public interface SystemService {
	
	/**
	 * 사용자조회
	 * @param 
	 * @return UserVO
	 */
	UserVO selectUser(UserVO userVO) throws Exception;
	/**
	 * 사용자조회
	 * @param 
	 * @return UserVO
	 */
	UserVO selectUser(UserVO userVO, CustLogVO custLogVO) throws Exception;
	/**
	 * 사용자 권한 목록
	 * @param 
	 * @return List<UserVO>
	 */
	List<UserVO> selectUsrAuthList() throws Exception;
	/**
	 * 권한그룹별 메뉴 권한 정보
	 * @param 
	 * @return List<UserVO>
	 */
	public List<MenuAutrVO> selectUsrAuthListAll() throws Exception;
	/**
	 * 접속 로그 저장
	 * @param 
	 * @return ConnectionLogVO
	 */
	public int insertConnectionLog(ConnectionLogVO connectionLogVO) throws Exception;
	public UserVO loginSSO(HttpServletRequest request, String userId) throws Exception;
	/**
	 * 메뉴 여부 체크
	 * @param 
	 * @return ConnectionLogVO
	 */
	public String selectMenuCheck(MenuAutrVO vo) throws Exception;
	/**
	 * 메뉴 권한 체크
	 * @param 
	 * @return ConnectionLogVO
	 */
	public String selectMenuAuthCheck(MenuAutrVO vo) throws Exception;
	
	/**
	 * 메인데이타
	 * @param 
	 * @return ConnectionLogVO
	 */
	public DMap selectMainData(RMap rmap) throws Exception;
	
	

	/**
	 * 삭제 로직 분리 추가
	 * @param 2020.11.11
	 * @return 삭제카운트
	 */
	public int deleteMainData(RMap rmap) throws Exception;

	/**
	 * INSERT로직 추가(일일 FATCA CRS대상자 )
	 * @param 2020.11.11
	 * @return INSERT COUNT
	 */
	public int insertMainData(RMap rmap) throws Exception;

	public List<DMap> selectLoginLogList(RMap rmap) throws Exception;
	public List<DMap> selectLoginLogDetailList(RMap rmap) throws Exception;
}
