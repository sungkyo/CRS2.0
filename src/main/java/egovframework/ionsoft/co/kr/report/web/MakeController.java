package egovframework.ionsoft.co.kr.report.web;

import java.io.PrintWriter;
import java.util.ArrayList;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.apache.log4j.Logger;
import org.json.simple.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.FileUtil;
import egovframework.ionsoft.co.kr.cmm.util.JSONUtil;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.cmm.util.RMapUtil;
import egovframework.ionsoft.co.kr.core.MessageUtil;
import egovframework.ionsoft.co.kr.report.service.MakeService;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.report.web
 * 파일명 : MakeController.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고서 제출 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Controller
public class MakeController {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	/**자원연결*/
	@Autowired
	private MakeService makeService;
	
	
	/**
	 * 목록
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/make/list.do")
	public String list(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);

		//Param전달
		model.addAttribute("rmap", rmap);
		return "report/make/make_list";
	}	
	
	/**
	 * 보고서 마감 여부 조회
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/make/rprtClsnYn.do")
	@ResponseBody  
	public JSONObject rprtClsnYn(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
					
		DMap dmap = makeService.selectRprtClsnYn(rmap);
		
		JSONObject json = new JSONObject();		
		if (dmap != null)	json.putAll(dmap);

		return json;		
	}
	
	/**
	 * 보고서 마감, 마감해제 수정 실행
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/make/rprtClsnYnUpdateExecute.do")
	@ResponseBody
	public ResultCodeUtilVO rprtClsnYnUpdateExecute(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//수정
		ResultCodeUtilVO entity = makeService.updateRprtClsnYnData(rmap);
		return entity;	
	}

	
	/**
	 * 보고서 제출 데이타 조회
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/make/makeList.do")
	@ResponseBody  
	public JSONObject psnrListData(HttpServletRequest request) {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);		

		ArrayList<DMap> list = null;
		try {
			//데이타 조회
			list = makeService.selectMakeList(rmap);
			
			DMap dd = new DMap();
			
			int pnum1 = 0;
			int pnum2 = 0;
			int pnum3 = 0;
			int cnum1 = 0;
			int cnum2 = 0;
			int cnum3 = 0;
			
			for(int i=0;i<list.size();i++) {
				DMap dm = list.get(i);
				pnum1 += Integer.parseInt(dm.get("pnum1")+"");
				pnum2 += Integer.parseInt(dm.get("pnum2")+"");
				pnum3 += Integer.parseInt(dm.get("pnum3")+"");
				cnum1 += Integer.parseInt(dm.get("cnum1")+"");
				cnum2 += Integer.parseInt(dm.get("cnum2")+"");
				cnum3 += Integer.parseInt(dm.get("cnum3")+"");
			}
			
			dd.put("pnum1", pnum1); 
			dd.put("pnum2", pnum2);  
			dd.put("pnum3", pnum3); 
			dd.put("cnum1", cnum1); 
			dd.put("cnum2", cnum2); 
			dd.put("cnum3", cnum3); 
			dd.put("rpt_trty_dscd_nm", "합계"); 
			dd.put("cntry_cd", "-"); 
			dd.put("cntry_nm", "-"); 
			dd.put("act", "-"); 
			dd.put("cls_yn", "-"); 
			dd.put("rpt_crt_yn", "-"); 
			dd.put("rpt_yn", "-"); 
			
			list.add(dd);			
		}catch(Exception e) {
			e.printStackTrace();
		}
		//Paging Json형태로 반환
		return JSONUtil.toPagingObject(list);
	}
	
	/**
	 * 보고서 다운 파일생성/ 업데이트
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/make/makeReport.do")
	@ResponseBody
	public void makeReport(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);		
		

		System.out.println("trty_dscd="+rmap.getDate("trty_dscd"));
		String resultCode = "";
		String msg = "";
		ResultCodeUtilVO resultEntity = makeService.makeReport(rmap, response);
		
		resultCode = resultEntity.getResultCode();
		if("false".equals(resultCode)){
			
	    	msg = resultEntity.getResultMsg();
	    	if("".equals(msg)){
	    		msg = "XML 생성중 에러가가 발생되었습니다.";
	    	}
	    	
			response.setContentType("text/html; charset=euc-kr");
			PrintWriter printWriter = response.getWriter();
	    	MessageUtil.alertFailMessage(printWriter, msg);
		}
	}
	
	/**
	 * 보고서 데이터 생성
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/make/insertCreateRport.do")
	@ResponseBody
	public ResultCodeUtilVO insertExecute(HttpServletRequest request) throws Exception {
		System.out.println("#### insertCreateRport : insertExecute in !!");
		System.out.println("#### insertCreateRport : insertExecute in !!");
		System.out.println("#### insertCreateRport : insertExecute in !!");
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		ResultCodeUtilVO entity = null;
		String trty_dscd = rmap.getDate("trty_dscd")==null?"01":rmap.getDate("trty_dscd")+"";
		if(!"02".equals(trty_dscd)) {
			trty_dscd="01";
		}
		//등록 신규
		if("01".equals(trty_dscd)) {
			entity = makeService.insertCreateRportData(rmap);
		}else {
			entity = makeService.insertCreateRportData(rmap);
		}
		return entity;	
	}
	
	/**
	 * 보고서 다운 실행
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/make/makeReportDown.do")
	public String makeReportDown(HttpServletRequest request, HttpServletResponse response) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		String zipFileName = rmap.getString("zipFileName");
		String[] pathArr = zipFileName.split("/");
		String fileName = pathArr[pathArr.length-1];
		String dirName = zipFileName.substring(0, (zipFileName.length()-fileName.length()));
		
		FileUtil.downFile(zipFileName, response);
		FileUtil.deleteFolder(dirName);
		
		return "report/make/make_list";
	}
}
