package egovframework.ionsoft.co.kr.ready.service.impl;

import java.util.ArrayList;

import javax.annotation.Resource;

import org.apache.log4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.ready.service.CntryService;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.ready.service.impl
 * 파일명 : CntryServiceImpl.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고조약별 국가 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class CntryServiceImpl implements CntryService {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	/**자원연결*/
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	@Autowired
	private CntryDao cntryDao;
	
	

	/**목록*/
	@Override
	public ArrayList<DMap> selectCntryList(RMap rmap) throws Exception {

		ArrayList<DMap> list = cntryDao.selectCntryList(rmap);
		return list;
	}


	/**조회*/
	@Override
	public DMap selectCntry(RMap rmap) throws Exception {
		DMap dmap = cntryDao.selectCntry(rmap);
		return dmap;
	}


	/**등록*/
	@Override
	public ResultCodeUtilVO insertCntry(RMap rmap) throws Exception {
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		

		//등록여부 확인
		DMap dmap = cntryDao.selectCntry(rmap);
		if(dmap != null && !dmap.getString("cntry_cd").equals("")){
			//이미 등록된 정보
			resultVo.setResultMsg(egovMessageSource.getMessage("fial.common.overlapcntry"));
			
		}else{
			
			//등록
			cntryDao.insertCntry(rmap);
			resultVo.setResultCode("true");
			resultVo.setResultMsg(egovMessageSource.getMessage("success.common.insert"));
		}
		
		
		return resultVo;
	}


	/**수정*/
	@Override
	public ResultCodeUtilVO updateCntry(RMap rmap) throws Exception {
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		
		cntryDao.updateCntry(rmap);
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		return resultVo;
	}


	/**삭제*/
	@Override
	public ResultCodeUtilVO deleteCntry(RMap rmap) throws Exception {
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		
		cntryDao.deleteCntry(rmap);
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.delete"));
		return resultVo;
	}
}
