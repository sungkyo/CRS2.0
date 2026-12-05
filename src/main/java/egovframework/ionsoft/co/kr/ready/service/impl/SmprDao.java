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
 * 파일명 : SmprDao.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :동일고객 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class SmprDao extends EgovMybatisAbstractDAO{

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	/**
	 * 동일인 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectSmpr(RMap rmap) throws Exception{
		DMap dmap = selectOne("ready.selectSmpr", rmap);
		return dmap;
	}
	
	
	/**
	 * 동일인 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectSmprList(RMap rmap) throws Exception{
		
		ArrayList<DMap> list = (ArrayList<DMap>) selectList("ready.selectSmprList", rmap);
		return list;
	}
	
	
	/**
	 * 동일인 추정정보 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectSmprAsmList(RMap rmap) throws Exception{
		
		ArrayList<DMap> list = (ArrayList<DMap>) selectList("ready.selectSmprAsmList", rmap);
		return list;
	}
	
	
	/**
	 * 동일인 추가가능 대상 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectSmprTargetList(RMap rmap) throws Exception{
		
		ArrayList<DMap> list = (ArrayList<DMap>) selectList("ready.selectSmprTargetList", rmap);
		return list;
	}
	
	
	/**
	 * 동일인 등록
	 * @param rmap
	 * @throws Exception
	 */
	public void insertSmpr(RMap rmap) throws Exception{
		insert("ready.insertSmpr", rmap);
	}

	/**
	 * 승인상태수정
	 * @param rmap
	 * @throws Exception
	 */
	public void updateSmpr(RMap rmap) throws Exception{
		update("ready.updateSmpr", rmap);
	}
	

	/**
	 * 대표고객번호 수정
	 * @param rmap
	 * @throws Exception
	 */
	public void updateSmprBsCustNo(RMap rmap) throws Exception{
		update("ready.updateSmprBsCustNo", rmap);
	}
}
