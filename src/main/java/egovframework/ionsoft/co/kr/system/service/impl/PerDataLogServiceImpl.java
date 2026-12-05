package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.List;

import javax.annotation.*;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.*;
import egovframework.ionsoft.co.kr.system.service.*;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.*;
import egovframework.ionsoft.co.kr.system.service.PerDataLogService;
import egovframework.ionsoft.co.kr.system.service.PerDataLogVO;
import egovframework.rte.fdl.cmmn.AbstractServiceImpl;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service.impl
 * 파일명 : PerDataLogServiceImpl.java
 * 작성날짜 : 2016. 6. 7.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class PerDataLogServiceImpl extends AbstractServiceImpl implements PerDataLogService {

	@Autowired
	private PerDataLogDAO perdatalogDAO;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	/**
	 * 개인정보조회이력관리 목록
	 * @param vo(brchcd,athr_cd,bat_yn,usr_nm)
	 * @return
	 */
	public List<PerDataLogVO> selectPerDataLogList(PerDataLogVO setVo)throws Exception{
		
		List<PerDataLogVO> list =perdatalogDAO.selectPerDataLogList(setVo);
		
		if(list != null){
			for (int i=0; i<list.size(); i++) {
				EncryptUtil.decrypt(list.get(i));
			}
		}
		
		
		return list;
	}



}
