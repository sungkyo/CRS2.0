package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.ArrayList;
import java.util.List;

import javax.annotation.Resource;

import org.json.simple.JSONArray;
import org.json.simple.JSONObject;
import org.json.simple.parser.JSONParser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.system.service.CodeService;
import egovframework.ionsoft.co.kr.system.service.CodeVO;
import egovframework.rte.fdl.cmmn.AbstractServiceImpl;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service.impl
 * 파일명 : CodeServiceImpl.java
 * 작성날짜 : 2016. 5. 27.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class CodeServiceImpl extends AbstractServiceImpl implements CodeService {

	@Autowired
	private CodeDAO codeDao;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	/**
	 * 코드관리 목록
	 * @param vo(brchcd,athr_cd,bat_yn,usr_nm)
	 * @return
	 */
	public List<CodeVO> selectCodeList(CodeVO setVo)throws Exception{
		return codeDao.selectCodeList(setVo);
	}

	/**
	 * 코드관리 저장
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO insertCode(CodeVO vo){
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		
		codeDao.insertCode(vo);
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.insert"));
		return resultVo;
	}
	
	/**
	 * 코드관리 상세정보
	 * @param usr_id
	 * @return
	 */
	@Override
	public CodeVO selectCodeData(CodeVO vo) throws Exception {
		return codeDao.selectCodeData(vo);
	}
	
	/**
	 * 코드관리 수정
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO updateCode(CodeVO vo)throws Exception{
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		
		codeDao.updateCode(vo);
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		return resultVo;		
	} 
	
	/**
	 * 코드관리 삭제
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO deleteCode(CodeVO vo)throws Exception{
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");

		List<CodeVO> list = null;
		
		if ( "0".equals(vo.getCdLvl()) ) {
			CodeVO chkVo = new CodeVO();
			
			chkVo.setUpperCd(vo.getCode());
			chkVo.setCdLvl("1");
			list = codeDao.selectSubCodeList(chkVo);
		}
		
		
		if ( list == null || list.size() < 1 ) {
			codeDao.deleteCode(vo);			
			resultVo.setResultCode("true");
			resultVo.setResultMsg(egovMessageSource.getMessage("success.common.delete"));
		}
		
		return resultVo;
	} 
	
	/**
	 * 하위 코드관리 목록
	 * @param vo(brchcd,athr_cd,bat_yn,usr_nm)
	 * @return
	 */
	public List<CodeVO> selectSubCodeList(CodeVO setVo)throws Exception{
		return codeDao.selectSubCodeList(setVo);
	}
	
	/**
	 * 상위코드 정보
	 * @param usr_id
	 * @return
	 */
	@Override
	public CodeVO selectUpper_cdInfo(CodeVO vo) throws Exception {
		return codeDao.selectUpper_cdInfo(vo);
	}
	
	/**
	 * 하위 코드관리 저장
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO insertSubCode(CodeVO vo){
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		
		codeDao.insertSubCode(vo);
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.insert"));
		return resultVo;
	}
	
	/**
	 * 하위 코드관리 수정
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO updateSubCode(CodeVO vo)throws Exception{		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		
		codeDao.updateCode(vo);
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		return resultVo;				
	} 
	
}
