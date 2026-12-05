package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.ArrayList;

import javax.annotation.Resource;

import org.json.simple.JSONArray;
import org.json.simple.JSONObject;
import org.json.simple.parser.JSONParser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.cmm.util.RMapUtil;
import egovframework.ionsoft.co.kr.system.service.BatchService;
import egovframework.rte.fdl.cmmn.AbstractServiceImpl;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service.impl
 * 파일명 : BatchServiceImpl.java
 * 작성날짜 : 2016. 5. 27.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service("batchService")
public class BatchServiceImpl extends AbstractServiceImpl implements BatchService {

	@Autowired
	private BatchDAO batchDao;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;

	/**
	 * 배치 실행
	 * @param
	 * @return
	 */
	@Override
	public RMap creatBathCall(RMap rmap) throws Exception {
		
		//저장
		rmap.put("out_msg_cd", "");
		rmap.put("out_msg", "");
		batchDao.creatReadyBathCall(rmap);
		
	    return rmap;
	}
	
	/**
	 * 배치로그 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	@Override
	public ArrayList<DMap> SelectSysBtchList(RMap rmap) throws Exception {
		return batchDao.SelectSysBtchList(rmap);
	}
	
	/**
	 * 마이그레이션 CALL
	 * @param
	 * @return
	 */
	@Override
	public RMap fatCaDataExeCall(RMap rmap) throws Exception {
		
		//저장
		rmap.put("out_msg_cd", "");
		rmap.put("out_msg", "");
		batchDao.fatCaDataExeCall(rmap);
		
	    return rmap;
	}
}
