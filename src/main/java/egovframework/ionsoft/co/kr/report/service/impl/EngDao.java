package egovframework.ionsoft.co.kr.report.service.impl;

import java.util.ArrayList;

import org.apache.log4j.Logger;
import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.core.EgovMybatisAbstractDAO;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.report.service.impl
 * 파일명 : EngDao.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고고객 영문정보 입력 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class EngDao extends EgovMybatisAbstractDAO{

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	
	/**
	 * 보고(개인) 영문 데이타 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectEngPsnrList(RMap rmap) throws Exception{
		
		//반환객체
		ArrayList<DMap> list = null;
		
		//목록조회
		list = (ArrayList<DMap>) selectList("report.selectEngPsnrList", rmap);
		
		//목록조회 (로그등록 용)
		list = (ArrayList<DMap>) selectList("report.selectEngPsnrList", rmap, true, rmap.getCustLogVO());
		return list;
	}
	
	/**
	 * 보고(법인) 영문 데이타 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectEngCorpList(RMap rmap) throws Exception{
		
		//반환객체
		ArrayList<DMap> list = null;
		
		//목록조회
		list = (ArrayList<DMap>) selectList("report.selectEngCorpList", rmap);
		
		//목록조회 (로그등록 용)
		list = (ArrayList<DMap>) selectList("report.selectEngCorpList", rmap, true, rmap.getCustLogVO());
		return list;
	}
	
	/**
	 * 보고(개인) 영문 데이타 수정 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectEngPsnr(RMap rmap) throws Exception{
		DMap dmap = selectOne("report.selectEngPsnr", rmap);
		return dmap;
	}
	
	/**
	 * 보고(법인) 영문 데이타 수정 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectEngCorp(RMap rmap) throws Exception{
		DMap dmap = selectOne("report.selectEngCorp", rmap);
		return dmap;
	}
	
	/**
	 * 보고(개인) 영문 데이타 수정 실행
	 * @param rmap
	 * @throws Exception
	 */
	public void updateEngPsnrData(RMap rmap) throws Exception{
		
		update("report.updateEngPsnrData", rmap);
	}
	
	/**
	 * 보고(법인) 영문 데이타 수정 실행
	 * @param rmap
	 * @throws Exception
	 */
	public void updateEngCorpData(RMap rmap) throws Exception{
		update("report.updateEngCorpData", rmap);
	}
	/**
	 * 보고현황(계좌)
	 * @param rmap
	 * @throws Exception
	 */
	public ArrayList<DMap> selectRptSts(RMap rmap) throws Exception{

		//반환객체
		ArrayList<DMap> list = null;
		
		//목록조회
		//list = (ArrayList<DMap>) selectList("report.selectRptSts", rmap);
		
		//목록조회 (로그등록 용)
		list = (ArrayList<DMap>) selectList("report.selectRptSts", rmap, true, rmap.getCustLogVO());
		return list; 
	}

	/**
	 * 보고현황에서 주소 update
	 * @param rmap
	 * @throws Exception
	 */
	public void updatePRV_OSA_ADR(RMap rmap) {
		try {
			 
			update("report.updatePRV_OSA_ADR", rmap);
			 
		}catch(Exception e) {
			e.printStackTrace();
		}
	}
	/**
	 * 보고현황에서 주소 update
	 * @param rmap
	 * @throws Exception
	 */
	public void updateCRP_OSA_ADR(RMap rmap) {
		try { 
			update("report.updateCRP_OSA_ADR", rmap);
		}catch(Exception e) {
			e.printStackTrace();
		}
	}

	/**
	 * 보고(개인) 영문 데이타 수정 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectXMLValidationCheck(RMap rmap) throws Exception{
		DMap dmap = selectOne("report.selectXMLValidationCheck", rmap);
		return dmap;
	}

	/**
	 * 보고번호, 보고문서번호 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectXmlDoc(RMap rmap) throws Exception{
		DMap dmap = selectOne("report.selectXmlDoc", rmap);
		return dmap;
	}
	/**
	 * 보고번호 수정
	 * @param rmap
	 * @throws Exception
	 */
	public void updateMSG_NO(RMap rmap) {
		try { 
			System.out.println("RMap="+rmap);
			insert("report.insertTB_GD_M_RPT_RSL_ACNO_LOG", rmap); //
			update("report.updateMSG_TB_GD_M_RPT_RSL", rmap); //
			update("report.updateMSG_TB_GD_M_RPT_RSL_CUST", rmap); //
			update("report.updateMSG_TB_GD_M_RPT_RSL_ACNO", rmap); //updateTB_GD_M_RPT_RSL_CUST
		}catch(Exception e) {
			e.printStackTrace();
		}
	}
	/**
	 * 계좌식별번호, 수정계좌식별번호
	 * @param rmap
	 * @throws Exception
	 */
	public void updateACT_IDNO_ACT_ACT_IDNO(RMap rmap) {
		try { 
			update("report.updateACT_IDNO_ACT_ACT_IDNO", rmap); //
		}catch(Exception e) {
			e.printStackTrace();
		}
	}
}
