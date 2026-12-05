package egovframework.ionsoft.co.kr.core;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.core
 * 파일명 : SmartEditorUtil.java
 * 작성날짜 : 2015. 7. 1.
 * 처리업무 :네이버 SmartEditor Editor생성
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public class SmartEditorUtil {
	
	/**
	 * 폼 이름
	 */
	private final static String FORM_NAME = "form1";
	
	/**
	 * 컨텐츠 이름
	 */
	private final static String CONTENT_NAME = "content";
	
	/**
	 * 나모 액티브스퀘어 세팅
	 * @param contentValue	content 값
	 * @return
	 */
	public static String setNamoContent( String contentValue ) {
		return  setNamoContent( FORM_NAME, CONTENT_NAME, contentValue, "100%", "200" );
	}
	
	/**
	 * 나모 액티브스퀘어 세팅
	 * @param contentId		content 이름
	 * @param contentValue	content 값
	 * @return
	 */
	public static String setNamoContent( String contentId, String contentValue ) {
		return  setNamoContent( FORM_NAME, contentId, contentValue, "100%", "200" );
	}
	
	/**
	 * 나모 액티브스퀘어 세팅
	 * @param formId		form 이름
	 * @param contentId		content 이름
	 * @param contentValue	content 값
	 * @return
	 */
	public static String setNamoContent( String formId, String contentId, String contentValue ) {
		return  setNamoContent( formId, contentId, contentValue, "98%", "200" );
	}
	
	/**
	 * 나모 액티브스퀘어 세팅
	 * @param formId		form 이름
	 * @param contentId		content 이름
	 * @param contentValue	content 값
	 * @param width			가로
	 * @param height		세로
	 * @return
	 */
	public static String setNamoContent( String formId, String contentId, String contentValue, String width, String height ) {
		
		
		
		StringBuffer namoStr = new StringBuffer();
		
		namoStr.append(" <textarea name=\""+ contentId +"\" id=\""+ contentId +"\" rows=\"10\" style=\"width:" + width + "; height:" + height + "; display:none;\" >"+ contentValue + "</textarea> \n");
//		namoStr.append(" <textarea name=\""+ contentId +"\" id=\""+ contentId +"\" rows=\"10\" style=\"width:" + width + "; height:" + height + "; display:none;\" >"+ contentValue + "</textarea> \n");
		namoStr.append("<script src=\"/smarteditor/js/HuskyEZCreator.js\" charset=\"euc-kr\"  type=\"text/javascript\"></script> \n");
		namoStr.append("<script type=\"text/javascript\"> \n");
		namoStr.append("	var oEditors = []; \n");
		namoStr.append("	nhn.husky.EZCreator.createInIFrame({ \n\n");
		namoStr.append("		oAppRef: oEditors, \n");
		namoStr.append("		elPlaceHolder: \""+ contentId +"\", \n");
		namoStr.append("		sSkinURI: \"/smarteditor/SmartEditor2Skin.html\",	 \n");
		namoStr.append("		htParams : {bUseToolbar : true, \n");
		namoStr.append("			bUseVerticalResizer : true,		// 입력창 크기 조절바 사용 여부 (true:사용/ false:사용하지 않음) \n");
		namoStr.append("			bUseModeChanger : true,			// 모드 탭(Editor | HTML | TEXT) 사용 여부 (true:사용/ false:사용하지 않음) \n");
		namoStr.append("			//aAdditionalFontList : aAdditionalFontSet,		// 추가 글꼴 목록 \n");
		namoStr.append("			fOnBeforeUnload : function(){ \n");
		namoStr.append("				//alert(\"아싸!\"); \n");
		namoStr.append("			} \n");
		namoStr.append("		}, //boolean \n");
		namoStr.append("		fOnAppLoad : function(){ \n");
		namoStr.append("			//예제 코드 \n");
		namoStr.append("			//oEditors.getById[\""+ contentId +"\"].exec(\"PASTE_HTML\", [\"로딩이 완료된 후에 본문에 삽입되는 text입니다.\"]); \n");
		namoStr.append("		}, \n");
		namoStr.append("		fCreator: \"createSEditor2\" \n");
		namoStr.append("	}); \n");
		namoStr.append(" \n");
		namoStr.append("    function pasteHTMLDemo(id, sHTML) { \n");
		namoStr.append("        oEditors.getById[\""+ contentId +"\"].exec(\"PASTE_HTML\", [sHTML]); \n");
		namoStr.append("    } \n");
		namoStr.append("<!-- 스마트 에디터 스크립트 추가 start --> \n");
		namoStr.append(" function namoUpdate(){ oEditors.getById[\""+ contentId + "\"].exec(\"UPDATE_CONTENTS_FIELD\", []);;} \n");
		namoStr.append("</script> \n");	
		
		return namoStr.toString();
	}
	
}
