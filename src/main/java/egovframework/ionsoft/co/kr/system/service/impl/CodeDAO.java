package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.List;

import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.core.EgovMybatisAbstractDAO;
import egovframework.ionsoft.co.kr.system.service.CodeVO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.sys.service.impl
 * 파일명 : CodeDAO.java
 * 작성날짜 : 2016. 5. 27.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class CodeDAO extends EgovMybatisAbstractDAO{
	/**
	 * 코드관리 목록
	 * @param vo
	 * @return
	 */
	public List<CodeVO> selectCodeList(CodeVO setVo) throws Exception{
		return selectList("system.selectCodeList", setVo);		
	}

	/**
	 * 코드관리 저장
	 * @param vo
	 */
	public void insertCode(CodeVO vo){		
		insert("system.insertCode", vo);
	}
	
	/**
	 * 코드관리 상세정보
	 * @param vo
	 * @return
	 */
	public CodeVO selectCodeData(CodeVO vo) throws Exception{
		return selectOne("system.selectCodeData", vo);
	}
	
	/**
	 * 코드관리 수정
	 * @param vo
	 */
	public void updateCode(CodeVO vo) throws Exception{		
		update("system.updateCode", vo);
	}
	
	/**
	 * 코드관리 삭제
	 * @param vo
	 */
	public void deleteCode(CodeVO vo) throws Exception{		
		delete("system.deleteCode", vo);
	}
	
	/**
	 * 하위 코드관리 목록
	 * @param vo
	 * @return
	 */
	public List<CodeVO> selectSubCodeList(CodeVO setVo) throws Exception{
		return selectList("system.selectSubCodeList", setVo);		
	}
	
	/**
	 * 상위코드 정보
	 * @param vo
	 * @return
	 */
	public CodeVO selectUpper_cdInfo(CodeVO vo) throws Exception{
		return selectOne("system.selectUpper_cdInfo", vo);
	}
	
	/**
	 * 하위 코드관리 저장
	 * @param vo
	 */
	public void insertSubCode(CodeVO vo){
		insert("system.insertSubCode", vo);		
	}
	
}
