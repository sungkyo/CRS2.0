package egovframework.ionsoft.co.kr.report.service.impl;

import java.util.ArrayList;

import org.apache.log4j.Logger;
import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.core.EgovMybatisAbstractDAO;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.report.service.impl
 * 파일명 : ExpCorpDao.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고예외법인 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class ExpCorpDao extends EgovMybatisAbstractDAO{

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	/**
	 * 보고(개인) 데이타 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectPsnrList(RMap rmap) throws Exception{
		
		//반환객체
		ArrayList<DMap> list = null;
		
		//목록조회
		list = (ArrayList<DMap>) selectList("report.selectPsnrList", rmap);
		
		//목록조회 (로그등록 용)
		list = (ArrayList<DMap>) selectList("report.selectPsnrList", rmap, true, rmap.getCustLogVO());
		return list;
	}
	
	/**
	 * 보고(법인) 데이타 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectCorpList(RMap rmap) throws Exception{
		
		//반환객체
		ArrayList<DMap> list = null;
		
		//목록조회
		list = (ArrayList<DMap>) selectList("report.selectCorpList", rmap);
		
		//목록조회 (로그등록 용)
		list = (ArrayList<DMap>) selectList("report.selectCorpList", rmap, true, rmap.getCustLogVO());
		return list;
	}

	
	/**
	 * 보고(개인) 제외여부 수정
	 * @param rmap
	 * @throws Exception
	 */
	public void updatePsnrData(RMap rmap) throws Exception{		
		update("report.updatePsnrData", rmap);
	}
	
	/**
	 * 보고(법인) 제외여부 수정
	 * @param rmap
	 * @throws Exception
	 */
	public void updateCorpData(RMap rmap) throws Exception{		
		update("report.updateCorpData", rmap);
	}

	
}
