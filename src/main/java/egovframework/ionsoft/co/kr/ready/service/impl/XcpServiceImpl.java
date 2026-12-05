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
import egovframework.ionsoft.co.kr.ready.service.XcpService;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.ready.service.impl
 * 파일명 : XcpServiceImpl.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :실사예외 법인 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class XcpServiceImpl implements XcpService {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	/**자원연결*/
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	@Autowired
	private XcpDao xcpDao;



	/**목록*/
	@Override
	public ArrayList<DMap> selectXcpCrpList(RMap rmap) throws Exception {

		ArrayList<DMap> list = xcpDao.selectXcpCrpList(rmap);
		return list;
	}


	/**수정*/
	@Override
	public ResultCodeUtilVO updateXcpCrpRprtYn(RMap rmap) throws Exception {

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
			
			if(!item.getString("dfn_yn").equals("Y")){
				
				rmap.put("rpt_ym", item.getString("rpt_ym"));
				rmap.put("cust_no", item.getString("cust_no"));
				rmap.put("rpt_yn", item.getString("rpt_yn"));
				
				//저장
				xcpDao.updateXcpCrpRprtYn(rmap);
				
			}else{
				resultVo.setResultMsg(egovMessageSource.getMessage("fial.common.usedefine"));
				return resultVo;
			}
		}

		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		return resultVo;
	}
	


	/**수정(확정)*/
	@Override
	public ResultCodeUtilVO updateXcpCrpDfnYn(RMap rmap) throws Exception {

		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		

		//저장
		xcpDao.updateXcpCrpDfnYn(rmap);

		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		return resultVo;
	}
	
	
	
	/**예외법인 생성배치 호출*/
	@Override
	public ResultCodeUtilVO creatBathCall(RMap rmap) throws Exception {
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		
		String resultMsg = "";
	    String resultCode = "";
	        
		//저장
		xcpDao.creatBathCall(rmap);
		
		resultCode = rmap.getString("out_msg_cd");
		
		resultMsg = rmap.getString("out_msg").trim();
		
		if(resultCode == null || "00".equals(resultCode)){
			resultVo.setResultCode("true");
			resultMsg = "정상적으로 배치를 실행했습니다.";
    	}else{
    		resultVo.setResultCode("false");
    		resultMsg = rmap.getString("out_msg");
    		if("".equals(resultMsg)){
    			resultMsg = "배치 실행 도중 실패 되었습니다.";
    		}
    	}
		
		resultVo.setResultMsg(resultMsg);
		return resultVo;
	}
}
