<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<%//@ include file="/WEB-INF/jsp/include/common_code.jsp" %>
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
		$("input:radio[name=sqlType]").click(function(){
			if ( 'M' == $(this).val() ) {
				$("#colsTr").show();
				$("#btn_setCols").show();
			} else {
				$("#colsTr").hide();
				$("#btn_setCols").hide();
			}
		});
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
	
	function goSetCols() {
		
		var colsVal = $("#colSetting").val().trim();
		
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
   		
   		colsSearch = true;
	}
	
	function goSearch() {
		
		if ("" == $("#colSetting").val().trim() && "M" == $("input:radio[name=sqlType]:checked").val()) {
			alert("조회할 컬럼을 입력해 주세요.");
			$("#colSetting").focus();
			return;
		}
		
		if ( "" == $("#querySelect").val().trim() ) {
			alert("조회할 쿼리를 입력해 주세요.");
			$("#querySelect").focus();
			return;
		}
		
		if ( "J" == $("input:radio[name=sqlType]:checked").val() ) {
			var queryString = $("#querySelect").val();
			
			queryString = queryString.toUpperCase();
			queryString = queryString.replace("SELECT","");
			queryString = queryString.trim();
			
			if ( "*" == queryString.substring(0,1) ) {
				alert("SELECT * FROM 형식은 사용할 수 없습니다.");
				return;
			}
		}
		
		$("#queryForm").attr({
			action 	: "<c:url value='/system/listQuery/querySearch.do'/>",
			target	: "_self",
			method	: "post"
		}).submit();
		
		/*
    	$.ajax({
    		url: "/system/listQuery/querySearch.do",
			type : "post",
			dataType : "json",
			data : $("#queryForm").serialize(),
			timeout : 10000,
			success : function(data){
				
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
				
				
			},
			error:function(request, status, error){
				alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
			} 
		});
		*/
	}
	
	function goSubmit() {
		
		$("#queryForm").attr({
			action 	: "<c:url value='/system/listQuery/queryCommit.do'/>",
			target	: "_self",
			method	: "post"
		}).submit();
		
		/*
    	$.ajax({
    		url: "/system/listQuery/queryCommit.do",
    		type : "post",
    		dataType : "json",
    		data : $("#queryForm").serialize(),
    		timeout : 10000,
    		success : function(result){				

    			if(result.resultCode == "true"){
    				alert(result.resultMsg);
    			}else{
    				alert(result.resultMsg);
    			} 
    			
    		},
    		error:function(request, status, error){
    			alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
    		} 
    	});
		*/
		
	}
	
	function goCall() {
		
		$("#queryForm").attr({
			action 	: "<c:url value='/system/listQuery/queryCall.do'/>",
			target	: "_self",
			method	: "post"
		}).submit();
		/*	
    	$.ajax({
    		url: "/system/listQuery/queryCall.do",
    		type : "post",
    		dataType : "json",
    		data : $("#queryForm").serialize(),
    		timeout : 10000,
    		success : function(result){				

    			if(result.resultCode == "true"){
    				alert(result.resultMsg);
    			}else{
    				alert(result.resultMsg);
    			} 
    			
    		},
    		error:function(request, status, error){
    			alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
    		} 
    	});
		*/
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
	<div class="content">
			
		<!-- /topTitle -->
		<jsp:include page="/WEB-INF/jsp/include/line_map.jsp" flush="true"/>
		<!-- //top title -->

		<div class="gridWrap" id="AXGridTarget" style="clear:both;"></div>
		
		<p>&nbsp;</p>
		
		<form name="queryForm" id="queryForm" method="post">		
		<table class="tableWrap">
		<colgroup>
			<col width="120" />
			<col width="*" />
		</colgroup>
		<tbody>
			<tr>
				<th class="center">INSERT &<br/>UPDATE &<br/>DELETE</th>
				<td>
					<textarea id="queryCommit" name="queryCommit" class="AXTextarea" style="width:96%; height:200px;"></textarea>												
				</td>
			</tr>
		</tbody>
		</table>
		
		<div>
			<div style="float:right; margin:10px;">
				<button class="AXButton Blue" type="button" id="btn_save" onclick="goSubmit()">Commit</button>
			</div>
		</div>
		
		<p>&nbsp;</p>
		
		<table class="tableWrap">
		<colgroup>
			<col width="120" />
			<col width="*" />
		</colgroup>
		<tbody>
			<tr>
				<th class="center">PROCEDURE</th>
				<td>
					<textarea id="queryCall" name="queryCall" class="AXTextarea" style="width:96%; height:200px;"></textarea>												
				</td>
			</tr>
		</tbody>
		</table>
		
		<div>
			<div style="float:right; margin:10px;">
				<button class="AXButton Blue" type="button" id="btn_save" onclick="goCall()">Call</button>
			</div>
		</div>
		
		<table class="tableWrap">
		<colgroup>
			<col width="120" />
			<col width="*" />
		</colgroup>
		<tbody>
			<tr>
				<th class="center">TYPE</th>
				<td>
					<input type="radio" name="sqlType" id="addrType0" value="S" class="AXRadio" checked/><label for="addrType0">단일쿼리</label>
					<input type="radio" name="sqlType" id="addrType1" value="J" class="AXRadio"/><label for="addrType1">조인쿼리</label>
					<input type="radio" name="sqlType" id="addrType2" value="M" class="AXRadio"/><label for="addrType2">CUSTOM쿼리</label>
				</td>
			</tr>
			<tr style="display:none;" id="colsTr">
				<th class="center">SET COLS</th>
				<td>
					<textarea id="colSetting" name="colSetting" class="AXTextarea" style="width:96%; height:30px;"></textarea>												
				</td>
			</tr>
			<tr>
				<th class="center">SELECT</th>
				<td>
					<textarea id="querySelect" name="querySelect" class="AXTextarea" style="width:96%; height:200px;"></textarea>												
				</td>
			</tr>
		</tbody>
		</table>
		
		<div>
			<div style="float:right; margin:10px;">
				<button class="AXButton Blue" type="button" id="btn_save" onclick="goSearch()">Search</button>
			</div>
		</div>
		
		</form>
	</div>
	<!-- //content -->


<!--footer부분-->
<jsp:include page="/WEB-INF//jsp/include/common_footer.jsp" flush="true"/>			
<!--footer부분//-->
</body>
</html>