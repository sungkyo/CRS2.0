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
 * 파일명 : PrdDao.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고조약별 상품 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class PrdDao extends EgovMybatisAbstractDAO{

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	
	/**
	 * 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectPrdList(RMap rmap) throws Exception{
		
		//반환객체
		ArrayList<DMap> list = null;
		
		//목록조회
		list = (ArrayList<DMap>) selectList("ready.selectPrdList", rmap);
		return list;
	}
	

	/**
	 * 수정
	 * @param rmap
	 * @throws Exception
	 */
	public void updatePrdRprtYn(RMap rmap) throws Exception{
		update("ready.updatePrdRprtYn", rmap);
	}
}
