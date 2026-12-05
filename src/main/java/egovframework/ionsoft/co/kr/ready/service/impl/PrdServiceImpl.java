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
import egovframework.ionsoft.co.kr.ready.service.PrdService;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.ready.service.impl
 * 파일명 : PrdServiceImpl.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고조약별 상품 관리
 * 수정내용 :

 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class PrdServiceImpl implements PrdService {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());

	/**자원연결*/
	@Resource(name="egovMessageSource")
	EgovMessageSource egovMessageSource;

	@Autowired
	private PrdDao prdDao;



	/**목록*/
	@Override
	public ArrayList<DMap> selectPrdList(RMap rmap) throws Exception {

		ArrayList<DMap> list = prdDao.selectPrdList(rmap);
		return list;
	}


	/**수정*/
	@Override
	public ResultCodeUtilVO updatePrdRprtYn(RMap rmap) throws Exception {

		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		

		//그리드파싱
		ArrayList<DMap> list = rmap.parseGridJson("update_data");
		
		//수정건이 존재 하는지 확인
		if(list == null || list.size() < 1){
			resultVo.setResultMsg(egovMessageSource.getMessage("fail.common.update"));
			return resultVo;
		}
		
		//사용여부 변경
		for(DMap item : list){
			rmap.put("rpt_ym", item.getString("rpt_ym"));
			rmap.put("rpt_trty_dscd", item.getString("rpt_trty_dscd"));
			rmap.put("prd_dscd", item.getString("prd_dscd"));
			rmap.put("lgrtp_cd", item.getString("lgrtp_cd"));
			rmap.put("midtp_cd", item.getString("midtp_cd"));
			rmap.put("smtp_cd", item.getString("smtp_cd"));
			rmap.put("detl_tp_cd", item.getString("detl_tp_cd"));
			rmap.put("rpt_yn",  item.getString("rpt_yn"));
			
			//저장
			prdDao.updatePrdRprtYn(rmap);
		}

		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		return resultVo;
	}
}
