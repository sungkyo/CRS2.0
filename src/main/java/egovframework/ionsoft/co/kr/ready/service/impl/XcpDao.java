package egovframework.ionsoft.co.kr.ready.service.impl;

import java.util.ArrayList;

import org.apache.log4j.Logger;
import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.core.EgovMybatisAbstractDAO;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.ready.service.impl
 * 파일명 : XcpDao.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :실사예외 법인 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class XcpDao extends EgovMybatisAbstractDAO{

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	
	/**
	 * 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectXcpCrpList(RMap rmap) throws Exception{
		
		//반환객체
		ArrayList<DMap> list = null;
		
		//목록조회
		list = (ArrayList<DMap>) selectList("ready.selectXcpCrpList", rmap);
		return list;
	}
	

	/**
	 * 수정
	 * @param rmap
	 * @throws Exception
	 */
	public void updateXcpCrpRprtYn(RMap rmap) throws Exception{
		update("ready.updateXcpCrpRprtYn", rmap);
	}
	
	
	/**
	 * 수정(확정)
	 * @param rmap
	 * @throws Exception
	 */
	public void updateXcpCrpDfnYn(RMap rmap) throws Exception{
		update("ready.updateXcpCrpDfnYn", rmap);
	}
	
	
	/**
	 * 예외법인 생성배치 호출
	 * @param rmap
	 * @throws Exception
	 */
	public RMap creatBathCall(RMap rmap) throws Exception{
		selectOne("ready.creatBathCall", rmap);
		return rmap;
	}
}
