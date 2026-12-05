package egovframework.ionsoft.co.kr.core;

import java.io.PrintWriter;
import java.util.Enumeration;




import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.apache.log4j.Logger;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;

/**
 * 프로젝트명 : benz_aml
 * 패키지명 : egovframework.ionsoft.co.kr.core
 * 파일명 : MessageUtil.java
 * 작성날짜 : 2015. 9. 18.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.  
 */
public class MessageUtil {
	
	
	private static String sulutionOwnerName = EgovProperties.getPathProperty("solution.owner.name");
	
	/**
	 * 저장 or 삭제시 제대로 처리되었을 경우에 나오는 메시지를 JavaScript의 alert 창으로 보여준다.
	 * @param request
	 * @param out
	 * @param msg
	 * @param url
	 * @param isOpenWin
	 * @param isClosed
	 * @param isHomepage
	 * @throws Exception
	 */
	@SuppressWarnings("unchecked")
	public static void alertOkMessage(HttpServletRequest request, PrintWriter out, String msg, String url, boolean isOpenWin, boolean isClosed, boolean isHomepage) throws Exception {
		
		out.println("<!DOCTYPE html PUBLIC \"-//W3C//DTD XHTML 1.0 Transitional//EN\" \"http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd\">");
		out.println("<html xmlns=\"http://www.w3.org/1999/xhtml\">");
		out.println("<head>");
		out.println("<meta http-equiv=\"Content-Type\" content=\"text/html; charset=utf-8\" />");
		out.println("<meta http-equiv=\"X-UA-Compatible\" content=\"IE=Edge\"/>");
		out.println("<title>" + sulutionOwnerName + " FATCA & CRS</title>");
		out.println("</head>");
		out.println("<script type=\"text/javascript\">");
		out.println("	function inIt(){");
		if(isClosed){
			if(!"".equals(msg)){
				out.println("		alert(\"" + msg + "\");");
			}
			out.println("		parent.myModal.close();");
		}else{
			out.println("		var frm = document.form1");
			if(!"".equals(msg)){
				out.println("		alert(\"" + msg + "\");");
			}
		
			out.println("		frm.action = \"" + url + "\";");
	        out.println("		frm.submit();");
		}
        out.println("	}");
		out.println("</script>");
		out.println("<body onload=\"inIt();\">");
		out.println("<form name=\"form1\" id=\"form1\" method=\"post\"> ");
		
		if (request != null) {
			Enumeration e1 = request.getParameterNames();
			String inputKey = "";
			String inptValues[];
			while ( e1.hasMoreElements() ) { 
				inputKey = (String)e1.nextElement();
				inptValues = request.getParameterValues(inputKey);
				for(int i = 0; i < inptValues.length; i++){
					if (!inputKey.equals("CONTENTS")) {
						out.println("<input type =\"hidden\" name = \"" + inputKey + "\" id=\"" + inputKey + "\" value = \"" + inptValues[i] + "\"/> ");
					}
				}
				
				request.getParameterValues(inputKey);
			}
		}
		
		out.println("</form> ");
		
        out.println("</body > ");        
        out.println("</html > ");
	}
	
	 /**
	  * 저장 or 삭제시 제대로 처리되었을 경우에 나오는 메시지를 JavaScript의 alert 창으로 보여준다. isOpenWin/isClosed/isHomepage 가 모두 false 로 세팅된다.
	 * @param request
	 * @param out
	 * @param msg
	 * @param url
	 * @throws Exception
	 */
	public static void alertOkMessage(HttpServletRequest request, PrintWriter printWriter, String msg, String url) throws Exception{ 
		 alertOkMessage(request, printWriter, msg, url, false, false, false);
	}
	
	public static void alertOkMessage(HttpServletRequest request, HttpServletResponse response, PrintWriter printWriter,String msg, String url) throws Exception{
		alertOkMessage(request, printWriter, msg, url, false, false, false);
	}
	
	public static void alertOkMessage(HttpServletRequest request, HttpServletResponse response, PrintWriter printWriter, String msg, String url, boolean isClosed) throws Exception { 
		alertOkMessage(request, printWriter, msg, url, false, isClosed, false);
	}
	
	public static void alertOkMessage(HttpServletRequest request, PrintWriter printWriter, String msg, String url, boolean isClosed) throws Exception {
		alertOkMessage(request, printWriter, msg, url, false, isClosed, false);
	}
	
	public static void alertFailMessage(HttpServletResponse response, PrintWriter printWriter, String msg, String back_gubun) throws Exception {
		alertFailMessage(printWriter, msg, back_gubun);
	}
	
	public static void alertFailMessage(HttpServletResponse response, PrintWriter printWriter, String msg) throws Exception {
		alertFailMessage(printWriter, msg);
	}
	
	/**
	 * 저장 or 삭제시 처리가 실패했을 경우에 나오는 메시지를 JavaScript의 alert 창으로 보여준다. history.back(-1); 이벤트 발생
	 * @param out
	 * @param msg
	 */
	public static void alertFailMessage(PrintWriter out, String msg, String back_gubun) { 
		
		out.println("<!DOCTYPE html PUBLIC \"-//W3C//DTD XHTML 1.0 Transitional//EN\" \"http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd\">");
		out.println("<html xmlns=\"http://www.w3.org/1999/xhtml\">");
		out.println("<head>");
		out.println("<meta http-equiv=\"Content-Type\" content=\"text/html; charset=utf-8\" />");
		out.println("<meta http-equiv=\"X-UA-Compatible\" content=\"IE=Edge\"/>");
		out.println("<title>" + sulutionOwnerName + " FATCA & CRS</title>");
		out.println("</head>");
		out.println("<script type=\"text/javascript\">");
		out.println("	alert(\"" + msg + "\");");
		if("Y".equals(back_gubun)){
			out.println("	history.back(-1);");
		}
		
        out.println("</script>");
		out.println("<body>");
		out.println("</body > ");        
        out.println("</html > ");
	}
	
	public static void alertFailMessage(PrintWriter out, String msg) { 
		alertFailMessage(out, msg, "Y");
	}
}
