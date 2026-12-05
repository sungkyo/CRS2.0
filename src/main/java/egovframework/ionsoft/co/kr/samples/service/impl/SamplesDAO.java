package egovframework.ionsoft.co.kr.samples.service.impl;

import java.util.ArrayList;
import java.util.HashMap;

import org.apache.log4j.Logger;
import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.core.EgovMybatisAbstractDAO;
import egovframework.ionsoft.co.kr.system.service.CodeVO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service.impl
 * 파일명 : UserDAO.java
 * 작성날짜 : 2016. 8. 11.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class SamplesDAO extends EgovMybatisAbstractDAO{

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	/**
	 * 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectList(RMap rmap) throws Exception{
		
		//반환객체
		ArrayList<DMap> list = null;
		
		//목록조회
		list = (ArrayList<DMap>) selectList("samples.selectList", rmap);
		
		//목록조회 (로그등록 용)
		//list = (ArrayList<DMap>) selectList("samples.selectList", rmap, true, rmap.getCustLogVO());
		return list;
	}
	

	
	/**
	 * 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectData(RMap rmap) throws Exception{
		DMap dmap = selectOne("samples.selectData", rmap);
		return dmap;
	}


	/**
	 * 등록
	 * @param vo
	 */
	public void insertData(RMap rmap) throws Exception{
		insert("samples.insertData", rmap);
	}
	

	/**
	 * 수정
	 * @param rmap
	 * @throws Exception
	 */
	public void updateData(RMap rmap) throws Exception{
		update("samples.updateData", rmap);
	}
	

	/**
	 * 삭제
	 * @param rmap
	 * @throws Exception
	 */
	public void deleteData(RMap rmap) throws Exception{
		delete("samples.deleteData", rmap);
	}

	
}