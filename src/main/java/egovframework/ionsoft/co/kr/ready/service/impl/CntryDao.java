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
 * 파일명 : CntryDao.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고조약별 국가 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class CntryDao extends EgovMybatisAbstractDAO{

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	/**
	 * 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectCntryList(RMap rmap) throws Exception{
		
		ArrayList<DMap> list = (ArrayList<DMap>) selectList("ready.selectCntryList", rmap);
		return list;
	}
	
	/**
	 * 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectCntry(RMap rmap) throws Exception{
		DMap dmap = selectOne("ready.selectCntry", rmap);
		return dmap;
	}


	/**
	 * 등록
	 * @param vo
	 */
	public void insertCntry(RMap rmap) throws Exception{
		insert("ready.insertCntry", rmap);
	}
	

	/**
	 * 수정
	 * @param rmap
	 * @throws Exception
	 */
	public void updateCntry(RMap rmap) throws Exception{
		update("ready.updateCntry", rmap);
	}
	

	/**
	 * 삭제
	 * @param rmap
	 * @throws Exception
	 */
	public void deleteCntry(RMap rmap) throws Exception{
		delete("ready.deleteCntry", rmap);
	}
}
