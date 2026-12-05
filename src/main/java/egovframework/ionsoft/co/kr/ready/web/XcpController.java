package egovframework.ionsoft.co.kr.ready.web;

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
import egovframework.ionsoft.co.kr.cmm.util.JSONUtil;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.cmm.util.RMapUtil;
import egovframework.ionsoft.co.kr.core.Constants;
import egovframework.ionsoft.co.kr.core.MessageUtil;
import egovframework.ionsoft.co.kr.ready.service.XcpService;
import egovframework.ionsoft.co.kr.system.service.UserVO;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.ready.web
 * 파일명 : XcpController.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :실사예외 법인 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Controller
public class XcpController {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	/**자원연결*/
	@Autowired
	private XcpService xcpService;
	
	
	/**
	 * 목록
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/xcp/list.do")
	public String list(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);

		//Param전달
		model.addAttribute("rmap", rmap);
		return "ready/xcp/xcp_list";
	}
	
	/**
	 * 데이타 조회
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/xcp/listData.do")
	@ResponseBody  
	public JSONObject listData(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		UserVO loginVo = (UserVO)request.getSession().getAttribute(Constants.ADMIN_SESSION_KEY);
		
		String s_authrcd =  loginVo.getAuthrCd();
		String s_brchcd =  loginVo.getBrchCd();
		
		if("STF_CM".equals(s_authrcd) || "STF_BR".equals(s_authrcd) || "MNG_BR".equals(s_authrcd)){
			rmap.put("s_ddlg_brch_cd", s_brchcd);
		}
		
		//데이타 조회
		ArrayList<DMap> list = xcpService.selectXcpCrpList(rmap);
		
		//Paging Json형태로 반환
		return JSONUtil.toPagingObject(list);
	}
	
	
	/**
	 * 수정
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/xcp/updateExecute.do")
	@ResponseBody
	public ResultCodeUtilVO updateExecute(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//수정
		ResultCodeUtilVO entity = xcpService.updateXcpCrpRprtYn(rmap);
		return entity;	
	}
	
	
	/**
	 * 확정, 확정취소처리
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/xcp/dfn/updateExecute.do")
	@ResponseBody
	public ResultCodeUtilVO dfnUpdateExecute(HttpServletRequest request) throws Exception {
		
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
        UserVO loginVo = (UserVO)request.getSession().getAttribute(Constants.ADMIN_SESSION_KEY);
		
		String s_authrcd =  loginVo.getAuthrCd();
		String s_brchcd =  loginVo.getBrchCd();
		
		if("STF_CM".equals(s_authrcd) || "STF_BR".equals(s_authrcd) || "MNG_BR".equals(s_authrcd)){
			rmap.put("s_ddlg_brch_cd", s_brchcd);
		}
		
		//수정
		ResultCodeUtilVO entity = xcpService.updateXcpCrpDfnYn(rmap);
		return entity;	
	}
	
	
	/**
	 * 예외법인 생성배치
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/ready/xcp/creatBathExecute.do")
	@ResponseBody
	public void creatBathExecute(ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		/**Request 파라미터 맵 생성*/
        RMap rmap = RMapUtil.getRMap(request);
        String msg = "";
        String resultCode = "";
		String url = "list.do";
		response.setContentType("text/html; charset=euc-kr");
		PrintWriter printWriter = response.getWriter();
        
		//예외법인 생성배치 호출	
		xcpService.creatBathCall(rmap);
    	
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
