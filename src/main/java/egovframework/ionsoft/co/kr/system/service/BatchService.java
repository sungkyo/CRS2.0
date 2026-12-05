package egovframework.ionsoft.co.kr.system.service;

import java.util.ArrayList;
import java.util.List;

import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : BatchService.java
 * 작성날짜 : 2016. 6. 1.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public interface BatchService {
	
	/**
	 * 배치실행
	 * @param
	 * @return
	 */
	public RMap creatBathCall(RMap rmap)throws Exception;

	/**
	 * 배치로그 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> SelectSysBtchList(RMap rmap) throws Exception;
	
	/**
	 * 마이그레이션 CALL
	 * @param
	 * @return
	 */
	public RMap fatCaDataExeCall(RMap rmap)throws Exception;
	
}
