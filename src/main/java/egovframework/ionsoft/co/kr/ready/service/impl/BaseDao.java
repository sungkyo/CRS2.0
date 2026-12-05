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
 * 파일명 : BaseDao.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :실사 기본정보 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class BaseDao extends EgovMybatisAbstractDAO{

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	
	/**
	 * 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectBaseList(RMap rmap) throws Exception{
		
		ArrayList<DMap> list = (ArrayList<DMap>) selectList("ready.selectBaseList", rmap);
		return list;
	}
	
	/**
	 * 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectBase(RMap rmap) throws Exception{
		DMap dmap = selectOne("ready.selectBase", rmap);
		return dmap;
	}


	/**
	 * 등록
	 * @param vo
	 */
	public void insertBase(RMap rmap) throws Exception{
		insert("ready.insertBase", rmap);
	}
	

	/**
	 * 수정
	 * @param rmap
	 * @throws Exception
	 */
	public void updateBase(RMap rmap) throws Exception{
		update("ready.updateBase", rmap);
	}
	

	/**
	 * 삭제
	 * @param rmap
	 * @throws Exception
	 */
	public void deleteBase(RMap rmap) throws Exception{
		delete("ready.deleteBase", rmap);
	}
	

	/**
	 * 기준금액 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectBaseAmtList(RMap rmap) throws Exception{
		
		ArrayList<DMap> list = (ArrayList<DMap>) selectList("ready.selectBaseAmtList", rmap);
		return list;
	}


	/**
	 * 기준금액 등록
	 * @param vo
	 */
	public void insertBaseAmt(RMap rmap) throws Exception{
		insert("ready.insertBaseAmt", rmap);
	}
	

	/**
	 * 기준금액 삭제
	 * @param rmap
	 * @throws Exception
	 */
	public void deleteBaseAmt(RMap rmap) throws Exception{
		delete("ready.deleteBaseAmt", rmap);
	}
}
