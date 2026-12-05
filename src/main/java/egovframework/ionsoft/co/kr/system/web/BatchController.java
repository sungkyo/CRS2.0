package egovframework.ionsoft.co.kr.system.web;

import java.io.PrintWriter;
import java.util.ArrayList;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.apache.log4j.Logger;
import org.json.simple.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.JSONUtil;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.cmm.util.RMapUtil;
import egovframework.ionsoft.co.kr.core.Constants;
import egovframework.ionsoft.co.kr.core.MessageUtil;
import egovframework.ionsoft.co.kr.system.service.BatchService;
import egovframework.ionsoft.co.kr.system.service.UserVO;


/**
* 프로젝트명 : capital_aml
* 패키지명 : egovframework.ionsoft.co.kr.sys.web
* 파일명 : BatchController.java
* 작성날짜 : 2016. 6. 1.
* 처리업무 : System > 온라인배치 Controller
* 수정내용 :
 
* Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.    
*/

@Controller
public class BatchController {

	private Logger log = Logger.getLogger(this.getClass());
	
	@Autowired
	private BatchService batchService;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
		
	/**
	 * 배치 목록
	 * @param 
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/listBatch/list.do")
	public String selectBatchListPage(ModelMap model, HttpServletRequest request) throws Exception {
	    /**Request 파라미터 맵 생성*/
        RMap rmap = RMapUtil.getRMap(request);
		model.addAttribute("rmap", rmap);
		return "system/listBatch/listbatch_list";
	}
	
	/** 배치 실행
	 * @param 
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/listBatch/run.do")
	@ResponseBody
	public void batch_run(ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
	
	    /**Request 파라미터 맵 생성*/
        RMap rmap = RMapUtil.getRMap(request);
        String msg = "";
        String resultCode = "";
		String url = "list.do";
		response.setContentType("text/html; charset=euc-kr");
		PrintWriter printWriter = response.getWriter();
        
        	
		batchService.creatBathCall(rmap);
    	
    	resultCode = rmap.getString("out_msg_cd").trim();
    	
    	if(resultCode == null || "00".equals(resultCode)){
    		msg = "정상적으로 배치를 실행했습니다.";
    	}else{
    		msg = rmap.getString("out_msg");
    		if("".equals(msg)){
    			msg = "배치 실행 도중 실패 되었습니다.";
    		}
    	}
    	
		MessageUtil.alertOkMessage(request, printWriter, msg, url);	
		
	}
	
	/**
	 * 배치로그
	 * @param 
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/listlogBatch/btch_log_list.do")
	public String selectSysBatchLogPage(ModelMap model, HttpServletRequest request) throws Exception {
	    /**Request 파라미터 맵 생성*/
        RMap rmap = RMapUtil.getRMap(request);
		model.addAttribute("rmap", rmap);
		return "system/listBatch/btch_log_L";
	}
	
	/**
	 * 배치로그 데이타 조회
	 * @param 
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/listlogBatch/btch_log_list_data.do")
	@ResponseBody  
	public JSONObject selectSysBatchLogData(ModelMap model, HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//데이타 조회
		ArrayList<DMap> list = batchService.SelectSysBtchList(rmap);
		
		//Paging Json형태로 반환
		return JSONUtil.toPagingObject(list);
		
	}
	
	/**
	 * 마이그레이션 마이그레이션
	 * @param 
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/dataExe/dataExelist.do")
	public String fatCaDataExeCallPage(ModelMap model, HttpServletRequest request) throws Exception {
	    /**Request 파라미터 맵 생성*/
        RMap rmap = RMapUtil.getRMap(request);
		model.addAttribute("rmap", rmap);
		return "system/listBatch/dataExe_list";
	}
	
	/** 마이그레이션 실행
	 * @param 
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/dataExe/dataExeRun.do")
	@ResponseBody
	public void fatCaDataExeCall(ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
	
	    /**Request 파라미터 맵 생성*/
        RMap rmap = RMapUtil.getRMap(request);
        String msg = "";
        String resultCode = "";
		String url = "dataExelist.do";
		response.setContentType("text/html; charset=euc-kr");
		PrintWriter printWriter = response.getWriter();
        
        	
		batchService.fatCaDataExeCall(rmap);
    	
    	resultCode = rmap.getString("out_msg_cd").trim();
    	
    	if(resultCode == null || "00".equals(resultCode)){
    		msg = "정상적으로 배치를 실행했습니다.";
    	}else{
    		msg = rmap.getString("out_msg");
    		if("".equals(msg)){
    			msg = "배치 실행 도중 실패 되었습니다.";
    		}
    	}
    	
		MessageUtil.alertOkMessage(request, printWriter, msg, url);	
		
	}
	
}
