package egovframework.ionsoft.co.kr.cmm.util;

import java.util.Enumeration;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.apache.log4j.Logger;

import egovframework.ionsoft.co.kr.core.Constants;
import egovframework.ionsoft.co.kr.system.service.UserVO;

public class RMapUtil {
	
	/** 로거 */
	private static Logger logger = Logger.getLogger(RMapUtil.class);
	
	public static RMap getRMap(HttpServletRequest request){
		
		RMap rmap = new RMap("requestMap");
		
		if(request != null){
			
			//파라미터저장
			Enumeration<?> enumeration = request.getParameterNames();
			String key = null;
			String[] values = null;
			while(enumeration.hasMoreElements()){
				key = (String) enumeration.nextElement();
				values = request.getParameterValues(key);
				if(values != null){
					Object val = (values.length > 1) ? values : values[0];
					rmap.put(key, val);
					if ("rpt_Ym".equalsIgnoreCase(key) || "rpt_ym".equalsIgnoreCase(key)) {
						rmap.put("rpt_Ym", val);
						rmap.put("rpt_ym", val);
					}
				}
			}

			//첨부파일저장
			if(isMultipartForm(request)){
				//done
			}
			

			//Request 설정
			rmap.setHttpServletRequest(request);
			
			//공통 파라미터 설정
			rmap.put("in_all_request_ip", request.getRemoteAddr());
			rmap.put("in_all_request_url", request.getRequestURL());
			rmap.put("in_all_request_uri", request.getRequestURI());
			

			//공통 세션정보 저장
			HttpSession session = request.getSession();
			if(session != null){
				
				//접속자정보 설정
				UserVO vo = (UserVO) session.getAttribute(Constants.ADMIN_SESSION_KEY);
				if(vo != null){
					rmap.put("in_all_empno", vo.getEmpNo());
					rmap.put("in_all_empnm", vo.getEmpNm());
					rmap.put("in_all_authrcd", vo.getAuthrCd());
					rmap.put("in_all_brchcd", vo.getBrchCd());
					rmap.put("in_all_brchnm", vo.getBrchNm());
				}
			}
		}
		//파라미터 확인
		logger.debug(rmap.toString());
		return rmap;
	}
	

	

	/**
	 * ContentType 확인
	 * @param request
	 * @return
	 */
	public static boolean isMultipartForm(HttpServletRequest request) {
		String contentType = "";
		if(request.getContentType() != null){
			contentType = request.getContentType();
		}
		return contentType.indexOf("multipart/form-data") >= 0; 
	}
	
}
