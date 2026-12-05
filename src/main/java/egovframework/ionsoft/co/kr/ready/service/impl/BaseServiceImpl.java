package egovframework.ionsoft.co.kr.ready.service.impl;

import java.util.ArrayList;

import javax.annotation.Resource;

import org.apache.log4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.DateUtil;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.ready.service.BaseService;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.ready.service.impl
 * 파일명 : BaseServiceImpl.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :실사 기본정보 관리
 * 수정내용 :

 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class BaseServiceImpl implements BaseService {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());

	/**자원연결*/
	@Resource(name="egovMessageSource")
	EgovMessageSource egovMessageSource;

	@Autowired
	private BaseDao baseDao;



	/**목록*/
	@Override
	public ArrayList<DMap> selectBaseList(RMap rmap) throws Exception {

		ArrayList<DMap> list = baseDao.selectBaseList(rmap);
		return list;
	}


	/**조회*/
	@Override
	public DMap selectBase(RMap rmap) throws Exception {
		DMap dmap = baseDao.selectBase(rmap);
		return dmap;
	}


	/**등록*/
	@Override
	public ResultCodeUtilVO insertBase(RMap rmap) throws Exception {

		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");	

		//파라미터 변경
		String rpt_ym = rmap.getString("rpt_ym") + "01";
		String rmnd_bs_dt = rmap.getString("rmnd_bs_dt").replace("-", "");
		String ddlg_st_dt = rmap.getString("ddlg_st_dt").replace("-", "");
		String ddlg_nd_dt = rmap.getString("ddlg_nd_dt").replace("-", "");
		String rpt_cplt_dt = rmap.getString("rpt_cplt_dt").replace("-", "");
		String bs_exrt = rmap.getString("bs_exrt", "0").replace(",", "");
		rmap.put("rmnd_bs_dt", rmnd_bs_dt);
		rmap.put("ddlg_st_dt", ddlg_st_dt);
		rmap.put("ddlg_nd_dt", ddlg_nd_dt);
		rmap.put("rpt_cplt_dt", rpt_cplt_dt);
		rmap.put("bs_exrt", bs_exrt);


		
		//날짜형식인 확인
		if(!DateUtil.validateDate(rpt_ym)){
			resultVo.setResultMsg(egovMessageSource.getMessage("fial.common.wrongYearMonth"));
			return resultVo;
		}
		
		//등록여부 확인
		DMap dmap = baseDao.selectBase(rmap);
		if(dmap != null && !dmap.getString("rpt_ym").equals("")){
			//이미 등록된 정보
			resultVo.setResultMsg(egovMessageSource.getMessage("fial.common.overlapbase"));
			return resultVo;
		}
		

		//등록
		baseDao.insertBase(rmap);

		//기준금액 삭제
		baseDao.deleteBaseAmt(rmap);

		//기준금액 등록
		rmap.put("bs_amt_lclcd", "01");
		rmap.put("bs_amt_sclcd", "01");
		rmap.put("trty_bs_amt", rmap.getString("trty_bs_amt_0101", "0").replace(",", ""));
		baseDao.insertBaseAmt(rmap);

		rmap.put("bs_amt_lclcd", "01");
		rmap.put("bs_amt_sclcd", "02");
		rmap.put("trty_bs_amt", rmap.getString("trty_bs_amt_0102", "0").replace(",", ""));
		baseDao.insertBaseAmt(rmap);

		rmap.put("bs_amt_lclcd", "01");
		rmap.put("bs_amt_sclcd", "03");
		rmap.put("trty_bs_amt", rmap.getString("trty_bs_amt_0103", "0").replace(",", ""));
		baseDao.insertBaseAmt(rmap);

		rmap.put("bs_amt_lclcd", "02");
		rmap.put("bs_amt_sclcd", "01");
		rmap.put("trty_bs_amt", rmap.getString("trty_bs_amt_0201", "0").replace(",", ""));
		baseDao.insertBaseAmt(rmap);

		rmap.put("bs_amt_lclcd", "02");
		rmap.put("bs_amt_sclcd", "02");
		rmap.put("trty_bs_amt", rmap.getString("trty_bs_amt_0202", "0").replace(",", ""));
		baseDao.insertBaseAmt(rmap);

		rmap.put("bs_amt_lclcd", "02");
		rmap.put("bs_amt_sclcd", "03");
		rmap.put("trty_bs_amt", rmap.getString("trty_bs_amt_0203", "0").replace(",", ""));
		baseDao.insertBaseAmt(rmap);


		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.insert"));



		return resultVo;
	}


	/**수정*/
	@Override
	public ResultCodeUtilVO updateBase(RMap rmap) throws Exception {

		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");

		//파라미터 변경
		String rmnd_bs_dt = rmap.getString("rmnd_bs_dt").replace("-", "");
		String ddlg_st_dt = rmap.getString("ddlg_st_dt").replace("-", "");
		String ddlg_nd_dt = rmap.getString("ddlg_nd_dt").replace("-", "");
		String rpt_cplt_dt = rmap.getString("rpt_cplt_dt").replace("-", "");
		String bs_exrt = rmap.getString("bs_exrt", "0").replace(",", "");
		rmap.put("rmnd_bs_dt", rmnd_bs_dt);
		rmap.put("ddlg_st_dt", ddlg_st_dt);
		rmap.put("ddlg_nd_dt", ddlg_nd_dt);
		rmap.put("rpt_cplt_dt", rpt_cplt_dt);
		rmap.put("bs_exrt", bs_exrt);
		
		
		//수정
		baseDao.updateBase(rmap);

		//기준금액 삭제
		baseDao.deleteBaseAmt(rmap);

		//기준금액 등록
		rmap.put("bs_amt_lclcd", "01");
		rmap.put("bs_amt_sclcd", "01");
		rmap.put("trty_bs_amt", rmap.getString("trty_bs_amt_0101", "0").replace(",", ""));
		baseDao.insertBaseAmt(rmap);

		rmap.put("bs_amt_lclcd", "01");
		rmap.put("bs_amt_sclcd", "02");
		rmap.put("trty_bs_amt", rmap.getString("trty_bs_amt_0102", "0").replace(",", ""));
		baseDao.insertBaseAmt(rmap);

		rmap.put("bs_amt_lclcd", "01");
		rmap.put("bs_amt_sclcd", "03");
		rmap.put("trty_bs_amt", rmap.getString("trty_bs_amt_0103", "0").replace(",", ""));
		baseDao.insertBaseAmt(rmap);

		rmap.put("bs_amt_lclcd", "02");
		rmap.put("bs_amt_sclcd", "01");
		rmap.put("trty_bs_amt", rmap.getString("trty_bs_amt_0201", "0").replace(",", ""));
		baseDao.insertBaseAmt(rmap);

		rmap.put("bs_amt_lclcd", "02");
		rmap.put("bs_amt_sclcd", "02");
		rmap.put("trty_bs_amt", rmap.getString("trty_bs_amt_0202", "0").replace(",", ""));
		baseDao.insertBaseAmt(rmap);

		rmap.put("bs_amt_lclcd", "02");
		rmap.put("bs_amt_sclcd", "03");
		rmap.put("trty_bs_amt", rmap.getString("trty_bs_amt_0203", "0").replace(",", ""));
		baseDao.insertBaseAmt(rmap);

		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		return resultVo;
	}


	/**삭제*/
	@Override
	public ResultCodeUtilVO deleteBase(RMap rmap) throws Exception {

		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");
		
		//사용중인지 확인
		DMap dmap = baseDao.selectBase(rmap);
		if(dmap != null && dmap.getInt("base_cnt") > 0){
			resultVo.setResultMsg(egovMessageSource.getMessage("fial.common.usebase"));
			return resultVo;
		}

		//삭제
		baseDao.deleteBase(rmap);

		//기준금액 삭제
		baseDao.deleteBaseAmt(rmap);

		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.delete"));
		return resultVo;
	}

	
	/**기준금액 목록*/
	@Override
	public ArrayList<DMap> selectBaseAmtList(RMap rmap) throws Exception {
		
		ArrayList<DMap> list = baseDao.selectBaseAmtList(rmap);
		return list;
	}
}
