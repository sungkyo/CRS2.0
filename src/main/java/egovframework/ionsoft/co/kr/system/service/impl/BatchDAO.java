package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.ArrayList;

import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.core.EgovMybatisAbstractDAO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service.impl
 * 파일명 : BatchDAO.java
 * 작성날짜 : 2016. 5. 27.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class BatchDAO extends EgovMybatisAbstractDAO{

	/**
	 * 배치 실행
	 * @param vo
	 */
	public RMap creatReadyBathCall(RMap rmap) throws Exception{
		selectOne("system.creatReadyBathCall", rmap);
		return rmap;
	}
	
	/**
	 * 배치목록 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> SelectSysBtchList(RMap rmap) throws Exception{
		ArrayList<DMap> list = (ArrayList<DMap>) selectList("system.SelectSysBtchList", rmap);
		return list;
	}
	
	/**
	 * 마이그레이션 CALL
	 * @param vo
	 */
	public RMap fatCaDataExeCall(RMap rmap) throws Exception{
		selectOne("system.fatCaDataExeCall", rmap);
		return rmap;
	}
}
