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
import egovframework.ionsoft.co.kr.ready.service.SmprService;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.ready.service.impl
 * 파일명 : SmprServiceImpl.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :동일고객 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class SmprServiceImpl implements SmprService {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	/**자원연결*/
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	@Autowired
	private SmprDao smprDao;
	

	
	/**동일인 조회*/
	@Override
	public DMap selectSmpr(RMap rmap) throws Exception{
		DMap dmap = smprDao.selectSmpr(rmap);
		return dmap;
	}
	
	/**동일인 추정 목록*/
	@Override
	public ArrayList<DMap> selectSmprList(RMap rmap) throws Exception {
		
		ArrayList<DMap> list = smprDao.selectSmprList(rmap);
		return list;
	}

	/**동일인 추정 목록*/
	@Override
	public ArrayList<DMap> selectSmprAsmList(RMap rmap) throws Exception {
		
		ArrayList<DMap> list = smprDao.selectSmprAsmList(rmap);
		for(int i=0; i<list.size(); i++){			
			DMap tmp = list.get(i);
			tmp.castDecrypt("mblt_no");
			tmp.castDecrypt("home_addr");
			
			list.set(i, tmp);
		}
		
		return list;
	}
	
	/**동일인 추가가능 목록*/
	@Override
	public ArrayList<DMap> selectSmprTargetList(RMap rmap) throws Exception {
		
		ArrayList<DMap> list = smprDao.selectSmprTargetList(rmap);
		return list;
	}
	
	
	/**동일인 등록*/
	@Override
	public ResultCodeUtilVO insertSmpr(RMap rmap) throws Exception {
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		
		
		//그리드파싱
		ArrayList<DMap> list = rmap.parseGridJson("update_data");
		
		
		
		//수정건이 존재 하는지 확인
		if(list == null || list.size() < 1){
			resultVo.setResultMsg(egovMessageSource.getMessage("fail.common.update"));
			return resultVo;
		}
		
		//동일인 기등록자 확인
		for(DMap item : list){
		
			//해당고객번호로 기 등록 되어 있는지 확인
			rmap.put("s_cust_no", item.getString("cust_no"));
			rmap.put("s_cust_nm", "");
			rmap.put("s_mg_brch_cd", "");
			rmap.put("s_aprv_yn", "");
			ArrayList<DMap> list_smpr = smprDao.selectSmprList(rmap);
			if(list_smpr != null && list_smpr.size() > 0){
				resultVo.setResultMsg(egovMessageSource.getMessage("fial.common.smproverlap"));
				return resultVo;
			}
		}
		
		
		
		//동일인 기본 등록
		for(DMap item : list){
				
			//파라미터 저장
			rmap.put("cust_no", item.getString("cust_no"));
			rmap.put("bs_cust_no", "");
			rmap.put("coc_dt", "");
			rmap.put("coc_empno", "");
			rmap.put("aprv_yn", "N");
			rmap.put("aprv_empno", "");
			rmap.put("rmk", "");
			
			//저장
			smprDao.insertSmpr(rmap);
		}
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.insert"));
		return resultVo;
	}


	/**승인상태 수정*/
	@Override
	public ResultCodeUtilVO updateSmpr(RMap rmap) throws Exception {
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");	
		
		
		//그리드파싱
		ArrayList<DMap> list = rmap.parseGridJson("update_data");
		
		//수정건이 존재 하는지 확인
		if(list == null || list.size() < 1){
			resultVo.setResultMsg(egovMessageSource.getMessage("fail.common.update"));
			return resultVo;
		}

		
		//승인시 대표고객 지정 여부 확인
		if(rmap.getString("aprv_yn").equals("Y")){
			for(DMap item : list){
				if(item.getString("bs_cust_no").equals("")){
					resultVo.setResultMsg(egovMessageSource.getMessage("fial.common.bscustdefine"));
					return resultVo;
				}
			}
		}
		
		
		//승인여부 변경
		if(rmap.getString("aprv_yn").equals("Y") || rmap.getString("aprv_yn").equals("D")){
			rmap.put("aprv_empno", rmap.getString("in_all_empno"));
		}else{
			rmap.put("aprv_empno", "");
		}
		
		//사용여부 변경
		for(DMap item : list){
			
			//파라미터 저장
			rmap.put("snp", item.getString("snp"));
			rmap.put("cust_no", item.getString("cust_no"));
			
			
			//저장
			smprDao.updateSmpr(rmap);
		}
		
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		return resultVo;
	}


	/**대표고객번호 수정*/
	@Override
	public ResultCodeUtilVO updateSmprBsCustNo(RMap rmap) throws Exception {
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		
		smprDao.updateSmprBsCustNo(rmap);
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		return resultVo;
	}
}
