package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.List;

import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.core.EgovMybatisAbstractDAO;
import egovframework.ionsoft.co.kr.system.service.PerDataLogVO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.sys.service.impl
 * 파일명 : PerDataLogDAO.java
 * 작성날짜 : 2016. 6. 7.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class PerDataLogDAO extends EgovMybatisAbstractDAO{
	/**
	 * 개인정보조회이력관리 목록
	 * @param vo
	 * @return
	 */
	List<PerDataLogVO> selectPerDataLogList(PerDataLogVO setVo) throws Exception{
		return selectList("system.selectPerDataLogList", setVo);		
	}


}
