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
 * 파일명 : MakeDao.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고서 제출 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class MakeDao extends EgovMybatisAbstractDAO{

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	/**
	 * 보고서 마감 여부 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectRprtClsnYn(RMap rmap) throws Exception{
		DMap dmap = selectOne("report.selectRprtClsnYn", rmap);
		return dmap;
	}
	
	/**
	 * 보고서 마감, 마감해제 수정 실행
	 * @param rmap
	 * @throws Exception
	 */
	public void updateRprtClsnYnData(RMap rmap) throws Exception{
		update("report.updateRprtClsnYnData", rmap);
	}
	
	/**
	 * 메세지 번호 순번
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectMsgNoSeq(RMap rmap) throws Exception{
		DMap dmap = selectOne("report.selectMsgNoSeq", rmap);
		return dmap;
	}

	/**
	 * 보고서 결과 기본 등록
	 * @param rmap
	 * @throws Exception
	 */
	public void insertRptRsl(RMap rmap) throws Exception{
		insert("report.insertRptRsl", rmap);
	}
	
	/**
	 * 보고서 결과 계좌 등록
	 * @param rmap
	 * @throws Exception
	 */
	public void insertRptAcno(RMap rmap) throws Exception{
		insert("report.insertRptAcno", rmap);
	}
	
	/**
	 * 보고서 결과 고객 등록
	 * @param rmap
	 * @throws Exception
	 */
	public void insertRptCust(RMap rmap) throws Exception{
		insert("report.insertRptCust", rmap);
	}
	
	/**
	 * 보고서 제출 데이타 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectMakeList(RMap rmap) throws Exception{
		
		//반환객체
		ArrayList<DMap> list = null;
		
		//목록조회
		list = (ArrayList<DMap>) selectList("report.selectMakeList", rmap);
		
		//목록조회 (로그등록 용)
		list = (ArrayList<DMap>) selectList("report.selectMakeList", rmap, true, rmap.getCustLogVO());
		return list;
	}
	
	/**
	 * 보고서 다운
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> makeReport(RMap rmap) throws Exception{
		
		//반환객체
		ArrayList<DMap> list = null;
		
		//목록조회
		list = (ArrayList<DMap>) selectList("report.selectMakeReport", rmap);
		
		//목록조회 (로그등록 용)
		list = (ArrayList<DMap>) selectList("report.selectMakeReport", rmap, true, rmap.getCustLogVO());
		return list;
	}
	
	/**
	 * 보고서 식별번호
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectMsgNo(RMap rmap) throws Exception{
		DMap dmap = selectOne("report.selectMsgNo", rmap);
		return dmap;
	}
	
	
	/**
	 * 보고서(개인)
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectMakeReportPrv(RMap rmap) throws Exception{
		System.out.println("### TEST selectMakeReportPrv in step 01 !!! ");
		//반환객체
		ArrayList<DMap> list = null;
		
		//목록조회
		list = (ArrayList<DMap>) selectList("report.selectMakeReportPrv", rmap);
		System.out.println("### TEST selectMakeReportPrv in step 02 list.size() = !!!" + list.size());
		
		//목록조회 (로그등록 용)
		list = (ArrayList<DMap>) selectList("report.selectMakeReportPrv", rmap, true, rmap.getCustLogVO());
		System.out.println("### TEST selectMakeReportPrv in step 03 !!!");
		return list;
	}
	
	/**
	 * 보고서(법인)
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectMakeReportCorp(RMap rmap) throws Exception{
		
		//반환객체
		ArrayList<DMap> list = null;
		
		//목록조회
		list = (ArrayList<DMap>) selectList("report.selectMakeReportCorp", rmap);
		
		//목록조회 (로그등록 용)
		//list = (ArrayList<DMap>) selectList("report.selectMakeReportCorp", rmap, true, rmap.getCustLogVO());
		return list;
	}
	
	
	/**
	 * 보고서 다운 상태로 수정 실행
	 * @param rmap
	 * @throws Exception
	 */
	public void updateRprtRslStcd(RMap rmap) throws Exception{
		try{
			update("report.updateRprtRslStcd", rmap);
		}catch(Exception e) {
			e.printStackTrace();
		}
	}

	public void deleteTB_GD_M_RPT_RSL(RMap rmap) throws Exception{
		delete("report.deleteTB_GD_M_RPT_RSL", rmap);
	//	return dmap;
	}
	public void deleteTB_GD_M_RPT_RSL_CUST(RMap rmap) throws Exception{
		delete("report.deleteTB_GD_M_RPT_RSL_CUST", rmap);
	//	return dmap;
	}
	public void deleteTB_GD_M_RPT_ACNO(RMap rmap) throws Exception{
		delete("report.deleteTB_GD_M_RPT_ACNO", rmap);
	//	return dmap;
	}
	public void insertRptAcnoRe(RMap rmap) throws Exception{
		delete("report.insertRptAcnoRe", rmap);
	//	return dmap;
	}
	public void insertRptRslRe(RMap rmap) throws Exception{
		delete("report.insertRptRslRe", rmap);
	//	return dmap;
	}
	public void insertRptCustRe(RMap rmap) throws Exception{
		delete("report.insertRptCustRe", rmap);
	//	return dmap;
	}
}
