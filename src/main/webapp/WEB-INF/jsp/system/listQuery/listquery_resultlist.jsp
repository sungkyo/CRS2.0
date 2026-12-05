<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import = "org.json.simple.JSONArray" %>
<%@ page import = "org.json.simple.JSONObject" %>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>

<%//@ include file="/WEB-INF/jsp/include/common_code.jsp" %>
<%
	String v_qeuryType = (String)request.getAttribute("qeuryType");
	String v_colSetting = (String)request.getAttribute("colSetting");

	JSONObject result  =  (JSONObject)request.getAttribute("result");
	
	if(result == null){
		result = new JSONObject();
	}
%>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
<script type="text/javascript">
//<![CDATA[
           
var grid00;
var colsSearch = false;

	$(document).ready(function() {		
		var type = "<%=v_qeuryType%>";
		
		if(type == "M"){
			grid00 = createGrid01();
			
			var colsVal = "<%=v_colSetting%>";
			
			if ( "" == colsVal ) {
				alert("조회 할 컬럼을 입력해 주세요.");
				$("#colSetting").val($("#colSetting").val().trim());
				return;
			}
			
			var arrayCols = colsVal.split(",");
			
			var colsArray = new Array();
			
			for ( var i=0,len=arrayCols.length; i<len; i++ ) {
				var colsInfo = new Object();
				
				colsInfo.key = arrayCols[i].trim().toUpperCase();
				colsInfo.label = arrayCols[i].trim(); 
				colsInfo.width = "80"; 
				colsInfo.align = "center";
				
				colsArray.push(colsInfo);
			}
			
			var colGroup = colsArray;
	   		
	   		var axConfig = {
	   			targetID: 'resulttable'
	   			, colGroup: colGroup		
	   		};
	   		var grid = createGrid(axConfig);
	   		grid00 =  grid;
		}else{
			grid00 = createGrid00();
		}
		
		var data = <%=result%>;
		
		//data.header.length
		if (typeof data.header != 'undefined') {
			
			var colsArray = new Array();
			
			for ( var i=0,len=data.header.length; i<len; i++) {
				var headerNm = data.header[i];
				
				var colsInfo = new Object();
				
				colsInfo.key = headerNm.COLUMN_NAME;
				colsInfo.label = headerNm.COLUMN_NAME; 
				colsInfo.width = "80"; 
				colsInfo.align = "center";
				
				colsArray.push(colsInfo);
			}
			
			var colGroup = colsArray;
	   		
	   		var axConfig = {
	   			targetID: 'resulttable'
	   			, colGroup: colGroup		
	   		};
	   		var grid = createGrid(axConfig);
	   		grid00 =  grid;
		}
		
		if ( typeof data.list != 'undefined' ) {
			grid00.setList(data.list);
		}
		
		if ( typeof data.error != 'undefined' ) {
			alert(data.error);
		} 
	});
	
	

	function createGrid00() {
		var colGroup = [
			{key:"key", label:"조회할쿼리를입력하세요.",  width:"80", align:"center"}
		];
		
		var axConfig = {
			targetID: 'resulttable'
			, colGroup: colGroup
			, height : "250"
		};
		var grid = createGrid(axConfig);
		return grid;
	}
	
	function createGrid01() {
		var colGroup = [
			{key:"key", label:"컬럼명을 조회하세요",  width:"80", align:"center"}
		];
		
		var axConfig = {
			targetID: 'resulttable'
			, colGroup: colGroup
			, height : "250"
		};
		var grid = createGrid(axConfig);
		return grid;
	}
	
	function goSubmit() {
		
		$("#queryForm").attr({
			action 	: "<c:url value='/system/listQuery/list.do'/>",
			target	: "_self",
			method	: "post"
		}).submit();	
	}
	
//]]>
</script>
</head>
<body>
	
	<!--gnb부분-->			
	<%@ include file="/WEB-INF/jsp/include/common_gnb.jsp" %>				
	<!--gnb부분//-->
	

	<!-- lnb 부분 -->
	<%@ include file="/WEB-INF/jsp/include/common_lnb.jsp" %>		
	<!-- //lnb 부분 -->

	<!-- /content -->
	<div class="content" style="min-height:800px">
			
		<!-- /topTitle -->
		<jsp:include page="/WEB-INF/jsp/include/line_map.jsp" flush="true"/>
		<!-- //top title -->

		<div class="gridWrap" id="AXGridTarget" style="clear:both;"></div>
		
		<p>&nbsp;</p>
		
		<form name="queryForm" id="queryForm" method="post">	
		<div>
			<div style="float:right; margin:10px;">
				<button class="AXButton Blue" type="button" id="btn_save" onclick="goSubmit()">쿼리관리</button>
			</div>
		</div>
		
		<br/><br/><br/>
		
		<div id="resulttable" style="width:98%"></div>
		
		</form>
	</div>
	<!-- //content -->


<!--footer부분-->
<jsp:include page="/WEB-INF//jsp/include/common_footer.jsp" flush="true"/>			
<!--footer부분//-->
</body>
</html>