package egovframework.ionsoft.co.kr.samples.service.impl;

import java.util.ArrayList;

import javax.annotation.Resource;

import org.apache.log4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.samples.service.SamplesService;
import egovframework.rte.fdl.cmmn.AbstractServiceImpl;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service.impl
 * 파일명 : UserServiceImpl.java
 * 작성날짜 : 2016. 8. 11.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class SamplesServiceImpl extends AbstractServiceImpl implements SamplesService {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	/**자원연결*/
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	@Autowired
	private SamplesDAO samplesDAO;
	
	
	/**목록*/
	@Override
	public ArrayList<DMap> selectList(RMap rmap) throws Exception {

		ArrayList<DMap> list = samplesDAO.selectList(rmap);
		return list;
	}


	/**조회*/
	@Override
	public DMap selectData(RMap rmap) throws Exception {
		DMap dmap = samplesDAO.selectData(rmap);
		return dmap;
	}


	/**등록*/
	@Override
	public ResultCodeUtilVO insertData(RMap rmap) throws Exception {
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		
		//형변환
		rmap.castString("id");
		
		samplesDAO.insertData(rmap);
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.insert"));
		return resultVo;
	}


	/**수정*/
	@Override
	public ResultCodeUtilVO updateData(RMap rmap) throws Exception {
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		
		samplesDAO.updateData(rmap);
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		return resultVo;
	}


	/**삭제*/
	@Override
	public ResultCodeUtilVO deleteData(RMap rmap) throws Exception {
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		
		samplesDAO.deleteData(rmap);
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.delete"));
		return resultVo;
	}

	
}
